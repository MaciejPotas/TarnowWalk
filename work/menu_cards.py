"""Print the two street menu cards into an atlas for the DB25 notice case."""
from io import BytesIO
from pathlib import Path
from PIL import Image, ImageDraw, ImageFont


def menu_atlas():
    # https://kudelski.pl/menu/ and https://kudelski.pl/. No dated prices
    # or photos. The layout and the selection of entries are illustrative.
    font_dir = Path("/usr/share/fonts/truetype/liberation")
    atlas = Image.new("RGB", (512, 1152), "#f7edd1")
    ink = "#382625"
    ruby = "#70282a"
    gold = "#af8349"
    pen = ImageDraw.Draw(atlas)
    for page, (heading, sub, rows) in enumerate((
        ("Tatrzańska", "RESTAURACJA", ("Zupa dnia", "Przystawki", "Dania z ryb", "Sałatki")),
        ("Kudelski", "CUKIERNIA", ("Kremówka", "Sernik", "Kawa", "Desery")),
    )):
        top = page * 576
        pen.rectangle((17, top+17, 494, top+558), outline=gold, width=3)
        pen.rectangle((24, top+24, 487, top+551), outline=gold, width=1)

        def line(y, text, family, size, colour):
            face = ImageFont.truetype(str(font_dir / ("Liberation" + family + ".ttf")), size)
            if pen.textlength(text, font=face) > 444:
                raise ValueError(f"Menu label too wide: {text}")
            pen.text((256, top+y), text, anchor="mm", font=face, fill=colour)

        line(61, sub, "Sans-Bold", 27, ruby)
        line(123, heading, "Serif-BoldItalic", 75, ruby)
        for y in (178, 482):
            pen.line((72, top+y, 440, top+y), fill=gold, width=3)
            pen.polygon([(244, top+y), (256, top+y-9), (268, top+y), (256, top+y+9)], fill=ruby)
        for index, name in enumerate(rows):
            line(219 + 69*index, name, "Serif-Regular", 54, ink)
        line(518, "Krakowska 1  •  Tarnów", "Serif-Italic", 30, ink)
    payload = BytesIO()
    atlas.save(payload, format="PNG")
    return payload.getvalue()
