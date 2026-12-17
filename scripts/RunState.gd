extends Node

signal run_reset
signal loot_changed

# Канон: две физические секции, не один список.
var run_loot: Array = []        # добыча забега: оружие/предметы/бафы. ГОРИТ при смерти.
var run_currency: int = 0       # валюта забега. ГОРИТ.
var meta_currency: int = 0      # осколки/чертежи. НЕ горит, тратится только в мета-меню.
var meta_unlocks: Array = []    # разблокировки опций (горизонталь меты)

func add_run_loot(item) -> void:
    run_loot.append(item)
    loot_changed.emit()

func add_run_currency(n: int) -> void:
    run_currency += n
    loot_changed.emit()

func add_meta_currency(n: int) -> void:
    meta_currency += n
    loot_changed.emit()

func on_player_death() -> void:
    var burned := run_loot.size()
    var burned_cur := run_currency
    run_loot.clear()
    run_currency = 0
    run_reset.emit()
    loot_changed.emit()
    print("СМЕРТЬ: сгорело предметов=", burned, " валюты забега=", burned_cur, "; мета сохранена=", meta_currency)