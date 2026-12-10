import pya

gds = pya.Layout()
gds.read('/home/bommugowthamsaireddy/OpenROAD-flow-scripts/flow/results/sky130hd/precision_lock_alu/base/6_final.gds')

targets = {
    "sky130_fd_sc_hd__clkbuf_1": "X",
    "sky130_fd_sc_hd__clkbuf_8": "X",
    "sky130_fd_sc_hd__clkinv_2": "Y",
}

for name, output in targets.items():
    cell = gds.cell(name)
    print("\n" + "=" * 65)
    print("CELL:", name)

    if cell is None:
        print("CELL NOT FOUND")
        continue

    print("BBox:", cell.bbox())
    for layer_num in range(68, 73):
        text_layer = gds.find_layer(layer_num, 5)
        pin_layer = gds.find_layer(layer_num, 16)
        metal_layer = gds.find_layer(layer_num, 20)

        texts = []
        if text_layer is not None:
            for shape in cell.shapes(text_layer).each():
                if shape.is_text():
                    texts.append(shape.text.string)

        pins = 0 if pin_layer is None else sum(
            1 for s in cell.shapes(pin_layer).each() if s.is_polygon() or s.is_box() or s.is_path()
        )
        metals = 0 if metal_layer is None else sum(
            1 for s in cell.shapes(metal_layer).each() if s.is_polygon() or s.is_box() or s.is_path()
        )

        if texts or pins or metals:
            print(f"Layer {layer_num}: labels={texts}, pin_shapes={pins}, metal_shapes={metals}")

    all_texts = []
    for layer_num in range(64, 123):
        li = gds.find_layer(layer_num, 5)
        if li is not None:
            for shape in cell.shapes(li).each():
                if shape.is_text():
                    all_texts.append(shape.text.string)

    print("Output label present:", output in all_texts)
