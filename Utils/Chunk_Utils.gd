extends Node

class_name Chunk_Utils

static func new_instance(chunk_coords: Vector3i, size: int ) -> Dictionary:
	var chunk: Dictionary = {
		"is_voxel": false
	}
	for x in range(size):
		for z in range(size):
			var width = x + (chunk_coords.x * size)
			var depth = z + (chunk_coords.z * size)
			var height_gen := roundi(Utils.perlin_noise(size, width, depth))
			
			for y in range(size):
				var voxel_relative_coords = Vector3i(x,y,z)
				var voxel_relative_key = Utils.get_key_from_coords(voxel_relative_coords)
				
				
				var voxel_data: Dictionary = Voxel_Utils.new_instance(
					chunk_coords,
					voxel_relative_coords,
					size,
					height_gen
					)
				
				chunk[voxel_relative_key] = voxel_data
	return chunk

static func generate(parent_node: Node3D, world: WorldData, chunk_key: String):
	var chunk: Dictionary = world.get_chunk(chunk_key)
	
	if (chunk.is_voxel == false):
		for voxel_key in chunk.keys():
			if "," in voxel_key:
				var current_voxel: Dictionary = chunk[voxel_key]
				var updated_voxel = Voxel_Utils.set_faces(world, current_voxel)
				
				world.update_voxel(chunk_key, voxel_key, updated_voxel)
				Voxel_Utils.generate(parent_node, current_voxel)
