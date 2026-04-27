<%@ page language="java" contentType="text/html; charset=UTF-8" pageEncoding="UTF-8"%>
<%@ include file="header.jsp" %>

<!-- Flash Message Container - placed at top of main content -->
<div id="flashMessageContainer" style="position: fixed; top: 80px; right: 20px; z-index: 9999; max-width: 400px; width: calc(100% - 40px); pointer-events: none;"></div>

<!-- Loading Overlay -->
<div id="loadingOverlay" style="position: fixed; top: 0; left: 0; right: 0; bottom: 0; background: rgba(0,0,0,0.7); backdrop-filter: blur(5px); z-index: 10000; display: none; justify-content: center; align-items: center;">
    <div style="background: white; padding: 2rem; border-radius: 20px; text-align: center;">
        <div style="width: 50px; height: 50px; border: 4px solid #e2e8f0; border-top-color: #667eea; border-radius: 50%; animation: spin 0.8s linear infinite; margin: 0 auto 1rem;"></div>
        <p>Processing...</p>
    </div>
</div>

<style>
    @keyframes spin { to { transform: rotate(360deg); } }
    @keyframes slideIn { to { transform: translateX(0); } }
    @keyframes fadeOut { to { opacity: 0; transform: translateX(100%); visibility: hidden; } }
    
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
    
    .main-content { max-width: 1200px; margin: 0 auto; padding: 2rem; }
    .upload-area { background: linear-gradient(135deg, rgba(255,255,255,0.95) 0%, rgba(255,255,255,0.98) 100%); border-radius: 24px; padding: 3rem 2rem; text-align: center; border: 2px dashed #cbd5e0; transition: all 0.3s ease; cursor: pointer; margin-bottom: 2rem; }
    .upload-area:hover, .upload-area.drag-over { border-color: #667eea; background: rgba(102,126,234,0.05); transform: translateY(-2px); }
    .upload-icon { font-size: 4rem; color: #667eea; margin-bottom: 1rem; }
    .video-grid { display: grid; grid-template-columns: repeat(auto-fill, minmax(300px, 1fr)); gap: 1.5rem; margin-top: 2rem; }
    .video-card { background: white; border-radius: 16px; overflow: hidden; box-shadow: 0 4px 15px rgba(0,0,0,0.1); transition: all 0.3s ease; }
    .video-card:hover { transform: translateY(-5px); box-shadow: 0 8px 30px rgba(102,126,234,0.2); }
    .video-preview { position: relative; background: #000; aspect-ratio: 16/9; cursor: pointer; }
    .video-preview video { width: 100%; height: 100%; object-fit: cover; }
    .play-overlay { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); width: 50px; height: 50px; background: rgba(102,126,234,0.9); border-radius: 50%; display: flex; align-items: center; justify-content: center; color: white; font-size: 1.5rem; transition: all 0.3s ease; opacity: 0; }
    .video-preview:hover .play-overlay { opacity: 1; }
    .video-info { padding: 1rem; }
    .video-title { font-weight: 600; margin-bottom: 0.5rem; color: #1a1a2e; font-size: 0.9rem; overflow: hidden; text-overflow: ellipsis; white-space: nowrap; }
    .video-meta { font-size: 0.8rem; color: #666; display: flex; justify-content: space-between; margin-bottom: 1rem; }
    .remove-video { background: #ef4444; color: white; border: none; padding: 0.5rem 1rem; border-radius: 8px; cursor: pointer; width: 100%; font-weight: 600; transition: all 0.3s ease; }
    .remove-video:hover { background: #dc2626; transform: scale(0.98); }
    .merge-section { background: linear-gradient(135deg, #667eea 0%, #764ba2 100%); border-radius: 24px; padding: 2rem; margin-top: 2rem; text-align: center; color: white; }
    .merge-btn { background: white; color: #667eea; border: none; padding: 1rem 2rem; font-size: 1.1rem; font-weight: 700; border-radius: 50px; cursor: pointer; transition: all 0.3s ease; margin-top: 1rem; }
    .merge-btn:hover { transform: scale(1.05); }
    .progress-section { background: white; border-radius: 24px; padding: 2rem; text-align: center; }
    .progress-circle { width: 120px; height: 120px; margin: 0 auto 1rem; position: relative; }
    .progress-ring { transform: rotate(-90deg); }
    .progress-ring-circle { fill: none; stroke: #667eea; stroke-width: 8; stroke-linecap: round; stroke-dasharray: 339.292; stroke-dashoffset: 339.292; transition: stroke-dashoffset 0.3s ease; }
    .progress-bg { fill: none; stroke: #e2e8f0; stroke-width: 8; }
    .progress-percent { position: absolute; top: 50%; left: 50%; transform: translate(-50%, -50%); font-size: 1.5rem; font-weight: bold; color: #667eea; }
    .preview-section { margin-top: 2rem; background: white; border-radius: 24px; overflow: hidden; }
    .preview-video { width: 100%; max-height: 400px; background: #000; }
    .download-btn { background: linear-gradient(135deg, #10b981 0%, #059669 100%); color: white; border: none; padding: 1rem 2rem; font-size: 1rem; font-weight: 600; border-radius: 8px; cursor: pointer; margin: 1rem; }
    .empty-state { text-align: center; padding: 3rem; color: #999; }
    @media (max-width: 768px) { .video-grid { grid-template-columns: 1fr; } .main-content { padding: 1rem; } }
</style>

<div class="main-content">
    <h1 style="color: white; text-align: center; margin-bottom: 2rem;">
        <i class="fas fa-cut"></i> Merge Videos Seamlessly
    </h1>
    
    <div id="uploadArea" class="upload-area" onclick="document.getElementById('fileInput').click()">
        <div class="upload-icon"><i class="fas fa-cloud-upload-alt"></i></div>
        <h3>Click or Drag & Drop Videos Here</h3>
        <p style="color: #666; margin-top: 0.5rem;">Supports MP4, AVI, MOV, MKV, WEBM (Up to 2GB each)</p>
        <input type="file" id="fileInput" multiple accept="video/mp4,video/avi,video/quicktime,video/x-matroska,video/webm" style="display: none;">
    </div>
    
    <div id="videosContainer"></div>
    
    <div id="mergeSection" style="display: none;">
        <div class="merge-section">
            <i class="fas fa-object-group" style="font-size: 3rem;"></i>
            <h2>Ready to Merge?</h2>
            <p id="mergeInfo"></p>
            <button id="mergeBtn" class="merge-btn"><i class="fas fa-play"></i> Start Merging</button>
        </div>
    </div>
    
    <div id="progressSection" style="display: none;"></div>
    <div id="previewSection" style="display: none;"></div>
</div>

<script>
    let currentMergeId = null;
    let statusCheckInterval = null;
    let uploadedVideos = [];

    // Flash Message Functions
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

    function showLoading(show) {
        var overlay = document.getElementById('loadingOverlay');
        overlay.style.display = show ? 'flex' : 'none';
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
        showLoading(true);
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
        showLoading(false);
    }

    async function loadVideos() {
        try {
            var response = await fetch('/api/upload');
            var result = await response.json();
            if (result.success && result.data) {
                uploadedVideos = result.data;
                renderVideos(result.data);
                var mergeSection = document.getElementById('mergeSection');
                if (uploadedVideos.length >= 2) {
                    mergeSection.style.display = 'block';
                    var totalSize = 0;
                    var totalDuration = 0;
                    for (var i = 0; i < uploadedVideos.length; i++) {
                        totalSize += uploadedVideos[i].fileSize;
                        totalDuration += (uploadedVideos[i].duration || 0);
                    }
                    document.getElementById('mergeInfo').innerHTML = '<i class="fas fa-layer-group"></i> ' + uploadedVideos.length + ' videos selected<br><small>Total: ' + formatBytes(totalSize) + ' • ' + formatDuration(totalDuration) + '</small>';
                } else {
                    mergeSection.style.display = 'none';
                }
            }
        } catch (error) {
            console.error('Error loading videos:', error);
        }
    }

    function renderVideos(videos) {
        var container = document.getElementById('videosContainer');
        if (videos.length === 0) {
            container.innerHTML = '<div class="empty-state"><i class="fas fa-video" style="font-size:3rem"></i><p>No videos uploaded yet.</p></div>';
            return;
        }
        var html = '<h2 style="color:white">Uploaded Videos (' + videos.length + ')</h2><div class="video-grid">';
        for (var i = 0; i < videos.length; i++) {
            var v = videos[i];
            html += '<div class="video-card">' +
                '<div class="video-preview" onclick="playVideo(\'' + v.id + '\')">' +
                '<video><source src="/api/upload/' + v.id + '" type="video/mp4"></video>' +
                '<div class="play-overlay"><i class="fas fa-play"></i></div>' +
                '</div>' +
                '<div class="video-info">' +
                '<div class="video-title">' + escapeHtml(v.originalFileName) + '</div>' +
                '<div class="video-meta">' +
                '<span>' + formatBytes(v.fileSize) + '</span>' +
                '<span>' + (v.duration ? formatDuration(v.duration) : 'Unknown') + '</span>' +
                '</div>' +
                '<button class="remove-video" onclick="removeVideo(\'' + v.id + '\')"><i class="fas fa-trash"></i> Remove</button>' +
                '</div>' +
                '</div>';
        }
        html += '</div>';
        container.innerHTML = html;
    }

    window.playVideo = function(videoId) {
        var modal = document.createElement('div');
        modal.style.cssText = 'position:fixed;top:0;left:0;right:0;bottom:0;background:rgba(0,0,0,0.9);z-index:10001;display:flex;justify-content:center;align-items:center;cursor:pointer';
        var video = document.createElement('video');
        video.controls = true;
        video.autoplay = true;
        video.style.maxWidth = '90%';
        video.style.maxHeight = '90%';
        video.src = '/api/upload/' + videoId;
        modal.appendChild(video);
        modal.onclick = function() { modal.remove(); };
        document.body.appendChild(modal);
    };

    window.removeVideo = async function(videoId) {
        if (!confirm('Remove this video?')) return;
        try {
            var response = await fetch('/api/upload/' + videoId, { method: 'DELETE' });
            if (response.ok) {
                showFlash('Video removed', 'success');
                await loadVideos();
            } else {
                showFlash('Failed to remove', 'error');
            }
        } catch (error) {
            showFlash('Error removing video', 'error');
        }
    };

    document.getElementById('mergeBtn')?.addEventListener('click', async function() {
        if (uploadedVideos.length < 2) {
            showFlash('Need at least 2 videos', 'warning');
            return;
        }
        var fileName = prompt('Enter output file name:', 'merged_video');
        if (!fileName) return;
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
                showFlash('Merge started!', 'success');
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

    function showProgressInterface() {
        document.getElementById('uploadArea').style.display = 'none';
        document.getElementById('mergeSection').style.display = 'none';
        document.getElementById('progressSection').style.display = 'block';
        document.getElementById('progressSection').innerHTML = '<div class="progress-section">' +
            '<div class="progress-circle">' +
            '<svg class="progress-ring" width="120" height="120">' +
            '<circle class="progress-bg" cx="60" cy="60" r="54"/>' +
            '<circle class="progress-ring-circle" cx="60" cy="60" r="54"/>' +
            '</svg>' +
            '<div class="progress-percent">0%</div>' +
            '</div>' +
            '<h3><i class="fas fa-sync-alt fa-spin"></i> Merging Videos</h3>' +
            '<p id="progressStatus">Processing...</p>' +
            '<button onclick="cancelMerge()" class="merge-btn" style="background:#ef4444;color:white">Cancel</button>' +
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
                        showPreviewInterface(status.mergeId);
                    } else if (status.status === 'FAILED') {
                        clearInterval(statusCheckInterval);
                        showFlash('Merge failed', 'error');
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
            var radius = 54;
            var circumference = 2 * Math.PI * radius;
            var offset = circumference - (percent / 100) * circumference;
            circle.style.strokeDasharray = circumference + ' ' + circumference;
            circle.style.strokeDashoffset = offset;
            percentText.textContent = percent + '%';
        }
        var statusText = document.getElementById('progressStatus');
        if (statusText) {
            if (percent < 30) statusText.innerHTML = '<i class="fas fa-film"></i> Analyzing...';
            else if (percent < 70) statusText.innerHTML = '<i class="fas fa-code-branch"></i> Merging...';
            else statusText.innerHTML = '<i class="fas fa-check-circle"></i> Finalizing...';
        }
    }

    async function showPreviewInterface(mergeId) {
        document.getElementById('previewSection').style.display = 'block';
        document.getElementById('previewSection').innerHTML = '<div class="preview-section">' +
            '<video class="preview-video" controls autoplay>' +
            '<source src="/api/download?mergeId=' + mergeId + '" type="video/mp4">' +
            '</video>' +
            '<div style="text-align:center;padding:1rem">' +
            '<button onclick="downloadMergedVideo(\'' + mergeId + '\')" class="download-btn"><i class="fas fa-download"></i> Download</button>' +
            '<button onclick="resetInterface()" class="merge-btn" style="background:#667eea;color:white">Merge More</button>' +
            '</div>' +
            '</div>';
        showFlash('Merge completed!', 'success');
    }

    window.downloadMergedVideo = function(mergeId) {
        window.location.href = '/api/download?mergeId=' + mergeId;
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
        document.getElementById('mergeSection').style.display = (uploadedVideos.length >= 2) ? 'block' : 'none';
        document.getElementById('progressSection').style.display = 'none';
        document.getElementById('previewSection').style.display = 'none';
        loadVideos();
    };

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