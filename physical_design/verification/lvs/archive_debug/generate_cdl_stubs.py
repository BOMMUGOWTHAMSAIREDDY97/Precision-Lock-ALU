import re
from pathlib import Path

base = Path("physical_design/verification/lvs")
netlist = base / "precision_lock_system_opt_pg.v"
cdl = Path.home() / "OpenROAD-flow-scripts/flow/platforms/sky130hd/cdl/sky130hd.cdl"
output = base / "sky130_used_cell_stubs.v"

verilog = netlist.read_text()
library = cdl.read_text()

used = set(re.findall(
    r'\b(sky130_fd_sc_hd__[A-Za-z0-9_]+)\s+[\\A-Za-z0-9_$]+',
    verilog
))

available = {}
for line in library.splitlines():
    match = re.match(
        r'\s*\.SUBCKT\s+(sky130_fd_sc_hd__\S+)\s+(.*)',
        line,
        re.I
    )
    if match:
        available[match.group(1)] = match.group(2).split()

missing = sorted(used - available.keys())
if missing:
    raise SystemExit("Missing CDL definitions: " + ", ".join(missing))

with output.open("w") as f:
    f.write("// Generated from SKY130HD CDL subcircuit pin declarations.\n")
    f.write("// Port order intentionally matches the CDL library.\n\n")

    for cell in sorted(used):
        pins = available[cell]
        f.write("(* blackbox *)\n")
        f.write(f"module {cell} ({', '.join(pins)});\n")
        for pin in pins:
            f.write(f"  inout {pin};\n")
        f.write("endmodule\n\n")

print("Generated:", output)
print("Cell modules:", len(used))
print("Missing definitions:", len(missing))
