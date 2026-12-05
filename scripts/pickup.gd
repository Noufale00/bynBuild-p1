extends Area3D

var game
var spin_speed := 1.8

func _ready() -> void:
    var mesh_node := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 0.35
    mesh.height = 0.7
    mesh_node.mesh = mesh
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(1.0,0.72,0.12)
    mat.emission_enabled = true
    mat.emission = Color(0.8,0.35,0.02)
    mesh_node.material_override = mat
    add_child(mesh_node)
    var shape := CollisionShape3D.new()
    var sphere := SphereShape3D.new()
    sphere.radius = 1.0
    shape.shape = sphere
    add_child(shape)
    body_entered.connect(_on_body_entered)

func _process(delta: float) -> void:
    rotate_y(spin_speed * delta)

func _on_body_entered(body: Node3D) -> void:
    if body.name == "Hero":
        game.collect_gold(10)
        queue_free()
