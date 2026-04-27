<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>FAQ - Video Merger Pro</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .faq-container { max-width: 800px; margin: 0 auto; background: white; border-radius: 24px; padding: 2rem; }
        h1 { color: #667eea; margin-bottom: 1rem; }
        .faq-item { margin-bottom: 1.5rem; border-bottom: 1px solid #e2e8f0; padding-bottom: 1rem; }
        .faq-question { font-weight: bold; color: #1a1a2e; margin-bottom: 0.5rem; font-size: 1.1rem; }
        .faq-answer { color: #4a5568; line-height: 1.6; }
    </style>
</head>
<body>
<div class="main-content">
    <div class="faq-container">
        <h1><i class="fas fa-question-circle"></i> Frequently Asked Questions</h1>
        
        <div class="faq-item">
            <div class="faq-question">What video formats are supported?</div>
            <div class="faq-answer">MP4, AVI, MOV, MKV, WEBM, FLV, WMV, and M4V.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">Is video quality preserved?</div>
            <div class="faq-answer">Yes! We use lossless merging with FFmpeg's concat demuxer. No re-encoding means no quality loss.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">Is there a file size limit?</div>
            <div class="faq-answer">Individual files up to 2GB, total session up to 10GB.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">Are my videos secure?</div>
            <div class="faq-answer">Yes. Files are automatically deleted after 24 hours.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">How long does merging take?</div>
            <div class="faq-answer">Typically 1-2 minutes, depending on video size and server load.</div>
        </div>
    </div>
</div>
<%@ include file="footer.jsp" %>