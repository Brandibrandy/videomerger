// src/main/java/com/videomerger/util/FileUtil.java
package com.videomerger.util;

import java.io.*;
import java.nio.file.*;
import java.util.UUID;
import java.util.zip.CRC32;
import java.util.zip.Checksum;

public class FileUtil {
    
    private static final String BASE_UPLOAD_DIR = System.getProperty("java.io.tmpdir") + "/video-merger/uploads";
    private static final String BASE_OUTPUT_DIR = System.getProperty("java.io.tmpdir") + "/video-merger/outputs";
    private static final String BASE_TEMP_DIR = System.getProperty("java.io.tmpdir") + "/video-merger/temp";
    
    static {
        createDirectories();
    }
    
    private static void createDirectories() {
        try {
            Files.createDirectories(Paths.get(BASE_UPLOAD_DIR));
            Files.createDirectories(Paths.get(BASE_OUTPUT_DIR));
            Files.createDirectories(Paths.get(BASE_TEMP_DIR));
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    public static String getUploadDir() {
        return BASE_UPLOAD_DIR;
    }
    
    public static String getOutputDir() {
        return BASE_OUTPUT_DIR;
    }
    
    public static String getTempDir() {
        return BASE_TEMP_DIR;
    }
    
    public static String generateUniqueFileName(String originalFileName) {
        String extension = "";
        int dotIndex = originalFileName.lastIndexOf('.');
        if (dotIndex > 0) {
            extension = originalFileName.substring(dotIndex);
        }
        return UUID.randomUUID().toString() + extension;
    }
    
    public static String saveUploadedFile(InputStream inputStream, String fileName) throws IOException {
        String uniqueFileName = generateUniqueFileName(fileName);
        Path filePath = Paths.get(BASE_UPLOAD_DIR, uniqueFileName);
        Files.copy(inputStream, filePath, StandardCopyOption.REPLACE_EXISTING);
        return filePath.toString();
    }
    
    public static boolean deleteFile(String filePath) {
        try {
            return Files.deleteIfExists(Paths.get(filePath));
        } catch (IOException e) {
            return false;
        }
    }
    
    public static boolean deleteDirectory(String dirPath) {
        try {
            Path directory = Paths.get(dirPath);
            if (Files.exists(directory)) {
                Files.walk(directory)
                    .sorted((a, b) -> b.compareTo(a)) // Reverse order to delete files before directory
                    .forEach(path -> {
                        try {
                            Files.deleteIfExists(path);
                        } catch (IOException e) {
                            e.printStackTrace();
                        }
                    });
                return true;
            }
        } catch (IOException e) {
            e.printStackTrace();
        }
        return false;
    }
    
    public static long getFileSize(String filePath) {
        try {
            return Files.size(Paths.get(filePath));
        } catch (IOException e) {
            return 0;
        }
    }
    
    public static String getChecksum(String filePath) throws IOException {
        Checksum checksum = new CRC32();
        try (InputStream is = new FileInputStream(filePath)) {
            byte[] buffer = new byte[8192];
            int bytesRead;
            while ((bytesRead = is.read(buffer)) != -1) {
                checksum.update(buffer, 0, bytesRead);
            }
        }
        return Long.toHexString(checksum.getValue());
    }
    
    public static void cleanupOldFiles(long maxAgeMillis) {
        try {
            cleanupDirectory(Paths.get(BASE_UPLOAD_DIR), maxAgeMillis);
            cleanupDirectory(Paths.get(BASE_OUTPUT_DIR), maxAgeMillis);
            cleanupDirectory(Paths.get(BASE_TEMP_DIR), maxAgeMillis);
        } catch (IOException e) {
            e.printStackTrace();
        }
    }
    
    private static void cleanupDirectory(Path directory, long maxAgeMillis) throws IOException {
        if (!Files.exists(directory)) return;
        
        long now = System.currentTimeMillis();
        Files.walk(directory)
            .filter(Files::isRegularFile)
            .forEach(path -> {
                try {
                    if (now - Files.getLastModifiedTime(path).toMillis() > maxAgeMillis) {
                        Files.deleteIfExists(path);
                    }
                } catch (IOException e) {
                    e.printStackTrace();
                }
            });
    }
    
    public static boolean isVideoFile(String fileName) {
        String[] videoExtensions = {".mp4", ".avi", ".mov", ".mkv", ".webm", ".flv", ".wmv", ".m4v"};
        String lowerFileName = fileName.toLowerCase();
        for (String ext : videoExtensions) {
            if (lowerFileName.endsWith(ext)) {
                return true;
            }
        }
        return false;
    }
}