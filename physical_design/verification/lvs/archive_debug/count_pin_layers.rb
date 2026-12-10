include RBA
ly = Layout.new
ly.read($gds)
top = ly.top_cell

(68..72).each do |layer|
  [5,16,20].each do |datatype|
    li = ly.find_layer(layer,datatype)
    next unless li
    count = 0
    top.begin_shapes_rec(li).each do |s|
      count += 1 unless s.shape.is_text?
    end
    puts "#{layer}/#{datatype}: #{count} shapes"
  end
end
