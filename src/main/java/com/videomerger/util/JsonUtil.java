// src/main/java/com/videomerger/util/JsonUtil.java
package com.videomerger.util;

import com.google.gson.Gson;
import com.google.gson.GsonBuilder;
import javax.servlet.http.HttpServletResponse;
import java.io.IOException;
import java.io.PrintWriter;

public class JsonUtil {
    
    private static final Gson gson = new GsonBuilder()
        .setPrettyPrinting()
        .create();
    
    public static void sendJson(HttpServletResponse response, Object obj) throws IOException {
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(obj));
        out.flush();
    }
    
    public static void sendError(HttpServletResponse response, int statusCode, String message) throws IOException {
        response.setStatus(statusCode);
        response.setContentType("application/json");
        response.setCharacterEncoding("UTF-8");
        
        ErrorResponse error = new ErrorResponse(statusCode, message);
        PrintWriter out = response.getWriter();
        out.print(gson.toJson(error));
        out.flush();
    }
    
    public static void sendSuccess(HttpServletResponse response, String message) throws IOException {
        sendJson(response, new SuccessResponse(true, message));
    }
    
    public static void sendSuccess(HttpServletResponse response, String message, Object data) throws IOException {
        SuccessResponse success = new SuccessResponse(true, message);
        success.setData(data);
        sendJson(response, success);
    }
    
    @SuppressWarnings("unused")
    private static class ErrorResponse {
        private final boolean success = false;
        private final int status;
        private final String message;
        
        ErrorResponse(int status, String message) {
            this.status = status;
            this.message = message;
        }
        
        public boolean isSuccess() { return success; }
        public String getMessage() { return message; }
    }
    
    @SuppressWarnings("unused")
    private static class SuccessResponse {
        private final boolean success;
        private final String message;
        private Object data;
        
        SuccessResponse(boolean success, String message) {
            this.success = success;
            this.message = message;
        }
        
        public boolean isSuccess() { return success; }
        public String getMessage() { return message; }
        public Object getData() { return data; }
        public void setData(Object data) { this.data = data; }
    }
}