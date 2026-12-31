extends StaticBody3D
## Bounded 20 x 15 m roof. Only structural masses are physical colliders.
const F := preload("res://scripts/world/forms.gd")
const Gardens := preload("res://scripts/world/gardens.gd")
const Surfaces := preload("res://scripts/world/surfaces.gd")
const SCREEN := preload("res://assets/shaders/relay_screen.gdshader")
const RELAY := Vector3(1.3,0,-3.6)
var finish := Surfaces.new()
var rubber := F.finish("151918",0.1)
var amber := F.finish("ffcf8a",0.0,1.3)
var mint := F.finish("65dfbd",0,1.0)
var glass := F.finish("9eadac",0.26)
var bolts: Array[Transform3D] = []


func _ready() -> void:
	name = "Terrace"
	glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	glass.roughness = 0.12
	glass.albedo_color.a = 0.105
	var slab := Vector3(20,0.6,15)
	F.box(self,Vector3.DOWN*0.3,slab,finish.paving)
	F.solid(self,Vector3.DOWN*0.3,slab)
	_guardrail()
	_drainage()
	var pots: Array[Vector3] = []
	for side in [-1,1]:
		for z in [-3.1,4.7]:
			var at := Vector3(side*7.55,0,z)
			_planter(at)
			pots.append(at)
		_bench(Vector3(side*5.55,0,0.3))
	var rng := RandomNumberGenerator.new()
	rng.seed = 1137
	Gardens.plant(self,pots,rng)
	_entry()
	_relay()
	F.batch(self,bolts,finish.aluminium)


func _guardrail() -> void:
	var frame: Array[Transform3D] = []
	for i in 4:
		var across := i%2==0
		var length := 20.0 if across else 15.0
		var axis := Vector3.RIGHT if across else Vector3.BACK
		var normal := Vector3.BACK if across else Vector3.RIGHT
		var out := normal*(1.0 if i<2 else -1.0)
		var edge := out*(7.43 if across else 9.93)
		F.solid(self,edge+Vector3.UP*0.58,axis*length+normal*0.16+Vector3.UP*1.16)
		F.bevel(self,edge+Vector3.UP*0.063,axis*length+normal*0.133+Vector3.UP*0.126,finish.aluminium)
		F.bevel(self,edge+Vector3.UP*1.145,axis*length+normal*0.08+Vector3.UP*0.052,finish.aluminium)
		var count := int(length/1.25)
		for j in count:
			var base := edge+axis*(j*1.25-length/2+0.06)
			var post := base-out*0.041
			frame.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.047,1.12,0.047)),post+Vector3.UP*0.56))
			frame.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.119,0.132,0.119)),post+Vector3.UP*0.066))
			for height in [0.28,0.99]:
				frame.append(Transform3D(Basis.IDENTITY.scaled(axis*0.145+normal*0.036+Vector3.UP*0.035),
					base+Vector3.UP*height))
				for k in [-1,1]:
					var bolt: Vector3 = base + Vector3.UP*height-out*0.027+axis*k*0.056
					bolts.append(Transform3D(Basis.IDENTITY.scaled(Vector3.ONE*0.018),bolt))
			var pane := F.box(self,base+axis*0.624+Vector3.UP*0.629,
				axis*1.227+normal*0.012+Vector3.UP*0.965,glass)
			pane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bars := F.batch(self,frame,finish.aluminium)
	bars.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON


func _drainage() -> void:
	var grates: Array[Transform3D] = []
	for z in [-3.992,5.98]:
		F.box(self,Vector3(0,0.002,z),Vector3(19.7,0.006,0.122),rubber)
		for s in [-1,1]:
			F.box(self,Vector3(0,0.006,z+s*0.065),Vector3(19.7,0.009,0.01),finish.aluminium)
		for n in 615:
			grates.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.012,0.008,0.12)),
					Vector3(n*0.032-9.83,0.006,z)))
	F.batch(self,grates,finish.aluminium)


func _planter(at: Vector3) -> void:
	F.solid(self,at+Vector3.UP*0.31,Vector3(2.8,0.62,3.4))
	F.box(self,at+Vector3.UP*0.28,Vector3(2.63,0.56,3.23),finish.soil)
	for side in [-1,1]:
		F.bevel(self,at+Vector3(1.34*side,0.31,0),Vector3(0.12,0.62,3.4),finish.concrete)
		F.bevel(self,at+Vector3(0,0.31,1.64*side),Vector3(2.56,0.62,0.12),finish.concrete)
	F.solid(self,at+Vector3.UP*1.85,Vector3(0.49,2.5,0.49))
	F.solid(self,at+Vector3.UP*3.26,Vector3(3.64,2.14,3.64))


