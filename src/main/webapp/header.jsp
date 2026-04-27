<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<header style="background: rgba(255,255,255,0.98); backdrop-filter: blur(10px); box-shadow: 0 2px 20px rgba(0,0,0,0.08); position: sticky; top: 0; z-index: 1000;">
    <nav style="max-width: 1400px; margin: 0 auto; padding: 16px 24px; display: flex; justify-content: space-between; align-items: center; flex-wrap: wrap; gap: 16px;">
        <!-- Logo -->
        <div style="display: flex; align-items: center; gap: 12px;">
            <div style="font-size: 2rem; animation: wave 2s ease-in-out infinite; transform-origin: 70% 70%; display: inline-block;">
                🎬
            </div>
            <a href="${pageContext.request.contextPath}/home" style="text-decoration: none;">
                <span style="font-size: clamp(1.2rem, 5vw, 1.6rem); font-weight: 800; background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); -webkit-background-clip: text; -webkit-text-fill-color: transparent; background-clip: text;">
                    Video Merger Pro
                </span>
            </a>
        </div>
        
        <!-- Navigation Links -->
        <div style="display: flex; gap: 24px; flex-wrap: wrap;">
            <a href="${pageContext.request.contextPath}/home" style="text-decoration: none; color: #475569; font-weight: 500; transition: all 0.3s ease; padding: 8px 0; position: relative;" 
               onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#475569'">
                Home
                <span style="position: absolute; bottom: 0; left: 0; width: 0; height: 2px; background: linear-gradient(135deg, #667eea, #764ba2); transition: width 0.3s ease;"></span>
            </a>
            <a href="${pageContext.request.contextPath}/about" style="text-decoration: none; color: #475569; font-weight: 500; transition: all 0.3s ease; padding: 8px 0; position: relative;"
               onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#475569'">
                About
                <span style="position: absolute; bottom: 0; left: 0; width: 0; height: 2px; background: linear-gradient(135deg, #667eea, #764ba2); transition: width 0.3s ease;"></span>
            </a>
            <a href="${pageContext.request.contextPath}/faq" style="text-decoration: none; color: #475569; font-weight: 500; transition: all 0.3s ease; padding: 8px 0; position: relative;"
               onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#475569'">
                FAQ
                <span style="position: absolute; bottom: 0; left: 0; width: 0; height: 2px; background: linear-gradient(135deg, #667eea, #764ba2); transition: width 0.3s ease;"></span>
            </a>
            <a href="${pageContext.request.contextPath}/contact" style="text-decoration: none; color: #475569; font-weight: 500; transition: all 0.3s ease; padding: 8px 0; position: relative;"
               onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#475569'">
                Contact
                <span style="position: absolute; bottom: 0; left: 0; width: 0; height: 2px; background: linear-gradient(135deg, #667eea, #764ba2); transition: width 0.3s ease;"></span>
            </a>
            <a href="${pageContext.request.contextPath}/privacy" style="text-decoration: none; color: #475569; font-weight: 500; transition: all 0.3s ease; padding: 8px 0; position: relative;"
               onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#475569'">
                Privacy
                <span style="position: absolute; bottom: 0; left: 0; width: 0; height: 2px; background: linear-gradient(135deg, #667eea, #764ba2); transition: width 0.3s ease;"></span>
            </a>
            <a href="${pageContext.request.contextPath}/terms" style="text-decoration: none; color: #475569; font-weight: 500; transition: all 0.3s ease; padding: 8px 0; position: relative;"
               onmouseover="this.style.color='#667eea'" onmouseout="this.style.color='#475569'">
                Terms
                <span style="position: absolute; bottom: 0; left: 0; width: 0; height: 2px; background: linear-gradient(135deg, #667eea, #764ba2); transition: width 0.3s ease;"></span>
            </a>
        </div>
    </nav>
</header>

<style>
    @keyframes wave {
        0%, 100% { transform: rotate(0deg); }
        25% { transform: rotate(15deg); }
        75% { transform: rotate(-15deg); }
    }
    
    nav a:hover span {
        width: 100%;
    }
</style>