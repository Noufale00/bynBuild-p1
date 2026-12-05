extends CharacterBody3D

var game
var health := 70
var speed := 2.4
var attack_timer := 0.0
var gravity := 22.0
var hero: Node3D
var alive := true

func _ready() -> void:
    add_to_group("enemies")
    var col := CollisionShape3D.new()
    var capsule := CapsuleShape3D.new()
    capsule.radius = 0.48
    capsule.height = 1.8
    col.shape = capsule
    add_child(col)
    var mesh_node := MeshInstance3D.new()
    var mesh := CapsuleMesh.new()
    mesh.radius = 0.48
    mesh.height = 1.8
    mesh_node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.48,0.12,0.10)
    mat.metallic = 0.15
    mesh_node.material_override = mat
    add_child(mesh_node)
    var eye := MeshInstance3D.new()
    var eye_mesh := SphereMesh.new()
    eye_mesh.radius = 0.13
    eye.mesh = eye_mesh
    eye.position = Vector3(0,0.55,-0.38)
    var eye_mat := StandardMaterial3D.new()
    eye_mat.albedo_color = Color(1.0,0.25,0.05)
    eye.material_override = eye_mat
    add_child(eye)
    hero = get_tree().get_first_node_in_group("player")

func _physics_process(delta: float) -> void:
    if not alive:
        return
    if not is_instance_valid(hero):
        hero = get_tree().get_first_node_in_group("player")
        return
    attack_timer = maxf(0.0, attack_timer - delta)
    var distance := global_position.distance_to(hero.global_position)
    if distance < 12.0 and distance > 1.7:
        var dir := (hero.global_position - global_position).normalized()
        velocity.x = dir.x * speed
        velocity.z = dir.z * speed
        look_at(Vector3(hero.global_position.x, global_position.y, hero.global_position.z), Vector3.UP)
    else:
        velocity.x = move_toward(velocity.x, 0.0, speed)
        velocity.z = move_toward(velocity.z, 0.0, speed)
    if distance <= 1.9 and attack_timer <= 0.0:
        attack_timer = 1.2
        hero.take_damage(8)
    if not is_on_floor():
        velocity.y -= gravity * delta
    else:
        velocity.y = -0.5
    move_and_slide()

func take_damage(amount: int) -> void:
    if not alive:
        return
    health -= amount
    if health <= 0:
        alive = false
        game.enemy_defeated()
        queue_free()
