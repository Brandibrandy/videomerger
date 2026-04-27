<%-- src/main/webapp/footer.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<footer style="background: rgba(255, 255, 255, 0.95); backdrop-filter: blur(10px); border-top: 1px solid rgba(0,0,0,0.05); margin-top: 3rem;">
    <div style="max-width: 1400px; margin: 0 auto; padding: 2rem;">
        <div style="display: grid; grid-template-columns: repeat(auto-fit, minmax(250px, 1fr)); gap: 2rem; margin-bottom: 2rem;">
            <div>
                <h3 style="margin-bottom: 1rem; color: #667eea;"><i class="fas fa-film"></i> VideoMerger Pro</h3>
                <p style="color: #666; line-height: 1.6;">Merge videos without quality loss. Fast, secure, and completely free.</p>
            </div>
            <div>
                <h4 style="margin-bottom: 1rem; color: #333;">Quick Links</h4>
                <ul style="list-style: none;">
                    <li style="margin-bottom: 0.5rem;"><a href="${pageContext.request.contextPath}/home" style="color: #666; text-decoration: none;">Home</a></li>
                    <li style="margin-bottom: 0.5rem;"><a href="${pageContext.request.contextPath}/about" style="color: #666; text-decoration: none;">About Us</a></li>
                    <li style="margin-bottom: 0.5rem;"><a href="${pageContext.request.contextPath}/privacy" style="color: #666; text-decoration: none;">Privacy Policy</a></li>
                    <li style="margin-bottom: 0.5rem;"><a href="${pageContext.request.contextPath}/terms" style="color: #666; text-decoration: none;">Terms of Service</a></li>
                </ul>
            </div>
            <div>
                <h4 style="margin-bottom: 1rem; color: #333;">Support</h4>
                <ul style="list-style: none;">
                    <li style="margin-bottom: 0.5rem;"><a href="${pageContext.request.contextPath}/faq" style="color: #666; text-decoration: none;">FAQ</a></li>
                    <li style="margin-bottom: 0.5rem;"><a href="${pageContext.request.contextPath}/contact" style="color: #666; text-decoration: none;">Contact Us</a></li>
                </ul>
            </div>
            <div>
                <h4 style="margin-bottom: 1rem; color: #333;">Follow Us</h4>
                <div style="display: flex; gap: 1rem;">
                    <a href="#" style="color: #667eea; font-size: 1.5rem;"><i class="fab fa-twitter"></i></a>
                    <a href="#" style="color: #667eea; font-size: 1.5rem;"><i class="fab fa-github"></i></a>
                    <a href="#" style="color: #667eea; font-size: 1.5rem;"><i class="fab fa-linkedin"></i></a>
                </div>
            </div>
        </div>
        <div style="text-align: center; padding-top: 2rem; border-top: 1px solid #e2e8f0; color: #999;">
            <p>&copy; 2024 VideoMerger Pro. All rights reserved. | Lossless Video Merging Technology</p>
        </div>
    </div>
</footer>
</body>
</html>