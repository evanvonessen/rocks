"""Enforce import direction even for frameworks the SDK exposes implicitly."""

from pathlib import Path
import re
import sys

IMPORT = re.compile(
    r"\bimport\s+(?:(?:class|enum|func|let|protocol|struct|typealias|var)\s+)?(\w+)"
)
ALLOWED = {
    "Packages/RocksKit/Sources/RocksCore": {"Foundation"},
    "Packages/RocksKit/Sources/RocksAPI": {"Foundation", "RocksCore", "Transport"},
    "Packages/RocksKit/Sources/Transport": {"Foundation"},
    "Packages/RocksKit/Sources/SpotifyRemote": {"CryptoKit", "Foundation", "Transport"},
    "Rocks/Services/Spotify": {"AuthenticationServices", "Foundation", "Observation", "SpotifyRemote"},
    "Rocks/Features": {"SwiftUI", "RocksCore", "Foundation"},
}


def violations(root: Path):
    for directory, modules in ALLOWED.items():
        folder = root / directory
        if not folder.is_dir():
            yield f"Missing checked source directory: {directory}"
            continue
        for path in folder.rglob("*.swift"):
            for number, line in enumerate(path.read_text().splitlines(), 1):
                for match in IMPORT.finditer(line.split("//", 1)[0]):
                    module = match[1]
                    if module not in modules:
                        yield f"{path}:{number}: error: {directory} cannot import {module}"


if __name__ == "__main__":
    problems = list(violations(Path.cwd()))
    for problem in problems:
        print(problem, file=sys.stderr)
    sys.exit(bool(problems))
