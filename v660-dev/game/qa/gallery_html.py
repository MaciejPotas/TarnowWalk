"""Offline comparison of archived game frames. Never substitutes for visual acceptance."""
from base64 import b64encode
from html import escape
from html.parser import HTMLParser
from buildings import digest,qa,verify


def gallery(receipts, title,folder="views"):
    def frame(t,key,caption):
        name=key+".jpg"
        file=qa/t/folder/name
        verify(digest(file)==receipts[t]["captures"][name],name)
        uri=b64encode(file.read_bytes()).decode()
        label=escape(caption)
        stamp=t.removeprefix("yard")
        return f'<figure><button aria-label="Powiększ widok ({stamp})"><img loading="lazy" src="data:image/jpeg;base64,{uri}" alt="{label}"></button><figcaption><strong>{stamp}</strong> {label}</figcaption></figure>'
    html="""<!doctype html><html lang="pl"><meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Tarnów Walk 3D | __TITLE__</title>
<style>
body{background:#121c24;color:#fff4e5;max-width:1220px;margin:4vw auto;padding:0 5%;font:17px/1.53 system-ui}
header,section,footer{padding:1.55em 0;border-bottom:1px solid #46515b}
h1,h2{font-weight:550;letter-spacing:-.04em;line-height:1.1;margin:.35em 0}
h1{font-size:clamp(38px,6vw,74px)}h2{font-size:clamp(27px,4vw,39px)}
strong,small{color:#ffbe83;letter-spacing:.07em;margin-right:.6em}
p{max-width:77ch;margin:.8em 0 1.4em}figure{margin:0}figcaption,footer{font-size:15px;color:#c4cfd8}
.grid{display:grid;grid-template-columns:1fr 1fr;gap:20px;margin-top:12px}
button,img{width:100%;display:block;cursor:zoom-in;border:0;padding:0;background:#121c24}figcaption{padding:10px 0}
dialog{max-width:96vw;padding:0;border:0;background:#121c24}dialog img{max-height:92vh;object-fit:contain;cursor:zoom-out}
dialog::backdrop{background:#050a10ed}code{overflow-wrap:anywhere}
@media(max-width:720px){.grid{grid-template-columns:1fr}body{font-size:16px}}
</style>""".replace("__TITLE__",escape(title))
    return frame,html


def finish(html, count):
    html+="""<dialog aria-label="Powiększone ujęcie"><button aria-label="Zamknij"><img alt=""></button></dialog>
<script>
const box=document.querySelector('dialog'), full=box.querySelector('img');
for (const pic of document.querySelectorAll('figure img')) pic.parentNode.onclick=()=>{
 full.src=pic.src;full.alt=pic.alt;box.showModal();
};
box.onclick=()=>box.close();
</script></html>"""
    HTMLParser().feed(html)
    verify(html.count("data:image/jpeg;base64,")==count,"views")
    return html
