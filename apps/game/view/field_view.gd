extends RefCounted
# Dibujado de el campo (mundo, criaturas, ataques, hechizos y caídas). Dibuja sobre el lienzo (main.gd, cv) y solo lee el estado: sin reglas de juego.
# Las primitivas (txt, panel, btn...) y los botones siguen en main.gd; aquí se llaman como cv.<nombre>.

const Palette=preload("res://core/palette.gd")
const LIME=Palette.LIME
const PINK=Palette.PINK
const CYAN=Palette.CYAN
const GOLD=Palette.GOLD
const WHITE=Palette.WHITE
const VIOLET=Palette.VIOLET
const SPELL=Palette.SPELL
const INK=Color("0b0921")
const Run=preload("res://run.gd")
const ELEMENT=Run.ELEMENT
const REACTIONS=Run.REACTIONS
const COMBO_WINDOW=Run.COMBO_WINDOW
const PASS_REWARD=Run.PASS_REWARD
const AttackArt=Run.AttackArt
const Mutations=Run.Mutations
const organs=Run.organs
const BASE=Vector2(640,360)

var cv
var state
var game

func _init(canvas):
 cv=canvas
 state=canvas.state
 game=canvas.game

func field_view():
 var layer=[]
 for d in state.decor:
  var r=game.rel(d.p)
  var p=cv.project(r)
  if absf(p.x-640)>790 or p.y< -40 or p.y>990 or r.y>12:continue
  var s=d.s*49./(1.-r.y*.02788)
  var alpha=.36 if r.length()<3.6 or (absf(r.x)<1.8 and r.y>0 and r.y<6) else .92
  cv.oval(p,s*.33,Color(INK,.29))
  cv.pic(d.id,p-Vector2(0,s*.34),s,Color(1.45,1.34,1.64,alpha),d.p.x<0)
 var stars=cv.stars
 for j in 90:
  var a=stars[j]
  var p=cv.screen(Vector2(a.x,a.y)+Vector2(sin(state.t+a.x),cos(state.t*.84+a.x))*.24)
  if not Rect2(0,0,1280,720).has_point(p):continue
  cv.light(p,12,Color(LIME,.25))
  cv.draw_circle(p,a.z*3,Color(WHITE,.65))
 if state.planet!=4:
  landmark(state.shop,"a14_1",109,VIOLET,"ÓRGANOS",state.mass>=30)
  if not state.endless:
   landmark(Vector2.ZERO,"a13_2",158,CYAN,"SEMILLA",game.ready_ship())
   for m in state.marks:
    var id="a9_"+str(m.i+2)
    if state.planet==1 and m.i==2:id="a9_0"
    if state.planet==2:id="a9_16"
    if state.planet!=3:landmark(m.p,id,114 if state.planet==2 else 80,GOLD,"",true)
 for a in state.items:
  var p=cv.screen(a.p)
  if absf(p.x-640)>680 or absf(p.y-360)>395:continue
  if a.has("left") and a.left<game.survival_core.balance.orb_blink and int(state.t*8.)%2==0:continue
  var c=[CYAN,PINK,GOLD][a.i]
  cv.oval(p,10,Color(INK,.5))
  p.y-=13.+4.*sin(state.t*5.+a.p.x)
  cv.light(p,36,Color(c,.72))
  if a.i==1:
   cv.draw_circle(p,11,PINK)
   cv.draw_line(p-Vector2(6,0),p+Vector2(6,0),WHITE,4)
   cv.draw_line(p-Vector2(0,6),p+Vector2(0,6),WHITE,4)
  else:
   var w=6 if a.i==0 else 9
   cv.poly([p.x-w,p.y,p.x,p.y-w*1.6,p.x+w,p.y,p.x,p.y+w*1.6],c)
   cv.draw_line(p-Vector2(1,w),p-Vector2(w*.6,0),WHITE,2.)
 for a in state.hazards:
  var p=cv.screen(a.p)
  if a.kind==1:
   cv.pic("a9_5",p-Vector2(0,129),136,Color(1.6,1.65,2.))
   cv.draw_dashed_line(p-Vector2(0,105),p,CYAN,3)
  elif a.kind==5:
   cv.pic("a15_13",p,a.r*112,Color(1.35,1.35,1.35))
  elif a.kind==3:cv.pic("a15_9",p,135)
  elif a.kind==2:cv.pic("a15_12",p-Vector2(0,180*a.left),49)
  cv.oval(p,a.r*52,Color(PINK,.36))
  cv.oval(p,a.r*52,PINK,4)
  cv.oval(p,a.r*52*(1.-a.left/a.d),WHITE,2)
  cv.txt("!",p.x,p.y,30,WHITE,1)
 draw_zones()
 for e in state.mobs:
  var p=cv.screen(e.p)
  if e.i>=4 or e.thief:indicator(p,PINK if e.i==4 else GOLD)
  if absf(p.x-640)>780 or p.y< -60 or p.y>950:continue
  if e.charge>.42:
   var end=cv.screen(e.p+e.aim*7.6)
   cv.draw_line(p,end,Color(PINK,.46),50,true)
   cv.draw_dashed_line(p,end,WHITE,3,16)
  layer.append({"p":p,"e":e})
 layer.sort_custom(func(a,b):return a.p.y<b.p.y)
 for o in layer:creature(o.p,o.e)
 # Anchor the sweep to the cast location, between the enemies and rider.
 for f in state.fx:
  if f.k=="whip":
   AttackArt.lash(cv,cv.screen(f.p)-Vector2(0,22),1.-f.left/f.d,f.s*116.)
 creature(cv.project(Vector2.ZERO),{})
 mutation_view()
 for f in state.fx:
  var k=f.left/f.d
  var p=cv.screen(f.p)
  var c=Color(f.c,minf(1.,k*2.))
  match f.k:
   "fall":fall_view(f,p,k)
   "bolt":
    var bolt_points=PackedVector2Array([p,p+Vector2(19,-70),p+Vector2(-17,-56),p+Vector2(0,-146)])
    cv.draw_polyline(bolt_points,CYAN,18*k,true)
    cv.draw_polyline(bolt_points,WHITE,8*k,true)
   "burst":
    cv.light(p,113*k*f.s,c)
    cv.oval(p,65*(1.-k)*f.s,c,5*k)
    for j in 12:
     var v=Vector2.RIGHT.rotated(j*2.4)*(1.-k)*f.s*(62+j%5*9)
     cv.draw_line(p+v,p+v*(1.+.46*k),c,6.*k,true)
   "ring":cv.oval(p,49*(1.-k)*f.s,c,9*k)
   "whip":continue
   "salvo":AttackArt.combat(cv,f,p)
   "piercing":
    var a=p-Vector2(0,41)
    var b=cv.screen(f.p+f.v)-Vector2(0,34)
    var lead=a.lerp(b,1.-k)
    var tail=a.lerp(b,maxf(0.,.62-k))
    cv.draw_line(tail,lead,Color(GOLD,k*.42),5.,true)
    if k<.42:AttackArt.projectile(cv,AttackArt.SPINE,lead,(b-a).angle(),57.,1.-k,Color(1.,1.,.72,k*1.7))
   "arc":
    var end=cv.screen(f.p+f.v)
    var pts=PackedVector2Array()
    for j in 10:
     pts.append(p.lerp(end,j/9.)-Vector2(0,35)+Vector2(0,0 if j in [0,9] else sin(j*1.8+state.t*66.)*14.))
    cv.draw_polyline(pts,c,8.*k,true)
    cv.draw_polyline(pts,WHITE,2.*k,true)
   "drain":
    var orb=p.lerp(cv.screen(f.p+f.v),1.-k)-Vector2(0,40+sin(PI*k)*46)
    cv.light(orb,34,PINK)
    cv.draw_circle(orb,5,WHITE)
   "fang":
    for j in [-1,1]:
     var jaw=p-Vector2(0,40+j*34*k)
     for u in [-1,0,1]:
      var x=jaw.x+u*15
      cv.poly([x-7,jaw.y,x+7,jaw.y,x,jaw.y+j*20],c)
   "beam":
    var end=cv.screen(f.p+f.v)-Vector2(0,36)
    cv.draw_line(p-Vector2(0,36),end,Color(c,.36),42*k*f.s,true)
    cv.draw_line(p-Vector2(0,36),end,c,20*k*f.s,true)
    cv.draw_line(p-Vector2(0,36),end,WHITE,5*k*f.s,true)
   "ray":
    var a=p-Vector2(0,41)
    var b=cv.screen(f.p+f.v)-Vector2(0,34)
    cv.draw_line(a,b,Color(c,.34*k),19*k,true)
    cv.draw_line(a,b,c,8*k,true)
    cv.draw_line(a,b,WHITE,2*k,true)
    cv.light(b,44*k,c)
   _:
    p+=f.v*42*(1.-k)
    cv.txt(f.k,p.x+1,p.y-71,21,Color(INK,c.a),1,.12)
    cv.txt(f.k,p.x,p.y-74,21,c,1,.12)
 for b in state.bolts:spell_view(b)
 if state.clocks.hurt>0:cv.draw_rect(Rect2(0,0,1280,720),Color(PINK,state.clocks.hurt*.6))
