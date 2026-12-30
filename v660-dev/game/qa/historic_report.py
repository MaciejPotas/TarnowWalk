"""One portable HTML atlas, with one copy per original frame and no photo downloads."""
import base64
import hashlib
import json
import re
from collections import defaultdict

CAMERA_FIELDS = ('camera','angles','fov','lighting','size','renderer','profile','quality')
EXTRA = {'historic-walowa':['D648','DBAB','D64B','D64A'], 'historic-east':['DABA','DABB'],
         'historic-burek':['E424','E3B3','E3B4','E2B5'], 'historic-rynek':['D7D1']}

EXTRA['historic-toward37']=['DAC3','DAC4','DC5F','DB72','D7A6','DB73','DABB']
EXTRA['historic-DB74-west-lower']=['DB74']
EXTRA['historic-DB74-west-upper']=['DB74']
EXTRA['historic-walowa-exit']=['twL02','E094']
EXTRA['historic-lwowska']=['DABA','DB73','DB74']
EXTRA['historic-square-west']=['DB74','DD16','E093']
EXTRA['historic-square-east']=['DB74','DD15','E090']
EXTRA['historic-square-overview']=['DB74','DD16','E090','E091','E093']
EXTRA['historic-square-wall']=['DB74','E090','E091','DD16']
EXTRA['historic-walowa-turn']=['DD15','E093','twL02']
EXTRA['historic-east']+=['DB72','D7A6','DB73']
EXTRA['historic-burek-aisle'] = EXTRA['historic-burek']

EXTRA['historic-twL02-junction-east']=['twL02','BP4']
for angle in ('front', 'corner', 'plan'):
    EXTRA['historic-BP4-'+angle]=['BP4','E093','twL02']

for angle in ('west','east','bima','walk','roof','upper'):
    EXTRA['historic-Waska-'+angle]=['E7C8','DB72','D7A6','DB73','DB74']
for angle in ('west','roof','door','walk','lamps'):
    EXTRA['historic-BP4-'+angle]=['BP4']
for angle in ('garden','leaf','bench','gate','gable','street'):
    EXTRA['historic-E092-'+angle]=['E092','BP4']

for angle in ('sign','street','north','portal'):
    EXTRA['historic-DD16-'+angle]=['DD16','E091']
for angle in ('arch','return'):
    EXTRA['historic-E091-'+angle]=['E091','DD16']
EXTRA['historic-DD16-join']=['DD16','E092']
EXTRA['historic-DD16-roof']=['DD16','E092']
EXTRA['historic-DCF6-drain']=['DCF6','DCF3']
EXTRA['historic-DCF6-walk']=['DCF6','DCF3','E091']
EXTRA['historic-E090-link']=['E090','E091']
EXTRA['historic-E091-front']=['E091','E090']
EXTRA['views/E091-right']=['E091','E090']
for angle in ('path','alley'):
    EXTRA['historic-E090-'+angle]=['E090','E08F']
EXTRA['historic-E094-rear']=['E094','E6DF']
EXTRA['historic-E6DF-return']=['E6DF','E094']
EXTRA['historic-DCF5-party']=['DCF5','DCF4']
EXTRA['historic-DCF4-shutters']=['DCF4','DCF5']
EXTRA['historic-DC94-east']=['DC94','E094']
EXTRA['historic-E094-angle']=['E094','BP4']
EXTRA['historic-E08D-terrace']=['E08D','E7C8']
EXTRA['historic-DCF7-east']=['DCF7','DCF6']
EXTRA['historic-DCF7-arch']=['DCF7','DCF3']
EXTRA['historic-E08F-lane']=['E090','E08F']
# Matched pedestrian pairs at the two occluded historic camera positions.
EXTRA['historic-E092-side']=['E092','E091','DCF6']
EXTRA['historic-DCF3-east']=['DCF3','DCF6']
EXTRA['views/DD16-left']=['DD16','DCF6']

