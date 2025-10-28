extends Node

class_name WorldData

var world_data: Dictionary
var world_height = 256
var chunk_radius = 4
var chunk_size = 16

#func _init():
	#var config = ConfigFile.new()
	#var err = config.load("res://Config/Config.cfg")
	#if err != OK:
		#push_error("Failed to load config file. Error code: %s" % err)
	#else:
		#self.chunk_size = config.get_value("worlds", "chunk_size")

func get_data():
	var data := []
	for key in self.world_data.keys():
		data.append(key)
	return data

func set_chunk(chunk_key: String, chunk: Dictionary):
	self.world_data[chunk_key] = chunk

func get_chunk(chunk_key: String) -> Dictionary:
	return self.world_data.get(chunk_key, {})

func get_voxel(chunk_key: String, voxel_key: String):
	if (not self.world_data.has(chunk_key)):
		return {}
	elif (not self.world_data[chunk_key].has(voxel_key)):
		return {}
	return self.world_data[chunk_key][voxel_key]

func update_voxel(chunk_key: String, voxel_key: String, voxel: Dictionary) -> void:	
	self.world_data[chunk_key][voxel_key] = voxel

func remove_voxel(chunk_key: String, voxel_key: String, voxel: Dictionary) -> void:	
	self.world_data[chunk_key][voxel_key] = voxel
