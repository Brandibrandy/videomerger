package com.videomerger.servlet;

import com.videomerger.model.MergeRequest;
import com.videomerger.service.VideoMergeService;
import com.videomerger.util.JsonUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.*;
import java.net.URLEncoder;
import java.util.logging.Logger;

@WebServlet("/api/download")
public class DownloadServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(DownloadServlet.class.getName());
    private VideoMergeService mergeService;
    
    @Override
    public void init() throws ServletException {
        mergeService = new VideoMergeService();
    }
    
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        String mergeId = request.getParameter("mergeId");
        
        if (mergeId == null || mergeId.trim().isEmpty()) {
            JsonUtil.sendError(response, 400, "mergeId parameter required");
            return;
        }
        
        MergeRequest mergeRequest = mergeService.getMergeStatus(mergeId);
        
        if (mergeRequest == null) {
            JsonUtil.sendError(response, 404, "Merge request not found");
            return;
        }
        
        if (!"COMPLETED".equals(mergeRequest.getStatus())) {
            JsonUtil.sendError(response, 400, "Merge not completed yet. Status: " + mergeRequest.getStatus());
            return;
        }
        
        File outputFile = new File(mergeRequest.getOutputFilePath());
        
        if (!outputFile.exists()) {
            JsonUtil.sendError(response, 404, "Output file not found");
            return;
        }
        
        long fileLength = outputFile.length();
        String rangeHeader = request.getHeader("Range");
        
        response.setContentType("video/mp4");
        response.setHeader("Accept-Ranges", "bytes");
        
        String encodedFileName = URLEncoder.encode(mergeRequest.getOutputFileName() + ".mp4", "UTF-8")
            .replaceAll("\\+", "%20");
        response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + encodedFileName);
        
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
            
            LOGGER.info("Streaming merged video bytes " + start + "-" + end + " of " + fileLength);
            
            try (RandomAccessFile raf = new RandomAccessFile(outputFile, "r");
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
            // Full file download
            response.setContentLengthLong(fileLength);
            LOGGER.info("Downloading full merged video: " + mergeRequest.getOutputFileName() + ".mp4 (" + fileLength + " bytes)");
            
            try (InputStream inputStream = new FileInputStream(outputFile);
                 OutputStream outputStream = response.getOutputStream()) {
                
                byte[] buffer = new byte[8192];
                int bytesRead;
                while ((bytesRead = inputStream.read(buffer)) != -1) {
                    outputStream.write(buffer, 0, bytesRead);
                }
                outputStream.flush();
            }
        }
    }
}