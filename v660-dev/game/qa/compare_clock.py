"""Reproduce the C94 gallery from verified originals, with immutable comparisons."""
import json
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build():
    tag="W660C94"
    old,new="yardW660C86","yard"+tag
    docs=game/"docs/v660"
    records={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in (old,new)}
    info=records[new]
    verify(info["archive"]==digest(qa/tag/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),"archive")
    for kind in ("access","stances","garages","hall-clock"):
        verify(info["pck"]==json.loads((docs/f"{kind}-{tag}.json").read_bytes())["pck"],kind)
    frame,html=gallery(records,"Ratusz i podwórza")
    html+="""<header><small>TARNÓW WALK 3D / 6.6.0-dev / W660C94</small>
<h1>Zegar nad Rynkiem</h1>
<p>Na obu tarczach ratusza pojawiły się wystające kamienne ramy, mosiężne pierścienie i przeciwwagi wskazówek.
Kliknij ujęcie, aby zobaczyć detale w pełnej rozdzielczości.</p></header>
<section><h2>Od północy i od południa</h2>
<p>Na pierwszej parze widać wcześniejszy widok wieży i nowe zbliżenie.
W drugiej parze punkt obserwacji jest ten sam.</p><div class="grid">"""
    for shot,before,after in [("detail","Północna elewacja i wieża","Północna tarcza zegara"),
                              ("front","Widok od strony schodów","Oprawa południowej tarczy")]:
        html+=frame(old,"D7D1-"+shot,before)+frame(new,"D7D1-"+shot,after)
    html+='</div></section><section><h2>Podwórza</h2><p>Detale 19 bram garażowych są przybliżone. Ujęcia pochodzą z gry.</p><div class="grid">'
    for key,label,detail in [("11FD","Rząd dziewięciu bram","Zawiasy i zamknięcia"),
                             ("osm-1036392811","Zabudowa wokół dziedzińca","Skrzydła i kraty wentylacyjne"),
                             ("osm-1034298929","Garaż dwustanowiskowy","Okucia drzwi")]:
        html+=frame(new,key+"-front",label)+frame(new,key+"-detail",detail)
    html+='</div></section><section><h2>Wałowa i Dom Handlowy Świt</h2><div class="grid">'
    for key,label in [("osm-913610792-front","Galeria przy bastei"),("osm-910126414-front","Basteja"),
                      ("DE03-front","Front Świtu"),("DE03-detail","Wejście do domu handlowego")]:
        html+=frame(new,key,label)
    html+=f"""</div></section><footer><h2>Zakres sprawdzenia</h2>
<p>Eksport Windows przeszedł {len(info['smoke'])} prób. Zapisano {info['approach']['driving']['samples']} próbek jazdy i {len(info['captures'])} ujęć budynków.
Trwa weryfikacja tras. W starszej wersji C86 auto zablokowało się przy zaparkowanym sedanie na Krakowskiej. C94 zachowuje ten układ miejsc parkingowych.
Odbiór wizualny miasta pozostaje otwarty.</p>
<p><a style="color:#ffbe83" href="https://www.rmfclassic.pl/informacje/Obraz%2C12/Najstarszy-zegar-ratuszowy-w-Polsce-znow-poprawnie-odmierza-czas%2C34481.html">Zdjęcie referencyjne zegara w RMF Classic</a></p></footer>"""
    path=qa/tag/f"TarnowWalk-{tag}-Ratusz.html"
    with path.open("x",encoding="utf-8") as file:file.write(finish(html,14))
    print(path.name,digest(path))


if __name__=="__main__":
    build()
