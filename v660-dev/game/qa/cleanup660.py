r"""Tarnow Walk 6.6. Preview by default. Run with Python 3.11+.

python -B qa/cleanup660.py
python -B qa/cleanup660.py --ask
python -B qa/cleanup660.py --packages "D:\Gry" --ask

Standalone: save next to your downloaded Windows ZIPs. Run
python cleanup660.py to preview, then python cleanup660.py --ask.
Three newest complete releases stay. Type USUN to confirm.

Only old, individually verified audit views OR numbered Windows ZIPs.
Never delete a directory. The hash list is evidence, not a backup.
"""
import argparse
import csv
import hashlib
import json
import re
import stat
import sys
import zipfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
VIEWS = ("front", "left", "right", "detail", "control")
FRONT = re.compile(r"([A-Za-z0-9_-]+)-front\.jpg")
LABEL = re.compile(r"(?:Rynek|sector|district|outer|streets)[A-Za-z0-9]+")
PACKAGE = re.compile(r"TarnowWalk-6\.6\.0-dev-W660C([0-9]+)-Windows-x64\.zip")


def check(path, directory=False):
    s = path.lstat()
    kind = stat.S_ISDIR if directory else stat.S_ISREG
    if (not kind(s.st_mode) or getattr(s, "st_file_attributes", 0) & 1024
            or (not directory and s.st_nlink != 1)):
        raise ValueError(f"Nietypowy plik lub dowiazanie: {path}")
    return s.st_size, s.st_mtime_ns, s.st_dev, s.st_ino


def digest(path):
    with path.open("rb") as stream:
        return hashlib.file_digest(stream, "sha256").hexdigest()


def read(path):
    check(path)
    return json.loads(path.read_bytes())


def order(tag):
    # Project sequence ... X2, Y2, Z2, AB, AC3, AD ...
    letters, number = re.fullmatch(r"([A-Z]+)([0-9]*)", tag).groups()
    return len(letters), letters, int(number or 0)


def complete_sets(folder, record, skip):
    """Only intact, five-angle sets listed by the audit for this exact PCK."""
    check(folder, True)
    views = folder / "views"
    check(views, True)
    check(folder / "pck.sha256")
    if (folder / "pck.sha256").read_text("utf-8-sig").strip().lower() != record["pck"]:
        print("Pomijam, inna wersja:", folder.name)
        return
    hashes = record.get("captures", {})
    if not isinstance(hashes, dict):
        return
    for front in sorted(views.glob("*-front.jpg")):
        match = FRONT.fullmatch(front.name)
        if not match or match[1] in skip:
            continue
        key = match[1]
        files = {}
        for angle in VIEWS:
            path = views / f"{key}-{angle}.jpg"
            if path.name not in hashes or not path.is_file():
                break
            stamp = check(path)
            if not stamp[0] or digest(path) != hashes[path.name]:
                print("Pomijam zestaw, zmieniony kadr:", path)
                break
            files[path] = (stamp, hashes[path.name])
        else:
            yield key, files


def audit_plan(root, keep):
    qa = root / "qa"
    docs = root / "game/docs/v660"
    for folder in (root, qa, root / "game", docs.parent, docs):
        check(folder, True)
    report = docs / "validation_results.json"
    state = read(report)["local_building_campaign"]
    current = state["tag"]
    if not re.fullmatch("[A-Z]+[0-9]*", current):
        raise ValueError("Nieznany etap audytu")
    versions = {}
    for cert in docs.glob("evidence-Rynek*.json"):
        tag = cert.stem[len("evidence-Rynek"):]
        if re.fullmatch("[A-Z]+[0-9]*", tag) and order(tag) <= order(current):
            sha = read(cert)["pck"]
            if not re.fullmatch("[a-f0-9]{64}", sha):
                raise ValueError(f"Bledny identyfikator: {cert}")
            versions[tag] = sha
    if versions.get(current) != state["pck"] or not state["groups"]:
        raise ValueError("Raport nie zgadza sie z pakietem gry")
    tags = sorted(versions, key=order, reverse=True)
    protected = {versions[t] for t in tags[:keep]}
    print("Zachowuje audyty:", ", ".join(tags[:keep]), "oraz nowsze i nierozpoznane.")
    scores = docs / "visual_scores.csv"
    check(scores)
    with scores.open(encoding="utf-8-sig", newline="") as stream:
        passed = {(row["etap"], row["id"]) for row in csv.DictReader(stream)
                  if row["status"] in ("PASS", "APPROXIMATE PASS")}
    replacements = {}
    for label in state["groups"]:
        if not LABEL.fullmatch(label):
            raise ValueError(f"Nieznana grupa: {label}")
        cert = read(docs / f"evidence-{label}.json")
        if cert["pck"] != state["pck"]:
            raise ValueError(f"Niezgodny raport: {label}")
        for key, _ in complete_sets(qa / label, cert, set()):
            replacements[key] = label
    print("Potwierdzone komplety nowszych kadrow:", len(replacements))
    batches = {}
    for cert in sorted(docs.glob("evidence-*.json")):
        label = cert.stem[len("evidence-"):]
        if not LABEL.fullmatch(label):
            continue
        if label in state["groups"]:
            continue
        folder = qa / label
        views = folder / "views"
        if not views.is_dir():
            continue
        record = read(cert)
        sha = record.get("pck")
        if sha in protected or not any(label.endswith(t) and versions[t] == sha for t in tags[keep:]):
            continue
        preserve = {key for batch, key in passed if batch == label}
        decision = docs / f"acceptance-{label}.json"
        if decision.exists():
            preserve.update(row["id"] for row in read(decision)["buildings"])
        selected = {}
        for key, files in complete_sets(folder, record, preserve):
            if key in replacements:
                for path, (stamp, digest_hex) in files.items():
                    selected[path] = (stamp, f"{digest_hex.upper()} newer {replacements[key]}")
        if selected:
            batches[folder] = selected
    return batches


