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
				g.attack(g.mana>=7)
		elif g.pos.distance_to(dest)<0.08:
			return
		else:
			g.pos = g.abbey.slide(g.pos,g.pos.direction_to(dest)*0.07)
		g.step_game(0.04)
	check(false,"stuck at %s going to %s"%[g.pos,dest])

func run():
	g = load("res://Main.tscn").instantiate()
	root.add_child(g)
	g.set_process(false)
	for job in 3:
		g.job = job
		g.start()
		g.set_quality(job)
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
			if job==0 and slot==2:
				g.damage(g.mobs[1],100)
			var old_mp = g.mana
			g.attack(true)
			check(old_mp-g.mana==g.COSTS[slot],"spell "+g.SPELLS[job][slot])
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
