import json
import re
from pathlib import Path

base = Path("physical_design/verification/lvs")
data = json.loads((base / "precision_lock_system_opt.json").read_text())
top = data["modules"]["precision_lock_system_opt"]
spice = (base / "precision_lock_system_opt.spice").read_text()

# Build all aliases for each Yosys bit ID.
aliases = {}
for name, item in top.get("netnames", {}).items():
    for index, bit in enumerate(item["bits"]):
        if isinstance(bit, int):
            aliases.setdefault(bit, []).append(name)

# Identify all net tokens used by the SPICE instances.
spice_tokens = set()
for line in spice.splitlines():
    if line.startswith("X"):
        spice_tokens.update(line.split())

print("===== EXACT PORT BIT IDS AND NET ALIASES =====")
for name, port in top["ports"].items():
    print(f"\n{name} ({port['direction']})")
    for index, bit in enumerate(port["bits"]):
        if isinstance(bit, int):
            names = aliases.get(bit, [])
            print(f"  bit[{index:02d}] ID={bit} aliases={names}")
        else:
            print(f"  bit[{index:02d}] constant={bit}")

print("\n===== SPICE NET TOKEN SAMPLE =====")
nets = sorted(
    n for n in spice_tokens
    if re.fullmatch(r"net\d+|_[A-Za-z0-9_]+_", n)
)
print(" ".join(nets[:100]))

print("\n===== SPICE INSTANCE COUNT =====")
print(sum(1 for line in spice.splitlines() if line.startswith("X")))
