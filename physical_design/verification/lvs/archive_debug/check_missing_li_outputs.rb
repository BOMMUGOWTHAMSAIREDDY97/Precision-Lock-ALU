include RBA

gds = $GDS
layout = Layout.new
layout.read(gds)

targets = {
  "sky130_fd_sc_hd__clkbuf_1" => "X",
  "sky130_fd_sc_hd__clkbuf_8" => "X",
  "sky130_fd_sc_hd__clkinv_2" => "Y"
}

li = layout.layer(67, 20)
lipin = layout.layer(67, 16)
litxt = layout.layer(67, 5)

targets.each do |name, pin|
  cell = layout.cell(name)
  puts "\n===== #{name} / #{pin} ====="

  unless cell
    puts "CELL NOT FOUND"
    next
  end

  [ [67,20,li], [67,16,lipin], [67,5,litxt] ].each do |num, datatype, layer|
    puts "-- Layer #{num}/#{datatype} --"
    cell.shapes(layer).each do |shape|
      if shape.is_text?
        puts "TEXT #{shape.text.string} #{shape.text.trans.disp}"
      elsif shape.is_box?
        puts "BOX #{shape.box}"
      elsif shape.is_polygon?
        puts "POLYGON #{shape.polygon.bbox}"
      end
    end
  end
end
