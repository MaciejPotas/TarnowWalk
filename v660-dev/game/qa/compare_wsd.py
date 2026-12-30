"""Reproduce the WSD development review from the unmodified Godot captures."""
import json
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build():
    tag="W660C86"
    old,new="yardW660C81","yard"+tag
    docs=game/"docs/v660"
    records={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in (old,new)}
    info=records[new]
    tests=info["approach"]
    verify(info["archive"]==digest(qa/tag/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),"different build")
    verify(info["pck"]==digest(qa/tag/"unpacked/TarnowWalk.pck"),"different PCK")
    for r in records.values():
        verify(r["approach"]["summer_daylight"]==len(r["captures"]),"different weather")
    yard=tests["seminary_grounds"]
    roof=tests["seminary_roof"]
    verify(roof["daylight_frames"]==5,"WSD live inspection")
    front=info["subjects"]["DDB9"]
    verify(front["samples"]==front["direct_contacts"]==52 and not front["issues"],"seminary")
    frame,html=gallery(records,"Seminarium i ogród")
    count=0
    def show(key,caption,source=new):
        nonlocal count
        count+=1
        return frame(source,key,caption)
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Seminarium od strony ogrodu</h1>
<p>Porównaj te same ujęcia przed zmianami i po nich. Kliknij zdjęcie, żeby obejrzeć
je w pełnej rozdzielczości. Wszystkie kadry pochodzą z gry uruchomionej w letni dzień.</p></header>
<section><h2>Od rotundy po ostatni szczyt</h2>
<p>Na dawnym pustym placu pojawiły się alejki, rabaty i drzewa. Układ zieleni
jest szacunkowy. Widok od ogrodu i zdjęcie lotnicze posłużyły do odtworzenia
charakteru tego miejsca. Położenie każdej rośliny w terenie pozostaje niepotwierdzone.</p>
<div class="grid">"""
    for angle,first,last in [
        ("front","Plac i droga przy rotundzie.","Zakręt alejki i trawnik wzdłuż drogi."),
        ("left","Szczyty widziane od strony środka ogrodu.","Ciemne pokrycie dachu i rabaty na pierwszym planie."),
        ("right","Dawne jednolite pokrycie stożka.","Nowa blacha na istniejącej bryle dachu."),
        ("control","Rotunda i para szczytów.","Detal dachu nad wieżyczką schodową.")]:
        html+=show("DDB9-"+angle,first,old)+show("DDB9-"+angle,last)
    html+=f"""</div></section><section><h2>Wejście pod rotundą</h2>
<p>Kontrola objęła 52 odcinki obwodu budynku, otwory podcienia, filary i 39 próbek
powierzchni stopni. Wszystkie {roof['triangles']} trójkąty dachu zachowały położenie po zmianie materiału.
Sprawdzono zgodność położenia {yard['stems']} pni z koronami i bryłami kolizji.</p>
<div class="grid">"""
    html+=show("DDB9-detail","Podcień przed pracami w ogrodzie.",old)
    html+=show("DDB9-detail","Wejście po zmianach w otoczeniu.")
    html+='</div></section><section><h2>Spacer po mieście</h2><div class="grid">'
    for key,label in [("D7D1","Ratusz"),("osm-910126414","Basteja"),("DD1B","Plac Katedralny 5"),
                      ("DC33","Zakątna 7"),("twB24","Bernardyńska 24"),("twB24a","Dawne prezbiterium")]:
        html+=show(key+"-front",label)
    html+=f"""</div></section><footer><h2>Zakres sprawdzenia</h2>
<p>Po rozpakowaniu gry wykonano {len(info['smoke'])} prób uruchomienia, wyboru miejsca i poruszania się.
Zebrano {tests['driving']['samples']} próbek jazdy i {len(info['captures'])} ujęć budynków.
To wersja robocza. Pełne testy tras oraz niezależny odbiór wizualny tej wersji pozostają otwarte.</p>
<p>Materiały odniesienia do ogrodu</p>
<p><a style="color:#ffbe83" href="https://rdn.pl/80279/wyzsze-seminarium-duchowne-w-tarnowie-ma-200-lat/">RDN</a>
 i <a style="color:#ffbe83" href="https://www.wsd.tarnow.pl/seminarium/aktualnosci-art/451-zakonczenie-jubileuszu-200-lecia-seminarium">WSD w Tarnowie</a></p>
<p>SHA-256 pliku PCK</p><code>{info['pck']}</code></footer>"""
    path=qa/tag/f"TarnowWalk-{tag}-Seminarium.html"
    with path.open("x",encoding="utf-8") as file:file.write(finish(html,count))
    print(count,digest(path))


if __name__=="__main__":
    build()
