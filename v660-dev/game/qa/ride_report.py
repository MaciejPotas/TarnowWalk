"""Self-contained HTML with original JPEGs and metrics from the same package."""
import base64
import json
import sys
from buildings import digest, game, qa, rows, verify
from drive_audit import canopy_gap
from targeted import verify_package


def number(x):
    return f"{x:.2f}".replace(".",",")


def report(tag):
    data=verify_package(tag)
    stats=data["approach"]["driving"]
    verify(not stats["failures"] and not any(g["blocked"] for g in data["approach"]["camera_gaps"].values()),"issues")
    docs=game/"docs/v660"
    verify(data==json.loads((docs/f"evidence-yard{tag}.json").read_bytes()),"different assessment")
    previous=json.loads((docs/"evidence-yardW660C17.json").read_bytes())["approach"]["driving"]
    old_path=qa/"smokeW660C17/telemetry.jsonl"
    verify(digest(old_path)==previous["sha256"],"previous telemetry")
    before=canopy_gap(next(r for r in rows(old_path) if r["id"]=="drive/car3"))
    after=stats["estate_boom_clearance_m"]
    verify(before<1 and after>3.1,"comparison")
    def photo(key,caption,kind="car"):
        if kind=="street":
            path=qa/("yard"+tag)/"views"/(key+".jpg")
            verify(data["captures"][key+".jpg"]==digest(path),key)
        elif kind=="game":
            path=qa/("smoke"+tag)/(key+".jpg")
        else:
            path=qa/("combined"+("W660C17" if kind=="old" else tag))/"drive"/(key+".jpg")
            verify((previous if kind=="old" else stats)["captures"][key]==digest(path),key)
        jpg=base64.b64encode(path.read_bytes()).decode()
        return f'<figure><img alt="{caption}" loading="lazy" src="data:image/jpeg;base64,{jpg}"><figcaption>{caption}</figcaption></figure>'
    types=json.loads(next(l.split("=",1)[1] for l in (game/"v660/models.gd").read_text("utf8").splitlines()
                          if l.startswith("const TYPES =")))
    fleet=""
    for row in stats["cars"]:
        i=row["model"]
        fleet+=photo("car"+str(i),f'{types[i]} · {number(row["speed_mps"]*3.6)} km/h · hamowanie {number(row["braking_m"])} m')
    text=f"""<!doctype html><html lang="pl"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk 3D | {tag} | Próby jazdy</title>
<style>
*{{box-sizing:border-box}}body{{margin:0;background:#f2f1e9;color:#122f38;font:17px/1.53 system-ui,sans-serif}}
main{{max-width:1180px;padding:4vw;margin:auto}}h1,h2{{font:normal clamp(38px,6vw,82px)/1.07 Georgia,serif;letter-spacing:-.03em;margin:20px 0}}
h2{{font-size:clamp(28px,4vw,48px);margin-top:52px}}header{{border-bottom:2px solid;padding:18px 0;font-weight:700;letter-spacing:.13em;font-size:13px}}
p{{max-width:810px}}section{{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:18px}}
figure{{margin:0;background:#fff}}img{{display:block;width:100%;aspect-ratio:16/9;cursor:zoom-in}}figcaption{{padding:13px 15px;font-size:15px;font-weight:600}}
aside{{background:#113b43;color:white;padding:22px;margin-top:27px;font-size:18px}}
footer{{font-size:13px;margin:48px 0;overflow-wrap:anywhere;border-top:1px solid;padding-top:20px}}
dialog{{max-width:98vw;background:#102d32;border:0;color:white}}dialog img{{width:auto;max-width:94vw;max-height:82vh;object-fit:contain;cursor:zoom-out}}
dialog::backdrop{{background:#071d24ed}}button{{padding:10px 24px;margin-top:10px;cursor:pointer}}@media(max-width:680px){{section{{grid-template-columns:1fr}}}}
</style><main><header>TARNÓW WALK 3D / 6.6.0-DEV / {tag}</header>
<h1>Za kierownicą i na desce</h1>
<p>Próby wykonano w rozpakowanej grze na Windows. Zdjęcia pochodzą z gry w trybie pełnoekranowym, na najwyższym profilu jakości. Kliknij zdjęcie, żeby je powiększyć.</p>
<aside>8 modeli aut · 13 miejsc startu · {stats["observations"]} punktów kontroli ruchu · {stats["samples"]} próbek fizyki</aside>
<h2>Kombi przy Świcie</h2>
<p>Gałęzie zasłaniały widok po wejściu do samochodu. Kamera omija teraz koronę. Najmniejsza odległość od osi pnia do linii łączącej auto z kamerą wzrosła z {number(before)} do {number(after)} m.</p>
<section>{photo("car3","C17 · przed zmianą","old")}{photo("car3",tag+" · po zmianie")}</section>
<h2>Osiem miejsc za kierownicą</h2>
<p>Zdjęcia pokazują auta przed ruszeniem. Prędkość mierzono po 41 krokach fizyki z wciśniętym gazem. Kolejna wartość to droga od rozpoczęcia hamowania do zatrzymania. Nachylenie i nawierzchnia są różne, dlatego te próby nie służą do porównania osiągów.</p>
<section>{fleet}</section>
<p>W każdej próbie sprawdzono wsiadanie, obrót koła, pracę świateł, przełączenie kamery, hamowanie oraz wyjście z auta. Dodatkowo w aucie miejskim sprawdzono obie strony skrętu, blokadę wysiadania podczas jazdy i cofanie.</p>
<section>{photo("car","Auto miejskie · widok zewnętrzny","game")}{photo("interior","Widok z kabiny","game")}</section>
<h2>Po zderzeniu z autem</h2>
<p>Deska zatrzymała się przy karoserii po uderzeniu z prędkością {number(stats["impact_mps"]*3.6)} km/h. Po naciśnięciu B postać znalazła wolne miejsce o {stats["step_m"]*100:.0f} cm dalej i wróciła do chodu. Podczas ollie pozycja deski wzrosła o {stats["ollie_rise_m"]*100:.0f} cm względem kadru przed skokiem.</p>
<section>{photo("ollie","Ollie na Krakowskiej","game")}{photo("dismount","Po zejściu z deski przy aucie")}</section>
<h2>Widoczność budynków</h2>
<section>{photo("D749-left","Malczewskiego · widok z lewej","street")}{photo("D7CC-control","Kapitulna 13 · próg i chodnik","street")}</section>
<p>Udokumentowano {data["count"]} obiektów w {len(data["captures"])} kadrach. Odbiór graficzny budynków i pojazdów oraz pełne testy tras pozostają otwarte. Wersja rozwojowa.</p>
<footer>Forward+ · 1920 × 1080 · Windows x64<br>SHA-256 ZIP {data["archive"]}<br>SHA-256 PCK {data["pck"]}</footer></main>
<dialog><img alt="Powiększenie"><form method="dialog"><button>Zamknij</button></form></dialog>
<script>const d=document.querySelector('dialog'),preview=d.querySelector('img');
for(const a of document.querySelectorAll('figure img')){{a.tabIndex=0;
a.onclick=()=>{{preview.src=a.src;preview.alt=a.alt;d.showModal()}};
a.onkeydown=e=>{{if(e.key==='Enter')a.click()}}}}
preview.onclick=()=>d.close()</script></html>"""
    out=qa/tag/f"TarnowWalk-{tag}-Jazda.html"
    if out.exists():verify(out.read_text("utf8")==text,"retain existing report")
    else:out.write_text(text,"utf8")
    print(out,number(before),number(after),text.count("data:image/jpeg"))


if __name__=="__main__":
    report(sys.argv[1])
