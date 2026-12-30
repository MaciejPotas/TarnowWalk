"""Self-contained model comparison, using only the verified Windows screenshots."""
import csv
import json
import sys
from html import escape
from buildings import digest,game,qa,verify
from fleet_check import audit,CAR_VIEWS
from gallery_html import gallery,finish


def build(tag):
    audit(tag)
    docs=game/"docs/v660"
    record=json.loads((docs/f"fleet-{tag}.json").read_bytes())
    with (docs/"vehicle_inventory.csv").open("r",encoding="utf-8-sig") as file:
        names={r["id"]:escape(r["model"]) for r in csv.DictReader(file)}
    category="fleet"+tag
    hashes={path.split("/")[1]+".jpg":sha for path,sha in record["photos"].items() if path.startswith("fleet/")}
    frame,html=gallery({category:dict(captures=hashes)},"Samochody i deskorolka","fleet")
    keys="front driver side rear snow lights pilot wheel wheel_b brake side_2 rear_2 snow_2".split()
    labels=["Przód","Kokpit","Profil","Tył","Zima","Światła","Kierowca","Koło","Obrót koła",
            "Hamowanie","Drugi bok","Tył z drugiej strony","Zima z góry"]
    verify(set(keys)==set(CAR_VIEWS) and len(labels)==len(keys),"view labels")
    html+=f"""<style>
nav{{display:flex;flex-wrap:wrap;gap:6px;margin:1.6em 0}}
nav button{{font:inherit;font-size:.88rem;color:#d9e3ed;border:1px solid #536674;width:auto;
border-radius:8px;padding:.54em .82em;cursor:pointer}}
nav button[aria-pressed=true]{{background:#ffbe83;color:#141f28;border-color:#ffbe83}}
button:focus-visible{{outline:3px solid white;outline-offset:3px}}
.model[hidden]{{display:none}}.model figcaption strong{{display:none}}
.model figcaption{{font-size:1.08rem;color:#fff4e5}}.model{{margin-bottom:1.3rem}}
</style><header><small>TARNÓW WALK 3D / {tag}</small>
<h1>Samochody i deskorolka</h1>
<p>Osiem aut w trzynastu ujęciach i pięć kadrów z jazdy na desce.
Wybierz widok dla wszystkich modeli albo <a style="color:#ffbe83" href="#deska">przejdź do deskorolki</a>.
Kliknięcie zdjęcia powiększa kadr.</p></header>
<section><small>01 / SAMOCHODY</small><h2>Porównanie modeli</h2>
<nav aria-label="Wybór ujęcia">"""
    for k,label in zip(keys,labels):
        html+=f'<button data-key="{k}" aria-pressed="{str(k=="front").lower()}">{label}</button>'
    html+='</nav>'
    for k,label in zip(keys,labels):
        html+=f'<div class="grid model" id="{k}"'+(' hidden' if k!="front" else '')+'>'
        for car in record["cars"]:
            key="car"+str(car["model"])
            caption=names[key]+" / "+label.lower()
            if k=="brake":
                delta=("%.2f"%(car["speed_drop_mps"]*3.6)).replace(".",",")
                caption+=" / spadek prędkości o "+delta+" km/h"
            html+=frame(category,key+"_"+k,caption)
        html+="</div>"
    html+="""<p>Spadek prędkości mierzono od wciśnięcia hamulca do zapisu kadru. Początkowa prędkość zależała od miejsca wyjazdu. Te krótkie próby potwierdzają reakcję na hamowanie.</p></section>
<section id="deska"><small>02 / DESKOROLKA</small><h2>Od odepchnięcia do lądowania</h2>"""
    rise=round(record["board"]["air_above_roll_m"]*100)
    html+=f'<p>W klatce skoku deska była {rise} cm wyżej niż tuż przed wybiciem. Po lądowaniu gracz zszedł z deski i wrócił do trybu pieszego.</p><div class="grid">'
    for key,caption in [("roll","Koła i profil deski."),("roll_b","Kolejna klatka toczenia."),
                        ("air","Ollie."),("trucks","Osie i spód deski."),("land","Po lądowaniu.")]:
        html+=frame(category,"skate_"+key,caption)
    html+=f"""</div></section><footer>Gra po rozpakowaniu na Windows x64, 1920 × 1080, Forward+.
Testy techniczne obejmują {record["checks"]} kontroli i {record["samples"]} próbek ruchu.
Ocena wyglądu modeli pozostaje otwarta.<p>SHA-256 pliku PCK<br><code>{record["pck"]}</code></p></footer>
<script>
const choices=document.querySelectorAll('nav button');
for (const choice of choices) choice.onclick=()=>{{
 for (const other of choices) other.setAttribute('aria-pressed',String(other===choice));
 for (const group of document.querySelectorAll('.model')) group.hidden=group.id!==choice.dataset.key;
}};
</script>"""
    html=finish(html,len(hashes))
    path=qa/tag/f"TarnowWalk-{tag}-Pojazdy.html"
    with path.open("x",encoding="utf-8") as file:file.write(html)
    print(path.name,digest(path))


if __name__=="__main__":
    build(*sys.argv[1:])