def cameras(root):
    if not root: return {}
    index = {}
    for line in (root/'view-0000.jsonl').read_text('utf-8-sig').splitlines():
        if not line: continue
        row = json.loads(line)
        key = row['id']
        if not re.fullmatch(r'(?:views/|historic-)[a-zA-Z0-9_-]+',key): continue
        if key in index: raise ValueError('duplicate render '+key)
        raw = (root/(key+'.jpg')).read_bytes()
        if not raw.startswith(b'\xff\xd8') or not raw.endswith(b'\xff\xd9') or len(raw)<10000:
            raise ValueError('invalid JPEG '+key)
        index[key] = (raw,[row.get(k) if k=='lighting' else row[k] for k in CAMERA_FIELDS])
    return index

def media(before,after,registry):
    a,b = cameras(before),cameras(after)
    images,targets,hashes,checks = {},defaultdict(list),{},{}
    for key in sorted(a.keys()|b.keys(),key=lambda k:(k!='historic-toward37',not k.endswith('-front'),k)):
        if key in a and key in b:
            checks[key] = [k for k,x,y in zip(CAMERA_FIELDS,a[key][1],b[key][1]) if x!=y or x is None]
            if a[key][0]==b[key][0]: checks[key].append('identical file')
        default = key.removeprefix('views/').removeprefix('historic-').rsplit('-',1)[0]
        owners = [x for x in EXTRA.get(key,[default]) if x in registry]
        if not owners: continue
        for pid in owners: targets[pid].append(key)
        images[key] = [base64.b64encode(v[key][0]).decode('ascii') if key in v else '' for v in (a,b)]
        hashes[key] = [hashlib.sha256(v[key][0]).hexdigest() if key in v else '' for v in (a,b)]
    return dict(images=images,targets=targets,hashes=hashes,checks=checks)

def render(data,path,before=None,after=None):
    value = dict(data,media=media(before,after,data['registry']))
    if after and (after/'evidence.json').is_file():
        value['evidence']=json.loads((after/'evidence.json').read_bytes())
        value['rejected']={frame.stem:base64.b64encode(frame.read_bytes()).decode('ascii')
                           for frame in sorted((after/'rejected').glob('*.jpg'))}
    if after and (after/'Startup').is_dir():
        value['startup']={p.stem:base64.b64encode(p.read_bytes()).decode('ascii') for p in (after/'Startup').glob('*.jpg')}
    if after and (after/'summary.json').is_file():
        value['run']=json.loads((after/'summary.json').read_bytes())
    js = json.dumps(value,ensure_ascii=False,separators=(',',':')).replace('<','\\u003c')
    path.write_text(PAGE.replace('/*DATA*/',js),encoding='utf-8')
    print(path, len(value['media']['images']), 'camera positions')

