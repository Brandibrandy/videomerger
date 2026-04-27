<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Privacy Policy - Video Merger Pro</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .privacy-container { max-width: 800px; margin: 0 auto; background: white; border-radius: 24px; padding: 2rem; }
        h1 { color: #667eea; margin-bottom: 1rem; }
        h2 { margin: 1.5rem 0 1rem; color: #1a1a2e; }
        p { line-height: 1.6; color: #4a5568; margin-bottom: 1rem; }
    </style>
</head>
<body>
<div class="main-content">
    <div class="privacy-container">
        <h1><i class="fas fa-lock"></i> Privacy Policy</h1>
        <p>Your privacy is important to us. This policy explains how we handle your data.</p>
        
        <h2>Data Collection</h2>
        <p>We do not collect any personal information. Videos are processed in real-time and automatically deleted after 24 hours.</p>
        
        <h2>Data Storage</h2>
        <p>Uploaded videos are temporarily stored on our servers for processing only. Files are automatically removed after 24 hours or when you clear your session.</p>
        
        <h2>Third-Party Services</h2>
        <p>We use FFmpeg for video processing. No third-party services have access to your videos.</p>
        
        <p>Last updated: January 2024</p>
    </div>
</div>
<%@ include file="footer.jsp" %>