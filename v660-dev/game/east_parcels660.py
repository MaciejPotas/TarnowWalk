"""Individually traced provisional parcels. Keep provenance distinct from CityGML."""
from pathlib import Path
import math,json,csv
root=Path(__file__).parent
assets=root/'v660'
out=root/'docs/v660'
plan='https://tarnow.pl/content/download/211134/file/1_starowka_statut.pdf'
ortho='https://mapa.targeo.pl/lwowska-14--ul/tarnow-33-100/ulica'
lots=[]
def lot(key,address,levels,h,roof,paint,style,points,source=plan):
    xs,zs=zip(*points)
    ring=[list(q) for q in points]
    lots.append(['tw'+key,ring,0,h,h+roof,levels,'PLAN',address,[],paint,style,source])
def band(key,address,levels,h,rise,paint,style,a,b,depth,source=plan):
    # Positive depth to the right in local raster coordinates.
    u,v=b[0]-a[0],b[1]-a[1]
    d=depth/math.hypot(u,v)
    lot(key,address,levels,h,rise,paint,style,[a,b,(round(b[0]-d*v,2),round(b[1]+d*u,2)),(round(a[0]-d*v,2),round(a[1]+d*u,2))],source)
# Aerial roof lines on both sides of Lwowska, individually aligned to P6.
survey={int(r['seq']):json.loads(r['approx_xz']) for r in csv.DictReader((out/'east_blocks.csv').open(encoding='utf-8-sig'))}
roof={r['order']:json.loads(r['approx_xz']) for r in csv.DictReader((out/'east_lwowska_ref.csv').open(encoding='utf-8-sig'))}
for i,key in enumerate(['L2','L2a','L4','L6','L8','L10','L14',None,'L1','L3','L5','L7','L9','L11','L13'],1):
    if key:survey[i]=roof[key]
survey[3][4]=[441.31,-152.61]
survey[6]=[roof['L10'][0],roof['L10'][1],roof['L10'][2],[506.98,-155.44],roof['L10'][-1]]
survey[8]=[roof['L10'][2],roof['L10'][3],roof['L10'][4],[506.98,-155.44]]
survey[7][-1]=roof['L10'][1]
survey[7][0][0]=495.54
survey[11][2][0]=489.85
survey[11][3][0]=479.83
# Preserve the two rear wings as separate lots for collision and roof inspection.
survey[19]=[[448.46,-105.34],[456.43,-106.98],roof['L1'][2],roof['L1'][3]]
survey[9]=[roof['L1'][0],roof['L1'][1],survey[19][1],survey[19][0],roof['L1'][5]]
survey[20]=[[456.43,-106.98],[466.45,-107.62],roof['L3'][2],roof['L3'][3]]
survey[10]=[roof['L3'][0],roof['L3'][1],survey[20][1],survey[20][0]]
survey[16]=[[x+2.69,z] for x,z in survey[16]]
survey[17]=[[x+.5,z] for x,z in survey[17]]
for i in [50,52,53]:survey[i]=[[x+1.93,z] for x,z in survey[i]]
# Northern courtyard, south-side street fronts and wings along Szeroka.
for i,(key,address,levels,h,rise,paint,style) in enumerate([
('L02','Lwowska 2',2,8.36,4.27,'eed49e','cornice'),('L02w','',2,7.6,2.4,'cead99','yard'),
('L04','Lwowska 4',3,12.6,3.5,'bf9a84','stone'),('L06','Lwowska 6',2,8.2,2.4,'dcc084','stone'),
('L08','Lwowska 8',2,6.69,2.03,'dbb58c','cornice'),('L10','Lwowska 10',3,12.1,3.5,'a05c44','stone'),
('L14','Lwowska 14',4,14.4,2.7,'ddab90','modern'),('L12','Lwowska 12',3,12.41,2.86,'e2ac93','stone'),
('L01','Lwowska 1',3,11.8,2.7,'d5b29f','stone'),('L03','Lwowska 3',3,12.09,2.8,'dabba5','cornice'),
('L05','Lwowska 5',3,12.3,3.3,'dbc8a7','cornice'),('L07','Lwowska 7',3,11.5,3.2,'c8b599','stone'),
('L09','Lwowska 9',2,8.3,2.5,'bc9281','stone'),('L11','Lwowska 11',3,11.2,3.2,'d9d4bf','cornice'),
('L13','Lwowska 13',4,14.4,2.1,'d7bcac','modern'),('S02','',2,7.5,3.2,'d3c7ac','stone'),
('S04','',1,3.2,1.45,'c8aa9e','yard'),('S06','',2,6.9,2.6,'e0bfa1','yard'),
('L01e','',2,7.5,2.2,'b7b2a1','yard'),('L03e','',2,7.9,2.8,'c6b6ac','yard')],1):
    lot(key,address,levels,h,rise,paint,style,survey[i],ortho)
