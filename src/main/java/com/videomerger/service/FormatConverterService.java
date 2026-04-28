// src/main/java/com/videomerger/service/FormatConverterService.java
package com.videomerger.service;

import com.videomerger.model.VideoFile;
import com.videomerger.util.FFmpegUtil;
import com.videomerger.util.FileUtil;

import java.io.*;
import java.util.*;
import java.util.logging.Logger;

public class FormatConverterService {
    
    private static final Logger LOGGER = Logger.getLogger(FormatConverterService.class.getName());
    
    // Quality settings for perfect sync
    private static final String HIGH_QUALITY_CRF = "23";
    private static final String PRESET = "veryfast";  // Balanced for quality and speed
    
    /**
     * Analyzes videos and determines what conversion is needed
     * Converts for resolution, framerate, AND codec mismatches
     */
    public List<ConversionTask> analyzeAndPlanConversion(List<VideoFile> videos) {
        List<ConversionTask> tasks = new ArrayList<>();
        
        if (videos.size() < 2) return tasks;
        
        // Detect target standards (largest resolution, highest framerate)
        String targetCodec = detectTargetCodec(videos);
        int targetWidth = detectTargetWidth(videos);
        int targetHeight = detectTargetHeight(videos);
        double targetFramerate = detectTargetFramerate(videos);
        
        LOGGER.info("Target standards for conversion:");
        LOGGER.info("  - Resolution: " + targetWidth + "x" + targetHeight);
        LOGGER.info("  - Framerate: " + targetFramerate + " fps");
        LOGGER.info("  - Codec: " + targetCodec);
        
        for (VideoFile video : videos) {
            ConversionTask task = new ConversionTask();
            task.video = video;
            task.needsResolutionScale = false;
            task.needsFramerateAdjust = false;
            task.needsCodecConvert = false;
            
            int videoWidth = video.getWidth();
            int videoHeight = video.getHeight();
            double videoFramerate = video.getFramerate();
            String videoCodec = video.getCodec();
            
            // Check if resolution needs scaling
            if (videoWidth != targetWidth || videoHeight != targetHeight) {
                task.needsResolutionScale = true;
                // Calculate dimensions preserving aspect ratio
                double sourceAspect = (double) videoWidth / videoHeight;
                double targetAspect = (double) targetWidth / targetHeight;
                
                if (sourceAspect > targetAspect) {
                    task.targetWidth = targetWidth;
                    task.targetHeight = (int) Math.round(targetWidth / sourceAspect);
                } else {
                    task.targetHeight = targetHeight;
                    task.targetWidth = (int) Math.round(targetHeight * sourceAspect);
                }
                // Ensure dimensions are even (required for H.264)
                task.targetWidth = (task.targetWidth / 2) * 2;
                task.targetHeight = (task.targetHeight / 2) * 2;
                LOGGER.info("  - " + video.getOriginalFileName() + " needs scaling: " + videoWidth + "x" + videoHeight + " -> " + task.targetWidth + "x" + task.targetHeight);
            }
            
            // Check if framerate needs adjustment
            if (Math.abs(videoFramerate - targetFramerate) > 0.5) {
                task.needsFramerateAdjust = true;
                task.targetFramerate = targetFramerate;
                LOGGER.info("  - " + video.getOriginalFileName() + " needs framerate adjust: " + videoFramerate + " -> " + targetFramerate + " fps");
            }
            
            // Check if codec needs conversion
            if (videoCodec != null && !videoCodec.equalsIgnoreCase(targetCodec)) {
                task.needsCodecConvert = true;
                task.targetCodec = targetCodec;
                LOGGER.info("  - " + video.getOriginalFileName() + " needs codec conversion: " + videoCodec + " -> " + targetCodec);
            }
            
            if (task.needsResolutionScale || task.needsFramerateAdjust || task.needsCodecConvert) {
                tasks.add(task);
            } else {
                LOGGER.info("  - " + video.getOriginalFileName() + " is already compatible");
            }
        }
        
        return tasks;
    }
    
