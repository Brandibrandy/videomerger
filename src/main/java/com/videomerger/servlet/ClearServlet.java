// src/main/java/com/videomerger/servlet/ClearServlet.java
package com.videomerger.servlet;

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

@WebServlet("/api/clear")
public class ClearServlet extends HttpServlet {
    
    private static final Logger LOGGER = Logger.getLogger(ClearServlet.class.getName());
    private VideoMergeService mergeService;
    
    @Override
    public void init() throws ServletException {
        mergeService = new VideoMergeService();
    }
    
    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response) 
            throws ServletException, IOException {
        
        HttpSession session = request.getSession(false);
        
        if (session != null) {
            String sessionId = session.getId();
            mergeService.clearSession(sessionId);
            session.invalidate();
            LOGGER.info("Cleared session: " + sessionId);
            JsonUtil.sendSuccess(response, "Session cleared successfully");
        } else {
            JsonUtil.sendSuccess(response, "No session to clear");
        }
    }
}