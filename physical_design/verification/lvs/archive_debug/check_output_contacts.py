import pya

ly = pya.Layout()
ly.read(gds)

cells = {
    "sky130_fd_sc_hd__buf_4": "X",
    "sky130_fd_sc_hd__clkbuf_1": "X",
    "sky130_fd_sc_hd__clkbuf_8": "X",
    "sky130_fd_sc_hd__clkinv_2": "Y",
}

diff_layer = ly.layer(65, 20)
licon_layer = ly.layer(66, 44)
li_layer = ly.layer(67, 20)
text_layer = ly.layer(67, 5)
pin_layer = ly.layer(67, 16)

for name, output in cells.items():
    cell = ly.cell(name)
    print("\n===== {} OUTPUT {} =====".format(name, output))

    diff = pya.Region(cell.shapes(diff_layer))
    contacts = pya.Region(cell.shapes(licon_layer))
    metal = pya.Region(cell.shapes(li_layer))
    pins = pya.Region(cell.shapes(pin_layer))

    diff.merge()
    contacts.merge()
    metal.merge()
    pins.merge()

    labels = []
    for shape in cell.shapes(text_layer).each():
        if shape.is_text() and shape.text.string == output:
            labels.append(shape.text.trans.disp)

    for point in labels:
        print("\nLabel at:", point)

        component = None
        for polygon in metal.each():
            if polygon.inside(point):
                component = pya.Region(polygon)
                break

        if component is None:
            print("ERROR: Label is not inside LI metal")
            continue

        contact_overlap = component & contacts
        diffusion_overlap = contact_overlap & diff
        pin_overlap = component & pins

        print("LI component area:", component.area())
        print("LI to LICON overlap area:", contact_overlap.area())
        print("Output component to diffusion overlap:", diffusion_overlap.area())
        print("LI to pin overlap area:", pin_overlap.area())
