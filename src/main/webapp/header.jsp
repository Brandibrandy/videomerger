<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <meta name="description" content="Professional Video Merger - Merge multiple videos into one without quality loss">
    <title>Video Merger Pro - Merge Videos Seamlessly</title>
    
    <!-- Font Awesome 6 -->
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
        }
    </style>
</head>
<body>

<div class="header">
    <div class="header-container">
        <a href="${pageContext.request.contextPath}/home" class="logo">
            <div class="logo-icon">
                <i class="fas fa-film"></i>
            </div>
            <div>
                <div class="logo-text">VideoMerger Pro</div>
                <div class="logo-sub">Lossless Quality</div>
            </div>
        </a>
        <div class="nav-menu">
            <a href="${pageContext.request.contextPath}/home" class="nav-link"><i class="fas fa-home"></i> Home</a>
            <a href="${pageContext.request.contextPath}/about" class="nav-link"><i class="fas fa-info-circle"></i> About</a>
            <a href="${pageContext.request.contextPath}/faq" class="nav-link"><i class="fas fa-question-circle"></i> FAQ</a>
            <a href="${pageContext.request.contextPath}/contact" class="nav-link"><i class="fas fa-envelope"></i> Contact</a>
            <a href="${pageContext.request.contextPath}/privacy" class="nav-link"><i class="fas fa-lock"></i> Privacy</a>
            <a href="${pageContext.request.contextPath}/terms" class="nav-link"><i class="fas fa-file-contract"></i> Terms</a>
        </div>
    </div>
</div>