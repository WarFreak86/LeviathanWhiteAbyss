class_name SailingEnvironment
extends Node

@export_range(-180.0, 180.0, 1.0) var wind_angle_degrees: float = -38.0
@export_range(0.0, 80.0, 0.5) var wind_strength: float = 18.0
@export_range(-180.0, 180.0, 1.0) var current_angle_degrees: float = 112.0
@export_range(0.0, 30.0, 0.5) var current_strength: float = 4.5
@export_range(0.0, 20.0, 0.25) var wave_strength: float = 3.5
@export_range(0.05, 3.0, 0.05) var wave_frequency: float = 0.65
@export_range(0.0, 0.1, 0.001) var wave_spatial_frequency: float = 0.012

var depth_weather_intensity: float = 1.0


func get_wind_direction() -> Vector2:
	return Vector2.UP.rotated(deg_to_rad(wind_angle_degrees)).normalized()


func get_wind_force() -> Vector2:
	return get_wind_direction() * get_effective_wind_strength()


func get_effective_wind_strength() -> float:
	return wind_strength * depth_weather_intensity


func get_current_force() -> Vector2:
	return Vector2.UP.rotated(
		deg_to_rad(current_angle_degrees)
	).normalized() * current_strength * depth_weather_intensity


func get_wave_force(world_position: Vector2, elapsed_time: float) -> Vector2:
	var phase := (
		elapsed_time * wave_frequency
		+ world_position.x * wave_spatial_frequency
		+ world_position.y * wave_spatial_frequency * 0.45
	)
	var wave_direction := get_wind_direction().rotated(PI * 0.5)
	return (
		wave_direction
		* sin(phase)
		* wave_strength
		* depth_weather_intensity
	)


func set_depth_weather_intensity(intensity: float) -> void:
	depth_weather_intensity = maxf(intensity, 0.0)


func get_wind_cardinal() -> String:
	var direction := get_wind_direction()
	var angle := wrapf(rad_to_deg(direction.angle()) + 90.0, 0.0, 360.0)
	var names := PackedStringArray(["N", "NE", "E", "SE", "S", "SW", "W", "NW"])
	return names[int(round(angle / 45.0)) % names.size()]