    private String detectTargetCodec(List<VideoFile> videos) {
        // Prefer H.264 as it's most compatible
        for (VideoFile video : videos) {
            String codec = video.getCodec();
            if (codec != null && codec.toLowerCase().contains("h264")) {
                return "h264";
            }
        }
        return "h264";
    }
    
    private int detectTargetWidth(List<VideoFile> videos) {
        int maxWidth = 0;
        for (VideoFile video : videos) {
            int width = video.getWidth();
            if (width > 0 && width > maxWidth) {
                maxWidth = width;
            }
        }
        if (maxWidth == 0) maxWidth = 1280;
        // Cap at 1920 for performance
        if (maxWidth > 1920) maxWidth = 1920;
        return (maxWidth / 2) * 2;
    }
    
    private int detectTargetHeight(List<VideoFile> videos) {
        int maxHeight = 0;
        for (VideoFile video : videos) {
            int height = video.getHeight();
            if (height > 0 && height > maxHeight) {
                maxHeight = height;
            }
        }
        if (maxHeight == 0) maxHeight = 720;
        // Cap at 1080 for performance
        if (maxHeight > 1080) maxHeight = 1080;
        return (maxHeight / 2) * 2;
    }
    
    private double detectTargetFramerate(List<VideoFile> videos) {
        // Use the highest framerate for smooth playback
        double highestFramerate = 0;
        for (VideoFile video : videos) {
            double framerate = video.getFramerate();
            if (framerate > 0 && framerate > highestFramerate) {
                highestFramerate = framerate;
            }
        }
        
        // Check if all videos have same framerate
        boolean allSame = true;
        double firstFramerate = videos.get(0).getFramerate();
        for (VideoFile video : videos) {
            if (Math.abs(video.getFramerate() - firstFramerate) > 0.5) {
                allSame = false;
                break;
            }
        }
        
        if (allSame && firstFramerate > 0) {
            LOGGER.info("All videos have same framerate: " + firstFramerate + " fps");
            return firstFramerate;
        }
        
        LOGGER.info("Using highest framerate: " + highestFramerate + " fps");
        return highestFramerate > 0 ? highestFramerate : 30.0;
    }
    
