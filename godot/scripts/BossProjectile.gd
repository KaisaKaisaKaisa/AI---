extends Area2D

@export var speed := 320.0
@export var life := 2.0

var velocity := Vector2.ZERO
var alive := true

signal hit_player(player)

func _ready() -> void:
  connect("body_entered", _on_body_entered)

func _physics_process(delta: float) -> void:
  if not alive:
    return
  life -= delta
  if life <= 0.0:
    queue_free()
    return
  position += velocity * delta

func _on_body_entered(body: Node) -> void:
  if not alive:
    return
  if body and body.name == "Player":
    alive = false
    emit_signal("hit_player", body)
    queue_free()
