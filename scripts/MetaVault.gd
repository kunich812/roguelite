extends Node
# Единственный источник мета-валюты. НЕ горит. Сохраняется на диск между сессиями.
var shards: int = 0
const SAVE_PATH := "user://meta.save"

func _ready() -> void:
    _load()
    print("МЕТА загружена с диска =", shards)

func add(n: int) -> void:
    shards += n
    _save()
    print("МЕТА: +", n, " осколков (всего=", shards, ")")

func on_death() -> void:
    print("МЕТА: сохранено=", shards, " (не горит при смерти)")

func on_new_run() -> void:
    print("МЕТА в новом забеге=", shards, " (перенесено)")

func _save() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_var(shards)

func _load() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if f:
            shards = f.get_var()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.physical_keycode == KEY_M:
            add(10)