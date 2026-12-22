extends Node
# Единственный источник экономики (канон: две валюты; забег горит, мета не горит).
signal run_reset
var run_loot: Array = []
var run_currency: int = 0
var meta_currency: int = 0
const SAVE_PATH := "user://meta.save"

func _ready() -> void:
    _load_meta()
    print("МЕТА загружена с диска =", meta_currency)

func add_run_loot(item_name: String) -> void:
    run_loot.append(item_name)

func add_run_currency(n: int) -> void:
    run_currency += n

func add_meta(n: int) -> void:
    meta_currency += n
    _save_meta()
    print("МЕТА: +", n, " осколков (всего=", meta_currency, ")")

func on_player_death() -> void:
    print("СМЕРТЬ: сгорело предметов=", run_loot.size(), " валюты забега=", run_currency, "; мета сохранена=", meta_currency)
    run_loot.clear()
    run_currency = 0
    run_reset.emit()

func _unhandled_input(event: InputEvent) -> void:
    if event is InputEventKey and event.pressed and not event.echo:
        if event.physical_keycode == KEY_M:
            add_meta(10)

func _save_meta() -> void:
    var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
    if f:
        f.store_var(meta_currency)

func _load_meta() -> void:
    if FileAccess.file_exists(SAVE_PATH):
        var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
        if f:
            meta_currency = f.get_var()