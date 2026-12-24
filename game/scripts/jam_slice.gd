extends Node3D
## A játszható szelet gyökere: jelzi a mentéskezelőnek, hogy fut egy város.


func _ready() -> void:
	SaveManager.begin_session($MacroMap)
	# A szerkesztőből közvetlenül indítva nincs kivilágosodás, amire várni kellene.
	if not GameFlow.is_busy():
		GameFlow.gameplay_started.emit(true)
