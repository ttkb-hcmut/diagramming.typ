#import "@preview/cetz:0.5.2"
= sanity checking circle
#cetz.canvas({
    import cetz.draw:*
    circle((0,0),radius:2, stroke:(paint:red))
  })

// args =  ( (name: [name], colspan: int), ...)
#let thing_function(name, ..args) = {
}

#let outline_paths(cells) = {
  let unravelled_cells = ()
  for cell in cells {
    let coords = ()
    for j in range(cell.span.at(1)){
      for i in range(cell.span.at(0)){
        coords.push((cell.pos.at(0) + i, cell.pos.at(1) + j))
      }
    }
    unravelled_cells.push((
      cells: coords,
      bounds: (
        cell.pos.at(1),                   // top
        cell.pos.at(0),                   // left
        cell.pos.at(1) + cell.span.at(1), // down
        cell.pos.at(0) + cell.span.at(0), // right
      )
    ))
  }

  let _is_touching(cell_0,cell_1) = {
    let __within(c_a,c_b,axis) = {
      let ___get_bounds(a,da) = {
        let ba = unravelled_cells.at(a).bounds.at(da)
        let bb = unravelled_cells.at(a).bounds.at(da+2)
        ((ba,a),(bb,a),)
      }
      let list_of_bounds = ___get_bounds(c_a,axis) + ___get_bounds(c_b,axis)
      let boundary_overlap = list_of_bounds.sorted().map(((v,k,)) => v).fold((none,(),),((last,res),ele,) => {(ele,res + (last == ele,),)}).at(1).slice(1,4)
      let is_bordered = boundary_overlap.at(1)  // exceptional voodoo method chaining lol
      let is_overlap = {boundary_overlap.at(0) or boundary_overlap.at(2) or not is_bordered and list_of_bounds.sorted().map(((v,k,))=>{k}).slice(0,2).dedup().len() > 1}
      if is_bordered { 1 } else if is_overlap { 2 } else { 0 }
    }
    let within_horizontal = __within(cell_0,cell_1,0)
    let within_vertical   = __within(cell_0,cell_1,1)
    let score = within_horizontal + within_vertical
    score > 2
  }
  let gid = 0
  let groups = (:)
  for i in range(unravelled_cells.len()) {
    let belong_to_groups = ()
    for g in groups.keys() {
      for j in groups.at(g) {
        if _is_touching(i,j) and g not in belong_to_groups {belong_to_groups.push(g)}
      }
    }
    if belong_to_groups.len() == 0 {
      groups.insert(str(gid), (i,))
      let temp = str(gid)
      gid += 1
    } else {
      groups.at(belong_to_groups.at(0)).push(i)
      for k in range(1,belong_to_groups.len()){
        groups.at(belong_to_groups.at(0)) += groups.at(belong_to_groups.at(k))
        groups.remove(belong_to_groups.at(k))
      }
    }
  }
  let connected_area_list = groups.keys().map(k => {
    groups.at(k).map(c => {
      unravelled_cells.at(c).cells
    }).fold((),(acc,ele) => acc + ele)
  })
  // connected_area_list
  let _add_to_line_path(line_path,to_pos,to_thickness_offset) = {
    line_path.push((to_pos,to_thickness_offset))
    line_path
  }
  let _wall_following(area,curr_dir,curr_cell) = {
    let pnd_po_lto = ( // basically voodoo variables hardcoding configurations
      (( 1, 0),(0,0),(-1, 1)),
      (( 0, 1),(1,0),(-1,-1)),
      ((-1, 0),(1,1),( 1,-1)),
      (( 0,-1),(0,1),( 1, 1)),
    )
    let possible_next_dirs(i)    = pnd_po_lto.at(calc.rem(i,4)).at(0) 
    let path_offsets(i)          = pnd_po_lto.at(calc.rem(i,4)).at(1) 
    let line_thickness_offset(i) = pnd_po_lto.at(calc.rem(i,4)).at(2)
    let line_path = ()
    for i in range(4){
      let idir = calc.rem(curr_dir + i - 1,4)
      let pnd = possible_next_dirs(idir)
      let new_cell = (curr_cell.at(0)+pnd.at(0),curr_cell.at(1)+pnd.at(1))
      if new_cell in area { 
        curr_cell = new_cell
        curr_dir = idir
        break
      } else {
        line_path.push((
          (
          new_cell.at(0) + path_offsets(idir).at(0),
          new_cell.at(1) + path_offsets(idir).at(1),
          ),
          line_thickness_offset(idir),
        ))
        if i == 0 and curr_dir != none {
          line_path.last().at(1) = line_thickness_offset(idir+1)
        }
      }
    }
    (curr_dir,curr_cell,line_path)
  }
  let line_paths = ()
  for area in connected_area_list {
    let curr_cell = area.sorted().first()
    let first_cell = none
    let curr_dir  = none
    let first_dir = none
    let line_path = ()
    let initialized = false
    while true {
      let (new_dir,new_cell,lp) = _wall_following(area,curr_dir,curr_cell)      
      if not initialized {
        initialized = true
        first_cell = new_cell
        first_dir = new_dir
      } else {
        line_path += lp 
        if first_dir == new_dir and first_cell == new_cell { break }
      }
      curr_dir = new_dir
      curr_cell = new_cell
    }
    line_paths.push(line_path)
  }
  return (type:"outline",data:line_paths)
}
= outline path tests:
#let line_paths = outline_paths((
  // conway ship
  (content:[a], pos: (1,1), span: (1,2)),
  (content:[b], pos: (2,0), span: (1,2)),
  (content:[c], pos: (0,0), span: (1,1)),

  // L shape
  (content:[], pos: (0,-5), span: (1,3)),
  (content:[], pos: (0,-3), span: (3,1)),
  
  // worm
  (content:[], pos: (0,-10), span: (1,2)),
  (content:[], pos: (0,-9), span: (1,2)),

  // donut and donut hole
  (content:[], pos: (0,-15), span: (3,1)),
  (content:[], pos: (0,-15), span: (1,3)),
  (content:[], pos: (0,-13), span: (3,1)),
  // (content:[], pos: (2,-15), span: (1,3)),
  (content:[], pos: (4,-14), span: (1,1)),

  
))
#let safe_dict(dict:(:),..path,default:none) = {
  let curr = dict 
  for p in path.pos() {
    if p in curr.keys(){
      curr = curr.at(p)
    } else {
      curr = default
      break
    }
  }
  return curr
}
#let draw_diagram(list_of_elements,padding: 10pt) = context {
  // loop over all the contents to grab the max width and height of all
  let pad_pair = padding
  if type(padding) != array {
    pad_pair = (padding,padding,)
  }
  let max_size = (w: pad_pair.at(0)*2, h: pad_pair.at(1)*2)
  let max_outline_thickness = 0pt
  for element in list_of_elements {
    if element.type == "outline" {
      max_outline_thickness = calc.max( max_outline_thickness,
        safe_dict(dict:element,"styling","stroke","thickness",default:1pt)
      )
    }
  }
  for element in list_of_elements {
    if element.type == "cell" {
      for cell in element.data {
        let sizing = measure(cell.content)
        let styling_padding_width  = pad_pair.at(0) + max_outline_thickness
        let styling_padding_height = pad_pair.at(1) + max_outline_thickness
        max_size.w = calc.max(max_size.w,sizing.width  / cell.span.at(0) + 2 * styling_padding_width)
        max_size.h = calc.max(max_size.h,sizing.height / cell.span.at(1) + 2 * styling_padding_height)
      } 
    }
  }
  let _sum_coords(a,b)   = (a.at(0) + b.at(0),a.at(1) + b.at(1))
  let _mul_coords(a,s) = (a.at(0) * s.at(0),a.at(1) * s.at(1))
  cetz.canvas({
    import cetz.draw: line,content
    for element in list_of_elements{
      if element.type == "cell" {
        for cell in element.data {
          if cell.content != none {
            let converted_coord = _mul_coords(
                _sum_coords(
                  cell.pos,
                  _mul_coords(cell.span,(0.5,0.5),
                ),
              ),
              (max_size.w, - max_size.h)
            )
            content(converted_coord,cell.content)
          }
        }
      } else if element.type == "outline" {
        // content((4,4),[#cell_path])
        let stroke_thickness = safe_dict(dict:element,"styling","stroke","thickness",default:1pt)
        let _thickness_accounter(lp) = {
          lp.map(((a,b)) => {(
              a.at(0)*max_size.w + b.at(0)*stroke_thickness/2,
            - a.at(1)*max_size.h - b.at(1)*stroke_thickness/2,
          )})
        }
        for line_path in element.data {
          let lp = _thickness_accounter(line_path)
          let line_styling = safe_dict(dict:element,"styling",default: (:))
          line(..lp, close: true,
            ..line_styling,
          )
          // for i in range(line_path.len()) {
          //   let color = color.hsl(i/line_path.len()*300deg,255,100)
          //   // circle(line_path.at(i).at(0),radius:0.2*i/line_path.len()+0.1,stroke:(paint:color))
          // }
        }
      }
    }

  })

}
#draw_diagram((line_paths,),padding: 10pt)

