extends "res://game.gd"

const GOLD = Color("d7ae69")
const CREAM = Color("fff0ca")
const DIM = Color("bca999")
const DARK = Color("100e18")
const EDGE = Color("614437")
const RED = Color("8d2336")
const ACCENT = [Color("67edc0"),Color("d8a1ff"),Color("ff886e")]
const TITLE = preload("res://art/Cinzel.ttf")

func text(s,x,y,size=18,color=CREAM,fancy=false):
	var f = TITLE if fancy else ThemeDB.fallback_font
	var w = f.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	var p = Vector2(round(x-w/2),y)
	painter.draw_string(f,p+Vector2(1,2),s,0,-1,size,Color.BLACK)
	painter.draw_string(f,p,s,0,-1,size,color)

func box(x,y,w,h,c):
	painter.draw_rect(Rect2(x,y,w,h),c)

func gem(x,y,r,c):
	painter.draw_colored_polygon(PackedVector2Array([Vector2(x-r,y),Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r)]),c)

func frame(rect,c=EDGE,fill=DARK):
	painter.draw_rect(rect,fill)
	painter.draw_rect(rect,c,false,2)
	painter.draw_rect(rect.grow(-5),Color(c,0.38),false)
	for p in [rect.position,rect.end,Vector2(rect.position.x,rect.end.y),Vector2(rect.end.x,rect.position.y)]:
		gem(p.x,p.y,5,c)

func rule(y,w):
	box(640-w,y,w*2,1,EDGE)
	for x in [640-w,640,640+w]:
		gem(x,y,5,GOLD)
	gem(640,y,3,RED)

func button(rect,label):
	var hover = rect.has_point(get_local_mouse_position())
	frame(rect,CREAM if hover else GOLD,Color("ae3145") if hover else RED)
	text(label,rect.get_center().x,rect.get_center().y+8,22,CREAM,true)

func portrait(i,x,y,w):
	painter.draw_texture_rect_region(abbey.tex(str(i)),Rect2(x-w/2,y,w,w*0.75),Rect2(0,0,64,48))

func title_screen():
	box(0,0,1280,720,Color("100916ab"))
	text("T H E    F A L L    O F    S A I N T    O R R I N",640,44,14,GOLD)
	text("Black Vespers",640,124,80,CREAM,true)
	rule(151,298)
	text("Choose your vessel",640,185,21,GOLD,true)
	for i in 3:
		var rect = card(i)
		var x = rect.get_center().x
		var col = ACCENT[i]
		var selected = job==i
		frame(rect,GOLD if selected else EDGE,Color("1c1521") if selected else DARK)
		if rect.has_point(get_local_mouse_position()):
			draw_rect(rect.grow(-3),GOLD,false)
		draw_circle(Vector2(x,302),79,Color(col,0.08))
		for radius in [68,75]:
			draw_arc(Vector2(x,302),radius,0,TAU,64,Color(col,0.46),1,true)
		portrait(i,x,221,212)
		box(x-131,380,262,1,EDGE)
		gem(x,380,5,col)
		text(JOBS[i],x,421,26,CREAM,true)
		text(["Bind the dead","Burn the faithful","Break their ranks"][i],x,451,17,col)
		text(SPELLS[i][0]+"   /   "+SPELLS[i][1],x,484,16,DIM)
		text(SPELLS[i][2],x,506,16,DIM)
		if selected:
			gem(x,535,11,GOLD)
			gem(x,535,6,col)
	button(Rect2(446,569,388,62),"Enter the crypt")
	text("1 – 3   Choose class          Enter   Begin          F8   Benchmark          F11   Fullscreen          Esc   Quit",640,678,16,DIM)

func bar(x,y,w,h,value,total,c):
	box(x,y,w,h,Color("302332"))
	box(x,y,w*clampf(float(value)/total,0,1),h,c)
	painter.draw_rect(Rect2(x,y,w,h),EDGE,false)

