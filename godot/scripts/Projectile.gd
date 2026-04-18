extends Area2D

@export var speed := 520.0
@export var life := 0.8
@export var damage := 1

var velocity := Vector2.ZERO
var alive := true

signal hit_target(target)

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
  alive = false
  emit_signal("hit_target", body)
  queue_free()
