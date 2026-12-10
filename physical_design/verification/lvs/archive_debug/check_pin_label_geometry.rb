include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

layers = {
  "MET2"    => [69, 20],
  "MET3"    => [70, 20],
  "MET2PIN" => [69, 16],
  "MET3PIN" => [70, 16]
}

texts = []

ly.layer_indices.each do |li|
  info = ly.get_info(li)
  next unless [69, 70].include?(info.layer) && info.datatype == 5

  top.shapes(li).each do |s|
    texts << [s.text.string, s.text.trans.disp] if s.is_text?
  end
end

puts "Total functional labels: #{texts.size}"

layers.each do |name, (layer, datatype)|
  li = ly.find_layer(layer, datatype)
  unless li
    puts "#{name}: layer not found"
    next
  end

  region = Region.new
  iterator = top.begin_shapes_rec(li)

  iterator.each do |it|
    s = it.shape

    poly = if s.is_box?
      Polygon.new(s.box)
    elsif s.is_polygon?
      s.polygon
    elsif s.is_path?
      s.path.polygon
    else
      next
    end

    region.insert(poly.transformed(it.trans))
  end

  region.merge

  matched = 0
  missed = []

  texts.each do |label, point|
    if !(region & RBA::Region.new(RBA::Box.new(point.x, point.y, point.x + 1, point.y + 1))).is_empty?
      matched += 1
    else
      missed << label
    end
  end

  puts "#{name}: matched #{matched}/#{texts.size}"
  puts "Unmatched examples: #{missed.uniq.first(25).join(', ')}"
end
