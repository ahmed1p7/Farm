extends Node2D
## عنصر عام في العالم (شجرة / صخرة / شجيرة / زهرة).
## الأصل عند أسفل الخلية ليعمل الـ Y-sort بشكل صحيح.

@onready var sprite: Sprite2D = $Sprite2D
@onready var body: StaticBody2D = $Body


func setup(tex: Texture2D, region: Rect2, radius: float, collider_offset: Vector2) -> void:
	sprite.texture = tex
	sprite.region_enabled = true
	sprite.region_rect = region
	sprite.offset = Vector2(0.0, -region.size.y * 0.5)
	if radius > 0.0:
		var shape := CircleShape2D.new()
		shape.radius = radius
		var cs := CollisionShape2D.new()
		cs.shape = shape
		cs.position = collider_offset
		body.add_child(cs)
	else:
		body.queue_free()
