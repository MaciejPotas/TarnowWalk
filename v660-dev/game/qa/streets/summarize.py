"""Readable, machine-derived per-way coverage. Input is a single build's route log."""
import argparse, csv, html, io, json
from pathlib import Path
from collections import Counter
src=Path(__file__).resolve().parents[2]
parser=argparse.ArgumentParser()
parser.add_argument('folder',type=Path,help='Folder containing routes.jsonl.')
args=parser.parse_args()
folder=args.folder.resolve()
ways=json.loads((src/'v660'/'ways.json').read_text(encoding='utf-8'))
if (folder/'engine.log').is_file():
    engine=(folder/'engine.log').read_text(encoding='utf-8',errors='replace')
    if 'ERROR:' in engine:
        raise SystemExit('Engine errors detected. Inspect engine.log before reporting coverage.')
rows={}
for line in (folder/'routes.jsonl').read_text(encoding='utf-8').splitlines(keepends=True):
    if not line.endswith('\n'):
        break
    row=json.loads(line)
    key=(row['id'],row['mode'])
    if key in rows:
        raise ValueError(f'duplicate case {key}')
    if not (folder/row['trace']).is_file():
        raise ValueError(f'trace not found {key}')
    if row['status']=='PASS' and min(row['furthest_m'],row['distance_m'])<row['length_m']*.90:
        row['status']='FAIL'
        row['issue']='SHORT_TRAVERSAL'
    rows[key]=row

modes={'walk':'Pieszo','board':'Deskorolka','car':'Samochód'}
palette={'PASS':'#47c6a9','FAIL':'#ff7b71','NOT VERIFIED':'#445869'}
stats={mode:Counter(rows.get((key,mode),{}).get('status','NOT VERIFIED') for key in ways) for mode in modes}
with (folder/'coverage.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.writer(f)
    w.writerow(['id','street','type','mode','traversal','issue','last_collider','furthest_m','length_m','contacts','trace'])
    for k,(street,kind,*rest) in ways.items():
        for mode in modes:
            r=rows.get((k,mode),{})
            w.writerow([k,street,kind,mode,r.get('status','NOT VERIFIED')]+[r.get(field,'') for field in ('issue','last_collider','furthest_m','length_m','contacts','trace')])
print(folder,stats)
svg=io.StringIO()
def tag(s): print(s,file=svg)
def label(x,y,size,content,fill='#e8f1f8'):
    tag(f'<text x="{x}" y="{y}" font-size="{size}" fill="{fill}">{html.escape(content)}</text>')
tag('<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 1650 600" font-family="Segoe UI, sans-serif">')
tag('<rect width="1650" height="600" fill="#12212e"/>')
label(28,38,25,'Tarnów Walk 3D  /  Przejazdy i przejścia po odcinkach ulic')
label(28,66,15,'Wyniki kontrolera ruchu w symulacji bez renderowania. Oceny wizualne wymagają odrębnej weryfikacji.','#aec2d0')
for i,(mode,title) in enumerate(modes.items()):
    x=26+540*i
    label(x,110,21,title)
    for j,(state,color) in enumerate(palette.items()):
        text_color=color if j<2 else '#92a4b4'
        label(x+120*j,136,14,f"{state} {stats[mode][state]}",text_color)
    def xy(pt):
        return x+(pt[0]+860)*.367,150+(pt[1]+446)*.367
    for status in reversed(palette):
        for k,(name,kind,line,surface) in ways.items():
            r=rows.get((k,mode),{})
            if r.get('status','NOT VERIFIED')!=status:continue
            points=' '.join(f'{a:.2f},{b:.2f}' for a,b in map(xy,line))
            text=html.escape(f'{k} {name} {status} '+r.get('issue',''))
            tag(f'<polyline points="{points}" stroke="{palette[status]}" stroke-width="1.7" fill="none" stroke-linecap="round"><title>{text}</title></polyline>')
            if status=='FAIL':
                a,b=xy(r['end'])
                tag(f'<circle cx="{a}" cy="{b}" r="2.6" fill="#ffc177"><title>{text}</title></circle>')
label(28,568,15,'Pomarańczowe punkty pokazują końce przerwanych prób. Szary oznacza brak wyniku, także na odcinkach pieszych dla aut.','#aec2d0')
tag('</svg>')
(folder/'route.svg').write_text(svg.getvalue(),encoding='utf-8')
