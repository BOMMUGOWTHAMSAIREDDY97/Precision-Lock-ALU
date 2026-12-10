import re
from pathlib import Path

netlist = Path(
    "physical_design/verification/lvs/precision_lock_system_opt_pg.v"
)
cdl = Path(
    Path.home() / "OpenROAD-flow-scripts/flow/platforms/sky130hd/cdl/sky130hd.cdl"
)

net = netlist.read_text()
library = cdl.read_text()

used = set(re.findall(
    r'\b(sky130_fd_sc_hd__[A-Za-z0-9_]+)\s+[\\A-Za-z0-9_$]+',
    net
))

available = {}
for line in library.splitlines():
    match = re.match(r'\s*\.SUBCKT\s+(sky130_fd_sc_hd__\S+)\s+(.*)', line, re.I)
    if match:
        available[match.group(1)] = match.group(2).split()

missing = sorted(used - available.keys())

print("===== CDL COVERAGE AUDIT =====")
print("Unique standard-cell types in netlist:", len(used))
print("Available SKY130HD CDL subcircuits:", len(available))
print("Cell types with CDL definitions:", len(used) - len(missing))
print("Cell types missing CDL definitions:", len(missing))

if missing:
    for cell in missing:
        print("MISSING:", cell)
else:
    print("RESULT: PASS")

print("\n===== USED CELL PIN ORDERS =====")
for cell in sorted(used):
    if cell in available:
        print(cell, ":", " ".join(available[cell]))
