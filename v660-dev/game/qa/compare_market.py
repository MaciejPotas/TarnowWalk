"""Reproduce the market and entrance comparison using hash-checked captures."""
import json
import re
import sys
from buildings import digest,game,qa,verify
from gallery_html import gallery,finish


def build(tag):
    verify(re.fullmatch(r"W660C[0-9]+[a-z]?",tag),"tag")
    docs=game/"docs/v660"
    target=qa/tag
    after="yard"+tag
    labels=["sectorCenterAT","sectorAdditionalAT","sectorFixAT","yardW660C37",after]
    receipts={t:json.loads((docs/f"evidence-{t}.json").read_bytes()) for t in labels}
    current=receipts[after]
    verify(current["tag"]==tag and current["archive"]==digest(
        target/f"TarnowWalk-6.6.0-dev-{tag}-Windows-x64.zip"),"archive")
    edges=json.loads((docs/f"edges-{tag}.json").read_bytes())
    verify(edges["pck"]==current["pck"] and not current["approach"]["driving"]["failures"],"revision")
    measures=current["approach"]["market_and_entries"]
    hall=measures["hall"]
    verify(hall==dict(column_casts=128,signs=30,clear_paths=18)
           and measures["tables"]["samples"]==140 and measures["apron"]["measured"]==85,"hall geometry")
    views=current["approach"]["shop_views"]
    verify(set(views)=={"E424","E3B3","E2B5"} and all(
        v["samples"]==11 and v["minimum_gap_m"]>.012 for v in views.values()),"sign tests")
    facade=measures["facades"]
    low,high=[round(100*facade[k+"_reveal_m"]) for k in ("minimum","maximum")]
    verify(facade["casts"]==42 and 12<low<=high<27,"reveals")
    frame,html=gallery(receipts,"Burek i Żydowska")
    def pair(key,old,new,start="sectorCenterAT"):
        return '<div class="grid">'+frame(start,key,old)+frame(after,key,new)+'</div>'
    html+=f"""<header><small>TARNÓW WALK 3D / 6.6.0-dev / {tag}</small>
<h1>Burek i Żydowska</h1>
<p>Zdjęcia z gry z dwóch etapów prac. Pierwszy widok każdej pary pochodzi ze starszej wersji. Na Burku i Żydowskiej zmieniło się też ustawienie kamery. Kliknij zdjęcie, żeby je powiększyć.</p></header>
<section><small>01 / PLAC GEN. JÓZEFA BEMA</small><h2>Pod dachem targowiska</h2>
<p>Grubsze słupy podpierają kratownicę, a pod belkami wiszą tabliczki ze strzałkami. Kolejność numerów i asortyment są umowne. Sprawdzono 32 słupy, 30 tabliczek i 18 odcinków przejść.</p>
{pair("E424-control","Widok w poprzek hali.","Oś hali i rytm podpór.")}
{pair("DDC3-control","Stoiska pod kratownicą.","Dłuższe blaty i skrzynki. Sprawdzono 140 punktów na 28 stołach.")}</section>
<section><small>02 / PAWILONY</small><h2>Przy ladzie</h2>
<p>Trzy zbliżenia pokazują układ półek i wyposażenie kiosków. Dla każdego szyldu sprawdzono 11 linii widzenia między słupami.</p>
{pair("E424-detail","Wcześniejszy stan pawilonu.","Wiązki ziół na drążku i opisane słoiki.")}
{pair("E3B3-detail","Słup na pierwszym planie.","Widok z alejki na stoisko z ziołami.")}
{pair("E2B5-detail","Roleta przy stoisku.","Doniczki na półkach i drewniane zaplecze lady.")}</section>
<section><small>03 / ULICA ŻYDOWSKA</small><h2>Drzwi, okna i schody</h2>
<p>W dwóch elewacjach pomiar geometrii siedmiu wnęk dał głębokości od {low} do {high} cm. Są to wymiary modelu w grze.</p>
{pair("DDB2-detail","Drzwi pod numerem 3.","Stopnie, krata okienna i dwa wejścia.","sectorAdditionalAT")}
{pair("DDE6-detail","Kraty od ulicy.","Nadświetle i podziały okien.","sectorFixAT")}</section>
<section><small>04 / DOM HANDLOWY ŚWIT</small><h2>Ślady na śniegu</h2>
<p>Na podjeździe sprawdzono 85 punktów nawierzchni. Materiał korzysta z tej samej tekstury śniegu co sąsiedni plac.</p>
{pair("DE03-control","Podjazd przed zmianą materiału.","Przejście między asfaltem a śniegiem.","yardW660C37")}</section>
<footer>Wersja robocza. Pomiary geometrii nie rozstrzygają o podobieństwie budynków do pierwowzorów.
Pozostało {edges["total"]} krawędzi bez bezpośredniego potwierdzenia w podstawowym pomiarze.
<p>SHA-256 pliku PCK<br><code>{current["pck"]}</code></p></footer>"""
    html=finish(html,16)
    path=target/f"TarnowWalk-{tag}-Burek.html"
    with path.open("x",encoding="utf-8") as file:file.write(html)
    print(path.name,digest(path))


if __name__=="__main__":
    build(*sys.argv[1:])
