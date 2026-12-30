"""C31/C35 original exports, bounded to the archived survey receipts."""
from base64 import b64encode
from html.parser import HTMLParser
import json
from buildings import digest,game,qa,verify


def build():
    docs=game/"docs/v660"
    tag="W660C35"
    receipts={t:json.loads((docs/f"evidence-yard{t}.json").read_bytes()) for t in ("W660C31",tag)}
    now=receipts[tag]
    target=qa/tag
    verify(now["archive"]==digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),"archive")
    edges=json.loads((docs/f"edges-{tag}.json").read_bytes())
    report=now["approach"]["tertil"]
    ground=report["rynek5"]["ground"]
    gallery=report["leliwita"]
    verify(edges["pck"]==now["pck"] and edges["total"]==57 and ground["count"]==340
           and gallery["tower"]["casts"]==320 and not now["approach"]["driving"]["failures"],"revision")
    def photo(t,key,label):
        name=key+".jpg"
        file=qa/("yard"+t)/"views"/name
        verify(digest(file)==receipts[t]["captures"][name],name)
        uri=b64encode(file.read_bytes()).decode()
        return f'<figure><button aria-label="Powiększ widok"><img loading="lazy" src="data:image/jpeg;base64,{uri}" alt="{label}"></button><figcaption><b>{t}</b> {label}</figcaption></figure>'
    def pair(key,before,after):
        return '<div class="grid">'+photo("W660C31",key,before)+photo(tag,key,after)+'</div>'
    html="""<!doctype html><html lang="pl"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk 3D | Rynek 5 i Wałowa</title>
<style>
body{background:#101820;color:#f8f3e7;margin:4vw auto;max-width:1180px;padding:0 5%;font:18px/1.53 system-ui}
header,section,footer{padding:1.55em 0;border-bottom:1px solid #46515b}
h1,h2{font-weight:550;letter-spacing:-.04em;line-height:1.1;margin:.35em 0}
h1{font-size:clamp(38px,6vw,74px)}h2{font-size:clamp(27px,4vw,39px)}
b,small{color:#f4bc80;letter-spacing:.07em;margin-right:.6em}
p{max-width:78ch;margin:.8em 0 1.4em}figure{margin:0}figcaption,footer{font-size:15px;color:#c4cfd8}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:22px}
button,img{width:100%;display:block;cursor:zoom-in;border:0;padding:0;background:#101820}figcaption{padding:10px 0}
dialog{max-width:96vw;padding:0;border:0;background:#101820}dialog img{max-height:92vh;object-fit:contain;cursor:zoom-out}
dialog::backdrop{background:#050a10ed}code{overflow-wrap:anywhere}
@media(max-width:720px){.grid{grid-template-columns:1fr}body{font-size:16px}}
</style><header><small>TARNÓW WALK 3D / 6.6.0-dev / W660C35</small>
<h1>Rynek 5 i Wałowa</h1>
<p>Porównanie z wersją W660C31. Kliknij ujęcie z gry, aby otworzyć je w pełnej rozdzielczości. W przypadku kiosków i zaplecza zmieniło się też ustawienie kamery.</p></header>"""
    html+=f"""<section><small>01 / RYNEK 5</small><h2>Podwórze centrum kultury</h2>
<p>U dołu kadru widać, gdzie brakowało nawierzchni. Po połączeniu kostki z podwórzem wszystkie {ground['count']} punkty kontrolne mają podparcie. W {ground['infill_count']} punktach na naprawionym fragmencie różnica między powierzchnią a kolizją wynosi 3 mm.</p>
{pair("DD20-control","Ubytki pod oknami i przy narożniku.","Ciągła nawierzchnia przy ścianach.")}</section>
<section><small>02 / WAŁOWA 25</small><h2>Multimedialne Centrum Artystyczne</h2>
<p>Boczne przeszklenie podąża za skosem ściany. Dwa wcześniejsze prostokąty zastąpił obrys o dziewięciu bokach. Sprawdzono {gallery['casts']} punktów na ścianach i {gallery['roof_points']} na dachu. Przy Wałowej 23 pozostaje różnica względem mapy.</p>
{pair("D647-right","Poprzednie przeszklenie boczne.","Słupki dopasowane do skosu elewacji.")}
<div class="grid">{photo(tag,"osm-913610792-front","Widok od placu.")}{photo(tag,"osm-910126414-detail","Kamienny cokół i ceglana część Baszty.")}</div>
<p>W 320 przekrojach głównej bryły Baszty największa różnica między ścianą a kolizją wynosi 1,1 mm. Pomiar pomija pojedyncze wystające kamienie. Cztery odcinki obrysu OSM wymagają dalszej oceny.</p></section>
<section><small>03 / KRAKOWSKA</small><h2>Dwa kioski i zaplecze przy Bema</h2>
{pair("osm-942539756-control","Wcześniejsza bryła kiosku.","Dwa osobne obrysy i pełne dachy.")}
{pair("osm-1034601500-control","Wewnętrzny narożnik podwórza.","Dobudówka na styku sąsiednich ścian.")}
<p>Nie znaleziono zdjęcia potwierdzającego wygląd dobudówki. Jej wysokość, materiały i wejście są przybliżone. Próg dla tego zaplecza to 70 punktów w każdej z dwóch ocen. Odbiór pozostaje otwarty.</p></section>
<footer>Wersja robocza. Z 8359 odcinków 57 pozostaje bez bezpośredniego potwierdzenia. Ocena wizualna jest oddzielna od pomiarów technicznych.<p>SHA-256 pliku PCK<br><code>{now['pck']}</code></p></footer>
<dialog aria-label="Powiększone ujęcie"><button aria-label="Zamknij"><img alt=""></button></dialog>
<script>
const box=document.querySelector('dialog'), full=box.querySelector('img');
for (const pic of document.querySelectorAll('figure img')) pic.parentNode.onclick=()=>{{
 full.src=pic.src;full.alt=pic.alt;box.showModal();
}};
box.onclick=()=>box.close();
</script></html>"""
    HTMLParser().feed(html)
    verify(html.count("data:image/jpeg;base64,")==10,"views")
    path=target/f"TarnowWalk-{tag}-Podworza.html"
    with path.open("x",encoding="utf-8") as file:file.write(html)
    print(path.name,digest(path))


if __name__=="__main__":build()
