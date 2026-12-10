include RBA

layout = Layout.new
layout.read(ENV["GDS"])

targets = {
  "sky130_fd_sc_hd__clkbuf_1" => "X",
  "sky130_fd_sc_hd__clkbuf_8" => "X",
  "sky130_fd_sc_hd__clkinv_2" => "Y"
}

targets.each do |name, output|
  cell = layout.cell(name)
  next unless cell

  puts "\n===== #{name} / #{output} ====="

  [67, 68, 69, 70, 71, 72].each do |layer_num|
    li = layout.find_layer(layer_num, 5)
    next unless li

    cell.shapes(li).each do |s|
      next unless s.is_text? && s.text.string == output

      p = s.text.trans.disp
      puts "LABEL at #{p}"

      [67, 68, 69, 70, 71, 72].each do |metal_layer|
        [16, 20].each do |dt|
          mli = layout.find_layer(metal_layer, dt)
          next unless mli

          hits = 0
          cell.shapes(mli).each do |g|
            next unless g.is_polygon? || g.is_box? || g.is_path?
            hits += 1 if g.bbox.contains?(p)
          end

          puts "  inside #{metal_layer}/#{dt}: #{hits}" if hits > 0
        end
      end
    end
  end
end
