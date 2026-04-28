package com.videomerger.util;

import java.io.*;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FFmpegUtil {
    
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
            } catch (Exception e) {
                System.err.println("FFmpeg not found at: " + path + " - " + e.getMessage());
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
        
        // Set default values
        info.put("width", 0);
        info.put("height", 0);
        info.put("duration", 0.0);
        info.put("framerate", 30.0);
        info.put("codec", "unknown");
        
        List<String> command = Arrays.asList(path, "-i", filePath);
        
        ProcessBuilder pb = new ProcessBuilder(command);
        pb.redirectErrorStream(true);
        Process process = pb.start();
        
        StringBuilder output = new StringBuilder();
        try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
            String line;
            while ((line = reader.readLine()) != null) {
                output.append(line).append("\n");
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
        
        // Extract video stream info - look for resolution and codec
        // Pattern matches: "Stream #0:0(und): Video: h264 (avc1 / 0x31637661), yuv420p, 1280x720"
        Pattern videoPattern = Pattern.compile("Stream #\\d+:\\d+.*?Video: (\\S+).*? (\\d+)x(\\d+)");
        Matcher videoMatcher = videoPattern.matcher(ffmpegOutput);
        if (videoMatcher.find()) {
            String codec = videoMatcher.group(1);
            // Clean up codec name (remove parentheses)
            if (codec.contains("(")) {
                codec = codec.substring(0, codec.indexOf("(")).trim();
            }
            info.put("codec", codec);
            info.put("width", Integer.parseInt(videoMatcher.group(2)));
            info.put("height", Integer.parseInt(videoMatcher.group(3)));
        } else {
            // Alternative pattern for different output format
            Pattern altVideoPattern = Pattern.compile("Video: (\\S+).*?(\\d+)x(\\d+)");
            Matcher altVideoMatcher = altVideoPattern.matcher(ffmpegOutput);
            if (altVideoMatcher.find()) {
                String codec = altVideoMatcher.group(1);
                if (codec.contains("(")) {
                    codec = codec.substring(0, codec.indexOf("(")).trim();
                }
                info.put("codec", codec);
                info.put("width", Integer.parseInt(altVideoMatcher.group(2)));
                info.put("height", Integer.parseInt(altVideoMatcher.group(3)));
            }
        }
        
        // Extract framerate
        Pattern fpsPattern = Pattern.compile("(\\d+\\.?\\d*)\\s*fps");
        Matcher fpsMatcher = fpsPattern.matcher(ffmpegOutput);
        if (fpsMatcher.find()) {
            info.put("framerate", Double.parseDouble(fpsMatcher.group(1)));
        }
        
        return info;
    }
    
    public static boolean mergeVideos(List<String> videoPaths, String outputPath, 
                                      ProgressCallback callback) throws IOException, InterruptedException {
        String path = getFFmpegPath();
        String fileListPath = createFileList(videoPaths);
        
        try {
            List<String> command = new ArrayList<>();
            command.add(path);
            command.add("-f");
            command.add("concat");
            command.add("-safe");
            command.add("0");
            command.add("-i");
            command.add(fileListPath);
            command.add("-c");
            command.add("copy");
            command.add("-map");
            command.add("0");
            command.add("-fflags");
            command.add("+genpts");
            command.add(outputPath);
            command.add("-y");
            
            ProcessBuilder pb = new ProcessBuilder(command);
            pb.redirectErrorStream(true);
            Process process = pb.start();
            
            if (callback != null) {
                try (BufferedReader reader = new BufferedReader(new InputStreamReader(process.getInputStream()))) {
                    String line;
                    while ((line = reader.readLine()) != null) {
                        if (line.contains("time=")) {
                            int timeIndex = line.indexOf("time=");
                            if (timeIndex >= 0) {
                                String timeStr = line.substring(timeIndex + 5, Math.min(line.length(), timeIndex + 15));
                                callback.onProgress(timeStr);
                            }
                        }
                    }
                }
            }
            
            int exitCode = process.waitFor();
            return exitCode == 0;
            
        } finally {
            new File(fileListPath).delete();
        }
    }
    
    private static String createFileList(List<String> videoPaths) throws IOException {
        String fileListPath = FileUtil.getTempDir() + "/filelist_" + System.currentTimeMillis() + ".txt";
        
        try (BufferedWriter writer = new BufferedWriter(new FileWriter(fileListPath))) {
            for (String videoPath : videoPaths) {
                writer.write("file '" + videoPath.replace("\\", "/") + "'");
                writer.newLine();
            }
        }
        
        return fileListPath;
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