extends RefCounted

const INK := Color("101e25")
const PAPER := Color("f4efe5")
const AMBER := Color("ffce88")
const MINT := Color("a4e1d3")
const DIM := Color("b5c6cc")
const GLASS := Color("0d1921e8")


static func surface(color: Color, padding_x := 0, padding_y := 0, edge := Color.TRANSPARENT) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = color
	s.content_margin_left = padding_x
	s.content_margin_right = padding_x
	s.content_margin_top = padding_y
	s.content_margin_bottom = padding_y
	s.border_color = edge
	if edge.a > 0.0:
		s.set_border_width_all(2)
	s.set_corner_radius_all(4)
	return s


static func label(parent: Node, copy: String, points: int, color := PAPER, wrap := false) -> Label:
	var l := Label.new()
	l.text = copy
	l.add_theme_font_size_override("font_size", points)
	l.add_theme_color_override("font_color", color)
	if wrap:
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


static func stack(parent: Node, gap := 12) -> VBoxContainer:
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", gap)
	parent.add_child(v)
	return v


static func plate(parent: Node, color := GLASS, x := 26, y := 20) -> PanelContainer:
	var p := PanelContainer.new()
	p.add_theme_stylebox_override("panel",surface(color,x,y))
	parent.add_child(p)
	return p
