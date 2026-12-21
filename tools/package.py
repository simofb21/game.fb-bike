from pathlib import Path
import zipfile
base=Path('builds/web')
out=base.parent/'fb-bike-game.zip'
with zipfile.ZipFile(out,'w',8,compresslevel=9) as z:
    for f in sorted(base.rglob('*')):
        assert not f.is_symlink() and f.is_file()
        z.write(f,f.relative_to(base))
with zipfile.ZipFile(out) as z:
    assert "engine-notices.txt" in z.namelist()
    assert all(not i.flag_bits&1 and i.compress_type in (0,8) for i in z.filelist)
    assert not z.testzip()
    assert {'index.'+x for x in ('html','js','wasm','pck','audio.worklet.js','audio.position.worklet.js')}<=set(z.namelist())
    total=sum(i.file_size for i in z.filelist)
    print(len(z.filelist),total,out.stat().st_size)
