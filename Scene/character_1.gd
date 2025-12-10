extends Node2D
class_name Character

@onready var animation_player:AnimationPlayer = $AnimationPlayer

# 这里写人物动作的互动Area2D，语言的动画不写这里，语言的动画和代码在main
# 最好写个动作数组，正好给动作分类


var animationsdefault = ["default", "default_2", "default_3"]
var animationsspeaking = ["speaking_1","speaking_2"]
var animationsdrag = ["drag_1"]
var animationsthinking = ["thinking_1"]

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_area_2d_input_event(viewport: Node, event: InputEvent, shape_idx: int) -> void:
	if event is InputEventMouseMotion and event.button_mask == MOUSE_BUTTON_MASK_RIGHT:
		get_tree().root.position += Vector2i(event.relative)
		animation_player.play(animationsdrag.pick_random())
	if event.is_action_pressed("default"):
		animation_player.play(animationsdefault.pick_random())



	
		
	
		
