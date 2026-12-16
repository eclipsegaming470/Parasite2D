# Bake 2D joint motion only. The original RGBA art is bound in main.gd.
# godot --headless --script sprite_source/puppets.gd
extends SceneTree

# Joint space is 280x280. Each leg has hip, knee, toe and cycle offset.
const LEGS={
 0:[[83,99,71,172,36,251,0],[107,107,161,184,144,229,.5],[107,70,63,122,144,166,.52],[169,97,209,150,247,191,.05]],
 1:[[73,108,49,175,34,215,0],[107,110,129,157,113,208,.5],[83,100,78,153,145,239,.48],[175,89,224,142,232,209,.03]],
 2:[[96,111,48,106,14,195,0],[110,113,89,116,40,209,.5],[131,128,170,159,218,213,.05]],
 3:[[67,133,42,164,32,215,0],[91,144,82,174,98,205,.5],[122,139,124,181,166,233,.48],[172,142,186,187,218,215,.04]],
 4:[[83,146,57,191,47,225,0],[124,144,118,203,171,246,.5],[200,153,244,184,229,215,0]],
 6:[[118,136,82,178,49,225,0],[139,134,132,188,158,244,.5],[174,134,205,160,187,193,.1]],
 7:[[99,148,65,183,26,233,0],[141,141,148,194,170,252,.5],[159,150,211,165,241,216,.06],[123,148,105,186,111,214,.52]],
 8:[[91,143,55,173,48,195,0],[145,153,143,185,183,232,.5],[200,151,220,185,239,196,.03]],
 10:[[74,145,34,171,24,216,0],[107,151,83,177,75,223,.5],[160,164,166,204,191,246,.04],[210,170,244,188,255,223,.48]],
 11:[[73,113,30,131,16,191,0],[98,120,69,165,49,216,.5],[167,140,206,169,227,211,.05]],
 13:[[110,121,74,170,56,218,0],[127,134,111,179,133,216,.5],[168,126,168,183,203,249,.53],[194,123,229,171,219,203,.04]],
 14:[[67,149,48,202,48,233,0],[118,151,92,192,94,227,.5],[134,138,136,192,155,244,.51],[190,142,211,193,232,224,.01]],
 15:[[68,119,48,157,29,211,0],[91,123,80,154,103,196,.5],[158,125,158,165,210,247,.48],[177,129,165,179,153,224,.02]],
 19:[[78,166,55,190,43,211,0],[145,158,142,202,179,247,.52],[206,168,211,206,242,219,.04]]
}
# Pivot, tip, phase and angular excursion. Secondary motion for claws, jaws, tails and sails.
const HINGES={
 2:[[165,105,260,120,0,.29],[124,114,184,158,.5,.18]],
 3:[[155,120,246,177,0,.11]],
 4:[[134,100,38,66,.12,.16]],
 5:[[112,123,71,68,.2,.38],[143,142,224,91,.5,.38],[114,136,28,112,0,.3]],
 6:[[132,102,65,31,0,.21]],
 7:[[177,117,244,68,.06,.24],[229,74,255,142,.5,.14]],
 8:[[77,123,21,80,.06,.25],[24,87,49,41,.2,.35]],
 9:[[154,152,223,58,0,.17],[169,152,244,138,.5,.23],[103,163,35,223,.24,.22]],
 10:[[192,152,218,58,0,.18]],
 11:[[116,136,197,137,0,.22],[121,150,191,177,.5,.2],[161,103,240,65,.54,.29]],
 13:[[101,92,29,52,.1,.29]],
 14:[[172,115,157,179,0,.17],[219,119,269,142,.55,.15]],
 15:[[68,103,24,68,.1,.26]],
 16:[[174,180,211,125,0,.28],[208,181,255,117,.54,.24]],
 17:[[95,163,44,72,.28,.26],[150,119,234,98,0,.17],[207,102,239,136,.47,.35]],
 19:[[103,118,23,142,.23,.26]]
}
const SKULL=[[197,91],[181,70],[147,116],[196,156],[202,115],[207,165],[183,110],[179,77],[222,142],[169,105],[198,166],[146,98],[174,60],[212,92],[187,104],[228,140],[210,165],[205,78],[207,85],[212,146]]
var pins=[]
var offsets=[]
var phase:float
var walking:bool
var strike:float
var bob:float
var pitch:float

