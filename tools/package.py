from pathlib import Path
import zipfile
import argparse
parser=argparse.ArgumentParser()
parser.add_argument('--dev-demo', action='store_true')
demo=parser.parse_args().dev_demo
base=Path('builds/demo' if demo else 'builds/web')
out=base.parent/('fb-bike-demo.zip' if demo else 'fb-bike-game.zip')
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
