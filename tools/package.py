from pathlib import Path
import zipfile
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('--dev-demo', action='store_true')
demo=parser.parse_args().dev_demo
base=Path('builds/demo' if demo else 'builds/web')
out=base.parent/('fb-bike-demo.zip' if demo else 'fb-bike-game.zip')
page=base/'index.html'
html=page.read_text(encoding='utf-8')
marker='const GODOT_THREADS_ENABLED = false;'
if html.count(marker)!=1:
    raise RuntimeError("Avvio Godot non riconosciuto nel template Web")
startup='''let savedLanguage;
try { savedLanguage = localStorage.getItem('fb-bike-language'); } catch {}
const gameCanvas = document.getElementById('canvas');
gameCanvas.tabIndex = 0;
document.addEventListener('keydown', async event => {
    if (event.code !== 'KeyF' || event.repeat || event.ctrlKey || event.altKey || event.metaKey ||
        document.activeElement !== gameCanvas || !document.fullscreenEnabled) return;
    event.preventDefault();
    try {
        if (document.fullscreenElement) await document.exitFullscreen();
        else await document.documentElement.requestFullscreen();
    } catch { gameCanvas.focus({preventScroll:true}); }
}, true);
gameCanvas.style.touchAction = 'none';
gameCanvas.addEventListener('pointerdown', () => gameCanvas.focus({preventScroll:true}));
const readyObserver = new MutationObserver(() => {
    if (gameCanvas.dataset.screen === 'home' && !document.getElementById('status')) {
        readyObserver.disconnect();
        gameCanvas.focus({preventScroll:true});
    }
});
readyObserver.observe(document.body, { childList:true });
readyObserver.observe(gameCanvas, { attributes:true, attributeFilter:['data-screen'] });
document.getElementById('status').style.background = '#fff';
document.getElementById('status-progress').style.accentColor = '#0e9f6e';
const loadingLabel = document.createElement('div');
loadingLabel.id = 'loading-label';
loadingLabel.textContent = savedLanguage === 'en' ? 'Loading…' : 'Caricamento…';
loadingLabel.style.cssText = 'position:absolute;bottom:14%;color:#067451;font:600 19px system-ui,sans-serif;letter-spacing:.04em;';
document.getElementById('status').appendChild(loadingLabel);
'''
if startup not in html:
    page.write_text(html.replace(marker,startup+marker),encoding='utf-8')
if demo:
    # Configure the exported launcher before Godot constructs its Engine.
    page=base/'index.html'
    html=page.read_text(encoding='utf-8')
    marker='const engine = new Engine(GODOT_CONFIG);'
    if html.count(marker)!=1:
        raise RuntimeError("Avvio Godot non riconosciuto nel template WebDemo")
    if 'GODOT_CONFIG.persistentPaths = [];' not in html:
        startup=Path(__file__).with_name('demo-start.js').read_text(encoding='utf-8')
        page.write_text(html.replace(marker,startup+'\n'+marker),encoding='utf-8')
with zipfile.ZipFile(out,'w',8,compresslevel=9) as z:
    for f in sorted(base.rglob('*')):
        assert not f.is_symlink() and f.is_file()
        z.write(f,f.relative_to(base))
with zipfile.ZipFile(out) as z:
    assert "engine-notices.txt" in z.namelist()
    assert all(not i.flag_bits&1 and i.compress_type in (0,8) for i in z.filelist)
    assert not z.testzip()
    assert {'index.'+x for x in ('html','js','wasm','pck','audio.worklet.js','audio.position.worklet.js')}<=set(z.namelist())
    print(f"Build verificata in {out} ({len(z.filelist)} file, {out.stat().st_size / 1e6:.1f} MB compressi)")
