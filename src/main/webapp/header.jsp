<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0, user-scalable=yes">
    <meta name="description" content="Preview, arrange, and combine video clips into a smooth MP4.">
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

        :root {
            color-scheme: light;
            --page: #f5f2e9;
            --surface: #fffefa;
            --ink: #17231d;
            --muted: #4b5a51;
            --line: #d7ddd4;
            --green: #176b4d;
            --green-dark: #10543b;
            --orange: #a9471f;
            --danger: #a61b1b;
        }
        
        body {
            font-family: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', sans-serif;
            background: radial-gradient(ellipse at 10% 0%, #fff8e9 0, transparent 38%), var(--page);
            min-height: 100vh;
            color: var(--ink);
            line-height: 1.55;
        }
        
        /* Glassmorphism Header */
        .header {
            background: rgba(255, 254, 250, 0.97);
            box-shadow: 0 2px 12px rgba(23, 35, 29, 0.08);
            position: sticky;
            top: 0;
            z-index: 1000;
            border-bottom: 1px solid var(--line);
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
            background: var(--green);
            border-radius: 12px;
            display: flex;
            align-items: center;
            justify-content: center;
            font-size: 1.5rem;
            color: white;
            box-shadow: 0 4px 12px rgba(23, 107, 77, 0.2);
        }
        
        .logo-text {
            font-size: 1.5rem;
            font-weight: 800;
            color: var(--ink);
        }
        
        .logo-sub {
            font-size: 0.8rem;
            color: var(--muted);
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
            color: var(--ink);
            font-weight: 650;
            transition: all 0.3s ease;
            position: relative;
            padding: 0.5rem 0;
        }
        
        .nav-link:hover {
            color: var(--green-dark);
        }
        
        .nav-link::after {
            content: '';
            position: absolute;
            bottom: 0;
            left: 0;
            width: 0;
            height: 2px;
            background: var(--orange);
            transition: width 0.3s ease;
        }
        
        .nav-link:hover::after {
            width: 100%;
        }

        a:focus-visible, button:focus-visible, input:focus-visible, [role="button"]:focus-visible {
            outline: 3px solid var(--orange);
            outline-offset: 3px;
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
                <div class="logo-sub">Smooth, high-quality MP4</div>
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