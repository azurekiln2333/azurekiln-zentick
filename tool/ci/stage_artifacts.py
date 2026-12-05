#!/usr/bin/env python3
"""Stage only runnable bundles/packages and their provenance on hosted CI."""

import argparse
import hashlib
import json
import os
from pathlib import Path
import re
import shutil
import subprocess
import tarfile
import zipfile


def required_file(path: Path) -> Path:
    if not path.is_file() or path.stat().st_size == 0:
        raise SystemExit(f"Required build output is missing or empty: {path}")
    return path


def required_directory(path: Path) -> Path:
    if not path.is_dir() or not any(path.iterdir()):
        raise SystemExit(f"Required build directory is missing or empty: {path}")
    return path


def zip_bundle(source: Path, destination: Path) -> None:
    required_directory(source)
    with zipfile.ZipFile(destination, "w", zipfile.ZIP_DEFLATED) as archive:
        for path in sorted(source.rglob("*")):
            if path.is_file():
                archive.write(path, path.relative_to(source))


def tar_bundle(source: Path, destination: Path) -> None:
    required_directory(source)
    # Preserve executable permissions and native framework symlinks.
    with tarfile.open(destination, "w:gz", dereference=False) as archive:
        archive.add(source, arcname=source.name)


def sha256(path: Path) -> str:
    digest = hashlib.sha256()
    with path.open("rb") as stream:
        for chunk in iter(lambda: stream.read(1024 * 1024), b""):
            digest.update(chunk)
    return digest.hexdigest()


def git_revision(directory: Path) -> str:
    return subprocess.check_output(
        ["git", "-C", str(directory), "rev-parse", "HEAD"], text=True
    ).strip()


def main() -> None:
    if any(os.environ.get(key) != value for key, value in {
        "GITHUB_ACTIONS": "true", "CI": "true", "RUNNER_ENVIRONMENT": "github-hosted"
    }.items()):
        raise SystemExit("Artifact staging is restricted to GitHub-hosted Actions.")
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--platform", required=True,
                        choices=["android", "web", "linux", "windows", "macos", "ios", "ohos"])
    platform = parser.parse_args().platform
    root = Path(__file__).resolve().parents[2]
    os.chdir(root)
    version = os.environ["APP_VERSION"]
    if not re.fullmatch(r"\d+\.\d+\.\d+(?:-[A-Za-z0-9.-]+)?", version):
        raise SystemExit("APP_VERSION must be a safe semantic version.")
    source_sha = git_revision(root)
    if source_sha != os.environ["GITHUB_SHA"]:
        raise SystemExit("Checked-out source does not match this workflow's SHA.")
    output = root / "artifacts" / platform
    output.mkdir(parents=True, exist_ok=True)
    prefix = f"ZenTick-{version}"
    signing_state = "unsigned"

    if platform == "android":
        package = output / f"{prefix}-android.apk"
        shutil.copyfile(required_file(Path("build/app/outputs/flutter-apk/app-release.apk")), package)
        signing_state = "ephemeral-debug"
        packages = [package]
    elif platform == "web":
        source = Path("build/web")
        required_file(source / "index.html")
        required_file(source / "main.dart.js")
        package = output / f"{prefix}-web.zip"
        zip_bundle(source, package)
        signing_state = "not-applicable"
        packages = [package]
    elif platform == "windows":
        source = Path("build/windows/x64/runner/Release")
        required_file(source / "qfliclock.exe")
        required_file(source / "flutter_windows.dll")
        required_directory(source / "data/flutter_assets")
        package = output / f"{prefix}-windows-x64.zip"
        zip_bundle(source, package)
        packages = [package]
    elif platform == "linux":
        source = Path("build/linux/x64/release/bundle")
        required_file(source / "qfliclock")
        required_file(source / "lib/libflutter_linux_gtk.so")
        required_directory(source / "data/flutter_assets")
        package = output / f"{prefix}-linux-x64.tar.gz"
        tar_bundle(source, package)
        packages = [package]
    elif platform == "macos":
        source = Path("build/macos/Build/Products/Release/ZenTick.app")
        required_file(source / "Contents/MacOS/ZenTick")
        required_file(source / "Contents/Info.plist")
        package = output / f"{prefix}-macos.tar.gz"
        tar_bundle(source, package)
        signing_state = "ad-hoc"
        packages = [package]
    elif platform == "ios":
        source = Path("build/ios/iphoneos/Runner.app")
        required_file(source / "Runner")
        required_file(source / "Info.plist")
        package = output / f"{prefix}-ios-unsigned.tar.gz"
        tar_bundle(source, package)
        packages = [package]
    else:
        # The OHOS helper validates and stages a genuine APP and its inner HAP.
        packages = [required_file(output / f"{prefix}-ohos-arm64.{suffix}")
                    for suffix in ("hap", "app")]

    expected_names = {path.name for path in packages} | {"provenance.json", "SHA256SUMS"}
    unexpected = [path.name for path in output.iterdir() if path.name not in expected_names]
    if unexpected:
        raise SystemExit(f"Refusing to upload unexpected staging contents: {unexpected}")
    package_data = [{"file": path.name, "bytes": required_file(path).stat().st_size,
                     "sha256": sha256(path)} for path in packages]
    flutter_key = "FLUTTER_OHOS" if platform == "ohos" else "FLUTTER"
    actual_flutter_sha = git_revision(Path(os.environ["FLUTTER_ROOT"]))
    if actual_flutter_sha != os.environ[f"{flutter_key}_COMMIT"]:
        raise SystemExit("Flutter toolchain differs from the pinned revision.")
    metadata = {
        "schema": 1,
        "application": "ZenTick",
        "version": version,
        "platform": platform,
        "repository": os.environ["GITHUB_REPOSITORY"],
        "source_sha": source_sha,
        "source_ref": os.environ["GITHUB_REF"],
        "workflow": "ci.yml",
        "event": os.environ["GITHUB_EVENT_NAME"],
        "run_id": int(os.environ["GITHUB_RUN_ID"]),
        "run_attempt": int(os.environ["GITHUB_RUN_ATTEMPT"]),
        "run_url": f"{os.environ['GITHUB_SERVER_URL']}/{os.environ['GITHUB_REPOSITORY']}/actions/runs/{os.environ['GITHUB_RUN_ID']}",
        "runner": {"os": os.environ["RUNNER_OS"], "architecture": os.environ["RUNNER_ARCH"],
                   "environment": os.environ["RUNNER_ENVIRONMENT"]},
        "toolchain": {"flutter_version": os.environ[f"{flutter_key}_VERSION"],
                      "flutter_commit": actual_flutter_sha},
        "signing_state": signing_state,
        "production_signed": False,
        "packages": package_data,
    }
    if platform == "android":
        metadata["application_id"] = "com.example.qfliclock"
    elif platform == "ohos":
        metadata["bundle_name"] = "com.azurekiln.zentick"
        metadata["toolchain"].update({"ohos_tools_version": os.environ["OHOS_TOOLS_VERSION"],
                                      "node_version": os.environ["OHOS_NODE_VERSION"]})
    provenance = output / "provenance.json"
    provenance.write_text(json.dumps(metadata, indent=2) + "\n", encoding="utf-8")
    checksums = [f"{sha256(path)}  {path.name}\n" for path in [*packages, provenance]]
    (output / "SHA256SUMS").write_text("".join(checksums), encoding="utf-8")
    print(f"Staged {len(packages)} {platform} packages from {source_sha}; signing: {signing_state}.")


if __name__ == "__main__":
    main()
