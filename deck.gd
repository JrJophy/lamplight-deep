extends Node2D
# Portrait phones: the game sits on top, thumb controls below. Each control just
# presses the matching keyboard key, so every screen works without changes.

const TOP := 180.0   # where the game picture ends

var host: Node2D
var tall := 0.0      # picture height in game pixels; 0 while the screen is wide
var fingers := {}    # finger -> control name
var held := {}       # key -> true

func buttons() -> Array:   # name, centre, radius
	return [["pad", Vector2(76, tall - 150), 58.0], ["A", Vector2(276, tall - 170), 28.0], ["B", Vector2(222, tall - 128), 24.0],
		["X", Vector2(276, tall - 104), 24.0], ["RUN", Vector2(214, tall - 198), 22.0], ["MENU", Vector2(160, tall - 36), 20.0]]

func _process(_dt: float) -> void:
	var win := get_window()
	var want := 0.0
	if win.size.y > win.size.x: want = roundf(320.0 * win.size.y / win.size.x)
	if want != tall: resize(want)
	if tall > 0 and host.last_input == "key": host.last_input = "pad"   # hints name A and B
	queue_redraw()

func resize(height: float) -> void:
	tall = height
	release_all()
	get_window().content_scale_size = Vector2i(320, int(tall) if tall > 0 else 180)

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
func steer(at: Vector2) -> void:
	var d := at - Vector2(buttons()[0][1])
	var dead := 12.0
	for side in [[0, d.y < -dead], [1, d.y > dead], [2, d.x < -dead], [3, d.x > dead]]:
		key(host.save.keys[side[0]], side[1] and absf(d[1 if side[0] < 2 else 0]) > d.length() * 0.38)

func down(finger: int, at: Vector2) -> void:
	for b in buttons():
		if at.distance_to(b[1]) <= b[2] + 8:
			fingers[finger] = b[0]
			if b[0] == "pad": steer(at)
			else: key(code_for(b[0]), true)
			return

func up(finger: int) -> void:
	if not fingers.has(finger): return
	if fingers[finger] == "pad":
		for i in 4: key(host.save.keys[i], false)
	else:
		for code in [code_for(fingers[finger]), KEY_X]: key(code, false)
	fingers.erase(finger)

# children see input first, so nothing below the picture reaches the game
func _input(ev: InputEvent) -> void:
	if tall <= 0: return
	if ev is InputEventScreenTouch:
		if not ev.pressed and fingers.has(ev.index): up(ev.index)
		elif ev.pressed and ev.position.y > TOP: down(ev.index, ev.position)
		else: return
	elif ev is InputEventScreenDrag:
		if fingers.get(ev.index, "") == "pad": steer(ev.position)
		elif ev.position.y <= TOP and not fingers.has(ev.index): return
	elif ev is InputEventMouse:
		if ev.position.y <= TOP: return
	else: return
	get_viewport().set_input_as_handled()

func _draw() -> void:
	if tall <= 0: return
	draw_rect(Rect2(0, TOP, 320, tall - TOP), Color("181428"))
	draw_rect(Rect2(0, TOP, 320, 3), Color("8c7048"))
	var font := ThemeDB.fallback_font
	for b in buttons():
		var on: bool = b[0] in fingers.values()
		draw_circle(b[1], b[2], Color("6b5a8c") if on else Color("3a3458"))
		draw_arc(b[1], b[2], 0, TAU, 32, Color("c8c0e8"), 1.5)
		if b[0] == "pad":
			for i in 4:
				var dir: Vector2 = [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT][i]
				var tip: Vector2 = b[1] + dir * 46
				draw_colored_polygon(PackedVector2Array([tip, tip - dir * 14 + dir.orthogonal() * 11, tip - dir * 14 - dir.orthogonal() * 11]), Color.WHITE if held.has(host.save.keys[i]) else Color("c8c0e8"))
			draw_circle(b[1], 14, Color("282440"))
		else: draw_string(font, b[1] + Vector2(-b[2], 5), b[0], HORIZONTAL_ALIGNMENT_CENTER, b[2] * 2, 14 if b[0].length() == 1 else 10, Color.WHITE)
