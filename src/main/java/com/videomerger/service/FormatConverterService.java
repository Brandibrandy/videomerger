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
    
    private static final String PRESET = "ultrafast";
    
    /**
     * Analyzes videos and determines what conversion is needed
     * ONLY converts for codec mismatches - preserves resolution and framerate
     */
    public List<ConversionTask> analyzeAndPlanConversion(List<VideoFile> videos) {
        List<ConversionTask> tasks = new ArrayList<>();
        
        if (videos.size() < 2) return tasks;
        
        String targetCodec = detectTargetCodec(videos);
        
        LOGGER.info("Target codec: " + targetCodec);
        LOGGER.info("Note: Resolution and framerate differences will be preserved (no conversion)");
        
        for (VideoFile video : videos) {
            ConversionTask task = new ConversionTask();
            task.video = video;
            task.needsConversion = false;
            
            String videoCodec = video.getCodec();
            
            // ONLY convert for codec mismatch - resolution and framerate are preserved
            if (videoCodec != null && !videoCodec.equalsIgnoreCase(targetCodec)) {
                task.needsConversion = true;
                task.targetCodec = targetCodec;
                task.reason = "Codec mismatch: " + videoCodec + " -> " + targetCodec;
                tasks.add(task);
                LOGGER.info("Video needs codec conversion: " + video.getOriginalFileName() + " - " + task.reason);
            } else {
                LOGGER.info("Video is compatible (keeping original resolution/framerate): " + video.getOriginalFileName());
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
    
    /**
     * Convert video codec only - preserves resolution, framerate, and audio
     * Does NOT re-encode audio (copies as-is to maintain quality)
     */
    public String convertVideo(VideoFile video, ConversionTask task) throws Exception {
        String inputPath = video.getFilePath();
        String outputPath = FileUtil.getTempDir() + "/converted_" + UUID.randomUUID().toString() + ".mp4";
        
        LOGGER.info("Converting codec for: " + video.getOriginalFileName());
        LOGGER.info("  - Original codec: " + video.getCodec());
        LOGGER.info("  - Target codec: " + task.targetCodec);
        LOGGER.info("  - Preserving resolution: " + video.getWidth() + "x" + video.getHeight());
        LOGGER.info("  - Preserving framerate: " + video.getFramerate() + "fps");
        
        List<String> command = new ArrayList<>();
        command.add(FFmpegUtil.getFFmpegPathStatic());
        command.add("-i");
        command.add(inputPath);
        command.add("-threads");
        command.add("2");
        
        // Copy video stream but re-encode codec (preserves resolution/framerate)
        command.add("-c:v");
        command.add("libx264");
        command.add("-crf");
        command.add("23");
        command.add("-preset");
        command.add(PRESET);
        
        // Copy audio as-is (lossless, preserves sync)
        command.add("-c:a");
        command.add("copy");
        
        // Preserve timestamps to maintain audio/video sync
        command.add("-copyts");
        command.add("-start_at_zero");
        
        command.add("-max_muxing_queue_size");
        command.add("1024");
        command.add("-movflags");
        command.add("+faststart");
        command.add("-y");
        command.add(outputPath);
        
        LOGGER.info("  - Command: " + String.join(" ", command));
        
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
                if (line.contains("frame=") && (line.contains("fps=") || line.contains("speed="))) {
                    // Progress indicator
                    if (line.contains("speed=")) {
                        String speed = line.substring(line.indexOf("speed="));
                        LOGGER.fine("Progress: " + speed);
                    }
                }
            }
        }
        
        int exitCode = process.waitFor();
        
        if (exitCode == 0 && new File(outputPath).exists() && new File(outputPath).length() > 0) {
            long originalSize = new File(inputPath).length();
            long convertedSize = new File(outputPath).length();
            LOGGER.info("Conversion successful! Original size: " + originalSize + " bytes, Converted: " + convertedSize + " bytes");
            return outputPath;
        } else {
            LOGGER.severe("FFmpeg conversion failed. Exit code: " + exitCode);
            LOGGER.severe("FFmpeg output: " + ffmpegOutput.toString());
            // If conversion fails, use original file
            LOGGER.warning("Using original file instead");
            return inputPath;
        }
    }
    
    /**
     * Main method to prepare all videos for merging
     * Returns list of file paths (original or converted)
     * Preserves original resolution and framerate for all videos
     */
    public List<String> prepareVideosForMerge(List<VideoFile> videos, MergeCallback callback) throws Exception {
        List<ConversionTask> tasks = analyzeAndPlanConversion(videos);
        
        if (tasks.isEmpty()) {
            LOGGER.info("No conversion needed - all videos have compatible codecs");
            LOGGER.info("Each video will keep its original resolution and framerate during merge");
            List<String> paths = new ArrayList<>();
            for (VideoFile video : videos) {
                paths.add(video.getFilePath());
                LOGGER.info("  - " + video.getOriginalFileName() + " (" + video.getWidth() + "x" + video.getHeight() + ", " + video.getFramerate() + "fps)");
            }
            return paths;
        }
        
        LOGGER.info("Converting " + tasks.size() + " videos for codec compatibility...");
        LOGGER.info("Resolution and framerate will be preserved for all videos");
        
        if (callback != null) {
            callback.onConversionNeeded(tasks.size());
        }
        
        List<String> convertedPaths = new ArrayList<>();
        int completed = 0;
        
        for (VideoFile video : videos) {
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
                convertedPaths.add(video.getFilePath());
                LOGGER.info("Keeping original: " + video.getOriginalFileName() + " (" + video.getWidth() + "x" + video.getHeight() + ", " + video.getFramerate() + "fps)");
            }
        }
        
        if (callback != null) {
            callback.onConversionComplete();
        }
        
        return convertedPaths;
    }
    
    public static class ConversionTask {
        public VideoFile video;
        public String reason;
        public boolean needsConversion;
        public String targetCodec;
    }
    
    public interface MergeCallback {
        void onConversionNeeded(int videoCount);
        void onConversionProgress(String fileName, int current, int total);
        void onConversionComplete();
    }
}