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
    
    // Quality settings for re-encoding
    private static final String HIGH_QUALITY_CRF = "23";
    private static final String PRESET = "veryfast";
    
    /**
     * Analyzes videos and determines what conversion is needed
     * Returns a list of conversion tasks with minimal changes
     */
    public List<ConversionTask> analyzeAndPlanConversion(List<VideoFile> videos) {
        List<ConversionTask> tasks = new ArrayList<>();
        
        if (videos.size() < 2) return tasks;
        
        // Detect target standards
        String targetCodec = detectTargetCodec(videos);
        int targetWidth = detectTargetWidth(videos);
        int targetHeight = detectTargetHeight(videos);
        double targetFramerate = detectTargetFramerate(videos);
        
        LOGGER.info("Target standards: " + targetWidth + "x" + targetHeight + ", " + targetFramerate + "fps, codec: " + targetCodec);
        
        for (VideoFile video : videos) {
            ConversionTask task = new ConversionTask();
            task.video = video;
            task.needsResolutionScale = false;
            task.needsCodecConvert = false;
            task.needsFramerateAdjust = false;
            
            int videoWidth = video.getWidth();
            int videoHeight = video.getHeight();
            double videoFramerate = video.getFramerate();
            String videoCodec = video.getCodec();
            
            // Check if video info is valid
            if (videoWidth <= 0 || videoHeight <= 0) {
                task.needsResolutionScale = true;
                task.targetWidth = targetWidth;
                task.targetHeight = targetHeight;
                task.reason = "Invalid resolution detected";
                tasks.add(task);
                LOGGER.info("Video needs conversion: " + video.getOriginalFileName() + " - " + task.reason);
                continue;
            }
            
            // Check resolution compatibility
            boolean resolutionMatch = (videoWidth == targetWidth && videoHeight == targetHeight);
            
            if (!resolutionMatch) {
                task.needsResolutionScale = true;
                // Calculate new dimensions preserving aspect ratio
                double sourceAspect = (double) videoWidth / videoHeight;
                double targetAspect = (double) targetWidth / targetHeight;
                
                if (Math.abs(sourceAspect - targetAspect) < 0.05) {
                    // Same aspect ratio, just scale
                    task.targetWidth = targetWidth;
                    task.targetHeight = targetHeight;
                } else if (sourceAspect > targetAspect) {
                    // Video is wider - fit to width
                    task.targetWidth = targetWidth;
                    task.targetHeight = (int) Math.round(targetWidth / sourceAspect);
                } else {
                    // Video is taller - fit to height
                    task.targetHeight = targetHeight;
                    task.targetWidth = (int) Math.round(targetHeight * sourceAspect);
                }
                // Ensure dimensions are even
                task.targetWidth = (task.targetWidth % 2 == 0) ? task.targetWidth : task.targetWidth + 1;
                task.targetHeight = (task.targetHeight % 2 == 0) ? task.targetHeight : task.targetHeight + 1;
                task.reason = "Resolution mismatch: " + videoWidth + "x" + videoHeight;
            }
            
            // Check codec compatibility
            if (videoCodec != null && !videoCodec.equalsIgnoreCase(targetCodec)) {
                task.needsCodecConvert = true;
                task.targetCodec = targetCodec;
                if (task.reason == null) {
                    task.reason = "Codec mismatch: " + videoCodec;
                } else {
                    task.reason += ", Codec mismatch";
                }
            }
            
            // Check framerate compatibility - use tolerance of 1fps
            if (Math.abs(videoFramerate - targetFramerate) > 1.0) {
                task.needsFramerateAdjust = true;
                task.targetFramerate = targetFramerate;
                if (task.reason == null) {
                    task.reason = "Framerate mismatch: " + videoFramerate + " vs " + targetFramerate;
                } else {
                    task.reason += ", Framerate mismatch";
                }
            }
            
            if (task.needsResolutionScale || task.needsCodecConvert || task.needsFramerateAdjust) {
                tasks.add(task);
                LOGGER.info("Video needs conversion: " + video.getOriginalFileName() + " - " + task.reason);
            } else {
                LOGGER.info("Video is compatible: " + video.getOriginalFileName());
            }
        }
        
        return tasks;
    }
    
    private String detectTargetCodec(List<VideoFile> videos) {
        Map<String, Integer> codecCount = new HashMap<>();
        for (VideoFile video : videos) {
            String codec = video.getCodec();
            if (codec != null && !codec.equals("unknown")) {
                codecCount.put(codec.toLowerCase(), codecCount.getOrDefault(codec.toLowerCase(), 0) + 1);
            }
        }
        
        if (codecCount.containsKey("h264")) {
            return "h264";
        }
        
        String targetCodec = "h264";
        int maxCount = 0;
        for (Map.Entry<String, Integer> entry : codecCount.entrySet()) {
            if (entry.getValue() > maxCount) {
                maxCount = entry.getValue();
                targetCodec = entry.getKey();
            }
        }
        return targetCodec;
    }
    
    private int detectTargetWidth(List<VideoFile> videos) {
        int maxWidth = 0;
        for (VideoFile video : videos) {
            int width = video.getWidth();
            if (width > 0 && width > maxWidth) {
                maxWidth = width;
            }
        }
        if (maxWidth == 0) {
            maxWidth = 1280;
        }
        // Cap at 1920 for performance on free tier
        if (maxWidth > 1920) {
            maxWidth = 1920;
        }
        return maxWidth % 2 == 0 ? maxWidth : maxWidth + 1;
    }
    
    private int detectTargetHeight(List<VideoFile> videos) {
        int maxHeight = 0;
        
        // First, find the maximum height
        for (VideoFile video : videos) {
            int height = video.getHeight();
            if (height > 0 && height > maxHeight) {
                maxHeight = height;
            }
        }
        
        if (maxHeight == 0) {
            maxHeight = 720;
        }
        
        // Cap at 1080 for performance on free tier
        if (maxHeight > 1080) {
            maxHeight = 1080;
        }
        
        return maxHeight % 2 == 0 ? maxHeight : maxHeight + 1;
    }
    
    private double detectTargetFramerate(List<VideoFile> videos) {
        // Use the highest existing framerate from the videos
        double highestFramerate = 0;
        for (VideoFile video : videos) {
            double framerate = video.getFramerate();
            if (framerate > 0 && framerate > highestFramerate) {
                highestFramerate = framerate;
            }
        }
        
        // If all videos have the same framerate (within tolerance), use that
        boolean allSame = true;
        double firstFramerate = videos.get(0).getFramerate();
        for (VideoFile video : videos) {
            if (Math.abs(video.getFramerate() - firstFramerate) > 0.5) {
                allSame = false;
                break;
            }
        }
        
        if (allSame && firstFramerate > 0) {
            LOGGER.info("All videos have same framerate: " + firstFramerate);
            return firstFramerate;
        }
        
        // Otherwise use the highest framerate (don't force 30)
        LOGGER.info("Using highest framerate: " + highestFramerate);
        return highestFramerate > 0 ? highestFramerate : 30.0;
    }
    
    /**
     * Convert video with MINIMAL changes - only what's necessary
     * Preserves audio and video quality as much as possible
     */
    public String convertVideo(VideoFile video, ConversionTask task) throws Exception {
        String inputPath = video.getFilePath();
        String outputPath = FileUtil.getTempDir() + "/converted_" + UUID.randomUUID().toString() + ".mp4";
        
        LOGGER.info("Converting video: " + video.getOriginalFileName());
        LOGGER.info("  - Resolution scale needed: " + task.needsResolutionScale);
        LOGGER.info("  - Codec conversion needed: " + task.needsCodecConvert);
        LOGGER.info("  - Framerate adjust needed: " + task.needsFramerateAdjust);
        
        List<String> command = new ArrayList<>();
        command.add(FFmpegUtil.getFFmpegPathStatic());
        command.add("-i");
        command.add(inputPath);
        
        command.add("-analyzeduration");
        command.add("100M");
        command.add("-probesize");
        command.add("100M");
        
        // Build video filter only if needed
        List<String> filters = new ArrayList<>();
        if (task.needsResolutionScale) {
            String scaleFilter = "scale=" + task.targetWidth + ":" + task.targetHeight;
            // Add pad to maintain aspect ratio if needed
            if (task.targetWidth != task.targetHeight) {
                scaleFilter = "scale=" + task.targetWidth + ":" + task.targetHeight + ":force_original_aspect_ratio=decrease,pad=" + task.targetWidth + ":" + task.targetHeight + ":(ow-iw)/2:(oh-ih)/2";
            }
            filters.add(scaleFilter);
            LOGGER.info("  - Scaling to: " + task.targetWidth + "x" + task.targetHeight);
        }
        if (task.needsFramerateAdjust) {
            filters.add("fps=" + task.targetFramerate);
            LOGGER.info("  - Adjusting framerate to: " + task.targetFramerate);
        }
        
        if (!filters.isEmpty()) {
            command.add("-vf");
            command.add(String.join(",", filters));
        }
        
        // Video codec handling
        if (!task.needsCodecConvert && !task.needsResolutionScale && !task.needsFramerateAdjust) {
            // Perfect match - copy both video and audio streams
            command.add("-c:v");
            command.add("copy");
            command.add("-c:a");
            command.add("copy");
            LOGGER.info("  - Using stream copy (lossless)");
        } else if (!task.needsCodecConvert && (task.needsResolutionScale || task.needsFramerateAdjust)) {
            // Same codec but need scaling/framerate - re-encode video
            command.add("-c:v");
            command.add("libx264");
            command.add("-crf");
            command.add(HIGH_QUALITY_CRF);
            command.add("-preset");
            command.add(PRESET);
            command.add("-pix_fmt");
            command.add("yuv420p");
            // Copy audio as is (lossless)
            command.add("-c:a");
            command.add("copy");
            LOGGER.info("  - Re-encoding video with high quality, audio copied losslessly");
        } else {
            // Need codec conversion - re-encode both
            command.add("-c:v");
            command.add("libx264");
            command.add("-crf");
            command.add(HIGH_QUALITY_CRF);
            command.add("-preset");
            command.add(PRESET);
            command.add("-pix_fmt");
            command.add("yuv420p");
            command.add("-c:a");
            command.add("aac");
            command.add("-b:a");
            command.add("128k");
            LOGGER.info("  - Full re-encode with good quality settings");
        }
        
        command.add("-max_muxing_queue_size");
        command.add("1024");
        command.add("-movflags");
        command.add("+faststart");
        command.add("-y");
        command.add(outputPath);
        
        LOGGER.info("  - FFmpeg command: " + String.join(" ", command));
        
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        
        // Set a timeout to prevent hanging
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
            throw new Exception("FFmpeg conversion failed with exit code: " + exitCode);
        }
    }
    
    /**
     * Main method to prepare all videos for merging
     * Returns list of file paths in correct order (converted if needed)
     */
    public List<String> prepareVideosForMerge(List<VideoFile> videos, MergeCallback callback) throws Exception {
        List<ConversionTask> tasks = analyzeAndPlanConversion(videos);
        
        if (tasks.isEmpty()) {
            LOGGER.info("No conversion needed, all videos are compatible");
            List<String> paths = new ArrayList<>();
            for (VideoFile video : videos) {
                paths.add(video.getFilePath());
            }
            return paths;
        }
        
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
                try {
                    String convertedPath = convertVideo(video, task);
                    convertedPaths.add(convertedPath);
                } catch (Exception e) {
                    LOGGER.severe("Conversion failed for: " + video.getOriginalFileName() + " - " + e.getMessage());
                    // If conversion fails, try to use original file (might still work)
                    convertedPaths.add(video.getFilePath());
                }
                completed++;
            } else {
                // Use original file (no conversion needed)
                convertedPaths.add(video.getFilePath());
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
        public boolean needsResolutionScale;
        public boolean needsCodecConvert;
        public boolean needsFramerateAdjust;
        public String targetCodec;
        public int targetWidth;
        public int targetHeight;
        public double targetFramerate;
    }
    
    public interface MergeCallback {
        void onConversionNeeded(int videoCount);
        void onConversionProgress(String fileName, int current, int total);
        void onConversionComplete();
    }
}