extends Node3D

const PlayerScript = preload("res://scripts/player.gd")
const EnemyScript = preload("res://scripts/enemy.gd")
const PickupScript = preload("res://scripts/pickup.gd")

var player
var hud: CanvasLayer
var enemies: Array[Node] = []
var quest_progress := 0
var coins := 0
var quest_done := false
var message_timer := 0.0
var message_label: Label
var hp_label: Label
var coin_label: Label
var quest_label: Label

func _ready() -> void:
    _build_world()
    _build_player()
    _build_hud()
    _spawn_enemies()
    _update_hud()
    _show_message("Welcome to Eldoria. Defeat 3 corrupted sentinels!")

func _process(delta: float) -> void:
    if message_timer > 0.0:
        message_timer -= delta
        if message_timer <= 0.0:
            message_label.text = ""

func _build_world() -> void:
    var env := WorldEnvironment.new()
    var environment := Environment.new()
    environment.background_mode = Environment.BG_SKY
    environment.sky = Sky.new()
    var sky_mat := ProceduralSkyMaterial.new()
    sky_mat.sky_top_color = Color(0.08, 0.16, 0.28)
    sky_mat.sky_horizon_color = Color(0.45, 0.53, 0.58)
    sky_mat.ground_bottom_color = Color(0.06, 0.08, 0.07)
    sky_mat.ground_horizon_color = Color(0.22, 0.27, 0.23)
    environment.sky.sky_material = sky_mat
    environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
    environment.ambient_light_color = Color(0.55, 0.62, 0.72)
    environment.ambient_light_energy = 0.8
    env.environment = environment
    add_child(env)

    var sun := DirectionalLight3D.new()
    sun.rotation_degrees = Vector3(-48, -28, 0)
    sun.light_energy = 1.2
    sun.shadow_enabled = true
    add_child(sun)

    _make_box("Ground", Vector3(0, -0.6, 0), Vector3(70, 1, 70), Color(0.19, 0.30, 0.19), true)
    # Stone path
    for i in range(8):
        _make_box("PathStone", Vector3(0, -0.02, -i * 3.0), Vector3(4.0, 0.18, 2.7), Color(0.34, 0.34, 0.31), true)
    # Decorative trees and rocks
    for p in [Vector3(-9,0,-7), Vector3(10,0,-10), Vector3(-12,0,8), Vector3(13,0,5), Vector3(7,0,14), Vector3(-7,0,16)]:
        _make_tree(p)
    for p in [Vector3(-5,0,-15), Vector3(6,0,-20), Vector3(14,0,-3), Vector3(-15,0,0)]:
        _make_rock(p)
    # Ruined arch landmark
    _make_box("ArchLeft", Vector3(-2.6, 1.8, -22), Vector3(0.7, 3.6, 0.8), Color(0.38,0.39,0.37), true)
    _make_box("ArchRight", Vector3(2.6, 1.8, -22), Vector3(0.7, 3.6, 0.8), Color(0.38,0.39,0.37), true)
    _make_box("ArchTop", Vector3(0, 3.55, -22), Vector3(5.7, 0.6, 0.8), Color(0.38,0.39,0.37), true)

func _make_box(n: String, pos: Vector3, size: Vector3, color: Color, collision: bool) -> Node3D:
    var body := StaticBody3D.new() if collision else Node3D.new()
    body.name = n
    body.position = pos
    var mesh := MeshInstance3D.new()
    var box := BoxMesh.new()
    box.size = size
    mesh.mesh = box
    var mat := StandardMaterial3D.new()
    mat.albedo_color = color
    mat.roughness = 0.92
    mesh.material_override = mat
    body.add_child(mesh)
    if collision:
        var shape := CollisionShape3D.new()
        var box_shape := BoxShape3D.new()
        box_shape.size = size
        shape.shape = box_shape
        body.add_child(shape)
    add_child(body)
    return body

func _make_tree(pos: Vector3) -> void:
    _make_box("TreeTrunk", pos + Vector3(0,1,0), Vector3(0.65,2,0.65), Color(0.25,0.14,0.08), false)
    var crown := MeshInstance3D.new()
    var sphere := SphereMesh.new()
    sphere.radius = 1.65
    sphere.height = 3.3
    crown.mesh = sphere
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.10,0.25,0.13)
    crown.material_override = mat
    crown.position = pos + Vector3(0,3,0)
    add_child(crown)

