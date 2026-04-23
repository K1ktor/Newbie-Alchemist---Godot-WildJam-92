@tool
extends RigidBody3D
class_name Pickable

@export var data : PickableData
@onready var mesh: MeshInstance3D = $MeshInstance3D
@onready var collision : CollisionShape3D = $CollisionShape3D
@onready var name_label : Label3D = $Label3D

var emission_intensity: float = 0.5
var follow_speed: float = 10.0  

var _original_material: Material
var _highlight_material: StandardMaterial3D
var _is_held: bool = false

var _previous_position: Vector3
var _throw_velocity: Vector3

var should_disapear = false

var drop_velocity_factor = 0.05
var tween : Tween
@onready var drop_audio: AudioStreamPlayer3D = $audio

func _ready() -> void:
	scale = Vector3.ZERO
	freeze = true
	var tween = create_tween()
	tween.set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "scale", Vector3.ONE, 0.3)

	if data:
		mesh.mesh = data.mesh.duplicate()
		collision.shape = data.mesh.create_trimesh_shape()
		name_label.text = data.name
		drop_audio.stream = data.sound

	drop_audio.volume_db = -80
	
	await tween.finished
	freeze = false
	
	await get_tree().create_timer(1.0).timeout
	drop_audio.volume_db = 0


func pick_up():
	_is_held = true
	unhighlight()
	set_collision_layer(0)
	set_collision_mask(0)
	if self is RigidBody3D:
		freeze = true
		linear_velocity = Vector3.ZERO
		angular_velocity = Vector3.ZERO

func follow_target(target_pos: Vector3):
	_previous_position = global_position
	global_position = global_position.lerp(target_pos, follow_speed * get_process_delta_time())
	_throw_velocity = (global_position - _previous_position) / get_process_delta_time()

func drop():
	_is_held = false
	set_collision_layer(1)
	set_collision_mask(1)
	freeze = false
	linear_velocity = _throw_velocity

func highlight():
	if not mesh or not mesh.mesh:
		return

	name_label.visible = true

	for i in range(mesh.mesh.get_surface_count()):
		_original_material = mesh.mesh.surface_get_material(i)

		if not _original_material:
			return

		_highlight_material = _original_material.duplicate()

		if _highlight_material is StandardMaterial3D:
			_highlight_material.emission_enabled = true
			_highlight_material.emission = _highlight_material.albedo_color
			_highlight_material.emission_energy_multiplier = emission_intensity
			mesh.set_surface_override_material(i, _highlight_material)

func unhighlight():
	if mesh:
		name_label.visible = false
		for i in range(mesh.mesh.get_surface_count()):
			mesh.set_surface_override_material(i, null)

func _physics_process(delta: float) -> void:
	name_label.global_position = global_position + Vector3.UP * 0.3

	if should_disapear:
		_is_held = true
		mesh.scale = mesh.scale.move_toward(Vector3.ZERO, delta * 5)
		if mesh.scale.x < 0.01:
			queue_free()

func disapear():
	drop_audio.volume_db = -80
	should_disapear = true


func _on_body_entered(body: Node) -> void:
	if self.linear_velocity.length() >= drop_velocity_factor:
		drop_audio.pitch_scale = randf_range(0.9, 1.4)
		drop_audio.play()
