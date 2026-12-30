"""Reproduce the street comparison from verified unmodified exports."""
import json
import re
import sys
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build(tag):
    verify(re.fullmatch("W660C[0-9]+",tag),"revision")
    docs=game/"docs/v660"
    target=qa/tag
    before="sectorRest06AT"
    after="yard"+tag
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in (before,after)}
    data=receipts[after]
    verify(data["tag"]==tag and data["archive"]==digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),
           "wrong ZIP")
    verify(data["pck"]==digest(target/"unpacked/TarnowWalk.pck"),"wrong pack")
    entry=data["approach"]["krasinskiego_8"]
    verify(entry["brick_samples"]==1045 and entry.get("north_samples")==354 and entry["survey_edges"]==13 and
           data["subjects"]["D678"]["status"]=="READY FOR REVIEW","incomplete front")
    cameras={k:v for k,v in data["approach"]["camera_gaps"].items() if k.startswith("views/D678-")}
    verify(len(cameras)==5 and not any(v["blocked"] for v in cameras.values()),"blocked camera")
    frame,html=gallery(receipts,"Krasińskiego 8")
    def pair(angle,old,new):
        key="D678-"+angle
        return '<div class="grid">'+frame(before,key,old)+frame(after,key,new)+'</div>'
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Krasińskiego 8</h1>
<p>Od gładkiej elewacji do kamienicy z ceglaną wieżą. Każda para pokazuje wcześniejszy model i aktualny eksport. Zdjęcia z gry mają różne punkty obserwacji. Kliknij kadr, żeby go powiększyć.</p></header>
<section><small>01 / OD STRONY ULICY</small><h2>Dwa piętra wieży nad parterem</h2>
<p>Wysokość dachu i obrys pochodzą z pomiaru budynku. Po porównaniu ze zdjęciami zmieniłem podziały okien. W korpusie widać teraz parter i piętro, a pod gzymsem wieży dodatkowy rząd trzech okien.</p>
{pair("front","Poprzedni podział kondygnacji.","Wieża i cofnięta fasada.")}
{pair("left","Linia zabudowy.","Położenie wieży względem sąsiadów.")}</section>
<section><small>02 / DEKORACJE</small><h2>Popiersia i medalion</h2>
<p>Po obu stronach okna pojawiły się wsporniki i popiersia, a wyżej medalion. Twarze i ornamenty wymagają jeszcze dopracowania.</p>
{pair("detail","Dawny widok na wejście.","Okno piętra z dekoracją i górna kondygnacja.")}
{pair("right","Widok ukośny.","Cegła na narożniku i gzymsy.")}</section>
<section><small>03 / PRZEDOGRÓDEK</small><h2>Wejście za furtką</h2>
{pair("control","Przyziemie w starszej wersji.","Ogrodzenie, wejście i balkon.")}</section>
<footer>Sprawdzono kontakt na 13 odcinkach obrysu, ciągłość cegły w 1399 punktach oraz pięć położeń kamery.
Odbiór architektury i wyglądu pozostaje otwarty.
<a style="color:#ffbe83" href="https://podrozezmataszkami.pl/2022/04/13/kamienica-przy-ulicy-krasinskiego-8-w-tarnowie/">Fotografie porównawcze kamienicy</a>.
<p>SHA-256 pliku PCK<br><code>{data["pck"]}</code></p></footer>"""
    html=finish(html,10)
    path=target/f"TarnowWalk-{tag}-Krasinskiego.html"
    with path.open("x",encoding="utf-8") as file:file.write(html)
    print(path.name,digest(path))


if __name__=="__main__":
    build(*sys.argv[1:])