    /**
     * Convert video to target format - ensures perfect audio/video sync
     */
    public String convertVideo(VideoFile video, ConversionTask task) throws Exception {
        String inputPath = video.getFilePath();
        String outputPath = FileUtil.getTempDir() + "/converted_" + UUID.randomUUID().toString() + ".mp4";
        
        LOGGER.info("Converting video: " + video.getOriginalFileName());
        LOGGER.info("  - Resolution scale: " + (task.needsResolutionScale ? "yes (" + task.targetWidth + "x" + task.targetHeight + ")" : "no"));
        LOGGER.info("  - Framerate adjust: " + (task.needsFramerateAdjust ? "yes (" + task.targetFramerate + " fps)" : "no"));
        LOGGER.info("  - Codec convert: " + (task.needsCodecConvert ? "yes" : "no"));
        
        List<String> command = new ArrayList<>();
        command.add(FFmpegUtil.getFFmpegPathStatic());
        command.add("-i");
        command.add(inputPath);
        command.add("-threads");
        command.add("2");
        
        // Build video filters
        List<String> filters = new ArrayList<>();
        
        // Scale filter (preserve aspect ratio, add padding)
        if (task.needsResolutionScale) {
            String scaleFilter = "scale=" + task.targetWidth + ":" + task.targetHeight + 
                                 ":force_original_aspect_ratio=decrease";
            String padFilter = "pad=" + task.targetWidth + ":" + task.targetHeight + 
                               ":(ow-iw)/2:(oh-ih)/2";
            filters.add(scaleFilter);
            filters.add(padFilter);
        }
        
        // Framerate filter
        if (task.needsFramerateAdjust) {
            filters.add("fps=" + task.targetFramerate);
        }
        
        if (!filters.isEmpty()) {
            command.add("-vf");
            command.add(String.join(",", filters));
        }
        
        // Video encoding
        command.add("-c:v");
        command.add("libx264");
        command.add("-crf");
        command.add(HIGH_QUALITY_CRF);
        command.add("-preset");
        command.add(PRESET);
        command.add("-pix_fmt");
        command.add("yuv420p");
        
        // Audio encoding (re-encode to ensure sync)
        command.add("-c:a");
        command.add("aac");
        command.add("-b:a");
        command.add("128k");
        command.add("-ar");
        command.add("48000");  // Standard sample rate
        
        // Ensure perfect sync
        command.add("-async");
        command.add("1");
        command.add("-vsync");
        command.add("1");
        
        command.add("-max_muxing_queue_size");
        command.add("1024");
        command.add("-movflags");
        command.add("+faststart");
        command.add("-y");
        command.add(outputPath);
        
        LOGGER.info("  - FFmpeg command: " + String.join(" ", command));
        
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();
        
        // Read output for debugging
        StringBuilder ffmpegOutput = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                ffmpegOutput.append(line).append("\n");
                if (line.contains("error") || line.contains("Error")) {
                    LOGGER.warning("FFmpeg: " + line);
                }
                if (line.contains("frame=") && line.contains("speed=")) {
                    // Progress indicator
                    int frameIndex = line.indexOf("frame=");
                    int speedIndex = line.indexOf("speed=");
                    if (frameIndex >= 0 && speedIndex >= 0) {
                        String progress = line.substring(frameIndex, speedIndex + 15);
                        LOGGER.fine("Progress: " + progress);
                    }
                }
            }
        }
        
        int exitCode = process.waitFor();
        
        if (exitCode == 0 && new File(outputPath).exists() && new File(outputPath).length() > 0) {
            long originalSize = new File(inputPath).length();
            long convertedSize = new File(outputPath).length();
            LOGGER.info("Conversion successful! Original: " + originalSize + " bytes, Converted: " + convertedSize + " bytes");
            return outputPath;
        } else {
            LOGGER.severe("FFmpeg conversion failed. Exit code: " + exitCode);
            LOGGER.severe("FFmpeg output: " + ffmpegOutput.toString());
            throw new Exception("FFmpeg conversion failed for: " + video.getOriginalFileName());
        }
    }
    
    /**
     * Main method to prepare all videos for merging
     * Converts all videos to common format for perfect sync
     */
    public List<String> prepareVideosForMerge(List<VideoFile> videos, MergeCallback callback) throws Exception {
        List<ConversionTask> tasks = analyzeAndPlanConversion(videos);
        
        if (tasks.isEmpty()) {
            LOGGER.info("All videos are already compatible (same resolution, framerate, codec)");
            List<String> paths = new ArrayList<>();
            for (VideoFile video : videos) {
                paths.add(video.getFilePath());
            }
            return paths;
        }
        
        LOGGER.info("Converting " + tasks.size() + " videos to common format for perfect sync...");
        LOGGER.info("This may take 1-3 minutes depending on video sizes");
        
        if (callback != null) {
            callback.onConversionNeeded(tasks.size());
        }
        
        List<String> convertedPaths = new ArrayList<>();
        int completed = 0;
        
        for (VideoFile video : videos) {
            // Find if this video needs conversion
            ConversionTask task = null;
            for (ConversionTask t : tasks) {
                if (t.video.getId().equals(video.getId())) {
                    task = t;
                    break;
                }
            }
            
            if (task != null) {
                if (callback != null) {
                    callback.onConversionProgress(video.getOriginalFileName(), completed + 1, tasks.size());
                }
                String convertedPath = convertVideo(video, task);
                convertedPaths.add(convertedPath);
                completed++;
            } else {
                // No conversion needed for this video
                convertedPaths.add(video.getFilePath());
                LOGGER.info("No conversion needed for: " + video.getOriginalFileName());
            }
        }
        
        if (callback != null) {
            callback.onConversionComplete();
        }
        
        return convertedPaths;
    }
    
    public static class ConversionTask {
        public VideoFile video;
        public boolean needsResolutionScale;
        public boolean needsFramerateAdjust;
        public boolean needsCodecConvert;
        public int targetWidth;
        public int targetHeight;
        public double targetFramerate;
        public String targetCodec;
    }
    
    public interface MergeCallback {
        void onConversionNeeded(int videoCount);
        void onConversionProgress(String fileName, int current, int total);
        void onConversionComplete();
    }
}