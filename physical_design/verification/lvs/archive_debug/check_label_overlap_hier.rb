include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

[[69,5,69,20,"MET2"],[70,5,70,20,"MET3"],[72,5,72,20,"MET5"]].each do |tl,td,ml,md,name|
  text_layer = ly.find_layer(tl,td)
  metal_layer = ly.find_layer(ml,md)

  labels = []
  top.begin_shapes_rec(text_layer).each do |s|
    next unless s.shape.is_text?
    t = s.shape.text
    labels << [t.string, s.trans * t.trans]
  end

  metal_boxes = []
  top.begin_shapes_rec(metal_layer).each do |s|
    sh = s.shape
    next unless sh.is_box? || sh.is_polygon? || sh.is_path?
    metal_boxes << (s.trans * sh.polygon).bbox
  end

  matched = 0
  missed = []

  labels.each do |name_text, trans|
    p = trans.disp
    if metal_boxes.any? { |b| b.contains?(p) }
      matched += 1
    else
      missed << name_text
    end
  end

  puts "#{name}: hierarchical labels=#{labels.size}, overlap=#{matched}"
  puts "Unmatched: #{missed.first(20).join(', ')}"
end
