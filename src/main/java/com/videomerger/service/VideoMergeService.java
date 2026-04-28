package com.videomerger.service;

import com.videomerger.model.MergeRequest;
import com.videomerger.model.VideoFile;
import com.videomerger.util.FFmpegUtil;
import com.videomerger.util.FileUtil;

import java.io.File;
import java.util.*;
import java.util.concurrent.*;
import java.util.logging.Logger;

public class VideoMergeService {
    
    private static final Logger LOGGER = Logger.getLogger(VideoMergeService.class.getName());
    private static final ExecutorService executorService = Executors.newCachedThreadPool();
    private static final Map<String, MergeRequest> activeMerges = new ConcurrentHashMap<>();
    private static final Map<String, List<VideoFile>> sessionVideos = new ConcurrentHashMap<>();
    private FormatConverterService converter = new FormatConverterService();
    
    public String addVideo(String sessionId, VideoFile video) {
        sessionVideos.computeIfAbsent(sessionId, k -> new ArrayList<>());
        sessionVideos.get(sessionId).add(video);
        return video.getId();
    }
    
    public List<VideoFile> getSessionVideos(String sessionId) {
        return sessionVideos.getOrDefault(sessionId, new ArrayList<>());
    }
    
    public boolean removeVideo(String sessionId, String videoId) {
        List<VideoFile> videos = sessionVideos.get(sessionId);
        if (videos != null) {
            return videos.removeIf(v -> v.getId().equals(videoId));
        }
        return false;
    }
    
    public void clearSession(String sessionId) {
        List<VideoFile> videos = sessionVideos.remove(sessionId);
        if (videos != null) {
            for (VideoFile video : videos) {
                FileUtil.deleteFile(video.getFilePath());
            }
        }
    }
    
    public String startMerge(String sessionId, String outputFileName, MergeCallback callback) {
        List<VideoFile> videos = sessionVideos.get(sessionId);
        if (videos == null || videos.isEmpty()) {
            throw new IllegalStateException("No videos to merge");
        }
        
        MergeRequest mergeRequest = new MergeRequest();
        for (VideoFile video : videos) {
            mergeRequest.addVideoId(video.getId());
        }
        mergeRequest.setOutputFileName(outputFileName);
        mergeRequest.setStatus("PROCESSING");
        
        // Calculate total duration
        double totalDuration = videos.stream().mapToDouble(VideoFile::getDuration).sum();
        mergeRequest.setTotalDuration(totalDuration);
        
        activeMerges.put(mergeRequest.getMergeId(), mergeRequest);
        
        // Start merge in background
        executorService.submit(() -> {
            try {
                performMergeWithConversion(mergeRequest, videos, callback);
            } catch (Exception e) {
                LOGGER.severe("Merge failed: " + e.getMessage());
                mergeRequest.setStatus("FAILED");
                mergeRequest.setErrorMessage(e.getMessage());
                if (callback != null) {
                    callback.onError(e.getMessage());
                }
            }
        });
        
        return mergeRequest.getMergeId();
    }
    
    // NEW METHOD: Start merge with custom order (for drag-and-drop reordering)
    public String startMergeWithOrder(String sessionId, List<VideoFile> orderedVideos, String outputFileName, MergeCallback callback) {
        if (orderedVideos == null || orderedVideos.isEmpty()) {
            throw new IllegalStateException("No videos to merge");
        }
        
        MergeRequest mergeRequest = new MergeRequest();
        for (VideoFile video : orderedVideos) {
            mergeRequest.addVideoId(video.getId());
        }
        mergeRequest.setOutputFileName(outputFileName);
        mergeRequest.setStatus("PROCESSING");
        
        // Calculate total duration
        double totalDuration = orderedVideos.stream().mapToDouble(VideoFile::getDuration).sum();
        mergeRequest.setTotalDuration(totalDuration);
        
        activeMerges.put(mergeRequest.getMergeId(), mergeRequest);
        
        // Start merge in background with ordered videos
        executorService.submit(() -> {
            try {
                performMergeWithConversion(mergeRequest, orderedVideos, callback);
            } catch (Exception e) {
                LOGGER.severe("Merge failed: " + e.getMessage());
                mergeRequest.setStatus("FAILED");
                mergeRequest.setErrorMessage(e.getMessage());
                if (callback != null) {
                    callback.onError(e.getMessage());
                }
            }
        });
        
        return mergeRequest.getMergeId();
    }
    
