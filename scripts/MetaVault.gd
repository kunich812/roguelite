extends Node
# Единственный источник мета-валюты (осколки). НЕ горит при смерти, живёт между забегами.
# Тратится ТОЛЬКО в мета-меню (канон) — spending здесь нет, это следующий слой.
var shards: int = 0

func add(n: int) -> void:
    shards += n
    print("МЕТА: +", n, " осколков (всего=", shards, ")")

func on_death() -> void:
    print("МЕТА: сохранено=", shards, " (не горит при смерти)")

func on_new_run() -> void:
    print("МЕТА в новом забеге=", shards, " (перенесено)")

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.physical_keycode == KEY_M:
            add(10)