func mutation_view():
 var center=cv.screen(state.pos)-Vector2(0,46)
 if state.shield:
  cv.light(center,85,Color(CYAN,.26))
  cv.draw_circle(center,64,Color(CYAN,.32),false,2.,true)
  for j in 3:cv.draw_arc(center,64,state.elapsed*2+j*TAU/3.,state.elapsed*2+j*TAU/3.+1.28,22,CYAN,3,true)
 if state.clocks.cloak>0:cv.oval(cv.screen(state.pos),61,Color(LIME,.66),3.)
 if state.clocks.slow>0:
  cv.draw_rect(Rect2(0,0,1280,720),Color(CYAN,.055))
  for j in 12:
   var v=Vector2.RIGHT.rotated(j*TAU/12.)*Vector2(1,.54)
   cv.draw_line(cv.screen(state.pos)+v*95,cv.screen(state.pos)+v*108,CYAN,3.)
 if state.clocks.clone>0:
  var p=cv.screen(game.clone_point())-Vector2(0,40)
  cv.light(p,68,Color(VIOLET,.65))
  cv.sprite(20,int(state.elapsed*23.)%24,p,93,state.look<0,Color(.58,.75,1.45,.8))
 for j in game.swarm_size():
  var p=cv.screen(game.brood_point(j))-Vector2(0,38+9*sin(state.elapsed*9.+j))
  cv.light(p,31,Color(GOLD,.66))
  cv.sprite(20,int(state.elapsed*31.+j)%24,p,36,state.look<0,Color(1.4,1.,.53))
 for a in state.allies:
  var p=cv.screen(a.p)
  cv.oval(p,33,CYAN,2.)
  if a.unit<0:cv.sprite(20,int(state.elapsed*28.)%24,p-Vector2(0,19),49,state.look<0,Color(1.2,.75,1.5))
  else:cv.sprite(state.planet*5+a.unit,int(state.elapsed*24.)%24,p-Vector2(0,32),84,state.look<0,Color(.52,1.45,1.4,.84))
 for m in state.missiles:
  var p=cv.screen(m.p)-Vector2(0,31)
  var tail=cv.screen(m.p-m.dir*.8)-Vector2(0,31)
  cv.light(p,43,Color(PINK,.6))
  AttackArt.projectile(cv,AttackArt.MISSILE,p,(p-tail).angle(),74.,state.elapsed)

