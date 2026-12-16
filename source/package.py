"""Run after exporting. Build two self-contained archives without import caches."""
from pathlib import Path
from zipfile import ZipFile, ZIP_DEFLATED
base=Path(__file__).resolve().parents[1]
for name,parts in [('Windows',['release']),('Source',['game','source','README.md','Development.md'])]:
 out=base/('Beyond-the-Melody-2-'+name+'.zip')
 with ZipFile(out,'w',ZIP_DEFLATED,compresslevel=6) as archive:
  for folder in parts:
   root=base/folder
   for p in sorted(root.rglob('*')) if root.is_dir() else [root]:
    if not p.is_file() or '.godot' in p.parts or p.name in ['edits.json','.DS_Store'] or p.suffix in ['.blend1','.pyc']:
     continue
    rel=p.relative_to(base/'release' if name=='Windows' else base)
    archive.write(p,'Beyond the Melody/'+rel.as_posix())
 with ZipFile(out) as archive:
  assert archive.testzip() is None
  print(name,len(archive.namelist()),out.stat().st_size)

