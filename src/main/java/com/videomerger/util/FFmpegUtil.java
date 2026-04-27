package com.videomerger.util;

import java.io.*;
import java.util.*;
import java.util.regex.Matcher;
import java.util.regex.Pattern;

public class FFmpegUtil {
    
    private static final String FFMPEG_PATH = getFFmpegPath();
    
    private static String getFFmpegPath() {
        String envPath = System.getenv("FFMPEG_PATH");
        if (envPath != null && new File(envPath).exists()) {
            return envPath;
        }
        
        String[] commonPaths = {
            "/usr/bin/ffmpeg",
            "/usr/local/bin/ffmpeg",
            "C:\\ffmpeg\\bin\\ffmpeg.exe",
            "ffmpeg"
        };
        
        for (String path : commonPaths) {
            try {
                ProcessBuilder pb = new ProcessBuilder(path, "-version");
                Process p = pb.start();
                if (p.waitFor() == 0) {
                    return path;
                }
            } catch (Exception e) {
                // Continue
            }
        }
        
        return "ffmpeg";
    }
    
    public static Map<String, Object> getVideoInfo(String filePath) throws IOException, InterruptedException {
        Map<String, Object> info = new HashMap<>();
        
        List<String> command = Arrays.asList(FFMPEG_PATH, "-i", filePath);
        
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
        
        // Extract video stream info
        Pattern videoPattern = Pattern.compile("Stream #\\d+:\\d+(.*?): Video: (\\S+).*?(\\d+)x(\\d+)");
        Matcher videoMatcher = videoPattern.matcher(ffmpegOutput);
        if (videoMatcher.find()) {
            info.put("codec", videoMatcher.group(2));
            info.put("width", Integer.parseInt(videoMatcher.group(3)));
            info.put("height", Integer.parseInt(videoMatcher.group(4)));
        }
        
        // Extract framerate
        Pattern fpsPattern = Pattern.compile("(\\d+\\.?\\d*) fps");
        Matcher fpsMatcher = fpsPattern.matcher(ffmpegOutput);
        if (fpsMatcher.find()) {
            info.put("framerate", Double.parseDouble(fpsMatcher.group(1)));
        }
        
        return info;
    }
    
    public static boolean mergeVideos(List<String> videoPaths, String outputPath, 
                                      ProgressCallback callback) throws IOException, InterruptedException {
        String fileListPath = createFileList(videoPaths);
        
        try {
            List<String> command = new ArrayList<>();
            command.add(FFMPEG_PATH);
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
        List<String> command = Arrays.asList(FFMPEG_PATH, "-v", "error", "-i", filePath, "-f", "null", "-");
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
    
    // Simple callback interface with only one method
    public interface ProgressCallback {
        void onProgress(String progressInfo);
    }
}