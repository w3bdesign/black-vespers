extends Node3D

const CELL = 2.5
const GATE = Vector2i(15,10)
const DIRS = [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]
var tiles = {}
var lights = []
var torches = []
var last_flicker = -1.0
var gate
var secret
var camera = Camera3D.new()
var viewport = SubViewport.new()
var textures = {}
var materials = {}

func tex(id):
	if not textures.has(id):
		textures[id] = load("res://art/%s.png" % id)
	return textures[id]

func room(x,y,w,h):
	for i in range(x,x+w):
		for j in range(y,y+h):
			tiles[Vector2i(i,j)] = true

func setup(parent):
	parent.add_child(viewport)
	viewport.add_child(self)
	viewport.add_child(camera)
	camera.current = true
	camera.fov = 72
	var env = Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color("171123")
	env.fog_enabled = true
	env.fog_light_color = Color("1b1429")
	env.fog_density = 0.045
	camera.environment = env
	# Crypt, crossing, side chapels, nave
	room(12,26,7,6)
	room(14,22,3,4)
	room(10,13,11,10)
	room(5,16,21,3)
	room(1,13,6,8)
	room(24,13,6,8)
	room(2,22,4,7)
	room(3,20,2,3)
	room(6,26,6,2)
	room(25,22,4,7)
	room(26,20,2,3)
	room(19,26,6,2)
	room(14,11,3,2)
	room(15,8,1,3)
	room(10,1,11,7)
	room(21,4,1,1)
	room(22,3,2,3)
	for x in [12,18]:
		for y in [3,6,15,20,27]:
			tiles.erase(Vector2i(x,y))
	for p in [Vector2i(13,26),Vector2i(17,26),Vector2i(14,22),Vector2i(16,22),
			Vector2i(10,17),Vector2i(20,17),Vector2i(3,15),Vector2i(27,15),
			Vector2i(15,13),Vector2i(3,26),Vector2i(27,26),Vector2i(15,5)]:
		lights.append(Vector2(p))
	build()
	gate = barrier(GATE)
	secret = barrier(Vector2i(21,4))

func barrier(p):
	var b = MeshInstance3D.new()
	b.mesh = BoxMesh.new()
	b.mesh.size = Vector3(CELL,4,CELL)
	b.material_override = material("gold")
	b.position = world(p,2)
	add_child(b)
	return b

func world(p,y):
	return Vector3(p.x*CELL,y,p.y*CELL)

func cell(p):
	return Vector2i(p.round())

func open(p):
	return tiles.has(p) and (p != GATE or not gate.visible) and (p != Vector2i(21,4) or not secret.visible)

func clear(a,b):
	var n = ceili(a.distance_to(b)*9)
	for i in range(1,n+1):
		if not open(cell(a.lerp(b,float(i)/n))):
			return false
	return true

func slide(p,v):
	for offset in [Vector2(v.x,0),Vector2(0,v.y)]:
		var ok = true
		for corner in [Vector2(-1,-1),Vector2(1,-1),Vector2(-1,1),Vector2(1,1)]:
			if not open(cell(p+offset+corner*0.16)):
				ok = false
		if ok:
			p += offset
	return p

func sprite(id,p,height,width):
	var s = Sprite3D.new()
	s.texture = tex(id)
	s.pixel_size = width/s.texture.get_width()
	s.billboard = BaseMaterial3D.BILLBOARD_FIXED_Y
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.position = world(p,height)
	add_child(s)
	return s

func material(id):
	if not materials.has(id):
		var m = StandardMaterial3D.new()
		m.albedo_texture = tex(id)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		m.vertex_color_use_as_albedo = true
		materials[id] = m
	return materials[id]

func quad(st,a,b,c,d,shade):
	var points = [a,b,c,d]
	var uv = [Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
	for i in [0,1,2,0,2,3]:
		var v = points[i]
		var power = 0.0
		for l in lights:
			power = maxf(power,1.0-l.distance_to(Vector2(v.x,v.z)/CELL)*0.37)
		st.set_color((Color(0.63,0.64,0.82)+Color(0.86,0.44,0.13)*power)*shade)
		st.set_uv(uv[i])
		st.add_vertex(v)

func build():
	var batches = {}
	for id in ["stone","floor","vault","gold"]:
		var st = SurfaceTool.new()
		st.begin(Mesh.PRIMITIVE_TRIANGLES)
		st.set_material(material(id))
		batches[id] = st
	for k in tiles:
		var p = Vector2(k)
		var a = world(p-Vector2.ONE*0.5,0)
		var x = Vector3.RIGHT*CELL
		var z = Vector3.BACK*CELL
		var up = Vector3.UP*4
		quad(batches.floor,a,a+x,a+x+z,a+z,0.91)
		quad(batches.vault,a+up,a+x+up,a+x+z+up,a+z+up,0.53)
		for dir in DIRS:
			if tiles.has(k+dir):
				continue
			var q = p+Vector2(dir)*0.5
			var u = Vector2(dir).orthogonal()*0.5
			var l = world(q-u,0)
			var r = world(q+u,0)
			for h in [0,1]:
				var y = up*0.5*h
				quad(batches.stone,l+y+up*0.5,r+y+up*0.5,r+y,l+y,1.0 if dir.x else 0.87)
			var lip = -world(dir,0)*0.006
			quad(batches.gold,l+lip+up*0.94,r+lip+up*0.94,r+lip+up,r+lip+up,0.78)
			var at = q-Vector2(dir)*0.11
			if k.y<9 and (k.x+k.y)%2==0:
				var window = sprite("window",q-Vector2(dir)*0.02,2.12,2.28)
				window.billboard = BaseMaterial3D.BILLBOARD_DISABLED
				window.rotation.y = PI/2 if dir.x else 0
			elif p in lights or (k.y in [5,17,27] and dir.x != 0):
				var s = sprite("torch",at,1.95,1.25)
				var g = sprite("glow",at-Vector2(dir)*0.07,2.23,3.5)
				torches.append([s,g])
			elif (k.x+k.y)%4 == 0:
				var s = sprite("banner",q-Vector2(dir)*0.02,2.5,2.5)
				s.billboard = BaseMaterial3D.BILLBOARD_DISABLED
				s.rotation.y = PI/2 if dir.x else 0
	for st in batches.values():
		var mesh = MeshInstance3D.new()
		mesh.mesh = st.commit()
		add_child(mesh)

func set_detail(level):
	for pair in torches:
		pair[1].visible = level>0
		pair[1].visibility_range_end = 12.0 if level==1 else 22.0
		pair[0].visibility_range_end = camera.far

func animate(time):
	if time-last_flicker<0.065:
		return
	last_flicker = time
	for pair in torches:
		var torch = pair[0]
		if torch.position.distance_squared_to(camera.position)>144.0:
			continue
		var wave = sin(time*11+torch.position.z)
		if pair[1].visible:
			pair[1].modulate.a = 0.82+wave*0.18
		torch.scale.y = 1+wave*0.07

# Walk through open tile centers when a corner blocks a servant's direct route.
func servant_route(start,goal):
	var first = cell(start)
	var last = cell(goal)
	var queue = [first]
	var parent = {first:first}
	var cursor = 0
	while cursor<queue.size() and not parent.has(last):
		var tile = queue[cursor]
		cursor += 1
		for direction in DIRS:
			var neighbor = tile+direction
			if not parent.has(neighbor) and open(neighbor):
				parent[neighbor] = tile
				queue.append(neighbor)
	var path = []
	if parent.has(last):
		while last!=first:
			path.push_front(Vector2(last))
			last = parent[last]
		path.push_front(Vector2(first))
	return path