def package_plan(folder, keep):
    check(folder, True)
    if folder.resolve() != folder:
        raise ValueError("Wskaz rzeczywisty katalog bez dowiazan")
    versions = {}
    for path in folder.iterdir():
        match = PACKAGE.fullmatch(path.name)
        if not match:
            continue
        number = int(match[1])
        if number in versions:
            raise ValueError(f"Niejednoznaczny numer paczki: {number}")
        versions[number] = path
    ordered = [versions[n] for n in sorted(versions, reverse=True)]
    batches = {}
    for index, path in enumerate(ordered):
        stamp = check(path)
        # Refuse to retire a working build on the strength of a partial download.
        with zipfile.ZipFile(path) as archive:
            names = archive.namelist()
            for name in ("TarnowWalk.exe", "TarnowWalk.pck"):
                if names.count(name) != 1 or not archive.getinfo(name).file_size:
                    raise ValueError(f"Brak plikow gry: {path}")
            if archive.testzip() is not None:
                raise ValueError(f"Uszkodzona paczka: {path}")
        if index < keep:
            print("Zachowuje:", path.name)
        else:
            batches[path] = {path: (stamp, digest(path))}
    return batches


def archive_hashes(folder, files):
    lines = "".join(f"{p.name} {info}\n" for p, (_, info) in files.items())
    code = hashlib.sha256(lines.encode()).hexdigest()[:16]
    marker = folder / f"archived-retests-{code}.txt"
    if marker.exists():
        check(marker)
        if marker.read_text("utf-8-sig") != lines:
            raise ValueError(f"Niezgodny spis kadrow: {marker}")
    else:
        with marker.open("x", encoding="utf-8") as out:
            out.write(lines)


def run(args, root=ROOT):
    if args.keep < 1:
        raise ValueError("Zachowaj przynajmniej jedna wersje")
    packages = args.packages
    folder = packages.absolute() if packages else root / "qa"
    print("Katalog:", folder, flush=True)
    plan = package_plan(folder, args.keep) if packages else audit_plan(root, args.keep)
    total = count = 0
    for group, files in plan.items():
        size = sum(stamp[0] for stamp, _ in files.values())
        total += size
        count += len(files)
        print(f"{group.name:32} {len(files):4} plikow  {size/2**20:8.1f} MiB")
    print(f"Do usuniecia: {count} plikow, {total/2**30:.2f} GiB ({total/1e9:.2f} GB).")
    if not count or not args.ask:
        print("Podglad. Nic nie usunieto.")
        return
    if not packages:
        print("Zostana raporty i sumy kontrolne. Nie zastapia one zdjec.")
    if input("Aby trwale usunac wymienione pliki, wpisz USUN: ").strip() != "USUN":
        print("Anulowano.")
        return
    # Do not silently include new files or rely on a stale preview.
    again = package_plan(folder, args.keep) if packages else audit_plan(root, args.keep)
    if plan != again:
        raise ValueError("Plan zmienil sie od podgladu. Uruchom ponownie.")
    removed = 0
    for group, files in plan.items():
        check(folder, True)
        if not packages:
            check(group, True)
            check(group / "views", True)
            archive_hashes(group, files)
        for path, (stamp, _) in files.items():
            if check(path) != stamp:
                raise ValueError(f"Plik zmienil sie: {path}")
            path.unlink()
            removed += stamp[0]
    print(f"Usunieto {count} plikow ({removed/2**30:.2f} GiB).")


def default_packages(here):
    # Only the project copy manages QA captures. A downloaded copy must
    # never traverse out of its own folder looking for a project.
    if here.name=="qa" and here.parent.name=="game" and (here.parent/"build660.py").is_file():
        return None
    return here


def main():
    parser = argparse.ArgumentParser(description="Porzadki w Tarnow Walk 6.6. Domyslnie podglad.")
    parser.add_argument("--keep", type=int, default=3, help="ile ostatnich wersji zachowac (domyslnie 3)")
    parser.add_argument("--ask", action="store_true", help="zapytaj o trwale usuniecie po podgladzie")
    parser.add_argument("--packages", type=Path, default=default_packages(HERE),
                        help="tylko numerowane ZIP-y Windows W660C w tym folderze. Samodzielna kopia sprawdza katalog skryptu")
    try:
        run(parser.parse_args())
    except (OSError, ValueError, KeyError, zipfile.BadZipFile, RuntimeError, EOFError) as error:
        sys.exit(f"Przerwano: {error}")


if __name__ == "__main__":
    main()
