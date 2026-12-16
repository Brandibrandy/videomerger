<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Contact - Video Merger Pro</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .contact-container { max-width: 600px; margin: 0 auto; background: white; border-radius: 24px; padding: 2rem; text-align: center; }
        h1 { color: var(--green-dark); margin-bottom: 1rem; }
        .contact-info { margin: 2rem 0; }
        .contact-info p { margin: 1rem 0; font-size: 1.1rem; }
        .contact-info i { color: var(--green-dark); margin-right: 0.5rem; }
    </style>
</head>
<body>
<div class="main-content">
    <div class="contact-container">
        <h1><i class="fas fa-envelope"></i> Contact Us</h1>
        <p>Have questions or feedback? We'd love to hear from you!</p>
        <div class="contact-info">
            <p><i class="fas fa-envelope"></i> Email: support@videomerger.com</p>
            <p><i class="fab fa-github"></i> GitHub: github.com/videomerger</p>
            <p><i class="fab fa-twitter"></i> Twitter: @videomerger</p>
        </div>
    </div>
</div>
<%@ include file="footer.jsp" %>