"""Catch a local declared twice in overlapping GDScript scopes before export.

This is a small lint check, not a GDScript parser. Skip multiline literals
and anonymous functions instead of guessing at their scope.
"""
import re
from pathlib import Path


LOCAL=re.compile(r"(?:var|const)\s+([A-Za-z_]\w*)")


def conflicts(text):
    variables=[]
    skip=None
    for line,raw in enumerate(text.splitlines(),1):
        body=raw.lstrip()
        if not body or body.startswith("#"):continue
        depth=len(raw)-len(body)
        if skip is not None:
            if depth>skip:continue
            skip=None
        if not depth:
            variables.clear()
            # Simple parameter lists only. Do not split array, dictionary,
            # string or constructor defaults on their internal commas.
            sig=re.match(r"(?:static\s+)?func\s+\w+\s*\(([\w\s,:=.\-]*)\)",body)
            if sig:
                for arg in sig[1].split(","):
                    param=re.match(r"\s*([A-Za-z_]\w*)",arg)
                    if param:variables.append((0,param[1],line))
            continue
        while variables and variables[-1][0]>depth: variables.pop()
        if "func(" in body or "func (" in body:
            skip=depth
        name=LOCAL.match(body)
        if not name:continue
        key=name.group(1)
        for _,previous,first in variables:
            if key==previous:yield key,first,line
        variables.append((depth,key,line))


def check(source):
    errors=[]
    for path in sorted((source/"v660").rglob("*.gd")):
        code=path.read_text("utf-8-sig")
        for quote in (chr(34)*3,chr(39)*3):
            code=re.sub(quote+'.*?'+quote,lambda m:chr(10)*m[0].count(chr(10)),code,flags=re.S)
        for key,first,line in conflicts(code):
            errors.append(f"{path.name}:{line} duplicate local {key} (first at {first})")
    if errors:raise ValueError("\n".join(errors))


if __name__=="__main__":
    import sys
    check(Path(sys.argv[1]) if len(sys.argv)>1 else Path(__file__).resolve().parents[1])
