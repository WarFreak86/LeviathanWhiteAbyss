extends PanelContainer

@export var cannon_path: NodePath

@onready var cannon: HarpoonCannon = get_node(cannon_path)
@onready var status_label: Label = %HarpoonStatusLabel
@onready var tension_bar: ProgressBar = %TensionBar
@onready var target_label: Label = %BeastStatusLabel


func _ready() -> void:
	tension_bar.max_value = cannon.line_break_tension


func _process(_delta: float) -> void:
	tension_bar.value = cannon.line_tension
	if cannon.has_attached_line():
		status_label.text = "HARPOON  TETHERED%s" % (
			"  WEAK POINT" if cannon.attached_to_weak_point else ""
		)
	elif cannon.cooldown_remaining > 0.0:
		status_label.text = "HARPOON  RECOVERING %.1fs" % cannon.cooldown_remaining
	else:
		status_label.text = "HARPOON  READY"
	var beasts := get_tree().get_nodes_in_group("sea_beasts")
	if beasts.is_empty():
		target_label.text = "NO BEAST SIGHTED  [F7]"
		return
	var beast := beasts.back() as TestSeaBeast
	for candidate: Node in beasts:
		if candidate is TestSeaBeast and not (candidate as TestSeaBeast).is_inactive():
			beast = candidate as TestSeaBeast
			break
	target_label.text = "SCARBACK  %d/%d  %s" % [
		roundi(beast.current_health),
		roundi(beast.maximum_health),
		String(beast.state).to_upper(),
	]