func hud():
	var col = ACCENT[job]
	draw_texture_rect_region(cache.get_texture(),Rect2(0,0,1280,68),Rect2(Vector2.ZERO,Vector2(1280,68)*scale))
	var target = aim()
	if target:
		text(ENEMIES[target.kind],640,99,19)
		bar(550,110,180,7,target.hp,target.life,RED)
	for shift in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		draw_line(Vector2(640,360)+shift*5,Vector2(640,360)+shift*10,CREAM,2)
	if swing>0:
		var progress = 1.0-swing/0.26
		var a = -1.9+progress*2.0
		draw_arc(Vector2(600,487),197,a-0.92,a,16,col,10)
		draw_arc(Vector2(600,487),194,a-0.85,a,16,CREAM,4)
	var hand = Vector2(862-155*cooldown,407-87*cooldown+7*sin(stride))
	hand.x -= 420*sin(PI*swing/0.26)
	draw_texture_rect(abbey.tex("hand"),Rect2(hand,Vector2(205,205)),false)
	var orb = hand+Vector2(74,29+5*sin(clock*2.5))
	for i in (2 if quality==0 else 6):
		draw_circle(orb,18+i*(18 if quality==0 else 6),Color(col,0.14 if quality==0 else 0.065))
	gem(orb.x,orb.y,17,col)
	gem(orb.x,orb.y,9,CREAM)
	gem(hand.x+126,hand.y+128,12,col)
	for a in sparks:
		draw_circle(Vector2(640,360)+a[0]*(1-a[1]/0.34),a[1]*13,col)
	if flash>0:
		box(0,0,1280,720,Color(0.85,0.05,0.08,flash))
	if timer>0:
		text(notice,640,547,19,GOLD)
	for it in items:
		if it.id=="shrine" and near(it.p):
			text("[E]  Corrupt shrine",640,509,25,CREAM,true)
	if shield>0 or ally:
		text("Soul Shield  %ds"%ceili(shield) if shield>0 else ("Servant attacking" if ally.target else "Servant bound"),129,90,17,col)
	if pos.distance_to(Vector2(15,11))<1.6 and sigils<3:
		text("Sealed   •   Corrupt all three shrines",640,484,18)
	draw_texture_rect_region(cache.get_texture(),Rect2(0,572,1280,148),Rect2(Vector2(0,68)*scale,Vector2(1280,148)*scale))
	bar(175,628,230,22,hp,max_hp(),Color("a22a40"))
	bar(175,659,230,22,mana,max_mp(),Color("34498c"))
	text("%d / %d HP"%[ceili(hp),max_hp()],290,645,15)
	text("%d / %d MP"%[int(mana),max_mp()],290,676,15)
	bar(441+181*spell,685,154,3,0.72-cooldown,0.72,col)

func area_name():
	return "Cathedral" if pos.y<10 else ("Sanctum" if pos.y<23 else "Forgotten Crypts")

# Pack both HUD strips into one small texture, leaving animated bars separate.
var cache = SubViewport.new()
var panel = Node2D.new()
var painter: Node2D
var cached_state = []

func _ready():
	painter = self
	cache.disable_3d = true
	cache.transparent_bg = true
	cache.render_target_update_mode = SubViewport.UPDATE_DISABLED
	add_child(cache)
	cache.add_child(panel)
	panel.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	panel.draw.connect(draw_panels)
	super()

func _process(dt):
	super(dt)
	if state in ["play","bench"]:
		var current = [job,spell,xp,potions,sigils,area_name(),scale]
		if current!=cached_state:
			cached_state = current
			cache.size = Vector2i(Vector2(1280,216)*scale)
			panel.scale = scale
			cache.render_target_update_mode = SubViewport.UPDATE_ONCE
			panel.queue_redraw()

func draw_panels():
	painter = panel
	var col = ACCENT[job]
	frame(Rect2(445,10,390,50))
	text(area_name(),640,43,23,GOLD,true)
	frame(Rect2(16,12,238,44))
	text("Shrines   %d / 3" % sigils if sigils<3 else "Slay the Inquisitor",135,41,18,CREAM,true)
	frame(Rect2(1026,12,238,44))
	text("M  Map    I  Pack    B  Spells",1145,40,16,DIM)
	panel.draw_set_transform(Vector2(0,-504))
	frame(Rect2(7,580,1266,133))
	portrait(job,88,588,152)
	text(JOBS[job]+"   •   Lv. "+str(level()),290,613,19,col,true)
	bar(175,691,230,4,xp,8,GOLD)
	for i in 3:
		var x = 518+i*181
		frame(Rect2(x-84,600,168,92),col if spell==i else EDGE)
		text("[%d]"%(i+1),x,626,15,GOLD)
		text(SPELLS[job][i],x,652,17,CREAM if spell_available(i) else DIM,true)
		text("%d MP"%COSTS[job][i] if spell_available(i) else "Level %d"%(i+1),x,677,15,col if spell_available(i) else DIM)
	text("H   Tonic × %d"%potions,1120,621,18,GOLD)
	text("LMB   Attack     RMB   Cast",1120,654,16)
	text("WASD   Move     Esc   Pause",1120,681,16,DIM)
	painter = self

