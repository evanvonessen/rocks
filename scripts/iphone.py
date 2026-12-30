"""Select a stock iPhone on the newest installed iOS runtime."""

import json
import re
import sys

devices = json.load(sys.stdin)["devices"]
candidates = []
for runtime, phones in devices.items():
    # Device-specific runtimes append a hardware identifier after the OS version.
    match = re.search(r"\.iOS-(\d+(?:-\d+)*)(?:-|$)", runtime)
    if not match:
        continue
    version = tuple(map(int, match[1].split("-")))
    for phone in phones:
        if re.fullmatch(r"iPhone [0-9]+( Pro)?", phone["name"]):
            candidates.append((version, phone["name"], phone["udid"]))

if not candidates:
    sys.exit("Install an iPhone simulator or set SIMULATOR_ID to a device UUID.")
print(max(candidates)[2])
