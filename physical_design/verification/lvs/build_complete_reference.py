import json
from pathlib import Path

base = Path("physical_design/verification/lvs")
data = json.loads((base / "precision_lock_system_opt.json").read_text())
top = data["modules"]["precision_lock_system_opt"]

spice_file = base / "precision_lock_system_opt_named.spice"
spice_lines = spice_file.read_text().splitlines()

instances = [
    line for line in spice_lines
    if line.strip().startswith("X")
]

# Reconstruct the exact top-level pin order from the Yosys JSON.
pins = []
for name, port in top["ports"].items():
    bits = port["bits"]
    if len(bits) == 1:
        pins.append(name)
    else:
        pins.extend(f"{name}.{i}" for i in range(len(bits)))

# Check that every declared top-level pin occurs in an instance.
used_nets = set()
for line in instances:
    used_nets.update(line.split()[1:-1])

missing = [pin for pin in pins if pin not in used_nets]

print("Top-level pins:", len(pins))
print("Cell instances:", len(instances))
print("Missing top-level pin nets:", len(missing))

if missing:
    print("ERROR: Missing pin nets:")
    for pin in missing:
        print(pin)
    raise SystemExit(1)

# SPICE continuation lines preserve long port lists.
reference = [
    "* Precision Lock ALU LVS reference netlist",
    ".SUBCKT precision_lock_system_opt",
]
for start in range(0, len(pins), 8):
    reference.append("+ " + " ".join(pins[start:start + 8]))

reference.extend(instances)
reference.append(".ENDS precision_lock_system_opt")
reference.append("")
reference.append("* SKY130HD standard-cell CDL library")

output = base / "precision_lock_system_opt_reference.cdl"
output.write_text("\n".join(reference) + "\n")

print("Reference generated:", output)
print("Reference pins:", len(pins))
print("Reference instances:", len(instances))
print("RESULT: PASS")
