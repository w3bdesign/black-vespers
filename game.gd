extends Node2D

const JOBS = ["Necromancer","Warlock","Death Knight"]
const SPELLS = [["Raise Dead","Bone Shard","Drain Life"],["Hellfire","Curse","Inferno"],["Dark Strike","Soul Shield","Death Grip"]]
const NOTES = [["Bind a fallen guard as your servant.","Pierce a foe with a shard of bone.","Steal health from your target."],
	["Burn a single target.","Weaken and slow a foe for 9 seconds.","Scorch every visible foe within 5 tiles."],
	["Crush a foe at close range.","Absorb 75% of damage for 9 seconds.","Drag a distant foe to your feet."]]
const COSTS = [[26,7,14],[7,14,26],[7,14,26]]
const ENEMIES = ["Sentinel","Longbow","Cleric","High Inquisitor","Paladin"]
const PRESETS = ["Low","Medium","High"]
const SIZES = [Vector2i(320,180),Vector2i(480,270),Vector2i(640,360)]
const PANELS = ["map","pack","book","pause"]
var abbey = preload("res://abbey.gd").new()
var state = "title"
var pos = Vector2(15,30)
var yaw = 0.0
var job = 0
var spell = 0
var hp = 100.0
var mana = 80.0
var xp = 0
var souls = 0
var potions = 2
var sigils = 0
var ring = false
var equipped = false
var bolts = []
var mobs = []
var items = []
var graves = []
var ally
var seen = {}
var sparks = []
var swing = 0.0
var clock = 0.0
var stride = 0.0
var cooldown = 0.0
var shield = 0.0
var flash = 0.0
var notice = ""
var timer = 0.0
var quality = 2
var slow = 0.0
var fps = false
var muted = false
var bench = []
var bench_start = 0
var bench_frames = 0
var old_quality = quality
var closing = false
var drone = AudioStreamPlayer.new()
var sounds = []
var sound_idx = 0

func shutdown():
	if closing:
		return
	closing = true
	set_process(false)
	set_process_input(false)
	hide()
	drone.stop()
	for player in sounds:
		player.stop()
	await get_tree().create_timer(0.25).timeout
	get_tree().quit()

func _ready():
	get_tree().auto_accept_quit = false
	Engine.max_fps = 60
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	abbey.setup(self)
	set_quality(quality)
	for i in 6:
		var player = AudioStreamPlayer.new()
		player.volume_db = -6
		add_child(player)
		sounds.append(player)
	add_child(drone)
	drone.stream = preload("res://art/drone.wav")
	drone.volume_db = -14
	drone.finished.connect(func(): drone.play())
	drone.play()
	reset()
	view()

func sound(id):
	var s = sounds[sound_idx]
	s.stream = load("res://art/%s.wav" % id)
	s.play()
	sound_idx = (sound_idx+1)%sounds.size()

func set_quality(n):
	quality = n
	abbey.viewport.size = SIZES[n]
	abbey.camera.far = [16.5,25,40][n]
	abbey.set_detail(n)
	# Bound the cost of compositing in fullscreen, including high-DPI displays.
	get_window().content_scale_mode = Window.CONTENT_SCALE_MODE_VIEWPORT
	get_window().content_scale_size = Vector2i(960,540) if n==0 else Vector2i(1280,720)
	scale = Vector2.ONE*(0.75 if n==0 else 1.0)
	slow = 0.0

func level():
	return mini(3,1+floori(xp/4.0))

func spell_available(slot):
	return slot<level() or (job==0 and slot==1)

func max_hp():
	return [100,85,145][job]+10*(level()-1)+sigils*10

func max_mp():
	return [105,125,70][job]+10*(level()-1)

func mode(next):
	state = next
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED if state=="play" else Input.MOUSE_MODE_VISIBLE
	if state=="title":
		reset()

