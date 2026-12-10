class_name WeaponData
extends Resource

enum WeaponStyle {
	LONGSWORD,
	CLEAVER,
	POLEARM
}

@export var weapon_id: StringName = &"vanguard"
@export var display_name: String = "Vanguard"
@export var subtitle: String = "Null-Iron Straight Longsword"
@export var style: WeaponStyle = WeaponStyle.LONGSWORD
@export var icon_path: String = "res://assets/ui/icons/icon_vanguard.png"

@export_group("Combat Stats")
@export var base_damage: float = 19.0
@export var posture_damage: float = 21.0
@export var stamina_cost: float = 10.0
@export var heavy_stamina_cost: float = 24.0
@export var swing_speed_mult: float = 1.12
@export var knockback: float = 4.2
@export var hit_stop: float = 0.046
@export var deflect_window_bonus: float = 0.02
@export var hitbox_scale: Vector3 = Vector3(1.0, 1.0, 1.0)
@export var trail_tip_y: float = 1.15
@export var trail_color: Color = Color(0.88, 0.90, 0.94, 0.38)

@export_group("Weapon Art")
@export var art_name: String = "Ashen Cross"
@export var art_stamina_cost: float = 22.0
@export var art_damage_mult: float = 2.35
@export var art_posture_mult: float = 2.50

@export_group("Weapon Audio")
@export var swing_sfx_a: String = "res://assets/audio/weapons/light_steel_swing_01.wav"
@export var swing_sfx_b: String = "res://assets/audio/weapons/light_steel_swing_02.wav"
@export var impact_sfx: String = "res://assets/audio/weapons/light_steel_impact_01.wav"
@export var deflect_sfx: String = "res://assets/audio/weapons/light_steel_deflect_01.wav"
