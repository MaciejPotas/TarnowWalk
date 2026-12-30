"""Build an offline comparison from unmodified AT and development captures."""
from base64 import b64encode
from pathlib import Path
import json
import re
import sys
from buildings import digest, game, qa, verify


CASES = (
    ("11F6-right", "Kościół św. Maksymiliana Kolbego",
     "Niski budynek z oknami zastąpiła bryła z krzyżem, ukośnym przeszkleniem i schodami. Od strony Bema widać rytm wnęk."),
    ("11FA-front", "Klasztor Urszulanek",
     "Zniknęły balkony i wejście w środku elewacji. Okna na parterze mają kraty, a dwie wyższe kondygnacje oddziela gzyms."),
    ("DABC-front", "Goldhammera",
     "Nad bramą pojawił się kamienny balkon. Na wyższych piętrach widać obramowania okien i podziały elewacji."),
    ("twB24a-right", "Bernardyńska 24",
     "Ceglana apsyda ma wieloboczne zamknięcie i wysokie wnęki. Wysokość oraz granica obu brył pozostają szacunkowe."),
    ("D88B-detail", "Katedralna 4",
     "Po usunięciu drugiego napisu nad witrynami pozostał jeden szyld. Piesi w grze poruszają się niezależnie od kamery."),
    ("twF06w-detail", "Oficyna od podwórza",
     "W ujęciu szczegółowym kamera pokazuje teraz drzwi z przeszklonym nadświetlem. To rekonstrukcja przybliżona. Próg wynosi 70 punktów. Ocena jest jeszcze otwarta."),
)