func reset():
	for group in [mobs,items,graves,bolts]:
		for obj in group:
			obj.node.queue_free()
		group.clear()
	if ally:
		ally.node.queue_free()
	ally = null
	seen.clear()
	sparks.clear()
	swing = 0
	pos = Vector2(15,30)
	yaw = 0
	clock = 0
	spell = 0
	xp = 0
	souls = 0
	potions = 2
	sigils = 0
	ring = false
	equipped = false
	hp = max_hp()
	mana = max_mp()
	cooldown = 0
	shield = 0
	flash = 0
	abbey.gate.visible = true
	abbey.secret.visible = true
	for entry in [[15,24,0],[16,18,1],[11,19,0],[18,17,2],[15,14,4],
			[4,17,0],[3,14,2],[3,23,1],[26,18,4],[27,14,1],[27,23,0],
			[15,9,4],[13,5,1],[17,5,2],[15,3,3]]:
		var p = Vector2(entry[0],entry[1])
		var kind = entry[2]
		var life = [54,43,55,380,98][kind]
		var size = [1.65,1.55,1.65,2.55,1.94][kind]
		var node = combat_sprite(kind,p,size)
		if kind==4:
			node.modulate = Color("b2cbff")
		mobs.append(dict_enemy(kind,p,node,life))
	for p in [Vector2(3,14),Vector2(27,14),Vector2(15,12)]:
		spawn("shrine",p,2.0)
	for p in [Vector2(13,29),Vector2(4,27),Vector2(11,14),Vector2(28,19),Vector2(15,7)]:
		spawn("elixir",p,1.2)
	spawn("relic",Vector2(27,27),1.5)
	spawn("relic",Vector2(23,4),1.5)
	if job==0:
		var body = combat_sprite(0,Vector2(14.6,28.35),1.65)
		leave_body(body)
		tell("[F] Raise the fallen guard    •    [M] Find the three shrines")
	else:
		tell("Corrupt the three golden shrines.   [M] Map")

func dict_enemy(kind,p,node,life):
	return {"kind":kind,"p":p,"node":node,"hp":life,"life":life,"wait":0.48,"phase":"ready","locked":p,"last_seen":p,"memory":0.0,
		"curse":0.0,"hit":0.0,"base":node.modulate}

func spawn(id,p,size):
	items.append({"id":id,"p":p,"node":abbey.sprite(id,p,size/2,size)})

func tell(msg):
	notice = msg
	timer = 3.2

func forward():
	return Vector2(-sin(yaw),-cos(yaw))

func aim():
	var best = null
	var distance = minf(9.0,abbey.camera.far/abbey.CELL-0.1)
	for m in mobs:
		var v = m.p-pos
		if v.length()<distance and forward().dot(v)>0 and absf(forward().cross(v))<0.39 and abbey.clear(pos,m.p):
			distance = v.length()
			best = m
	return best

func leave_body(node):
	node.frame = 0
	node.scale.y = 0.13
	node.position.y = 0.12
	node.modulate = Color("865262")
	graves.append({"node":node})

func damage(m,amount):
	m.hp -= amount*(1.7 if m.curse>0 else 1.0)
	m.hit = 0.18
	if m.hp>0:
		return
	mobs.erase(m)
	leave_body(m.node)
	var before = level()
	xp += 1
	souls += 1
	mana = minf(max_mp(),mana+8)
	if level()>before:
		hp = max_hp()
		mana = max_mp()
		if job==0 and level()==2:
			tell("Level 2   •   Stronger spells and increased vitality")
		else:
			tell("Level %d   •   %s unlocked   [%d]" % [level(),SPELLS[job][level()-1],level()])
		sound("chime")
	if m.kind==3:
		mode("won")
		sound("doom")

