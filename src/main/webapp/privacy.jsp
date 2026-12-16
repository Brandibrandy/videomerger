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
        h1 { color: var(--green-dark); margin-bottom: 1rem; }
        h2 { margin: 1.5rem 0 1rem; color: var(--ink); }
        p { line-height: 1.7; color: var(--muted); margin-bottom: 1rem; }
    </style>
</head>
<body>
<div class="main-content">
    <div class="privacy-container">
        <h1><i class="fas fa-lock"></i> Privacy Policy</h1>
        <p>Your privacy is important to us. This policy explains how we handle your data.</p>
        
        <h2>Data Collection</h2>
        <p>The application uses a browser session to keep track of your uploaded clips. No scheduled 24-hour file cleanup is currently configured.</p>
        
        <h2>Data Storage</h2>
        <p>Uploaded and merged video files are stored in the application's temporary storage. Clear All removes the current session's uploaded clips; generated outputs may remain until manually removed or the temporary storage is cleared.</p>
        
        <h2>Third-Party Services</h2>
        <p>We use FFmpeg for video processing. No third-party services have access to your videos.</p>
        
        <p>Last updated: December 2026</p>
    </div>
</div>
<%@ include file="footer.jsp" %>