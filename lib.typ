#import "grid_box.typ": *
= testing:

#let my_func = diagram_func(
  pos: (0,0), 
  name: text([foo]),
  (:),(name:"jsidjadjio",colspan:1)
)

#let my_other_func = diagram_func(
  pos: (1,1), 
  name: text([bar]),
  (:),(:),
  cell_styling: (fill:rgb("#666"),stroke:(paint:rgb("#222"))),
)

#let pat = tiling(size: (10pt, 10pt), {
  place(line(start: (0%, 0%), end: (100%, 100%)))
  place(line(start: (110%, 10%), end: (90%, -10%)))
  place(line(start: (10%, 110%), end: (-10%, 90%)))
})

#let box = diagram_box(pos:(2,2),span:(2,1), styling: (stroke:(paint:red),fill:pat))
// #my_func
#draw_diagram(my_func + my_other_func + box,padding:(0pt,4pt))