func _bench(at: Vector3) -> void:
	F.solid(self,at+Vector3.UP*0.26,Vector3(0.89,0.52,3.6))
	for z in [-1.35,1.35]:
		F.bevel(self,at+Vector3(0,0.207,z),Vector3(0.69,0.396,0.18),finish.powder)
		F.box(self,at+Vector3(0,0.016,z),Vector3(0.77,0.032,0.25),finish.aluminium)
		F.box(self,at+Vector3(0,0.416,z),Vector3(0.85,0.028,0.16),rubber)
	for i in 6:
		var x := -0.3675+i*0.147
		F.bevel(self,at+Vector3(x,0.475,0),Vector3(0.139,0.09,3.6),finish.timber,0.006)
		for z in [-1.35,1.35]:
			bolts.append(Transform3D(Basis.IDENTITY.scaled(Vector3(0.014,0.005,0.014)),at+Vector3(x,0.52,z)))


func _entry() -> void:
	for x in [-4.0,4.0]:
		var post := Vector3(x,1.88,6.55)
		F.bevel(self,post,Vector3(0.48,3.76,0.48),finish.powder)
		F.solid(self,post,Vector3(0.48,3.76,0.48))
		F.bevel(self,post+Vector3(0,-1.76,0),Vector3(0.53,0.24,0.53),finish.aluminium)
		F.bevel(self,post+Vector3(0,0,-0.25),Vector3(0.14,0.61,0.069),finish.aluminium)
		F.box(self,post+Vector3(0,0,-0.29),Vector3(0.076,0.53,0.019),amber)
	var roof := Vector3(0,3.85,6.28)
	F.bevel(self,roof,Vector3(9.6,0.29,2.8),finish.powder)
	F.solid(self,roof,Vector3(9.6,0.29,2.8))
	for i in 12:
		F.box(self,Vector3(0,3.68,5.02+i*0.225),Vector3(9.4,0.08,0.182),finish.timber)


func _relay() -> void:
	var panel := Node3D.new()
	panel.name = "Relay"
	add_child(panel)
	panel.position = RELAY
	F.solid(self,RELAY+Vector3.UP*0.678,Vector3(0.81,1.356,0.52))
	F.bevel(panel,Vector3.UP*0.04,Vector3(0.75,0.08,0.49),finish.aluminium)
	F.bevel(panel,Vector3.UP*0.56,Vector3(0.51,1.02,0.384),finish.powder,0.019)
	for x in [-0.318,0.318]:
		for z in [-0.17,0.17]:
			F.pillar(panel,Vector3(x,0.09,z),0.023,0.023,0.02,finish.aluminium,6)
	F.bevel(panel,Vector3(0,0.38,0.194),Vector3(0.387,0.537,0.025),rubber)
	F.bevel(panel,Vector3(0,0.38,0.205),Vector3(0.37,0.522,0.012),finish.powder)
	for x in [-0.154,0.154]:
		for y in [0.149,0.608]:
			var screw := F.pillar(panel,Vector3(x,y,0.212),0.011,0.011,0.009,finish.aluminium,8)
			screw.rotation.x = PI*0.5
	for i in 7:
		F.box(panel,Vector3(0,0.196+i*0.023,-0.194),Vector3(0.312,0.009,0.008),rubber)
	F.bevel(panel,Vector3(0,0.837,0.208),Vector3(0.18,0.21,0.054),rubber)
	F.box(panel,Vector3(0,0.874,0.237),Vector3(0.116,0.013,0.008),finish.aluminium)
	F.box(panel,Vector3(0,0.789,0.238),Vector3(0.032,0.005,0.007),mint)
	var head := Node3D.new()
	panel.add_child(head)
	head.position.y = 1.223
	head.rotation.x = -0.33
	F.bevel(head,Vector3.ZERO,Vector3(0.78,0.47,0.29),finish.powder,0.024)
	F.bevel(head,Vector3(0,0,0.15),Vector3(0.704,0.362,0.02),finish.aluminium)
	F.box(head,Vector3(0,0,0.168),Vector3(0.674,0.336,0.022),rubber)
	var screen := QuadMesh.new()
	screen.size = Vector2(0.592,0.245)
	F.place(head,screen,Vector3(0,0,0.181),F.shaded(SCREEN))
	F.box(head,Vector3(0,0,0.186),Vector3(0.61,0.26,0.003),glass)
	F.bevel(head,Vector3(0,0.234,0.097),Vector3(0.806,0.031,0.398),finish.powder)
	for side in [-1,1]:
		F.bevel(head,Vector3(side*0.388,0.04,0.207),Vector3(0.027,0.39,0.153),finish.powder)