// example component
#let diagram_func(
    pos:(0,0,),
    cell_styling:(stroke:(paint:gray,thickness:1pt)),
    outline_styling:(stroke:(thickness:1pt)),
    name:[func],
    ..arg_list,
  ) = {
  let cells = ((content:name, pos: pos, span: (1,2)),)
  let func_name_cell = outline_paths(cells)
  func_name_cell.styling = safe_dict(dict:cell_styling,default:(stroke:(paint:gray,thickness:1pt)))
  let elements = (func_name_cell,)
  let horizontal = 0 
  arg_list = arg_list.pos()
  for arg in arg_list {
    let arg_name = arg.at("name", default:text("arg_" + str(horizontal)))
    let arg_span = arg.at("colspan", default:1)
    horizontal += 1
    let arg_cell = (content:arg_name,pos: (pos.at(0)+horizontal,pos.at(1),), span:(arg_span,1,))
    let arg_cell_outline = outline_paths((arg_cell,))
    arg_cell_outline.styling = safe_dict(dict:cell_styling,default: (stroke:(paint: gray,thickness:1pt)))
    cells.push(arg_cell)
    elements.push(arg_cell_outline)
  }
  let res = outline_paths(cells)
  res.styling = outline_styling
  elements.push(res)
  elements.push((type: "cell",data: cells, styling: cell_styling))
  return elements
}
#let diagram_box(content:none,pos:(0,0,),span:(1,1,),styling:(:)) = {
  let box_cells = ((content:content,pos:pos,span:span),)
  let box_outline = outline_paths(box_cells)
  box_outline.styling = styling
  return (box_outline,(type:"cell",data: box_cells))
}
// cell = (content:content,pos:(int,int),span:(int,int))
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
