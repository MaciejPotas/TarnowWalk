"""Render archived C36/C37 views."""
import json
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build(tag="W660C36"):
    docs=game/"docs/v660"
    target=qa/tag
    before="yardW660C35"
    after="yard"+tag
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in (before,after,"sectorCenterAT")}
    now=receipts[after]
    verify(now["tag"]==tag and now["archive"]==digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),"archive")
    edge=json.loads((docs/f"edges-{tag}.json").read_bytes())
    verify(edge["pck"]==now["pck"] and not now["approach"]["driving"]["failures"],"revision")
    access=now["approach"]["courtyard_apron_and_crest"]
    crest,gate,apron=[access[k] for k in ("crest","gate","apron")]
    verify(crest["masks"]==5 and crest["finials"]==7 and gate==dict(clear=6,solid=4)
           and apron["contacts"]==85 and apron["peak_m"]<.001,"geometry")
    frame,html=gallery(receipts,"Od Ratusza do Świtu")
    def pair(key,old,new,start=before):
        return '<div class="grid">'+frame(start,key,old)+frame(after,key,new)+'</div>'
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Od Ratusza do Świtu</h1>
<p>Oryginalne kadry z gry. Kliknij zdjęcie, żeby obejrzeć szczegóły. Starsze ujęcia pochodzą z C35 i z wcześniejszego przeglądu placu Katedralnego.</p></header>
<section><small>01 / RYNEK</small><h2>Maszkarony na attyce</h2>
<p>W tej części attyki sprawdzono położenie pięciu rzeźb i siedmiu zwieńczeń. Razem składają się z {crest["instances"]} elementów. Pomiar potwierdza ich rozmieszczenie w grze. Podobieństwo twarzy do oryginałów wymaga osobnej oceny.</p>
{pair("D7D1-control","Sylwetki na murze attyki.","Rysy twarzy i ażurowe zwieńczenia.")}
{pair("D7D1-detail","Tynk i obramienia przy wieży.","Głębsze ościeża i zmiany w fakturze tynku.")}</section>
<section><small>02 / WAŁOWA 25</small><h2>Centrum sztuki i Baszta</h2>
{pair("osm-913610792-front","Wejście od strony placu.","Podziały okładziny i zmienione przeszklenie.")}
{pair("osm-913610792-detail","Drzwi i witryna.","Detale obramowania i szkła.")}
{pair("osm-910126414-control","Widok od strony witryny.","Kamera skierowana na oś Baszty. Kadr uległ zmianie.")}</section>
<section><small>03 / PLAC KATEDRALNY 3</small><h2>Przejście na podwórze</h2>
<p>W grze dwa skrzydła bramy otwierają drogę na podwórze. To decyzja dotycząca rozgrywki. Sześć pomiarów potwierdziło wolne przejście, a cztery wykryły barierę po bokach.</p>
{pair("E16F-detail","Brama zamknięta.","Otwarte przejście pomiędzy skrzydłem a ogrodzeniem.","sectorCenterAT")}</section>
<section><small>04 / POWSTAŃCÓW WARSZAWY</small><h2>Dojazd obok Świtu</h2>
<p>Łagodny podjazd łączy dwie nawierzchnie o różnych wysokościach. Sprawdzono oparcie w 85 miejscach na pięciu liniach pomiarowych. Odchylenie od zaprojektowanego spadku wynosi poniżej milimetra.</p>
<div class="grid">{frame(after,"DE03-front","Front domu handlowego.")}{frame(after,"DE03-control","Dojazd od strony zaplecza.")}</div></section>
<footer>Wersja robocza. Liczba odcinków obrysów bez bezpośredniego potwierdzenia wynosi {edge['total']}. Odbiór miasta pozostaje otwarty.<p>SHA-256 pliku PCK<br><code>{now['pck']}</code></p></footer>"""
    html=finish(html,14)
    path=target/f"TarnowWalk-{tag}-Ratusz.html"
    with path.open("x",encoding="utf-8") as file:file.write(html)
    print(path.name,digest(path))


if __name__=="__main__":
    import sys
    build(*sys.argv[1:])
