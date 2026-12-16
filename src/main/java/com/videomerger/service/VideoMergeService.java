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
                performMerge(mergeRequest, videos, callback);
            } catch (Exception e) {
                LOGGER.severe(() -> "Merge failed: " + e.getMessage());
                mergeRequest.setStatus("FAILED");
                mergeRequest.setErrorMessage(e.getMessage());
                mergeRequest.setEndTime(System.currentTimeMillis());
                if (mergeRequest.getOutputFilePath() != null) {
                    FileUtil.deleteFile(mergeRequest.getOutputFilePath());
                }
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
                performMerge(mergeRequest, orderedVideos, callback);
            } catch (Exception e) {
                LOGGER.severe(() -> "Merge failed: " + e.getMessage());
                mergeRequest.setStatus("FAILED");
                mergeRequest.setErrorMessage(e.getMessage());
                mergeRequest.setEndTime(System.currentTimeMillis());
                if (mergeRequest.getOutputFilePath() != null) {
                    FileUtil.deleteFile(mergeRequest.getOutputFilePath());
                }
                if (callback != null) {
                    callback.onError(e.getMessage());
                }
            }
        });
        
        return mergeRequest.getMergeId();
    }
    
    private void performMerge(MergeRequest mergeRequest, List<VideoFile> videos, MergeCallback callback)
            throws Exception {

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
        
        boolean success = FFmpegUtil.mergeVideos(videos, outputPath, new FFmpegUtil.ProgressCallback() {
            @Override
            public void onProgress(String progress) {
                int calculatedProgress = calculateProgress(progress, mergeRequest.getTotalDuration());
                mergeRequest.setProgress(calculatedProgress);
                if (callback != null) {
                    callback.onProgress(calculatedProgress);
                }
            }
        });
        
        if (success && new File(outputPath).isFile() && new File(outputPath).length() > 0) {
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
            FileUtil.deleteFile(outputPath);
            mergeRequest.setStatus("FAILED");
            mergeRequest.setErrorMessage("FFmpeg could not create the merged MP4. Check that the input clips are playable and FFmpeg is installed.");
            mergeRequest.setEndTime(System.currentTimeMillis());
            if (callback != null) {
                callback.onError(mergeRequest.getErrorMessage());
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