// src/main/java/com/videomerger/util/FFmpegUtil.java
package com.videomerger.util;

import com.videomerger.model.VideoFile;

import java.io.*;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;
import java.util.logging.Logger;

public class FFmpegUtil {
    
    private static final Logger LOGGER = Logger.getLogger(FFmpegUtil.class.getName());
    private static String ffmpegPath = null;
    
    private static synchronized String getFFmpegPath() {
        if (ffmpegPath != null) {
            return ffmpegPath;
        }
        
        String envPath = System.getenv("FFMPEG_PATH");
        if (envPath != null && new File(envPath).exists()) {
            ffmpegPath = envPath;
            return ffmpegPath;
        }
        
        String[] commonPaths = {
            "/usr/bin/ffmpeg",
            "/usr/local/bin/ffmpeg",
            "ffmpeg"
        };
        
        for (String path : commonPaths) {
            try {
                ProcessBuilder pb = new ProcessBuilder(path, "-version");
                Process p = pb.start();
                int exitCode = p.waitFor();
                if (exitCode == 0) {
                    ffmpegPath = path;
                    return ffmpegPath;
                }
            } catch (IOException | InterruptedException e) {
                System.err.println("FFmpeg not found at: " + path + " - " + e.getMessage());
                if (e instanceof InterruptedException) {
                    Thread.currentThread().interrupt();
                }
            }
        }
        
        ffmpegPath = "ffmpeg";
        return ffmpegPath;
    }
    
    // Public method to get FFmpeg path for other classes
    public static synchronized String getFFmpegPathStatic() {
        return getFFmpegPath();
    }
    
