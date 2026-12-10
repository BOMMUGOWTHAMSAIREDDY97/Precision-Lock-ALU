import re
from pathlib import Path

base = Path("physical_design/verification/lvs")
verilog = (base / "precision_lock_system_opt_pg.v").read_text()
spice = (base / "precision_lock_system_opt.spice").read_text()

# Extract top-level ports and directions.
header = re.search(
    r"module\s+precision_lock_system_opt\s*\((.*?)\);",
    verilog,
    re.S
)
if not header:
    raise SystemExit("ERROR: Top-level module declaration not found")

ports = [p.strip() for p in header.group(1).split(",")]

directions = {}
for direction, declaration in re.findall(
    r"\b(input|output|inout)\b\s*(?:\[[^]]+\]\s*)?([^;]+);",
    verilog
):
    for name in declaration.split(","):
        directions[name.strip()] = direction

# Yosys SPICE output uses internal net names. Do not guess mappings.
# Use Yosys's own port map from JSON for an exact mapping.
print("Top-level ports:")
for port in ports:
    print(f"  {directions.get(port, 'UNKNOWN'):6} {port}")

print("\nGenerated SPICE instances:", len(re.findall(r"(?m)^X", spice)))
print("Top-level wrapper will not be fabricated without exact port mapping.")
print("\nNEXT: export the Yosys design JSON to obtain exact port-to-net connections.")
