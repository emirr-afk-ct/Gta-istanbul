extends Node
signal changed
var cash := 250

func add(amount: int) -> void:
	cash = max(0, cash + amount)
	changed.emit()
