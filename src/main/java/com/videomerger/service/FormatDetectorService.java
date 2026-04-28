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
                String codec = (String) videoInfo.get("codec");
                // Normalize codec names
                if (codec != null) {
                    codec = codec.toLowerCase();
                    if (codec.contains("h264") || codec.contains("avc1")) {
                        codec = "h264";
                    } else if (codec.contains("h265") || codec.contains("hevc")) {
                        codec = "h265";
                    } else if (codec.contains("vp9")) {
                        codec = "vp9";
                    } else if (codec.contains("vp8")) {
                        codec = "vp8";
                    }
                    video.setCodec(codec);
                }
            }
            
            LOGGER.info("Analyzed video: " + video.getOriginalFileName() + 
                       " - " + video.getWidth() + "x" + video.getHeight() + 
                       ", " + video.getDuration() + "s, " + video.getFramerate() + "fps, " + video.getCodec());
                       
        } catch (Exception e) {
            LOGGER.severe("Error analyzing video: " + e.getMessage());
            // Set default values to avoid null pointer
            video.setWidth(0);
            video.setHeight(0);
            video.setFramerate(30.0);
            video.setCodec("unknown");
        }
    }
    
    public boolean areCompatible(VideoFile video1, VideoFile video2) {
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
        
        if (video1.getCodec() != null && video2.getCodec() != null && 
            !video1.getCodec().equalsIgnoreCase(video2.getCodec())) {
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
        
        if (video1.getCodec() != null && video2.getCodec() != null && 
            !video1.getCodec().equalsIgnoreCase(video2.getCodec())) {
            warnings.append("Codec mismatch. ");
        }
        
        return warnings.length() > 0 ? warnings.toString() : null;
    }
}