for i,(levels,h,rise,paint,style) in enumerate([
(2,7.4,2.9,'ded2bb','house'),(1,3.2,1.9,'bca994','yard'),(2,6.9,2.8,'d8b49f','house'),
(2,7.5,3.2,'dbc8a6','house'),(2,7.6,2.5,'bcb8b4','house'),(1,3.6,1.4,'bda591','yard'),
(1,3.5,2.1,'cbb89c','yard'),(2,7.9,3.5,'e4c990','house'),(2,7.1,2.8,'c4b695','house'),
(2,7.8,2.5,'dac5a8','stone'),(2,7.5,2.6,'d5c6b6','modern'),(2,7.3,3.2,'d2bcb2','house'),
(2,7.3,2.2,'c2ac94','house'),(2,7.9,3.,'debfa7','house'),(1,3.5,1.8,'b8ac93','yard'),
(2,7.4,2.8,'d2a385','house')],40):
    lot('SZ'+str(i),'Szewska 12' if i==50 else '',levels,h,rise,paint,style,survey[i])
lot('B24E','',3,11.8,2.3,'d8c8a6','modern',survey[22])
lot('PR6','',1,3.8,1.8,'cfb398','house',survey[32])
fr='https://mapa.targeo.pl/franciszkanska-6--ul/tarnow-33-100/ulica'
# Approximate roof edges of the former Bernardine church in the local
# coordinate system. Street photographs define the setback and apse,
# not surveyed parcel ownership. Keep the two original review IDs.
fr_west="https://commons.wikimedia.org/wiki/File:Tarnow_dawny_klasztor_bernardynow_2.jpg"
fr_east="https://commons.wikimedia.org/wiki/File:Zesp%C3%B3%C5%82_klasztorny_bernardyn%C3%B3w.jpg"
def church(x,z):
    return [round(453.1+.9555*x-.295*z,3),round(-30.4-.295*x-.9555*z,3)]
lot('B24','Bernardyńska 24',3,12.35,2.453,'e5dcc3','cornice',
    [church(0,0),church(25.24,0),church(25.24,15.5),church(0,15.5)],fr_west)
lot('B24a','',3,11.42,3.38,'8b5744','church',
    [church(25.24,2.423),church(42.317,2.423),church(46.765,5.984),
     church(46.765,10.34),church(42.317,13.901),church(25.24,13.901)],fr_east)
