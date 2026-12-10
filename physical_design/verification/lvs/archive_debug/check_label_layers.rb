include RBA

ly = Layout.new
ly.read($gds)
top = ly.top_cell

[[68,5,"MET1TXT"],[69,5,"MET2TXT"],[70,5,"MET3TXT"],
 [71,5,"MET4TXT"],[72,5,"MET5TXT"]].each do |layer, datatype, name|
  li = ly.find_layer(layer, datatype)
  count = 0
  labels = []
  if li
    top.shapes(li).each do |s|
      if s.is_text?
        count += 1
        labels << s.text.string
      end
    end
  end
  puts "#{name}: #{count} labels"
  puts "  " + labels.first(8).join(", ")
end