func draw_zones():
 for z in state.zones:
  var p=cv.screen(z.p)
  var r=z.radius*49.
  if z.kind=="spore":
   cv.oval(p,r,Color(LIME,.13))
   for j in 11:
    var v=Vector2.RIGHT.rotated(j*2.4+state.elapsed*.86)*Vector2(1,.5)
    var dust=p+v*(r*.09*j)-Vector2(0,fposmod(state.elapsed*22+j*7,51))
    cv.draw_circle(dust,3+j%4,Color(LIME,.55))
  elif z.kind=="vortex":
   cv.oval(p,r,Color(VIOLET,.14))
   cv.oval(p,54,INK)
   cv.draw_set_transform(p,0,Vector2(1,.54))
   for j in 4:
    var a=state.elapsed*4.+j*PI*.5
    var spiral=PackedVector2Array()
    for step in 28:
     spiral.append(Vector2.RIGHT.rotated(a-step*.11)*(27.+(r-27.)*step/28.))
    cv.draw_polyline(spiral,Color(VIOLET,.72),4.,true)
   cv.draw_set_transform(Vector2.ZERO)
  else:cv.oval(p,r,Color(GOLD,.7),3.)

func landmark(loc,id,size,c,label,guide):
 var p=cv.screen(loc)
 if guide:indicator(p,c)
 if absf(p.x-640)>790 or absf(p.y-360)>540:return
 var s=size/(1.-game.rel(loc).y*.02788)
 cv.oval(p,s*.48,Color(INK,.52))
 cv.oval(p,s*.47,c,2)
 cv.light(p,s,Color(c,.34))
 cv.pic(id,p-Vector2(0,s*.4+sin(state.t*3.)*3.),s,Color(1.48,1.46,1.56))
 if label!="":
  cv.panel(p.x-53,p.y+10,106,24,Color(INK,.85))
  cv.txt(label,p.x,p.y+28,14,c,1)
