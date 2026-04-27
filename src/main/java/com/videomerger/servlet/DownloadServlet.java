// src/main/java/com/videomerger/servlet/DownloadServlet.java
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
        
        // Set response headers for download
        response.setContentType("video/mp4");
        response.setContentLengthLong(outputFile.length());
        
        String encodedFileName = URLEncoder.encode(mergeRequest.getOutputFileName() + ".mp4", "UTF-8")
            .replaceAll("\\+", "%20");
        response.setHeader("Content-Disposition", "attachment; filename*=UTF-8''" + encodedFileName);
        
        // Stream the file
        try (InputStream inputStream = new FileInputStream(outputFile);
             OutputStream outputStream = response.getOutputStream()) {
            
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = inputStream.read(buffer)) != -1) {
                outputStream.write(buffer, 0, bytesRead);
            }
            outputStream.flush();
            
            LOGGER.info("Downloaded merged video: " + mergeRequest.getOutputFileName() + ".mp4");
            
        } catch (IOException e) {
            LOGGER.severe("Download error: " + e.getMessage());
            if (!response.isCommitted()) {
                JsonUtil.sendError(response, 500, "Download failed: " + e.getMessage());
            }
        }
    }
}