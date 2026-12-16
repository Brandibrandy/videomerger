// src/main/java/com/videomerger/service/FormatDetectorService.java
package com.videomerger.service;

import com.videomerger.model.VideoFile;
import com.videomerger.util.FFmpegUtil;
import java.io.IOException;
import java.util.Map;
import java.util.logging.Logger;

public class FormatDetectorService {
    
    private static final Logger LOGGER = Logger.getLogger(FormatDetectorService.class.getName());
    
    public void analyzeVideo(VideoFile video) {
        try {
            Map<String, Object> videoInfo = FFmpegUtil.getVideoInfo(video.getFilePath());
            
            // Set duration
            if (videoInfo.containsKey("duration")) {
                video.setDuration((Double) videoInfo.get("duration"));
            }
            video.setHasAudio(Boolean.TRUE.equals(videoInfo.get("hasAudio")));
            
            // Set width with validation
            if (videoInfo.containsKey("width")) {
                int width = (Integer) videoInfo.get("width");
                if (width > 0 && width <= 7680) {
                    video.setWidth(width);
                } else {
                    LOGGER.log(java.util.logging.Level.WARNING,
                            "Invalid width detected: {0}, using default 1280", width);
                    video.setWidth(1280);
                }
            } else {
                video.setWidth(1280);
            }
            
            // Set height with validation
            if (videoInfo.containsKey("height")) {
                int height = (Integer) videoInfo.get("height");
                if (height > 0 && height <= 4320) {
                    video.setHeight(height);
                } else {
                    LOGGER.log(java.util.logging.Level.WARNING,
                            "Invalid height detected: {0}, using default 720", height);
                    video.setHeight(720);
                }
            } else {
                video.setHeight(720);
            }
            
            // Set framerate with validation
            if (videoInfo.containsKey("framerate")) {
                double framerate = (Double) videoInfo.get("framerate");
                if (framerate > 0 && framerate <= 240) {
                    video.setFramerate(framerate);
                } else {
                    video.setFramerate(30.0);
                }
            } else {
                video.setFramerate(30.0);
            }
            
            // Set codec with normalization
            if (videoInfo.containsKey("codec")) {
                String codec = (String) videoInfo.get("codec");
                if (codec != null && !codec.isEmpty()) {
                    codec = codec.toLowerCase();
                    if (codec.contains("h264") || codec.contains("avc1")) {
                        codec = "h264";
                    } else if (codec.contains("h265") || codec.contains("hevc")) {
                        codec = "h265";
                    } else if (codec.contains("vp9")) {
                        codec = "vp9";
                    } else if (codec.contains("vp8")) {
                        codec = "vp8";
                    } else {
                        codec = "h264";
                    }
                    video.setCodec(codec);
                } else {
                    video.setCodec("h264");
                }
            } else {
                video.setCodec("h264");
            }
            
                LOGGER.log(java.util.logging.Level.INFO,
                    "Analyzed video: {0} - {1}x{2}, {3}s, {4}fps, {5}",
                    new Object[] {video.getOriginalFileName(), video.getWidth(), video.getHeight(),
                        video.getDuration(), video.getFramerate(), video.getCodec()});
                       
        } catch (IOException | InterruptedException | RuntimeException e) {
            LOGGER.log(java.util.logging.Level.SEVERE, "Error analyzing video: {0}", e.getMessage());
            // Set safe defaults on error
            video.setWidth(1280);
            video.setHeight(720);
            video.setFramerate(30.0);
            video.setCodec("h264");
            video.setDuration(0.0);
            video.setHasAudio(false);
        }
    }
    
    public boolean areCompatible(VideoFile video1, VideoFile video2) {
        boolean compatible = true;
        
        if (video1.getWidth() != video2.getWidth() || video1.getHeight() != video2.getHeight()) {
            LOGGER.log(java.util.logging.Level.WARNING,
                    "Resolution mismatch: {0}x{1} vs {2}x{3}",
                    new Object[] {video1.getWidth(), video1.getHeight(),
                        video2.getWidth(), video2.getHeight()});
            compatible = false;
        }
        
        if (Math.abs(video1.getFramerate() - video2.getFramerate()) > 0.1) {
            LOGGER.log(java.util.logging.Level.WARNING,
                    "Framerate mismatch: {0} vs {1}",
                    new Object[] {video1.getFramerate(), video2.getFramerate()});
            compatible = false;
        }
        
        if (video1.getCodec() != null && video2.getCodec() != null && 
            !video1.getCodec().equalsIgnoreCase(video2.getCodec())) {
            LOGGER.log(java.util.logging.Level.WARNING,
                    "Codec mismatch: {0} vs {1}",
                    new Object[] {video1.getCodec(), video2.getCodec()});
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