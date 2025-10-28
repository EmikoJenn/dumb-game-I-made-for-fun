extends Node

class_name Utils

static func get_key_from_coords(coords: Vector3i) -> String:
	var coord_array = [coords.x, coords.y, coords.z]
	return ",".join(coord_array)

static func get_coords_from_key(key: String) -> Vector3i:
	var coord_array = key.split(",")
	return Vector3i(int(coord_array[0]), int(coord_array[1]), int(coord_array[2]))

static func get_side_key(coords: Vector3i, side: String) -> String:
	var new_c = {
		"x": coords.x,
		"y": coords.y,
		"z": coords.z,
	}
	if (side == Types.Sides.TOP):
		new_c.y += 1
	elif (side == Types.Sides.BOTTOM):
		new_c.y -= 1
	elif (side == Types.Sides.RIGHT):
		new_c.x += 1
	elif (side == Types.Sides.LEFT):
		new_c.x -= 1
	elif (side == Types.Sides.BACK):
		new_c.z += 1
	elif (side == Types.Sides.FORWARD):
		new_c.z -= 1
	
	return get_key_from_coords(Vector3i(new_c.x, new_c.y, new_c.z))

static func is_inner_face(coords: Vector3i, side: String, max_c: int, min_c: int = 0) -> bool:
	if (
		(coords.y >= max_c and side == Types.Sides.TOP) or
		(coords.y <= min_c and side == Types.Sides.BOTTOM) or
		(coords.x >= max_c and side == Types.Sides.RIGHT) or
		(coords.x <= min_c and side == Types.Sides.LEFT) or
		(coords.z >= max_c and side == Types.Sides.BACK) or
		(coords.z <= min_c and side == Types.Sides.FORWARD)
		):
		return false
	else:
		return true

static func get_cross_limits_key(coords: Vector3i, side: String, max_c: int, min_c: int = 0) -> String:
	if (side not in Types.Sides):
		push_error("Invalid ", side)
	var new_coords = {"x": coords.x, "y": coords.y, "z": coords.z}
	
	if (side == Types.Sides.TOP):
		new_coords.y = min_c
	elif (side == Types.Sides.BOTTOM):
		new_coords.y = max_c
	elif (side == Types.Sides.RIGHT):
		new_coords.x = min_c
	elif (side == Types.Sides.LEFT):
		new_coords.x = max_c
	elif (side == Types.Sides.BACK):
		new_coords.z = min_c
	elif (side == Types.Sides.FORWARD):
		new_coords.z = max_c
	
	return get_key_from_coords(Vector3i(new_coords.x, new_coords.y, new_coords.z))

static func perlin_noise(size: int, x: float, y: float, height_intensity: float = 5, height_offset := 60, frequency := 0.5) -> int:
	var noise_scale: Vector2i = Vector2i.ONE
	var noise_offset: Vector2i = Vector2i.ZERO
	var noise = FastNoiseLite.new()
	#var rng := RandomNumberGenerator.new()
	#rng.randomize()
	#noise.seed = rng.randi()
	noise.noise_type = FastNoiseLite.TYPE_PERLIN
	noise.frequency = frequency
	
	var perlin_coord_x: float = float(noise_offset.x + x) / float(size * noise_scale.x)
	var perlin_coord_y: float = float(noise_offset.y + y) / float(size * noise_scale.y)
	
	var perlin_noise_val = noise.get_noise_2d(perlin_coord_x, perlin_coord_y)
	var scaled_noise = (perlin_noise_val * height_intensity) + height_offset
	
	return scaled_noise
