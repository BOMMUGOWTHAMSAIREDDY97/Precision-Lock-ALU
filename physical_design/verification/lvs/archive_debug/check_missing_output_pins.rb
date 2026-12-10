include RBA

layout = Layout.new
layout.read(ENV["GDS"])

targets = {
  "sky130_fd_sc_hd__clkbuf_1" => "X",
  "sky130_fd_sc_hd__clkbuf_8" => "X",
  "sky130_fd_sc_hd__clkinv_2" => "Y"
}

targets.each do |cell_name, output_name|
  cell = layout.cell(cell_name)
  next unless cell

  puts "\n===== #{cell_name} : #{output_name} ====="

  layout.layer_indices.each do |li|
    info = layout.get_info(li)
    next unless [5, 16, 20].include?(info.datatype)

    cell.shapes(li).each do |shape|
      if shape.is_text?
        text = shape.text
        if text.string == output_name
          puts "LABEL layer=#{info.layer}/#{info.datatype} text=#{text.string} position=#{text.trans.disp}"
        end
      elsif shape.is_polygon? || shape.is_box?
        # Report pin and metal geometry counts on relevant layers
        if [16, 20].include?(info.datatype)
          puts "GEOMETRY layer=#{info.layer}/#{info.datatype} bbox=#{shape.bbox}" if info.layer.between?(68, 72)
        end
      end
    end
  end
end
