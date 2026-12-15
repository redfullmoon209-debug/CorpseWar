extends RefCounted
## Solid profiles in metres. +Z runs from the grip towards the working end.
const STEEL = Color("#bac6cc")
const IRON = Color("#45515d")
const DARK = Color("#242930")
const WRAP = Color("#413b39")
const COLORS = [Color("#cad4d9"),Color("#b92b39"),Color("#945bda"),Color("#72ba59"),Color("#e2ad43")]
static var catalog: Dictionary = {}
var surface := SurfaceTool.new()

func facet(a:Vector3,b:Vector3,c:Vector3,color:Color):
	var normal := (b-a).cross(c-a).normalized()
	for p in [a,c,b]:
		surface.set_color(color)
		surface.set_normal(normal)
		surface.add_vertex(p)

func profile(center:Vector2, sections:Array, sides:int, color:Color, phase:float=0.0):
	var rings:Array=[]
	for s:Vector3 in sections:
		var ring:=PackedVector3Array()
		for j in sides:
			var a:=phase+TAU*j/sides
			ring.append(Vector3(center.x+cos(a)*s.x,center.y+sin(a)*s.y,s.z))
		rings.append(ring)
	for i in range(rings.size()-1):
		for j in sides:
			var k:=(j+1)%sides
			var shade:=color.lightened(.07) if j==1 else color
			facet(rings[i][j],rings[i][k],rings[i+1][k],shade)
			facet(rings[i][j],rings[i+1][k],rings[i+1][j],shade)
	for j in range(1,sides-1):
		facet(rings[0][0],rings[0][j+1],rings[0][j],color)
		facet(rings[-1][0],rings[-1][j],rings[-1][j+1],color)

func band(x:float,y:float,z:float,w:float,h:float,length:float,color:Color,n:int=8):
	var edge:=minf(.015,length*.18)
	profile(Vector2(x,y),[Vector3(w*.83,h*.83,z),Vector3(w,h,z+edge),Vector3(w,h,z+length-edge),Vector3(w*.83,h*.83,z+length)],n,color,PI/n)

