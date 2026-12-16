<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" isErrorPage="true"%>
<%@ include file="header.jsp" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Error - Video Merger Pro</title>
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    <style>
        .error-container { max-width: 500px; margin: 0 auto; background: white; border-radius: 24px; padding: 2rem; text-align: center; }
        h1 { color: var(--danger); margin-bottom: 1rem; }
        .error-icon { font-size: 4rem; color: var(--danger); margin-bottom: 1rem; }
        p { color: var(--muted); margin-bottom: 1rem; }
        .back-link { color: var(--green-dark); font-weight: 700; text-decoration: none; }
    </style>
</head>
<body>
<div class="main-content">
    <div class="error-container">
        <div class="error-icon"><i class="fas fa-exclamation-triangle"></i></div>
        <h1>Something Went Wrong</h1>
        <p>We encountered an error while processing your request.</p>
        <p>Please try again or <a href="${pageContext.request.contextPath}/contact" class="back-link">contact support</a> if the problem persists.</p>
        <a href="${pageContext.request.contextPath}/home" class="back-link"><i class="fas fa-home"></i> Return Home</a>
    </div>
</div>
<%@ include file="footer.jsp" %>