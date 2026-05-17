class_name Ball
extends Node2D

signal reached_plate
signal caught_by_fielder(fielder_position: String)
signal landed(position: Vector2)

const GRAVITY := 200.0
const BASE_TRAVEL_TIME := 0.6

var velocity: Vector2 = Vector2.ZERO
var curve_factor: float = 0.0
var magic_element: String = ""
var is_in_flight: bool = false
var start_position: Vector2 = Vector2.ZERO
var target_position: Vector2 = Vector2.ZERO
var travel_time: float = BASE_TRAVEL_TIME
var elapsed: float = 0.0
var _curve_offset: float = 0.0

@onready var sprite: Sprite2D = $Sprite2D
@onready var trail: CPUParticles2D = $Trail if has_node("Trail") else null
@onready var shadow: Sprite2D = $Shadow if has_node("Shadow") else null

func _ready() -> void:
	is_in_flight = false

func _process(delta: float) -> void:
	if not is_in_flight:
		return
	elapsed += delta
	var t := clampf(elapsed / travel_time, 0.0, 1.0)
	var base_pos := start_position.lerp(target_position, t)
	_curve_offset = sin(t * PI) * curve_factor * 30.0
	var arc_height := sin(t * PI) * -40.0
	position = base_pos + Vector2(_curve_offset, arc_height)
	if shadow:
		shadow.position = Vector2(0.0, -arc_height)
		shadow.modulate.a = 1.0 - t * 0.5
	if trail:
		trail.emitting = true
	if t >= 1.0:
		_arrive()

func throw_pitch(from: Vector2, to: Vector2, speed: float, curve: float, element: String) -> void:
	start_position = from
	target_position = to
	position = from
	travel_time = clampf(BASE_TRAVEL_TIME * (20.0 / max(speed, 1.0)), 0.25, 1.2)
	curve_factor = curve
	magic_element = element
	elapsed = 0.0
	is_in_flight = true
	_apply_magic_visuals(element)

func throw_to_base(from: Vector2, to: Vector2) -> void:
	throw_pitch(from, to, 30.0, 0.0, "")

func _arrive() -> void:
	is_in_flight = false
	if trail:
		trail.emitting = false
	emit_signal("reached_plate")

func hit(direction: Vector2, power: float, is_home_run: bool) -> void:
	is_in_flight = true
	elapsed = 0.0
	var dist := power * 8.0 + randf_range(-20.0, 20.0)
	target_position = position + direction.normalized() * dist
	travel_time = 1.5 if is_home_run else 0.8
	curve_factor = 0.0
	magic_element = ""

func _apply_magic_visuals(element: String) -> void:
	if sprite == null:
		return
	match element:
		"fire": sprite.modulate = Color(1.0, 0.4, 0.1)
		"arcane": sprite.modulate = Color(0.7, 0.3, 1.0)
		"lightning": sprite.modulate = Color(1.0, 1.0, 0.2)
		"ice": sprite.modulate = Color(0.5, 0.8, 1.0)
		_: sprite.modulate = Color.WHITE

func reset() -> void:
	is_in_flight = false
	velocity = Vector2.ZERO
	curve_factor = 0.0
	magic_element = ""
	elapsed = 0.0
	if sprite:
		sprite.modulate = Color.WHITE
	if trail:
		trail.emitting = false
