from pathlib import Path
import shutil,json
def museum(root):
    here=Path(__file__).parent
    dst=root/'v660'
    script=dst/'motion_pavement.gd'
    text=script.read_text(encoding="utf-8")
    mark='\tprint("MARKET_APRON '
    assert mark in text
    if 'motion_academy' in text:
        text=text.replace('\tpreload("res://v660/motion_academy.gd").new().build(city)\n','')
    shutil.copy2(here/'motion_academy.gd',dst/'motion_academy.gd')
    script.write_text(text.replace(mark,'\tpreload("res://v660/motion_academy.gd").new().build(city)\n'+mark),encoding="utf-8")
    shutil.copy2(here/'motion_books.gd',dst/'motion_books.gd')
    overlay=['v660/motion_pavement.gd','v660/motion_academy.gd','v660/motion_books.gd']
    if (here/'motion_canons.gd').is_file():
        for name in ('motion_canons.gd','canons.json'):
            shutil.copy2(here/name,dst/name)
            overlay.append('v660/'+name)
        script=dst/'motion_academy.gd'
        text=script.read_text(encoding="utf-8")
        text=text.replace('\t_rooms()\n','\t_rooms()\n\tpreload("res://v660/motion_canons.gd").new().build(self)\n')
        if (here/'motion_curia.gd').is_file():
            for name in ('motion_curia.gd','curia.json'):
                shutil.copy2(here/name,dst/name)
                overlay.append('v660/'+name)
            call='\tpreload("res://v660/motion_canons.gd").new().build(self)\n'
            assert call in text
            text=text.replace(call,call+'\tpreload("res://v660/motion_curia.gd").new().install(self)\n')
        script.write_text(text,encoding="utf-8")
    if (here/'motion_grand.gd').is_file():
        shutil.copy2(here/'motion_grand.gd',dst/'motion_grand.gd')
        script=dst/'motion_bollards.gd'
        text=script.read_text(encoding="utf-8")
        mark='\tpreload("res://v660/motion_pavement.gd").build(world,city)'
        call='\tpreload("res://v660/motion_grand.gd").new().build(city)\n'
        assert mark in text
        script.write_text(text.replace(call,'').replace(mark,call+mark),encoding="utf-8")
        wing=dst/'west.gd'
        raw=wing.read_bytes()
        first=b'wing(Vector2(208.188,-39.699),Vector2(204.949,-38.623),6.1297,false)'
        flipped=b'wing(Vector2(204.949,-38.623),Vector2(208.188,-39.699),6.1297,false)'
        assert raw.count(first)+raw.count(flipped)==1
        wing.write_bytes(raw.replace(first,flipped))
        overlay.append('v660/west.gd')
        sign=dst/'signs.json'
        prev=json.loads(sign.read_bytes())
        row=next(row for row in prev if row[:2]==['1838193579',-1])
        assert row[2:4] in ([226.956,42.45],[228.81,42.152])
        row[2:4]=[228.81,42.152]
        sign.write_text(json.dumps(prev),encoding='utf-8')
        overlay.extend(['v660/motion_bollards.gd','v660/motion_grand.gd','v660/signs.json'])
    return overlay

def proposal(root):
    here=Path(__file__).parent
    dst=root/'v660'
    script=dst/'motion_bollards.gd'
    text=script.read_text(encoding="utf-8")
    mark='\tprint("CITY_JOIN '
    assert mark in text and 'motion_pavement' not in text
    shutil.copy2(here/'motion_pavement.gd',dst/'motion_pavement.gd')
    script.write_text(text.replace(mark,'\tpreload("res://v660/motion_pavement.gd").build(world,city)\n'+mark),encoding="utf-8")
    shutil.copy2(here/"motion_books.gd",dst/"motion_books.gd")
    return ["v660/motion_books.gd",'v660/motion_bollards.gd','v660/motion_pavement.gd']
