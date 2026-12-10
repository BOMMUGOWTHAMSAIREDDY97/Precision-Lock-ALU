include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

puts "===== GDS LAYER INVENTORY ====="

ly.layer_indices.each do |li|
  info = ly.get_info(li)
  next unless [68, 69, 70].include?(info.layer)

  count = top.shapes(li).size
  puts "Layer #{info.layer}/#{info.datatype}: #{count} top-level shapes"
end

def make_region(top, ly, layer, datatype)
  li = ly.find_layer(layer, datatype)
  return nil unless li

  r = RBA::Region.new

  top.begin_shapes_rec(li).each do |it|
    s = it.shape
    p = if s.is_box?
      RBA::Polygon.new(s.box)
    elsif s.is_polygon?
      s.polygon
    elsif s.is_path?
      s.path.polygon
    else
      next
    end

    r.insert(p.transformed(it.trans))
  end

  r.merge
  r
end

puts "\n===== PIN TO METAL OVERLAP ====="

[[69, 20, 69, 16, "MET2"],
 [70, 20, 70, 16, "MET3"]].each do |ml, md, pl, pd, name|

  metal = make_region(top, ly, ml, md)
  pin = make_region(top, ly, pl, pd)

  if metal.nil? || pin.nil?
    puts "#{name}: missing layer"
    next
  end

  overlap = metal & pin

  puts "#{name}: metal polygons = #{metal.count}"
  puts "#{name}: pin polygons = #{pin.count}"
  puts "#{name}: overlapping polygons = #{overlap.count}"
  puts "#{name}: overlap area = #{overlap.area}"
end