func pin(p,delta):
 pins.append(p)
 offsets.append(delta)
func leg(data,scale):
 var hip=Vector2(data[0],data[1])
 var knee=Vector2(data[2],data[3])
 var foot=Vector2(data[4],data[5])
 # Art faces right: the planted foot travels from the front towards the rear.
 # The recovery arc lifts the toe before swinging it back to the front.
 var u=fposmod(phase/TAU+data[6],1.)
 var stance=.34
 var recovery=clampf((u-stance)/(1.-stance),0.,1.)
 var reach=1.-2.*u/stance if u<stance else -cos(recovery*PI)
 var delta=Vector2(reach*28.,-sin(recovery*PI)*24.)*scale if walking else Vector2.ZERO
 delta.x+=strike*9.*scale if foot.x>120 else 0.
 # Bend the knee towards its original side of the hip-to-toe line.
 var axis=foot+delta-hip
 var span=axis.length()
 var thigh=knee.distance_to(hip)
 var shin=knee.distance_to(foot)
 var along=(span*span+thigh*thigh-shin*shin)/(2.*span)
 var normal=axis.normalized().orthogonal()
 var height=sqrt(maxf(0.,thigh*thigh-along*along))
 var joint=hip+axis.normalized()*along+normal*height*signf(normal.dot(knee-hip))
 pin(hip,Vector2(0,bob))
 pin(knee,(joint-knee).limit_length(19)*.78+Vector2(0,bob*.4))
 pin(foot,delta)
 pin(foot+Vector2(6,10),delta)
func frond(root,tip,lag,size):
 pin(root,Vector2(0,bob))
 for j in range(1,5):
  var u=j*.25
  var a=phase+lag*TAU-u*2.8
  var pos=root.lerp(tip,u)
  var shift=Vector2(sin(a)*size,cos(a)*size*.56)*u
  shift.x+=strike*u*13.
  pin(pos,shift+Vector2(0,bob*(1.-u)))
func pose(id,f):
 pins.clear()
 offsets.clear()
 walking=f<24
 phase=TAU*(float(f)/24. if walking else float(f-24)/24.)
 strike=[-.22,-.5,-.8,-1.,.68,1.,.52,.18][f-48] if f>=48 else 0.
 bob=cos(phase*2)*5. if walking else sin(phase)*2.9
 if f>=48:bob=-strike*7.
 pitch=.045*sin(phase)+strike*.11
 if id==20:
  # The shell faces left. Four tentacles follow with independent phase delays.
  for p in [Vector2(123,78),Vector2(74,105),Vector2(155,94),Vector2(104,126),Vector2(124,48)]:
   pin(p,Vector2(-strike*16,bob)+(p-Vector2(119,103)).rotated(-pitch)-(p-Vector2(119,103)))
  frond(Vector2(67,114),Vector2(22,198),0,22 if walking else 11)
  frond(Vector2(111,131),Vector2(95,208),.48,27 if walking else 13)
  frond(Vector2(101,174),Vector2(130,213),.53,21 if walking else 9)
  frond(Vector2(147,119),Vector2(246,169),.22,26 if walking else 15)
  return
 var skull=Vector2(SKULL[id][0],SKULL[id][1])
 var chest=Vector2(122,119)
 pin(chest,Vector2(0,bob))
 if id not in [5,12,17,18]:
  pin(Vector2(85,101),Vector2(-strike*5,bob*1.15))
 for p in [skull,skull+Vector2(24,9),skull-Vector2(9,26)]:
  pin(p,Vector2(16.*strike,bob)+(p-chest).rotated(pitch)-(p-chest))
 for data in LEGS.get(id,[]):leg(data,.72 if id in [1,3,4,14,19] else 1.)
 for bone in HINGES.get(id,[]):
  var root=Vector2(bone[0],bone[1])
  var tip=Vector2(bone[2],bone[3])
  var angle=(sin(phase+bone[4]*TAU)*(1. if walking else .5)+strike)*bone[5]
  var swing=(tip-root).rotated(angle)-(tip-root)
  pin(root,Vector2(0,bob))
  pin(tip,swing+Vector2(0,bob))
 if id in [12,18]:
  for j in 6:
   frond(Vector2(65+30*j,99),Vector2(27+40*j,214+24*sin(j*2.)),.2*j,19 if walking else 10)
  for s in [-1,1]:
   pin(Vector2(146+91*s,79),Vector2(s*12*cos(phase),bob))
 if id==16 or id==17:
  for j in 7:
   pin(Vector2(36+j*32,210),Vector2(6*sin(phase-j*.9),5*cos(phase-j*.9)))
