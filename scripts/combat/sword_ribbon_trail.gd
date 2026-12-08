class_name SwordRibbonTrail
extends MeshInstance3D

## Dynamic world-space curved sword swing ribbon trail (Sekiro / Bloodborne style).
## Samples actual blade base & tip positions each frame and renders a smooth
## vertex-color alpha-faded arc — zero flat rectangular PlaneMesh slabs!

@export var max_points: int = 12
@export var point_lifetime: float = 0.16
@export var trail_color: Color = Color(0.88, 0.90, 0.94, 0.42)
@export var edge_color: Color = Color(0.95, 0.96, 1.0, 0.52)

var _blade_root: Node3D = null
var _base_local: Vector3 = Vector3(0.0, 0.18, 0.0)
var _tip_local: Vector3 = Vector3(0.0, 1.15, 0.0)
var _emitting: bool = false
var _emit_timer: float = 0.0

# Each entry: { "base": Vector3, "tip": Vector3, "age": float }
var _samples: Array[Dictionary] = []
var _imm: ImmediateMesh = null
var _mat: StandardMaterial3D = null


func setup(blade_root: Node3D, base_y: float, tip_y: float, col: Color, edge_col: Color) -> void:
	_blade_root = blade_root
	_base_local = Vector3(0.0, base_y, 0.0)
	_tip_local = Vector3(0.0, tip_y, 0.0)
	trail_color = col
	edge_color = edge_col
	top_level = true
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF

	_imm = ImmediateMesh.new()
	mesh = _imm

	_mat = StandardMaterial3D.new()
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.vertex_color_use_as_albedo = true
	_mat.no_depth_test = false
	material_override = _mat


func start_trail(duration: float, col: Color = Color(-1, -1, -1, -1)) -> void:
	if col.r >= 0.0:
		trail_color = col
		edge_color = Color(minf(col.r + 0.12, 1.0), minf(col.g + 0.12, 1.0), minf(col.b + 0.12, 1.0), minf(col.a + 0.10, 0.65))
	_emitting = true
	_emit_timer = duration
	_samples.clear()
	_push_sample()


func stop_trail() -> void:
	_emitting = false
	_emit_timer = 0.0


func _process(delta: float) -> void:
	if _blade_root == null or not is_instance_valid(_blade_root):
		return

	if _emitting:
		_emit_timer -= delta
		_push_sample()
		if _emit_timer <= 0.0:
			_emitting = false

	# Age and prune old samples
	var i := _samples.size() - 1
	while i >= 0:
		_samples[i]["age"] = float(_samples[i]["age"]) + delta
		if float(_samples[i]["age"]) >= point_lifetime:
			_samples.remove_at(i)
		i -= 1

	_rebuild_mesh()


func _push_sample() -> void:
	var b_pos: Vector3 = _blade_root.to_global(_base_local)
	var t_pos: Vector3 = _blade_root.to_global(_tip_local)
	if _samples.size() > 0:
		var last_tip: Vector3 = _samples[_samples.size() - 1]["tip"]
		if last_tip.distance_squared_to(t_pos) < 0.0004:
			return
	_samples.append({ "base": b_pos, "tip": t_pos, "age": 0.0 })
	while _samples.size() > max_points:
		_samples.pop_front()


func _rebuild_mesh() -> void:
	if _imm == null:
		return
	_imm.clear_surfaces()
	var n := _samples.size()
	if n < 2:
		return

	_imm.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
	for i in range(n):
		var s: Dictionary = _samples[i]
		var age_frac := clampf(float(s["age"]) / point_lifetime, 0.0, 1.0)
		var pos_frac := float(i) / float(n - 1)  # 0 = oldest tail, 1 = newest blade edge
		var fade := pow(pos_frac, 1.6) * (1.0 - age_frac)

		var base_p: Vector3 = s["base"]
		var tip_p: Vector3 = s["tip"]
		# Taper tail slightly toward tip so trailing edge curves to a sharp crescent
		var inner_p := base_p.lerp(tip_p, 0.25 + (1.0 - pos_frac) * 0.45)

		var c_inner := Color(trail_color.r, trail_color.g, trail_color.b, 0.0)
		var c_outer := Color(edge_color.r, edge_color.g, edge_color.b, edge_color.a * fade)

		_imm.surface_set_color(c_inner)
		_imm.surface_add_vertex(inner_p)
		_imm.surface_set_color(c_outer)
		_imm.surface_add_vertex(tip_p)
	_imm.surface_end()
