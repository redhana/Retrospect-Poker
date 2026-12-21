class_name GameMenu
extends CanvasLayer
## A modal menu used for two jobs: the in-game pause screen and the end-of-game screen.
##
## Build it once (it constructs its own UI in _ready), then show it and wait for a pick:
##     var id := await menu.choose("PAUSED", [{"id": "resume", "text": "Resume"}], true, true)
## `dismissible` lets Esc close the menu (returns an empty id); `pauses` freezes the game tree
## while the menu is up. `show_rules` adds a "How to Play" row that opens the rulebook in place.

signal chosen(id: String)

var _root: Control
var _title: Label
var _subtitle: Label
var _entries: VBoxContainer
var _rules_row: Control
var _rules_panel: Control

var _dismissible := false
var _pauses := false
var _open := false
var _prev_mouse := Input.MOUSE_MODE_VISIBLE


func _init() -> void:
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS     # keep working while the game tree is paused


func _ready() -> void:
	_build()
	_set_shown(false)


## Hide/show the whole menu. When closed the root Control is hidden AND ignores the mouse,
## so it can never swallow clicks meant for the game or the title screen behind it.
func _set_shown(on: bool) -> void:
	visible = on
	if _root:
		_root.visible = on
		_root.mouse_filter = Control.MOUSE_FILTER_STOP if on else Control.MOUSE_FILTER_IGNORE


func _build() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP   # swallow clicks so the game UI can't be used
	add_child(_root)

	var shade := ColorRect.new()
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.color = Color(0, 0, 0, 0.40)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(shade)

	var center := CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(center)

	# Keep the complete 16:9 map inside the viewport; controls use its clear central page.
	var panel := Control.new()
	panel.custom_minimum_size = Vector2(1100, 619)
	center.add_child(panel)

	var parchment := UIStyle.parchment_background()
	parchment.set_anchors_preset(Control.PRESET_CENTER)
	parchment.size = Vector2(750, 422)
	parchment.position = -parchment.size / 2
	panel.add_child(parchment)
	
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 330)
	margin.add_theme_constant_override("margin_right", 330)
	margin.add_theme_constant_override("margin_top", 150)
	margin.add_theme_constant_override("margin_bottom", 120)
	panel.add_child(margin)

	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 14)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	margin.add_child(col)

	_title = UIStyle.menu_label("", 40, UIStyle.PARCH_INK)
	_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_title)

	_subtitle = UIStyle.menu_label("", 22, UIStyle.PARCH_ORNAMENT)
	_subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	col.add_child(_subtitle)

	var gap := Control.new()
	gap.custom_minimum_size = Vector2(0, 12)
	col.add_child(gap)

	_entries = VBoxContainer.new()
	_entries.add_theme_constant_override("separation", 12)
	col.add_child(_entries)

	var rules_btn := UIStyle.menu_button("How to Play", 25, UIStyle.PARCH_INK,
		UIStyle.PARCH_INK_HOVER, UIStyle.PARCH_ORNAMENT, false)
	rules_btn.pressed.connect(_show_rules)
	_rules_row = rules_btn.get_parent()
	col.add_child(_rules_row)
	_rules_row.visible = false


## Show the menu and wait for the player to choose. Returns the chosen entry's id,
## or "" if the player dismissed it with Esc.
func choose(title_text: String, entries: Array, dismissible: bool, pauses: bool,
		show_rules := false, subtitle := "") -> String:
	if not is_inside_tree():
		return ""

	_title.text = title_text
	_subtitle.text = subtitle
	_subtitle.visible = subtitle != ""

	for c in _entries.get_children():
		c.queue_free()
	for e in entries:
		var entry_id: String = e.get("id", e.get("text", ""))
		var b: Button = UIStyle.menu_button(e.get("text", ""), 28, UIStyle.PARCH_INK,
			UIStyle.PARCH_INK_HOVER, UIStyle.PARCH_ORNAMENT, false)
		b.pressed.connect(_pick.bind(entry_id))
		_entries.add_child(b.get_parent())

	_rules_row.visible = show_rules
	_dismissible = dismissible
	_pauses = pauses
	if _rules_panel and is_instance_valid(_rules_panel):
		_rules_panel.visible = false

	_prev_mouse = Input.mouse_mode
	_set_shown(true)
	_open = true
	if pauses:
		get_tree().paused = true
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE

	var id: String = await chosen
	_close()
	return id


func _pick(id: String) -> void:
	if not _open:
		return
	_open = false
	_set_shown(false)
	chosen.emit(id)


func _close() -> void:
	if _pauses:
		get_tree().paused = false
	_set_shown(false)
	_open = false
	Input.mouse_mode = _prev_mouse


func _unhandled_input(event: InputEvent) -> void:
	if not _open:
		return
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_ESCAPE:
		get_viewport().set_input_as_handled()
		if _rules_panel and is_instance_valid(_rules_panel) and _rules_panel.visible:
			_hide_rules()
		elif _dismissible:
			_pick("")


func _show_rules() -> void:
	if _rules_panel and is_instance_valid(_rules_panel):
		_rules_panel.visible = true
		return
	_rules_panel = Rules.make_panel(_hide_rules)
	_root.add_child(_rules_panel)


func _hide_rules() -> void:
	if _rules_panel and is_instance_valid(_rules_panel):
		_rules_panel.visible = false
