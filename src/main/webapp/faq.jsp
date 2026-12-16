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
        h1 { color: var(--green-dark); margin-bottom: 1rem; }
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
            <div class="faq-answer">The app normalizes clips to the first clip's frame size and frame rate, then encodes an H.264/AAC MP4 for consistent transitions. This high-quality re-encoding is not lossless.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">Is there a file size limit?</div>
            <div class="faq-answer">Each uploaded file can be up to 2 GB. Practical total storage depends on available disk space.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">Are my videos secure?</div>
            <div class="faq-answer">Files are stored temporarily on the server. Use Clear All to delete the current session's uploaded clips; no automatic 24-hour cleanup is currently scheduled.</div>
        </div>
        
        <div class="faq-item">
            <div class="faq-question">How long does merging take?</div>
            <div class="faq-answer">Encoding time depends on clip length, resolution, and server speed. The page shows live progress while the MP4 is being prepared.</div>
        </div>
    </div>
</div>
<%@ include file="footer.jsp" %>