"""Join actual render and route evidence without promoting an older revision."""
import json, csv, html
from pathlib import Path
CARS={'residential','service','tertiary','living_street','unclassified'}
def fields(r):
    for mode in ('walk','skate','car'):
        if mode=='car' and r['type'] not in CARS: continue
        yield mode
        yield mode+'_reverse'

def street_style(r):
    keys=list(fields(r))
    if any(r[k]=='FAIL' for k in keys):return '#e98967'
    if all(r.get(k)=='PASS' for k in keys):
        if all(r.get(k+'_current') is True for k in keys):return '#90e1b4'
        return '#88b3dc'
    return '#eed49f'

def streets_data(streets,audit,qa):
    reports={}
    latest={}
    for file in sorted(audit.glob('axes*/assessments.csv'),key=lambda f:f.stat().st_mtime):
        with file.open(encoding='utf-8-sig',newline='') as fp:
            for rec in csv.DictReader(fp):
                reports[rec['id']]=dict(rec,batch=file.parent.name)
    for file in sorted(qa.glob('axes*/captures/axes.jsonl'),key=lambda f:f.stat().st_mtime):
        log=(file.parent.parent/'survey.log').read_text(encoding='utf-8',errors='replace')
        if 'TW660 AXES ' not in log or 'ERROR:' in log or 'WARNING:' in log:continue
        for line in file.read_text(encoding='utf-8').splitlines():
            item=json.loads(line)
            if (file.parent/(item['id']+'.jpg')).is_file():
                latest[item['id']]=dict(item,batch=file.parent.parent.name)
    for r in streets:
        a=reports.get(r['id'],{})
        r.update(score=a.get('score',''),validation=a.get('status') or 'NOT VERIFIED',review_batch=a.get('batch',''),problems=a.get('findings',''),review_images=a.get('renders',''))
        r['axes_frames']=sum(v['way']==r['id'] for v in latest.values())
        if r['type'] not in CARS:r['car']=r['car_reverse']='N/D'
    return latest

def details(table,manifest,telemetry,links,streets,buildings):
    body='<h2>Wydajność eksportu</h2>'
    if telemetry:
        data=[['Pierwszy kadr menu','%.2f s'%(manifest.get('first_capture_ms',0)*.001)]]
        for field,title,scale in [('memory','Pamięć statyczna silnika w MiB',1048576),('video_bytes','Pamięć GPU w MiB',1048576),('objects','Obiekty',1),('draw_calls','Wywołania rysowania na klatkę',1)]:
            data.append([title,round(max(row.get(field,0) for row in telemetry)/scale,1)])
        body+='<p>Maksima z próbek testu uruchomienia. Czas pierwszego kadru obejmuje inicjalizację.</p>'+table(['Pomiar','Wartość'],data)
    rows=manifest.get('cadence',[])
    if rows:
        body+='<h3>Ruch przez 72 kroki fizyki</h3>'+table(['Próba','Limit FPS','Zmierzono FPS','Średnio ms na klatkę','Dystans w m'],[[r['id'],r['limit'],round(r['measured_fps'],2),round(1000/r['measured_fps'],2),round(r['distance'],4)] for r in rows])
    count=sum(1 for r in streets for k in fields(r))
    passed=sum(r[k]=='PASS' for r in streets for k in fields(r))
    current=sum(r[k]=='PASS' and r.get(k+'_current') is True for r in streets for k in fields(r))
    body+=f'<h2>Ruch na odcinkach</h2><p>Zestaw prób dla wskazanego zakresu, {passed}/{count} zaliczonych. Z nich {current} na wskazanej rewizji. N/D oznacza odcinek poza testami samochodu.</p>'
    body+='<h3>Przejścia bez ponownego ustawienia postaci</h3>'+table(['Przejście','Tryb','Kierunek','Dystans w m','Odchylenie w m','Wynik','Rewizja'],[[r['street'],r['mode'],r['direction'],round(r['distance_m'],2),round(r['max_lateral_m'],3),r['status'],r.get('revision','')] for r in links])
    body+='<h2>Oceny ulic i placów</h2>'+table(['Nazwa','Odcinek','Ocena','Decyzja','Seria','Uwagi'],[[r[k] for k in ('street','id','score','validation','review_batch','problems')] for r in streets if r['score']])
    below=[r for r in buildings if any(x and float(x)<80 for x in (r['architecture'],r['visual']))]
    body+='<h2>Budynki z oceną poniżej 80</h2>'+table(['Obiekt','ID','Architektura','Grafika','Uwagi'],[[r[k] for k in ('address','physical_id','architecture','visual','issues')] for r in below])
    return body
