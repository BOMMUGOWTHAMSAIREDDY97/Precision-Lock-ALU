import pya

layout = pya.Layout()
layout.read(r"""/home/bommugowthamsaireddy/OpenROAD-flow-scripts/flow/results/sky130hd/precision_lock_alu/base/6_final.gds""")
cell = layout.cell("precision_lock_system_opt")

if cell is None:
    raise RuntimeError("Top cell not found")

for li in layout.layer_indices():
    info = layout.get_info(li)
    if info.datatype != 5:
        continue

    labels = [
        shape.text.string
        for shape in cell.shapes(li).each()
        if shape.is_text()
    ]

    synth = [x for x in labels if x.startswith("synth_")]
    print("Layer {}/{}: {} labels".format(
        info.layer, info.datatype, len(labels)))
    print("Synthetic labels:", len(synth))
    print("Examples:", synth[:20])
