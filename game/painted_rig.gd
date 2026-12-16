extends RefCounted
# Paint registration is in a 500-unit square. The bind pose compensates for
# aspect ratio before creating rest transforms. Each foot owns a separate
# strip below the hem so a step can overlap the next hoof without shearing it.
const Ground = preload("res://ground.gd")
const LIMBS=["hind","hind_back","fore","fore_back"]
const CHAINS=["tail","tip","neck","ear","fringe","arm","bow","scarf"]
# Registration lines follow the ink boundary between the distant hooves,
# the cuff ribbing and the heel. Marks are [height, hock, belly, sleeves].
const GUIDES={
	"rain_tears_hooded":[[365,215,270,335],[386,207,265,337],[404,205,264,337],[414,205,261,335],[425,205,266,335],[435,205,269,336],[448,207,272,340],[461,209,273,343],[478,210,272,350]],
	"boundary_cold_shiver":[[365,215,269,331],[390,205,263,332],[410,203,260,331],[425,203,264,331],[440,204,267,334],[455,205,271,337],[470,206,270,342],[482,206,271,348]],
	"calm_smile":[[358,220,280,345],[383,207,273,345],[410,204,270,345],[425,204,271,348],[440,205,277,349],[456,205,281,354],[478,209,282,365]],
	"wistful_ear_droop":[[362,220,285,352],[380,210,277,352],[411,205,276,354],[430,206,280,356],[444,207,284,358],[460,209,289,363],[480,215,291,370]],
	"serene_acceptance":[[355,210,277,348],[388,200,267,345],[405,198,267,345],[435,197,274,346],[449,197,279,350],[461,197,278,350],[480,197,279,355]],
	"folio":[[400,206,275,341],[434,201,274,342],[455,203,274,345],[475,206,276,351]],
	"honeycomb":[[409,173,245,330],[434,168,245,331],[455,174,249,334],[475,180,254,343]],
	"stitch":[[410,140,232,329],[430,137,235,329],[465,146,243,339],[481,148,244,348]],
	"umber":[[420,171,240,326],[434,171,243,324],[460,179,253,335],[480,184,257,346]],
	"iris":[[418,203,252,307],[454,201,254,308],[475,208,255,317]]}
var guides=[]
var actor
var mesh:Polygon2D
var rig:Skeleton2D
var bone={}
var bind={}
var rest={}
var weights={}
var map
var unit
var origin
var pts=PackedVector2Array()
var uv=PackedVector2Array()
var polys=[]
var paint
var foot=[]
var playing=false
func pt(x,y):
	return (Vector2(x,y)-origin)*unit
func joint(k,x,y,parent=""):
	var b=Bone2D.new()
	b.name=k
	b.set_autocalculate_length_and_angle(false)
	b.length=25
	var anchor=pt(x,y)
	var offset=anchor if !parent else anchor-bind[parent]
	b.position=offset
	b.rest=b.transform
	bone[k]=b
	bind[k]=anchor
	rest[k]=offset
	weights[k]=PackedFloat32Array()
	if parent: bone[parent].add_child(b)
	else: rig.add_child(b)
func setup(host,profile,id):
	actor=host
	map=profile
	guides=GUIDES.get(id,[])
	paint=load("res://art/cast/"+id+".png")
	playing=id=="lyre_eyes_closed"
	var h=map.get("height",298.)
	unit=Vector2(h*float(paint.get_width())/paint.get_height(),h)/500.
	origin=Vector2(map.get("pivot",266.),490.)
	rig=Skeleton2D.new()
	rig.name="Articulation"
	host.add_child(rig)
	joint("chest",265,320)
	joint("neck",map.head[0],map.head[1],"chest")
	joint("ear",map.ear[0],map.ear[1],"neck")
	joint("fringe",map.head[0]+20,map.head[1]-110,"neck")
	joint("tail",map.tail[0],map.tail[1],"chest")
	joint("tip",map.tail[0]-88,map.tail[1]+88,"tail")
	joint("arm",245,237,"chest")
	joint("bow",347,289,"chest")
	joint("scarf",329,259,"chest")
	for i in 4:
		var k=LIMBS[i]
		var a=map.feet[i]
		joint(k,a,321)
		joint(k+"Toe",a,410,k)
		foot.append(pt(a,485 if i%2==0 else 472))
	mesh=Polygon2D.new()
	mesh.name="Watercolour"
	host.add_child(mesh)
	mesh.skeleton=mesh.get_path_to(rig)
	mesh.texture=paint
	mesh.texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	mesh.material=host.lighting
	make_grid()
	mesh.polygon=pts
	mesh.uv=uv
	mesh.polygons=polys
	for k in bone:
		mesh.add_bone(rig.get_path_to(bone[k]),weights[k])
	Ground.cast(host,mesh)
