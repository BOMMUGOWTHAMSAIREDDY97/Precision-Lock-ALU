import json
import re
from pathlib import Path

base = Path("physical_design/verification/lvs")
data = json.loads((base / "precision_lock_system_opt.json").read_text())
top = data["modules"]["precision_lock_system_opt"]
ports = top["ports"]

spice_path = base / "precision_lock_system_opt.spice"
spice = spice_path.read_text()

# Yosys JSON bit IDs correspond to the internal net identifiers
# used by write_spice. Resolve each port bit through the JSON netnames.
netnames = top.get("netnames", {})
bit_to_name = {}

for name, item in netnames.items():
    for bit in item["bits"]:
        if isinstance(bit, int):
            bit_to_name.setdefault(bit, name)

# Yosys write_spice uses net names where available. Build a map from
# port bit IDs to the names emitted by write_spice.
mapping = {}
for port_name, port in ports.items():
    names = []
    for bit in port["bits"]:
        if isinstance(bit, str):
            names.append("VDD" if bit == "1" else "VSS" if bit == "0" else bit)
        else:
            names.append(bit_to_name.get(bit))
    mapping[port_name] = names

print("Top-level port mapping from Yosys JSON:")
for name, names in mapping.items():
    print(f"{name:22} {ports[name]['direction']:6} {names}")

# Do not fabricate a wrapper if a port bit has no usable SPICE net name.
if any(not n for names in mapping.values() for n in names):
    raise SystemExit("ERROR: Could not resolve every top-level port bit.")

# Validate that each resolved port net appears in the generated SPICE.
tokens = set(re.findall(r"[A-Za-z_][A-Za-z0-9_.$]*", spice))
missing = sorted({
    net for names in mapping.values() for net in names
    if net not in tokens and net not in ("VDD", "VSS")
})
if missing:
    raise SystemExit("ERROR: Port nets absent from SPICE: " + ", ".join(missing))

# Save mapping for review. The SPICE backend emits a flat instance list;
# the top-level wrapper will be constructed only after net-name validation.
(base / "top_port_mapping.txt").write_text(
    "\n".join(
        f"{name} ({ports[name]['direction']}): {' '.join(names)}"
        for name, names in mapping.items()
    ) + "\n"
)

print("\nPort mapping file created:", base / "top_port_mapping.txt")
print("SPICE instance lines:", len(re.findall(r"(?m)^X", spice)))