func attack(magic):
	if cooldown>0 or state!="play":
		return
	var m = aim()
	var id = job*3+spell if magic else -1
	if magic and mana<COSTS[job][spell]:
		tell("Not enough mana")
		return
	if id==0 and graves.is_empty():
		tell("Slay a foe to raise a servant")
		return
	if id not in [0,5,7] and (not m or ((id==6 or (id==-1 and job==2)) and m.p.distance_to(pos)>1.65)):
		tell("Aim at a closer foe")
		return
	if magic:
		mana -= COSTS[job][spell]
	cooldown = 0.48 if not magic else 0.72
	swing = 0.26 if job==2 and id in [-1,6] else 0.0
	sound("cast")
	for i in [5,12,22][quality]:
		sparks.append([Vector2(randf_range(-240,240),randf_range(-180,120)),0.34])
	var power = 1.0+0.15*(level()-1)+(0.28 if equipped else 0.0)
	match id:
		-1: damage(m,(24 if job==2 else 12)*power)
		1,3,6: damage(m,[28,33,57][job]*power)
		2:
			hp = minf(max_hp(),hp+18)
			damage(m,24*power)
		0:
			if ally:
				ally.node.queue_free()
			var body = graves.pop_back()
			body.node.queue_free()
			var spawn_point = abbey.slide(pos,forward().rotated(0.8)*0.42)
			ally = {"p":spawn_point,"node":combat_sprite(5,spawn_point,1.36),"wait":0.32,
				"target":null,"scan":0.0,"route":[]}
			spell = 1
			tell("Bone Shard ready   •   [F] Cast    [Space] Free attack")
		4:
			m.curse = 9
			damage(m,12*power)
		5:
			for foe in mobs.duplicate():
				if pos.distance_to(foe.p)<5 and abbey.clear(pos,foe.p):
					damage(foe,62*power)
		7: shield = 9
		8:
			m.p = pos+forward()*0.85
			damage(m,39*power)

func near(p):
	return pos.distance_to(p)<1.55 and abbey.clear(pos,p)

func interact():
	for item in items:
		if item.id=="shrine" and near(item.p):
			item.id = "ruin"
			item.node.texture = abbey.tex("ruin")
			sigils += 1
			hp = max_hp()
			mana = max_mp()
			abbey.gate.visible = sigils<3
			tell("Shrine profaned   •   +10 vitality" if sigils<3 else "The northern gate has fallen!")
			sound("doom")
			return
	if pos.distance_to(Vector2(21,4))<1.8 and abbey.secret.visible:
		abbey.secret.visible = false
		tell("Hidden reliquary discovered")
	elif near(Vector2(15,11)):
		tell("Corrupt all three shrines to break the seal")
	else:
		tell("Stand beside a golden shrine to corrupt it")

func potion():
	if potions>0 and hp<max_hp():
		potions -= 1
		hp = minf(max_hp(),hp+55)
		sound("chime")

func combat_sprite(kind,p,size):
	var node = abbey.sprite("combat%d"%kind,p,size*0.625,size)
	node.pixel_size = size/64.0
	node.hframes = 7
	node.offset.y = -8
	return node

func hurt(amount):
	hp -= amount*(0.25 if shield>0 else 1.0)
	flash = 0.26
	sound("hurt")
	if hp<=0:
		mode("lost")

func fire(m):
	var direction = m.locked-m.p
	# The boss fans out three bolts. All follow the original aim, so strafing works.
	for angle in ([-0.29,0.0,0.29] if m.kind==3 else [0.0]):
		var node = abbey.sprite("bolt%d"%m.kind,m.p,1.46,0.48)
		bolts.append({"node":node,"p":m.p,"v":direction.normalized().rotated(angle)*3.5,
			"life":2.3,"damage": [0,6,8,17,0][m.kind]})

func move_bolts(dt):
	for shot in bolts.duplicate():
		var next = shot.p+shot.v*dt
		shot.life -= dt
		var blocked = not abbey.clear(shot.p,next)
		var hit = not blocked and Geometry2D.get_closest_point_to_segment(pos,shot.p,next).distance_to(pos)<0.21
		if blocked or hit or shot.life<=0:
			shot.node.queue_free()
			bolts.erase(shot)
			if hit:
				hurt(shot.damage)
				if state=="lost":
					return
		else:
			shot.p = next
			shot.node.position = abbey.world(next,1.46)