func vertex(x,y,strip):
	pts.append(pt(x,y))
	uv.append(Vector2(x*paint.get_width(),y*paint.get_height())*.002)
	var w={"chest":1.}
	var start=map.split

	var roots=map.tail
	var a=1.-smoothstep(roots[0]-98.,roots[0]+4.,x+.19*(y-roots[1]))
	if playing:
		if y>323. and x<235.:
			var blend=smoothstep(354.,433.,y)*(1.-smoothstep(180.,255.,x))
			w={"tip":blend,"chest":1.-blend}
		elif x>190 and y>170:
			var pull=1.-smoothstep(.42,1.,Vector2((x-335.)/82.,(y-304.)/42.).length())
			var harp=smoothstep(295.,398.,x)*(1.-smoothstep(290.,391.,y))
			w={"arm":pull,"bow":harp*(1.-pull),"chest":(1.-harp)*(1.-pull)}
	if !playing and a>.001 and y>110.:
		var swing=smoothstep(roots[1]+40.,roots[1]+185.,y)
		w={"tail":a*(1.-swing),"tip":a*swing,"chest":1.-a}
	var head=(1.-smoothstep(map.head[1]-26.,map.head[1]+42.,y))*smoothstep(110.,216.,x)
	if map.get("umbrella",false):
		head*=smoothstep(114.,170.,y)
	if head>.001:
		var ear=(1.-smoothstep(20.,84.,Vector2((x-map.ear[0]),(y-map.ear[1]+44.)*.82).length()))*head
		var fringe=smoothstep(365.,488.,x)*(1.-smoothstep(74.,115.,y))*head
		w={"neck":maxf(0.,head-ear-fringe),"ear":ear,"fringe":fringe,"chest":1.-head}
	if !playing and strip>=0:
		var k=LIMBS[strip]
		var reach=smoothstep(start,minf(485.,start+93.),y)
		var toe=smoothstep(maxf(start,381.),469.,y)
		a*=1.-smoothstep(107.,153.,x)*smoothstep(start,start+80.,y)
		var take=(1.-a)*reach
		var swing=smoothstep(roots[1]+40.,roots[1]+185.,y)
		w={k:take*(1.-toe),k+"Toe":take*toe,"chest":(1.-a)*(1.-reach),"tail":a*(1.-swing),"tip":a*swing}
	for k in weights:
		weights[k].append(w.get(k,0.))
func guides_at(y,edges):
	var a=guides[0]
	for b in guides:
		if b[0]>=y:
			var f=clampf((y-a[0])/maxf(1.,b[0]-a[0]),0.,1.)
			return [0.,lerpf(a[1],b[1],f),lerpf(a[2],b[2],f),lerpf(a[3],b[3],f),500.]
		a=b
	return [0.,a[1],a[2],a[3],500.]
func make_grid():
	# Each quad's diagonals interpolate the bone weights on the GPU. The
	# separate lower strips have coincident vertices at the joint line.
	var split=500. if playing else float(map.split)
	var edges=[0.,float(map.seam[0]),float(map.seam[1]),float(map.seam[2]),500.]
	for j in [3,1,0,2]:
		var x0=edges[j]
		var x1=edges[j+1]
		var width=ceili((x1-x0)/13.)
		var rows=ceili(split/13.)
		var bottom=ceili((500.-split)/4.)
		
		for iy in rows+bottom+1:
			var y=split*iy/rows if iy<=rows else split+(500.-split)*(iy-rows)/bottom
			var knots=guides_at(y,edges) if y>split and !guides.is_empty() else []
			for ix in width+1:
				var x=lerpf(x0,x1,float(ix)/width)
				if !knots.is_empty():
					x=lerpf(knots[j],knots[j+1],float(ix)/width)
				elif y>split:
					var f=(y-split)/(500.-split)
					var end_line=[0.,map.ends[0],map.ends[1],map.ends[2],500.]
					x=lerpf(x,lerpf(end_line[j],end_line[j+1],float(ix)/width),f)
				vertex(x,y,j if y>split else -1)
				if ix>0 and iy>0:
					var n=pts.size()-1
					polys.append(PackedInt32Array([n-width-2,n-width-1,n,n-1]))
func activate(showing):
	mesh.visible=showing
	rig.visible=showing

