<%-- src/main/webapp/index.jsp --%>
<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>

<style>
    /* Professional Styling */
    .upload-area {
        background: linear-gradient(135deg, rgba(255,255,255,0.95) 0%, rgba(255,255,255,0.98) 100%);
        border-radius: 24px;
        padding: 3rem 2rem;
        text-align: center;
        border: 2px dashed #cbd5e0;
        transition: all 0.3s ease;
        cursor: pointer;
        margin-bottom: 2rem;
    }
    
    .upload-area:hover, .upload-area.drag-over {
        border-color: #667eea;
        background: rgba(102, 126, 234, 0.05);
        transform: translateY(-2px);
    }
    
    .upload-icon {
        font-size: 4rem;
        color: #667eea;
        margin-bottom: 1rem;
    }
    
    .video-grid {
        display: grid;
        grid-template-columns: repeat(auto-fill, minmax(300px, 1fr));
        gap: 1.5rem;
        margin-top: 2rem;
    }
    
    .video-card {
        background: white;
        border-radius: 16px;
        overflow: hidden;
        box-shadow: 0 4px 15px rgba(0, 0, 0, 0.1);
        transition: all 0.3s ease;
        animation: fadeInUp 0.5s ease;
    }
    
    @keyframes fadeInUp {
        from {
            opacity: 0;
            transform: translateY(20px);
        }
        to {
            opacity: 1;
            transform: translateY(0);
        }
    }
    
    .video-card:hover {
        transform: translateY(-5px);
        box-shadow: 0 8px 30px rgba(102, 126, 234, 0.2);
    }
    
    .video-preview {
        position: relative;
        background: #000;
        aspect-ratio: 16/9;
        cursor: pointer;
    }
    
    .video-preview video {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }
    
    .play-overlay {
        position: absolute;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        width: 50px;
        height: 50px;
        background: rgba(102, 126, 234, 0.9);
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 1.5rem;
        transition: all 0.3s ease;
        opacity: 0;
    }
    
    .video-preview:hover .play-overlay {
        opacity: 1;
    }
    
    .video-info {
        padding: 1rem;
    }
    
    .video-title {
        font-weight: 600;
        margin-bottom: 0.5rem;
        color: #1a1a2e;
        font-size: 0.9rem;
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
    }
    
    .video-meta {
        font-size: 0.8rem;
        color: #666;
        display: flex;
        justify-content: space-between;
        margin-bottom: 1rem;
    }
    
    .remove-video {
        background: #ef4444;
        color: white;
        border: none;
        padding: 0.5rem 1rem;
        border-radius: 8px;
        cursor: pointer;
        width: 100%;
        font-weight: 600;
        transition: all 0.3s ease;
    }
    
    .remove-video:hover {
        background: #dc2626;
        transform: scale(0.98);
    }
    
    /* Merge Section */
    .merge-section {
        background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        border-radius: 24px;
        padding: 2rem;
        margin-top: 2rem;
        text-align: center;
        color: white;
        transition: all 0.5s ease;
    }
    
    .merge-btn {
        background: white;
        color: #667eea;
        border: none;
        padding: 1rem 2rem;
        font-size: 1.1rem;
        font-weight: 700;
        border-radius: 50px;
        cursor: pointer;
        transition: all 0.3s ease;
        margin-top: 1rem;
    }
    
    .merge-btn:hover:not(:disabled) {
        transform: scale(1.05);
        box-shadow: 0 10px 30px rgba(0, 0, 0, 0.2);
    }
    
    .merge-btn:disabled {
        opacity: 0.6;
        cursor: not-allowed;
    }
    
    /* Progress Section (Replaces Upload Area During Merge) */
    .progress-section {
        background: white;
        border-radius: 24px;
        padding: 2rem;
        text-align: center;
        animation: fadeInUp 0.5s ease;
    }
    
    .progress-circle {
        width: 120px;
        height: 120px;
        margin: 0 auto 1rem;
        position: relative;
    }
    
    .progress-ring {
        transform: rotate(-90deg);
    }
    
    .progress-ring-circle {
        fill: none;
        stroke: #667eea;
        stroke-width: 8;
        stroke-linecap: round;
        stroke-dasharray: 339.292;
        stroke-dashoffset: 339.292;
        transition: stroke-dashoffset 0.3s ease;
    }
    
    .progress-bg {
        fill: none;
        stroke: #e2e8f0;
        stroke-width: 8;
    }
    
    .progress-percent {
        position: absolute;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        font-size: 1.5rem;
        font-weight: bold;
        color: #667eea;
    }
    
    /* Preview Merged Video Section */
    .preview-section {
        margin-top: 2rem;
        background: white;
        border-radius: 24px;
        overflow: hidden;
        animation: fadeInUp 0.5s ease;
    }
    
    .preview-video {
        width: 100%;
        max-height: 400px;
        background: #000;
    }
    
    .download-btn {
        background: linear-gradient(135deg, #10b981 0%, #059669 100%);
        color: white;
        border: none;
        padding: 1rem 2rem;
        font-size: 1rem;
        font-weight: 600;
        border-radius: 8px;
        cursor: pointer;
        margin: 1rem;
        transition: all 0.3s ease;
    }
    
    .download-btn:hover {
        transform: translateY(-2px);
        box-shadow: 0 5px 15px rgba(16, 185, 129, 0.3);
    }
    
    .empty-state {
        text-align: center;
        padding: 3rem;
        color: #999;
    }
    
    /* Animation for merging */
    @keyframes pulse {
        0%, 100% { transform: scale(1); }
        50% { transform: scale(1.05); }
    }
    
    .pulse-animation {
        animation: pulse 1s ease-in-out infinite;
    }
    
    @media (max-width: 768px) {
        .video-grid {
            grid-template-columns: 1fr;
        }
        
        .merge-section {
            padding: 1.5rem;
        }
    }
</style>

<div class="main-content">
    <h1 style="color: white; text-align: center; margin-bottom: 2rem; text-shadow: 2px 2px 4px rgba(0,0,0,0.2);">
        <i class="fas fa-cut"></i> Merge Videos Seamlessly
    </h1>
    
    <!-- Upload Area -->
    <div id="uploadArea" class="upload-area" onclick="document.getElementById('fileInput').click()">
        <div class="upload-icon">
            <i class="fas fa-cloud-upload-alt"></i>
        </div>
        <h3>Click or Drag & Drop Videos Here</h3>
        <p style="color: #666; margin-top: 0.5rem;">Supports MP4, AVI, MOV, MKV, WEBM (Up to 2GB each)</p>
        <input type="file" id="fileInput" multiple accept="video/mp4,video/avi,video/quicktime,video/x-matroska,video/webm" style="display: none;">
    </div>
    
    <!-- Videos List -->
    <div id="videosContainer"></div>
    
    <!-- Merge Section -->
    <div id="mergeSection" style="display: none;">
        <div class="merge-section">
            <i class="fas fa-object-group" style="font-size: 3rem;"></i>
            <h2>Ready to Merge?</h2>
            <p id="mergeInfo"></p>
            <button id="mergeBtn" class="merge-btn">
                <i class="fas fa-play"></i> Start Merging
            </button>
        </div>
    </div>
    
    <!-- Progress Section (hidden initially) -->
    <div id="progressSection" style="display: none;"></div>
    
    <!-- Preview Section (hidden initially) -->
    <div id="previewSection" style="display: none;"></div>
</div>

<script>
    let currentSessionId = null;
    let currentMergeId = null;
    let statusCheckInterval = null;
    let uploadedVideos = [];
    
    // Load videos on page load
    document.addEventListener('DOMContentLoaded', function() {
        loadVideos();
        setupDragAndDrop();
    });
    
    function setupDragAndDrop() {
        const uploadArea = document.getElementById('uploadArea');
        
        uploadArea.addEventListener('dragover', (e) => {
            e.preventDefault();
            uploadArea.classList.add('drag-over');
        });
        
        uploadArea.addEventListener('dragleave', () => {
            uploadArea.classList.remove('drag-over');
        });
        
        uploadArea.addEventListener('drop', (e) => {
            e.preventDefault();
            uploadArea.classList.remove('drag-over');
            const files = Array.from(e.dataTransfer.files);
            uploadFiles(files);
        });
        
        document.getElementById('fileInput').addEventListener('change', (e) => {
            uploadFiles(Array.from(e.target.files));
            e.target.value = ''; // Reset input
        });
    }
    
    async function uploadFiles(files) {
        const videoFiles = files.filter(f => f.type.startsWith('video/'));
        
        if (videoFiles.length === 0) {
            showFlash('Please select valid video files', 'warning');
            return;
        }
        
        showLoading(true);
        
        for (const file of videoFiles) {
            const formData = new FormData();
            formData.append('video', file);
            
            try {
                const response = await fetch('/video-merger/api/upload', {
                    method: 'POST',
                    body: formData
                });
                
                const result = await response.json();
                
                if (result.success) {
                    showFlash(`${file.name} uploaded successfully!`, 'success');
                    await loadVideos();
                } else {
                    showFlash(`Failed to upload ${file.name}: ${result.message}`, 'error');
                }
            } catch (error) {
                showFlash(`Error uploading ${file.name}`, 'error');
            }
        }
        
        showLoading(false);
    }
    
    async function loadVideos() {
        try {
            const response = await fetch('/video-merger/api/upload');
            const result = await response.json();
            
            if (result.success && result.data) {
                uploadedVideos = result.data;
                renderVideos(result.data);
                
                // Show/hide merge section
                const mergeSection = document.getElementById('mergeSection');
                if (uploadedVideos.length >= 2) {
                    mergeSection.style.display = 'block';
                    const totalSize = uploadedVideos.reduce((sum, v) => sum + v.fileSize, 0);
                    const totalDuration = uploadedVideos.reduce((sum, v) => sum + (v.duration || 0), 0);
                    document.getElementById('mergeInfo').innerHTML = `
                        <i class="fas fa-layer-group"></i> ${uploadedVideos.length} videos selected<br>
                        <small>Total: ${formatBytes(totalSize)} • ${formatDuration(totalDuration)}</small>
                    `;
                } else {
                    mergeSection.style.display = 'none';
                }
            }
        } catch (error) {
            console.error('Error loading videos:', error);
        }
    }
    
    function renderVideos(videos) {
        const container = document.getElementById('videosContainer');
        
        if (videos.length === 0) {
            container.innerHTML = `
                <div class="empty-state">
                    <i class="fas fa-video" style="font-size: 3rem; margin-bottom: 1rem;"></i>
                    <p>No videos uploaded yet. Upload some videos to get started!</p>
                </div>
            `;
            return;
        }
        
        container.innerHTML = `
            <h2 style="color: white; margin-bottom: 1rem;"><i class="fas fa-list"></i> Uploaded Videos (${videos.length})</h2>
            <div class="video-grid">
                ${videos.map(video => `
                    <div class="video-card" data-id="${video.id}">
                        <div class="video-preview" onclick="playVideo('${video.filePath}')">
                            <video>
                                <source src="/video-merager/temp-preview?path=${encodeURIComponent(video.filePath)}" type="video/mp4">
                            </video>
                            <div class="play-overlay">
                                <i class="fas fa-play"></i>
                            </div>
                        </div>
                        <div class="video-info">
                            <div class="video-title" title="${video.originalFileName}">
                                <i class="fas fa-file-video"></i> ${video.originalFileName.length > 30 ? video.originalFileName.substring(0, 27) + '...' : video.originalFileName}
                            </div>
                            <div class="video-meta">
                                <span><i class="fas fa-database"></i> ${formatBytes(video.fileSize)}</span>
                                <span><i class="fas fa-clock"></i> ${video.duration ? formatDuration(video.duration) : 'Unknown'}</span>
                                <span><i class="fas fa-expand"></i> ${video.width || '?'}x${video.height || '?'}</span>
                            </div>
                            <button class="remove-video" onclick="removeVideo('${video.id}')">
                                <i class="fas fa-trash"></i> Remove
                            </button>
                        </div>
                    </div>
                `).join('')}
            </div>
        `;
    }
    
    window.playVideo = function(filePath) {
        // Create modal video player
        const modal = document.createElement('div');
        modal.style.cssText = `
            position: fixed;
            top: 0;
            left: 0;
            right: 0;
            bottom: 0;
            background: rgba(0,0,0,0.9);
            z-index: 10001;
            display: flex;
            justify-content: center;
            align-items: center;
            cursor: pointer;
        `;
        
        const video = document.createElement('video');
        video.controls = true;
        video.autoplay = true;
        video.style.maxWidth = '90%';
        video.style.maxHeight = '90%';
        video.style.borderRadius = '8px';
        
        // Need a servlet to serve video files securely
        video.src = '/video-merger/api/preview?path=' + encodeURIComponent(filePath);
        
        modal.appendChild(video);
        modal.onclick = () => modal.remove();
        document.body.appendChild(modal);
    };
    
    window.removeVideo = async function(videoId) {
        if (!confirm('Remove this video?')) return;
        
        try {
            const response = await fetch(`/video-merger/api/upload/${videoId}`, {
                method: 'DELETE'
            });
            
            if (response.ok) {
                showFlash('Video removed', 'success');
                loadVideos();
            }
        } catch (error) {
            showFlash('Error removing video', 'error');
        }
    };
    
    document.getElementById('mergeBtn')?.addEventListener('click', async function() {
        if (uploadedVideos.length < 2) {
            showFlash('Please upload at least 2 videos to merge', 'warning');
            return;
        }
        
        const fileName = prompt('Enter output file name (without extension):', 'merged_video');
        if (!fileName) return;
        
        showLoading(true);
        
        try {
            const response = await fetch('/video-merger/api/merge', {
                method: 'POST',
                headers: {
                    'Content-Type': 'application/x-www-form-urlencoded',
                },
                body: `fileName=${encodeURIComponent(fileName)}`
            });
            
            const result = await response.json();
            
            if (result.success) {
                currentMergeId = result.data;
                showFlash('Merge started! Processing your videos...', 'success');
                showProgressInterface();
                startStatusCheck();
            } else {
                showFlash('Failed to start merge: ' + result.message, 'error');
            }
        } catch (error) {
            showFlash('Error starting merge', 'error');
        } finally {
            showLoading(false);
        }
    });
    
    function showProgressInterface() {
        // Hide upload area and merge section
        document.getElementById('uploadArea').style.display = 'none';
        document.getElementById('mergeSection').style.display = 'none';
        
        const progressSection = document.getElementById('progressSection');
        progressSection.style.display = 'block';
        progressSection.innerHTML = `
            <div class="progress-section">
                <div class="progress-circle">
                    <svg class="progress-ring" width="120" height="120">
                        <circle class="progress-bg" cx="60" cy="60" r="54" stroke-width="8" fill="none"/>
                        <circle class="progress-ring-circle" cx="60" cy="60" r="54" stroke-width="8" fill="none"/>
                    </svg>
                    <div class="progress-percent">0%</div>
                </div>
                <h3><i class="fas fa-sync-alt fa-spin"></i> Merging Videos</h3>
                <p id="progressStatus">Processing...</p>
                <button onclick="cancelMerge()" class="merge-btn" style="background: #ef4444; color: white; margin-top: 1rem;">
                    <i class="fas fa-stop"></i> Cancel
                </button>
            </div>
        `;
    }
    
    function startStatusCheck() {
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        
        statusCheckInterval = setInterval(async () => {
            if (!currentMergeId) return;
            
            try {
                const response = await fetch(`/video-merger/api/status?mergeId=${currentMergeId}`);
                const result = await response.json();
                
                if (result.success && result.data) {
                    const status = result.data;
                    updateProgress(status.progress || 0);
                    
                    if (status.status === 'COMPLETED') {
                        clearInterval(statusCheckInterval);
                        showPreviewInterface(status.mergeId);
                    } else if (status.status === 'FAILED') {
                        clearInterval(statusCheckInterval);
                        showFlash('Merge failed: ' + (status.errorMessage || 'Unknown error'), 'error');
                        resetInterface();
                    }
                }
            } catch (error) {
                console.error('Status check error:', error);
            }
        }, 2000);
    }
    
    function updateProgress(percent) {
        const circle = document.querySelector('.progress-ring-circle');
        const percentText = document.querySelector('.progress-percent');
        
        if (circle && percentText) {
            const radius = 54;
            const circumference = 2 * Math.PI * radius;
            const offset = circumference - (percent / 100) * circumference;
            circle.style.strokeDasharray = `${circumference} ${circumference}`;
            circle.style.strokeDashoffset = offset;
            percentText.textContent = `${percent}%`;
        }
        
        const statusText = document.getElementById('progressStatus');
        if (statusText) {
            if (percent < 30) statusText.innerHTML = '<i class="fas fa-film"></i> Analyzing videos...';
            else if (percent < 70) statusText.innerHTML = '<i class="fas fa-code-branch"></i> Merging streams...';
            else statusText.innerHTML = '<i class="fas fa-check-circle"></i> Finalizing...';
        }
    }
    
    async function showPreviewInterface(mergeId) {
        try {
            const response = await fetch(`/video-merger/api/status?mergeId=${mergeId}`);
            const result = await response.json();
            
            if (result.success && result.data && result.data.status === 'COMPLETED') {
                const previewSection = document.getElementById('previewSection');
                previewSection.style.display = 'block';
                previewSection.innerHTML = `
                    <div class="preview-section">
                        <video class="preview-video" controls>
                            <source src="/video-merger/api/download?mergeId=${mergeId}" type="video/mp4">
                        </video>
                        <div style="text-align: center; padding: 1rem;">
                            <button onclick="downloadMergedVideo('${mergeId}')" class="download-btn">
                                <i class="fas fa-download"></i> Download Merged Video
                            </button>
                            <button onclick="resetInterface()" class="merge-btn" style="background: #667eea; color: white;">
                                <i class="fas fa-plus"></i> Merge More Videos
                            </button>
                        </div>
                    </div>
                `;
                
                showFlash('Merge completed successfully!', 'success');
            }
        } catch (error) {
            console.error('Preview error:', error);
        }
    }
    
    window.downloadMergedVideo = function(mergeId) {
        window.location.href = `/video-merger/api/download?mergeId=${mergeId}`;
    };
    
    window.cancelMerge = function() {
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        resetInterface();
        showFlash('Merge cancelled', 'warning');
    };
    
    window.resetInterface = function() {
        currentMergeId = null;
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        
        document.getElementById('uploadArea').style.display = 'block';
        document.getElementById('mergeSection').style.display = uploadedVideos.length >= 2 ? 'block' : 'none';
        document.getElementById('progressSection').style.display = 'none';
        document.getElementById('previewSection').style.display = 'none';
        
        loadVideos();
    };
    
    function formatBytes(bytes) {
        if (bytes === 0) return '0 Bytes';
        const k = 1024;
        const sizes = ['Bytes', 'KB', 'MB', 'GB'];
        const i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }
    
    function formatDuration(seconds) {
        if (!seconds) return '0s';
        const hrs = Math.floor(seconds / 3600);
        const mins = Math.floor((seconds % 3600) / 60);
        const secs = Math.floor(seconds % 60);
        
        if (hrs > 0) return `${hrs}h ${mins}m ${secs}s`;
        if (mins > 0) return `${mins}m ${secs}s`;
        return `${secs}s`;
    }
</script>

<%@ include file="footer.jsp" %>