func pursue(m,dest,step):
	var motion = m.p.direction_to(dest)
	for other in mobs:
		if other==m:
			continue
		var away = m.p-other.p
		if away.length_squared()<0.45:
			motion += away.normalized()*(0.68-away.length())*1.7
	m.p = abbey.slide(m.p,motion.limit_length()*step*0.92)
	m.node.frame = 1+int(clock*6)%2

func enemy_action(m,step,visible,dist):
	var reach = [0.94,5.0,3.6,4.0,1.08][m.kind]
	m.wait = maxf(0,m.wait-step)
	if visible:
		m.last_seen = pos
		m.memory = 2.0
	else:
		m.memory -= step
	if m.phase=="windup":
		m.node.frame = 3 if m.wait>0.32 else 4
		if m.wait<=0:
			m.phase = "recover"
			m.wait = 0.54
			m.node.frame = 5
			if m.kind in [1,2,3]:
				fire(m)
			elif visible and dist<=reach+0.16 and m.locked.distance_to(pos)<0.62:
				hurt(12 if m.kind==4 else 8)
	elif m.phase=="recover":
		m.node.frame = 5 if m.wait>0.33 else 6
		if m.wait<=0:
			m.phase = "ready"
			m.wait = 0.42 if m.kind==3 else 1.0
	elif visible and dist<=reach:
		m.node.frame = 0
		if m.wait<=0:
			m.phase = "windup"
			m.locked = pos
			m.wait = 0.64
			m.node.frame = 3
	elif m.memory>0 and m.p.distance_to(m.last_seen)>0.12:
		pursue(m,m.last_seen,step)
	else:
		m.node.frame = 0
	var lunge = 0.18 if m.node.frame==5 else 0.0
	var offset = m.p.direction_to(m.locked)*minf(lunge,dist*0.32)
	m.node.position = abbey.world(m.p+offset,m.node.pixel_size*40)

func tick_enemies(dt):
	move_bolts(dt)
	if state!="play":
		return
	for m in mobs:
		var dist = pos.distance_to(m.p)
		m.hit -= dt
		m.curse -= dt
		m.node.modulate = Color(2,0.35,0.35) if m.hit>0 else (Color("ca6aff") if m.curse>0 else m.base)
		var visible_now = dist<=minf(7.0,abbey.camera.far/abbey.CELL-0.1) and abbey.clear(m.p,pos)
		enemy_action(m,dt*(0.5 if m.curse>0 else 1.0),visible_now,dist)
		if state!="play":
			return
	if ally:
		tick_servant(dt)

func servant_target():
	# Keep a living target through turns and brief breaks in line of sight.
	if ally.target in mobs and pos.distance_to(ally.target.p)<=8.0:
		return ally.target
	var best = null
	var nearest = INF
	for enemy in mobs:
		var distance = ally.p.distance_squared_to(enemy.p)
		if distance>=nearest or pos.distance_to(enemy.p)>6.5:
			continue
		if abbey.clear(pos,enemy.p) or abbey.clear(ally.p,enemy.p):
			best = enemy
			nearest = distance
	return best

