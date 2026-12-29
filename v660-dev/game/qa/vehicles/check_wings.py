"""Cross-check measured western school annexes using source geometry, not renders.

Run python game/qa/vehicles/check_wings.py ref/TarnowWalk/geodata/horizon.json.gz
The optional directory argument checks camera attachment, corrected colliders,
the number of surveyed polygons removed from the background and engine errors.
"""
import gzip
import json
import re
import struct
import sys
from pathlib import Path

src=Path(__file__).resolve().parents[2]/'v660'
script=(src/'brodz.gd').read_text(encoding='utf-8-sig')
lookup={'DDC1':'PORT','D72A':'HUT'}
lots=json.loads((src/'parcels.json').read_bytes())
extensions=json.loads((src/'extended.json').read_bytes())
terrain=(src/'terrain.bin').read_bytes()
X,Z,W,H=struct.unpack_from('<iiii',terrain)

def ground(x,z):
    return struct.unpack_from('<f',terrain,16+12*((round(x)-X)+W*(round(z)-Z)))[0]

def check(gis):
    source=json.load(gzip.open(gis))['buildings']
    for code,constant in lookup.items():
        records=[item for item in source if item[0].split('-')[3]==code]
        assert len(records)==1, code
        _,(x,z,elev),faces=records[0]
        polygons=[face[0] for kind,face in faces if kind=='Roof']
        assert len(polygons)==1 and len(polygons[0])>=4, code
        survey=[[u,-v,round(h-elev,2)] for u,v,h in polygons[0]]
        text=script.split('const '+constant+'=')[1].split(']]')[0]+']]'
        actual=json.loads(text)
        assert sorted(actual)==sorted(survey), code
        footprint=[[a,b] for a,b,h in actual]
        assert [row[1] for row in extensions if row[0]==code]==[footprint], code
        assert [row[1] for row in lots if row[0]==code]==[footprint], code
        offsets=[ground(x,-z)+h-ground(a,b) for a,b,h in actual]
        assert min(offsets)>3.4, code
        print(code,'verified',len(actual),'eaves. Ground offsets (m)',[round(h,2) for h in offsets])

def verify_run(folder):
    log=(folder/'groves.log').read_text(encoding='utf-8')
    assert 'ERROR:' not in log and ' FAIL' not in log
    for code in lookup:
        assert 'TW_BRODZ '+code in log
        assert 'WING_'+code+' PASS' in log
        assert re.search(r'survey tile replacement .*"'+code+r'"\s*:\s*[1-9]',log)
    assert all((folder/'captures'/('wing_%02d.jpg'%i)).stat().st_size>10000 for i in range(10))
    print('Camera files and physical wall counts verified. Inspect each frame separately.')

if __name__=='__main__':
    check(Path(sys.argv[1]))
    if len(sys.argv)>2:
        verify_run(Path(sys.argv[2]))
