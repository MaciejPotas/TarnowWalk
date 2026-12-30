"""Generate the public register and a private offline comparison viewer."""
import argparse
import csv
import json
import re
from collections import Counter
from pathlib import Path
from statistics import mean

ROOT = Path(__file__).resolve().parents[2]
DOC = ROOT/'docs/v660/moscickiego'
SPOT = ROOT.parent/'qa/spot'
DATA = ROOT/'v660/moscickiego'
FIELDS = 'id address sector type reference confidence iterations previous score issues status reviewer commit renders next'.split()


def read(name):
    with (DOC/name).open(encoding='utf-8-sig', newline='') as stream:
        return list(csv.DictReader(stream))


def sources():
    cards={}
    for path in sorted((DOC/'references').glob('*.md')):
        for section in path.read_text('utf-8-sig').split('\n## ')[1:]:
            title=section.split('\n')[0]
            key=title.split(' · ')[0]
            if re.fullmatch('[A-F0-9]{4}|osm-[0-9]+',key):
                cards[key]=(path.name,section)
    return cards


def street_entries():
    roads=json.loads((DATA/'roads.json').read_bytes())
    for key,label,sector in [('JOIN','Styk terenu przy Dembowskiego',4),
            ('HOD','Hodowlana · jezdnie i wyspa',7),('ZEBRA','Hodowlana · przejście piesze',7),
            ('DECK','Płyty przejazdu kolejowego',7),('GATES','Urządzenia przejazdu kolejowego',7),
            ('BIKE','Hodowlana · przejazd rowerowy',7),('PKP','Przejazd kolejowy · linia 115',7)]:
        yield key,label,sector,'infrastruktura',''
    def sector(x):
        return 1+sum(x<edge for edge in (-354,-612,-819,-1154,-1475,-1797))
    for way,a,b,kind,lanes,direction in roads['parts']:
        yield 'W'+way,f'Mościckiego · węzły {a}–{b}',sector(roads['axis'][a][0]),'jezdnia','way/'+way
    for key,(x,z),kind,name,_ in roads['features']:
        if kind=='tree' or key in ('2151934899','5469407194'):continue
        label={'crossing':'Przejście','traffic_signals':'Sygnalizacja','waste_basket':'Kosz'}
        yield 'N'+key,name or f'{label.get(kind,kind)} · X {x:.0f}',sector(x),kind,'node/'+key
    pieces=Counter()
    for key,line in roads['paths']:
        pieces[key]+=1
        yield 'P'+key+'-'+str(pieces[key]),'Dojście · X %.0f'%line[0][0],sector(line[0][0]),'ciąg pieszy','way/'+key


