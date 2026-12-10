include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

wanted = [
  "clk", "count_16bit[0]", "count_8bit[0]",
  "operand_a[0]", "operand_b[0]", "result[0]",
  "precision_mode", "VDD", "VSS"
]

wanted.each do |name|
  puts "\n===== #{name} ====="

  ly.layer_indices.each do |li|
    info = ly.get_info(li)
    next unless [68,69,70,71,72].include?(info.layer)

    top.begin_shapes_rec(li).each do |s|
      next unless s.shape.is_text?
      t = s.shape.text
      next unless t.string == name

      p = (s.trans * t.trans).disp
      puts "Label layer #{info.layer}/#{info.datatype}, position #{p}"

      top.begin_shapes_rec(ly.layer(info.layer,20)).each do |m|
        sh = m.shape
        next unless sh.is_box? || sh.is_polygon? || sh.is_path?
        poly = sh.polygon.transformed(m.trans)
        if poly.inside?(p)
          puts "  CONNECTED CANDIDATE: metal #{info.layer}/20 contains label"
        end
      end
    end
  end
end