def build(tag="W660C08"):
    verify(re.fullmatch(r"W660C\d+",tag),"version")
    evidence = json.loads((game/f"docs/v660/evidence-yard{tag}.json").read_bytes())
    verify(evidence["tag"]==tag,tag)
    version=tag[4:]
    cases=CASES
    before="AT"
    if tag=="W660C26":
        before="C23"
        previous=json.loads((game/"docs/v660/evidence-yardW660C23.json").read_bytes())
        arcade=evidence["approach"]["tertil"]
        verify(arcade["finish"]["slab_samples"]==639 and arcade["return_wall"]["casts"]==65
               and evidence["approach"]["passage"]["through_rays"]==1680,"Pasaż Tertila")
        cases=(
            ("D888-control","Brama od placu Kazimierza Wielkiego","Trzy podwieszane latarnie oświetlają zachodnie przejście. Nad głowami pieszych widać podziały stropu. Położenie lamp jest szacunkowe."),
            ("D889-left","Pas ciemnej kostki","Na środku dziedzińca widać teraz płytki i pas drobniejszej kostki. Na 639 stanowiskach sprawdzono, czy starszy bruk nie zasłania nowej powierzchni."),
            ("D889-right","Widok spod szklanego łącznika","Po prawej stronie kadru porównaj nawierzchnię pod arkadą. W trzech rzędach po 93 punkty sprawdzono podparcie gracza. W głównej osi pasażu najwęższy zmierzony przekrój ma 3,24 m."),
            ("D887-control","Narożnik przy Rynku 4","W lewej części poprzedniego ujęcia przez szczelinę było widać śnieg za ścianą. Na styku ściany i podcienia dodano brakujące wypełnienie. W 65 punktach porównano położenie widocznej ściany z jej kolizją."),
        )
    elif tag=="W660C22":
        before="C18"
        previous=json.loads((game/"docs/v660/evidence-yardW660C18.json").read_bytes())
        verify(evidence["approach"]["stop"]["free_runs"]==21 and evidence["approach"]["ticket"]["casts"]==204,"measurements")
        cases=(
            ("osm-1570125472-right","Krakowska 48 - kasa biletowa","W miejscu żółtego pawilonu stoi kasa z drewnianą okładziną. Układ przeszkleń i drzwi pochodzi ze zdjęcia miasta. Wyposażenie wnętrza jest stylizowane."),
            ("osm-1570125472-control","Krakowska - Planty","Szersze ujęcie pokazuje dojście do kasy i przeszkloną wiatę. Położenie wiaty względem kasy jest szacunkowe. Test wykazał 21 drożnych przejść na siedmiu trasach."),
            ("osm-1570125472-detail","Drzwi od strony parku","Przez szybę widać ladę i krzesło. Sprawdzono cztery ściany w 204 punktach i podłoże przy wejściu w 15 miejscach."),
            ("DE05-right","Przejście przy niskim dachu","Kamera patrzy wzdłuż ściany. Jej górna krawędź leży od 1,03 do 1,17 m nad ziemią. Promienie na wysokości 1,41 m biegły nad nią. Niższe pomiary potwierdziły obecność ściany."),
            ("osm-221182652-control","Krakowska 20 - podwórze","Widok od środka zamiast powtórzenia frontu. Dane o wschodnim skrzydle są rozbieżne. Na badanym fragmencie modelu żadna z 49 próbek nie trafiła w dach."),
            ("osm-1034601500-control","Narożnik przy Bema","Widok z góry pokazuje miejsce styku dwóch budynków. W 11 z 49 punktów nad małym obrysem wykryto fragment istniejącej geometrii. Oba podwórza wymagają dalszego sprawdzenia."),
        )
    elif tag=="W660C15":
        before="C14"
        previous=json.loads((game/"docs/v660/evidence-yardW660C14.json").read_bytes())
        cases=(
            ("D72C-left","Kapitulna - przerwa w pierzei","Między czerwonym budynkiem i numerem 11 pojawiła się brakująca bryła. Archiwalna mapa OSM wskazuje tu adres Kapitulna 13. Obrys i wysokości pochodzą z modelu pomiarowego. Rozmieszczenie okien i drzwi wymaga potwierdzenia na zdjęciu."),
            ("D760-front","Mościckiego 8 - od ulicy","Ten sam widok po przeniesieniu budynku o 2,08 m w górę do poziomu obecnego terenu. W C14 część parteru była pod ziemią. Rytm okien pozostaje do weryfikacji."),
            ("D760-detail","Mościckiego 8 - dojście","W C15 kamera pokazuje boczne wejście i krótką przybudówkę. Sprawdzono teren oraz wolną przestrzeń na trzech liniach prowadzących do drzwi."),
            ("osm-221182520-detail","Zabudowa przy Malczewskiego","Kamera trafiła na stronę z wejściem. Rejestr pomiarowy i OSM różnią się przy wewnętrznej granicy od strony Krakowskiej 23. Pięć odcinków nadal wymaga wyjaśnienia."),
            ("DC6E-detail","Kapitulna - detal sąsiada","Kamera została podniesiona, aby pokazać nowe płyciny i profilowane daszki nad oknami."),
            ("E154-control","Rynek 14 - podwórze","Wyższe stanowisko pozwala lepiej zobaczyć dach oficyny. Oba ujęcia pokazują tę samą geometrię."),
        )
    elif tag=="W660C14":
        before="C13"
        previous=json.loads((game/"docs/v660/evidence-yardW660C13.json").read_bytes())
        cases=(
            ("DDB4-detail","Rynek 15 - witryna jubilera","Nowy kadr pokazuje lewą witrynę. Za szybą i kratą widać oświetlone ekspozytory, wisiorki i pierścionki. Układ wyrobów jest stylizowany."),
            ("E154-detail","Rynek 14 - podcienia","W pasie nad wejściami pojawiły się drobne romby z metalowymi rozetami. Dolna krawędź kraty pozostała na tej samej wysokości."),
            ("D7CE-front","Rynek 21 - muzeum","Zmniejszono kontrast boniowania na piętrze. Pod zwieńczeniem pojawił się rząd kamiennych ząbków."),
            ("D7CE-detail","Rynek 21 - okna pod podcieniem","Zbliżenie pokazuje parapety, obramowania i kraty. W grze sprawdzono prześwit wzdłuż obu arkad."),
            ("D7D1-left","Ratusz - widok z placu","W tej sesji przechodnie nie zasłonili parteru. Kamera może zaczekać na wolny kadr, a piesi nadal poruszają się po placu."),
        )
        current_only=(
            ("DDB4-control","Rynek 15","Pięć połaci nad oficyną. Rzut ma około 162 m²."),
            ("E154-control","Rynek 14","Sześć połaci nad oficyną. Rzut ma około 205 m². Dach sąsiada przesłania fragment podwórza."),
        )
    elif tag=="W660C13":
        before="C12"
        cases=(
            ("D7D1-control","Ratusz z bliska","W C13 kamienne twarze i sterczyny mają zaokrąglone profile. Rzeźby są stylizowane."),
            ("D7D1-left","Północna elewacja Ratusza","Szersze ujęcie obejmuje całą wieżę. Przechodzień przesłonił część parteru, więc ten kadr wymaga powtórzenia przed odbiorem."),
            ("D7CC-control","Rynek 19","Węższy kadr pokazuje obramowania otworów i zwieńczenie kamienicy."),
            ("DDB4-front","Rynek 15","Głębsze profile na elewacji i dodatkowe detale płycin pod oknami."),
            ("E0B4-front","Wejście od strony Basztowej","Kamerę przesunięto w stronę przejścia, żeby ograniczyć zasłanianie wejścia przez mur."),
            ("E0B4-detail","Prześwit pod budynkiem","W C13 widać oś przejścia. Test sprawdził drożność na 3 liniach w 19 przekrojach, na dwóch wysokościach."),
        )
        previous=json.loads((game/"docs/v660/evidence-yardW660C12.json").read_bytes())
    elif int(version[1:])>=9:
        cases+= (("twSZ41-front","Zaplecze z parterową oficyną",
                  "W tej przybliżonej rekonstrukcji dodano pokrycie dachu ze śniegiem, komin, rynnę i rurę spustową."),)
    blocks = []
    for i, (name, title, caption) in enumerate(cases, 1):
        if before=="AT":
            old, = qa.glob("sector*AT/views/"+name+".jpg")
        else:
            old=qa/previous["batch"]/"views"/(name+".jpg")
            verify(digest(old)==previous["captures"][old.name],name)
        new = qa/evidence["batch"]/"views"/old.name
        verify(digest(new) == evidence["captures"][new.name], name)
        figures = ""
        for label, path in (("Przed · "+before, old), ("Po · "+version, new)):
            data = b64encode(path.read_bytes()).decode("ascii")
            figures += f'<figure><figcaption>{label}</figcaption><button aria-label="Powiększ · {title} · {label}"><img alt="{title} · {label}" src="data:image/jpeg;base64,{data}"></button></figure>'
        blocks.append(f'<section><small>{i:02} / {len(cases):02} &nbsp; · &nbsp; {name}</small><h2>{title}</h2><p>{caption}</p><div>{figures}</div></section>')
    if tag=="W660C14":
        figures=""
        for name,title,caption in current_only:
            path=qa/evidence["batch"]/"views"/(name+".jpg")
            verify(digest(path)==evidence["captures"][path.name],name)
            data=b64encode(path.read_bytes()).decode("ascii")
            figures+=f'<figure><figcaption>{title} · C14</figcaption><button aria-label="Powiększ · {title}"><img alt="{title}" src="data:image/jpeg;base64,{data}"></button><p>{caption}</p></figure>'
        blocks.insert(0,'<section><small>Nowe ujęcia · C14</small><h2>Oficyny od strony podwórza</h2><p>Obrysy i dachy pochodzą z archiwalnego modelu miasta. Rozstaw okien i kolorystyka od strony podwórza są szacunkowe. W C13 kamera nie obejmowała tego miejsca.</p><div>'+figures+'</div></section>')
    html = """<!doctype html><html lang="pl"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk 3D · AT i C08</title>
<style>
*{box-sizing:border-box}body{margin:auto;padding:5vw 4vw;max-width:1760px;background:#101823;color:#f1f5fb;font:17px/1.5 system-ui}
small,figcaption{color:#8edbcf;font-size:13px;font-weight:650;letter-spacing:.08em;text-transform:uppercase}
h1,h2{font-weight:550;letter-spacing:-.03em;line-height:1.13;margin:.28em 0}
h1{font-size:clamp(35px,5vw,72px)}h2{font-size:clamp(26px,3vw,40px)}
p{max-width:76ch;color:#c3ceda;margin:.65em 0 1.2em}
section{padding:32px 0 42px;border-top:1px solid #354354}
div{display:grid;grid-template-columns:repeat(2,1fr);gap:18px}
figure{margin:0}figure:first-child figcaption{color:#b4c0d0}figcaption{margin-bottom:8px}
img,button{display:block;width:100%;border:0;background:transparent;padding:0;cursor:zoom-in}
dialog{border:none;background:#0a1019;color:white;padding:10px;max-width:99vw}
dialog::backdrop{background:#030712ee}dialog img{cursor:zoom-out;max-height:88vh;object-fit:contain}
dialog button{color:white;padding:8px;font-size:16px;cursor:pointer}
@media(max-width:800px){div{grid-template-columns:1fr}body{font-size:16px}}
</style><header><small>Tarnów Walk 3D &nbsp; / &nbsp; 6.6.0-dev &nbsp; / &nbsp; W660C08</small>
<h1>Sześć miejsc po zmianach</h1>
<p>Oryginalne ujęcia z gry w rozdzielczości 1920 × 1080. W części ujęć zmieniło się też ustawienie kamery. Kliknij zdjęcie, żeby je powiększyć.</p></header>
<main>""" + "".join(blocks) + """</main>
<dialog><img alt=""><button>Zamknij</button></dialog>
<script>
const modal=document.querySelector('dialog'),full=modal.querySelector('img');
for(const b of document.querySelectorAll('figure button')) b.onclick=()=>{
full.src=b.firstChild.src;full.alt=b.firstChild.alt;modal.showModal()};
modal.onclick=()=>modal.close()
</script></html>"""
    html=html.replace("AT i C08",before+" i "+version).replace("W660C08</small>",tag+"</small>")
    if tag=="W660C13":
        html=html.replace("Sześć miejsc po zmianach","Rynek i przejście przy Basztowej")
    if tag=="W660C14":
        html=html.replace("Sześć miejsc po zmianach","Rynek od frontu i od podwórza")
    if tag=="W660C15":
        html=html.replace("Sześć miejsc po zmianach","Kapitulna i Mościckiego")
    if tag=="W660C22":
        html=html.replace("Sześć miejsc po zmianach","Krakowska 48 i podwórza").replace("</header>",'''<p>Wersja robocza przed niezależną oceną. Materiał odniesienia obejmuje <a style="color:#8edbcf" href="https://tarnow.pl/Dla-mieszkancow/Aktualnosci/Miasto/Przerwa-techniczna-w-otwarciu-kasy-ZDiK">zdjęcie kasy</a> i <a style="color:#8edbcf" href="https://transinfo.pl/wp-content/uploads/2022/09/wezel0.jpg">zdjęcie wiaty</a>.</p></header>''')
    if tag=="W660C26":
        path=qa/evidence["batch"]/"views/D889-front.jpg"
        verify(digest(path)==evidence["captures"][path.name],path.name)
        photo=b64encode(path.read_bytes()).decode("ascii")
        html=html.replace("Sześć miejsc po zmianach","Pasaż Tertila").replace("</header>",'''<p>Od placu Kazimierza Wielkiego do Rynku. Wersja robocza przed niezależną oceną. Zobacz <a style="color:#8edbcf" href="https://photos.wikimapia.org/p/00/06/60/44/77_big.jpg">zdjęcie dziedzińca</a> oraz <a style="color:#8edbcf" href="https://www.ruszajwdroge.pl/2017/02/Tarnow-16-miejsc-ktore-warto-zobaczyc.html">zdjęcia bramy</a>.</p></header>''')
        html=html.replace("<main>",f'<main><figure style="margin-bottom:35px"><figcaption>Dziedziniec · C26</figcaption><button><img alt="Arkady i okna galerii" src="data:image/jpeg;base64,{photo}"></button></figure>')
    if len(cases)==7:
        html=html.replace("Sześć miejsc","Siedem miejsc")
    target=qa/tag/f"TarnowWalk-{tag}-Porownanie.html"
    target.write_text(html,encoding="utf-8")
    return target


if __name__=="__main__":
    print(build(*sys.argv[1:]))
