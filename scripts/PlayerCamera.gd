extends Camera2D

func _ready() -> void:
    _take_control.call_deferred()

func _take_control() -> void:
    for cam in get_tree().root.find_children("*", "Camera2D", true, false):
        if cam != self:
            cam.current = false
    make_current()
    print("CAMERA: привязана к узлу '", get_parent().name, "'")