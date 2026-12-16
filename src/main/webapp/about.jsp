<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>About - Video Merger Pro</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .about-container { max-width: 800px; margin: 0 auto; background: white; border-radius: 24px; padding: 2rem; }
        h1 { color: var(--green-dark); margin-bottom: 1rem; }
        p { line-height: 1.7; color: var(--muted); margin-bottom: 1rem; }
        .feature-list { list-style: none; padding: 0; }
        .feature-list li { margin-bottom: 0.75rem; }
        .feature-list i { color: #10b981; margin-right: 0.5rem; }
    </style>
</head>
<body>
<div class="main-content">
    <div class="about-container">
        <h1><i class="fas fa-info-circle"></i> About Video Merger Pro</h1>
        <p>Video Merger Pro lets you preview, arrange, and combine multiple clips into one continuous MP4. Each clip is normalized to the first clip's frame size and frame rate, then encoded as H.264 video with AAC audio for consistent playback.</p>
        
        <h2 style="margin: 1.5rem 0 1rem;">Key Features</h2>
        <ul class="feature-list">
            <li><i class="fas fa-check-circle"></i> High-quality H.264 and AAC MP4 output</li>
            <li><i class="fas fa-check-circle"></i> Supports files up to 2 GB each</li>
            <li><i class="fas fa-check-circle"></i> Supports eight popular video formats</li>
            <li><i class="fas fa-check-circle"></i> FFmpeg-powered progress tracking</li>
            <li><i class="fas fa-check-circle"></i> Preview videos before merging</li>
        </ul>
        
        <h2 style="margin: 1.5rem 0 1rem;">Technology</h2>
        <p>Built with Java, FFmpeg, and modern web technologies. Uploaded clips are stored temporarily so they can be previewed and merged; use Clear All to remove the current session's uploads.</p>
    </div>
</div>
<%@ include file="footer.jsp" %>