extends Node2D
# Phones: the game fills the screen (turned sideways if the phone is upright) with
# see-through thumb controls on it. Each control just presses the matching key.

var host: Node2D
var turned := false   # phone upright, picture drawn on its side
var thumbs := OS.has_feature("web_android") or OS.has_feature("web_ios") or OS.has_feature("mobile")
var fingers := {}    # finger -> control name
var held := {}       # key -> true

func buttons() -> Array:   # name, centre, radius; none on menus, where you just tap
	if not (thumbs or turned) or not host.state in ["shore", "inside", "dive"]: return []
	return [["pad", Vector2(40, 134), 32.0], ["A", Vector2(298, 132), 15.0], ["B", Vector2(266, 154), 13.0],
		["X", Vector2(298, 164), 12.0], ["RUN", Vector2(266, 122), 12.0]]

func _process(_dt: float) -> void:
	var win := get_window()
	var upright := win.size.y > win.size.x
	if upright != turned: turn(upright)
	host.thumbs = thumbs or turned
	if host.thumbs and host.last_input == "key": host.last_input = "pad"   # hints name A and B
	if not fingers.is_empty() and buttons().is_empty(): release_all()
	queue_redraw()

func turn(on: bool) -> void:
	turned = on
	release_all()
	get_window().content_scale_size = Vector2i(180, 320) if on else Vector2i(320, 180)
	# also moves taps back into game coordinates
	get_viewport().global_canvas_transform = Transform2D(PI / 2, Vector2(180, 0)) if on else Transform2D.IDENTITY

func key(code: int, down: bool) -> void:
	if held.has(code) == down: return
	if down: held[code] = true
	else: held.erase(code)
	var ev := InputEventKey.new()
	ev.physical_keycode = code
	ev.keycode = code
	ev.pressed = down
	Input.parse_input_event(ev)

func release_all() -> void:
	for code in held.keys(): key(code, false)
	fingers.clear()

func code_for(name: String) -> int:
	if name == "A": return KEY_SPACE
	if name == "B" or name == "MENU": return KEY_ESCAPE
	if name == "RUN": return KEY_SHIFT
	return host.save.keys[5] if host.state == "dive" else KEY_X

# the stick holds up to two direction keys at once
# the stick holds up to two direction keys at once
func steer(at: Vector2) -> void:
	var d := at - Vector2(40, 134)
	for side in [[0, d.y < -7], [1, d.y > 7], [2, d.x < -7], [3, d.x > 7]]:
		key(host.save.keys[side[0]], side[1] and absf(d[1 if side[0] < 2 else 0]) > d.length() * 0.38)

func hit(at: Vector2) -> String:
	for b in buttons():
		if at.distance_to(b[1]) <= b[2] + 4: return b[0]
	return ""

func down(finger: int, at: Vector2) -> void:
	var name := hit(at)
	if name == "": return
	fingers[finger] = name
	if name == "pad": steer(at)
	else: key(code_for(name), true)

func up(finger: int) -> void:
	if not fingers.has(finger): return
	if fingers[finger] == "pad":
		for i in 4: key(host.save.keys[i], false)
	else:
		for code in [code_for(fingers[finger]), KEY_X]: key(code, false)
	fingers.erase(finger)

# children see input first, so a touch on a control never reaches the game under it
func _input(ev: InputEvent) -> void:
	if ev is InputEventScreenTouch:
		if not ev.pressed and fingers.has(ev.index): up(ev.index)
		elif ev.pressed and hit(ev.position) != "": down(ev.index, ev.position)
		else: return
	elif ev is InputEventScreenDrag:
		if not fingers.has(ev.index): return
		if fingers[ev.index] == "pad": steer(ev.position)
	elif ev is InputEventMouse:
		if hit(ev.position) == "": return
	else: return
	get_viewport().set_input_as_handled()

func _draw() -> void:
	var font := ThemeDB.fallback_font
	for b in buttons():
		var on: bool = b[0] in fingers.values()
		draw_circle(b[1], b[2], Color(0.45, 0.38, 0.6, 0.65) if on else Color(0.1, 0.08, 0.2, 0.35))
		draw_arc(b[1], b[2], 0, TAU, 32, Color(1, 1, 1, 0.45), 1.0)
		if b[0] == "pad":
			for i in 4:
				var dir: Vector2 = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][i]
				var tip: Vector2 = b[1] + dir * 27
				draw_colored_polygon(PackedVector2Array([tip, tip - dir * 8 + dir.orthogonal() * 6, tip - dir * 8 - dir.orthogonal() * 6]), Color(1, 1, 1, 0.9 if held.has(host.save.keys[i]) else 0.5))
		else: draw_string(font, b[1] + Vector2(-b[2], 3), b[0], HORIZONTAL_ALIGNMENT_CENTER, b[2] * 2, 11 if b[0].length() == 1 else 8, Color(1, 1, 1, 0.75))
