"""A little brass oil lamp, with a catch made from a lyre string."""
from pathlib import Path
import bpy,math
from mathutils import Vector
from math import sin,cos,pi
root=Path(__file__).resolve().parents[1]
bpy.ops.wm.read_factory_settings(use_empty=True)
s=bpy.context.scene
s.render.engine='CYCLES'
s.cycles.samples=8
s.cycles.use_denoising=True
s.render.film_transparent=True
s.render.resolution_x=384;s.render.resolution_y=1344
s.render.resolution_percentage=100
s.world=bpy.data.worlds.new('Night');s.world.color=(.09,.11,.21)
def metal(name,col,amount=.75):
 m=bpy.data.materials.new(name);m.use_nodes=True
 n=m.node_tree;bs=n.nodes.get('Principled BSDF')
 bs.inputs['Base Color'].default_value=(*col,1)
 bs.inputs['Metallic'].default_value=amount
 bs.inputs['Roughness'].default_value=.38
 noise=n.nodes.new('ShaderNodeTexNoise');noise.inputs['Scale'].default_value=68
 bump=n.nodes.new('ShaderNodeBump');bump.inputs['Strength'].default_value=.28;bump.inputs['Distance'].default_value=.024
 n.links.new(noise.outputs['Fac'],bump.inputs['Height']);n.links.new(bump.outputs['Normal'],bs.inputs['Normal'])
 return m
brass=metal('Patinated gilt',(.55,.24,.052))
iron=metal('Night iron',(.047,.043,.078))
glass=metal('Smoked facets',(.043,.070,.105),.32)
def turn(profile,m=iron,n=48):
 pts=[(r*cos(2*pi*j/n),r*sin(2*pi*j/n),z) for z,r in profile for j in range(n)]
 faces=[(k*n+j,k*n+(j+1)%n,(k+1)*n+(j+1)%n,(k+1)*n+j) for k in range(len(profile)-1) for j in range(n)]
 mesh=bpy.data.meshes.new(m.name);mesh.from_pydata(pts,[],faces);mesh.materials.append(m)
 ob=bpy.data.objects.new(m.name,mesh);s.collection.objects.link(ob)
 for p in mesh.polygons:p.use_smooth=n>12
 return ob
def rod(path,r,m):
 cv=bpy.data.curves.new('wire','CURVE');cv.dimensions='3D';cv.bevel_depth=r;cv.bevel_resolution=3;cv.materials.append(m)
 l=cv.splines.new('POLY');l.points.add(len(path)-1)
 for p,a in zip(l.points,path):p.co=(*a,1)
 o=bpy.data.objects.new('wire',cv);s.collection.objects.link(o)
 return o
turn([(0,0),(0,.245),(.06,.25),(.09,.205),(.14,.19),(.18,.16),(.22,.17),(.31,.125),(.57,.106),(.62,.137),(.7,.138),(.78,.072),(2.44,.056),(2.59,.088),(2.62,.117),(2.66,.116),(2.79,.19),(2.82,.25),(2.86,.25),(2.88,0)])
for z,r in [(.076,.235),(.17,.184),(.25,.159),(.6,.134),(.68,.145),(.74,.111),(2.49,.088),(2.61,.124),(2.8,.234),(2.86,.26),(3.56,.364),(3.6,.396),(3.84,.098)]:
 turn([(z-.018,r-.018),(z,r),(z+.021,r-.018)],brass)
for j in range(12):
 a=2*pi*j/12
 rod([(.102*cos(a),.102*sin(a),.31),(.087*cos(a),.087*sin(a),.55)],.017,brass)
turn([(2.86,.236),(3.56,.343)],glass,8)
for i in range(8):
 a=i*pi/4
 def rad(r,z):return r*cos(a),r*sin(a),z
 rod([rad(.25,2.84),rad(.36,3.58)],.024,iron)
 rod([rad(.26,2.85),rad(.37,3.58)],.009,brass)
 rod([rad(.05,2.46),rad(.21,2.76),rad(.26,2.84)],.016,iron)
 rod([rad(.38,3.6),rad(.19,3.7),rad(.08,3.83)],.012,brass)
 rod([rad(.16+.09*cos(q/10),2.63+.09*sin(q/10)) for q in range(49)],.015,iron)
turn([(3.55,.32),(3.58,.41),(3.62,.40),(3.71,.19),(3.83,.083),(3.88,.06),(3.91,.065),(3.97,0)],iron,8)
turn([(3.88,.03),(3.92,.068),(3.96,.05),(4.08,0)],brass)
catch=rod([(.29*cos(q*.075),.29*sin(q*.075),3.0+q*.00056) for q in range(179)],.009,brass)
def aim(o,point):o.rotation_euler=(Vector(point)-o.location).to_track_quat('-Z','Y').to_euler()
for at,col,power in [((-3,-4,6),(1,.69,.36),810),((2,1,3),(.46,.67,1),650),((1,-2,1),(.73,.49,.4),120)]:
 bpy.ops.object.light_add(type='AREA',location=at)
 l=bpy.context.object;aim(l,(0,0,2));l.data.energy=power;l.data.color=col;l.data.shape='DISK';l.data.size=3
bpy.ops.object.camera_add(location=(2.5,-10,2.9));s.camera=bpy.context.object
aim(s.camera,(0,0,2.03));s.camera.data.type='ORTHO';s.camera.data.ortho_scale=4.25
node=glass.node_tree.nodes.get('Principled BSDF')
node.inputs['Emission Color'].default_value=(1,.46,.045,1)
for j in [0,1]:
 catch.hide_render=not j
 node.inputs['Emission Strength'].default_value=j*5.
 s.render.filepath=str(root/'game/art'/('lamp%d.png'%j))
 bpy.ops.render.render(write_still=True)
bpy.ops.wm.save_as_mainfile(filepath=str(root/'source/Bridge lamp.blend'))

