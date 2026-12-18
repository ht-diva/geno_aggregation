#!/usr/bin/bash

set -eu

python - <<'PYTHON'
from pathlib import Path
import subprocess
import sys
from tempfile import TemporaryDirectory
from urllib.request import urlretrieve
from zipfile import ZipFile


revision = "13384a46d1b5c1d9a8501d669adddf2acd0b5e8c"
url = f"https://github.com/belowlab/IMMerge/archive/{revision}.zip"

with TemporaryDirectory(prefix="immerge-main-") as directory:
    work = Path(directory)
    archive_path = work / "source.zip"
    urlretrieve(url, archive_path)
    with ZipFile(archive_path) as archive:
        archive.extractall(work)

    source = work / f"IMMerge-{revision}"
    # Upstream main ships Python sources without build metadata.
    (source / "pyproject.toml").write_text(
        f"""[build-system]
requires = ["setuptools>=61", "wheel"]
build-backend = "setuptools.build_meta"

[project]
name = "IMMerge"
version = "0.0.4+git.{revision[:8]}"
requires-python = ">=3.9"
dependencies = ["numpy", "pandas", "xopen"]

[tool.setuptools.packages.find]
where = ["src"]
""",
        encoding="utf-8",
    )
    subprocess.run(
        [
            sys.executable, "-m", "pip", "--isolated", "install",
            "--no-deps", "--no-build-isolation", str(source),
        ],
        check=True,
    )
PYTHON
