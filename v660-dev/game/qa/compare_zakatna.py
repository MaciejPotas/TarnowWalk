"""Reproduce the W660C78 facade review from the archived, unedited game views."""
import json
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build():
    tag="W660C78"
    docs=game/"docs/v660"
    previous,current="yardW660C76","yard"+tag
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in (previous,current)}
    info=receipts[current]
    audit=json.loads((docs/f"access-{tag}.json").read_bytes())
    verify(audit["pck"]==info["pck"]==digest(qa/tag/"unpacked/TarnowWalk.pck"),"export")
    verify(info["archive"]==digest(qa/tag/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),"ZIP")
    frame,html=gallery(receipts,"Zakątna i wejścia od ulicy")
    photos=0
    def show(key,caption,source=current):
        nonlocal photos
        if source==current:
            verify(not info["approach"]["camera_gaps"]["views/"+key]["blocked"],key)
        photos+=1
        return frame(source,key,caption)
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Zakątna od ulicy</h1>
<p>Na zdjęciach z gry można sprawdzić, którą stronę kamienicy pokazuje kamera.
Kliknij kadr, aby go powiększyć.</p></header>
<section><h2>Gdzie jest wejście pod numerem 7?</h2>
<p>Obie automatyczne pary drzwi znalazły się na ścianach wspólnych z sąsiadami.
Po ich usunięciu od strony ulicy widać dwa okna. Położenie rzeczywistego wejścia
wymaga potwierdzenia na fotografii. Zmiana perspektywy pokazuje ten problem.</p>
<div class="grid">"""
    html+=show("DC33-front","Poprzedni widok od zaplecza.",previous)
    html+=show("DC33-front","Widok od strony Zakątnej.")
    html+=show("DC33-left","Widok w stronę numeru 9.")
    html+=show("DC33-right","Widok w stronę numerów 3 i 5.")
    html+='</div></section><section><h2>Sąsiednie elewacje</h2><div class="grid">'
    for key,label in (("DC31","3"),("DC32","5"),("DC34","9")):
        html+=show(key+"-front","Zakątna "+label+".")
    html+=show("DC33-control","Zakątna 7 z większej odległości.")
    html+='</div></section><section><h2>Pięć wejść i pasaż</h2><p>Każde z pięciu osobno modelowanych wejść sprawdzono w dziewięciu punktach. Pomiar potwierdza widoczność drzwi w grze. Podane szerokości dotyczą modelu.</p><div class="grid">'
    for key,label in (("DCFA","Kręta 2"),("DCF9","Kręta 4"),("DCF8","Kręta 6"),("E08C","Żydowska 6"),("E08E","Plac Rybny 8")):
        entry=info["approach"]["storefronts"][key]
        verify(entry["rays"]==9,key)
        width=f'{entry["width"]:.2f}'.replace(".",",")
        html+=show(key+"-detail",f"{label}, szerokość {width} m.")
    html+=show("E0B4-detail","Kapitulna 8. Otwarty pasaż.")
    html+=f"""</div></section><footer><h2>Kontrola ścian wspólnych</h2>
<p>W porównaniu z C74 pominięto {audit['removed_doors']} drzwi i {audit['removed_windows']} okna.
Do sprawdzenia pozostały {len(audit['plan_review'])} wskazania planu. Kilka wskazań może dotyczyć tego samego wejścia.</p>
<p>Wersja robocza przed niezależną oceną. SHA-256 pliku PCK</p><code>{info['pck']}</code></footer>"""
    path=qa/tag/f"TarnowWalk-{tag}-Zakatna.html"
    with path.open("x",encoding="utf-8") as file:file.write(finish(html,photos))
    print(photos,digest(path))


if __name__=="__main__":
    build()
