include RBA
ly = Layout.new
ly.read($gds)
puts "Top cells:"
ly.top_cells.each { |c| puts c.name }
puts "Total GDS cells: #{ly.cells.size}"
puts "Cells containing sky130:"
ly.each_cell do |c|
  puts c.name if c.name.downcase.include?("sky130")
end