# Back contact in the source illustrations, in the same 280px space as the bones.
const BACK=[
 Vector2(119,56),Vector2(116,44),Vector2(117,99),Vector2(115,73),Vector2.ZERO,
 Vector2(132,123),Vector2(130,92),Vector2(117,124),Vector2(123,117),Vector2.ZERO,
 Vector2(119,92),Vector2(106,95),Vector2(164,50),Vector2(136,108),Vector2.ZERO,
 Vector2(108,91),Vector2(108,52),Vector2(146,77),Vector2(137,52),Vector2.ZERO,Vector2.ZERO]
const N=22
func bake(id):
 var coords=PackedVector2Array()
 var indices=PackedInt32Array()
 for y in N+1:
  for x in N+1:
   coords.append(Vector2(x,y)/N)
   var i=y*(N+1)+x
   if x<N and y<N:indices.append_array(PackedInt32Array([i,i+1,i+N+1,i+1,i+N+2,i+N+1]))
 var frames=[]
 var seats=PackedVector2Array()
 var weights=PackedFloat32Array()
 for f in 56:
  pose(id,f)
  var points=PackedVector2Array()
  for j in coords.size():
   var p=coords[j]*280.
   var shift=Vector2.ZERO
   var total=0.
   for k in pins.size():
    if f==0:
     var w=1./(p.distance_squared_to(pins[k])+215.)
     weights.append(w*w)
    var weight=weights[j*pins.size()+k]
    shift+=offsets[k]*weight
    total+=weight
   points.append(shift/total)
  # Bound the gradient to keep adjacent skin triangles from turning inside out.
  for it in 4:
   for j in points.size():
    for step in [1,N+1]:
     if j+step>=points.size() or (step==1 and j%(N+1)==N):continue
     var diff=points[j+step]-points[j]
     var excess=(diff-diff.limit_length(6.5))*.5
     points[j]+=excess
     points[j+step]-=excess
  for j in points.size():points[j]=coords[j]-Vector2(.5,.5)+points[j]/280.
  for j in range(0,indices.size(),3):
   var a=points[indices[j]]
   var b=points[indices[j+1]]
   var c=points[indices[j+2]]
   assert((b-a).cross(c-a)>0., "Inverted joint on %d pose %d"%[id,f])
  # Track the deforming back at a fixed UV, using the triangle barycentric weights.
  var at=BACK[id]*N/280.
  var cell=int(at.y)*(N+1)+int(at.x)
  var frac=at-at.floor()
  if frac.x+frac.y<=1.:
   seats.append(points[cell]*(1.-frac.x-frac.y)+points[cell+1]*frac.x+points[cell+N+1]*frac.y)
  else:
   seats.append(points[cell+N+2]*(frac.x+frac.y-1.)+points[cell+N+1]*(1.-frac.x)+points[cell+1]*(1.-frac.y))
  var data=[]
  data.resize(Mesh.ARRAY_MAX)
  data[Mesh.ARRAY_VERTEX]=points
  data[Mesh.ARRAY_TEX_UV]=coords
  data[Mesh.ARRAY_INDEX]=indices
  var mesh=ArrayMesh.new()
  mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
  frames.append(mesh)
 var poses=Resource.new()
 poses.set_meta("frames",frames)
 poses.set_meta("seats",seats)
 var err=ResourceSaver.save(poses,"res://art/motion/unit%d.res"%id,ResourceSaver.FLAG_COMPRESS)
 assert(err==OK)
func _initialize():
 for id in 21:bake(id)
 print("Baked 21 x 56 two-dimensional poses")
 quit()