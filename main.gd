extends Node3D

@onready var db := SQLite.new()

func _ready() -> void:
	set_process_input(true)
	db.path = "res://db.db"
	db.open_db()

	db.create_table("save", {
		"date": {"data_type": "int"},
		"pos-x": {"data_type": "real"},
		"pos-y": {"data_type": "real"},
		"pos-z": {"data_type": "real"},
	})


var input := Vector2.ZERO

var camera_pos_i := 0
@onready var camera_pos : Array[RemoteTransform3D] = [$Player/RemoteTransform3D_0, $Player/RemoteTransform3D_1]

func _process(delta: float):
	input += Input.get_vector("esquerda", "direita", "frente", "tras")

	$Camera.look_at($Look.position)
	$Camera.rotation.x += -input.y * delta
	$Camera.rotation.y += -input.x * delta

	if Input.is_action_just_pressed("camera"):
		var a := camera_pos[camera_pos_i]
		camera_pos_i += 1
		camera_pos_i %= len(camera_pos)
		var b := camera_pos[camera_pos_i]
		b.remote_path = a.remote_path
		a.remote_path = ""


func _notification(evento):
	if evento == NOTIFICATION_WM_CLOSE_REQUEST:
		db.insert_row("save", {
			 "date": int(Time.get_unix_time_from_system()),
			 "pos-x": $Player.position.x,
			 "pos-y": $Player.position.y,
			 "pos-z": $Player.position.z,
		})
		db.close_db()
