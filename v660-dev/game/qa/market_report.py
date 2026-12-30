"""Standalone development report. Use unmodified captures from the tested export."""
from base64 import b64encode
import json
from buildings import digest, game, qa, verify


def build():
    tag="W660C31"
    docs=game/"docs/v660"
    current=json.loads((docs/f"evidence-yard{tag}.json").read_bytes())
    previous=json.loads((docs/"evidence-yardW660C29.json").read_bytes())
    edges=json.loads((docs/f"edges-{tag}.json").read_bytes())
    report=current["approach"]["tertil"]
    drive=current["approach"]["driving"]
    shop=report["rynek2"]
    first=previous["approach"]["tertil"]["rynek2"]["shop"]
    last=shop["shop"]
    verify(first["beyond_5cm"]==67 and last["beyond_5cm"]==0 and shop["extra"]["beyond_5cm"]==0,"profile")
    verify(report["junction"]["count"]==18 and report["rynek5"]["casts"]==304,"measurements")
    verify(edges["pck"]==current["pck"] and not drive["failures"] and len(current["smoke"])==17,"version")
    target=qa/tag
    verify(digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip")==current["archive"],"archive")

    def photo(key,caption):
        name=key+".jpg"
        path=qa/("yard"+tag)/"views"/name
        verify(digest(path)==current["captures"][name],key)
        encoded=b64encode(path.read_bytes()).decode()
        return f'<figure><button aria-label="Powiększ zdjęcie"><img src="data:image/jpeg;base64,{encoded}" alt="{caption}"></button><figcaption>{caption}</figcaption></figure>'

    def strip(series):
        bars=[]
        for i in range(70):
            peak=max(abs(r[-1]) for r in series["profile"][2*i:2*i+2])
            height=peak*480
            bars.append(f'<rect x="{10*i}" y="{110-height}" width="8" height="{height}" fill="{"#f4af77" if peak>.05 else "#6cd0b5"}"><title>{(i+1)*.2:.1f} m · {peak*100:.2f} cm</title></rect>')
        return '<svg viewBox="0 0 700 113" role="img" aria-label="Różnica położenia elewacji i kolizji w 70 miejscach"><path d="M0 86H700" stroke="#b3c0be" stroke-dasharray="4 4"/><path d="M0 111H700" stroke="#6cd0b5"/>'+''.join(bars)+'</svg>'

    html=f"""<!doctype html><html lang="pl"><meta charset="utf-8"><meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk 3D | Rynek | W660C31</title>
<style>
*{{box-sizing:border-box}}body{{margin:0 auto;background:#10181b;color:#f5f2e9;max-width:1180px;padding:4vw;font:17px/1.55 system-ui,sans-serif}}
small,b{{color:#82d8c1}}small{{font-weight:700;letter-spacing:.13em}}h1,h2{{line-height:1.12;letter-spacing:-.04em}}
h1{{font-size:clamp(39px,6vw,80px);margin:.35em 0}}h2{{font-size:clamp(27px,4vw,43px);margin:.3em 0}}
p{{max-width:78ch;margin:.8em 0 1.5em}}section{{margin-top:42px;padding-top:27px;border-top:1px solid #425356}}
.grid{{display:grid;grid-template-columns:1fr 1fr;gap:22px}}figure{{margin:0}}img,button,svg{{display:block;width:100%}}
button{{padding:0;background:transparent;color:inherit;cursor:zoom-in;border:0}}figcaption,footer{{font-size:14px;color:#b9c9c8;padding:8px 0}}
dialog{{border:0;background:#081113;color:white;width:min(99vw,1920px);padding:10px}}dialog::backdrop{{background:#010405ed}}
dialog img{{object-fit:contain;max-height:88vh;cursor:zoom-out}}dialog button{{cursor:pointer;padding:9px}}code{{overflow-wrap:anywhere}}
@media(max-width:750px){{.grid{{grid-template-columns:1fr}}body{{font-size:16px}}}}
</style>
<header><small>TARNÓW WALK 3D &nbsp; / &nbsp; 6.6.0-dev &nbsp; / &nbsp; W660C31</small>
<h1>Rynek od podwórza</h1>
<p>Ratusz i kamienice przy Rynku 2 i 5. Wszystkie ujęcia pochodzą z tej samej wersji gry dla Windows. Kliknij zdjęcie, żeby obejrzeć je w powiększeniu.</p>
{photo("D7D1-detail","Ratusz od północy. Po prawej stronie widać styk ceglanej wieży z elewacją.")}</header>
<section><small>01 &nbsp; / &nbsp; GEOMETRIA</small><h2>Dwie oficyny</h2>
<p>Na Rynku 2 usunięto płaską płytę nad niższym dachem. W 330 punktach sprawdzono spadek połaci, a w 890 kolejnych położenie gzymsu przy okapie. Na Rynku 5 przywrócono dwa narożniki. Wszystkie 304 dodatkowe pomiary ścian i ich kolizji mieszczą się w 5 mm względem obrysu.</p>
<div class="grid">{photo("DD51-control","Rynek 2. Niższa połać i uskok przy głównym dachu.")}{photo("DD20-control","Rynek 5. Narożniki od strony podwórza.")}</div></section>
<section><small>02 &nbsp; / &nbsp; KOLIZJE</small><h2>Jak blisko można podejść do witryny?</h2>
<p>W 70 miejscach porównano położenie widocznej elewacji z miejscem, w którym zatrzymuje się gracz. Każdy słupek pokazuje większą z różnic zmierzonych na wysokości 1,32 i 2,18 m. Linia przerywana oznacza 5 cm. Oba wykresy mają tę samą skalę.</p>
<div class="grid"><figure><b>C29 · 67 ze 140 prób powyżej 5 cm</b>{strip(first)}</figure>
<figure><b>C31 · 0 ze 140 prób powyżej 5 cm</b>{strip(last)}</figure></div>
<p>W dodatkowych 420 próbach sprawdzono sześć innych wysokości. Największa różnica wyniosła 2,25 cm. Najniższy zmierzony punkt pod markizą leży około 2,61 m nad lokalnym poziomem odniesienia.</p>
<div class="grid">{photo("DD51-detail","Rynek 2. Witryny piwiarni, lampy i drzwi.")}{photo("D889-control","Pasaż Tertila. Widok pod arkadą z poprawionym kadrem.")}</div></section>
<section><small>03 &nbsp; / &nbsp; WERYFIKACJA</small><h2>Co pozostaje otwarte</h2>
<p>Kontrola objęła {current["measured"]} wpisów inwentaryzacji. Pozostało {edges["total"]} odcinków w {edges["unresolved_buildings"]} wpisach bez bezpośredniego potwierdzenia. Przy ratuszu 18 pomiarów od strony placu potwierdziło ciągłość ściany. Położenie północnej elewacji i frontu Rynku 2 wciąż odbiega od obrysu CityGML.</p>
<p>W eksporcie sprawdzono 17 funkcji i lokalizacji. Próby jazdy objęły {len(drive["cars"])} samochodów i deskorolkę. Zebrano {drive["samples"]} próbek ruchu. Pełna kampania drogowa i niezależna ocena wizualna pozostają otwarte. Oba progi dla budynków zależą od klasy i wynoszą 85, 80, 75 lub 70 punktów.</p>
<footer>SHA-256 pliku PCK &nbsp; <code>{current["pck"]}</code></footer></section>
<dialog><img alt=""><button>Zamknij</button></dialog>
<script>const modal=document.querySelector('dialog'),full=modal.querySelector('img');
for(const b of document.querySelectorAll('figure button')) b.onclick=()=>{{full.src=b.firstChild.src;full.alt=b.firstChild.alt;modal.showModal()}};
modal.onclick=()=>modal.close()</script></html>"""
    file=target/f"TarnowWalk-{tag}-Rynek.html"
    with file.open("x",encoding="utf-8") as f:f.write(html)
    print(file)


if __name__=="__main__":
    build()
