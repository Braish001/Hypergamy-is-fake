extends Area2D

@export var ammo_amount: int = 1
@export var pickup_sound: AudioStream
@export var pickup_volume_db: float = -4.0
@export var pickup_start_at: float = 0.0

var _is_collected: bool = false

func _ready() -> void:
	body_entered.connect(_on_body_entered)

func _play_pickup_sound_detached() -> void:
	if pickup_sound == null:
		return

	var parent_node: Node = get_parent() if get_parent() != null else get_tree().current_scene
	if parent_node == null:
		return

	var player := AudioStreamPlayer.new()
	player.stream = pickup_sound
	player.volume_db = pickup_volume_db
	parent_node.add_child(player)

	var start_pos: float = maxf(0.0, pickup_start_at)
	var stream_len: float = pickup_sound.get_length()
	if stream_len > 0.0 and start_pos >= stream_len:
		start_pos = 0.0

	player.finished.connect(player.queue_free, CONNECT_ONE_SHOT)
	player.play(start_pos)

func _on_body_entered(body: Node) -> void:
	if _is_collected:
		return
	if body != null and body.has_method("collect_shotgun_ammo"):
		var taken: bool = body.collect_shotgun_ammo(ammo_amount)
		if taken:
			_is_collected = true
			_play_pickup_sound_detached()
			queue_free()
