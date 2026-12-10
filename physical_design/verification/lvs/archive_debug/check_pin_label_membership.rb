include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

texts = []

ly.layer_indices.each do |li|
  info = ly.get_info(li)
  next unless [69, 70].include?(info.layer) && info.datatype == 5

  top.shapes(li).each do |s|
    texts << [s.text.string, s.text.trans.disp]
  end
end

def build_region(top, ly, layer, datatype)
  li = ly.find_layer(layer, datatype)
  return nil unless li

  region = RBA::Region.new

  top.begin_shapes_rec(li).each do |it|
    s = it.shape

    poly = if s.is_box?
      RBA::Polygon.new(s.box)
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
  region
end

def matches(region, texts)
  return [] unless region

  texts.select do |label, point|
    test_box = RBA::Region.new(
      RBA::Box.new(point.x - 1, point.y - 1,
                   point.x + 1, point.y + 1)
    )
    !(region & test_box).is_empty?
  end
end

pin2 = matches(build_region(top, ly, 69, 16), texts)
pin3 = matches(build_region(top, ly, 70, 16), texts)

names2 = pin2.map(&:first)
names3 = pin3.map(&:first)

puts "Total labels: #{texts.size}"
puts "MET2 pin labels: #{names2.size}"
puts "MET3 pin labels: #{names3.size}"
puts "Labels on both pin layers: #{(names2 & names3).uniq.size}"
puts "Labels on neither pin layer: #{(texts.map(&:first) - names2 - names3).uniq.size}"

puts "\n===== MET2 PIN LABELS ====="
puts names2.sort

puts "\n===== MET3 PIN LABELS ====="
puts names3.sort

puts "\n===== LABELS ON NEITHER ====="
puts (texts.map(&:first) - names2 - names3).uniq.sort
