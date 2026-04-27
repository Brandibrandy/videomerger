<%-- src/main/webapp/header.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%
    String contextPath = request.getContextPath();
%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <meta name="description" content="Professional Video Merger - Merge multiple videos into one without quality loss">
    <title>Video Merger Pro - Merge Videos Seamlessly</title>
    
    <!-- Font Awesome 6 (Free) -->
    <link rel="stylesheet" href="https://cdnjs.cloudflare.com/ajax/libs/font-awesome/6.4.0/css/all.min.css">
    
    <!-- Google Fonts -->
    <link href="https://fonts.googleapis.com/css2?family=Inter:opsz,wght@14..32,300;14..32,400;14..32,500;14..32,600;14..32,700;14..32,800&display=swap" rel="stylesheet">
    
    <style>
        * {
            margin: 0;
            padding: 0;
            box-sizing: border-box;
        }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            color: #1a1a2e;
        }
        
        /* Glassmorphism Header */
        .header {
            background: rgba(255, 255, 255, 0.95);
            backdrop-filter: blur(10px);
            box-shadow: 0 4px 20px rgba(0, 0, 0, 0.1);
            position: sticky;
            top: 0;
            z-index: 1000;
            border-bottom: 1px solid rgba(255, 255, 255, 0.2);
        }
        
        .header-container {
            max-width: 1400px;
            margin: 0 auto;
            padding: 1rem 2rem;
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 1rem;
        }
        
        .logo {
            display: flex;
            align-items: center;
            gap: 0.75rem;
            text-decoration: none;
            transition: transform 0.3s ease;
        }
        
        .logo:hover {
            transform: scale(1.05);
        }
        
        .logo-icon {
            width: 45px;
            height: 45px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
            box-shadow: 0 4px 15px rgba(102, 126, 234, 0.3);
        }
        
        .logo-text {
            font-size: 1.5rem;
            font-weight: 800;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            -webkit-background-clip: text;
            background-clip: text;
            color: transparent;
        }
        
        .logo-sub {
            font-size: 0.8rem;
            color: #666;
            font-weight: 500;
        }
        
        .nav-menu {
            display: flex;
            gap: 2rem;
            align-items: center;
            flex-wrap: wrap;
        }
        
        .nav-link {
            text-decoration: none;
            color: #4a5568;
            font-weight: 500;
            transition: all 0.3s ease;
            position: relative;
            padding: 0.5rem 0;
        }
        
        .nav-link:hover {
            color: #667eea;
        }
        
        .nav-link::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 0;
            height: 2px;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            transition: width 0.3s ease;
        }
        
        .nav-link:hover::after {
            width: 100%;
        }
        
        /* Fixed Flash Message Container */
        .flash-message-container {
            position: fixed;
            top: 80px;
            right: 20px;
            z-index: 9999;
            max-width: 400px;
            width: calc(100% - 40px);
            pointer-events: none;
        }
        
        .flash-message {
            background: white;
            border-radius: 12px;
            padding: 1rem 1.25rem;
            margin-bottom: 0.75rem;
            box-shadow: 0 10px 40px rgba(0, 0, 0, 0.15);
            display: flex;
            align-items: center;
            gap: 0.75rem;
            transform: translateX(100%);
            animation: slideIn 0.3s ease forwards;
            pointer-events: auto;
            border-left: 4px solid;
        }
        
        @keyframes slideIn {
            to {
                transform: translateX(0);
            }
        }
        
        @keyframes fadeOut {
            to {
                opacity: 0;
                transform: translateX(100%);
                visibility: hidden;
            }
        }
        
        .flash-message.fade-out {
            animation: fadeOut 0.5s ease forwards;
        }
        
        .flash-message.success {
            border-left-color: #10b981;
        }
        
        .flash-message.error {
            border-left-color: #ef4444;
        }
        
        .flash-message.info {
            border-left-color: #3b82f6;
        }
        
        .flash-message.warning {
            border-left-color: #f59e0b;
        }
        
        .flash-icon {
            font-size: 1.25rem;
        }
        
        .flash-content {
            flex: 1;
            font-size: 0.9rem;
            color: #1a1a2e;
        }
        
        .flash-close {
            cursor: pointer;
            color: #999;
            transition: color 0.2s;
            font-size: 1rem;
        }
        
        .flash-close:hover {
            color: #333;
        }
        
        /* Mobile Responsive */
        @media (max-width: 768px) {
            .header-container {
                flex-direction: column;
                text-align: center;
                padding: 1rem;
            }
            
            .nav-menu {
                justify-content: center;
                gap: 1.5rem;
            }
            
            .flash-message-container {
                top: 70px;
                right: 10px;
                left: 10px;
                max-width: none;
                width: auto;
            }
        }
        
        /* Main Content Container */
        .main-content {
            max-width: 1400px;
            margin: 0 auto;
            padding: 2rem;
            min-height: calc(100vh - 140px);
        }
        
        @media (max-width: 768px) {
            .main-content {
                padding: 1rem;
            }
        }
        
        /* Loading Overlay */
        .loading-overlay {
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0, 0, 0, 0.7);
            backdrop-filter: blur(5px);
            z-index: 10000;
            display: none;
            justify-content: center;
            align-items: center;
        }
        
        .loading-spinner {
            background: white;
            padding: 2rem;
            border-radius: 20px;
            text-align: center;
            box-shadow: 0 20px 60px rgba(0, 0, 0, 0.3);
        }
        
        .spinner {
            width: 50px;
            height: 50px;
            border: 4px solid #e2e8f0;
            border-top-color: #667eea;
            border-radius: 50%;
            animation: spin 0.8s linear infinite;
            margin: 0 auto 1rem;
        }
        
        @keyframes spin {
            to { transform: rotate(360deg); }
        }
    </style>