func construct(job:int, path:int, tier:int)->ArrayMesh:
	var tone:Color=COLORS[job]
	surface.begin(Mesh.PRIMITIVE_TRIANGLES)
	if job<=1 or (job==4 and path==0):
		band(0,0,-.22,.044,.042,.55,WRAP)
		for j in range(8):
			band(0,0,-.19+j*.053,.049,.046,.016,IRON)
		band(0,0,-.255,.066,.065,.067,tone)
	if job<=1:
		var broad:=path==0 and job==1
		var w:=.15 if broad else .077
		var tip:=1.26 if broad else .88
		band(0,0,.22,w*1.72,.052,.075,IRON)
		profile(Vector2.ZERO,[Vector3(w*.64,.036,.26),Vector3(w,.043,.39),Vector3(w*.83,.039,tip*.79),Vector3(.002,.002,tip)],4,STEEL)
		for side in [-1,1]:
			profile(Vector2(side*w*.32,0),[Vector3(.009,.033,.32),Vector3(.012,.036,.47),Vector3(.002,.02,tip*.72)],4,tone)
	elif job==2:
		var sniper:=path==1
		band(0,.08,-.25,.089,.095,.72,IRON)
		band(0,-.005,-.37,.075,.12,.23,DARK)
		band(0,-.036,-.02,.058,.115,.095,WRAP)
		band(0,.08,.43,.038 if sniper else .116,.038 if sniper else .116,.59 if sniper else .32,STEEL)
		band(0,.08,.89 if sniper else .58,.061 if sniper else .14,.061 if sniper else .14,.15,DARK)
		band(0,.08,.99 if sniper else .67,.065 if sniper else .144,.065 if sniper else .144,.024,tone)
		if sniper:
			band(0,.173,.04,.025,.07,.18,IRON)
			band(0,.24,-.04,.052,.053,.31,DARK)
			band(0,.24,.22,.059,.06,.02,tone)
		else:
			band(0,-.045,.17,.144,.146,.21,DARK)
			for j in range(6):
				var a:=TAU*j/6
				band(.126*cos(a),-.045+.126*sin(a),.18,.024,.024,.19,tone)
	elif job==3:
		var crown:=.78 if path==0 else .70
		band(0,0,-.68,.034,.034,1.43,IRON)
		band(0,0,-.72,.056,.056,.09,tone)
		band(0,0,-.14,.047,.047,.32,WRAP)
		band(0,0,.54,.067,.067,.17,STEEL)
		var petals:=4 if path==0 else 3
		for j in petals:
			var angle:=TAU*j/petals
			var radial:=Vector2(cos(angle),sin(angle))
			var prior:=PackedVector3Array()
			var tangent:=Vector3(-radial.y,radial.x,0)
			var outward:=Vector3(radial.x,radial.y,0)
			for k in range(9):
				var t:=float(k)/8.0
				var r:=.046+sin(t*PI*.83)*(.16 if path==0 else .08)
				var center:=outward*r+Vector3(0,0,crown-.15+t*(.37 if path==0 else .49))
				var width:=lerpf(.039,.004,t)
				var ring:=PackedVector3Array([center+tangent*width,center+outward*width*.65,center-tangent*width,center-outward*width*.65])
				if not prior.is_empty():
					for face in range(4):
						var n:=(face+1)%4
						var enamel:=tone if face==2 else STEEL
						facet(prior[face],ring[face],ring[n],enamel)
						facet(prior[face],ring[n],prior[n],enamel)
				prior=ring
		profile(Vector2.ZERO,[Vector3(.008,.008,crown-.04),Vector3(.071,.071,crown+.09),Vector3(.008,.008,crown+.29)],6,tone.lightened(.23))
	elif path==0:
		band(0,0,.28,.053,.053,.53,IRON)
		band(0,0,.66,.13,.123,.28,tone)
		for side in [-1,1]:
			band(side*.145,0,.656,.136,.16,.30,DARK)
			band(side*.226,0,.69,.082,.17,.24,STEEL)
			band(side*.241,0,.74,.083,.174,.045,tone)
	else:
		band(0,0,-.23,.114,.091,.27,DARK)
		band(0,.015,-.16,.122,.102,.09,tone)
		band(0,.025,-.042,.143,.116,.21,IRON)
		for j in range(4):
			band((j-1.5)*.059,.075,.10,.034,.049,.085,STEEL)
		band(0,.137,.012,.074,.013,.092,tone)
	# Each mark adds a pair of raised ribs. The upper tiers also carry a forked crest.
	var trim_z:float=[.3,.26,.14,.31,.30 if path==0 else -.18][job]
	var trim_width:float=[.07,.082,.094,.046,.061 if path==0 else .115][job]
	for k in range(tier-1):
		var z:=trim_z+k*(.036 if job!=4 or path==0 else .019)
		band(0,.082 if job==2 else 0.0,z,trim_width,trim_width,.015,tone if k%2==0 else STEEL)
	if tier>=4:
		for side in [-1,1]:
			var z:float=[.22,.22,.04,.59,.61 if path==0 else -.09][job]
			var x:float=side*(.11 if job!=3 else .063)
			band(x,.066 if job==2 else 0.0,z,.032,.043,.07+.024*tier,IRON)
			band(x,.066 if job==2 else 0.0,z+.055,.035,.045,.034,tone)
	surface.index()
	var result:=surface.commit()
	var material:=StandardMaterial3D.new()
	material.vertex_color_use_as_albedo=true
	material.metallic=.55
	material.roughness=.36
	result.surface_set_material(0,material)
	return result

static func instance(job:int,path:int,tier:int=1)->MeshInstance3D:
	var key:=Vector3i(job,path,clampi(tier,1,10))
	if not catalog.has(key):
		catalog[key]=new().construct(job,path,key.z)
	var node:=MeshInstance3D.new()
	node.mesh=catalog[key]
	return node
