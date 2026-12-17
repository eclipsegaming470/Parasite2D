extends RefCounted
# Flipbooks share a constant anchor. Times here affect drawing only.
const LASH=preload("res://art/lash.png")
const SPLASH=preload("res://art/corrosion.png")
const SALVO=preload("res://art/salvo.png")
const FRACTURE=preload("res://art/fracture.png")
enum { SPINE, ACID, MISSILE, DART }
const COLORS=[Color("ff3654"),Color("c7ff14"),Color("ff3963"),Color("ffad14")]
const FLIGHT=.16
const SWEEP=.52
const BURST=.48
const HIT=.2

static func frame(g,atlas,cols,rows,index,p,width,tint=Color.WHITE):
 var size=atlas.get_size()/Vector2(cols,rows)
 var cell=Vector2(index%cols,int(index/cols))
 var display=Vector2(width,width*size.y/size.x)
 g.draw_texture_rect_region(atlas,Rect2(p-display*.5,display),Rect2(cell*size,size).grow(-.5),tint)

static func lash(g,p,u,width):
 frame(g,LASH,4,4,clampi(int(u*16.),0,15),p,width)

static func splash(g,p,u,width):
 if u<0 or u>=1:return
 var fade=1.-smoothstep(.60,1.,u)
 g.light(p,width*.5,Color(COLORS[ACID],.34*fade))
 frame(g,SPLASH,4,4,int(u*16.),p-Vector2(0.,width*.14),width,Color(1.,1.,1.,fade))

static func projectile(g,kind,p,angle,width,phase,tint=Color.WHITE):
 g.draw_set_transform(p,angle)
 frame(g,SALVO,8,4,kind*8+int(phase*48.)%8,Vector2.ZERO,width,tint)
 g.draw_set_transform(Vector2.ZERO)

# Curved trajectories separate spines that are aiming at the same enemy.
static func shot(g,kind,a,b,u,bend,width,tint=Color.WHITE):
 if u<0 or u>=1:return
 var d=b-a
 var side=d.orthogonal().normalized()
 var offset=side*bend
 var nose=a+d*u+offset*(4.*u*(1.-u))
 var aim=(d+offset*(4.-8.*u)).normalized()
 if aim==Vector2.ZERO:aim=Vector2.RIGHT
 var w=width*(.65+.35*smoothstep(0.,.25,u))
 var center=nose-aim*w*.36
 g.light(center,w*.57,Color(COLORS[kind],.44*tint.a))
 projectile(g,kind,center,aim.angle(),w,u*FLIGHT,tint)

static func combat(g,f,base):
 var age=f.d-f.left
 var end=g.screen(f.p+f.v)
 var kind=int(f.s)
 var a=base-Vector2(0,41)
 var b=end-Vector2(0,34)
 var width=81. if kind==ACID else (69. if kind==SPINE else 58.)
 var travel=clampf(.088+a.distance_to(b)*.00024,.10,FLIGHT)
 var u=age/travel
 if u<1.:
  shot(g,kind,a,b,.22+.78*u,f.bend,width,f.c)
 elif kind==ACID:
  splash(g,end,(age-travel)/BURST,193.)
 elif age<travel+HIT:
  var v=(age-travel)/HIT
  frame(g,FRACTURE,4,2,mini(int(v*8.),7),b,83. if kind==SPINE else 58.,Color(1.,1.,1.,1.-v))

# Play the actual attack briefly between static card illustrations.
static func preview(g,id,p,seconds):
 if id not in [0,1,2,3,14]:return
 var t=fposmod(seconds,3.6)-1.55
 if t<0. or t>=1.48:return
 var alpha=smoothstep(0.,.16,t)*(1.-smoothstep(1.25,1.48,t))
 g.draw_rect(Rect2(p-Vector2(167,107),Vector2(334,214)),Color(.008,.004,.032,alpha))
 var hero=p if id==2 else p-Vector2(104,0)
 if id==2:lash(g,p,clampf((t-.12)/1.18,0.,1.),313.)
 var pose=48+clampi(int(t*9.),0,7) if t<.87 else 27
 g.sprite(20,pose,hero,102 if id==2 else 86,false,Color(1.,1.,1.,alpha))
 if id==2:return
 var origin=hero+Vector2(44,0)
 var target=p+Vector2(83,0)
 if id==3:
  shot(g,ACID,origin,target,(t-.16)/.40,31.,78.)
  splash(g,target,(t-.56)/.78,154.)
 else:
  var kind=SPINE if id==1 else (MISSILE if id==14 else DART)
  var count=2+g.state.perks[1]+int(g.state.stats[1]/2) if id==1 else (2 if id==14 else 5)
  for j in count:
   var spread=j-(count-1)*.5
   var spacing=12. if id==0 else minf(72.,128./(count-1))
   var dest=target+Vector2(25,spread*spacing)
   var u=(t-.16-j*(.14 if id==0 else .12/count))/(.38 if id==0 else .65)
   shot(g,kind,origin,dest,u,-spread*spacing*.24,82.)
   if u>=1 and u<1.41:
    frame(g,FRACTURE,4,2,mini(int((u-1)*19.),7),dest,72.)
