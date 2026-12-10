include RBA
ly = Layout.new
ly.read($gds)
top = ly.top_cell
puts "TOP CELL: #{top.name}"
puts "CELL COUNT: #{ly.cells.size}"
puts "TOP CELL TEXT LABELS:"
top.shapes(ly.layer(0, 0)).each do |s|
  puts s.text.string if s.is_text?
end
puts "ALL TEXT LABELS:"
ly.layer_indices.each do |li|
  info = ly.get_info(li)
  top.shapes(li).each do |s|
    puts "#{info}: #{s.text.string}" if s.is_text?
  end
end
