class_name MaterialLib
extends RefCounted

static var _toon_shader: Shader = preload("res://shaders/stylized_toon.gdshader")
static var _water_shader: Shader = preload("res://shaders/magic_water.gdshader")
static var _crystal_shader: Shader = preload("res://shaders/crystal_glow.gdshader")
static var _cache: Dictionary = {}

static func toon(
	key: String,
	albedo: Color,
	shadow: Color = Color(0.28, 0.24, 0.40),
	emission: Color = Color.BLACK,
	emission_power: float = 0.0,
	wind: float = 0.0,
	roughness: float = 0.84,
	rim_strength: float = 0.35
) -> ShaderMaterial:
	if _cache.has(key):
		return _cache[key]
	var mat := ShaderMaterial.new()
	mat.shader = _toon_shader
	mat.set_shader_parameter("albedo_color", albedo)
	mat.set_shader_parameter("shadow_color", shadow)
	mat.set_shader_parameter("emission_color", emission)
	mat.set_shader_parameter("emission_strength", emission_power)
	mat.set_shader_parameter("wind_strength", wind)
	mat.set_shader_parameter("roughness_val", roughness)
	mat.set_shader_parameter("rim_strength", rim_strength)
	_cache[key] = mat
	return mat

static func crystal(key: String, base_col: Color, glow_col: Color, phase: float = 0.0, intensity: float = 1.6) -> ShaderMaterial:
	if _cache.has(key):
		return _cache[key]
	var mat := ShaderMaterial.new()
	mat.shader = _crystal_shader
	mat.set_shader_parameter("base_color", base_col)
	mat.set_shader_parameter("glow_color", glow_col)
	mat.set_shader_parameter("phase_offset", phase)
	mat.set_shader_parameter("pulse_intensity", intensity)
	_cache[key] = mat
	return mat

static func magic_water() -> ShaderMaterial:
	if _cache.has("magic_water"):
		return _cache["magic_water"]
	var mat := ShaderMaterial.new()
	mat.shader = _water_shader
	_cache["magic_water"] = mat
	return mat

static func glow_unshaded(key: String, col: Color, emission_energy: float = 1.5) -> StandardMaterial3D:
	if _cache.has(key):
		return _cache[key]
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col * emission_energy
	_cache[key] = mat
	return mat
