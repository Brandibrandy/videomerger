// src/main/java/com/videomerger/servlet/MergeServlet.java
package com.videomerger.servlet;

import com.google.gson.Gson;
import com.google.gson.JsonSyntaxException;
import com.google.gson.reflect.TypeToken;
import com.videomerger.model.VideoFile;
import com.videomerger.service.VideoMergeService;
import com.videomerger.util.JsonUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import javax.servlet.http.HttpSession;
import java.io.IOException;
import java.lang.reflect.Type;
import java.util.ArrayList;
import java.util.List;
import java.util.logging.Logger;

@WebServlet("/api/merge")
public class MergeServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(MergeServlet.class.getName());
    private VideoMergeService mergeService;
    private final Gson gson = new Gson();
    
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
        String orderParam = request.getParameter("order");
        
        if (outputFileName == null || outputFileName.trim().isEmpty()) {
            outputFileName = "merged_video";
        }
        
        // Remove extension if present
        if (outputFileName.toLowerCase().endsWith(".mp4")) {
            outputFileName = outputFileName.substring(0, outputFileName.length() - 4);
        }
        
        try {
            // Get the videos in the order specified by the frontend
            List<VideoFile> orderedVideos;
            
            if (orderParam != null && !orderParam.trim().isEmpty()) {
                // Parse the order parameter (JSON array of video IDs)
                Type listType = new TypeToken<List<String>>() {}.getType();
                List<String> videoIdOrder = gson.fromJson(orderParam, listType);
                LOGGER.log(java.util.logging.Level.INFO, "Received custom order with {0} videos", videoIdOrder.size());
                
                // Get all videos from session
                List<VideoFile> allVideos = mergeService.getSessionVideos(sessionId);
                
                // Reorder videos according to the order parameter
                orderedVideos = new ArrayList<>();
                for (String videoId : videoIdOrder) {
                    for (VideoFile video : allVideos) {
                        if (video.getId().equals(videoId)) {
                            orderedVideos.add(video);
                            break;
                        }
                    }
                }
                
                // Log the order for debugging
                StringBuilder orderLog = new StringBuilder("Merge order: ");
                for (int i = 0; i < orderedVideos.size(); i++) {
                    if (i > 0) orderLog.append(" -> ");
                    orderLog.append(orderedVideos.get(i).getOriginalFileName());
                }
                LOGGER.info(orderLog.toString());
            } else {
                // No custom order provided, use default session order
                orderedVideos = mergeService.getSessionVideos(sessionId);
                LOGGER.info("No custom order provided, using default session order");
            }
            
            if (orderedVideos == null || orderedVideos.isEmpty()) {
                JsonUtil.sendError(response, 400, "No videos to merge");
                return;
            }
            
            if (orderedVideos.size() < 2) {
                JsonUtil.sendError(response, 400, "Need at least 2 videos to merge");
                return;
            }
            
            // Start merge with the ordered videos
            String mergeId = mergeService.startMergeWithOrder(sessionId, orderedVideos, outputFileName, new VideoMergeService.MergeCallback() {
                @Override
                public void onStart() {
                    LOGGER.log(java.util.logging.Level.INFO, "Merge started for session: {0}", sessionId);
                }
                
                @Override
                public void onProgress(int progress) {
                    LOGGER.log(java.util.logging.Level.FINE, "Merge progress: {0}%", progress);
                }
                
                @Override
                public void onComplete(String mergeId, String outputPath) {
                    LOGGER.log(java.util.logging.Level.INFO, "Merge completed: {0}", mergeId);
                }
                
                @Override
                public void onError(String error) {
                    LOGGER.log(java.util.logging.Level.SEVERE, "Merge error: {0}", error);
                }
            });
            
            JsonUtil.sendSuccess(response, "Merge started", mergeId);
            
        } catch (IllegalStateException e) {
            JsonUtil.sendError(response, 400, e.getMessage());
        } catch (JsonSyntaxException e) {
            JsonUtil.sendError(response, 400, "Invalid video order JSON: " + e.getMessage());
        } catch (RuntimeException e) {
            LOGGER.log(java.util.logging.Level.SEVERE, "Merge start error: {0}", e.getMessage());
            JsonUtil.sendError(response, 500, "Failed to start merge: " + e.getMessage());
        }
    }
}