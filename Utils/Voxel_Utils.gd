extends Node
class_name Voxel_Utils

static func new_instance(chunk_coords: Vector3i, relative_coords: Vector3i, size: int, height_gen: int) -> Dictionary:
	var physical_coords = Vector3i(
		relative_coords.x + (chunk_coords.x * size),
		relative_coords.y + (chunk_coords.y * size),
		relative_coords.z + (chunk_coords.z * size),
	)
	var type := _set_types(physical_coords.y, height_gen)
	var opaque = type in Types.BlockOpaqueTypes
	
	return {
		"physical_coords": physical_coords,
		"relative_coords": relative_coords,
		"chunk_coords": chunk_coords,
		"size": 1,
		"is_voxel": true,
		"chunk_size": size,
		"type": type,
		#"is_visible": not opaque,
		"is_opaque": opaque,
		"faces": {}
	}

static func generate(parent_node: Node3D, voxel_data: Dictionary):
	if (not voxel_data.is_opaque):
		for side in Types.Sides.keys():
			if (voxel_data.faces[side]):
				_generate_face(parent_node, voxel_data, side)



static func set_faces(world: WorldData, voxel_data: Dictionary):
	var faces : Dictionary
	var voxel_coords = voxel_data.relative_coords
	var chunk_coords = voxel_data.chunk_coords
	
	var chunk_key := Utils.get_key_from_coords(chunk_coords)
	
	for side in Types.Sides.keys():
		var is_inner_face: bool = Utils.is_inner_face(voxel_coords, side, voxel_data.chunk_size - 1)
		
		if (is_inner_face):
			var side_voxel_key = Utils.get_side_key(voxel_coords, side)
			var side_voxel = world.get_voxel(chunk_key, side_voxel_key)
			
			faces[side] = side_voxel.is_opaque if side_voxel.has("is_opaque") else false
		else:
			var side_chunk_key := Utils.get_side_key(chunk_coords, side)
			var side_voxel_key = Utils.get_cross_limits_key(voxel_coords, side, voxel_data.chunk_size - 1)
			var side_voxel: Dictionary = world.get_voxel(side_chunk_key, side_voxel_key)
			
			faces[side] = side_voxel.is_opaque if side_voxel.has("is_opaque") else false
	
	voxel_data.faces = faces
	return voxel_data

static func _set_types(y: int, top_limit: int) -> String :
	if y == top_limit:
		return Types.BlockTypes.GRASS
	elif y < top_limit && y > top_limit - 4:
		return Types.BlockTypes.DIRT
	elif y <= top_limit - 4 && y > 0:
		return Types.BlockTypes.STONE
	elif y <= 0:
		return Types.BlockTypes.LIMIT
	else:
		return Types.BlockTypes.AIR

static func _set_material(type: String, side: String) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	
	if (type == Types.BlockTypes.GRASS and side == Types.Sides.TOP):
		material.albedo_color = Color("#6df59b")
	elif (type == Types.BlockTypes.LIMIT):
		material.albedo_color = Color.BLACK
	else:
		material.albedo_texture = Textures.block[type][side]
		material.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	
	return material

static func _generate_face(parent_node: Node3D, voxel_data: Dictionary, side: String):
	var static_body = StaticBody3D.new()
	
	var mesh_instance = MeshInstance3D.new()
	var collision_instance = CollisionShape3D.new()
	
	var mesh: ArrayMesh = ArrayMesh.new()
	var collision_shape = ConcavePolygonShape3D.new()
	var face_data: Dictionary
	
	if (side == Types.Sides.TOP):
		face_data = _generate_top_face_mesh(voxel_data.physical_coords, voxel_data.size)
	if (side == Types.Sides.BOTTOM):
		face_data = _generate_bottom_face_mesh(voxel_data.physical_coords, voxel_data.size)
	if (side == Types.Sides.RIGHT):
		face_data = _generate_right_face_mesh(voxel_data.physical_coords, voxel_data.size)
	if (side == Types.Sides.LEFT):
		face_data = _generate_left_face_mesh(voxel_data.physical_coords, voxel_data.size)
	if (side == Types.Sides.BACK):
		face_data = _generate_back_face_mesh(voxel_data.physical_coords, voxel_data.size)
	if (side == Types.Sides.FORWARD):
		face_data = _generate_forward_face_mesh(voxel_data.physical_coords, voxel_data.size)
	
	var mesh_data := []
	mesh_data.resize(mesh.ARRAY_MAX)
	mesh_data[mesh.ARRAY_VERTEX] = face_data.vertices
	mesh_data[mesh.ARRAY_INDEX] = face_data.indices
	mesh_data[mesh.ARRAY_NORMAL] = face_data.normals
	mesh_data[mesh.ARRAY_NORMAL] = face_data.normals
	mesh_data[mesh.ARRAY_TEX_UV] = face_data.uvs
	
	var material = _set_material(voxel_data.type, side)
	
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, mesh_data)
	collision_shape.data = mesh.get_faces()
	
	collision_instance.shape = collision_shape
	
	mesh.surface_set_material(0, material)
	mesh_instance.mesh = mesh
	
	static_body.add_child(mesh_instance)
	static_body.add_child(collision_instance)
	
	parent_node.add_child(static_body)