band('B24b','',2,8.4,2.1,'d3b49d','yard',(459.9,-49.2),(475.2,-54.1),-6.7,fr)
band('B19','Bernardyńska 19',3,10.8,3.8,'e3c9b0','stone',(457.7,-13.1),(489.5,-24.3),12.8,fr)
band('B21','',2,8.1,2.9,'d0b393','cornice',(491.3,-24.7),(510.9,-30.3),13.1,fr)
band('B21w','',2,8.2,2.3,'c3ac9a','yard',(514.3,-14.5),(513.5,2.1),9.2,fr)
band('F07','Franciszkańska 7',2,7.8,2.3,'e9d8bd','cornice',(455.6,31.9),(480.6,22.8),-10.7,fr)
band('F09','',2,7.6,2.4,'ceb79e','yard',(456.8,20.2),(454.4,8.1),-10.2,fr)
band('F05','',2,7.9,2.7,'d5b29a','stone',(495.9,17.4),(514.,11.3),-8.6,fr)
band('F06','Franciszkańska 6',2,8.2,2.5,'cba488','cornice',(518.8,28.2),(530.2,28.1),-23.9,fr)
band('F06w','',2,7.8,2.7,'c79379','yard',(541.7,15.2),(557.,12.3),9.8,fr)
band('F08','Franciszkańska 8',2,7.9,2.35,'e1c4ad','modern',(492.1,40.5),(513.,34.1),8.4,fr)
band('F08w','',2,7.4,2.9,'c29c84','yard',(458.1,53.8),(504.4,47.4),8.9,fr)
band('PR1','',2,7.6,2.45,'dabe9e','yard',(431.8,98.5),(431.4,120.8),9.9,fr)
band('PR2','',1,3.2,1.9,'c8b7b0','yard',(419.9,98.6),(419.6,119.),6.2,fr)
band('PR3','',2,7.9,2.9,'dad4bf','stone',(432.4,125.3),(436.2,140.9),-19.8,fr)
band('PR4','',1,3.2,1.6,'bbada0','yard',(460.7,107.8),(486.4,105.6),10.6,fr)
band('PR5','',2,7.4,2.1,'d7bc99','yard',(466.1,121.),(489.3,118.1),13.9,fr)
# The aerial L10 outline contained nos. 10 and 12. The six-bay front
# extends further east than the preliminary split. This is still a visual
# estimate, shared exactly by both parcels, not a cadastral measurement.
for r in lots:
    if r[0]=='twL12':r[1][1:3]=[[515.46,-174.66],[521.12,-158.26]]
    if r[0]=='twL14':r[1][3:5]=[[521.12,-158.26],[515.46,-174.66]]
# Keep uncertain street numbers out of the verified address field.
confirmed={'twSZ50','twL14','twL02','twL06','twL10','twL11','twL03','twF07','twF08','twB19','twB24'}
for row in lots:
    if row[0] not in confirmed:row[7]=''
    if row[0]=='twF06':
        row[1]=[[531,27],[542,26],[542,15],[531,17]]
    if row[0]=='twPR1':row[1]=[[431.8,98.5],[431.4,120.8],[419.9,120.8],[420,116.8],[430.2,115.5],[429.,99.2]]
    if row[0]=='twPR2':row[1]=[[419.9,98.6],[419.5,104],[412.8,104.1],[412.8,99.1]]
    if row[0]=='twPR3':row[1]=[[432.4,125.3],[435.,140.9],[413.8,143.6],[412.5,127.6]]
ways=json.loads((assets/'ways.json').read_bytes())
lots.extend(json.loads((root/'qa/vehicles/south_parcels.json').read_bytes()))
lots.extend(json.loads((root/'qa/vehicles/east_lots.json').read_bytes()))
lots.extend(json.loads((root/'qa/vehicles/gold_lots.json').read_bytes()))
# Foreshortened Kupiecka and Waryńskiego wings. Local least-squares control
# from F129, address cross-check F130. Storeys still need street photographs.
ku='https://mapa.targeo.pl/kupiecka-4--ul/tarnow-33-100/ulica'
lot('KU1','Kupiecka 1',3,10.43,3.41,'e5d7b4','stone',[[359.46,-230.82],[360.4,-242],[372,-240.4],[370.48,-227.9]],ku)
lot('KU3','Kupiecka 3',3,10.83,3.24,'d9c3aa','cornice',[[360.4,-242],[363.5,-258.2],[375,-256.6],[372,-240.4]],ku)
lot('KU5','Kupiecka 5 / Waryńskiego 7',3,11.31,3.94,'dfc590','stone',[[363.5,-258.2],[365.3,-274.3],[390.2,-273.8],[391.8,-258.9],[381.1,-258.3],[380.1,-265.5],[375.1,-265.8],[375,-256.6]],ku)
lot('WR4','Ludwika Waryńskiego 4',3,10.94,3.54,'e4ceb7','stone',[[330.918,-287.776],[318.933,-288.28],[319.565,-295.8],[325.79,-295.265],[326.036,-301.931],[325.662,-301.976],[326.504,-312.081],[331.645,-311.384]],'https://www.openstreetmap.org/way/213811954')
lot('WR6','Ludwika Waryńskiego 6',3,11.94,3.84,'d8ccad','cornice',[[330.918,-287.776],[354.546,-286.691],[355.391,-298.563],[355.414,-298.798],[349.662,-299.034],[349.728,-300.57],[338.246,-301.021],[338.196,-299.685],[335.141,-299.804],[334.088,-300.321],[334.21,-302.225],[335.171,-302.173],[335.564,-308.431],[336.963,-308.335],[337.121,-311.04],[331.645,-311.384]],'https://www.openstreetmap.org/way/213811576')
lot('WR8','Ludwika Waryńskiego 8',3,10.79,3.58,'d1ac92','cornice',[[355,-288.2],[387.6,-287.6],[386.9,-297.9],[355.391,-298.563]],ku)
lot('WR10','Ludwika Waryńskiego 10',3,10.68,3.35,'e5c8ae','stone',[[405.7,-286.89],[455.5,-285.42],[455.9,-296.7],[405.8,-296.1]],ku)
lot('WR9','Ludwika Waryńskiego 9',4,13.43,4.23,'dbceba','cornice',[[405.2,-274.2],[417.8,-273.8],[419.4,-244],[448.5,-245.1],[448.9,-274.6],[462.6,-275.4],[461.6,-229.7],[406.8,-228.7]],ku)
f=out/'building_inventory.csv'
existing={r['id']:r for r in csv.DictReader(f.open(encoding='utf-8-sig'))}
rows=[r for r in csv.DictReader(f.open(encoding='utf-8-sig')) if not r['id'].startswith('tw')]
parcels=[r for r in json.loads((assets/'parcels.json').read_bytes()) if not r[0].startswith('tw')]
def check(p,q):
    u,v=q[0]-p[0],q[1]-p[1]
    d=math.hypot(u,v)
    for i in range(math.ceil(d)+1):
        a=i/math.ceil(d)
        yield p[0]+u*a,p[1]+v*a