func overlay():
	box(0,0,1280,720,Color("06040bd0"))
	if state in ["won","lost"]:
		text("The abbey is yours" if state=="won" else "Your reign is over",640,283,56,CREAM,true)
		rule(325,330)
		text("%d souls harvested     •     %d shrines profaned"%[souls,sigils],640,381,23,GOLD)
		button(Rect2(440,469,400,60),"Return to the crypt")
		return
	frame(Rect2(283,43,714,634),GOLD)
	text({"pause":"Vespers","map":"Abbey map","pack":"Inventory","book":"Grimoire"}[state],640,116,40,CREAM,true)
	rule(138,261)
	if state=="map":
		var origin = Vector2(423,150)
		for k in abbey.tiles:
			if k.x>=21 and k.y<8 and abbey.secret.visible:
				continue
			var p = origin+Vector2(k)*14
			box(p.x-7,p.y-7,13,13,Color("96684d") if seen.has(k) else Color("413443"))
		for it in items:
			if it.id in ["shrine","ruin"]:
				var p = origin+it.p*14
				gem(p.x,p.y,7,GOLD if it.id=="shrine" else ACCENT[0])
		var gate = origin+Vector2(15,10)*14
		gem(gate.x,gate.y,7,RED if sigils<3 else ACCENT[0])
		var here = origin+pos*14
		draw_circle(here,6,CREAM)
		draw_line(here,here+forward()*15,CREAM,3)
		text("Gold  Shrine      Red  Seal      Green  Corrupted",640,625,16,DIM)
	elif state=="pack":
		portrait(job,640,164,170)
		text("%s    /    Level %d    /    %d souls"%[JOBS[job],level(),souls],640,333,23,GOLD,true)
		text("Blood tonic × %d    •    [H] Restore 55 HP"%potions,640,403,20)
		text("Ring of Ruin   +28% damage" if ring else "Ring slot empty   •   Search the east crypt",640,475,20)
		if ring:
			text("[E] Unequip" if equipped else "[E] Equip",640,514,18,GOLD)
		text("Each corrupted shrine grants 10 maximum HP.",640,592,17,DIM)
	elif state=="book":
		for i in 3:
			text("[%d]  %s     /     %d MP"%[i+1,SPELLS[job][i],COSTS[job][i]],640,211+i*145,23,GOLD,true)
			text(NOTES[job][i],640,247+i*145,19)
			text("Selected" if spell==i else ("Available" if spell_available(i) else "Unlock at level %d"%(i+1)),640,280+i*145,16,ACCENT[job])
		text("Gain a level after four kills. Mana regenerates over time.",640,610,17,DIM)
	else:
		text("Profane three shrines and overthrow the High Inquisitor.",640,188,19)
		text("E  Interact     Space  Attack     F  Cast     H  Heal",640,220,16,DIM)
		var labels = ["Resume","[Q]  Graphics   /   "+PRESETS[quality],"[V]  Sound   /   "+("Off" if muted else "On"),"[R]  Abandon run","Quit game"]
		for i in 5:
			button(Rect2(405,251+i*55,470,48),labels[i])
		text("F3   Performance      F11   Fullscreen      T   VSync %s"%("off" if DisplayServer.window_get_vsync_mode()==DisplayServer.VSYNC_DISABLED else "on"),640,591,17,GOLD)
	text("Esc    /    Return",640,655,16,DIM)

func _draw():
	draw_texture_rect(abbey.viewport.get_texture(),Rect2(0,0,1280,720),false)
	if state=="title":
		title_screen()
	elif state=="play" or state=="bench":
		hud()
		if state=="bench":
			frame(Rect2(399,8,482,56))
			text("Benchmark   /   "+PRESETS[quality]+"   •   Esc to cancel",640,43,20,GOLD)
	elif state=="results":
		frame(Rect2(340,150,600,420),GOLD)
		text("Performance",640,225,38,GOLD,true)
		rule(255,220)
		for i in 3:
			text("%s     •     %d FPS"%[PRESETS[i],bench[i]],640,320+i*55,24)
		text("Four-second average per preset   /   60 FPS cap",640,484,17,DIM)
		text("Enter   Return to title",640,533,18,GOLD)
	else:
		overlay()
	if fps:
		text("%d FPS   %s"%[Engine.get_frames_per_second(),PRESETS[quality]],1150,89,17)