func indicator(p,c):
 var v=p-BASE
 if absf(v.x)<590 and absf(v.y)<254:return
 var u=BASE+v/maxf(absf(v.x)/594.,absf(v.y)/247.)
 cv.draw_set_transform(u,v.angle())
 cv.poly([-10,-13,16,0,-10,13,-5,0],INK)
 cv.poly([-7,-10,12,0,-7,10,-3,0],c)
 cv.draw_set_transform(Vector2.ZERO)
func spell_view(b):
 var p=cv.screen(b.p)-Vector2(0,31)
 var c=SPELL[b.world]
 var k=1.32 if b.boss else 1.
 var v=(p+Vector2(0,31)-cv.screen(b.p-b.dir)).normalized()
 var len_px=minf(83.,b.age*350.)
 var tail=p-v*len_px
 cv.light(p,59*k,Color(c,.95))
 cv.draw_line(tail,p,Color(c,.29),18*k,true)
 for j in 6:
  var f=j/6.
  var pt=p-v*len_px*f+v.orthogonal()*sin(state.elapsed*23.-j)*f*9.
  cv.draw_circle(pt,k*(9.-f*8.),Color(c,1.-f*.65))
 if b.world==1:
  var pts=PackedVector2Array()
  for j in 9:pts.append(p.lerp(tail,j/8.)+v.orthogonal()*sin(j*2.4+state.elapsed*40.)*7.)
  cv.draw_polyline(pts,WHITE,3,true)
 cv.draw_set_transform(p,v.angle(),Vector2.ONE*k)
 if b.world==2:
  cv.poly([-24,0,-4,-11,18,0,-4,11],c)
  cv.poly([-14,0,0,-6,13,0,0,6],WHITE)
 elif b.world==3:
  cv.poly([-37,-13,-22,0,-34,14,6,10,14,0,6,-11],c)
  cv.draw_circle(Vector2.ZERO,10,GOLD)
  cv.draw_circle(Vector2(3,0),6,WHITE)
 else:
  cv.draw_circle(Vector2.ZERO,12,c)
  cv.draw_circle(Vector2.ZERO,7,WHITE)
  cv.draw_arc(Vector2.ZERO,15,state.elapsed*10.,state.elapsed*10.+4.,18,WHITE,2,true)
 cv.draw_set_transform(Vector2.ZERO)
