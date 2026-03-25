class_name FarmManager
extends Node

enum TileType 
{
	GRASS,
	TILLED,
	TILLED_WATERED
}
class TileInfo:
	var tilled : bool
	var watered : bool
	var crop : Crop
	
@onready var tile_map : TileMapLayer = $Farm
var tile_information : Dictionary[Vector2i, TileInfo]
var crop_scene : PackedScene = preload("res://Scenes/crop.tscn")

#coordinates on the tileset for each tiletype
var tile_atlas_coords : Dictionary[TileType, Vector2i] = {
	TileType.GRASS: Vector2i(0, 0),
	TileType.TILLED: Vector2i(1, 0),
	TileType.TILLED_WATERED: Vector2i(0, 1)
}

@onready var till_sound :AudioStreamPlayer = $TillSound
@onready var plant_seed :AudioStreamPlayer = $PlantSeed
@onready var water_sound :AudioStreamPlayer = $WaterSound
@onready var harvest_sound :AudioStreamPlayer = $HarvestSound

func _ready():
	GameManager.NewDay.connect(_on_new_day)
	GameManager.HarvestCrop.connect(_on_harvest_crop)
	
	#Create a TileInfo object for every used cell
	for cell in tile_map.get_used_cells():
		tile_information[cell] = TileInfo.new()
	
func _on_new_day(day : int):
	for tile_pos in tile_map.get_used_cells():
		if tile_information[tile_pos].watered:
			_set_tile_state(tile_pos, TileType.TILLED)
		elif tile_information[tile_pos].tilled:
			if tile_information[tile_pos].crop == null:
				_set_tile_state(tile_pos, TileType.GRASS)


func try_till_tile (player_pos : Vector2):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	#return if there is a crop on the tile
	if tile_information[coords].tilled:
		return
		
	#return if tile is already tilled
	if tile_information[coords].tilled:
		return
		
	till_sound.play()
	_set_tile_state(coords, TileType.TILLED)

func try_water_tile (player_pos : Vector2):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	if not tile_information[coords].tilled:
		return
	_set_tile_state(coords, TileType.TILLED_WATERED)
	
	if tile_information[coords].crop:
		tile_information[coords].crop.watered = true
	water_sound.play()

func try_seed_tile (player_pos : Vector2, crop_data : CropData):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	#Return if the tile is not tilled
	if not tile_information[coords].tilled:
		return
	
	#Return if there is already a crop
	if tile_information[coords].crop:
		return
		
	#return if we have no seeds of this crop
	if GameManager.owned_seeds[crop_data] <= 0:
		return
	
	var crop : Crop = crop_scene.instantiate()
	add_child(crop)
	crop.global_position = tile_map.map_to_local(coords)
	crop.set_crop(crop_data, is_tile_watered(coords), coords)
	tile_information[coords].crop = crop
	
	#consume the seed - remove 1 seed of this crop type
	GameManager.consume_seed(crop_data)
	plant_seed.play()

func try_harvest_tile (player_pos : Vector2):
	var coords : Vector2i = tile_map.local_to_map(player_pos)
	
	#return if there's no crop
	if not tile_information[coords].crop:
		return
	#return if crop is not yet harvestable
	if not tile_information[coords].crop.harvestable:
		return
	#sell crop
	GameManager.harvest_crop(tile_information[coords].crop)
	tile_information[coords].crop = null

func is_tile_watered (pos : Vector2) -> bool:
	var coords : Vector2i = tile_map.local_to_map(pos)
	return tile_information[coords].watered

func _on_harvest_crop (crop : Crop):
	tile_information[crop.tile_map_coords].crop = null
	_set_tile_state(crop.tile_map_coords, TileType.TILLED)
	harvest_sound.play()

func _set_tile_state (coords : Vector2i, tile_type : TileType):
	#update the sprite
	tile_map.set_cell(coords, 0, tile_atlas_coords[tile_type])
	#update the logical state
	match tile_type:
		TileType.GRASS:
			tile_information[coords].tilled = false
			tile_information[coords].watered = false
		TileType.TILLED:
			tile_information[coords].tilled = true
			tile_information[coords].watered = false
		TileType.TILLED_WATERED:
			tile_information[coords].tilled = true
			tile_information[coords].watered = true
	
