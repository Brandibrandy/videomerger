<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>

<!-- Flash Message Container -->
<div id="flashMessageContainer" style="position: fixed; top: 80px; right: 20px; z-index: 9999; max-width: 400px; width: calc(100% - 40px); pointer-events: none;"></div>

<style>
    @keyframes spin { to { transform: rotate(360deg); } }
    @keyframes slideIn { to { transform: translateX(0); } }
    @keyframes fadeOut { to { opacity: 0; transform: translateX(100%); visibility: hidden; } }
    @keyframes shimmer { 0% { background-position: -200% 0; } 100% { background-position: 200% 0; } }
    
    .flash-message {
        background: white;
        border-radius: 12px;
        padding: 1rem 1.25rem;
        margin-bottom: 0.75rem;
        box-shadow: 0 10px 40px rgba(0,0,0,0.15);
        display: flex;
        align-items: center;
        gap: 0.75rem;
        transform: translateX(100%);
        animation: slideIn 0.3s ease forwards;
        pointer-events: auto;
        border-left: 4px solid;
    }
    .flash-message.fade-out { animation: fadeOut 0.5s ease forwards; }
    .flash-message.success { border-left-color: #10b981; }
    .flash-message.error { border-left-color: #ef4444; }
    .flash-message.warning { border-left-color: #f59e0b; }
    .flash-message.info { border-left-color: #3b82f6; }
    
    .main-content { max-width: 1400px; margin: 0 auto; padding: 2rem; }
    
    .upload-area {
        background: rgba(255,255,255,0.95);
        border-radius: 28px;
        padding: 2rem 1.5rem;
        text-align: center;
        border: 2px dashed #cbd5e0;
        transition: all 0.3s ease;
        cursor: pointer;
        margin-bottom: 2rem;
        backdrop-filter: blur(10px);
    }
    .upload-area:hover, .upload-area.drag-over { border-color: #667eea; background: rgba(102,126,234,0.1); transform: translateY(-2px); }
    .upload-icon { font-size: 3rem; color: #667eea; margin-bottom: 0.5rem; }
    
    .upload-progress-item {
        background: #f1f5f9;
        border-radius: 12px;
        padding: 0.75rem;
        margin-top: 0.75rem;
        text-align: left;
        transition: all 0.3s ease;
    }
    .upload-progress-bar {
        height: 6px;
        background: #e2e8f0;
        border-radius: 3px;
        overflow: hidden;
        margin: 0.5rem 0;
        position: relative;
    }
    .upload-progress-fill {
        width: 0%;
        height: 100%;
        background: linear-gradient(90deg, #667eea, #764ba2);
        border-radius: 3px;
        transition: width 0.3s ease;
        position: relative;
        overflow: hidden;
    }
    .upload-progress-fill.animating {
        background: linear-gradient(90deg, #667eea, #764ba2, #667eea);
        background-size: 200% 100%;
        animation: shimmer 1.5s infinite;
    }
    .upload-file-name { font-size: 0.8rem; color: #666; word-break: break-all; display: flex; justify-content: space-between; align-items: center; }
    .upload-status { font-size: 0.75rem; }
    .upload-status.success { color: #10b981; }
    .upload-status.error { color: #ef4444; }
    .upload-status.uploading { color: #667eea; }
    
    .stats-bar {
        background: rgba(255,255,255,0.9);
        border-radius: 20px;
        padding: 0.75rem 1rem;
        margin-bottom: 1rem;
        display: flex;
        justify-content: space-between;
        align-items: center;
        flex-wrap: wrap;
        gap: 0.75rem;
        backdrop-filter: blur(10px);
    }
    .stat-item {
        display: flex;
        align-items: center;
        gap: 0.5rem;
        color: #1a1a2e;
        font-weight: 500;
        font-size: 0.85rem;
    }
    .stat-icon {
        width: 32px;
        height: 32px;
        background: linear-gradient(135deg, #667eea, #764ba2);
        border-radius: 10px;
        display: flex;
        align-items: center;
        justify-content: center;
        color: white;
        font-size: 0.9rem;
    }
    
    .video-grid { 
        display: grid; 
        grid-template-columns: repeat(auto-fill, minmax(280px, 1fr)); 
        gap: 1rem; 
        margin-top: 0.5rem; 
    }
    .video-card {
        background: white;
        border-radius: 16px;
        overflow: hidden;
        box-shadow: 0 2px 10px rgba(0,0,0,0.1);
        transition: all 0.3s ease;
        cursor: grab;
        touch-action: pan-y;
    }
    .video-card:active { cursor: grabbing; }
    .video-card.dragging { opacity: 0.4; }
    .video-card.drag-over { transform: scale(1.02); box-shadow: 0 4px 15px rgba(102,126,234,0.4); border: 2px solid #667eea; }
    .video-card:hover { transform: translateY(-3px); box-shadow: 0 6px 20px rgba(102,126,234,0.2); }
    
    .video-preview {
        position: relative;
        background: #000;
        aspect-ratio: 16/9;
    }
    .video-preview video {
        width: 100%;
        height: 100%;
        object-fit: cover;
        cursor: pointer;
    }
    .drag-handle {
        position: absolute;
        top: 8px;
        left: 8px;
        background: rgba(0,0,0,0.6);
        color: white;
        padding: 4px 8px;
        border-radius: 16px;
        font-size: 0.65rem;
        cursor: grab;
        z-index: 10;
        display: flex;
        align-items: center;
        gap: 4px;
    }
    .order-badge {
        position: absolute;
        top: 8px;
        right: 8px;
        background: rgba(102,126,234,0.9);
        color: white;
        width: 28px;
        height: 28px;
        border-radius: 50%;
        display: flex;
        align-items: center;
        justify-content: center;
        font-weight: bold;
        font-size: 0.85rem;
        z-index: 10;
    }
    .video-info {
        padding: 0.75rem;
        background: white;
    }
    .video-title {
        font-weight: 600;
        margin-bottom: 0.3rem;
        color: #1a1a2e;
        font-size: 0.8rem;
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
    }
    .video-meta {
        font-size: 0.7rem;
        color: #666;
        display: flex;
        justify-content: space-between;
        margin-bottom: 0.5rem;
    }
    .remove-video {
        background: #ef4444;
        color: white;
        border: none;
        padding: 0.4rem;
        border-radius: 8px;
        cursor: pointer;
        width: 100%;
        font-weight: 600;
        font-size: 0.75rem;
        transition: all 0.3s ease;
    }
    .remove-video:hover { background: #dc2626; }
    
    .action-buttons {
        display: flex;
        gap: 0.75rem;
        justify-content: center;
        margin: 1.5rem 0;
        flex-wrap: wrap;
    }
    .btn {
        padding: 0.6rem 1.2rem;
        border: none;
        border-radius: 40px;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.3s ease;
        font-size: 0.9rem;
    }
    .btn-primary { background: linear-gradient(135deg, #667eea, #764ba2); color: white; }
    .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 4px 12px rgba(102,126,234,0.4); }
    .btn-primary:disabled { opacity: 0.5; cursor: not-allowed; transform: none; }
    .btn-secondary { background: #10b981; color: white; }
    .btn-secondary:hover { background: #059669; transform: translateY(-2px); }
    .btn-danger { background: #ef4444; color: white; }
    .btn-danger:hover { background: #dc2626; transform: translateY(-2px); }
    
    .progress-section {
        background: white;
        border-radius: 24px;
        padding: 1.5rem;
        margin-top: 1.5rem;
        text-align: center;
        box-shadow: 0 2px 15px rgba(0,0,0,0.1);
    }
    .progress-circle {
        width: 90px;
        height: 90px;
        margin: 0 auto 1rem;
        position: relative;
    }
    .progress-ring { transform: rotate(-90deg); }
    .progress-ring-circle {
        fill: none;
        stroke: #667eea;
        stroke-width: 6;
        stroke-linecap: round;
        stroke-dasharray: 283;
        stroke-dashoffset: 283;
        transition: stroke-dashoffset 0.3s ease;
    }
    .progress-bg { fill: none; stroke: #e2e8f0; stroke-width: 6; }
    .progress-percent {
        position: absolute;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        font-size: 1.2rem;
        font-weight: bold;
        color: #667eea;
    }
    
    .preview-section {
        background: white;
        border-radius: 24px;
        overflow: hidden;
        margin-top: 1.5rem;
        box-shadow: 0 2px 15px rgba(0,0,0,0.1);
    }
    .preview-video {
        width: 100%;
        max-height: 350px;
        background: #000;
    }
    .preview-controls {
        display: flex;
        gap: 0.75rem;
        justify-content: center;
        padding: 1rem;
        flex-wrap: wrap;
    }
    
    .empty-state {
        text-align: center;
        padding: 2rem;
        color: white;
        background: rgba(255,255,255,0.1);
        border-radius: 20px;
    }
    
    .section-title {
        color: white;
        margin: 0.5rem 0 0.75rem;
        font-size: 1rem;
        font-weight: 600;
    }
    
    .upload-queue {
        margin-top: 1rem;
        max-height: 200px;
        overflow-y: auto;
    }
    
    @media (max-width: 768px) {
        .main-content { padding: 0.75rem; }
        .video-grid { grid-template-columns: 1fr; gap: 0.75rem; }
        .action-buttons { flex-direction: column; }
        .btn { width: 100%; text-align: center; padding: 0.6rem; }
        .stats-bar { flex-direction: column; text-align: center; gap: 0.5rem; }
        .upload-area { padding: 1.5rem 1rem; }
        .upload-icon { font-size: 2rem; }
        h1 { font-size: 1.25rem !important; }
        .stat-item { justify-content: center; }
    }
    
    @media (max-width: 480px) {
        .video-card { font-size: 0.75rem; }
        .video-meta { flex-direction: column; gap: 0.2rem; }
        .drag-handle { display: none; }
    }

    .main-content { max-width: 1120px; }
    .main-content > h1 { color: var(--ink) !important; font-weight: 800; letter-spacing: -0.035em; }
    .upload-area {
        background: var(--surface);
        border-color: #87958a;
        box-shadow: 0 12px 30px rgba(23, 35, 29, 0.06);
    }
    .upload-area:hover, .upload-area.drag-over { border-color: var(--green); background: #f0f5ed; }
    .upload-icon, .upload-status.uploading { color: var(--green); }
    .upload-file-name, .video-meta { color: var(--muted); }
    .upload-progress-fill, .upload-progress-fill.animating { background: var(--green); }
    .stats-bar, .video-card, .progress-section, .preview-section, .upload-progress-item {
        background: var(--surface);
        border: 1px solid var(--line);
        box-shadow: 0 8px 24px rgba(23, 35, 29, 0.06);
    }
    .stat-item { color: var(--ink); font-weight: 650; }
    .stat-icon { background: var(--green); }
    .stat-item:nth-child(2) .stat-icon, .stat-item:nth-child(4) .stat-icon { background: var(--orange); }
    .video-card { cursor: grab; }
    .video-card:hover { box-shadow: 0 12px 28px rgba(23, 35, 29, 0.12); }
    .video-card.drag-over { border: 2px solid var(--green); box-shadow: 0 8px 20px rgba(23, 107, 77, 0.16); }
    .order-badge { background: var(--green); }
    .video-title { font-size: 0.95rem; font-weight: 750; }
    .video-meta { font-size: 0.82rem; }
    .remove-video, .btn-danger { background: var(--danger); }
    .remove-video:hover, .btn-danger:hover { background: #801515; }
    .btn { font-size: 0.95rem; font-weight: 750; }
    .btn-primary { background: var(--green); }
    .btn-primary:hover { background: var(--green-dark); box-shadow: 0 6px 16px rgba(23, 107, 77, 0.2); }
    .btn-secondary { background: #9a451f; }
    .btn-secondary:hover { background: #783316; }
    .progress-ring-circle { stroke: var(--green); }
    .progress-percent { color: var(--green-dark); }
    .empty-state {
        color: var(--ink);
        background: var(--surface);
        border: 1px dashed #87958a;
    }
    .section-title { color: var(--ink); font-weight: 800; }
    .merge-note { margin: -1rem auto 1.5rem; max-width: 780px; color: var(--muted); text-align: center; font-size: 0.92rem; }
    .flash-message { color: var(--ink); border: 1px solid var(--line); }
    .flash-message.info { border-left-color: var(--green); }
    .upload-status.error { color: var(--danger); }
    .upload-area:focus-visible { outline: 3px solid var(--orange); outline-offset: 4px; }
</style>

<div class="main-content">
    <h1 style="text-align: center; margin-bottom: 1rem; font-size: clamp(1.5rem, 5vw, 2.4rem);">
        <i class="fas fa-cut"></i> Merge Videos Seamlessly
    </h1>
    <p class="merge-note">Upload and Arrange many videos to create one smooth video.</p>
    
    <div id="uploadArea" class="upload-area" role="button" tabindex="0" aria-label="Choose or drop video files" onclick="document.getElementById('fileInput').click()">
        <div class="upload-icon"><i class="fas fa-cloud-upload-alt"></i></div>
        <h3 style="font-size: clamp(1rem, 4vw, 1.2rem);">Click or Drag & Drop Videos Here</h3>
        <p style="color: var(--muted); font-size: 0.9rem; margin-top: 0.3rem;">MP4, AVI, MOV, MKV, WEBM, FLV, WMV, or M4V (up to 2 GB each)</p>
        <input type="file" id="fileInput" multiple accept=".mp4,.avi,.mov,.mkv,.webm,.flv,.wmv,.m4v" aria-label="Select video files" style="display: none;">
        
        <div id="uploadQueue" class="upload-queue"></div>
    </div>
    
    <div id="statsBar" style="display: none;">
        <div class="stats-bar">
            <div class="stat-item">
                <div class="stat-icon"><i class="fas fa-video"></i></div>
                <div><strong id="videoCount">0</strong> Videos</div>
            </div>
            <div class="stat-item">
                <div class="stat-icon"><i class="fas fa-clock"></i></div>
                <div><strong id="totalDuration">0s</strong> Total Duration</div>
            </div>
            <div class="stat-item">
                <div class="stat-icon"><i class="fas fa-database"></i></div>
                <div><strong id="totalSize">0 MB</strong> Total Size</div>
            </div>
            <div class="stat-item">
                <div class="stat-icon"><i class="fas fa-arrows-alt"></i></div>
                <div>Drag to reorder</div>
            </div>
        </div>
    </div>
    
    <div id="videosContainer"></div>
    
    <div id="actionButtons" style="display: none;">
        <div class="action-buttons">
            <button id="mergeBtn" class="btn btn-primary"><i class="fas fa-play"></i> Merge Videos</button>
            <button id="clearAllBtn" class="btn btn-danger"><i class="fas fa-trash-alt"></i> Clear All</button>
        </div>
    </div>
    
    <div id="progressSection" style="display: none;"></div>
    <div id="previewSection" style="display: none;"></div>
</div>

<script>
    var currentMergeId = null;
    var statusCheckInterval = null;
    var uploadedVideos = [];
    var customOrder = null;
    var dragSourceIndex = null;

    function showFlash(message, type, duration) {
        type = type || 'info';
        duration = duration || 5000;
        var container = document.getElementById('flashMessageContainer');
        var messageId = 'flash_' + Date.now();
        var icon = '';
        var color = '';
        
        if (type === 'success') { icon = 'fa-check-circle'; color = '#10b981'; }
        else if (type === 'error') { icon = 'fa-exclamation-circle'; color = '#ef4444'; }
        else if (type === 'warning') { icon = 'fa-exclamation-triangle'; color = '#f59e0b'; }
        else { icon = 'fa-info-circle'; color = '#176b4d'; }
        
        var html = '<div id="' + messageId + '" class="flash-message ' + type + '">' +
            '<i class="fas ' + icon + '" style="color: ' + color + '"></i>' +
            '<div class="flash-content">' + escapeHtml(message) + '</div>' +
            '<i class="fas fa-times" style="cursor:pointer" onclick="closeFlash(\'' + messageId + '\')"></i>' +
            '</div>';
        
        container.insertAdjacentHTML('beforeend', html);
        setTimeout(function() { closeFlash(messageId); }, duration);
    }

    function closeFlash(id) {
        var el = document.getElementById(id);
        if (el) {
            el.classList.add('fade-out');
            setTimeout(function() { if(el) el.remove(); }, 500);
        }
    }

    function escapeHtml(text) {
        var div = document.createElement('div');
        div.textContent = text;
        return div.innerHTML;
    }

    document.addEventListener('DOMContentLoaded', function() {
        loadVideos();
        setupDragAndDrop();
    });

    function setupDragAndDrop() {
        var area = document.getElementById('uploadArea');
        area.addEventListener('dragover', function(e) {
            e.preventDefault();
            area.classList.add('drag-over');
        });
        area.addEventListener('dragleave', function() {
            area.classList.remove('drag-over');
        });
        area.addEventListener('drop', function(e) {
            e.preventDefault();
            area.classList.remove('drag-over');
            var files = Array.from(e.dataTransfer.files);
            if (files.length > 0) {
                uploadFiles(files);
            }
        });
        area.addEventListener('keydown', function(e) {
            if (e.key === 'Enter' || e.key === ' ') {
                e.preventDefault();
                document.getElementById('fileInput').click();
            }
        });
        document.getElementById('fileInput').addEventListener('change', function(e) {
            var files = Array.from(e.target.files);
            if (files.length > 0) {
                uploadFiles(files);
            }
            e.target.value = '';
        });
    }

    async function uploadFiles(files) {
        var supportedVideo = /\.(mp4|avi|mov|mkv|webm|flv|wmv|m4v)$/i;
        var videoFiles = files.filter(function(f) { return supportedVideo.test(f.name); });
        if (videoFiles.length === 0) {
            showFlash('Please select valid video files', 'warning');
            return;
        }
        
        for (var i = 0; i < videoFiles.length; i++) {
            await uploadSingleFile(videoFiles[i]);
        }
    }

    async function uploadSingleFile(file) {
        var queueDiv = document.getElementById('uploadQueue');
        var progressId = 'upload_' + Date.now() + '_' + Math.random();
        
        var progressHtml = '<div id="' + progressId + '" class="upload-progress-item">' +
            '<div class="upload-file-name">' + escapeHtml(file.name) + ' <span class="upload-status uploading"><i class="fas fa-spinner fa-pulse"></i> Uploading...</span></div>' +
            '<div class="upload-progress-bar"><div class="upload-progress-fill animating" style="width: 0%;"></div></div>' +
            '</div>';
        
        queueDiv.insertAdjacentHTML('beforeend', progressHtml);
        
        var formData = new FormData();
        formData.append('video', file);
        
        var progressElement = document.getElementById(progressId);
        var fillElement = progressElement.querySelector('.upload-progress-fill');
        var statusElement = progressElement.querySelector('.upload-status');
        
        try {
            var response = await new Promise(function(resolve, reject) {
                var request = new XMLHttpRequest();
                request.open('POST', '/api/upload');
                request.upload.addEventListener('progress', function(event) {
                    if (event.lengthComputable) {
                        var percent = Math.round((event.loaded / event.total) * 100);
                        fillElement.style.width = percent + '%';
                        statusElement.textContent = 'Uploading ' + percent + '%';
                    }
                });
                request.addEventListener('load', function() { resolve(request); });
                request.addEventListener('error', function() { reject(new Error('Network error during upload')); });
                request.send(formData);
            });

            var result;
            try {
                result = JSON.parse(response.responseText);
            } catch (parseError) {
                throw new Error('The server returned an invalid upload response');
            }
            if (response.status < 200 || response.status >= 300 || !result.success) {
                throw new Error(result.message || 'Upload failed with HTTP ' + response.status);
            }

            if (progressElement) {
                fillElement.style.width = '100%';
                fillElement.classList.remove('animating');
                statusElement.textContent = 'Uploaded';
                statusElement.className = 'upload-status success';
                setTimeout(function() { if(progressElement) progressElement.remove(); }, 1500);
                showFlash(file.name + ' uploaded!', 'success');
                await loadVideos();
            }
        } catch (error) {
            if (progressElement) {
                fillElement.classList.remove('animating');
                statusElement.textContent = 'Failed';
                statusElement.className = 'upload-status error';
                setTimeout(function() { if(progressElement) progressElement.remove(); }, 3000);
            }
            showFlash('Could not upload ' + file.name + ': ' + error.message, 'error');
        }
    }

    async function loadVideos() {
        try {
            var response = await fetch('/api/upload');
            if (!response.ok) throw new Error('HTTP ' + response.status);
            var result = await response.json();
            if (!result.success || !Array.isArray(result.data)) {
                throw new Error(result.message || 'The server returned an invalid video list');
            }
            if (customOrder) {
                var orderedVideos = [];
                for (var i = 0; i < customOrder.length; i++) {
                    for (var j = 0; j < result.data.length; j++) {
                        if (result.data[j].id === customOrder[i]) {
                            orderedVideos.push(result.data[j]);
                            break;
                        }
                    }
                }
                for (var k = 0; k < result.data.length; k++) {
                    if (!orderedVideos.some(function(video) { return video.id === result.data[k].id; })) {
                        orderedVideos.push(result.data[k]);
                    }
                }
                uploadedVideos = orderedVideos;
                customOrder = uploadedVideos.map(function(video) { return video.id; });
            } else {
                uploadedVideos = result.data;
            }
            renderVideos(uploadedVideos);
            updateStats();

            var actionDiv = document.getElementById('actionButtons');
            var statsBar = document.getElementById('statsBar');
            if (uploadedVideos.length >= 2) {
                if (actionDiv) actionDiv.style.display = 'block';
                if (statsBar) statsBar.style.display = 'block';
            } else if (uploadedVideos.length > 0) {
                if (actionDiv) actionDiv.style.display = 'none';
                if (statsBar) statsBar.style.display = 'block';
            } else {
                if (actionDiv) actionDiv.style.display = 'none';
                if (statsBar) statsBar.style.display = 'none';
                customOrder = null;
            }
        } catch (error) {
            console.error('Error loading videos:', error);
            showFlash('Could not load your videos: ' + error.message, 'error');
        }
    }

    function updateStats() {
        var totalSize = 0;
        var totalDuration = 0;
        for (var i = 0; i < uploadedVideos.length; i++) {
            totalSize += uploadedVideos[i].fileSize;
            totalDuration += (uploadedVideos[i].duration || 0);
        }
        var videoCountEl = document.getElementById('videoCount');
        var totalDurationEl = document.getElementById('totalDuration');
        var totalSizeEl = document.getElementById('totalSize');
        if (videoCountEl) videoCountEl.textContent = uploadedVideos.length;
        if (totalDurationEl) totalDurationEl.textContent = formatDuration(totalDuration);
        if (totalSizeEl) totalSizeEl.textContent = formatBytes(totalSize);
    }

    function renderVideos(videos) {
        var container = document.getElementById('videosContainer');
        if (!container) return;
        
        if (videos.length === 0) {
            container.innerHTML = '<div class="empty-state"><i class="fas fa-video" style="font-size: 2rem; margin-bottom: 0.5rem; display: block"></i><p>No videos uploaded yet. Upload some videos to get started!</p></div>';
            return;
        }
        
        var html = '<h2 class="section-title"><i class="fas fa-list"></i> Uploaded Videos <span style="font-size:0.7rem;">(Drag to reorder)</span></h2><div class="video-grid" id="videoGrid">';
        for (var i = 0; i < videos.length; i++) {
            var v = videos[i];
            html += '<div class="video-card" data-index="' + i + '" data-video-id="' + v.id + '" draggable="true">' +
                '<div class="video-preview">' +
                '<div class="drag-handle"><i class="fas fa-grip-vertical"></i> Drag</div>' +
                '<div class="order-badge">' + (i + 1) + '</div>' +
                '<video controls preload="metadata" style="width:100%;height:100%;object-fit:cover;">' +
                    '<source src="/api/upload/' + v.id + '">' +
                '</video>' +
                '</div>' +
                '<div class="video-info">' +
                '<div class="video-title" title="' + escapeHtml(v.originalFileName) + '">' +
                '<i class="fas fa-file-video"></i> ' + (v.originalFileName.length > 30 ? v.originalFileName.substring(0, 27) + '...' : v.originalFileName) +
                '</div>' +
                '<div class="video-meta">' +
                '<span><i class="fas fa-database"></i> ' + formatBytes(v.fileSize) + '</span>' +
                '<span><i class="fas fa-clock"></i> ' + (v.duration ? formatDuration(v.duration) : 'Unknown') + '</span>' +
                '</div>' +
                '<button class="remove-video" onclick="removeVideo(\'' + v.id + '\', ' + i + ')"><i class="fas fa-trash"></i> Remove</button>' +
                '</div>' +
                '</div>';
        }
        html += '</div>';
        container.innerHTML = html;
        
        var cards = document.querySelectorAll('.video-card');
        for (var k = 0; k < cards.length; k++) {
            cards[k].addEventListener('dragstart', handleDragStart);
            cards[k].addEventListener('dragover', handleDragOver);
            cards[k].addEventListener('drop', handleDrop);
            cards[k].addEventListener('dragend', handleDragEnd);
            cards[k].addEventListener('touchstart', handleTouchStart, {passive: false});
            cards[k].addEventListener('touchmove', handleTouchMove, {passive: false});
            cards[k].addEventListener('touchend', handleTouchEnd);
        }
    }
    
    var touchStartIndex = null;
    var touchTargetCard = null;
    
    function handleTouchStart(e) {
        if (e.target.closest('video, button, input, a')) return;
        e.preventDefault();
        touchTargetCard = e.target.closest('.video-card');
        if (touchTargetCard) {
            touchStartIndex = parseInt(touchTargetCard.getAttribute('data-index'));
            touchTargetCard.style.opacity = '0.5';
        }
    }
    
    function handleTouchMove(e) {
        if (touchStartIndex === null) return;
        e.preventDefault();
        var touch = e.touches[0];
        var elem = document.elementFromPoint(touch.clientX, touch.clientY);
        if (!elem) return;
        var targetCard = elem.closest('.video-card');
        if (targetCard && targetCard !== touchTargetCard) {
            var targetIndex = parseInt(targetCard.getAttribute('data-index'));
            if (touchStartIndex !== null && touchStartIndex !== targetIndex) {
                reorderVideos(touchStartIndex, targetIndex);
                touchStartIndex = targetIndex;
            }
        }
    }
    
    function handleTouchEnd(e) {
        if (touchStartIndex !== null) e.preventDefault();
        if (touchTargetCard) touchTargetCard.style.opacity = '';
        touchStartIndex = null;
        touchTargetCard = null;
    }
    
    function handleDragStart(e) {
        dragSourceIndex = parseInt(e.target.closest('.video-card').getAttribute('data-index'));
        e.target.closest('.video-card').classList.add('dragging');
        e.dataTransfer.effectAllowed = 'move';
    }
    
    function handleDragOver(e) {
        e.preventDefault();
        var targetCard = e.target.closest('.video-card');
        if (targetCard && parseInt(targetCard.getAttribute('data-index')) !== dragSourceIndex) {
            targetCard.classList.add('drag-over');
        }
    }
    
    function handleDrop(e) {
        e.preventDefault();
        var targetCard = e.target.closest('.video-card');
        if (targetCard) {
            var targetIndex = parseInt(targetCard.getAttribute('data-index'));
            if (dragSourceIndex !== null && dragSourceIndex !== targetIndex) {
                reorderVideos(dragSourceIndex, targetIndex);
            }
        }
    }
    
    function handleDragEnd(e) {
        var cards = document.querySelectorAll('.video-card');
        for (var i = 0; i < cards.length; i++) {
            cards[i].classList.remove('dragging', 'drag-over');
        }
        dragSourceIndex = null;
    }
    
    function reorderVideos(fromIndex, toIndex) {
        var reordered = [...uploadedVideos];
        var moved = reordered[fromIndex];
        reordered.splice(fromIndex, 1);
        reordered.splice(toIndex, 0, moved);
        uploadedVideos = reordered;
        
        customOrder = uploadedVideos.map(function(v) { return v.id; });
        
        renderVideos(uploadedVideos);
        showFlash('Video order updated. Merge will use this order.', 'success');
    }

    async function removeVideo(videoId, index) {
        if (!confirm('Remove this video?')) return;
        
        var videoCards = document.querySelectorAll('.video-card');
        if (videoCards[index]) {
            var videoElement = videoCards[index].querySelector('video');
            if (videoElement) {
                videoElement.pause();
                videoElement.src = '';
                videoElement.load();
            }
        }
        
        try {
            var response = await fetch('/api/upload/' + videoId, { method: 'DELETE' });
            if (response.ok) {
                uploadedVideos.splice(index, 1);
                if (customOrder) {
                    customOrder = customOrder.filter(function(id) { return id !== videoId; });
                }
                renderVideos(uploadedVideos);
                updateStats();
                showFlash('Video removed', 'success');
                
                var actionDiv = document.getElementById('actionButtons');
                var statsBar = document.getElementById('statsBar');
                if (uploadedVideos.length >= 2) {
                    if (actionDiv) actionDiv.style.display = 'block';
                    if (statsBar) statsBar.style.display = 'block';
                } else if (uploadedVideos.length > 0) {
                    if (actionDiv) actionDiv.style.display = 'none';
                    if (statsBar) statsBar.style.display = 'block';
                } else {
                    if (actionDiv) actionDiv.style.display = 'none';
                    if (statsBar) statsBar.style.display = 'none';
                    customOrder = null;
                    var container = document.getElementById('videosContainer');
                    if (container) {
                        container.innerHTML = '<div class="empty-state"><i class="fas fa-video" style="font-size: 2rem; margin-bottom: 0.5rem; display: block"></i><p>No videos uploaded yet. Upload some videos to get started!</p></div>';
                    }
                }
            } else {
                showFlash('Failed to remove', 'error');
            }
        } catch (error) {
            showFlash('Error removing video', 'error');
        }
    }

    var mergeBtn = document.getElementById('mergeBtn');
    if (mergeBtn) {
        mergeBtn.addEventListener('click', async function() {
            if (uploadedVideos.length < 2) {
                showFlash('Need at least 2 videos', 'warning');
                return;
            }
            
            var videoOrder = uploadedVideos.map(function(v) { return v.id; });
            
            var firstName = uploadedVideos[0].originalFileName;
            var baseName = firstName.substring(0, firstName.lastIndexOf('.')) || firstName;
            var fileName = baseName + '_merged';
            
            var btn = document.getElementById('mergeBtn');
            btn.disabled = true;
            btn.innerHTML = '<i class="fas fa-spinner fa-pulse"></i> Starting Merge...';
            
            var uploadArea = document.getElementById('uploadArea');
            var statsBar = document.getElementById('statsBar');
            if (uploadArea) uploadArea.style.display = 'none';
            if (statsBar) statsBar.style.display = 'none';
            
            try {
                var response = await fetch('/api/merge', {
                    method: 'POST',
                    headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                    body: 'fileName=' + encodeURIComponent(fileName) + '&order=' + encodeURIComponent(JSON.stringify(videoOrder))
                });
                var result = await response.json();
                if (result.success) {
                    currentMergeId = result.data;
                    showFlash('Merge started! Processing your videos...', 'success');
                    showProgressInterface();
                    startStatusCheck();
                } else {
                    showFlash('Failed: ' + result.message, 'error');
                    btn.disabled = false;
                    btn.innerHTML = '<i class="fas fa-play"></i> Merge Videos';
                    if (uploadArea) uploadArea.style.display = 'block';
                    if (statsBar) statsBar.style.display = 'block';
                }
            } catch (error) {
                showFlash('Error starting merge', 'error');
                btn.disabled = false;
                btn.innerHTML = '<i class="fas fa-play"></i> Merge Videos';
                if (uploadArea) uploadArea.style.display = 'block';
                if (statsBar) statsBar.style.display = 'block';
            }
        });
    }
    
    var clearAllBtn = document.getElementById('clearAllBtn');
    if (clearAllBtn) {
        clearAllBtn.addEventListener('click', async function() {
            if (!confirm('Clear all videos? This cannot be undone.')) return;
            
            var allVideos = document.querySelectorAll('video');
            for (var i = 0; i < allVideos.length; i++) {
                if (allVideos[i]) {
                    allVideos[i].pause();
                    allVideos[i].src = '';
                    allVideos[i].load();
                }
            }
            
            try {
                await fetch('/api/clear', { method: 'POST' });
                uploadedVideos = [];
                customOrder = null;
                
                var videosContainer = document.getElementById('videosContainer');
                if (videosContainer) {
                    videosContainer.innerHTML = '<div class="empty-state"><i class="fas fa-video" style="font-size: 2rem; margin-bottom: 0.5rem; display: block"></i><p>No videos uploaded yet. Upload some videos to get started!</p></div>';
                }
                var previewSection = document.getElementById('previewSection');
                if (previewSection) {
                    previewSection.innerHTML = '';
                    previewSection.style.display = 'none';
                }
                var progressSection = document.getElementById('progressSection');
                if (progressSection) {
                    progressSection.innerHTML = '';
                    progressSection.style.display = 'none';
                }
                var actionDiv = document.getElementById('actionButtons');
                if (actionDiv) actionDiv.style.display = 'none';
                var statsBarEl = document.getElementById('statsBar');
                if (statsBarEl) statsBarEl.style.display = 'none';
                var uploadArea = document.getElementById('uploadArea');
                if (uploadArea) uploadArea.style.display = 'block';
                
                if (statusCheckInterval) {
                    clearInterval(statusCheckInterval);
                    statusCheckInterval = null;
                }
                currentMergeId = null;
                
                var mergeButton = document.getElementById('mergeBtn');
                if (mergeButton) {
                    mergeButton.disabled = false;
                    mergeButton.innerHTML = '<i class="fas fa-play"></i> Merge Videos';
                }
                
                var flashContainer = document.getElementById('flashMessageContainer');
                if (flashContainer) flashContainer.innerHTML = '';
                
                showFlash('All videos cleared', 'success');
                
            } catch (error) {
                showFlash('Error clearing videos', 'error');
            }
        });
    }

    function showProgressInterface() {
        var actionDiv = document.getElementById('actionButtons');
        var progressSection = document.getElementById('progressSection');
        
        if (actionDiv) actionDiv.style.display = 'none';
        if (progressSection) {
            progressSection.style.display = 'block';
            progressSection.innerHTML = '<div class="progress-section">' +
                '<div class="progress-circle">' +
                '<svg class="progress-ring" width="90" height="90">' +
                '<circle class="progress-bg" cx="45" cy="45" r="40"/>' +
                '<circle class="progress-ring-circle" cx="45" cy="45" r="40"/>' +
                '</svg>' +
                '<div class="progress-percent">0%</div>' +
                '</div>' +
                '<h3 style="font-size: 1rem;"><i class="fas fa-sync-alt fa-spin"></i> Merging Videos</h3>' +
                '<p id="progressStatus" style="font-size: 0.95rem;">Preparing clips for a smooth join...</p>' +
                '<p style="color: var(--muted); font-size: 0.85rem;">Keep this page open while the high-quality MP4 is being encoded.</p>' +
                '</div>';
        }
    }

    function startStatusCheck() {
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        statusCheckInterval = setInterval(async function() {
            if (!currentMergeId) return;
            try {
                var response = await fetch('/api/status?mergeId=' + currentMergeId);
                var result = await response.json();
                if (result.success && result.data) {
                    var status = result.data;
                    updateProgress(status.progress || 0);
                    if (status.status === 'COMPLETED') {
                        clearInterval(statusCheckInterval);
                        showCompletedInterface(status.mergeId);
                    } else if (status.status === 'FAILED') {
                        clearInterval(statusCheckInterval);
                        showFlash('Merge failed: ' + (status.errorMessage || 'Unknown error'), 'error');
                        resetInterface();
                    }
                }
            } catch (error) {
                console.error('Status error:', error);
            }
        }, 2000);
    }

    function updateProgress(percent) {
        var circle = document.querySelector('.progress-ring-circle');
        var percentText = document.querySelector('.progress-percent');
        if (circle && percentText) {
            var radius = 40;
            var circumference = 2 * Math.PI * radius;
            var offset = circumference - (percent / 100) * circumference;
            circle.style.strokeDasharray = circumference + ' ' + circumference;
            circle.style.strokeDashoffset = offset;
            percentText.textContent = percent + '%';
        }
        var statusText = document.getElementById('progressStatus');
        if (statusText) {
            if (percent < 10) statusText.innerHTML = '<i class="fas fa-film"></i> Preparing clips...';
            else if (percent < 90) statusText.innerHTML = '<i class="fas fa-code-branch"></i> Encoding the continuous video...';
            else if (percent < 100) statusText.innerHTML = '<i class="fas fa-check-circle"></i> Finalizing MP4...';
        }
    }

    function showCompletedInterface(mergeId) {
        var progressSection = document.getElementById('progressSection');
        var previewSection = document.getElementById('previewSection');
        
        if (progressSection) progressSection.style.display = 'none';
        if (previewSection) {
            previewSection.style.display = 'block';
            previewSection.innerHTML = '<div class="preview-section">' +
                '<div style="background: linear-gradient(135deg, #10b981, #059669); padding: 0.75rem; text-align: center;">' +
                '<i class="fas fa-check-circle" style="font-size: 1.5rem; color: white;"></i>' +
                '<h3 style="color: white; margin-top: 0.25rem; font-size: 1rem;">Merge Completed Successfully!</h3>' +
                '</div>' +
                '<video class="preview-video" controls preload="metadata" style="max-height: 300px;">' +
                '<source src="/api/download?mergeId=' + mergeId + '" type="video/mp4">' +
                '</video>' +
                '<div class="preview-controls">' +
                '<button onclick="downloadMergedVideo(\'' + mergeId + '\')" class="btn btn-secondary"><i class="fas fa-download"></i> Download</button>' +
                '<button onclick="clearAllAndReset()" class="btn btn-danger"><i class="fas fa-trash-alt"></i> Clear All</button>' +
                '<button onclick="resetInterface()" class="btn btn-primary"><i class="fas fa-plus"></i> Merge More</button>' +
                '</div>' +
                '</div>';
        }
        showFlash('Merge completed successfully!', 'success');
        
        var mergeButton = document.getElementById('mergeBtn');
        if (mergeButton) {
            mergeButton.disabled = false;
            mergeButton.innerHTML = '<i class="fas fa-play"></i> Merge Videos';
        }
    }

    function downloadMergedVideo(mergeId) {
        window.location.href = '/api/download?mergeId=' + mergeId;
    }

    function clearAllAndReset() {
        var allVideos = document.querySelectorAll('video');
        for (var i = 0; i < allVideos.length; i++) {
            if (allVideos[i]) {
                allVideos[i].pause();
                allVideos[i].src = '';
                allVideos[i].load();
            }
        }
        
        fetch('/api/clear', { method: 'POST' }).then(function(response) {
            if (!response.ok) throw new Error('HTTP ' + response.status);
            uploadedVideos = [];
            customOrder = null;
            resetInterface();
            showFlash('All videos cleared', 'success');
        }).catch(function(error) {
            showFlash('Error clearing videos', 'error');
        });
    }

    function resetInterface() {
        currentMergeId = null;
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        
        var uploadArea = document.getElementById('uploadArea');
        var statsBar = document.getElementById('statsBar');
        var actionDiv = document.getElementById('actionButtons');
        var progressSection = document.getElementById('progressSection');
        var previewSection = document.getElementById('previewSection');
        
        if (uploadArea) uploadArea.style.display = 'block';
        if (statsBar) statsBar.style.display = uploadedVideos.length > 0 ? 'block' : 'none';
        if (actionDiv) actionDiv.style.display = uploadedVideos.length >= 2 ? 'block' : 'none';
        if (progressSection) progressSection.style.display = 'none';
        if (previewSection) previewSection.style.display = 'none';
        
        loadVideos();
        
        var mergeButton = document.getElementById('mergeBtn');
        if (mergeButton) {
            mergeButton.disabled = false;
            mergeButton.innerHTML = '<i class="fas fa-play"></i> Merge Videos';
        }
    }

    function formatBytes(bytes) {
        if (bytes === 0) return '0 Bytes';
        var k = 1024;
        var sizes = ['Bytes', 'KB', 'MB', 'GB'];
        var i = Math.floor(Math.log(bytes) / Math.log(k));
        return parseFloat((bytes / Math.pow(k, i)).toFixed(2)) + ' ' + sizes[i];
    }

    function formatDuration(seconds) {
        if (!seconds) return '0s';
        var hrs = Math.floor(seconds / 3600);
        var mins = Math.floor((seconds % 3600) / 60);
        var secs = Math.floor(seconds % 60);
        if (hrs > 0) return hrs + 'h ' + mins + 'm ' + secs + 's';
        if (mins > 0) return mins + 'm ' + secs + 's';
        return secs + 's';
    }
</script>

<%@ include file="footer.jsp" %>