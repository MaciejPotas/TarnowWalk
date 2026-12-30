"""Comparison page for a verified export. Embed only original game captures."""
import json
import re
import sys
from html import escape
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish
import building_policy as policy


def build(tag,*examples):
    verify(re.fullmatch("W660C[0-9]+",tag),"revision")
    docs=game/"docs/v660"
    target=qa/tag
    after="yard"+tag
    inventory={r["physical_id"]:r for r in policy.read("building_inventory.csv")}
    source={}
    keys=["twB24","twB24a","E86D",*examples]
    verify(len(set(keys))==len(keys),"repeated view")
    for key in keys:
        prefix=inventory[key]["captures"].split("/")[1]
        verify(re.fullmatch(r"(?:Rynek|sector)[A-Za-z0-9]+AT",prefix),key)
        source[key]=prefix
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in {*source.values(),after}}
    data=receipts[after]
    verify(data["tag"]==tag and data["archive"]==digest(target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),
           "wrong ZIP")
    verify(data["pck"]==digest(target/"unpacked/TarnowWalk.pck"),"wrong pack")
    details=data["approach"]
    checks=details["bernardynska"]
    verify(len(checks["lancets"])==24 and len(checks["flashing"])==30,"unfinished measurements")
    frame,html=gallery(receipts,"Bernardyńska i wejścia")
    def pair(key,angle,old,new):
        image=key+"-"+angle
        verify(not details["camera_gaps"]["views/"+image]["blocked"],image)
        return '<div class="grid">'+frame(source[key],image,old)+frame(after,image,new)+'</div>'
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Bernardyńska 24</h1>
<p>Każda para zestawia poprzedni model z ujęciem z aktualnej gry. Kamery ustawiono tak, by pokazać sprawdzany detal. Kliknij zdjęcie, żeby je powiększyć.</p></header>
<section><small>01 / ZACHODNIA CZĘŚĆ</small><h2>Fasada od strony placu</h2>
{pair("twB24","front","Wcześniejsza bryła.","Pięć osi okien i fronton nad trzema środkowymi.")}
{pair("twB24","control","Widok kontrolny.","Gzyms i podziały piętra.")}
{pair("twB24","detail","Poprzednie zbliżenie.","Wejście od strony ulicy.")}</section>
<section><small>02 / CZĘŚĆ CEGLANA</small><h2>Od uskoku muru do apsydy</h2>
<p>W modelu ściana cofa się od ulicy o 2,42 m. Sprawdziłem styk obrysów, przebieg dachu i cztery osie okienne. Dokładne położenie uskoku w terenie wciąż wymaga weryfikacji.</p>
{pair("twB24a","left","Styk obu części.","Różnica głębokości fasad i zmiana materiału.")}
{pair("twB24a","right","Widok ukośny.","Cztery osie okien na dłuższej ścianie.")}
{pair("twB24a","detail","Dawny kadr detalu.","Przeszklenie w ostrołuku.")}
{pair("twB24a","control","Poprzednie zamknięcie budynku.","Wieloboczna apsyda i dach.")}
<p><a style="color:#ffbe83" href="https://commons.wikimedia.org/wiki/File:Tarnow_kosciol_bernardynow_kolb1254.JPG">Fotografia budynku</a></p></section>
<section><small>03 / DOJŚCIE DO SIKORSKIEGO</small><h2>Załamania ściany przy chodniku</h2>
<p>E86D to identyfikator z inwentaryzacji. Krawędź przy dachu i cokół wyznaczono według dziesięciu odcinków ściany. Adres i wygląd fasady wciąż wymagają potwierdzenia.</p>
{pair("E86D","detail","Stary kadr obejmował fragment ściany.","Przebieg chodnika i linia cokołu.")}</section>"""
    if examples:
        html+="<section><small>04 / Z POZIOMU ULICY</small><h2>Drzwi i progi</h2><p>Tu zmieniło się ustawienie kamery. Widoczność wejścia sprawdziłem promieniami w scenie i pomiarem położenia progu w kadrze.</p>"
        for key in examples:
            verify(key in details["entries"]["selected"],key)
            label=escape(inventory[key]["address"] or key)
            html+=f"<h3>{label}</h3>"+pair(key,"detail","Poprzednia kamera.","Kadr skierowany na wejście.")
        html+="</section>"
    html+=f'<footer>Ujęcia robocze przed niezależną oceną.<p>SHA-256 pliku PCK<br><code>{data["pck"]}</code></p></footer>'
    page=finish(html,16+2*len(examples))
    path=target/f"TarnowWalk-{tag}-Bernardynska.html"
    with path.open("x",encoding="utf-8") as file:file.write(page)
    print(path.name,digest(path))


if __name__=="__main__":
    build(*sys.argv[1:])
