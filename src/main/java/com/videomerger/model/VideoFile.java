// src/main/java/com/videomerger/model/VideoFile.java
package com.videomerger.model;

import java.io.File;
import java.util.UUID;

public class VideoFile {
    private String id;
    private String originalFileName;
    private String storedFileName;
    private String filePath;
    private long fileSize;
    private String format;
    private int width;
    private int height;
    private double duration;
    private double framerate;
    private String codec;
    private boolean hasAudio;
    private long uploadTime;
    
    public VideoFile() {
        this.id = UUID.randomUUID().toString();
        this.uploadTime = System.currentTimeMillis();
    }
    
    public VideoFile(String originalFileName, String filePath, long fileSize) {
        this();
        this.originalFileName = originalFileName;
        this.filePath = filePath;
        this.fileSize = fileSize;
        this.storedFileName = new File(filePath).getName();
        
        // Extract extension as format
        int dotIndex = originalFileName.lastIndexOf('.');
        if (dotIndex > 0) {
            this.format = originalFileName.substring(dotIndex + 1).toLowerCase();
        }
    }
    
    // Getters and Setters
    public String getId() { return id; }
    public void setId(String id) { this.id = id; }
    
    public String getOriginalFileName() { return originalFileName; }
    public void setOriginalFileName(String originalFileName) { this.originalFileName = originalFileName; }
    
    public String getStoredFileName() { return storedFileName; }
    public void setStoredFileName(String storedFileName) { this.storedFileName = storedFileName; }
    
    public String getFilePath() { return filePath; }
    public void setFilePath(String filePath) { this.filePath = filePath; }
    
    public long getFileSize() { return fileSize; }
    public void setFileSize(long fileSize) { this.fileSize = fileSize; }
    
    public String getFormat() { return format; }
    public void setFormat(String format) { this.format = format; }
    
    public int getWidth() { return width; }
    public void setWidth(int width) { this.width = width; }
    
    public int getHeight() { return height; }
    public void setHeight(int height) { this.height = height; }
    
    public double getDuration() { return duration; }
    public void setDuration(double duration) { this.duration = duration; }
    
    public double getFramerate() { return framerate; }
    public void setFramerate(double framerate) { this.framerate = framerate; }
    
    public String getCodec() { return codec; }
    public void setCodec(String codec) { this.codec = codec; }

    public boolean isHasAudio() { return hasAudio; }
    public void setHasAudio(boolean hasAudio) { this.hasAudio = hasAudio; }
    
    public long getUploadTime() { return uploadTime; }
    public void setUploadTime(long uploadTime) { this.uploadTime = uploadTime; }
    
    public String getFormattedFileSize() {
        if (fileSize < 1024) return fileSize + " B";
        if (fileSize < 1024 * 1024) return String.format("%.2f KB", fileSize / 1024.0);
        if (fileSize < 1024 * 1024 * 1024) return String.format("%.2f MB", fileSize / (1024.0 * 1024));
        return String.format("%.2f GB", fileSize / (1024.0 * 1024 * 1024));
    }
    
    public String getFormattedDuration() {
        int hours = (int) (duration / 3600);
        int minutes = (int) ((duration % 3600) / 60);
        int seconds = (int) (duration % 60);
        
        if (hours > 0) {
            return String.format("%d:%02d:%02d", hours, minutes, seconds);
        }
        return String.format("%d:%02d", minutes, seconds);
    }
}