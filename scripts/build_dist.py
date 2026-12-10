"""Build the versioned release ZIP for WhereYouAtDawg."""

import re
from pathlib import Path
from tempfile import TemporaryDirectory
from zipfile import ZIP_DEFLATED, ZipFile


def build_dist():
    repo = Path(__file__).resolve().parents[1]
    addon = repo / "WhereYouAtDawg"
    toc = addon / f"{addon.name}.toc"
    versions = re.findall(
        r"^##[ \t]*Version[ \t]*:[ \t]*([^\r\n]*)",
        toc.read_text(encoding="utf-8-sig"),
        flags=re.IGNORECASE | re.MULTILINE,
    )
    version = versions[0].strip() if len(versions) == 1 else ""
    if not re.fullmatch(r"[0-9][A-Za-z0-9]*(?:[._+-][A-Za-z0-9]+)*", version):
        raise ValueError(f"{toc.name} must contain exactly one valid ## Version value")

    os_metadata = {".DS_Store", "Desktop.ini", "Thumbs.db"}
    release_files = {
        path.relative_to(addon).as_posix(): path
        for path in addon.rglob("*")
        if path.is_file() and path.name not in os_metadata
    }
    for name in ("README.md", "CHANGELOG.md", "LICENSE", "assets/wuad-description.png"):
        release_files[name] = repo / name

    output = repo / "dist" / f"{addon.name}-{version}.zip"
    output.parent.mkdir(exist_ok=True)
    with TemporaryDirectory(dir=output.parent) as temp_dir:
        temporary_zip = Path(temp_dir) / output.name
        with ZipFile(temporary_zip, "w", compression=ZIP_DEFLATED) as archive:
            for name, path in sorted(release_files.items()):
                archive.write(path, f"{addon.name}/{name}")
        temporary_zip.replace(output)

    return output.relative_to(repo).as_posix()


if __name__ == "__main__":
    try:
        print(f"Built {build_dist()}")
    except (OSError, ValueError) as error:
        raise SystemExit(f"Build failed: {error}") from None