static func _generate_top_face_mesh(coords: Vector3i, size: int):
	var vertices := PackedVector3Array([
		Vector3(coords.x, coords.y, coords.z),
		Vector3(coords.x + size, coords.y, coords.z),
		Vector3(coords.x + size, coords.y, coords.z + size),
		Vector3(coords.x, coords.y, coords.z + size),
	])
	var indices := PackedInt32Array([
		0, 1, 2,
		0, 2, 3,
	])
	var normals := PackedVector3Array([
		Vector3.UP,
		Vector3.UP,
		Vector3.UP,
		Vector3.UP,
	])
	var uvs = PackedVector2Array([
		Vector2(0.0, 1.0),
		Vector2(1.0, 1.0),
		Vector2(1.0, 0.0),
		Vector2(0.0, 0.0),
	])
	return {
		"vertices": vertices,
		"indices": indices,
		"normals": normals,
		"uvs": uvs,
		}

static func _generate_bottom_face_mesh(coords: Vector3i, size: int):
	var vertices := PackedVector3Array([
		Vector3(coords.x, coords.y - size, coords.z),
		Vector3(coords.x + size, coords.y - size, coords.z),
		Vector3(coords.x + size, coords.y - size, coords.z + size),
		Vector3(coords.x, coords.y - size, coords.z + size),
	])
	var indices := PackedInt32Array([
		0, 2, 1,
		0, 3, 2,
	])
	var normals := PackedVector3Array([
		Vector3.DOWN,
		Vector3.DOWN,
		Vector3.DOWN,
		Vector3.DOWN,
	])
	var uvs = PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(1.0, 1.0),
		Vector2(0.0, 1.0),
	])
	return {
		"vertices": vertices,
		"indices": indices,
		"normals": normals,
		"uvs": uvs,
		}

static func _generate_right_face_mesh(coords: Vector3i, size: int):
	var vertices := PackedVector3Array([
		Vector3(coords.x  + size, coords.y, coords.z),
		Vector3(coords.x  + size, coords.y, coords.z + size),
		Vector3(coords.x  + size, coords.y - size, coords.z + size),
		Vector3(coords.x  + size, coords.y - size, coords.z,),
	])
	var indices := PackedInt32Array([
		0, 2, 1,
		0, 3, 2,
	])
	var normals := PackedVector3Array([
		Vector3.DOWN,
		Vector3.DOWN,
		Vector3.DOWN,
		Vector3.DOWN,
	])
	var uvs = PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(1.0, 1.0),
		Vector2(0.0, 1.0),
	])
	return {
		"vertices": vertices,
		"indices": indices,
		"normals": normals,
		"uvs": uvs,
		}

static func _generate_left_face_mesh(coords: Vector3i, size: int):
	var vertices := PackedVector3Array([
		Vector3(coords.x, coords.y, coords.z),
		Vector3(coords.x, coords.y, coords.z + size),
		Vector3(coords.x, coords.y - size, coords.z + size),
		Vector3(coords.x, coords.y - size, coords.z),
	])
	var indices := PackedInt32Array([
		0, 1, 2,
		0, 2, 3,
	])
	var normals := PackedVector3Array([
		Vector3.LEFT,
		Vector3.LEFT,
		Vector3.LEFT,
		Vector3.LEFT,
	])
	var uvs = PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(1.0, 1.0),
		Vector2(0.0, 1.0),
	])
	return {
		"vertices": vertices,
		"indices": indices,
		"normals": normals,
		"uvs": uvs,
		}

static func _generate_back_face_mesh(coords: Vector3i, size: int):
	var vertices := PackedVector3Array([
		Vector3(coords.x, coords.y, coords.z + size),
		Vector3(coords.x + size, coords.y, coords.z + size),
		Vector3(coords.x + size, coords.y - size, coords.z + size),
		Vector3(coords.x, coords.y - size, coords.z + size),
	])
	var indices := PackedInt32Array([
		0, 1, 2,
		0, 2, 3,
	])
	var normals := PackedVector3Array([
		Vector3.BACK,
		Vector3.BACK,
		Vector3.BACK,
		Vector3.BACK,
	])
	var uvs = PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(1.0, 1.0),
		Vector2(0.0, 1.0),
	])
	return {
		"vertices": vertices,
		"indices": indices,
		"normals": normals,
		"uvs": uvs,
		}

static func _generate_forward_face_mesh(coords: Vector3i, size: int):
	var vertices := PackedVector3Array([
		Vector3(coords.x, coords.y, coords.z),
		Vector3(coords.x + size, coords.y, coords.z),
		Vector3(coords.x + size, coords.y - size, coords.z),
		Vector3(coords.x, coords.y - size, coords.z,),
	])
	var indices := PackedInt32Array([
		0, 2, 1,
		0, 3, 2,
	])
	var normals := PackedVector3Array([
		Vector3.FORWARD,
		Vector3.FORWARD,
		Vector3.FORWARD,
		Vector3.FORWARD,
	])
	var uvs = PackedVector2Array([
		Vector2(0.0, 0.0),
		Vector2(1.0, 0.0),
		Vector2(1.0, 1.0),
		Vector2(0.0, 1.0),
	])
	return {
		"vertices": vertices,
		"indices": indices,
		"normals": normals,
		"uvs": uvs,
		}
