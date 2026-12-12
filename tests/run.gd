extends SceneTree
var g
var failures = 0

func _initialize():
	run.call_deferred()

func check(ok,msg):
	if not ok:
		printerr("FAIL: ",msg)
		failures += 1

func traverse(dest):
	for i in 2000:
		if g.state!="play":
			return
		var foe = null
		var nearest = 5.7
		for m in g.mobs:
			var d = m.p.distance_to(g.pos)
			if d<nearest and g.abbey.clear(g.pos,m.p):
				nearest = d
				foe = m
		if g.hp<55:
			g.potion()
		if foe:
			g.yaw = -Vector2.UP.angle_to(foe.p-g.pos)
			if g.job==2 and nearest>1.4:
				g.pos = g.abbey.slide(g.pos,g.forward()*0.07)
			else:
				if g.job==0 and g.level()>=2:
					g.choose(1)
				g.attack(g.mana>=7 and (g.job!=0 or g.spell==1))
		elif g.pos.distance_to(dest)<0.08:
			return
		else:
			g.pos = g.abbey.slide(g.pos,g.pos.direction_to(dest)*0.07)
		g.step_game(0.04)
	check(false,"stuck at %s going to %s"%[g.pos,dest])

func check_attacks():
	g.job = 0
	g.start()
	g.pos = Vector2(15,24.8)
	var guard = g.mobs[0]
	var health = g.hp
	for i in 11:
		g.tick_enemies(0.05)
	check(guard.phase=="windup" and guard.node.frame==3 and g.hp==health,"melee windup")
	g.pos += Vector2.RIGHT
	for i in 13:
		g.tick_enemies(0.05)
	check(guard.phase=="recover" and guard.node.frame==5 and g.hp==health,"dodged strike")
	g.start()
	var archer = g.mobs[1]
	archer.p = Vector2(15,27)
	for i in 24:
		g.tick_enemies(0.05)
	check(g.bolts.size()==1 and g.hp==health,"ranged attack travels before dealing damage")
	g.pos.x += 1
	for i in 30:
		g.tick_enemies(0.05)
	check(g.bolts.is_empty() and g.hp==health,"sidestep and wall impact")
	archer.locked = g.pos
	g.fire(archer)
	for i in 22:
		g.move_bolts(0.05)
	check(g.hp==health-6 and g.bolts.is_empty(),"impact deals damage once")
	g.fire(archer)
	g.start()
	check(g.bolts.is_empty(),"restart clears incoming attacks")

func check_servant(preset):
	g.job = 0
	g.set_quality(preset)
	g.start()
	var first = g.mobs[0]
	check(g.aim()==first,"first guard in range")
	g.choose(1)
	check(g.spell==1,"Bone Shard available immediately")
	g.choose(0)
	g.attack(true)
	check(g.spell==1,"switch to Bone Shard after summoning")
	for i in 16:
		g.step_game(0.05)
	g.attack(true)
	check(first.hp==26,"level one Bone Shard damage")
	for i in 15:
		g.step_game(0.05)
	g.mana = 0
	var previous_hp = first.hp
	g.attack(false)
	check(first.hp==previous_hp-12,"free basic attack while summoned")

	g.start()
	first = g.mobs[0]
	g.attack(true)
	for i in 130:
		g.yaw += 0.19
		g.step_game(0.05)
	check(first.hp<=0 and g.xp==1,"servant kills first guard while player turns")
	var resting = g.ally.p
	for i in 36:
		g.yaw += 0.22
		g.step_game(0.05)
	check(g.ally.p.distance_to(resting)<0.01,"turning does not move idle servant")

	# Route around the pillar at (12, 20) with a clear view from the player.
	g.start()
	g.pos = Vector2(13,21)
	g.attack(true)
	first = g.mobs[0]
	first.p = Vector2(13,20)
	g.mobs[2].p = Vector2(11,16)
	g.ally.p = Vector2(11,20)
	for i in 50:
		g.tick_servant(0.05)
		check(g.abbey.open(g.abbey.cell(g.ally.p)),"servant stays on walkable tiles")
	check(first.hp<first.life,"servant routes around pillar and strikes")
	g.damage(first,100)
	g.tick_servant(0.05)
	check(g.ally.target!=null and g.ally.target!=first,"reacquire after kill")

func run():
	g = load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	check(g.quality==2 and g.abbey.viewport.size==Vector2i(640,360),"High graphics at startup")
	check_attacks()
	for preset in 3:
		check_servant(preset)
	for job in 3:
		g.job = job
		g.start()
		g.set_quality(job)
		if job==0:
			check(g.spell==0 and g.SPELLS[0][0]=="Raise Dead","starting spell")
			g.attack(true)
			check(g.ally!=null and g.graves.is_empty() and g.xp==0,"summon before first kill")
		check(not g.abbey.open(g.abbey.GATE),"sealed")
		check(g.abbey.slide(Vector2(15,31.3),Vector2(0,0.2)).y<31.5,"wall collision")
		for x in [3,27,15]:
			traverse(Vector2(15,17))
			traverse(Vector2(x,17))
			traverse(Vector2(x,12 if x==15 else 14))
			g.interact()
			if x!=15:
				traverse(Vector2(x,17))
		check(g.sigils==3 and g.abbey.open(g.abbey.GATE),"unsealed")
		traverse(Vector2(15,3))
		print(g.JOBS[job]," ",g.state," hp=",g.hp," level=",g.level()," kills=",g.xp)
		check(g.state=="won" and g.level()==3,"campaign")
		g.start()
		check(g.sigils==0 and g.level()==1 and not g.ring,"reset")
		g.xp=8
		g.pos = Vector2(15,25)
		for slot in 3:
			g.choose(slot)
			g.cooldown = 0
			g.mobs[0].hp = 300
			var old_mp = g.mana
			g.attack(true)
			check(old_mp-g.mana==g.COSTS[job][slot],"spell "+g.SPELLS[job][slot])
		g.start()
		g.pos = Vector2(15,24.4)
		g.hp = 1
		for i in 40:
			if g.state=="play":
				g.step_game(0.05)
		check(g.state=="lost","death")
		await process_frame
	g.queue_free()
	await create_timer(0.25).timeout
	print("Failures: ",failures)
	quit(1 if failures else 0)
