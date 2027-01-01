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
FIELDS = 'id address sector type reference confidence iterations previous score issues status reviewer commit renders next minimum prior_decision prior_visual prior_note'.split()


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
    for key,label,sector in [('SOWPOST','Sowińskiego · znaki i latarnie',1),
                            ('SOWBAY','Sowińskiego · parking skośny',1),('BAY25','Pas postojowy przy Sowińskiego · nr 6–8',1),
                            ('SCREEN112','Ogrodzenie przy Mościckiego 12',1),('JOIN','Styk terenu przy Dembowskiego',4),
            ('FORK','Łącznik przy Szujskiego · węzły 74–82',6),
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
        if key=='T44':
            yield key,name,sector(x),kind,''
            continue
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
    policy={r['physical_id']:r for r in read('../building_policy.csv')}
    history={r['id']:r for r in read('../visual_scores.csv')}
    rows=[]
    for r in lots:
        key=r['id']
        source=levels[key]
        card,notes=cards.get(key,('pomiary.md',''))
        building=r['geometry']=='survey' and key not in ('DC72','DF0E')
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
        prior=policy.get(key,{})
        row.update(minimum=max(80,int(prior.get('minimum',80))),prior_decision=prior.get('prior_decision',''),
                   prior_visual=prior.get('visual',''),prior_note=history.get(key,{}).get('obserwacje',''))
        if row['prior_decision']=='REJECTED':
            row.update(status='REJECTED',issues=row['prior_note'] or 'Do ponownej weryfikacji po starszej ocenie')
        rows.append(row)
    for key,name,sector,kind,link in street_entries():
        rows.append(dict(id=key,address=name,sector=sector,type=kind,kind='ulica',reference='ulica.md',
                    confidence='OSM / ortofoto',status='RESEARCH',issues='Wymagana kontrola lokalna',
                    next='Zestawić położenie z ujęciem i sprawdzić kolizje',link=link))
    supplements=(DOC/'references/uzupelnienia.md').read_text('utf-8-sig').split('\n### ')[1:]
    east=(DOC/'references/wschod2.md').read_text('utf-8-sig').split('\n### ')[1:]
    west=(DOC/'references/zachod1.md').read_text('utf-8-sig').split('\n### ')
    start=(DOC/'references/start2.md').read_text('utf-8-sig').split('\n### ')
    fronts=(DOC/'references/fronty3.md').read_text('utf-8-sig').split('\n### ')
    further=(DOC/'references/fronty4.md').read_text('utf-8-sig').split('\n### ')
    junction=(DOC/'references/styki.md').read_text('utf-8-sig').split('\n### ')[1:]
    shops=(DOC/'references/partery2.md').read_text('utf-8-sig').split('\n### ')[1:]
    west2=(DOC/'references/zachod2.md').read_text('utf-8-sig').split('\n### ')
    side_notes=(DOC/'references/boczne1.md').read_text('utf-8-sig').split('### ')
    profiles=(DOC/'references/wschod3.md').read_text('utf-8-sig').split('\n### ')
    for r in rows:
        key=r['id']
        sections=[p for p in profiles[1:] if key in p.split('\n')[0].split()]
        if key in ('E012','E013'):
            sections.extend(p for p in profiles[1:] if p.startswith('Kominy '))
        if sections:
            r['notes']=r.get('notes','')+'\n\n'+'\n\n'.join([profiles[0].strip(),*sections])
        if key in ('D760','E0D4'):r['reference']='start2.md'
        if key in ('E4BF','D7D4'):
            r['reference']='naroznik4.md'
            data=(DOC/'references/naroznik4.md').read_text('utf-8-sig').split('### ')
            r['notes']=r.get('notes','')+'\n\n'+'\n\n'.join(part.strip() for part in data[1:] if part.startswith(key))
        for part in shops:
            if key in part.split(' · ')[0].replace(',', ' ').split():
                r['notes']=r.get('notes','')+'\n\n'+part.strip()
                if key in ('E056','DA10','D7D3','E191'):
                    r.update(reference='partery2.md',confidence='zdjęcie częściowe / ALS')
        for part in junction:
            if key in part.split(' · ')[0].split(' i '):
                r['notes']=r.get('notes','')+'\n\n'+part.strip()
                if key in ('E4BE','D9AB','D7DA','E00F','DF38','E4BF'):
                    r.update(reference='styki.md',confidence='zdjęcie częściowe / ALS')
        if key=='E4BE':
            r.update(reference='krakowska13.md',confidence='zdjęcia / ALS / LoD2')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references/krakowska13.md').read_text('utf-8-sig')
        for part in west2[1:]:
            if key not in part.split(' · ')[0].split(' i '):continue
            r['notes']=r.get('notes','')+'\n\n'+west2[0].strip()+'\n\n'+part.strip()
            if key in ('E0FE','D870','E0CD'):
                r.update(reference='zachod2.md',confidence='zdjęcie częściowe / ALS' if key=='E0FE' else 'prawdopodobna identyfikacja ze zdjęcia / ALS')
        if key in ('D7D3','D7D4','E4BE','E4BF','BAY25','SOWPOST','SOWBAY'):
            r.setdefault('notes','')
            r['notes']+='\n\n'+(DOC/'references/wloty1.md').read_text('utf-8-sig')
        if key in ('SOWPOST','SOWBAY'):
            r.update(reference='wloty1.md',confidence='ortofoto / fotografia / ALS')
        for part in side_notes[2:]:
            if ('112_BUD' if key=='osm-221183006' else key) in part.split(' · ')[0].split(' i '):
                r['notes']=r.get('notes','')+'\n\n'+side_notes[1]+'\n'+part
        if key=='BAY25':
            r.update(reference='jezdnie.md',confidence='ortofoto / geometria Krakowskiej',
                     notes=r['notes']+'\n\n'+(DOC/'references/jezdnie.md').read_text('utf-8-sig').split('### Pas postojowy')[-1])
        nearby=[p for p in west[1:] if key in p.split('\n')[0].split()]
        if nearby:
            if key in ('E00F','DF7B','DF7C','DF37','DA10','DF7E','DF7D'):
                nearby.extend(p for p in west[1:] if p.startswith(('Chodniki,','Występy dachowe')))
            r['notes']=r.get('notes','')+'\n\n'+'\n\n'.join([west[0].strip(),*nearby])
        for part in start[1:]:
            if part.startswith(key+' · '):
                r['notes']=r.get('notes','')+'\n\n'+start[0].strip()+'\n\n'+part.strip()
                r['confidence']='ortofoto / ALS' if key.startswith('osm-') else 'zdjęcia / ALS / LoD2'
        for part in fronts[1:]:
            if part.startswith(key+' · '):
                r['notes']=r.get('notes','')+'\n\n'+fronts[0].strip()+'\n\n'+part.strip()
        for part in further[1:]:
            if key in part.split('\n')[0].replace(',', ' ').split():
                r['notes']=r.get('notes','')+'\n\n'+further[0].strip()+'\n\n'+part.strip()
                if key in ('D967','DF44','DEB9','DEB8'):
                    r.update(reference='fronty4.md',confidence='zdjęcie częściowe / ALS')
        for part in east:
            if key in part.split('\n')[0].split(' · ')[0].split(' i '):
                r['notes']=r.get('notes','')+'\n\n'+part.strip()
        sections={'osm-221183006':'112_BUD','N4958532749':'przystanek 02','T44':'przystanek 03',
                  'N9249063048':'Pułaskiego','D7F4':'112_BUD'}
        for part in supplements:
            if sections.get(key,key) in part.split('\n')[0]:
                r['notes']=r.get('notes','')+'\n\n'+part.strip()
        if key in ('E00F','DF7E','DF7B','DF7C','DF37','DA10','DF7D'):
            roof17,neighbours=(DOC/'references/krzywe17.md').read_text('utf-8-sig').split('### Sąsiednie oficyny i podwórza')
            if key=='E00F':
                r.update(reference='krzywe17.md',confidence='zdjęcia / NID / ALS / LoD2')
                r['notes']=r.get('notes','')+'\n\n'+roof17
            elif key in neighbours:
                r['notes']=r.get('notes','')+'\n\n'+neighbours
        if key=='DF7E':
            r.update(reference='dom18.md',confidence='dziedziniec / NID / ALS / LoD2')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references/dom18.md').read_text('utf-8-sig')
        r.setdefault('minimum',80)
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
            if r['status']=='LOCAL_ACCEPTED' and scores[-1]<r['minimum']:
                raise ValueError('Below required minimum '+key)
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
        if key=='FORK':
            r.update(reference='jezdnie.md',commit='MOS-024',renders='mos-fork1 mos-fork2 mos-fork3 mos-fork4 mos-fork5')
        if key in ('HOD','BIKE','ZEBRA','PKP','GATES','DECK','osm-906074649'):
            r['renders']+=' mos-west9'
            if key in ('PKP','GATES','DECK','osm-906074649'):r['renders']+=' mos-rail3'
        if key=='T44':r['confidence']='ortofoto / IKC / wykaz miejski'
        if key in ('E0CF','D7D7','D6AD','E0D3'):
            r['renders']+=' mos-group2 mos-group4 mos-group5'
        if key=='N9249063048' and 'mos-cross3' in r['renders']:r['renders']+=' mos-back1'
        if key=='E0CF' and 'mos-12d' not in r['renders']:r['renders']+=' mos-12d'
        if key in ('D760','E0D4'):
            r['renders']+=' mos-68a mos-68b mos-68c mos-68e'
        if key in ('E4BF','E0D4'):
            r['renders']+=' mos-kr10'
        if key in ('E4BE','BAY25'):
            r['renders']+=' mos-pk12'
        if key=='D7D4':
            r['renders']+=' mos-sow9 mos-la12 mos-pk7'
        if key in ('D760','E0D4','E4BF'):
            r['renders']+=' mos-468b mos-468c mos-468d mos-468e'
        if key=='E0CF':
            r['renders']+=' mos-entryb0 mos-group6 mos-group7 mos-112step mos-112step2'
        if key=='DF80':
            r['renders']=r['renders'].replace('mos-16g','mos-16e mos-16f mos-16g')
        if key in ('DF80','DF7E','D7F4','E012','E013','DB29'):
            r['renders']=(r['renders']+' mos-16k mos-18h mos-18j mos-18p').strip()
        if key in ('DF7D','DF7E','DF7F'):
            r['renders']=(r['renders']+' mos-20f mos-20h').strip()
        if key=='DA10':
            r.update(reference='dom23.md',confidence='PRG / zdjęcia / ALS / LoD2')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references/dom23.md').read_text('utf-8-sig')
        if key=='DF37':
            # INVENTORY retains the eastern OSM address match. The municipal
            # address point on the longer west wing is 21 (see dom19.md).
            r.update(address='Ignacego Mościckiego 21 · narożnik nr 19 w OSM',
                     reference='dom19.md',confidence='PRG / NID / ALS / LoD2')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references/dom19.md').read_text('utf-8-sig')
        if key in ('DF37','DA10'):
            r['notes']+='\n\n'+(DOC/'references/brama21.md').read_text('utf-8-sig')
        if key=='DA10':
            r['renders']=('mos-21d '+r['renders']).strip()
        if key=='DF37':
            r['renders']+=' mos-23d'
        if key in ('DF7B','DF79','DF7A','E10E','D967'):
            r['notes']+='\n\n'+(DOC/'references/styki24.md').read_text('utf-8-sig')
        if key in ('DF79','DF7A','E10E'):
            r['renders']=(r['renders']+' mos-24i').strip()
        if key=='D967':
            r['renders']=r['renders'].replace('mos-25d1','mos-25c1 mos-25d1 mos-25e1')
        if key in ('DF79','DF7A'):
            r['notes']+='\n\n'+(DOC/'references/przejazd26.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-26d3','mos-26c2 mos-26d3 mos-26e1')+' mos-26g1 mos-26h1'
        if key=='E056':
            r['notes']+='\n\n'+(DOC/'references/wejscia28.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-28d4','mos-28c mos-28d4 mos-28e')
        if key=='D74B':
            for name in ['wejscia30.md','podworze30.md']:
                r['notes']+='\n\n'+(DOC/'references'/name).read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-30e1','mos-30d mos-30e1')
        if key in ('E8F1','E7E6'):
            r.update(reference='dom31.md',confidence='ALS / ortofoto / BDOT10k')
            r['notes']+='\n\n'+(DOC/'references/dom31.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-31h','mos-31g2 mos-31h')
        if key=='DF43':
            r.update(reference='dom29.md',confidence='ALS 2012, 2017, 2025 / ortofoto / EGiB')
            r['notes']+='\n\n'+(DOC/'references/dom29.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-29e','mos-29d mos-29e')
        if key=='DF44':
            r['notes']+='\n\n'+(DOC/'references/wejscia27.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-27d2','mos-27c mos-27d2 mos-27e1').replace('mos-27h1','mos-27g1 mos-27h1')
        if key=='DF7B':
            r['renders']=r['renders'].replace('mos-24g','mos-24f mos-24g')
        if key in ('DF7B','DF37','DF7C'):
            r['notes']+='\n\n'+(DOC/'references/krzyzowka24.md').read_text('utf-8-sig')
        if key in ('DF7C','DF7D','D67A'):
            r['renders']=(r['renders']+' mos-22e mos-22g mos-22h').strip()
        if key=='DF7C':
            r['renders']=r['renders'].replace('mos-22f','mos-22d mos-22f')
        west_cards={'D967':25,'DF44':27,'DF7B':24,'DF79':26,'DF7A':26,'E056':28,'D74B':30,'DF78':32,'D6A9':33,'DF41':33,'DF77':34,'DF42':35,'DEBC':36,'DEBD':40,'DEBE':40,'DA70':40}
        if key=='DF77':
            r['notes']+='\n\n'+(DOC/'references/sikorskiego.md').read_text('utf-8-sig')
        if key=='E0FE':
            r.update(reference='wilsona2.md',confidence='ALS / TAR24M / osie wejść ze starszych skanów')
            r['notes']+='\n\n'+(DOC/'references/wilsona2.md').read_text('utf-8-sig')
        if key in ('D870','DF11','DF10'):
            r['renders']+=' mos-wpd mos-wpf'
        if key=='D870':
            r.update(reference='wilsona1.md',confidence='ALS / ortofoto / identyfikacja z TAR24M prawdopodobna')
            r['notes']+='\n\n'+(DOC/'references/wilsona1.md').read_text('utf-8-sig')
        if key=='DF11':
            r['renders']+=' mos-wil'
            r.update(reference='dom47.md',confidence='ALS / ortofoto / IKC ze stycznia 2022 r. / parter częściowo szacowany')
            r['notes']+='\n\n'+(DOC/'references/dom47.md').read_text('utf-8-sig')
        if key=='DF12':
            r['renders']+=' mos-47h'
            r.update(reference='dom45.md',confidence='ALS / ortofoto / IKC z 2022 r. / wejście tylne szacowane')
            r['notes']+='\n\n'+(DOC/'references/dom45.md').read_text('utf-8-sig')
        if key=='DF13':
            r['renders']+=' mos-45g'
            r.update(reference='dom43.md',confidence='ALS / ortofoto / fotografia Tarnowska.tv z 2025 r.')
            r['notes']+='\n\n'+(DOC/'references/dom43.md').read_text('utf-8-sig')
        if key=='DF14':
            r['renders']+=' mos-43j'
            r.update(reference='dom41.md',confidence='ALS / ortofoto / zdjęcia tyłu i szczytów, front częściowo szacowany')
            r['notes']+='\n\n'+(DOC/'references/dom41.md').read_text('utf-8-sig')
        if key=='DC0E':
            r['renders']+=' mos-41e'
            r.update(reference='pulaskiego30.md',confidence='ALS / ortofoto / zdjęcia z 2019 i 2024')
            for name in ['pulaskiego30.md','pulaskiego-naroza.md']:
                r['notes']+='\n\n'+(DOC/'references'/name).read_text('utf-8-sig')
        if key=='DE7A':
            r['renders']+=' mos-dce'
            r.update(reference='pulaskiego31.md',confidence='ALS / ortofoto / zdjęcia z 2019, 2024 i 2026')
            for name in ['pulaskiego31.md','pulaskiego-naroza.md','pulaskiego.md']:
                r['notes']+='\n\n'+(DOC/'references'/name).read_text('utf-8-sig')
        if key=='DF42':
            r['renders']+=' mos-pui'
            r['notes']+='\n\n'+(DOC/'references/pulaskiego31.md').read_text('utf-8-sig')
        if key in ('DEBC','DEBD','DEBE','DA70'):
            other='dom40.md' if key=='DEBC' else 'dom36.md'
            for extra in [other,'sikorskiego.md']:
                r['notes']+='\n\n'+(DOC/'references'/extra).read_text('utf-8-sig')
        if key in ('E86B','DA70'):
            r['notes']+='\n\n'+(DOC/'references/e86b.md').read_text('utf-8-sig')
            if key=='E86B':
                r.update(reference='e86b.md',confidence='ALS / ortofoto / fotografia z 2020 r.')
            else:
                r['renders']+=' mos-86e mos-86g'
        if key in west_cards:
            name='dom'+str(west_cards[key])+'.md'
            r.update(reference=name,confidence='ALS / ortofoto / widoki częściowe')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references'/name).read_text('utf-8-sig')
        if key=='DF7C':
            r.update(reference='dom22.md',confidence='zdjęcia / ALS / ortofoto / LoD2')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references/dom22.md').read_text('utf-8-sig')
        if key=='DF7D':
            r.update(reference='dom20.md',confidence='ALS / ortofoto / LoD2')
            r['notes']=r.get('notes','')+'\n\n'+(DOC/'references/dom20.md').read_text('utf-8-sig')
        if key=='DB29':r['renders']=r['renders'].replace('mos-15c','mos-15b mos-15c')
        if key in ('DB29','E012','E00F'):
            r['renders']=(r['renders']+' mos-row3 mos-row4 mos-row5 mos-row6 mos-row7').strip()
        if key=='D7F4':r['renders']=r['renders'].replace('mos-14f','mos-14e mos-14f')
        if key=='E012':r['renders']=r['renders'].replace('mos-13e','mos-13d mos-13e')
        if key in ('E012','D7F4','E013','DB29','DF80'):
            r['renders']=(r['renders']+' mos-bend1').strip()
        if key in ('SCREEN112','osm-221183006','D7F4','E0CF'):
            r['renders']+=' mos-112e mos-112f mos-112g'
        if key=='SCREEN112':
            r.update(reference='dachy.md',confidence='ALS 2025 / zdjęcie częściowe')
        if key in ('SCREEN112','osm-221183006'):
            if 'mos-112c' not in r['renders']:r['renders']=(r['renders']+' mos-112c').strip()
        if key=='osm-1021606367':
            r.update(reference='dom31b.md',address='Mościckiego 31B',type='105501_BUD · dom',
                     confidence='BDOT10k / OSM / ALS 2025',geometry='Rzut 119,72 m²',levels='1 + 2')
            r['notes']+='\n\n'+(DOC/'references/dom31b.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-31bf1','mos-31be mos-31bf1')
        if key=='osm-1036991611':
            r.update(reference='wejscia30.md',address='Garaż za Mościckiego 28',type='120_BUD · garaż',
                     confidence='EGiB / OSM / ALS 2025',geometry='Rzut 21,66 m²',levels='1')
            r['notes']+='\n\n'+(DOC/'references/wejscia28.md').read_text('utf-8-sig')
            r['notes']+='\n\n'+(DOC/'references/wejscia30.md').read_text('utf-8-sig')
            r['renders']=r['renders'].replace('mos-28gh','mos-28ge mos-28gh')
        if key=='osm-221183006':
            r.update(reference='dachy.md',type='112_BUD · zaplecze',confidence='EGiB / ULDK / ALS',
                     geometry='Rzut 16,96 m²',levels='1')
        if key in ('E012','E013'):
            r['renders']+=' mos-star1 mos-star2 mos-star3 mos-star4'
        if key=='E013':
            r.update(confidence='ALS 2012, 2017, 2025 / widok fragmentu')
        if key=='osm-1144163767':
            r.update(address='Zadaszenie przy Mościckiego 17',reference='zachod1.md',
                     confidence='ALS / ortofoto / obrys OSM')
        if key=='DF0E':
            r.update(reference='egib.md',confidence='WFS / NMPT 2025',commit='MOS-017',
                     issues='Brak potwierdzenia bryły z 2017 r. w skanie i ewidencji.',
                     next='Zachować wolną przestrzeń i zweryfikować w otoczeniu nr 55.')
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
    summary={'Obrysy':len(buildings),'Karty fasad':sum(r['reference'] not in ('pomiary.md','hodowlana.md','dachy.md','zaplecza.md','zachod-dachy.md','dziedzince.md','egib.md','zachod1.md') for r in buildings),
             'Nowe bryły':sum((r['geometry']=='survey' and r['id'] not in ('DC72','DF0E')) or
                              r['id'] in ('osm-1036991611','osm-1021606367') for r in buildings),
             'Lokalnie':stats['LOCAL_ACCEPTED'],'PASS':stats['PASS'],'Odrzucone':stats['REJECTED'],
             'Blokady':stats['BLOCKED'],'Średnia ocenionych':round(mean(scores),1) if scores else '—',
             'Minimum':min(scores,default='—'),'Oceny budynków':sum(r['iterations'] for r in buildings)}
    axis=json.loads((DATA/'roads.json').read_bytes())['axis']
    payload=json.dumps(dict(rows=rows,frames=frames,stats=summary,axis=axis),ensure_ascii=False).replace('<',r'\u003c')
    template=Path(__file__).with_name('atlas.html.in').read_text('utf8')
    dest.write_text(template.replace('/*DATA*/',payload),'utf8')
    print(summary,'tracked',len(rows),'frames',sum(map(len,frames.values())))


if __name__=='__main__':
    parser=argparse.ArgumentParser(description=__doc__)
    parser.add_argument('private_html',nargs='?',type=Path)
    export(entries(),parser.parse_args().private_html)
