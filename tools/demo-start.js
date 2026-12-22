// The demo never saves a career. Avoid waiting on another tab's storage.
GODOT_CONFIG.persistentPaths = [];

setTimeout(() => {
    const status = document.getElementById('status');
    const progress = document.getElementById('status-progress');
    if (!status || progress.style.display === 'none') return;

    const retry = document.createElement('button');
    retry.textContent = 'Avvio lento? Ricarica la demo';
    retry.style.cssText = 'position:absolute;bottom:16%;padding:12px 20px;border:0;border-radius:10px;background:#45d675;color:#101824;font:600 16px system-ui;cursor:pointer';
    retry.onclick = () => location.reload();
    status.appendChild(retry);
}, 20000);
