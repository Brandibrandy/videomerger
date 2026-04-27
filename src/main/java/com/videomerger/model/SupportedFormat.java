// src/main/java/com/videomerger/model/SupportedFormat.java
package com.videomerger.model;

public enum SupportedFormat {
    MP4("mp4", "video/mp4"),
    AVI("avi", "video/x-msvideo"),
    MOV("mov", "video/quicktime"),
    MKV("mkv", "video/x-matroska"),
    WEBM("webm", "video/webm"),
    FLV("flv", "video/x-flv"),
    WMV("wmv", "video/x-ms-wmv"),
    M4V("m4v", "video/x-m4v");
    
    private final String extension;
    private final String mimeType;
    
    SupportedFormat(String extension, String mimeType) {
        this.extension = extension;
        this.mimeType = mimeType;
    }
    
    public String getExtension() { return extension; }
    public String getMimeType() { return mimeType; }
    
    public static SupportedFormat fromExtension(String extension) {
        for (SupportedFormat format : values()) {
            if (format.extension.equalsIgnoreCase(extension)) {
                return format;
            }
        }
        return MP4; // default to MP4
    }
}