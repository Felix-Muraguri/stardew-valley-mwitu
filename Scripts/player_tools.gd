class_name PlayerTools
extends Node2D

enum Tool 
{
	HOE, 
	WATER_BUCKET,
	SCYTHE,
	SEED
}
var current_tool : Tool
var current_seed : CropData 
@onready var farm_manager : FarmManager = $"../../Farm Manager"

func _ready():
	GameManager.SetPlayerTool.connect(_set_tool)
	GameManager.SetPlayerTool.emit.call_deferred(Tool.HOE, null)
	#REMEMBER: CONNECT SIGNALS

func _set_tool (tool : Tool, seed : CropData):
	current_tool = tool
	current_seed = seed
	
func _process(delta):
	if Input.is_action_just_pressed("interact"):
		match current_tool:
			Tool.HOE:
				farm_manager.try_till_tile(global_position)
			Tool.WATER_BUCKET:
				farm_manager.try_water_tile(global_position)
			Tool.SCYTHE:
				farm_manager.try_harvest_tile(global_position)
			Tool.SEED:
				farm_manager.try_seed_tile(global_position, current_seed)
