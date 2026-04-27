// src/main/java/com/videomerger/service/FormatDetectorService.java
package com.videomerger.service;

import com.videomerger.model.VideoFile;
import com.videomerger.util.FFmpegUtil;
import java.util.Map;
import java.util.logging.Logger;

public class FormatDetectorService {
    
    private static final Logger LOGGER = Logger.getLogger(FormatDetectorService.class.getName());
    
    public void analyzeVideo(VideoFile video) {
        try {
            Map<String, Object> videoInfo = FFmpegUtil.getVideoInfo(video.getFilePath());
            
            if (videoInfo.containsKey("duration")) {
                video.setDuration((Double) videoInfo.get("duration"));
            }
            if (videoInfo.containsKey("width")) {
                video.setWidth((Integer) videoInfo.get("width"));
            }
            if (videoInfo.containsKey("height")) {
                video.setHeight((Integer) videoInfo.get("height"));
            }
            if (videoInfo.containsKey("framerate")) {
                video.setFramerate((Double) videoInfo.get("framerate"));
            }
            if (videoInfo.containsKey("codec")) {
                video.setCodec((String) videoInfo.get("codec"));
            }
            
            LOGGER.info("Analyzed video: " + video.getOriginalFileName() + 
                       " - " + video.getWidth() + "x" + video.getHeight() + 
                       ", " + video.getDuration() + "s");
                       
        } catch (Exception e) {
            LOGGER.severe("Error analyzing video: " + e.getMessage());
        }
    }
    
    public boolean areCompatible(VideoFile video1, VideoFile video2) {
        // Check if videos have similar properties for lossless merge
        boolean compatible = true;
        
        if (video1.getWidth() != video2.getWidth() || video1.getHeight() != video2.getHeight()) {
            LOGGER.warning("Resolution mismatch: " + video1.getWidth() + "x" + video1.getHeight() + 
                          " vs " + video2.getWidth() + "x" + video2.getHeight());
            compatible = false;
        }
        
        if (Math.abs(video1.getFramerate() - video2.getFramerate()) > 0.1) {
            LOGGER.warning("Framerate mismatch: " + video1.getFramerate() + " vs " + video2.getFramerate());
            compatible = false;
        }
        
        if (!video1.getCodec().equalsIgnoreCase(video2.getCodec())) {
            LOGGER.warning("Codec mismatch: " + video1.getCodec() + " vs " + video2.getCodec());
            compatible = false;
        }
        
        return compatible;
    }
    
    public String getMergeCompatibilityWarning(VideoFile video1, VideoFile video2) {
        StringBuilder warnings = new StringBuilder();
        
        if (video1.getWidth() != video2.getWidth() || video1.getHeight() != video2.getHeight()) {
            warnings.append("Resolution mismatch. ");
        }
        
        if (Math.abs(video1.getFramerate() - video2.getFramerate()) > 0.1) {
            warnings.append("Framerate mismatch. ");
        }
        
        if (!video1.getCodec().equalsIgnoreCase(video2.getCodec())) {
            warnings.append("Codec mismatch. ");
        }
        
        return warnings.length() > 0 ? warnings.toString() : null;
    }
}