func tick_servant(dt):
	ally.wait -= dt
	ally.scan -= dt
	if ally.scan<=0 or (ally.target and ally.target.hp<=0):
		var next = servant_target()
		if next!=ally.target:
			ally.target = next
			ally.route.clear()
			ally.wait = maxf(0.3,ally.wait)
		ally.scan = 0.2

	var target = ally.target
	var dest = target.p if target else pos
	var distance = ally.p.distance_to(dest)
	var visible_dest = abbey.clear(ally.p,dest)
	var reach = 0.64 if target else 1.25
	var frame = 0
	if not visible_dest or distance>reach:
		var goal = abbey.cell(dest)
		if not ally.route.is_empty() and ally.route.back()!=Vector2(goal):
			ally.route.clear()
		if not visible_dest and ally.route.is_empty():
			ally.route = abbey.servant_route(ally.p,dest)
		while not ally.route.is_empty() and ally.p.distance_to(ally.route.front())<0.06:
			ally.route.pop_front()
		var waypoint = dest if ally.route.is_empty() else ally.route.front()
		var next = ally.p.move_toward(waypoint,dt*2.9)
		var moved = abbey.slide(ally.p,next-ally.p)
		if moved.is_equal_approx(ally.p):
			ally.route = abbey.servant_route(ally.p,dest)
		ally.p = moved
		frame = 1+int(clock*6)%2
		# Closing a small gap must not restart the attack timer.
		if distance>1.0:
			ally.wait = maxf(0.22,ally.wait)
	elif target:
		if ally.wait<=0:
			damage(target,18)
			ally.wait = 1.2
		if ally.wait>0.93:
			frame = 5
		elif ally.wait<0.35:
			frame = 4
	if visible_dest and distance<=reach:
		ally.route.clear()
	ally.node.position = abbey.world(ally.p,0.88)
	ally.node.frame = frame
	# Keep the enemy readable when the servant crosses the player's aim.
	var offset = ally.p-pos
	var in_front = offset.dot(forward())>0 and absf(offset.cross(forward()))<0.32
	ally.node.modulate.a = 0.4 if in_front and target else 1.0

func step_game(dt):
	clock += dt
	swing = maxf(0,swing-dt)
	timer -= dt
	flash = maxf(0,flash-dt)
	cooldown = maxf(0,cooldown-dt)
	shield = maxf(0,shield-dt)
	mana = minf(max_mp(),mana+dt*2.4)
	yaw += (int(Input.is_key_pressed(KEY_LEFT))-int(Input.is_key_pressed(KEY_RIGHT)))*dt*2.15
	var velocity = forward()*float(int(Input.is_key_pressed(KEY_W))-int(Input.is_key_pressed(KEY_S)))+forward().rotated(PI/2)*float(int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)))
	pos = abbey.slide(pos,velocity.normalized()*dt*1.92)
	stride += velocity.length()*dt*8
	if Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT) or Input.is_key_pressed(KEY_SPACE):
		attack(false)
	elif Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT) or Input.is_key_pressed(KEY_F):
		attack(true)
	for it in items.duplicate():
		if it.id in ["elixir","relic"] and pos.distance_to(it.p)<0.65:
			if it.id=="elixir":
				potions += 1
				tell("Blood tonic   •   [H] Drink")
			elif ring:
				souls += 5
				tell("Five captive souls claimed")
			else:
				ring = true
				tell("Ring of Ruin   •   [I] Equip in inventory")
			it.node.queue_free()
			items.erase(it)
			sound("chime")
	for s in sparks.duplicate():
		s[1] -= dt
		if s[1]<=0:
			sparks.erase(s)
	if state=="play":
		tick_enemies(dt)
	if not seen.has(abbey.cell(pos)):
		seen[abbey.cell(pos)] = true

func view():
	abbey.camera.position = abbey.world(pos,1.54+0.045*sin(stride))
	abbey.camera.rotation.y = yaw

func begin_sample():
	set_quality(bench.size())
	bench_frames = 0
	bench_start = Time.get_ticks_msec()
	sparks.clear()
	for i in [5,12,22][quality]:
		sparks.append([Vector2.from_angle(TAU*i/22.0)*210,0.31])

func benchmark():
	var elapsed = Time.get_ticks_msec()-bench_start
	var t = elapsed*0.001
	yaw = 0.28*sin(t*2)
	for i in 9:
		var m = mobs[i]
		m.node.position = abbey.world(m.p,1.1+0.08*sin(t*6+i))
	for i in sparks.size():
		sparks[i][1] = fmod(t+i*0.023,0.34)
	if elapsed<1000:
		return
	bench_frames += 1
	if elapsed>=5000:
		bench.append(roundi(bench_frames*1000.0/(elapsed-1000)))
		if bench.size()==3:
			mode("results")
		else:
			begin_sample()

