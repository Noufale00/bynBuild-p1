extends CharacterBody3D

var game
var max_health := 100
var health := 100
var speed := 7.0
var attack_cooldown := 0.0
var invulnerable := 0.0
var gravity := 22.0
var camera_pivot: Node3D
var camera: Camera3D
var body_mesh: MeshInstance3D
var attack_area: Area3D
var attack_shape: CollisionShape3D

func _ready() -> void:
    add_to_group("player")
    _build_character()
    _build_camera()
    _build_attack_area()

func _physics_process(delta: float) -> void:
    attack_cooldown = maxf(0.0, attack_cooldown - delta)
    invulnerable = maxf(0.0, invulnerable - delta)
    if health <= 0:
        velocity = Vector3.ZERO
        if Input.is_key_pressed(KEY_R):
            health = max_health
            global_position = Vector3(0,1.2,5)
            game._update_hud()
            game._show_message("Back to the adventure!")
        return
    var input_dir := Vector2.ZERO
    input_dir.x = Input.get_action_strength("ui_right") - Input.get_action_strength("ui_left")
    input_dir.y = Input.get_action_strength("ui_down") - Input.get_action_strength("ui_up")
    if Input.is_key_pressed(KEY_A): input_dir.x -= 1
    if Input.is_key_pressed(KEY_D): input_dir.x += 1
    if Input.is_key_pressed(KEY_W): input_dir.y -= 1
    if Input.is_key_pressed(KEY_S): input_dir.y += 1
    input_dir = input_dir.normalized()
    var dir := Vector3(input_dir.x, 0, input_dir.y)
    velocity.x = dir.x * speed
    velocity.z = dir.z * speed
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.5
    if dir.length() > 0.05:
        look_at(global_position + dir, Vector3.UP)
    move_and_slide()
    if Input.is_key_pressed(KEY_SPACE) and attack_cooldown <= 0.0:
        attack()
    if Input.is_key_pressed(KEY_E):
        game._show_message("The old stones whisper: defeat the sentinels to restore Eldoria.")

func _build_character() -> void:
    var shape := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.42
    capsule.height = 1.8
    shape.shape = capsule
    add_child(shape)
    body_mesh = MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.42
    mesh.height = 1.8
    body_mesh.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.12,0.34,0.72)
    mat.metallic = 0.25
    body_mesh.material_override = mat
    add_child(body_mesh
)
    var head := MeshInstance3D.new()
    var head_mesh := SphereMesh.new()
    head_mesh.radius = 0.28
    head_mesh.height = 0.56
    head.mesh = head_mesh
    head.position.y = 1.05
    var hm := StandardMaterial3D.new()
    hm.albedo_color = Color(0.83,0.65,0.48)
    head.material_override = hm
    add_child(head)

func _build_camera() -> void:
    camera_pivot = Node3D.new()
    camera_pivot.position = Vector3(0, 3.2, 0)
    add_child(camera_pivot)
    camera = Camera3D.new()
    camera.position = Vector3(0, 3.0, 8.5)
    camera.rotation_degrees = Vector3(-16, 0, 0)
    camera.current = true
    camera_pivot.add_child(camera)

func _build_attack_area() -> void:
    attack_area = Area3D.new()
    attack_area.position = Vector3(0, 0.2, -1.2)
    var s := SphereShape3D.new()
    s.radius = 1.55
    attack_shape = CollisionShape3D.new()
    attack_shape.shape = s
    attack_area.add_child(attack_shape)
    add_child(attack_area)

func attack() -> void:
    attack_cooldown = 0.55
    for e in get_tree().get_nodes_in_group("enemies"):
        if is_instance_valid(e) and global_position.distance_to(e.global_position) < 2.8:
            e.take_damage(35)
    game._show_message("Sword strike!")

func take_damage(amount: int) -> void:
    if invulnerable > 0.0 or health <= 0:
        return
    health = maxi(0, health - amount)
    invulnerable = 0.6
    game.player_damaged()
