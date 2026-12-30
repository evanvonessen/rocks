"""Select a stock iPhone on the newest installed iOS runtime."""

import json
import re
import sys

devices = json.load(sys.stdin)["devices"]
candidates = []
for runtime, phones in devices.items():
    if ".iOS-" not in runtime:
        continue
    version = tuple(map(int, runtime.split(".iOS-")[1].split("-")))
    for phone in phones:
        if re.fullmatch(r"iPhone [0-9]+( Pro)?", phone["name"]):
            candidates.append((version, phone["name"], phone["udid"]))

if not candidates:
    sys.exit("Install an iPhone simulator or set SIMULATOR_ID to a device UUID.")
print(max(candidates)[2])