    /**
     * Perform merge with automatic format conversion for incompatible videos
     * This method handles resolution, codec, and framerate mismatches
     */
    private void performMergeWithConversion(MergeRequest mergeRequest, List<VideoFile> videos, MergeCallback callback) 
            throws Exception {
        
        // First, analyze and convert incompatible videos
        List<String> convertedPaths = converter.prepareVideosForMerge(videos, new FormatConverterService.MergeCallback() {
            @Override
            public void onConversionNeeded(int videoCount) {
                LOGGER.info("Conversion needed for " + videoCount + " videos");
                if (callback != null) {
                    callback.onProgress(-1); // Special value indicates conversion phase
                }
            }
            
            @Override
            public void onConversionProgress(String fileName, int current, int total) {
                LOGGER.info("Converting: " + fileName + " (" + current + "/" + total + ")");
                if (callback != null) {
                    callback.onProgress(0);
                }
            }
            
            @Override
            public void onConversionComplete() {
                LOGGER.info("All conversions complete");
            }
        });
        
        String outputPath = FileUtil.getOutputDir() + "/" + 
                           mergeRequest.getMergeId() + "_" + 
                           sanitizeFileName(mergeRequest.getOutputFileName()) + ".mp4";
        
        mergeRequest.setOutputFilePath(outputPath);
        
        // Log the order of videos being merged
        StringBuilder orderLog = new StringBuilder("Merging in order: ");
        for (int i = 0; i < videos.size(); i++) {
            if (i > 0) orderLog.append(" -> ");
            orderLog.append(videos.get(i).getOriginalFileName());
        }
        LOGGER.info(orderLog.toString());
        
        if (callback != null) {
            callback.onStart();
        }
        
        // Perform the merge with converted paths
        boolean success = FFmpegUtil.mergeVideos(convertedPaths, outputPath, new FFmpegUtil.ProgressCallback() {
            @Override
            public void onProgress(String progress) {
                int calculatedProgress = calculateProgress(progress, mergeRequest.getTotalDuration());
                mergeRequest.setProgress(calculatedProgress);
                if (callback != null) {
                    callback.onProgress(calculatedProgress);
                }
            }
        });
        
        if (success) {
            long outputSize = FileUtil.getFileSize(outputPath);
            mergeRequest.setOutputSize(outputSize);
            mergeRequest.setStatus("COMPLETED");
            mergeRequest.setProgress(100);
            mergeRequest.setEndTime(System.currentTimeMillis());
            
            LOGGER.info("Merge completed successfully. Output size: " + outputSize + " bytes");
            
            if (callback != null) {
                callback.onComplete(mergeRequest.getMergeId(), outputPath);
            }
        } else {
            mergeRequest.setStatus("FAILED");
            mergeRequest.setErrorMessage("FFmpeg merge failed");
            if (callback != null) {
                callback.onError("FFmpeg merge failed");
            }
        }
        
        // Clean up converted files
        for (String path : convertedPaths) {
            if (path.contains("/converted_")) {
                FileUtil.deleteFile(path);
                LOGGER.info("Cleaned up converted file: " + path);
            }
        }
    }
    
    private int calculateProgress(String timeInfo, double totalDuration) {
        // Parse time from format like "00:01:23.45"
        try {
            if (timeInfo == null || timeInfo.isEmpty()) {
                return 0;
            }
            
            String[] parts = timeInfo.split(":");
            if (parts.length == 3) {
                double hours = Double.parseDouble(parts[0]);
                double minutes = Double.parseDouble(parts[1]);
                double seconds = Double.parseDouble(parts[2]);
                double currentTime = hours * 3600 + minutes * 60 + seconds;
                
                if (totalDuration > 0 && currentTime > 0) {
                    int progress = (int) ((currentTime / totalDuration) * 100);
                    return Math.min(progress, 99); // Cap at 99 until complete
                }
            }
        } catch (Exception e) {
            // Parse error, ignore
        }
        return 0;
    }
    
    private String sanitizeFileName(String fileName) {
        return fileName.replaceAll("[^a-zA-Z0-9.-]", "_");
    }
    
    public MergeRequest getMergeStatus(String mergeId) {
        return activeMerges.get(mergeId);
    }
    
    public void cleanupOldMerges(long maxAgeMillis) {
        long now = System.currentTimeMillis();
        activeMerges.entrySet().removeIf(entry -> {
            MergeRequest merge = entry.getValue();
            if (merge.getStatus().equals("COMPLETED") || merge.getStatus().equals("FAILED")) {
                if (now - merge.getEndTime() > maxAgeMillis) {
                    // Delete output file
                    if (merge.getOutputFilePath() != null) {
                        FileUtil.deleteFile(merge.getOutputFilePath());
                    }
                    return true;
                }
            }
            return false;
        });
        
        // Clean up old session files
        FileUtil.cleanupOldFiles(maxAgeMillis);
    }
    
    // Callback interface for merge progress
    public interface MergeCallback {
        void onStart();
        void onProgress(int progress);
        void onComplete(String mergeId, String outputPath);
        void onError(String error);
    }
}