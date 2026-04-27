<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>

<!-- Flash Message Container -->
<div id="flashMessageContainer" style="position: fixed; top: 80px; right: 20px; z-index: 9999; max-width: 400px; width: calc(100% - 40px); pointer-events: none;"></div>

<style>
    @keyframes spin { to { transform: rotate(360deg); } }
    @keyframes slideIn { to { transform: translateX(0); } }
    @keyframes fadeOut { to { opacity: 0; transform: translateX(100%); visibility: hidden; } }
    @keyframes pulse { 0%, 100% { opacity: 1; } 50% { opacity: 0.5; } }
    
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
    
    /* Upload Area */
    .upload-area {
        background: rgba(255,255,255,0.95);
        border-radius: 28px;
        padding: 3rem 2rem;
        text-align: center;
        border: 2px dashed #cbd5e0;
        transition: all 0.3s ease;
        cursor: pointer;
        margin-bottom: 2rem;
        backdrop-filter: blur(10px);
    }
    .upload-area:hover, .upload-area.drag-over { border-color: #667eea; background: rgba(102,126,234,0.1); transform: translateY(-2px); }
    .upload-icon { font-size: 4rem; color: #667eea; margin-bottom: 1rem; }
    
    /* Video Grid */
    .video-grid { 
        display: grid; 
        grid-template-columns: repeat(auto-fill, minmax(320px, 1fr)); 
        gap: 1.5rem; 
        margin-top: 2rem; 
    }
    .video-card {
        background: white;
        border-radius: 20px;
        overflow: hidden;
        box-shadow: 0 4px 20px rgba(0,0,0,0.1);
        transition: all 0.3s ease;
        cursor: grab;
    }
    .video-card:active { cursor: grabbing; }
    .video-card.dragging { opacity: 0.5; cursor: grabbing; }
    .video-card.drag-over { transform: scale(1.02); box-shadow: 0 8px 30px rgba(102,126,234,0.3); }
    .video-card:hover { transform: translateY(-4px); box-shadow: 0 12px 30px rgba(102,126,234,0.2); }
    
    .video-preview {
        position: relative;
        background: #000;
        aspect-ratio: 16/9;
    }
    .video-preview video {
        width: 100%;
        height: 100%;
        object-fit: cover;
    }
    .drag-handle {
        position: absolute;
        top: 10px;
        left: 10px;
        background: rgba(0,0,0,0.6);
        color: white;
        padding: 6px 10px;
        border-radius: 20px;
        font-size: 0.75rem;
        cursor: grab;
        z-index: 10;
        display: flex;
        align-items: center;
        gap: 5px;
    }
    .video-info {
        padding: 1rem;
        background: white;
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
        font-size: 0.75rem;
        color: #666;
        display: flex;
        justify-content: space-between;
        margin-bottom: 0.75rem;
    }
    .remove-video {
        background: #ef4444;
        color: white;
        border: none;
        padding: 0.5rem;
        border-radius: 10px;
        cursor: pointer;
        width: 100%;
        font-weight: 600;
        transition: all 0.3s ease;
    }
    .remove-video:hover { background: #dc2626; }
    
    /* Action Buttons */
    .action-buttons {
        display: flex;
        gap: 1rem;
        justify-content: center;
        margin: 2rem 0;
        flex-wrap: wrap;
    }
    .btn {
        padding: 0.75rem 1.5rem;
        border: none;
        border-radius: 50px;
        font-weight: 600;
        cursor: pointer;
        transition: all 0.3s ease;
        font-size: 1rem;
    }
    .btn-primary { background: linear-gradient(135deg, #667eea, #764ba2); color: white; }
    .btn-primary:hover { transform: translateY(-2px); box-shadow: 0 5px 15px rgba(102,126,234,0.4); }
    .btn-secondary { background: #10b981; color: white; }
    .btn-secondary:hover { background: #059669; transform: translateY(-2px); }
    .btn-danger { background: #ef4444; color: white; }
    .btn-danger:hover { background: #dc2626; transform: translateY(-2px); }
    .btn-outline { background: transparent; border: 2px solid white; color: white; }
    .btn-outline:hover { background: white; color: #667eea; }
    
    /* Progress Section - Inline */
    .progress-section {
        background: white;
        border-radius: 28px;
        padding: 2rem;
        margin-top: 2rem;
        text-align: center;
        box-shadow: 0 4px 20px rgba(0,0,0,0.1);
    }
    .progress-circle {
        width: 100px;
        height: 100px;
        margin: 0 auto 1rem;
        position: relative;
    }
    .progress-ring { transform: rotate(-90deg); }
    .progress-ring-circle {
        fill: none;
        stroke: #667eea;
        stroke-width: 8;
        stroke-linecap: round;
        stroke-dasharray: 283;
        stroke-dashoffset: 283;
        transition: stroke-dashoffset 0.3s ease;
    }
    .progress-bg { fill: none; stroke: #e2e8f0; stroke-width: 8; }
    .progress-percent {
        position: absolute;
        top: 50%;
        left: 50%;
        transform: translate(-50%, -50%);
        font-size: 1.5rem;
        font-weight: bold;
        color: #667eea;
    }
    
    /* Preview Section */
    .preview-section {
        background: white;
        border-radius: 28px;
        overflow: hidden;
        margin-top: 2rem;
        box-shadow: 0 4px 20px rgba(0,0,0,0.1);
    }
    .preview-video {
        width: 100%;
        max-height: 400px;
        background: #000;
    }
    .preview-controls {
        display: flex;
        gap: 1rem;
        justify-content: center;
        padding: 1.5rem;
        flex-wrap: wrap;
    }
    
    .empty-state {
        text-align: center;
        padding: 3rem;
        color: white;
        background: rgba(255,255,255,0.1);
        border-radius: 28px;
    }
    
    .section-title {
        color: white;
        margin-bottom: 1rem;
        font-size: 1.25rem;
        font-weight: 600;
    }
    
    @media (max-width: 768px) {
        .main-content { padding: 1rem; }
        .video-grid { grid-template-columns: 1fr; }
        .action-buttons { flex-direction: column; }
        .btn { width: 100%; text-align: center; }
    }
</style>

<div class="main-content">
    <h1 style="color: white; text-align: center; margin-bottom: 2rem; font-size: clamp(1.5rem, 5vw, 2rem);">
        <i class="fas fa-cut"></i> Merge Videos Seamlessly
    </h1>
    
    <!-- Upload Area -->
    <div id="uploadArea" class="upload-area" onclick="document.getElementById('fileInput').click()">
        <div class="upload-icon"><i class="fas fa-cloud-upload-alt"></i></div>
        <h3>Click or Drag & Drop Videos Here</h3>
        <p style="color: #666; margin-top: 0.5rem;">Supports MP4, AVI, MOV, MKV, WEBM (Up to 2GB each)</p>
        <input type="file" id="fileInput" multiple accept="video/*" style="display: none;">
    </div>
    
    <!-- Videos Container -->
    <div id="videosContainer"></div>
    
    <!-- Action Buttons -->
    <div id="actionButtons" style="display: none;">
        <div class="action-buttons">
            <button id="mergeBtn" class="btn btn-primary"><i class="fas fa-play"></i> Merge Videos</button>
            <button id="clearAllBtn" class="btn btn-danger"><i class="fas fa-trash-alt"></i> Clear All</button>
        </div>
    </div>
    
    <!-- Progress Section (Inline) -->
    <div id="progressSection" style="display: none;"></div>
    
    <!-- Preview Section -->
    <div id="previewSection" style="display: none;"></div>
</div>

<script>
    var currentMergeId = null;
    var statusCheckInterval = null;
    var uploadedVideos = [];
    var dragSourceIndex = null;

    // Flash Message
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
        else { icon = 'fa-info-circle'; color = '#3b82f6'; }
        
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
            uploadFiles(Array.from(e.dataTransfer.files));
        });
        document.getElementById('fileInput').addEventListener('change', function(e) {
            uploadFiles(Array.from(e.target.files));
            e.target.value = '';
        });
    }

    async function uploadFiles(files) {
        var videoFiles = files.filter(function(f) { return f.type.startsWith('video/'); });
        if (videoFiles.length === 0) {
            showFlash('Please select valid video files', 'warning');
            return;
        }
        
        for (var i = 0; i < videoFiles.length; i++) {
            var file = videoFiles[i];
            var formData = new FormData();
            formData.append('video', file);
            try {
                var response = await fetch('/api/upload', { method: 'POST', body: formData });
                var result = await response.json();
                if (result.success) {
                    showFlash(file.name + ' uploaded!', 'success');
                    await loadVideos();
                } else {
                    showFlash('Failed: ' + file.name, 'error');
                }
            } catch (error) {
                showFlash('Error uploading ' + file.name, 'error');
            }
        }
    }

    async function loadVideos() {
        try {
            var response = await fetch('/api/upload');
            var result = await response.json();
            if (result.success && result.data) {
                uploadedVideos = result.data;
                renderVideos(uploadedVideos);
                
                var actionDiv = document.getElementById('actionButtons');
                if (uploadedVideos.length >= 2) {
                    actionDiv.style.display = 'block';
                } else {
                    actionDiv.style.display = 'none';
                }
            }
        } catch (error) {
            console.error('Error loading videos:', error);
        }
    }

    function renderVideos(videos) {
        var container = document.getElementById('videosContainer');
        if (videos.length === 0) {
            container.innerHTML = '<div class="empty-state"><i class="fas fa-video" style="font-size:3rem; margin-bottom:1rem; display:block"></i><p>No videos uploaded yet. Upload some videos to get started!</p></div>';
            return;
        }
        
        var html = '<h2 class="section-title"><i class="fas fa-list"></i> Uploaded Videos <span style="font-size:0.8rem;">(Drag to reorder)</span></h2><div class="video-grid" id="videoGrid">';
        for (var i = 0; i < videos.length; i++) {
            var v = videos[i];
            html += '<div class="video-card" data-index="' + i + '" draggable="true">' +
                '<div class="video-preview">' +
                '<div class="drag-handle"><i class="fas fa-grip-vertical"></i> Drag</div>' +
                '<video controls preload="metadata">' +
                '<source src="/api/upload/' + v.id + '" type="video/mp4">' +
                '</video>' +
                '</div>' +
                '<div class="video-info">' +
                '<div class="video-title" title="' + escapeHtml(v.originalFileName) + '">' +
                '<i class="fas fa-file-video"></i> ' + (v.originalFileName.length > 35 ? v.originalFileName.substring(0, 32) + '...' : v.originalFileName) +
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
        
        // Setup drag and drop events
        var cards = document.querySelectorAll('.video-card');
        cards.forEach(function(card) {
            card.addEventListener('dragstart', handleDragStart);
            card.addEventListener('dragover', handleDragOver);
            card.addEventListener('drop', handleDrop);
            card.addEventListener('dragend', handleDragEnd);
        });
    }
    
    function handleDragStart(e) {
        dragSourceIndex = parseInt(e.target.closest('.video-card').getAttribute('data-index'));
        e.target.closest('.video-card').classList.add('dragging');
    }
    
    function handleDragOver(e) {
        e.preventDefault();
        var targetCard = e.target.closest('.video-card');
        if (targetCard && targetCard.getAttribute('data-index') != dragSourceIndex) {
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
        document.querySelectorAll('.video-card').forEach(function(card) {
            card.classList.remove('dragging', 'drag-over');
        });
        dragSourceIndex = null;
    }
    
    function reorderVideos(fromIndex, toIndex) {
        var reordered = [...uploadedVideos];
        var moved = reordered[fromIndex];
        reordered.splice(fromIndex, 1);
        reordered.splice(toIndex, 0, moved);
        uploadedVideos = reordered;
        renderVideos(uploadedVideos);
        showFlash('Video order updated', 'success');
    }

    async function removeVideo(videoId, index) {
        if (!confirm('Remove this video?')) return;
        try {
            var response = await fetch('/api/upload/' + videoId, { method: 'DELETE' });
            if (response.ok) {
                uploadedVideos.splice(index, 1);
                renderVideos(uploadedVideos);
                showFlash('Video removed', 'success');
                
                var actionDiv = document.getElementById('actionButtons');
                if (uploadedVideos.length >= 2) {
                    actionDiv.style.display = 'block';
                } else {
                    actionDiv.style.display = 'none';
                }
            } else {
                showFlash('Failed to remove', 'error');
            }
        } catch (error) {
            showFlash('Error removing video', 'error');
        }
    }

    document.getElementById('mergeBtn')?.addEventListener('click', async function() {
        if (uploadedVideos.length < 2) {
            showFlash('Need at least 2 videos', 'warning');
            return;
        }
        
        // Auto-generate filename from first video name
        var firstName = uploadedVideos[0].originalFileName;
        var baseName = firstName.substring(0, firstName.lastIndexOf('.')) || firstName;
        var fileName = baseName + '_merged';
        
        showLoading(true);
        try {
            var response = await fetch('/api/merge', {
                method: 'POST',
                headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
                body: 'fileName=' + encodeURIComponent(fileName)
            });
            var result = await response.json();
            if (result.success) {
                currentMergeId = result.data;
                showFlash('Merge started! Processing your videos...', 'success');
                showProgressInterface();
                startStatusCheck();
            } else {
                showFlash('Failed: ' + result.message, 'error');
            }
        } catch (error) {
            showFlash('Error starting merge', 'error');
        } finally {
            showLoading(false);
        }
    });
    
    document.getElementById('clearAllBtn')?.addEventListener('click', async function() {
        if (!confirm('Clear all videos? This cannot be undone.')) return;
        try {
            await fetch('/api/clear', { method: 'POST' });
            uploadedVideos = [];
            renderVideos(uploadedVideos);
            document.getElementById('actionButtons').style.display = 'none';
            document.getElementById('previewSection').style.display = 'none';
            document.getElementById('progressSection').style.display = 'none';
            document.getElementById('uploadArea').style.display = 'block';
            showFlash('All videos cleared', 'success');
        } catch (error) {
            showFlash('Error clearing videos', 'error');
        }
    });

    function showLoading(show) {
        // No fullscreen overlay - inline progress handles this
    }

    function showProgressInterface() {
        document.getElementById('uploadArea').style.display = 'none';
        document.getElementById('actionButtons').style.display = 'none';
        document.getElementById('progressSection').style.display = 'block';
        document.getElementById('progressSection').innerHTML = '<div class="progress-section">' +
            '<div class="progress-circle">' +
            '<svg class="progress-ring" width="100" height="100">' +
            '<circle class="progress-bg" cx="50" cy="50" r="45"/>' +
            '<circle class="progress-ring-circle" cx="50" cy="50" r="45"/>' +
            '</svg>' +
            '<div class="progress-percent">0%</div>' +
            '</div>' +
            '<h3><i class="fas fa-sync-alt fa-spin"></i> Merging Videos</h3>' +
            '<p id="progressStatus">Processing...</p>' +
            '<button onclick="cancelMerge()" class="btn btn-danger" style="margin-top:1rem"><i class="fas fa-stop"></i> Cancel Merge</button>' +
            '</div>';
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
            var radius = 45;
            var circumference = 2 * Math.PI * radius;
            var offset = circumference - (percent / 100) * circumference;
            circle.style.strokeDasharray = circumference + ' ' + circumference;
            circle.style.strokeDashoffset = offset;
            percentText.textContent = percent + '%';
        }
        var statusText = document.getElementById('progressStatus');
        if (statusText) {
            if (percent < 30) statusText.innerHTML = '<i class="fas fa-film"></i> Analyzing videos...';
            else if (percent < 70) statusText.innerHTML = '<i class="fas fa-code-branch"></i> Merging streams...';
            else if (percent < 100) statusText.innerHTML = '<i class="fas fa-check-circle"></i> Finalizing...';
        }
    }

    function showCompletedInterface(mergeId) {
        document.getElementById('progressSection').style.display = 'none';
        document.getElementById('previewSection').style.display = 'block';
        document.getElementById('previewSection').innerHTML = '<div class="preview-section">' +
            '<div style="background: linear-gradient(135deg, #10b981, #059669); padding: 1rem; text-align: center;">' +
            '<i class="fas fa-check-circle" style="font-size: 2rem; color: white;"></i>' +
            '<h3 style="color: white; margin-top: 0.5rem;">Merge Completed Successfully!</h3>' +
            '</div>' +
            '<video class="preview-video" controls preload="metadata">' +
            '<source src="/api/download?mergeId=' + mergeId + '" type="video/mp4">' +
            '</video>' +
            '<div class="preview-controls">' +
            '<button onclick="downloadMergedVideo(\'' + mergeId + '\')" class="btn btn-secondary"><i class="fas fa-download"></i> Download Video</button>' +
            '<button onclick="clearAllAndReset()" class="btn btn-danger"><i class="fas fa-trash-alt"></i> Clear All</button>' +
            '<button onclick="resetInterface()" class="btn btn-primary"><i class="fas fa-plus"></i> Merge More Videos</button>' +
            '</div>' +
            '</div>';
        showFlash('Merge completed successfully!', 'success');
    }

    function downloadMergedVideo(mergeId) {
        window.location.href = '/api/download?mergeId=' + mergeId;
    }

    function cancelMerge() {
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        resetInterface();
        showFlash('Merge cancelled', 'warning');
    }

    function clearAllAndReset() {
        fetch('/api/clear', { method: 'POST' }).then(function() {
            uploadedVideos = [];
            resetInterface();
            showFlash('All videos cleared', 'success');
        });
    }

    function resetInterface() {
        currentMergeId = null;
        if (statusCheckInterval) clearInterval(statusCheckInterval);
        document.getElementById('uploadArea').style.display = 'block';
        document.getElementById('actionButtons').style.display = uploadedVideos.length >= 2 ? 'block' : 'none';
        document.getElementById('progressSection').style.display = 'none';
        document.getElementById('previewSection').style.display = 'none';
        loadVideos();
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