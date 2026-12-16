package com.videomerger.servlet;

import com.videomerger.model.SupportedFormat;
import com.videomerger.model.VideoFile;
import com.videomerger.service.FormatDetectorService;
import com.videomerger.service.VideoMergeService;
import com.videomerger.util.FileUtil;
import com.videomerger.util.JsonUtil;
import org.apache.commons.fileupload.FileUploadException;
import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.*;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;

@WebServlet("/api/upload/*")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 10,
    maxFileSize = 1024L * 1024 * 1024 * 2,
    maxRequestSize = 1024L * 1024 * 1024 * 5
)
public class UploadServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(UploadServlet.class.getName());
    private VideoMergeService mergeService;
    private FormatDetectorService formatDetector;
    
    @Override
    public void init() throws ServletException {
        mergeService = new VideoMergeService();
        formatDetector = new FormatDetectorService();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(true);
        String sessionId = session.getId();
        
        try {
            boolean isMultipart = ServletFileUpload.isMultipartContent(request);
            if (!isMultipart) {
                JsonUtil.sendError(response, 400, "No file uploaded");
                return;
            }
            
            DiskFileItemFactory factory = new DiskFileItemFactory();
            factory.setRepository(new File(FileUtil.getTempDir()));
            factory.setSizeThreshold(1024 * 1024 * 10);
            
            ServletFileUpload upload = new ServletFileUpload(factory);
            upload.setFileSizeMax(1024L * 1024 * 1024 * 2);
            
            List<FileItem> items = upload.parseRequest(request);
            
            for (FileItem item : items) {
                if (!item.isFormField() && item.getSize() > 0) {
                    String fileName = new File(item.getName()).getName();
                    
                    if (!FileUtil.isVideoFile(fileName)) {
                        JsonUtil.sendError(response, 400, "Invalid file type");
                        return;
                    }
                    
                    String filePath = FileUtil.saveUploadedFile(item.getInputStream(), fileName);
                    VideoFile video = new VideoFile(fileName, filePath, item.getSize());
                    formatDetector.analyzeVideo(video);
                    mergeService.addVideo(sessionId, video);
                    
                    JsonUtil.sendSuccess(response, "File uploaded successfully", video);
                    return;
                }
            }
            
            JsonUtil.sendError(response, 400, "No file received");
            
        } catch (FileUploadException | IOException e) {
            LOGGER.log(java.util.logging.Level.SEVERE, "Upload error: {0}", e.getMessage());
            JsonUtil.sendError(response, 500, "Upload failed: " + e.getMessage());
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        
        // Preview video if ID is in path
        if (pathInfo != null && !pathInfo.equals("/")) {
            String videoId = pathInfo.substring(1);
            previewVideo(videoId, request, response);
            return;
        }
        
        // List videos
        HttpSession session = request.getSession(false);
        if (session != null) {
            List<VideoFile> videos = mergeService.getSessionVideos(session.getId());
            JsonUtil.sendSuccess(response, "Videos retrieved", videos);
        } else {
            JsonUtil.sendSuccess(response, "No videos", new ArrayList<>());
        }
    }
    
    @Override
    protected void doDelete(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String pathInfo = request.getPathInfo();
        if (pathInfo == null || pathInfo.equals("/")) {
            JsonUtil.sendError(response, 400, "Video ID required");
            return;
        }
        
        String videoId = pathInfo.substring(1);
        HttpSession session = request.getSession(false);
        
        if (session == null) {
            JsonUtil.sendError(response, 401, "No session found");
            return;
        }
        
        boolean removed = mergeService.removeVideo(session.getId(), videoId);
        
        if (removed) {
            JsonUtil.sendSuccess(response, "Video removed successfully");
        } else {
            JsonUtil.sendError(response, 404, "Video not found");
        }
    }
    
    private void previewVideo(String videoId, HttpServletRequest request, HttpServletResponse response) 
            throws IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            response.sendError(404);
            return;
        }
        
        List<VideoFile> videos = mergeService.getSessionVideos(session.getId());
        VideoFile targetVideo = videos.stream()
                .filter(v -> v.getId().equals(videoId))
                .findFirst()
                .orElse(null);
        
        if (targetVideo == null) {
            response.sendError(404);
            return;
        }
        
        File videoFile = new File(targetVideo.getFilePath());
        if (!videoFile.exists()) {
            response.sendError(404);
            return;
        }
        
        long fileLength = videoFile.length();
        String rangeHeader = request.getHeader("Range");
        
        response.setContentType(SupportedFormat.fromExtension(targetVideo.getFormat()).getMimeType());
        response.setHeader("Accept-Ranges", "bytes");
        
        // Handle Range request for video seeking
        if (rangeHeader != null && rangeHeader.startsWith("bytes=")) {
            String rangeValue = rangeHeader.substring(6);
            long start = 0;
            long end = fileLength - 1;
            
            if (rangeValue.contains("-")) {
                String[] ranges = rangeValue.split("-");
                start = Long.parseLong(ranges[0]);
                if (ranges.length > 1 && !ranges[1].isEmpty()) {
                    end = Long.parseLong(ranges[1]);
                }
            }
            
            // Validate range
            if (start > end || start >= fileLength) {
                response.setStatus(HttpServletResponse.SC_REQUESTED_RANGE_NOT_SATISFIABLE);
                response.setHeader("Content-Range", "bytes */" + fileLength);
                return;
            }
            
            long contentLength = end - start + 1;
            
            response.setStatus(HttpServletResponse.SC_PARTIAL_CONTENT);
            response.setHeader("Content-Range", "bytes " + start + "-" + end + "/" + fileLength);
            response.setContentLengthLong(contentLength);
            
            LOGGER.log(java.util.logging.Level.INFO,
                    "Streaming video {0} bytes {1}-{2} of {3}",
                    new Object[]{targetVideo.getOriginalFileName(), start, end, fileLength});
            
            try (RandomAccessFile raf = new RandomAccessFile(videoFile, "r");
                 OutputStream os = response.getOutputStream()) {
                
                raf.seek(start);
                byte[] buffer = new byte[8192];
                long bytesRemaining = contentLength;
                int bytesRead;
                
                while (bytesRemaining > 0 && (bytesRead = raf.read(buffer, 0, (int) Math.min(buffer.length, bytesRemaining))) != -1) {
                    os.write(buffer, 0, bytesRead);
                    bytesRemaining -= bytesRead;
                }
                os.flush();
            }
        } else {
            // Full file download (first request)
            response.setContentLengthLong(fileLength);
            LOGGER.log(java.util.logging.Level.INFO, "Streaming full video {0} ({1} bytes)",
                    new Object[]{targetVideo.getOriginalFileName(), fileLength});
            
            try (InputStream is = new FileInputStream(videoFile);
                 OutputStream os = response.getOutputStream()) {
                byte[] buffer = new byte[8192];
                int bytesRead;
                while ((bytesRead = is.read(buffer)) != -1) {
                    os.write(buffer, 0, bytesRead);
                }
                os.flush();
            }
        }
    }
}