    public static Map<String, Object> getVideoInfo(String filePath) throws IOException, InterruptedException {
        String path = getFFmpegPath();
        Map<String, Object> info = new HashMap<>();
        
        // Set safe defaults
        info.put("width", 1280);
        info.put("height", 720);
        info.put("duration", 0.0);
        info.put("framerate", 30.0);
        info.put("codec", "h264");
        info.put("hasAudio", false);
        
        List<String> command = Arrays.asList(path, "-i", filePath);
        
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();
        
        StringBuilder output = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                output.append(line).append("\n");
                if (line.contains("Audio:")) {
                    info.put("hasAudio", true);
                }
            }
        }
        
        process.waitFor();
        String ffmpegOutput = output.toString();
        
        // Extract duration
        Pattern durationPattern = Pattern.compile("Duration: (\\d{2}):(\\d{2}):(\\d{2}\\.\\d+)");
        Matcher durationMatcher = durationPattern.matcher(ffmpegOutput);
        if (durationMatcher.find()) {
            double hours = Double.parseDouble(durationMatcher.group(1));
            double minutes = Double.parseDouble(durationMatcher.group(2));
            double seconds = Double.parseDouble(durationMatcher.group(3));
            double duration = hours * 3600 + minutes * 60 + seconds;
            info.put("duration", duration);
        }
        
        // Extract resolution - look for patterns like "1280x720" or "1920x1080"
        Pattern resolutionPattern = Pattern.compile("(\\d{3,4})x(\\d{3,4})");
        Matcher resolutionMatcher = resolutionPattern.matcher(ffmpegOutput);
        if (resolutionMatcher.find()) {
            int width = Integer.parseInt(resolutionMatcher.group(1));
            int height = Integer.parseInt(resolutionMatcher.group(2));
            if (width > 0 && width <= 7680 && height > 0 && height <= 4320) {
                info.put("width", width);
                info.put("height", height);
            }
        }
        
        // Alternative resolution pattern for different output format
        Pattern altResolutionPattern = Pattern.compile("(\\d+)x(\\d+)");
        Matcher altResolutionMatcher = altResolutionPattern.matcher(ffmpegOutput);
        if (altResolutionMatcher.find()) {
            int width = Integer.parseInt(altResolutionMatcher.group(1));
            int height = Integer.parseInt(altResolutionMatcher.group(2));
            if (width > 0 && width <= 7680 && height > 0 && height <= 4320) {
                info.put("width", width);
                info.put("height", height);
            }
        }
        
        // Extract codec
        Pattern codecPattern = Pattern.compile("Video: (\\w+)");
        Matcher codecMatcher = codecPattern.matcher(ffmpegOutput);
        if (codecMatcher.find()) {
            String codec = codecMatcher.group(1).toLowerCase();
            info.put("codec", codec);
        }
        
        // Alternative codec pattern
        Pattern altCodecPattern = Pattern.compile("Video: (\\S+?)[,\\s]");
        Matcher altCodecMatcher = altCodecPattern.matcher(ffmpegOutput);
        if (altCodecMatcher.find() && !info.containsKey("codec")) {
            String codec = altCodecMatcher.group(1).toLowerCase();
            info.put("codec", codec);
        }
        
        // Extract framerate
        Pattern fpsPattern = Pattern.compile("(\\d+\\.?\\d*)\\s*fps");
        Matcher fpsMatcher = fpsPattern.matcher(ffmpegOutput);
        if (fpsMatcher.find()) {
            double framerate = Double.parseDouble(fpsMatcher.group(1));
            if (framerate > 0 && framerate <= 240) {
                info.put("framerate", framerate);
            }
        }
        
        // Alternative framerate pattern
        Pattern altFpsPattern = Pattern.compile("(\\d+\\.?\\d*)\\s*tbr");
        Matcher altFpsMatcher = altFpsPattern.matcher(ffmpegOutput);
        if (altFpsMatcher.find() && (Double)info.get("framerate") == 30.0) {
            double framerate = Double.parseDouble(altFpsMatcher.group(1));
            if (framerate > 0 && framerate <= 240) {
                info.put("framerate", framerate);
            }
        }
        
        return info;
    }
    
    public static boolean mergeVideos(List<VideoFile> videos, String outputPath,
                                      ProgressCallback callback) throws IOException, InterruptedException {
        if (videos == null || videos.size() < 2) {
            throw new IllegalArgumentException("At least two videos are required");
        }

        String path = getFFmpegPath();

        VideoFile firstVideo = videos.get(0);
        int width = firstVideo.getWidth() > 0 ? firstVideo.getWidth() : 1280;
        int height = firstVideo.getHeight() > 0 ? firstVideo.getHeight() : 720;
        width = Math.max(2, width - width % 2);
        height = Math.max(2, height - height % 2);
        double frameRate = firstVideo.getFramerate() >= 1 && firstVideo.getFramerate() <= 60
                ? firstVideo.getFramerate() : 30.0;

        List<String> command = new ArrayList<>();
        command.add(path);
        command.add("-hide_banner");
        command.add("-loglevel");
        command.add("warning");
        command.add("-y");

        for (VideoFile video : videos) {
            if (video.getFilePath() == null || !new File(video.getFilePath()).isFile()) {
                throw new IOException("Video file is missing: " + video.getOriginalFileName());
            }
            if (video.getDuration() <= 0 || Double.isNaN(video.getDuration()) || Double.isInfinite(video.getDuration())) {
                throw new IOException("Could not determine the duration of " + video.getOriginalFileName());
            }
            command.add("-i");
            command.add(video.getFilePath());
        }

        command.add("-filter_complex");
        command.add(buildMergeFilter(videos, width, height, frameRate));
        command.add("-map");
        command.add("[vout]");
        command.add("-map");
        command.add("[aout]");
        command.add("-c:v");
        command.add("libx264");
        command.add("-preset");
        command.add("veryfast");
        command.add("-crf");
        command.add("18");
        command.add("-pix_fmt");
        command.add("yuv420p");
        command.add("-fps_mode");
        command.add("cfr");
        command.add("-c:a");
        command.add("aac");
        command.add("-b:a");
        command.add("192k");
        command.add("-ar");
        command.add("48000");
        command.add("-ac");
        command.add("2");
        command.add("-movflags");
        command.add("+faststart");
        command.add("-progress");
        command.add("pipe:1");
        command.add("-nostats");
        command.add(outputPath);

        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();
        Deque<String> diagnostics = new ArrayDeque<>();

        try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                if (line.startsWith("out_time=") && callback != null) {
                    callback.onProgress(line.substring("out_time=".length()));
                } else {
                    if (diagnostics.size() == 80) {
                        diagnostics.removeFirst();
                    }
                    diagnostics.addLast(line);
                }
            }
        }

        int exitCode = process.waitFor();
        if (exitCode != 0) {
            String details = String.join(System.lineSeparator(), diagnostics);
            LOGGER.severe("FFmpeg merge failed (exit " + exitCode + "): " + details);
            throw new IOException("FFmpeg merge failed (exit " + exitCode + ")"
                    + (details.isEmpty() ? "" : ": " + details));
        }
        return exitCode == 0;
    }

    private static String buildMergeFilter(List<VideoFile> videos, int width, int height, double frameRate) {
        StringBuilder filter = new StringBuilder();
        String fps = String.format(Locale.ROOT, "%.3f", frameRate);

        for (int i = 0; i < videos.size(); i++) {
            if (i > 0) {
                filter.append(';');
            }

            VideoFile video = videos.get(i);
            filter.append('[').append(i).append(":v:0]")
                    .append("setpts=PTS-STARTPTS,fps=").append(fps)
                    .append(",scale=").append(width).append(':').append(height)
                    .append(":force_original_aspect_ratio=decrease:force_divisible_by=2")
                    .append(",pad=").append(width).append(':').append(height)
                    .append(":(ow-iw)/2:(oh-ih)/2,setsar=1,format=yuv420p[v").append(i).append(']');

            filter.append(';');
            if (video.isHasAudio()) {
                filter.append('[').append(i).append(":a:0]")
                        .append("aresample=48000:async=1:first_pts=0")
                        .append(",aformat=sample_fmts=fltp:sample_rates=48000:channel_layouts=stereo")
                        .append(",asetpts=PTS-STARTPTS,apad,atrim=duration=")
                        .append(String.format(Locale.ROOT, "%.3f", video.getDuration()));
            } else {
                filter.append("anullsrc=r=48000:cl=stereo,atrim=duration=")
                        .append(String.format(Locale.ROOT, "%.3f", video.getDuration()))
                        .append(",asetpts=PTS-STARTPTS");
            }
            filter.append("[a").append(i).append(']');
        }

        filter.append(';');
        for (int i = 0; i < videos.size(); i++) {
            filter.append("[v").append(i).append("][a").append(i).append(']');
        }
        filter.append("concat=n=").append(videos.size()).append(":v=1:a=1[vout][aout]");
        return filter.toString();
    }
    
    public static boolean validateVideo(String filePath) throws IOException, InterruptedException {
        String path = getFFmpegPath();
        List<String> command = Arrays.asList(path, "-v", "error", "-i", filePath, "-f", "null", "-");
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();
        
        StringBuilder error = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                error.append(line);
            }
        }
        
        process.waitFor();
        return error.length() == 0;
    }
    
    public interface ProgressCallback {
        void onProgress(String progressInfo);
    }
}