PAGE = r"""<!doctype html>
<html lang="pl"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk 3D | Atlas rekonstrukcji</title>
<style>
*{box-sizing:border-box}body{margin:0;color:#163649;background:#edf2f2;font:15px/1.48 system-ui,sans-serif}
header{background:#102e41;color:#f7fdff;padding:22px max(3vw,16px)}header small{color:#bedbdf}h1{font:normal clamp(27px,4vw,47px) Georgia,serif;margin:3px 0}
h2{font:normal 27px Georgia,serif;margin:5px 0}h3{margin:16px 0 6px;font-size:15px}p{margin:7px 0}main{max-width:1750px;margin:auto;padding:16px 3vw}
.row{display:flex;align-items:center;gap:8px;flex-wrap:wrap}.wide{justify-content:space-between}
input,select,button{padding:9px 10px;max-width:100%;border:1px solid #c5d3d8;border-radius:6px;color:inherit;font:inherit;background:white}
button{cursor:pointer}button:focus-visible,button:hover,button.on{color:white;background:#155366}
#stats{display:grid;grid-template-columns:repeat(auto-fit,minmax(120px,1fr));gap:1px;background:#d4e0e4;margin-bottom:12px}
#stats>div{background:white;padding:10px 12px;font-size:13px}b{font-weight:650}#stats b{font-size:23px;display:block}
.grid{display:grid;grid-template-columns:minmax(0,1.48fr) minmax(330px,1fr);gap:14px;align-items:start}
.panel{padding:16px;border:1px solid #dae4e7;background:white;border-radius:10px;min-width:0}#detail{overflow-wrap:anywhere}
#map{width:100%;background:#eef2f1;display:block;touch-action:none;cursor:grab;margin:10px 0}
#map polygon[data-id]{stroke:#fff;stroke-width:.4;cursor:pointer}#map polygon[data-id]:hover,#map .selected{stroke:#0b3145!important;stroke-width:1.55!important}
#map text{font:600 6.8px system-ui;paint-order:stroke;stroke-width:1.35px;stroke:#fff;fill:#123645;pointer-events:none}
#results{max-height:200px;overflow:auto;align-content:start;margin-top:8px}#results button{padding:5px 9px;font-size:13px}
#filters{margin:15px 0}#filters input[type=number]{width:118px}
.tag{display:inline-block;font-size:12px;padding:3px 7px;border-radius:5px;background:#e6edef}a{color:#106477}
.dot{width:10px;height:10px;display:inline-block;border-radius:3px;margin:0 3px}
small,.muted{color:#536e7c;font-size:13px}summary{cursor:pointer}details{margin-top:11px}
#pair{aspect-ratio:16/9;position:relative;background:#173447;margin:9px 0;border-radius:7px;overflow:hidden}
#pair img{width:100%;height:100%;object-fit:contain;position:absolute;inset:0}#slider{padding:0;width:100%;cursor:ew-resize;accent-color:#147981}
#pair span{position:absolute;bottom:5px;padding:2px 6px;color:white;background:#122d3bd9;font-size:12px;border-radius:3px}
#pair:fullscreen{display:flex;align-items:center;background:#142533}#pair:fullscreen #slider{position:absolute;bottom:5%;left:10%;width:80%;display:block}
#pair:fullscreen img{object-fit:contain}
#notes{margin:14px 0}ul{padding-left:20px;margin:6px 0}
@media(max-width:900px){.grid{grid-template-columns:1fr}.panel{padding:10px}main{padding:12px}}
</style>
<header><div class="row wide"><div><small>TARNÓW WALK 3D &nbsp; / &nbsp; WAŁOWA OD RYBNEJ W STRONĘ LWOWSKIEJ</small><h1>Atlas rekonstrukcji</h1></div><div id="version"></div></div></header>
<main><article hidden class="panel" style="border-left:6px solid #c47b36;margin-bottom:12px" id="evidence"></article><div id="stats"></div>
<details id="launch" hidden class="panel" style="margin:14px 0"><summary style="cursor:pointer;font-weight:bold">Ładowanie, menu i wyniki testów</summary><div id="timing"></div><div id="launchButtons" class="row"></div><img id="launchFrame" style="display:block;width:100%;margin-top:12px" alt="Zrzut gry z testu uruchomienia"></details><div id="filters" class="row">
<input id="search" placeholder="Ulica lub ID" aria-label="Ulica lub ID">
<select id="sector" aria-label="Sektor"><option value="">Wszystkie sektory</option></select>
<select id="status" aria-label="Status"><option value="">Wszystkie stany</option></select>
<input type="number" id="score" min="0" max="100" placeholder="Ocena do" aria-label="Ocena do">
<input type="number" id="iterations" min="0" placeholder="Min. prób" aria-label="Min. iteracji">
<label><input type="checkbox" id="renders"> Z kadrami</label>
<button id="reset">Wyczyść</button></div>
<div class="grid"><section class="panel">
<div class="row wide"><h2>Plan miasta</h2><div class="row"><button id="all">Cały plan</button><button id="route">Wałowa</button><button id="market">Burek</button><button id="plus">+</button><button id="minus">-</button></div></div>
<div class="row" id="legend"></div>
<svg id="map" viewBox="-45 -308 545 532" role="group" aria-label="Interaktywna mapa budynków"></svg>
<div class="row wide"><small>Przesuń mapę lub użyj kółka. Kliknij obrys, aby otworzyć kartę.</small>
<label><input type="checkbox" id="labels"> ID</label></div>
<div id="caption"></div>
<h3 id="count"></h3><div id="results" class="row"></div>
</section>
<section class="panel" id="detail"></section></div>
<div class="panel" id="notes"></div>
</main><script>
const data=/*DATA*/;
const $=id=>document.getElementById(id),R=data.registry,M=data.map,V=data.media,all=Object.values(R),
 active=all.filter(x=>x.kind==='model'),passed=active.filter(x=>x.status==='PASS'),rated=active.filter(x=>x.score!==null)
const escapeText=x=>String(x??'').replace(/[<>&"']/g,t=>({'<':'&lt;','>':'&gt;','&':'&amp;','"':'&quot;',"'":'&#39;'}[t]))
const esc=escapeText,codes={PASS:'Odebrano',FAIL:'Do poprawy',PENDING_REFERENCE:'Brak referencji',PENDING_TECHNICAL:'Testy',PENDING_VISUAL:'Oczekuje na render',PENDING_REVIEW:'Oczekuje na ocenę',IN_PROGRESS:'Trwa praca',ARCHIVE:'Dawny obrys'}
const palette=['#279563','#efbe49','#d04b4d','#4686c4','#a6b5bc']
const mark=x=>x.kind==='candidate'?2:x.status==='PASS'?0:x.status==='FAIL'?(x.open.includes('Błędna bryła')||x.id==='DBAB')?2:1:x.status==='ARCHIVE'||x.status==='PENDING_REFERENCE'?4:3
const pc=(passed.length*100/active.length).toLocaleString('pl',{maximumFractionDigits:2})
if(data.evidence){
 const banner=$('evidence')
 banner.hidden=false
 const label=document.createElement('b')
 label.textContent=data.evidence.label
 banner.append(label)
 const note=document.createElement('p')
 note.textContent=data.evidence.note
 banner.append(note)
 if(Object.keys(data.rejected).length){
  const fold=document.createElement('details'),caption=document.createElement('summary')
  caption.textContent=data.evidence.rejected
  caption.style.cursor='pointer'
  fold.append(caption)
  for(const [name,bytes] of Object.entries(data.rejected)){
   const img=document.createElement('img')
   img.src='data:image/jpeg;base64,'+bytes
   img.alt=name
   img.loading='lazy'
   img.style.cssText='max-width:100%;display:block;margin:10px auto'
   fold.append(img)
  }
  banner.append(fold)
 }
}
$('version').innerHTML=esc(data.version)+'<br><small>main &nbsp; '+esc(data.commit.slice(0,12))+'</small>'
$('stats').innerHTML=[[active.length,'Modele w zakresie'],[passed.length+' • '+pc+'%','Odebrane'],[active.filter(x=>x.status==='FAIL').length,'Do poprawy'],[active.filter(x=>x.status==='PENDING_REFERENCE').length,'Brak referencji'],[active.filter(x=>x.status==='PENDING_VISUAL').length,'Kolejka renderów'],[active.filter(x=>!V.targets[x.id]).length,'Bez kadrów w raporcie'],[rated.length?(rated.reduce((a,x)=>a+x.score,0)/rated.length).toFixed(1):'brak','Średnia • '+rated.length+' ocen']].map(([n,k])=>'<div><b>'+n+'</b>'+k+'</div>').join('')
for(const [id,options] of [['sector',M.areas],['status',codes]]) for(const [k,v] of Object.entries(options)) $(id).add(new Option((id==='sector'?k+' · ':'')+v,k))
$('legend').innerHTML=['Odebrano','Poprawki','Brak lub błąd','W toku','Do sprawdzenia'].map((v,i)=>'<small><i class="dot" style="background:'+palette[i]+'"></i>'+v+'</small>').join('')
const order=[...data.queue,...all.filter(x=>!data.queue.includes(x.id)).map(x=>x.id)]
if(data.startup){
 const names={'loading':'Ładowanie','menu-before':'Menu','menu-after':'Menu po chwili','mode-0':'Spacer','mode-1':'Samochód','mode-2':'Deskorolka','preview-04':'Rynek','preview-08':'Burek','preview-19':'Bima'}
 $('launch').hidden=false
 for(const [k,v] of Object.entries(names)){
   if(!data.startup[k])continue
   const b=document.createElement('button')
   b.textContent=v
   b.onclick=()=>{$('launchFrame').src='data:image/jpeg;base64,'+data.startup[k];$('launchFrame').alt=v}
   $('launchButtons').append(b)
 }
 $('launchButtons').firstElementChild?.click()
 if(data.run)for(const text of data.run.notes){const p=document.createElement('p');p.textContent=text;$('timing').append(p)}
}
let selected=(V.targets['D7A6']?'D7A6':data.next)||order[0],mode='all',shown=[],view=[-45,-308,545,532]
const points=p=>p.map(a=>a.join(',')).join(' ')
function zoomBox(v){view=v;$('map').setAttribute('viewBox',view.join(' '))}
function zoom(r,f=.5,g=.5){if(view[2]*r<20||view[2]*r>950)return;zoomBox([view[0]+view[2]*(1-r)*f,view[1]+view[3]*(1-r)*g,view[2]*r,view[3]*r])}
function paint(){
 const visible=new Set(shown.map(x=>x.id)),key=x=>visible.has(x.id)
 let html='<defs><marker id="arrow" markerWidth="4" markerHeight="4" refX="3" refY="2" orient="auto"><path fill="#b53f1d" d="M0 0 L4 2 L0 4 Z"/></marker></defs>'
 html+='<polygon points="'+points(M.bounds.corners)+'" fill="#faf8ef" stroke="#626e7e" stroke-width=".6" stroke-dasharray="3,2"/>'
 html+=M.roads.map(([s,t,q])=>'<polyline points="'+points(q)+'" fill="none" stroke="#cdd8dd" stroke-width="'+(t==='pedestrian'?3:1.3)+'"/>').join('')
 html+='<polygon points="'+points(M.osm.market)+'" fill="#b7e2db" stroke="#168882" stroke-width=".6"/>'
 for(const x of all)html+='<polygon data-id="'+esc(x.id)+'" class="'+(x.id===selected?'selected':'')+'" points="'+points(x.poly)+'" fill="'+palette[mark(x)]+'" opacity="'+(!key(x)?.12:x.kind==='archive'?.35:1)+'" style="pointer-events:'+(key(x)?'auto':'none')+'"><title>'+esc(x.id+' • '+x.address)+'</title></polygon>'
 for(const [i,j] of [[0,9],[9,15],[15,21],[21,M.walk.length-1]])html+='<polyline points="'+points(M.walk.slice(i,j+1))+'" fill="none" stroke="#b53f1d" stroke-width="1.25" marker-end="url(#arrow)"/>'
 for(const [x,z,title] of [[208,-207,'Basteja'],[219,-246,'01'],[245,-247,'02'],[315,-235,'03'],[377,-207,'04'],[418,-121,'Szeroka'],[236,-97,'Rynek'],[153,-123,'Katedra'],[316,-184,'Bima'],[157,122,'Burek'],[218,26,'Schody'],[35,-31,'Sobieskiego']])html+='<text x="'+x+'" y="'+z+'">'+title+'</text>'
 html+='<circle cx="213.57" cy="-234.47" r="2" fill="#b53f1d"/><path d="M-20 174h50" stroke="#183444" stroke-width="2"/><text x="-20" y="170">50 m</text>'
 for(const x of shown)if($('labels').checked||x.id===selected&&view[2]<250)html+='<text text-anchor="middle" x="'+x.pos[0]+'" y="'+x.pos[1]+'" style="font-size:3.7px">'+esc(x.id)+'</text>'
 $('map').innerHTML=html
}
function details(){
 const x=R[selected],p=$('detail')
 if(!x){p.innerHTML='<h2>Brak wyników</h2><p>Zmień zakres filtrów.</p>';return}
 const frames=V.targets[x.id]||[],history=x.reviews
 p.innerHTML='<div class="row wide"><b>'+esc(x.id)+' · '+x.area+' / '+M.areas[x.area]+'</b><span class="tag">'+codes[x.status]+'</span></div><h2>'+esc(x.address||'Obrys bez adresu')+'</h2>'+
 '<p>Klasa '+x.tier+' &nbsp; • &nbsp; Próg '+M.limits[x.tier]+' &nbsp; • &nbsp; Iteracje '+x.iterations+' &nbsp; • &nbsp; Ocena <b>'+(x.score??'brak')+'</b></p>'+
 (frames.length?'<div class="row"><select id="frame" aria-label="Kadr"></select><button id="full">Powiększ</button></div><div id="pair"></div><div id="slide"></div><small id="hint"></small>':'<p class="muted">Brak kadrów w tym zestawie.</p>')+
 '<p>'+esc(x.details)+'</p>'+
 (x.route?'<p class="tag">Wałowa • '+x.route[0]+' m • '+(x.route[1]==='L'?'lewa':'prawa')+' strona</p>':'')+
 '<h3>Odbiór niezależny</h3>'+(history.length?[...history].reverse().map(h=>'<p><b>'+esc(h.revision)+' · '+esc(h.decision)+' · '+(h.score??'brak oceny')+'</b><br>'+esc(h.note)+'</p>').join(''):'Brak oceny.')+
 '<h3>Wykonane poprawki</h3>'+(x.fixes.map(f=>'<p>'+esc(f)+'</p>').join('')||'Brak odnotowanych iteracji.')+
 (x.strategy?'<p>Zmień metodę rekonstrukcji.</p>':'')+
 (x.warnings.length?'<h3>Do sprawdzenia</h3>'+x.warnings.map(w=>'<p>'+esc(w)+'</p>').join(''):'')+
 '<h3>Źródła i dane</h3>'+x.refs.map((url,i)=>/^https?:\/\//.test(url)?'<a href="'+esc(url)+'" target="_blank" rel="noopener noreferrer">'+(i+1)+'. '+esc(url.split('/')[2])+'</a> ':'').join('')+
 '<p><small>X/Z '+x.pos.join(' / ')+' m • Wysokość '+(x.height??'?')+' m • Kondygnacje '+(x.floors??'?')+'</small></p><details><summary>Identyfikacja i poprzednie uwagi</summary><p>'+esc(x.source)+' • '+esc(x.ids.join(', '))+'</p><p>'+esc(x.node)+'</p><p>'+esc((x.addresses||[]).join(' • '))+'</p><p>'+esc(x.legacy)+'</p></details>'
 if(!frames.length)return
 for(const name of frames)$('frame').add(new Option(name.replace('views/','').replace('historic-',''),name))
 function frame(){
  const k=$('frame').value,[a,b]=V.images[k]
  if(data.evidence)$('frame').title=data.evidence.label
  $('pair').innerHTML=(a?'<img alt="Przed" src="data:image/jpeg;base64,'+a+'"><span style="left:5px">Przed</span>':'')+(b?'<img alt="Po" id="after" src="data:image/jpeg;base64,'+b+'"><span style="right:5px">Po</span>':'')
  $('slide').innerHTML=''
  if(a&&b){
   $('slide').innerHTML='<input id="slider" type="range" min="0" max="100" value="50" aria-label="Granica porównania">'
   $('slider').oninput=()=>$('after').style.clipPath='inset(0 0 0 '+$('slider').value+'%)'
   $('slider').oninput()
  }
  $('hint').textContent=a&&b?(V.checks[k].length?'Kadry poglądowe. Różne parametry - '+V.checks[k].join(', '):'Ta sama kamera. Przesuń suwak, aby porównać ujęcia.'):a?'Tylko ujęcie bazowe.':'Brak kadru bazowego.'
 }
 $('frame').onchange=frame
 $('full').onclick=()=>$('pair').requestFullscreen()
 frame()
}
document.addEventListener('fullscreenchange',()=>{if($('slider'))$(document.fullscreenElement?'pair':'slide').appendChild($('slider'))})
function update(){
 const term=$('search').value.toLowerCase(),s=$('sector').value,t=$('status').value,max=$('score').value,min=$('iterations').value
 shown=order.map(k=>R[k]).filter(x=>(!term||[x.id,x.address,...(x.addresses||[])].join(' ').toLowerCase().includes(term))&&(!s||x.area===s)&&(!t||x.status===t)&&(!max||x.score!==null&&x.score<=Number(max))&&x.iterations>=Number(min)&&(!$('renders').checked||V.targets[x.id])&&(mode!=='route'||x.route)&&(mode!=='market'||x.area==='G'))
 if(mode==='route')shown.sort((a,b)=>a.route[0]-b.route[0])
 if(!shown.some(x=>x.id===selected))selected=shown[0]?.id
 $('results').innerHTML=shown.map(x=>'<button data-id="'+esc(x.id)+'" class="'+(selected===x.id?'on':'')+'">'+esc((x.route&&mode==='route'?x.route.join(' ')+' · ':'')+(x.address||x.id))+'</button>').join('')
 $('count').textContent='Pozycji w widoku • '+shown.length
 $('caption').textContent=mode==='route'?'Czerwona linia wyznacza 265 m spaceru. Punkt przy Bastei, zakręt, Rybna i Kupiecka. Odległość od rozgałęzienia i strona drogi dotyczą środka obrysu.':'Obwiednia kadru jest przerywana. Turkus oznacza obszar hali Burku.'
 paint();details()
}
for(const id of ['map','results'])$(id).onclick=e=>{const k=e.target.closest('[data-id]')?.dataset.id;if(k){selected=k;update()}}
$('filters').oninput=update
$('labels').oninput=paint
for(const [id,v] of [['all',[-45,-308,545,532]],['market',[55,-30,230,224]],['route',[175,-318,295,280]]])$(id).onclick=()=>{mode=id;zoomBox(v);update()}
$('reset').onclick=()=>{for(const id of ['search','sector','status','score','iterations'])$(id).value='';$('renders').checked=false;$('all').click()}
$('plus').onclick=()=>zoom(.7);$('minus').onclick=()=>zoom(1.43)
let drag=null
$('map').onpointerdown=e=>{drag=[e.clientX,e.clientY,...view]}
$('map').onpointermove=e=>{if(!drag||!e.buttons)return;const [px,py,a,b,w,h]=drag,k=$('map').getScreenCTM().a;zoomBox([a+(px-e.clientX)/k,b+(py-e.clientY)/k,w,h])}
$('map').onpointerleave=$('map').onpointerup=()=>drag=null
$('map').onwheel=e=>{e.preventDefault();const p=new DOMPoint(e.clientX,e.clientY).matrixTransform($('map').getScreenCTM().inverse());zoom(e.deltaY>0?1.18:.85,(p.x-view[0])/view[2],(p.y-view[1])/view[3])}
$('notes').innerHTML='<b>Zakres i dokładność</b><p>'+active.length+' modeli po scaleniu aliasów. Osobno '+M.osm.unmatched.length+' możliwe braki i dawny obrys D647. Przybliżone dopasowanie na 10 punktach, błąd RMS '+M.bounds.rms_m.toFixed(2)+' m. Bufor 12 m oraz przedłużenie na Burek. Liczba modeli nie przesądza o liczbie rzeczywistych budynków.</p><p>Do porównania pozostaje '+Object.keys(M.osm.multiple).length+' obrysów OSM przecinających kilka modeli oraz '+Object.keys(M.osm.reverse).length+' modeli powiązanych z kilkoma obrysami. Wskaźnik odbioru odnosi się do aktywnych modeli. Średnia obejmuje tylko aktualne oceny liczbowe.</p><small>GUGiK • <a href="https://www.openstreetmap.org/copyright">© OpenStreetMap contributors</a> • Kod '+esc(data.commit)+' • Ostatni zapisany build '+esc(data.state.last_build)+'</small>'
update()
</script></html>"""
