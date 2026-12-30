"""Build or verify the install ZIP: the main addon and one folder per class."""
import argparse
from pathlib import Path
from zipfile import ZipFile, ZipInfo, ZIP_DEFLATED

ROOT = Path(__file__).resolve().parents[1]
MAIN = "DPSPilot"
MEDIA = ("icon", "dot", "ring", "screw", "knob", "lamp", "lever", "power", "pointer", "glass")
FONTS = ("Head.ttf", "Body.ttf", "OFL-Barlow.txt")
EXTRA = {MAIN: ("Bindings.xml", *(f"Media/{name}.tga" for name in MEDIA), *(f"Media/Fonts/{name}" for name in FONTS))}
SHARED = ("LICENSE", "DATA_SOURCES.md", "ThirdParty/WoWSims-LICENSE.txt")
# only these get Unix line ends; pictures and fonts go in byte for byte
TEXT = (".lua", ".toc", ".xml", ".txt", ".md")


def folders():
    return sorted(path.name for path in ROOT.iterdir() if (path / (path.name + ".toc")).is_file())


def files(folder):
    toc = ROOT / folder / (folder + ".toc")
    names = [line.strip().replace("\\", "/") for line in toc.read_text(encoding="utf-8").splitlines()
             if line.strip() and not line.startswith("#")]
    names += [toc.name, *EXTRA.get(folder, ("LICENSE-WoWSims.txt",))]
    return {name: ROOT / folder / name for name in names}


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--check", action="store_true")
    args = parser.parse_args()
    lines = (ROOT / MAIN / (MAIN + ".toc")).read_text(encoding="utf-8").splitlines()
    version = next(line.split(":", 1)[1].strip() for line in lines if line.startswith("## Version:"))
    entries = {}
    for folder in folders():
        toc = (ROOT / folder / (folder + ".toc")).read_text(encoding="utf-8")
        assert f"## Version: {version}" in toc, f"{folder} has another version"
        for name, path in files(folder).items():
            data = path.read_bytes()
            if path.suffix in TEXT:
                data = data.replace(b"\r\n", b"\n")
            entries[f"{folder}/{name}"] = data
    for name in SHARED:
        entries[f"{MAIN}/{name}"] = (ROOT / name).read_bytes().replace(b"\r\n", b"\n")
    dist = ROOT / "dist"
    archive = dist / f"DPSPilot-{version}.zip"
    if not args.check:
        dist.mkdir(exist_ok=True)
        with ZipFile(archive, "w", compression=ZIP_DEFLATED) as output:
            for name, data in sorted(entries.items()):
                info = ZipInfo(name, (2026, 12, 30, 0, 0, 0))
                info.compress_type = ZIP_DEFLATED
                info.external_attr = 0o644 << 16
                output.writestr(info, data)
    with ZipFile(archive) as output:
        assert output.testzip() is None
        assert set(output.namelist()) == set(entries)
        for name, data in entries.items():
            assert output.read(name) == data, name
        for name in output.namelist():
            if not name.endswith(TEXT) and name not in {f"{MAIN}/LICENSE"}:
                assert output.read(name) == (ROOT / name).read_bytes(), f"{name} differs from the file on disk"
    print(f"PASS: {archive.name}, {len(entries)} files in {len(folders())} folders match the source")


if __name__ == "__main__":
    main()
