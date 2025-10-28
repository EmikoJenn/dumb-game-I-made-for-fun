extends Node

class_name Textures

static var grass_side = load("res://Assets/Textures/Pastelcraft 1.12.2 R13/assets/minecraft/textures/blocks/grass_block_side.png")
static var dirt_all = load("res://Assets/Textures/Pastelcraft 1.12.2 R13/assets/minecraft/textures/blocks/dirt.png")
static var stone_all = load("res://Assets/Textures/Pastelcraft 1.12.2 R13/assets/minecraft/textures/blocks/stone.png")

static var block = {
	Types.BlockTypes.GRASS: {
		Types.Sides.BOTTOM: dirt_all,
		Types.Sides.LEFT: grass_side,
		Types.Sides.RIGHT: grass_side,
		Types.Sides.BACK: grass_side,
		Types.Sides.FORWARD: grass_side,
	},
	Types.BlockTypes.DIRT: {
		Types.Sides.TOP: dirt_all,
		Types.Sides.BOTTOM: dirt_all,
		Types.Sides.LEFT: dirt_all,
		Types.Sides.RIGHT: dirt_all,
		Types.Sides.BACK: dirt_all,
		Types.Sides.FORWARD: dirt_all,
	},
	Types.BlockTypes.STONE: {
		Types.Sides.TOP: stone_all,
		Types.Sides.BOTTOM: stone_all,
		Types.Sides.LEFT: stone_all,
		Types.Sides.RIGHT: stone_all,
		Types.Sides.BACK: stone_all,
		Types.Sides.FORWARD: stone_all,
	},
	Types.BlockTypes.LIMIT: {},
}
