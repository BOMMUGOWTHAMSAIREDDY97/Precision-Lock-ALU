import pya

ly = pya.Layout()
ly.read(gds)

cells = [
    "sky130_fd_sc_hd__buf_4",
    "sky130_fd_sc_hd__clkbuf_1",
    "sky130_fd_sc_hd__clkbuf_8",
    "sky130_fd_sc_hd__clkinv_2"
]

layers = [
    (65, 20, "DIFF"),
    (66, 44, "LICON"),
    (67, 20, "LI"),
    (67, 44, "MCON"),
    (67, 5, "LI_TEXT"),
    (67, 16, "LI_PIN")
]

for name in cells:
    cell = ly.cell(name)
    print("\n===== {} =====".format(name))

    if cell is None:
        print("CELL NOT FOUND")
        continue

    for layer_num, datatype, label in layers:
        layer_index = ly.layer(layer_num, datatype)
        shapes = list(cell.shapes(layer_index).each())
        print("{}: {} shapes".format(label, len(shapes)))

        for shape in shapes:
            if shape.is_text() and label == "LI_TEXT":
                if shape.text.string in ("X", "Y", "A"):
                    print(" LABEL", shape.text.string,
                          shape.text.trans.disp)
            elif shape.is_box():
                print(" ", shape.box)
            elif shape.is_polygon():
                print(" ", shape.polygon.bbox())
