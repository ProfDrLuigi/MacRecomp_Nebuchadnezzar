#!/usr/bin/env python3
"""Package the verified Nebuchadnezzar runtime without the player's game files."""
import argparse
import hashlib
import json
from pathlib import Path
import plistlib
import shutil
import subprocess
import tempfile

DEV = Path(__file__).resolve().parent
PINS = json.loads((DEV / "pins.json").read_text())
PROFILE = json.loads((DEV / "profile.json").read_text())


def run(*args):
    subprocess.run(args, check=True)


def checked(source, digest):
    if source.is_symlink() or hashlib.sha256(source.read_bytes()).hexdigest() != digest:
        raise ValueError(f"Unexpected file: {source.name}")
    return source


def copy(source, destination, digest):
    shutil.copy2(checked(source, digest), destination)


def add_runtime(source, tools, contents):
    run("codesign", "--verify", "--deep", "--strict", source)
    src = source / "Contents"
    resources = src / "Resources"
    output = contents / "Resources"
    manifest = json.loads(checked(resources / "BuildManifest.json", PINS["manifest"]).read_bytes())
    images = [{k: row[k] for k in ("name", "sha256")} for row in PROFILE["images"]]
    if (manifest["images"] != images or manifest["game_version"] != PROFILE["game_version"]
            or manifest["bundled_runtime_sha256"] != PINS["host"]):
        raise ValueError("Unexpected game build")
    copy(src / "MacOS/game-arm64", contents / "MacOS/game-arm64", PINS["host"])
    copy(resources / "AppIcon.icns", output / "AppIcon.icns", PINS["icon"])
    for name, digest in PINS["frameworks"].items():
        copy(src / "Frameworks" / name, contents / "Frameworks" / name, digest)
    shutil.copytree(resources / "Licenses", output / "Licenses")
    shutil.copy2(resources / "allegro5.cfg", output)
    copy(tools / "innoextract", contents / "MacOS/innoextract", PINS["innoextract"])
    for name in ("Innoextract LICENSE.txt", "Boost LICENSE.txt", "XZ COPYING.txt", "XZ liblzma LICENSE.txt"):
        shutil.copy2(tools / name, output / "Licenses" / name)
    # The import catalog contains only relative paths and hashes. The original
    # manifest also contains private build paths and is kept out of the app.
    base = {}
    addon = {}
    helpers = {}
    for image in PROFILE["images"]:
        name = image["name"]
        if image["source"] == "system":
            helpers[name] = image["sha256"]
            copy(resources / "GameData/binary/win" / name, output / "Runtime" / name, helpers[name])
        else:
            base["binary/win/" + name] = image["sha256"]
    for name, digest in PINS["metadata"].items():
        target = addon if name.startswith("goggame-1288253547.") else base
        target[name] = digest
    for asset in manifest["assets"]:
        name = asset["path"]
        target = addon if name.startswith("data/mods/dlc_sargon/") else base
        target[name] = asset["sha256"]
    catalog = {"game_version": PROFILE["game_version"], "base": base, "addon": addon, "helpers": helpers}
    (output / "Catalog.json").write_text(json.dumps(catalog, separators=(",", ":"), ensure_ascii=False))
    print(f"Catalog: {len(base)} base files, {len(addon)} Sargon files, {len(helpers)} system libraries")


def main():
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--local-app", type=Path, required=True)
    parser.add_argument("--installer-tools", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    args = parser.parse_args()
    output = args.output.absolute()
    if output.exists() or output.suffix != ".app":
        parser.error("Provide a new .app output path")
    output.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.TemporaryDirectory(dir=output.parent) as temp:
        app = Path(temp) / "Nebuchadnezzar.app"
        contents = app / "Contents"
        for name in ("MacOS", "Frameworks", "Resources/Runtime"):
            (contents / name).mkdir(parents=True)
        add_runtime(args.local_app.resolve(strict=True), args.installer_tools, contents)
        info = {
            "CFBundleIdentifier": "org.pcnative.nebuchadnezzar.wrapper",
            "CFBundleName": "Nebuchadnezzar", "CFBundleDisplayName": "Nebuchadnezzar",
            "CFBundleExecutable": "Nebuchadnezzar", "CFBundlePackageType": "APPL",
            "CFBundleIconFile": "AppIcon.icns", "CFBundleShortVersionString": "1.0.0",
            "CFBundleVersion": "1", "LSMinimumSystemVersion": "26.6",
            "LSApplicationCategoryType": "public.app-category.games", "NSHighResolutionCapable": True,
            "PCNativeGameVersion": PROFILE["game_version"], "CFBundleDevelopmentRegion": "en"
        }
        (contents / "Info.plist").write_bytes(plistlib.dumps(info))
        run("xcrun", "clang", "-arch", "arm64", "-fobjc-arc", "-mmacosx-version-min=26.6", "-O2",
            "-Wall", "-Wextra", "-Wno-deprecated-declarations", "-Wno-unused-parameter",
            "-framework", "AppKit", "-framework", "UniformTypeIdentifiers",
            DEV / "launcher.m", DEV / "import.m", DEV / "picker.m", "-o", contents / "MacOS/Nebuchadnezzar")
        run("codesign", "--force", "--sign", "-", app)
        run("codesign", "--verify", "--deep", "--strict", app)
        app.rename(output)
    print(output)


if __name__ == "__main__":
    main()