func _make_rock(pos: Vector3) -> void:
    var rock := MeshInstance3D.new()
    var mesh := SphereMesh.new()
    mesh.radius = 1.0
    mesh.height = 1.5
    rock.mesh = mesh
    rock.scale = Vector3(1.3,0.75,1.0)
    rock.position = pos + Vector3(0,0.3,0)
    var mat := StandardMaterial3D.new()
    mat.albedo_color = Color(0.31,0.33,0.32)
    rock.material_override = mat
    add_child(rock)

func _build_player() -> void:
    player = CharacterBody3D.new()
    player.name = "Hero"
    player.set_script(PlayerScript)
    player.position = Vector3(0, 1.2, 5)
    add_child(player)
    player.game = self

func _spawn_enemies() -> void:
    for p in [Vector3(-5,1,-10), Vector3(5,1,-16), Vector3(0,1,-27), Vector3(10,1,-28)]:
        var enemy := CharacterBody3D.new()
        enemy.set_script(EnemyScript)
        enemy.position = p
        enemy.game = self
        add_child(enemy)
        enemies.append(enemy)
    for p in [Vector3(-3,0.7,-5), Vector3(4,0.7,-12), Vector3(8,0.7,-23)]:
        var pickup := Area3D.new()
        pickup.set_script(PickupScript)
        pickup.position = p
        pickup.game = self
        add_child(pickup)

func _build_hud() -> void:
    hud = CanvasLayer.new()
    add_child(hud)
    var panel := PanelContainer.new()
    panel.position = Vector2(18, 18)
    panel.custom_minimum_size = Vector2(290, 112)
    hud.add_child(panel)
    var col := VBoxContainer.new()
    panel.add_child(col)
    hp_label = Label.new()
    coin_label = Label.new()
    quest_label = Label.new()
    col.add_child(hp_label)
    col.add_child(coin_label)
    col.add_child(quest_label)
    message_label = Label.new()
    message_label.position = Vector2(340, 24)
    message_label.add_theme_font_size_override("font_size", 22)
    hud.add_child(message_label)
    var help := Label.new()
    help.text = "WASD / arrows: Move    Space: Attack    E: Interact"
    help.position = Vector2(18, 680)
    hud.add_child(help)
    var save_btn := Button.new()
    save_btn.text = "Save"
    save_btn.position = Vector2(1160, 20)
    save_btn.pressed.connect(save_game)
    hud.add_child(save_btn)
    var load_btn := Button.new()
    load_btn.text = "Load"
    load_btn.position = Vector2(1160, 62)
    load_btn.pressed.connect(load_game)
    hud.add_child(load_btn)

func _update_hud() -> void:
    if not is_instance_valid(hp_label):
        return
    hp_label.text = "Health: %d / %d" % [player.health, player.max_health]
    coin_label.text = "Gold: %d" % coins
    if quest_done:
        quest_label.text = "Quest: Sentinel threat cleared!"
    else:
        quest_label.text = "Quest: Defeat sentinels (%d / 3)" % mini(quest_progress, 3)

func enemy_defeated() -> void:
    quest_progress += 1
    coins += 15
    if quest_progress >= 3 and not quest_done:
        quest_done = true
        coins += 100
        _show_message("Quest complete! +100 bonus gold")
    else:
        _show_message("Sentinel defeated! +15 gold")
    _update_hud()

func collect_gold(amount: int) -> void:
    coins += amount
    _show_message("Collected %d gold" % amount)
    _update_hud()

func player_damaged() -> void:
    _update_hud()
    if player.health <= 0:
        _show_message("You have fallen. Press R to revive.")

func _show_message(t: String) -> void:
    if is_instance_valid(message_label):
        message_label.text = t
        message_timer = 3.0

func save_game() -> void:
    var data := {"health": player.health, "coins": coins, "quest_progress": quest_progress, "quest_done": quest_done, "player_pos": [player.position.x, player.position.y, player.position.z]}
    var f := FileAccess.open("user://eldoria_save.json", FileAccess.WRITE)
    if f:
        f.store_string(JSON.stringify(data))
        _show_message("Game saved.")

func load_game() -> void:
    if not FileAccess.file_exists("user://eldoria_save.json"):
        _show_message("No save found.")
        return
    var f := FileAccess.open("user://eldoria_save.json", FileAccess.READ)
    var parsed = JSON.parse_string(f.get_as_text())
    if typeof(parsed) == TYPE_DICTIONARY:
        player.health = int(parsed.get("health", player.max_health))
        coins = int(parsed.get("coins", 0))
        quest_progress = int(parsed.get("quest_progress", 0))
        quest_done = bool(parsed.get("quest_done", false))
        var p = parsed.get("player_pos", [0,1.2,5])
        player.position = Vector3(float(p[0]), float(p[1]), float(p[2]))
        _update_hud()
        _show_message("Save loaded.")