</head>
<body>

<div class="header">
    <div class="header-container">
        <a href="<%= contextPath %>/home" class="logo">
            <div class="logo-icon">
                <i class="fas fa-film"></i>
            </div>
            <div>
                <div class="logo-text">VideoMerger Pro</div>
                <div class="logo-sub">Lossless Quality</div>
            </div>
        </a>
        <div class="nav-menu">
            <a href="<%= contextPath %>/home" class="nav-link"><i class="fas fa-home"></i> Home</a>
            <a href="<%= contextPath %>/about" class="nav-link"><i class="fas fa-info-circle"></i> About</a>
            <a href="<%= contextPath %>/faq" class="nav-link"><i class="fas fa-question-circle"></i> FAQ</a>
            <a href="<%= contextPath %>/contact" class="nav-link"><i class="fas fa-envelope"></i> Contact</a>
        </div>
    </div>
</div>

<!-- Fixed Flash Message Container -->
<div id="flashMessageContainer" class="flash-message-container"></div>

<!-- Loading Overlay -->
<div id="loadingOverlay" class="loading-overlay">
    <div class="loading-spinner">
        <div class="spinner"></div>
        <p>Processing...</p>
    </div>
</div>

<script>
    // Global flash message function (HTML element based, not alert)
    window.showFlash = function(message, type = 'info', duration = 5000) {
        const container = document.getElementById('flashMessageContainer');
        const messageId = 'flash_' + Date.now();
        
        const icons = {
            success: 'fa-check-circle',
            error: 'fa-exclamation-circle',
            warning: 'fa-exclamation-triangle',
            info: 'fa-info-circle'
        };
        
        const html = `
            <div id="${messageId}" class="flash-message ${type}">
                <i class="fas ${icons[type]} flash-icon" style="color: ${type === 'success' ? '#10b981' : type === 'error' ? '#ef4444' : type === 'warning' ? '#f59e0b' : '#3b82f6'}"></i>
                <div class="flash-content">${escapeHtml(message)}</div>
                <i class="fas fa-times flash-close" onclick="closeFlash('${messageId}')"></i>
            </div>
        `;
        
        container.insertAdjacentHTML('beforeend', html);
        
        // Auto fade out after duration
        setTimeout(() => {
            closeFlash(messageId);
        }, duration);
    };
    
    window.closeFlash = function(id) {
        const element = document.getElementById(id);
        if (element) {
            element.classList.add('fade-out');
            setTimeout(() => {
                element.remove();
            }, 500);
        }
    };
    
    function escapeHtml(text) {
        const div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }
    
    window.showLoading = function(show) {
        const overlay = document.getElementById('loadingOverlay');
        overlay.style.display = show ? 'flex' : 'none';
    };
</script>