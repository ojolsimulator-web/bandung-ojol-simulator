extends CharacterBody3D

@export var max_speed: float = 18.0
@export var acceleration: float = 8.0
@export var steering_speed: float = 2.0

var current_speed: float = 0.0
var gravity: float = 20.0

func _ready():
    create_motor()

func create_motor():
    var body = MeshInstance3D.new()
    var body_mesh = BoxMesh.new()
    body_mesh.size = Vector3(0.7, 0.45, 1.4)
    body.mesh = body_mesh
    body.position.y = 0.85
    add_child(body)

    for z_pos in [-0.55, 0.55]:
        var wheel = MeshInstance3D.new()
        var wheel_mesh = CylinderMesh.new()
        wheel_mesh.top_radius = 0.35
        wheel_mesh.bottom_radius = 0.35
        wheel_mesh.height = 0.18
        wheel.mesh = wheel_mesh
        wheel.rotation.z = PI / 2
        wheel.position = Vector3(0, 0.35, z_pos)
        add_child(wheel)

    var collision = CollisionShape3D.new()
    var shape = BoxShape3D.new()
    shape.size = Vector3(0.8, 1.0, 1.6)
    collision.shape = shape
    collision.position.y = 0.7
    add_child(collision)

func _physics_process(delta):
    var throttle = Input.get_axis("ui_down", "ui_up")
    var steering = Input.get_axis("ui_left", "ui_right")

    current_speed = move_toward(
        current_speed,
        throttle * max_speed,
        acceleration * delta
    )

    rotate_y(-steering * steering_speed * delta)

    var forward = -global_transform.basis.z
    velocity.x = forward.x * current_speed
    velocity.z = forward.z * current_speed

    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = 0

    move_and_slide()
