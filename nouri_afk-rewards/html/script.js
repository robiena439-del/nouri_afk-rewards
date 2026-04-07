/* ════════════════════════════════════════════════════════════
   Nouri AFK Rewards – NUI Script
   Raytrix Store Notification Style – FiveM NUI compatible
   ════════════════════════════════════════════════════════════ */

var resourceName = 'nouri_afk-rewards';
try { resourceName = GetParentResourceName(); } catch(e) {}

var state = {
  isVisible: false,
  phase: 'idle',
  title: 'AFK Systeem',
  progressLabel: 'VOORTGANG NAAR BELONING',
  nextRewardText: 'Volgende beloning over',
};

/* ── Helpers ── */
function postNui(name, body) {
  fetch('https://' + resourceName + '/' + name, {
    method: 'POST',
    headers: { 'Content-Type': 'application/json; charset=UTF-8' },
    body: JSON.stringify(body || {})
  }).catch(function(){});
}

function escapeHtml(text) {
  if (!text) return '';
  var str = String(text);
  var map = { '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#039;' };
  return str.replace(/[&<>"']/g, function(m) { return map[m]; });
}

function formatTime(seconds) {
  if (seconds <= 0) return '0 sec';
  var mins = Math.floor(seconds / 60);
  var secs = seconds % 60;
  if (mins > 0 && secs > 0) {
    return mins + ' min ' + secs + ' sec';
  }
  if (mins > 0) {
    return mins + ' minuten';
  }
  return secs + ' seconden';
}

/* ── Reward icon SVGs ── */
function getRewardSvg(type) {
  if (type === 'bank' || type === 'cash' || type === 'money') {
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="2" y="6" width="20" height="14" rx="3"/><path d="M2 10h20"/><circle cx="16" cy="14" r="1" fill="currentColor"/><path d="M6 6V5a2 2 0 012-2h8a2 2 0 012 2v1"/></svg>';
  }
  if (type === 'item') {
    return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><rect x="4" y="4" width="16" height="16" rx="3"/><path d="M8 12L11 15L16 9"/></svg>';
  }
  return '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="1.8" stroke-linecap="round" stroke-linejoin="round"><circle cx="12" cy="12" r="8"/><path d="M12 8V12L15 14"/></svg>';
}

function getRewardTypeName(type) {
  if (type === 'bank') return 'Bank Beloning';
  if (type === 'cash' || type === 'money') return 'Contant Beloning';
  if (type === 'item') return 'Item Beloning';
  if (type === 'weapon') return 'Wapen Beloning';
  return 'Beloning';
}

/* ══════════════ RAYTRIX_STORE NOTIFICATION SYSTEM ══════════════ */
function showNotification(type, title, message, duration) {
  var container = document.getElementById('notification-container');
  if (!container) return;

  duration = duration || 5000;

  // Max 5 notifications
  var existing = container.querySelectorAll('.notification');
  if (existing.length >= 5) {
    removeNotification(existing[0]);
  }

  var notif = document.createElement('div');
  notif.className = 'notification ' + (type || 'info');

  notif.innerHTML =
    '<div class="notification-content">' +
      '<div class="notification-title">' + escapeHtml(title) + '</div>' +
      '<div class="notification-message">' + escapeHtml(message) + '</div>' +
    '</div>' +
    '<div class="notification-close"></div>';

  var closeBtn = notif.querySelector('.notification-close');
  closeBtn.onclick = function() {
    removeNotification(notif);
  };

  container.appendChild(notif);

  if (duration > 0) {
    setTimeout(function() {
      removeNotification(notif);
    }, duration);
  }
}

function removeNotification(notif) {
  if (!notif || notif.classList.contains('removing')) return;
  notif.classList.add('removing');
  setTimeout(function() {
    if (notif.parentNode) notif.parentNode.removeChild(notif);
  }, 300);
}

/* ── Show reward flash ── */
function showRewardFlash(reward) {
  var existing = document.querySelector('.reward-flash');
  if (existing) existing.parentNode.removeChild(existing);

  var flash = document.createElement('div');
  flash.className = 'reward-flash';

  flash.innerHTML =
    '<div class="reward-flash-icon">' +
      '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">' +
        '<path d="M22 11.08V12a10 10 0 1 1-5.93-9.14"/>' +
        '<polyline points="22 4 12 14.01 9 11.01"/>' +
      '</svg>' +
    '</div>' +
    '<div class="reward-flash-title">Beloning Ontvangen!</div>' +
    '<div class="reward-flash-label">' + escapeHtml(reward.label || 'Beloning') + '</div>';

  document.querySelector('.ui-root').appendChild(flash);

  setTimeout(function() {
    flash.classList.add('removing');
    setTimeout(function() {
      if (flash.parentNode) flash.parentNode.removeChild(flash);
    }, 450);
  }, 2500);
}

/* ── Update reward preview in widget ── */
function updateRewardPreview(reward) {
  var preview = document.getElementById('rewardPreview');
  var label = document.getElementById('rewardPreviewLabel');
  var type = document.getElementById('rewardPreviewType');

  if (!preview || !reward) {
    if (preview) preview.style.display = 'none';
    return;
  }

  preview.style.display = 'flex';
  if (label) label.textContent = reward.label || 'Onbekend';
  if (type) type.textContent = getRewardTypeName(reward.type);
}

/* ═══════════════ NUI MESSAGING ═══════════════ */
window.addEventListener('message', function(e) {
  var d = e.data;
  if (!d || !d.action) return;

  if (d.action === 'show') {
    showWidget();
  }

  if (d.action === 'hide') {
    hideWidget();
  }

  if (d.action === 'startAFK') {
    state.phase = 'waiting';
    if (d.title) state.title = d.title;
    if (d.progressLabel) state.progressLabel = d.progressLabel;
    if (d.nextRewardText) state.nextRewardText = d.nextRewardText;

    var titleEl = document.getElementById('afkTitle');
    if (titleEl) titleEl.textContent = state.title;

    var labelEl = document.getElementById('progressLabel');
    if (labelEl) labelEl.textContent = 'EVEN WACHTEN...';

    var timerLabel = document.getElementById('timerLabel');
    if (timerLabel) timerLabel.textContent = 'AFK begint over';

    // Toon komende reward
    if (d.nextReward) {
      updateRewardPreview(d.nextReward);
    }

    showWidget();
  }

  if (d.action === 'rewardsStarted') {
    state.phase = 'rewarding';

    var labelEl = document.getElementById('progressLabel');
    if (labelEl) labelEl.textContent = state.progressLabel;

    var timerLabel = document.getElementById('timerLabel');
    if (timerLabel) timerLabel.textContent = state.nextRewardText;

    if (d.nextReward) {
      updateRewardPreview(d.nextReward);
    }
  }

  if (d.action === 'updateProgress') {
    updateProgress(d.progress, d.timeRemaining, d.phase);
  }

  if (d.action === 'updateNextReward') {
    if (d.reward) {
      updateRewardPreview(d.reward);
    }
  }

  if (d.action === 'rewardReceived') {
    if (d.reward) {
      showNotification('success', 'Beloning Ontvangen', d.reward.label + ' is toegevoegd!');
    }
    // Update next reward preview
    if (d.nextReward) {
      updateRewardPreview(d.nextReward);
    }
  }

  if (d.action === 'notify') {
    showNotification(d.notifType || 'info', d.title || 'AFK Systeem', d.message || '');
  }
});

/* ═══════════════ SHOW / HIDE ═══════════════ */
function showWidget() {
  var c = document.getElementById('afkContainer');
  if (c && !state.isVisible) {
    c.classList.add('show');
    state.isVisible = true;
  }
}

function hideWidget() {
  var c = document.getElementById('afkContainer');
  if (c) c.classList.remove('show');
  state.isVisible = false;
  state.phase = 'idle';

  // Reset UI
  var bar = document.getElementById('progressBar');
  if (bar) bar.style.width = '0%';
  var pct = document.getElementById('progressText');
  if (pct) pct.textContent = '0%';
  var timer = document.getElementById('timerValue');
  if (timer) timer.textContent = '--';
  var preview = document.getElementById('rewardPreview');
  if (preview) preview.style.display = 'none';
}

/* ═══════════════ UPDATE PROGRESS ═══════════════ */
function updateProgress(progress, timeRemaining, phase) {
  var bar = document.getElementById('progressBar');
  var pct = document.getElementById('progressText');
  var timer = document.getElementById('timerValue');
  var badge = document.querySelector('.timer-badge');
  var labelEl = document.getElementById('progressLabel');
  var timerLabel = document.getElementById('timerLabel');

  var p = Math.round(progress || 0);

  if (bar) bar.style.width = p + '%';
  if (pct) pct.textContent = p + '%';
  if (timer) timer.textContent = formatTime(timeRemaining || 0);

  if (phase === 'waiting') {
    if (labelEl) labelEl.textContent = 'EVEN WACHTEN...';
    if (timerLabel) timerLabel.textContent = 'AFK begint over';
    if (timer) timer.style.color = '#f59e0b';
    if (badge) { badge.style.background = 'rgba(245,158,11,0.12)'; badge.style.borderColor = 'rgba(245,158,11,0.35)'; }
  } else if (phase === 'rewarding') {
    if (labelEl) labelEl.textContent = state.progressLabel;
    if (timerLabel) timerLabel.textContent = state.nextRewardText;
    var isLow = (timeRemaining || 0) <= 10;
    if (timer) timer.style.color = isLow ? '#f59e0b' : '#22c55e';
    if (badge) {
      badge.style.background = isLow ? 'rgba(245,158,11,0.12)' : 'rgba(34,197,94,0.10)';
      badge.style.borderColor = isLow ? 'rgba(245,158,11,0.35)' : 'rgba(34,197,94,0.28)';
    }
  }
}