def distance(p,a,b):
    u,v=b[0]-a[0],b[1]-a[1]
    f=min(1.,max(0.,((p[0]-a[0])*u+(p[1]-a[1])*v)/max(.001,u*u+v*v)))
    return math.dist(p,(a[0]+f*u,a[1]+f*v))
def edges(p):return list(zip(p,p[1:]+p[:1]))
def inside(x,y,p):return sum((b>y)!=(d>y) and x<(c-a)*(y-b)/(d-b)+a for (a,b),(c,d) in edges(p))%2
for key,p,y,h,top,l,tag,name,_,paint,style,source in lots:
    xs,zs=zip(*p)
    nodes=[q for a,b in edges(p) for q in check(a,b)]
    for way,(_,kind,route,surf) in ways.items():
        if not (way.startswith('P') or way=='584701942'):continue
        gap=min(distance(q,a,b) for a,b in zip(route,route[1:]) for q in nodes)
        if gap<(1.7 if kind=='footway' else 4.1):print('STREET',key,way,round(gap,2))
    for other,r,_,_ in parcels:
        if max(x for x,z in r)<min(xs) or min(x for x,z in r)>max(xs):continue
        overlap=max((min(distance(q,a,b) for a,b in edges(r)) for q in nodes if inside(*q,r)),default=0)
        if overlap>.22:print('OVERLAP',key,other,round(overlap,2))
    scene='OldTownEast/Lot_'+key
    parcels.append([key,p,scene,round(top,2)])
    a,b=p[:2]
    rec=dict.fromkeys(rows[0].keys(),'')
    rec.update(id=key,address=name,x_east=round(sum(xs)/len(xs),2),z_south=round(sum(zs)/len(zs),2),footprint_xz=json.dumps(p),orientation_deg=round(math.degrees(math.atan2(b[1]-a[1],b[0]-a[0])),1),floors=l,height_m=round(top,2),roof='estimated',facade=style,source='Aerial/plan estimate',reference=source,scene_node=scene,implementation='PARTIAL',validation='NOT VERIFIED',issues='Verify roof grouping, floors, facade and address against street photos')
    rec['physical_id']=existing.get(key,{}).get('physical_id') or key
    if key in existing and json.loads(existing[key]['footprint_xz'])==p:
        rec=existing[key]
    rows.append(rec)
with f.open('w',encoding='utf-8-sig',newline='') as fp:
    w=csv.DictWriter(fp,fieldnames=rows[0].keys());w.writeheader();w.writerows(rows)
for filename,d in [('parcels',parcels),('eastern',lots)]:
    (assets/(filename+'.json')).write_text(json.dumps(d,ensure_ascii=False,separators=(',',':')),encoding='utf8')
print(len(rows),len(lots))
