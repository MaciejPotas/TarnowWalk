"""Reproduce the Walowa comparison with verified capture hashes."""
import json
import re
import sys
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build(tag):
    verify(re.fullmatch("W660C[0-9]+",tag),"revision")
    docs=game/"docs/v660"
    target=qa/tag
    lot,old,current="sectorRest01AT","yardW660C56","yard"+tag
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in (lot,old,current)}
    data=receipts[current]
    verify(data["tag"]==tag and data["archive"]==digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),
           "wrong ZIP")
    verify(data["pck"]==digest(target/"unpacked/TarnowWalk.pck"),"wrong pack")
    details=data["approach"]
    checks=details["walowa_10"]
    verify(len(checks["openings"])==5 and len(checks["piers"])==4,"incomplete survey")
    frame,html=gallery(receipts,"Wałowa 10 i wejścia")
    def show(image,caption):
        verify(not details["camera_gaps"]["views/"+image]["blocked"],image)
        return frame(current,image,caption)
    def pair(one,two):
        return '<div class="grid">'+one+two+'</div>'
    entries=details["entries"]
    rise=format(checks["grade"][1]-checks["grade"][0],".2f").replace(".",",")
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Wałowa 10</h1>
<p>Od placu Ofiar Katynia widać kamienny cokół, a od Wałowej wejście do Sali Lustrzanej. Kliknij ujęcie, aby zobaczyć pełny kadr z gry.</p></header>
<section><small>01 / OD STRONY PLACU</small><h2>Fasada na spadku terenu</h2>
{pair(frame(lot,"E167-front","Poprzednia wersja i dawny kadr."),show("E167-front","Nowy cokół, obramowania i medalion w tympanonie."))}
{pair(show("E167-right","Widok wzdłuż przyziemia."),show("E167-control","Wnęka, obróbka gzymsu i podziały kamienia."))}
<p>Wysokość chodnika w modelu zmienia się o {rise} m. Otwory odwzorowano na podstawie fotografii. Wymiary i detale rzeźbiarskie wymagają dalszego porównania. Tablice pozostają bez inskrypcji.</p></section>
<section><small>02 / SALA LUSTRZANA</small><h2>Wejście od ulicy</h2>
{pair(show("E167-left","Narożnik i dojście od Wałowej."),show("E167-detail","Podwójne drzwi z rozetami i łuk nad wejściem."))}
<p>Fotografie porównawcze w Wikimedia Commons</p>"""
    for number,title in [(2,"Plac"),(14,"Portal")]:
        html+=f'<a style="color:#ffbe83;margin-right:2em" href="https://commons.wikimedia.org/wiki/File:Budynek_Miejskiej_Kasy_Oszcz%C4%99dno%C5%9Bciowej_w_Tarnowie_-_{number}.jpg">{title}</a>'
    html+=f"""</section><section><small>03 / KONTROLA WIDOCZNOŚCI</small><h2>Co widać z chodnika</h2>
<p>Pełna wysokość wejścia mieści się w {len(entries["selected"])} z {entries["measured"]} badanych kadrów. Pary poniżej pokazują zmianę ustawienia kamery. Pomiar dotyczy widoczności. Zgodność z rzeczywistym budynkiem wymaga osobnej oceny.</p>"""
    count=6
    for key,label in [("DDF5","Głowackiego 6"),("D65C","Cofnięte drzwi lokalu"),("1161","Od podwórka"),
                      ("0EFF","Wąskie przejście"),("CBA7","Oficyna"),("D1B1","Widok między budynkami"),
                      ("osm-1009182516","Kiosk")]:
        if key not in entries["selected"]:continue
        image=key+"-detail"
        html+=f"<h3>{label} / {key}</h3>"+pair(frame(old,image,"Poprzednia kamera."),show(image,"Kadr z widocznym progiem."))
        count+=2
    html+=f'</section><footer>Wersja robocza przed niezależną oceną.<p>SHA-256 pliku PCK<br><code>{data["pck"]}</code></p></footer>'
    path=target/f"TarnowWalk-{tag}-Walowa.html"
    with path.open("x",encoding="utf-8") as file:file.write(finish(html,count))
    print(path.name,count,digest(path))


if __name__=="__main__":
    build(*sys.argv[1:])
