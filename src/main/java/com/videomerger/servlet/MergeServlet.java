// src/main/java/com/videomerger/servlet/MergeServlet.java
package com.videomerger.servlet;

import com.videomerger.model.MergeRequest;
import com.videomerger.service.VideoMergeService;
import com.videomerger.util.JsonUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.util.logging.Logger;

@WebServlet("/api/merge")
public class MergeServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(MergeServlet.class.getName());
    private VideoMergeService mergeService;
    
    @Override
    public void init() throws ServletException {
        mergeService = new VideoMergeService();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        if (session == null) {
            JsonUtil.sendError(response, 401, "No session found. Please upload videos first.");
            return;
        }
        
        String sessionId = session.getId();
        String outputFileName = request.getParameter("fileName");
        
        if (outputFileName == null || outputFileName.trim().isEmpty()) {
            outputFileName = "merged_video";
        }
        
        // Remove extension if present
        if (outputFileName.toLowerCase().endsWith(".mp4")) {
            outputFileName = outputFileName.substring(0, outputFileName.length() - 4);
        }
        
        try {
            String mergeId = mergeService.startMerge(sessionId, outputFileName, new VideoMergeService.MergeCallback() {
                @Override
                public void onStart() {
                    LOGGER.info("Merge started for session: " + sessionId);
                }
                
                @Override
                public void onProgress(int progress) {
                    LOGGER.fine("Merge progress: " + progress + "%");
                }
                
                @Override
                public void onComplete(String mergeId, String outputPath) {
                    LOGGER.info("Merge completed: " + mergeId);
                }
                
                @Override
                public void onError(String error) {
                    LOGGER.severe("Merge error: " + error);
                }
            });
            
            JsonUtil.sendSuccess(response, "Merge started", mergeId);
            
        } catch (IllegalStateException e) {
            JsonUtil.sendError(response, 400, e.getMessage());
        } catch (Exception e) {
            LOGGER.severe("Merge start error: " + e.getMessage());
            JsonUtil.sendError(response, 500, "Failed to start merge: " + e.getMessage());
        }
    }
}