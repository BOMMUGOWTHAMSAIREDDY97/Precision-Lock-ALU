include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

[[68,5,68,20,"MET1"],[69,5,69,20,"MET2"],
 [70,5,70,20,"MET3"],[71,5,71,20,"MET4"],
 [72,5,72,20,"MET5"]].each do |tl, td, ml, md, name|

  text_layer = ly.find_layer(tl, td)
  metal_layer = ly.find_layer(ml, md)

  next unless text_layer && metal_layer

  metal_boxes = []
  top.shapes(metal_layer).each do |s|
    metal_boxes << s.bbox if s.is_box? || s.is_polygon? || s.is_path?
  end

  total = 0
  overlap = 0
  missed = []

  top.shapes(text_layer).each do |s|
    next unless s.is_text?
    total += 1
    p = s.text.trans.disp

    if metal_boxes.any? { |b| b.contains?(p) }
      overlap += 1
    else
      missed << s.text.string
    end
  end

  puts "#{name}: labels=#{total}, metal_bbox_overlap=#{overlap}"
  puts "Labels without overlap: #{missed.first(15).join(', ')}"
end