def entries():
    reviews=json.loads((DOC/'reviews.json').read_bytes())
    cards=sources()
    levels={r['id']:r for r in read('levels.csv')}
    lots=read('INVENTORY.csv')
    rows=[]
    for r in lots:
        key=r['id']
        source=levels[key]
        card,notes=cards.get(key,('pomiary.md',''))
        building=r['geometry']=='survey' and key!='DC72'
        state='IMPLEMENTING' if building else 'RESEARCH'
        issue='Brak potwierdzenia fasady i detali'
        action='Uzupełnić widoki uliczne i porównać obrys'
        if r['geometry']=='outline':
            issue='Obrys bez potwierdzonej odrębnej bryły'
            action='Wyjaśnić dopasowanie i wysokość'
        elif key in cards and not building:
            action='Porównać model z kartą i uzupełnić brakujące obserwacje'
        row=dict(r,reference=card,notes=notes,kind='budynek',status=state,issues=issue,next=action,
                 type=source['usage'] or r['type'] or 'budynek',confidence=source['confidence'] or 'nieznana',
                 levels=source['levels'],commit='4ba15f4' if building else '',
                 link='way/'+r['osm'] if r['osm'] else '')
        rows.append(row)
    for key,name,sector,kind,link in street_entries():
        rows.append(dict(id=key,address=name,sector=sector,type=kind,kind='ulica',reference='ulica.md',
                    confidence='OSM / ortofoto',status='RESEARCH',issues='Wymagana kontrola lokalna',
                    next='Zestawić położenie z ujęciem i sprawdzić kolizje',link=link))
    for r in rows:
        key=r['id']
        trials=[]
        if key in reviews:
            r['status'],r['commit'],r['issues'],r['next'],trials=reviews[key]
            r['reviewer']='audyt'
        if r['status']=='PASS':
            raise ValueError('Provide independent integrated evidence before recording PASS')
        r['iterations']=len(trials)
        r['renders']=' '.join(t[0] for t in trials)
        r['trials']=trials
        scores=[score for _,score,_ in trials if score is not None]
        if scores:
            r['score']=scores[-1]
            if len(scores)>1:r['previous']=scores[-2]
        if key in ('D7D6','D7D7','D6AD','E0D3'):
            r['renders']=(r['renders']+' mos-block1').strip()
        if key in ('HOD','BIKE','PKP','ZEBRA') and 'mos-west6' not in r['renders']:
            r['renders']+=' mos-west6'
        if key in ('PKP','GATES','DECK','osm-906074649'):
            r['reference']='skrzyzowania.md'
            for trial in ['mos-rail2','mos-west8']:
                if trial not in r['renders']:r['renders']+=' '+trial
        if key in ('HOD','BIKE','ZEBRA'):r['renders']+=' mos-west8'
        if key in ('N4958532749','N9249063048') and key not in reviews:
            r.update(commit='MOS-010',status='INDEPENDENT_REVIEW',
                     renders='mos-life1 mos-life2 mos-life3 mos-life4' if key=='N4958532749' else 'mos-cross1 mos-cross2',
                     issues='Próba ruchu, brak odbioru wyposażenia',next='Ocenić w pełnym otoczeniu')
        if key in ('E0CF','D7D7','D6AD','E0D3'):
            r['renders']+=' mos-group2 mos-group4 mos-group5'
        if key=='E0CF' and 'mos-12d' not in r['renders']:r['renders']+=' mos-12d'
        if key=='osm-221183006':
            r.update(reference='dachy.md',type='rozbieżny obrys',confidence='EGiB / ULDK',levels='',
                     issues='Dawny obrys 111_BUD w BDOT nie odpowiada obecnemu 112_BUD.',
                     next='Opracować tylko tylny obiekt 112_BUD i ogrodzenie od ulicy.')
        if key=='DF45':r['address']='Ignacego Mościckiego 27A · Muzeum'
        if key=='osm-906074649':
            r['address']='Budynek przy przejeździe 115'
    assert len(set(r['id'] for r in rows))==len(rows)
    assert set(reviews)<={r['id'] for r in rows}
    return rows


def export(rows,dest):
    with (DOC/'ACCEPTANCE.csv').open('w',encoding='utf8',newline='') as f:
        writer=csv.DictWriter(f,FIELDS,extrasaction='ignore',lineterminator='\n')
        writer.writeheader()
        writer.writerows(rows)
    if dest is None:return
    if ROOT.parent.parent in dest.resolve().parents:
        raise ValueError('Keep private viewer outside the repository')
    frames={}
    for r in rows:
        r['doc']=(DOC/'references'/r['reference']).as_uri()
        for trial in r['renders'].split():
            if trial not in frames:
                frames[trial]={p.stem:p.as_uri() for p in sorted((SPOT/trial).glob('spot-*/*.jpg'))}
    buildings=[r for r in rows if r['kind']=='budynek']
    scores=[r['score'] for r in buildings if 'score' in r]
    stats=Counter(r['status'] for r in buildings)
    summary={'Obrysy':len(buildings),'Karty fasad':sum(r['reference'] not in ('pomiary.md','hodowlana.md','dachy.md') for r in buildings),
             'Nowe bryły':sum(r['geometry']=='survey' and r['id']!='DC72' for r in buildings),
             'Lokalnie':stats['LOCAL_ACCEPTED'],'PASS':stats['PASS'],'Odrzucone':stats['REJECTED'],
             'Blokady':stats['BLOCKED'],'Średnia ocenionych':round(mean(scores),1) if scores else '—',
             'Minimum':min(scores,default='—'),'Oceny budynków':sum(r['iterations'] for r in buildings)}
    payload=json.dumps(dict(rows=rows,frames=frames,stats=summary),ensure_ascii=False).replace('<',r'\u003c')
    template=Path(__file__).with_name('atlas.html.in').read_text('utf8')
    dest.write_text(template.replace('/*DATA*/',payload),'utf8')
    print(summary,'tracked',len(rows),'frames',sum(map(len,frames.values())))


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('private_html',nargs='?',type=Path)
    export(entries(),parser.parse_args().private_html)
