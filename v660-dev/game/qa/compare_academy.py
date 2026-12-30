"""Build a self-contained gallery with verified AT and current game captures."""
import json
import re
import sys

from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build(tag):
    verify(re.fullmatch("W660C[0-9]+",tag),"revision")
    docs=game/"docs/v660"
    target=qa/tag
    after="yard"+tag
    previous={"DDB9":"sectorBemaAT","DD1B":"sectorAdditionalAT"}
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in [*previous.values(),after]}
    data=receipts[after]
    verify(data["tag"]==tag and data["archive"]==digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),
           "wrong ZIP")
    verify(data["pck"]==digest(target/"unpacked/TarnowWalk.pck"),"wrong pack")
    checks=data["approach"]
    verify(len(checks["seminary"]["profiles"])==9 and len(checks["seminary"]["physics"]["treads"])==39
           and len(checks["academy"]["lamps"])==3 and len(checks["academy"]["sills"])==4
           and len(checks["academy"]["upper_sills"])==5,"missing measurements")
    for key in previous:
        cameras=[v for k,v in checks["camera_gaps"].items() if k.startswith(f"views/{key}-")]
        verify(len(cameras)==5 and not any(v["blocked"] for v in cameras)
               and data["subjects"][key]["status"]=="READY FOR REVIEW",key)
    frame,html=gallery(receipts,"Seminarium i Muzeum Diecezjalne")
    def pair(key,angle,old,new):
        image=key+"-"+angle
        return '<div class="grid">'+frame(previous[key],image,old)+frame(after,image,new)+'</div>'
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Seminarium i Muzeum Diecezjalne</h1>
<p>Każda para pokazuje wcześniejszy widok z gry i nowy kadr. Pozycje kamer różnią się, żeby było widać wejścia i szczegóły elewacji. Kliknij zdjęcie, żeby je powiększyć.</p></header>
<section><small>01 / OD STRONY OGRODU</small><h2>Podcień pod okrągłą wieżą</h2>
<p>Pod wieżę można wejść. Cztery podpory stoją przed cofniętą ścianą, a do przeszklonych drzwi prowadzą dwa stopnie. Wysokość podcienia i wymiary drzwi oszacowałem na podstawie zdjęcia i obrysu budynku. Drzwi pozostają zamknięte.</p>
{pair("DDB9","detail","Ciemne panele na ścianie.","Podpory, cokół i stopnie pod stropem.")}
{pair("DDB9","front","Elewacja od strony ogrodu.","Wieża i skrzydło ze szczytami.")}
{pair("DDB9","right","Widok z boku.","Odsunięcie drzwi od łuku fasady.")}
{pair("DDB9","left","Fragment skrzydła.","Układ szczytów i wież.")}
{pair("DDB9","control","Widok kontrolny.","Okna klatki schodowej i dach.")}
<p><a style="color:#ffbe83" href="https://wf1.xcdn.pl/files/21/09/11/357792_8TCV_IMG_4050_83.jpg.webp">Zdjęcie od strony ogrodu</a></p></section>
<section><small>02 / PLAC KATEDRALNY</small><h2>Światło przy portalach</h2>
<p>Latarnie mają zwężane oprawy i metalowe wsporniki. Widać też obrys malowanych ram okiennych, wystające parapety oraz kamienne nadproże.</p>
{pair("DD1B","left","Narożnik katedry w pierwszym planie.","Wzdłuż fasady od strony placu.")}
{pair("DD1B","detail","Widok na środkowe okna.","Łuk nad wejściem i drewniane skrzydła.")}
{pair("DD1B","control","Okna wzdłuż wzniesienia.","Nadproże, parapety i latarnia.")}
{pair("DD1B","front","Wcześniejszy rytm okien.","Widok na tynkowaną elewację.")}
{pair("DD1B","right","Widok ukośny.","Ceglana część zespołu.")}
<p><a style="color:#ffbe83" href="https://commons.wikimedia.org/wiki/File:Zesp%C3%B3%C5%82_zabudowy_Muzeum_Diecezjalnego_w_Tarnowie_-_1.jpg">Fotografia fasady muzeum</a></p></section>
<footer>Oba budynki wymagają niezależnej oceny architektury i wyglądu. Próg każdej oceny wynosi 85/100.
<p>SHA-256 pliku PCK<br><code>{data["pck"]}</code></p></footer>"""
    page=finish(html,20)
    path=target/f"TarnowWalk-{tag}-Seminarium-Muzeum.html"
    with path.open("x",encoding="utf-8") as file:file.write(page)
    print(path.name,digest(path))


if __name__=="__main__":
    build(*sys.argv[1:])
