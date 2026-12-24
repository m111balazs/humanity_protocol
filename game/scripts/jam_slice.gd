extends Node3D
## A játszható szelet gyökere: jelzi a mentéskezelőnek, hogy fut egy város.


func _ready() -> void:
	SaveManager.begin_session($MacroMap)
