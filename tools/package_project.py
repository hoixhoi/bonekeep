#!/usr/bin/env python3
"""Package every project source and preserved art file, then verify the ZIP."""
from pathlib import Path
import argparse, hashlib, json, zipfile

ROOT = Path(__file__).resolve().parents[1]

def source_files():
    for p in sorted(ROOT.rglob('*')):
        if not p.is_file(): continue
        relative = p.relative_to(ROOT)
        if any(part in ['.godot','.git','__pycache__'] for part in relative.parts): continue
        if p.name=='MANIFEST.json' or p.suffix in ['.import','.tmp','.zip','.pyc']: continue
        yield p

def package(output):
    version = (ROOT/'VERSION.txt').read_text().strip()
    paths = list(source_files())
    entries = []
    for p in paths:
        blob = p.read_bytes()
        entries.append({'path':str(p.relative_to(ROOT)),'bytes':len(blob),'sha256':hashlib.sha256(blob).hexdigest()})
    manifest = {'schema_version':1,'version':version,'file_count':len(entries),'files':entries,'excluded':'Regenerable .godot/.import/Python caches only; preserved sources and previews are included.'}
    manifest_path = ROOT/'MANIFEST.json'
    manifest_path.write_text(json.dumps(manifest,indent=2)+'\n')
    output.parent.mkdir(parents=True,exist_ok=True)
    temporary = output.with_name(output.name+'.tmp')
    with zipfile.ZipFile(temporary,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6,allowZip64=True) as z:
        for p in paths+[manifest_path]: z.write(p,'bonekeep/'+str(p.relative_to(ROOT)))
    with zipfile.ZipFile(temporary) as z:
        names = z.namelist()
        if len(set(names))!=len(names): raise ValueError('Duplicate ZIP entries')
        if z.testzip() is not None: raise ValueError('CRC verification failed')
        expected = {'bonekeep/'+e['path'] for e in entries}|{'bonekeep/MANIFEST.json'}
        if set(names)!=expected: raise ValueError('Missing or unexpected project files')
        for entry in entries:
            blob = z.read('bonekeep/'+entry['path'])
            if len(blob)!=entry['bytes'] or hashlib.sha256(blob).hexdigest()!=entry['sha256']:
                raise ValueError('Hash / size mismatch: '+entry['path'])
    temporary.replace(output)
    digest = hashlib.sha256(output.read_bytes()).hexdigest()
    print(json.dumps({'zip':str(output),'version':version,'bytes':output.stat().st_size,'files':len(entries)+1,'sha256':digest,'verification':'complete source file set, unique entries, CRC, sizes and SHA-256 PASS'}))

if __name__=='__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--output',type=Path)
    args = parser.parse_args()
    version = (ROOT/'VERSION.txt').read_text().strip()
    package(args.output or ROOT.parent/f'BONEKEEP_Reaction_Animations_Godot_4.7.2_v{version}.zip')
