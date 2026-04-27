// src/main/java/com/videomerger/servlet/StatusServlet.java
package com.videomerger.servlet;

import com.videomerger.model.MergeRequest;
import com.videomerger.service.VideoMergeService;
import com.videomerger.util.JsonUtil;

import javax.servlet.ServletException;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.util.HashMap;
import java.util.Map;
import java.util.logging.Logger;

@WebServlet("/api/status")
public class StatusServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(StatusServlet.class.getName());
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
        
        Map<String, Object> status = new HashMap<>();
        status.put("mergeId", mergeRequest.getMergeId());
        status.put("status", mergeRequest.getStatus());
        status.put("progress", mergeRequest.getProgress());
        status.put("outputFileName", mergeRequest.getOutputFileName());
        status.put("totalDuration", mergeRequest.getFormattedDuration());
        status.put("processingTime", mergeRequest.getFormattedProcessingTime());
        status.put("outputSize", mergeRequest.getOutputSize() > 0 ? 
                   new java.io.File(mergeRequest.getOutputFilePath()).length() : 0);
        
        if (mergeRequest.getErrorMessage() != null) {
            status.put("errorMessage", mergeRequest.getErrorMessage());
        }
        
        JsonUtil.sendSuccess(response, "Status retrieved", status);
    }
}