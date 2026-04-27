// src/main/java/com/videomerger/servlet/UploadServlet.java
package com.videomerger.servlet;

import com.videomerger.model.VideoFile;
import com.videomerger.service.FormatDetectorService;
import com.videomerger.service.VideoMergeService;
import com.videomerger.util.FileUtil;
import com.videomerger.util.JsonUtil;

import org.apache.commons.fileupload.FileItem;
import org.apache.commons.fileupload.disk.DiskFileItemFactory;
import org.apache.commons.fileupload.servlet.ServletFileUpload;
import org.apache.commons.io.IOUtils;

import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.*;
import java.util.List;
import java.util.logging.Logger;

@WebServlet("/api/upload")
@MultipartConfig(
    fileSizeThreshold = 1024 * 1024 * 10, // 10MB threshold
    maxFileSize = 1024 * 1024 * 1024,     // 1GB max file size
    maxRequestSize = 1024 * 1024 * 1024 * 5 // 5GB max request size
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
            // Check if we have a multipart upload
            boolean isMultipart = ServletFileUpload.isMultipartContent(request);
            
            if (!isMultipart) {
                JsonUtil.sendError(response, 400, "No file uploaded");
                return;
            }
            
            // Create factory for disk-based file items
            DiskFileItemFactory factory = new DiskFileItemFactory();
            factory.setRepository(new File(FileUtil.getTempDir()));
            factory.setSizeThreshold(1024 * 1024 * 10); // 10MB threshold
            
            ServletFileUpload upload = new ServletFileUpload(factory);
            upload.setFileSizeMax(1024L * 1024 * 1024 * 2); // 2GB max file size
            
            // Parse the request
            List<FileItem> items = upload.parseRequest(request);
            
            for (FileItem item : items) {
                if (!item.isFormField() && item.getSize() > 0) {
                    String fileName = item.getName();
                    if (fileName == null || fileName.trim().isEmpty()) {
                        continue;
                    }
                    
                    // Extract original filename
                    fileName = new File(fileName).getName();
                    
                    // Validate it's a video file
                    if (!FileUtil.isVideoFile(fileName)) {
                        JsonUtil.sendError(response, 400, "Invalid file type. Please upload video files only.");
                        return;
                    }
                    
                    // Save the file
                    String filePath = null;
                    try (InputStream inputStream = item.getInputStream()) {
                        filePath = FileUtil.saveUploadedFile(inputStream, fileName);
                    }
                    
                    // Create VideoFile object
                    VideoFile video = new VideoFile(fileName, filePath, item.getSize());
                    
                    // Analyze video metadata
                    formatDetector.analyzeVideo(video);
                    
                    // Add to session
                    mergeService.addVideo(sessionId, video);
                    
                    // Send success response with video info
                    JsonUtil.sendSuccess(response, "File uploaded successfully", video);
                    LOGGER.info("Uploaded video: " + fileName + " (" + item.getSize() + " bytes)");
                    return;
                }
            }
            
            JsonUtil.sendError(response, 400, "No file received");
            
        } catch (Exception e) {
            LOGGER.severe("Upload error: " + e.getMessage());
            JsonUtil.sendError(response, 500, "Upload failed: " + e.getMessage());
        }
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        // Get list of uploaded videos for this session
        HttpSession session = request.getSession(false);
        if (session != null) {
            String sessionId = session.getId();
            List<VideoFile> videos = mergeService.getSessionVideos(sessionId);
            JsonUtil.sendSuccess(response, "Videos retrieved", videos);
        } else {
            JsonUtil.sendSuccess(response, "No videos", new java.util.ArrayList<>());
        }
    }
}