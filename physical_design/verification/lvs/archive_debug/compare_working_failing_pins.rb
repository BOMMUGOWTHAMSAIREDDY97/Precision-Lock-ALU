include RBA

layout = Layout.new
layout.read($GDS)

{
  "sky130_fd_sc_hd__buf_4" => "X",
  "sky130_fd_sc_hd__clkbuf_1" => "X",
  "sky130_fd_sc_hd__clkbuf_8" => "X",
  "sky130_fd_sc_hd__clkinv_2" => "Y"
}.each do |name, pin|
  cell = layout.cell(name)
  puts "\n===== #{name} / #{pin} ====="
  [ [67,20], [67,16], [67,5] ].each do |layer_info|
    layer = layout.layer(*layer_info)
    puts "-- #{layer_info.join('/')} --"
    cell.shapes(layer).each do |s|
      if s.is_text? && s.text.string == pin
        puts "TEXT #{s.text.trans.disp}"
      elsif s.is_box?
        puts "BOX #{s.box}"
      elsif s.is_polygon?
        puts "POLYGON #{s.polygon.bbox}"
      end
    end
  end
end
