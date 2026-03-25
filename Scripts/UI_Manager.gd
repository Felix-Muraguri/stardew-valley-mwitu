extends CanvasLayer

var tool_buttons : Array[ToolButton]
@onready var money_text : Label = $MoneyText
@onready var day_text : Label = $DayText

func _ready():
	#Collect every ToolButton that is a child of the HBoxContainer
	for child in $ToolButtons.get_children():
		if child is ToolButton:
			tool_buttons.append(child)
	GameManager.ChangeMoney.connect(_on_change_money)
	GameManager.NewDay.connect(_on_new_day)
	GameManager.SetPlayerTool.connect(_on_set_player_tool)

func _on_set_player_tool(tool : PlayerTools.Tool, seed : CropData):
	for button in tool_buttons:
		if button.tool != tool or button.seed != seed:
			button.self_modulate = Color.WHEAT
		else:
			button.self_modulate = Color.LIME_GREEN

func _on_change_money (money : int):
	money_text.text = "$ " + str(money)
	
func _on_new_day (day : int):
	day_text.text = "Day " + str(day)

func _on_next_day_button_pressed() -> void:
	GameManager.set_next_day()
