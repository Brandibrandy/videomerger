package com.videomerger.model;

import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

public class MergeRequest {
    private String mergeId;
    private List<String> videoIds;
    private String outputFileName;
    private String outputFilePath;
    private String status;
    private String errorMessage;
    private int progress;
    private long startTime;
    private long endTime;
    private long outputSize;
    private double totalDuration;
    
    public MergeRequest() {
        this.mergeId = UUID.randomUUID().toString();
        this.videoIds = new ArrayList<>();
        this.status = "PENDING";
        this.progress = 0;
        this.startTime = System.currentTimeMillis();
    }
    
    // Getters and Setters
    public String getMergeId() { return mergeId; }
    public void setMergeId(String mergeId) { this.mergeId = mergeId; }
    
    public List<String> getVideoIds() { return videoIds; }
    public void setVideoIds(List<String> videoIds) { this.videoIds = videoIds; }
    public void addVideoId(String videoId) { this.videoIds.add(videoId); }
    
    public String getOutputFileName() { return outputFileName; }
    public void setOutputFileName(String outputFileName) { this.outputFileName = outputFileName; }
    
    public String getOutputFilePath() { return outputFilePath; }
    public void setOutputFilePath(String outputFilePath) { this.outputFilePath = outputFilePath; }
    
    public String getStatus() { return status; }
    public void setStatus(String status) { this.status = status; }
    
    public String getErrorMessage() { return errorMessage; }
    public void setErrorMessage(String errorMessage) { this.errorMessage = errorMessage; }
    
    public int getProgress() { return progress; }
    public void setProgress(int progress) { this.progress = progress; }
    
    public long getStartTime() { return startTime; }
    public void setStartTime(long startTime) { this.startTime = startTime; }
    
    public long getEndTime() { return endTime; }
    public void setEndTime(long endTime) { this.endTime = endTime; }
    
    public long getOutputSize() { return outputSize; }
    public void setOutputSize(long outputSize) { this.outputSize = outputSize; }
    
    public double getTotalDuration() { return totalDuration; }
    public void setTotalDuration(double totalDuration) { this.totalDuration = totalDuration; }
    
    public long getProcessingTime() {
        if (endTime > 0) {
            return endTime - startTime;
        }
        return System.currentTimeMillis() - startTime;
    }
    
    public String getFormattedProcessingTime() {
        long millis = getProcessingTime();
        long seconds = millis / 1000;
        long minutes = seconds / 60;
        long hours = minutes / 60;
        
        if (hours > 0) {
            return String.format("%dh %dm %ds", hours, minutes % 60, seconds % 60);
        } else if (minutes > 0) {
            return String.format("%dm %ds", minutes, seconds % 60);
        }
        return String.format("%ds", seconds);
    }
    
    // ADD THIS METHOD - fixes the compilation error
    public String getFormattedDuration() {
        if (totalDuration <= 0) return "0s";
        int hours = (int) (totalDuration / 3600);
        int minutes = (int) ((totalDuration % 3600) / 60);
        int seconds = (int) (totalDuration % 60);
        
        if (hours > 0) {
            return String.format("%d:%02d:%02d", hours, minutes, seconds);
        }
        return String.format("%d:%02d", minutes, seconds);
    }
}