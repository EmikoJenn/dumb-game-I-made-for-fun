extends Node3D

var world = WorldData.new() 

func save_relative_chunks() -> Array[String]:
	var saved_coord_keys: Array[String]
	for y in range(world.world_height / world.chunk_size):
		for x in range(-int(world.chunk_radius/2), int(world.chunk_radius/2)):
			for z in range(-int(world.chunk_radius/2), int(world.chunk_radius/2)):
				var coords = Vector3i(x,y,z)
				var key = Utils.get_key_from_coords(coords)
				
				saved_coord_keys.append(key)
				world.set_chunk(key, Chunk_Utils.new_instance(coords, world.chunk_size))
	return saved_coord_keys

# Called worldhen the node enters the scene tree for the first time.
func _ready() -> void:
	var local_coord_keys = save_relative_chunks()
	
	for chunk_key in local_coord_keys:
		Chunk_Utils.generate(self, world, chunk_key)