func _process(dt):
	if state=="bench":
		benchmark()
	if state=="play":
		step_game(minf(dt,0.066))
		if Engine.get_frames_per_second()<30 and quality>0:
			slow += dt
			if slow>4:
				set_quality(quality-1)
				tell("Resolution lowered for smoother play")
		else:
			slow = 0
	abbey.animate(Time.get_ticks_msec()*0.001)
	view()
	queue_redraw()

func start():
	reset()
	mode("play")
	sound("doom")

func choose(n):
	if spell_available(n):
		spell = n
		tell(SPELLS[job][n])
	else:
		tell("Unlocks at level %d" % (n+1))

func _notification(what):
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready():
		shutdown()
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and state=="play":
		mode("pause")

func _input(event):
	if event is InputEventMouseMotion and state=="play":
		yaw -= event.relative.x*0.003/scale.x
	if event is InputEventMouseButton and event.pressed and event.button_index==MOUSE_BUTTON_LEFT:
		var p = to_local(event.position)
		if state=="title":
			for i in 3:
				if card(i).has_point(p):
					job = i
					sound("chime")
			if Rect2(446,569,388,62).has_point(p):
				start()
		elif state=="pause":
			for i in 5:
				if Rect2(405,251+i*55,470,48).has_point(p):
					pause_action(i)
		elif state in ["won","lost"] and Rect2(440,469,400,60).has_point(p):
			mode("title")
	if not event is InputEventKey or not event.pressed or event.echo:
		return
	var key = event.keycode
	if key==KEY_F11:
		DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode()==DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN)
	if key==KEY_F3:
		fps = not fps
	if state in ["bench","results"]:
		if key==KEY_ESCAPE or key==KEY_ENTER:
			set_quality(old_quality)
			mode("title")
		return
	if state=="title":
		if key==KEY_F8:
			old_quality = quality
			bench.clear()
			mode("bench")
			pos = Vector2(15,19)
			for i in 9:
				mobs[i].p = Vector2(12.6+(i%3)*2.4,14+floori(i/3.0)*1.5)
			begin_sample()
		if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
			job = posmod(job+(1 if key in [KEY_RIGHT,KEY_D] else -1),3)
		if key in [KEY_1,KEY_2,KEY_3]:
			job = key-KEY_1
		if key==KEY_ENTER:
			start()
		if key==KEY_ESCAPE:
			shutdown()
	elif state in ["won","lost"]:
		if key in [KEY_ENTER,KEY_ESCAPE]:
			mode("title")
	else:
		if key==KEY_ESCAPE:
			mode("pause" if state=="play" else "play")
		elif key in [KEY_M,KEY_I,KEY_B]:
			var panel = {KEY_M:"map",KEY_I:"pack",KEY_B:"book"}[key]
			mode("play" if state==panel else panel)
		elif key==KEY_H and state in ["play","pack"]:
			potion()
		elif key==KEY_E and state=="play":
			interact()
		elif key==KEY_E and state=="pack" and ring:
			equipped = not equipped
		elif key in [KEY_1,KEY_2,KEY_3] and state in ["play","book"]:
			choose(key-KEY_1)
		elif state=="pause" and key==KEY_T:
			var sync = DisplayServer.window_get_vsync_mode()
			DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if sync==DisplayServer.VSYNC_DISABLED else DisplayServer.VSYNC_DISABLED)
		elif state=="pause" and key in [KEY_Q,KEY_V,KEY_R]:
			pause_action({KEY_Q:1,KEY_V:2,KEY_R:3}[key])

func pause_action(i):
	match i:
		0: mode("play")
		1: set_quality((quality+1)%3)
		2:
			muted = not muted
			AudioServer.set_bus_mute(0,muted)
		3: mode("title")
		4: shutdown()

func card(i):
	return Rect2(187+306*i,206,294,329)


func _exit_tree():
	drone.stop()
	for player in sounds:
		player.stop()