func creature(p,e):
 var me=e.is_empty()
 var i=state.host if me else e.i
 var s=((123. if state.host>=0 else 111.) if me else [83.,95.,102.,115.,215.,149.][i])*(1.+.00082*(p.y-380))
 var index=20 if i<0 else ((state.boss_world if i==4 else state.planet)*5+i)
 var flip=state.look<0 if me else e.dir<0
 var q=p-Vector2(0,s*.39)
 var frame=24+int(state.elapsed*12.+(0. if me else e.seed))%24
 if me:
  if state.move.length()>.08:frame=int(state.travel*24.)
  if state.clocks.boost>0:frame=53
  elif state.clocks.fire>0 and state.move.length()<.08:frame=48+clampi(int((.18-state.clocks.fire)*44.),0,7)
 elif i<5:
  if e.moving:frame=int(e.walk*24.)
  if e.charge>0:frame=51 if e.charge>.42 else 53
  if e.cast>0:frame=48+clampi(int((.62-e.cast)*6.45),0,3)
  if e.recoil>0:frame=52+clampi(int((.18-e.recoil)*22.),0,3)
 cv.oval(p,s*.44,Color(INK,.44))
 cv.oval(p,s*.28,Color(INK,.4))
 var chosen=not me and state.target==e
 if me or chosen or e.thief:
  var c=LIME if me else (CYAN if chosen else GOLD)
  cv.light(p,s,Color(c,.44))
  cv.oval(p,s*.47,c,3.5)
  if me:
   var v=state.heading*Vector2(1,.56)
   cv.draw_set_transform(p+v*(s*.58),v.angle())
   cv.poly([-6,-8,10,0,-6,8,-2,0],LIME)
   cv.draw_set_transform(Vector2.ZERO)
  else:
   var y=q.y-s*.56-8*sin(state.t*6)
   cv.poly([q.x-12,y-16,q.x+12,y-16,q.x,y-3],c)
  if i<5:
   for j in 6:cv.sprite(index,frame,q+Vector2.RIGHT.rotated(j*TAU/6.)*2.7,s,flip,c*Color(9.,9.,9.,1.),me and state.host>=0)
 if not me and e.elite:
  cv.oval(p,s*.47,GOLD,2.)
  cv.txt("ÉLITE",q.x,q.y-s*.55-3,14,GOLD,1)
 if not me and e.flash>0:cv.light(q,52,WHITE)
 if i==5:cv.pic("a13_14",q,s)
 else:
  var tint=Color(2.2,2.2,2.2) if not me and e.flash>0 else Color.WHITE
  if me and state.clocks.cloak>0:tint=Color(.4,1.,.7,.46)
  cv.sprite(index,frame,q,s,flip,tint,me and state.host>=0)
  if not me and e.cast>0:
   var progress=1.-e.cast/.62
   var hue=SPELL[state.planet]
   var mouth=cv.screen(e.p+e.aim*.48)-Vector2(0,31)
   var spread=1 if e.i==2 else 0
   for j in range(-spread,spread+1):
    var dest=cv.screen(e.p+e.aim.rotated(j*.25)*9.)-Vector2(0,31)
    cv.draw_dashed_line(mouth,dest,Color(hue,.62),2.5,9,true)
   cv.light(mouth,71*progress,hue)
   cv.draw_circle(mouth,5.+10.*progress,hue)
   cv.draw_circle(mouth,3.+5.*progress,WHITE)
   cv.draw_arc(mouth,28.-10.*progress,state.elapsed*6.,state.elapsed*6.+progress*TAU,30,WHITE,2,true)
 if not me and i!=5:state_view(e,p,q,s)
 if not me and (e.h<e.cap or e.thief or i==5):
  cv.bar(p.x-24,q.y-s*.5,48,6,e.h/e.cap,CYAN if chosen else PINK)
# A pair of flat triangular faces keeps particles readable at phone scale.
func shard(p,v,w,c):
 if v.length_squared()<1. or w<.5:return # menos de un píxel: no se ve y Godot rechaza el polígono casi sin área
 var side=v.normalized().orthogonal()*w
 var mid=p+v*.34
 cv.draw_colored_polygon(PackedVector2Array([p,mid+side,p+v]),c)
 cv.draw_colored_polygon(PackedVector2Array([p,mid-side,p+v]),c.darkened(.38))

func state_view(e,p,q,s):
 var phase=state.elapsed*3.+e.seed
 var radius=s*.34
 if e.weak>0:
  cv.oval(p,radius*1.35,Color("21183da8"))
  for j in 3:
   var a=q+Vector2((j-1)*radius,fposmod(phase*14.+j*12.,37.)-15)
   shard(a,Vector2(0,14),6,ELEMENT.weak)
 if e.ice>0:
  cv.oval(p,radius*1.15,Color(ELEMENT.ice,.36))
  for j in [-2,-1,1,2]:
   var a=p+Vector2(radius*.45*j,-3.)
   shard(a,Vector2(j*6,-radius*(1.53-.27*abs(j))),8,ELEMENT.ice)
 if e.fire>0:
  for j in range(-2,3):
   var a=p+Vector2(radius*.35*j,-4)
   var v=Vector2(sin(phase*4+j)*6,-radius*(.76+.28*cos(phase*5+j)))
   shard(a,v,9,ELEMENT.fire)
   shard(a,v*.55,5,GOLD)
 if e.shock>0:
  for sign_x in [-1,1]:
   var pts=PackedVector2Array()
   for j in 6:pts.append(q+Vector2(sign_x*radius*(.73+.38*sin(phase*14+j*3)),radius*(j*.4-1.)))
   cv.draw_polyline(pts,ELEMENT.shock,6,true)
   cv.draw_polyline(pts,WHITE,2,true)
 if e.infection>0:
  var c=ELEMENT.infection
  var root=q+Vector2(0,-radius*.34)
  for j in 3:
   var v=Vector2.RIGHT.rotated(j*TAU/3.+.5)
   cv.draw_polyline(PackedVector2Array([root,root+v*radius*.44+v.orthogonal()*6,root+v*radius*.83]),c,3.,true)
  cv.light(root,22+6*sin(phase*3.),c)
  cv.draw_circle(root,4,WHITE)
 if e.mutant>0:
  for j in [-1,1]:
   var eye=q+Vector2(j*radius*.55,-radius*.6)
   shard(eye,Vector2(j*8,-14),7,ELEMENT.mutant)
   cv.draw_circle(eye,6,ELEMENT.mutant)
   cv.draw_circle(eye,3,INK)
 if e.poison>0:
  for j in 4:
   var a=p+Vector2(cos(j*2.4+phase)*radius,-s*fposmod(phase*.47+j*.25,1.)*.78)
   cv.draw_circle(a,4+j%3,ELEMENT.poison)
   cv.draw_circle(a-Vector2(1,1),2,WHITE)
 if e.bleed>0:
  for j in 3:
   var a=q+Vector2((j-1)*radius*.7,fposmod(phase*18.+j*18.,47.))
   shard(a,Vector2(3,-12),5,ELEMENT.bleed)
 if e.acid>0:
  for j in 4:
   var a=q+Vector2.RIGHT.rotated(phase+j*PI*.5)*radius
   shard(a,(a-q).normalized()*13,6,ELEMENT.acid)

func fall_view(f,p,k):
 var age=1.-k
 var q=p-Vector2(0,34)
 var c=Color(f.c,k)
 if f.style=="whip" and f.unit<20:
  var flight=f.v*Vector2(126,73)*age-Vector2(0,sin(PI*age)*73.)
  cv.sprite(f.unit,53,q+flight,88*k+8,f.flip,Color(1.,1.,1.,k),false,age*3.)
  return
 if f.style=="acid" or f.style=="poison":
  cv.oval(p,60*age,c)
 if f.style=="shock":
  for j in 3:
   var a=Vector2.RIGHT.rotated(j*TAU/3.)*age*78.
   cv.draw_polyline(PackedVector2Array([q,q+a*.5+Vector2(-13,12),q+a*.46+Vector2(13,-12),q+a]),c,5*k,true)
 var count=16 if f.style=="critical" else 9
 for j in count:
  var dir=Vector2.RIGHT.rotated(j*2.4)
  var delta=dir*age*(49+j%4*14)
  var v=dir*16.
  if f.style=="fire":
   delta.y=-age*(65+j*6)
   v=Vector2(4,-13)
  elif f.style in ["acid","poison"]:
   delta.y=age*39+sin(j*2.4)*14.
   v=Vector2(3,-12)
  elif f.style=="infection":
   delta=dir*74*k
  else:delta.y+=56*age*age
  shard(q+delta,v*k*(1.6 if f.style=="ice" else 1.),(5+j%4)*k,c.lightened(.24 if j%2 else 0.))

