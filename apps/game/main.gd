extends Node2D
const Run=preload("res://run.gd")
const Palette=preload("res://core/palette.gd")
const LIME=Palette.LIME
const PINK=Palette.PINK
const CYAN=Palette.CYAN
const GOLD=Palette.GOLD
const WHITE=Palette.WHITE
const VIOLET=Palette.VIOLET
const SPELL=Palette.SPELL
const INK=Run.INK
const ELEMENT=Run.ELEMENT
const REACTIONS=Run.REACTIONS
const COMBO_WINDOW=Run.COMBO_WINDOW
const PASS_REWARD=Run.PASS_REWARD
const AttackArt=Run.AttackArt
const Mutations=Run.Mutations
const organs=Run.organs
const FONT=preload("res://art/Russo.ttf")
const BASE=Vector2(640,360)
const earth=["123847","6c3749","29346a","331630","362750"]
const grass=["289978","e6994e","79cbe0","a8403e","ab76ad"]
var bg=ColorRect.new()
var glow=GradientTexture2D.new()
var images={}
var poses={}
var seats={}
var buttons=[]
var mouse=Vector2.ZERO
var game=Run.new()
var state=game.state
var stars=[]
var page=0
var last_hover=""
var card_seconds=0.
var mobile=OS.has_feature("android") or "--touch-ui" in OS.get_cmdline_user_args()

func fit_safe_area():
 if not OS.has_feature("android"):return
 var viewport_size=Vector2(1280,720)
 var safe=Rect2(DisplayServer.get_display_safe_area())
 var usable=(get_viewport().get_screen_transform().affine_inverse()*safe).intersection(Rect2(Vector2.ZERO,viewport_size))
 if not usable.has_area():return
 var ratio=minf(usable.size.x/1280.,usable.size.y/720.)
 scale=Vector2.ONE*ratio
 position=usable.get_center()-viewport_size*ratio*.5

func _notification(what):
 if not is_node_ready() or not mobile:return
 if what==NOTIFICATION_APPLICATION_PAUSED or what==NOTIFICATION_APPLICATION_FOCUS_OUT:
  state.stick=-1
  if state.mode=="play":state.mode="pause"
  game.sound.music.stream_paused=true
  game.profile.save("user://parasite.cfg")
 elif what==NOTIFICATION_WM_GO_BACK_REQUEST:
  match state.mode:
   "home":
    game.profile.save("user://parasite.cfg")
    get_tree().quit()
   "play":act("pause")
   "pause","shop":act("play")
   "recipes","metrics","reactions":act("pause")
   "cards":pass
   _:act("home")

func _ready():
 add_child(game.sound)
 game.profile.load("user://parasite.cfg")
 game.sound.enabled=game.profile.get_value("options","sound",true)
 if mobile:
  get_viewport().size_changed.connect(fit_safe_area)
  fit_safe_area.call_deferred()
 bg.size=Vector2(1280,720)
 bg.show_behind_parent=true
 bg.mouse_filter=Control.MOUSE_FILTER_IGNORE
 bg.material=ShaderMaterial.new()
 bg.material.shader=preload("res://space.gdshader")
 add_child(bg)
 glow.width=256
 glow.height=256
 glow.fill=GradientTexture2D.FILL_RADIAL
 glow.fill_from=Vector2(.5,.5)
 glow.fill_to=Vector2(1,.5)
 glow.gradient=Gradient.new()
 glow.gradient.offsets=PackedFloat32Array([0.,.26,.59,1.])
 glow.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,.55),Color(1,1,1,.14),Color(1,1,1,0)])
 for j in 225:stars.append(Vector3(randf()*1280,randf()*720,randf()))
 tex("hero")
func tex(id):
 if not images.has(id):images[id]=load("res://art/"+id+".png")
 return images[id]
func _process(dt):
 state.t+=dt
 card_seconds=card_seconds+dt if state.mode=="cards" else 0.
 if state.mode=="play":
  var paused_time=minf(state.hit_pause,dt)
  state.hit_pause-=paused_time
  var remaining=minf(dt-paused_time,.15)
  while remaining>0 and state.mode=="play" and state.hit_pause<=0:
   state.move=input_move()
   game.tick(minf(remaining,.033))
   remaining-=.033
 game.sound.music.stream_paused=state.mode!="play" or not game.sound.enabled
 var field=state.mode in ["play","pause","lost","win","cards","shop","recipes","metrics","reactions"]
 bg.material.set_shader_parameter("field",field)
 if field:
  bg.material.set_shader_parameter("origin",state.pos)
  bg.material.set_shader_parameter("soil",Color(earth[state.planet]))
  bg.material.set_shader_parameter("moss",Color(grass[state.planet]))
 mouse=Vector2(-50,-50) if mobile else get_local_mouse_position()
 var hover=""
 for b in buttons:
  if b.r.has_point(mouse):hover=b.id
 if hover!=last_hover:
  Input.set_default_cursor_shape(Input.CURSOR_POINTING_HAND if hover!="" else Input.CURSOR_ARROW)
  last_hover=hover
 queue_redraw()
func _input(e):
 if e is InputEventKey and e.pressed and not e.echo:
  if e.keycode in [KEY_ESCAPE,KEY_P]:
   if state.mode=="play":act("pause")
   elif state.mode in ["pause","shop"]:act("play")
   elif state.mode in ["recipes","metrics","reactions"]:act("pause")
   elif state.mode!="cards":act("home")
  elif state.mode=="play":
   if e.keycode==KEY_SPACE:game.possess()
   if e.keycode==KEY_SHIFT:game.dash()
   if e.keycode==KEY_E and game.rel(state.shop).length()<2.4 and state.planet<4:act("shop")
  elif state.mode=="cards" and e.keycode==KEY_0:game.decline()
  elif state.mode=="cards" and e.keycode in [KEY_1,KEY_2,KEY_3]:game.choose(e.keycode-KEY_1)
  elif e.keycode==KEY_ENTER:
   if state.mode=="home":act("campaign")
   elif state.mode=="select":act("world0")
   elif state.mode in ["lost","win"]:game.start()
   elif state.mode=="pause":act("play")
 if e is InputEventScreenTouch or (e is InputEventMouseButton and e.button_index==1 and e.device!=-1):
  var id=e.index if e is InputEventScreenTouch else 99
  var point=to_local(e.position)
  if e.pressed:
   for b in buttons:
    if b.r.grow(4. if mobile else 0.).has_point(point):
     act(b.id)
     return
   if state.mode=="play" and state.stick<0 and (not mobile or point.x<800):
    state.stick=id
    state.anchor=point
    state.tip=state.anchor
  elif state.stick==id:state.stick=-1
 if (e is InputEventScreenDrag and state.stick==e.index) or (e is InputEventMouseMotion and state.stick==99):state.tip=to_local(e.position)
func act(id):
 if state.mode=="cards" and not (id.begins_with("card") or id in ["pass","reroll"]):return
 if id=="possess":game.possess();return
 if id=="dash":game.dash();return
 state.stick=-1
 game.sound.play("ui",-12)
 match id:
  "campaign","survival":
   state.endless=id=="survival"
   state.mode="select"
  "again":game.start()
  "pass":game.decline()
  "impact":
   state.impact_scale=0. if state.impact_scale==1. else (.5 if state.impact_scale==0. else 1.)
   game.profile.set_value("options","impact",state.impact_scale)
   game.profile.save("user://parasite.cfg")
  "reroll":
   if state.mode=="cards" and state.rerolls>0:
    state.rerolls-=1
    card_seconds=0.
    game.upgrade()
  "sound":
   game.sound.enabled=not game.sound.enabled
   game.profile.set_value("options","sound",game.sound.enabled)
   game.profile.save("user://parasite.cfg")
   if game.sound.enabled and state.mode=="pause" and not game.sound.music.playing:game.sound.music.play()
  "next":page=(page+1)%4
  "prev":page=(page+3)%4
  "home":
   game.profile.save("user://parasite.cfg")
   state.mode=id
   game.sound.music.stop()
  _:
   if id.begins_with("world"):
    state.planet=int(id.right(1))
    game.start()
   elif id.begins_with("card"):game.choose(int(id.right(1)))
   elif id.begins_with("buy"):game.buy(int(id.right(1)))
   else:state.mode=id
func txt(s,x,y,sz,c=WHITE,align=0,slant=0.,limit=1500.):
 s=str(s)
 var w=FONT.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz).x
 var k=minf(1.,limit/maxf(w,1.))
 draw_set_transform_matrix(Transform2D(Vector2(k,0),Vector2(-slant,1),Vector2(x-w*k*align*.5,y)))
 draw_string(FONT,Vector2.ZERO,s,HORIZONTAL_ALIGNMENT_LEFT,-1,sz,c)
 draw_set_transform_matrix(Transform2D.IDENTITY)
func sprite(index,frame,p,size,flip=false,tint=Color.WHITE,possessed=false,angle=0.):
 if not poses.has(index):
  var rig=load("res://art/motion/unit%d.res"%index)
  poses[index]=rig.get_meta("frames")
  seats[index]=rig.get_meta("seats")
 var id="hero" if index==20 else "mob%d_%d"%[index/5,2*(index%5)]
 var width=size
 if index==20:
  flip=not flip
  tint*=Color(1.37,1.27,1.26)
  p.y+=size*.038
 else:
  width*=.93
  if index in [5,8,11]:p.y+=size*.065
 draw_set_transform(p,angle,Vector2(-width if flip else width,width))
 draw_mesh(poses[index][frame],tex(id),Transform2D.IDENTITY,tint)
 draw_set_transform(Vector2.ZERO)
 if possessed and index<20:
  mounted(index,frame,p,width,flip,tint)
func mounted(index,frame,p,width,flip,tint):
 var face=-1. if flip else 1.
 var seat=p+seats[index][frame]*Vector2(face,1.)*width
 # Keep the tentacles wrapping down across the shoulders while the shell rides above.
 var scale_ratio=.61 if index in [1,3,10,16] else .56
 var clock=state.elapsed if state.mode in ["play","pause","cards","shop","win","lost"] else state.t
 var cycle=TAU*frame/24.
 var lean=.06*sin(cycle*2.-.75) if frame<24 else .035*sin(clock*4.)
 var radius=width*scale_ratio
 var center=seat+Vector2(-.047*face,-.11)*radius
 var air=0.
 if state.mode=="play" and width>90. and state.clocks.jump>0:
  var u=clampf(1.-state.clocks.jump/.4,0.,1.)
  air=sin(u*PI)
  center=(screen(state.leap_from)-Vector2(0,48)).lerp(center,u)-Vector2(0,air*84.)
  radius=lerpf(102.,radius,u)
 var f=24+int(clock*13.)%24
 if frame>=48:f=frame
 var outline=tint.r>4.
 if not outline:
  oval(seat+Vector2(0,radius*.045),radius*.27,Color(INK,.57*(1.-air)))
  if air>.02:light(center,radius*.85,Color(CYAN,air*.58))
  sprite(20,f,center+Vector2(0,1.8),radius*1.045,flip,Color(.19,.08,.22,.84),false,face*lean)
 sprite(20,f,center,radius,flip,tint,false,face*lean)
func pic(id,p,size,c=Color.WHITE,flip=false,angle=0.):
 var a=tex(id)
 var v=Vector2(size,size*a.get_height()/float(a.get_width()))
 draw_set_transform(p,angle,Vector2(-1 if flip else 1,1))
 draw_texture_rect(a,Rect2(-v*.5,v),false,c)
 draw_set_transform(Vector2.ZERO)
func light(p,r,c):
 draw_texture_rect(glow,Rect2(p-Vector2.ONE*r,Vector2.ONE*r*2.),false,c)
func poly(coords,col):
 var pts=PackedVector2Array()
 for j in range(0,coords.size(),2):pts.append(Vector2(coords[j],coords[j+1]))
 draw_colored_polygon(pts,col)
func panel(x,y,w,h,c,cut=10):
 poly([x+cut,y,x+w,y,x+w-cut,y+h,x,y+h],c)
func oval(p,r,c,stroke=-1.):
 draw_set_transform(p,0,Vector2(1,.54))
 draw_circle(Vector2.ZERO,r,c,stroke<0,stroke,true)
 draw_set_transform(Vector2.ZERO)
func btn(id,label,x,y,w,h,accent=false,icon="",sz=23):
 var r=Rect2(x,y,w,h)
 buttons.append({"r":r,"id":id})
 var over=r.has_point(mouse)
 var c=INK if accent or over else WHITE
 panel(x,y+5,w,h,Color("759d11") if accent else Color("080619"))
 panel(x,y,w,h,WHITE if over else (LIME if accent else Color("514678")))
 if not accent and not over:panel(x+2,y+2,w-4,h-4,Color("1a1536"))
 if icon=="":
  txt(label,x+w*.5,y+h*.5+sz*.35,sz,c,1,.09,w-16)
  return
 txt(label,x+75,y+h*.5+sz*.35,sz,c,0,.1,w-125)
 var p=Vector2(x+41,y+h*.5)
 draw_set_transform(p,-.15)
 if icon=="planet":
  draw_circle(Vector2.ZERO,11,c)
  draw_arc(Vector2.ZERO,15,0,TAU,32,c,1.7,true)
  draw_set_transform(p,-.53,Vector2(1,.28))
  draw_circle(Vector2.ZERO,20,c,false,3.,true)
 elif icon=="skull":
  draw_circle(Vector2(0,-3),12,c)
  draw_rect(Rect2(-7,3,14,10),c)
  for i in [-1,1]:draw_circle(Vector2(i*5,-2),3,Color("1a1536") if c==WHITE else WHITE)
 else:
  for i in 3:draw_rect(Rect2(-11+i*8,-10,6,21),c)
 draw_set_transform(Vector2.ZERO)
 for j in 2:
  var u=Vector2(x+w-43+j*8,p.y)
  draw_polyline(PackedVector2Array([u-Vector2(6,7),u+Vector2(1,0),u-Vector2(6,-7)]),Color(c,.5+j*.5),3,true)
func audio_btn():
 var p=Vector2(1204,60)
 buttons.append({"r":Rect2(1176,32,56,56),"id":"sound"})
 draw_circle(p,25,Color("c4100d27"))
 draw_circle(p,25,Color(WHITE,.36),false,1.6,true)
 draw_set_transform(p)
 poly([-13,-4,-8,-4,0,-11,0,11,-8,4,-13,4],WHITE)
 if game.sound.enabled:
  for j in [7,12]:draw_arc(Vector2.ZERO,j,-.85,.85,20,LIME,2.4,true)
 else:draw_line(Vector2(-12,12),Vector2(12,-12),PINK,3,true)
 draw_set_transform(Vector2.ZERO)
func space():
 for a in stars:
  var p=Vector2(fposmod(a.x-state.t*5.*a.z,1280),a.y)
  var c=Color(WHITE,.38+.28*sin(a.x+state.t*2.))
  draw_circle(p,a.z*1.9,c)
  if a.z>.94:
   draw_line(p-Vector2(0,6),p+Vector2(0,6),c,1.4)
   draw_line(p-Vector2(5,0),p+Vector2(5,0),c,1.4)
 for j in 12:
  var p=Vector2(fposmod(j*829.-state.t*90.,1620.)-150,fposmod(j*121.+state.t*35.,820.)-50)
  draw_line(p,p+Vector2(110,-43),Color(VIOLET,.21),1.+j%3,true)
func home():
 var p=Vector2(930,353)
 light(p,498,Color("ba8016f9"))
 for j in 20:
  var v=Vector2.RIGHT.rotated(j*2.4+state.t*.025)
  draw_colored_polygon(PackedVector2Array([p+v*170,p+v*(315+j%5*46),p+v.rotated(.05+j%3*.035)*220]),Color(PINK,.32) if j%3==0 else Color(VIOLET,.18))
 draw_circle(p,261,Color("fb348c"))
 var disk=PackedVector2Array()
 var shades=PackedColorArray()
 for j in 150:
  var v=Vector2.RIGHT.rotated(j*TAU/150.)
  disk.append(p+v*247.)
  shades.append(GOLD.lerp(PINK,.5+v.y*.5))
 draw_polygon(disk,shades)
 for j in 3:
  draw_arc(p,267+j*10,state.t*.3+j*2.,state.t*.3+j*2.+1.7,90,Color(WHITE,.5),2,true)
 draw_set_transform(p,-.39,Vector2(1,.33))
 draw_arc(Vector2.ZERO,381,0,TAU,128,PINK,13,true)
 draw_arc(Vector2.ZERO,394,0,TAU,128,Color(WHITE,.8),3,true)
 draw_set_transform(Vector2.ZERO)
 var h=p+Vector2(14*sin(state.t*.75),16*sin(state.t*1.72)+9)
 var angle=.07*sin(state.t*1.25)-.075
 var pose=24+int(state.t*12.)%24
 sprite(20,pose,h+Vector2(9,19),702,true,Color("a5070423"),false,angle)
 sprite(20,pose,h,702,true,Color.WHITE,false,angle)
 for offset in [Vector2(-82,-1),Vector2(-165,-25)]:
  light(h+offset.rotated(angle),44,Color(1.,.36,.015,.4))
 for j in 24:
  var v=Vector2.RIGHT.rotated(j*2.34+state.t*.09)
  var a=p+v*(307.+sin(j*17.)*66.)
  var k=4+j%6
  draw_colored_polygon(PackedVector2Array([a-v*k,a+v.orthogonal()*k*.6,a+v*k*1.7]),LIME if j%3==0 else PINK)
 for j in 3:panel(87+j*16,114,13,20,PINK)
 txt("DEBILITA    /    POSEE    /    SOBREVIVE",150,132,18,LIME,0,.13)
 for j in 4:panel(57+j*18,252+j*6,485-j*23,14-j*2,PINK)
 for j in 3:txt("PARASITE",66-j*3,262-j*6,126,[PINK,INK,WHITE][j],0,.19,564)
 btn("campaign","CAMPAÑA",91,345,400,74,true,"planet",30)
 btn("survival","SUPERVIVENCIA",80,439,400,72,false,"skull",27)
 btn("archive","ARCHIVO",70,532,236,55,false,"book",20)
 btn("help","¿CÓMO JUGAR?",309,532,163,55,false,"",16)
 audio_btn()
func header(title):
 txt(title,60,104,53,WHITE,0,.13)
 panel(60,119,1160,3,Color("584276"),0)
 panel(60,116,145,7,PINK)
 btn("home","VOLVER",1050,51,165,46,false,"",18)
func selection():
 header("SUPERVIVENCIA" if state.endless else "CAMPAÑA")
 txt("ELIGE TU PLANETA",640,179,22,LIME,1,.11)
 for j in 5:
  var x=51+j*237
  var r=Rect2(x,212,226,408)
  buttons.append({"r":r,"id":"world"+str(j)})
  var on=r.has_point(mouse)
  var c=LIME if on else VIOLET
  draw_rect(r,Color("17142f"))
  var a=tex("sky"+str(j))
  draw_texture_rect_region(a,Rect2(x,212,226,218),Rect2(100,0,250,250))
  txt("0"+str(j+1),x+15,253,26,c)
  light(Vector2(x+113,398),126,Color("9625074f"))
  if j<4:sprite(j*5+4,int(state.t*28.)%24 if on else 24+int(state.t*12.)%24,Vector2(x+113,371),194,true)
  else:pic("a13_4",Vector2(x+113,380),171)
  txt(game.planets[j],x+113,497,18,WHITE,1,0,207)
  var k=str(j)
  var info="VISTA PREVIA" if j==4 else ("RÉCORD   "+str(game.profile.get_value("data",k+"best",0)) if state.endless else ("COMPLETADO" if game.profile.get_value("data",k+"won",0) else str(game.goals[j])+"  COMBUSTIBLE"))
  txt(info,x+113,533,14,c,1)
  draw_rect(Rect2(x,565,226,55),c if on else Color("322654"))
  txt("EXPLORAR" if j==4 else "JUGAR   >>",x+113,600,20,INK if on else WHITE,1,.12)
  draw_rect(r,c if on else Color("574479"),false,3)
func archive():
 header("ARCHIVO XENOBIOLÓGICO")
 btn("prev","<",355,154,65,46)
 btn("next",">",860,154,65,46)
 txt(game.planets[page],640,189,28,LIME,1)
 for i in 5:
  var x=49+i*238
  var key=str(page)
  var n=game.profile.get_value("data",key+"kills"+str(i),0)
  var seen=game.profile.get_value("data",key+"seen"+str(i),0)
  var opened=n>=(20 if i<4 else 1)
  var taken=game.profile.get_value("data",key+"host"+str(i),0)
  panel(x,245,228,355,Color("201939"))
  txt(game.species[page][i] if seen else "???",x+115,293,20,WHITE,1,0,201)
  var center=Vector2(x+114,397)
  sprite(page*5+i,int(state.t*28.)%24,center,167,false,Color.WHITE if opened else INK)
  if opened and taken:sprite(page*5+i,int(state.t*28.)%24,center+Vector2(52,35),110,false,Color.WHITE,true)
  txt(str(n)+" BAJAS",x+114,521,18,LIME if opened else VIOLET,1)
  txt(str(game.lives[page][i])+" PV" if opened else ("JEFE" if i==4 else "REQUIERE 20"),x+114,558,15,WHITE,1)
func help():
 header("CÓMO JUGAR")
 var lines=[
 ["01   MUÉVETE","WASD, flechas o arrastra. El parásito dispara solo al rival más cercano."],
 ["02   POSEE","Pulsa ESPACIO o POSEER cuando veas el aro turquesa. El rival debe tener 75 % de vida o menos."],
 ["03   ESQUIVA","Usa MAYÚS o DASH para atravesar ataques. Cambia de huésped cuando le quede un 40 % de vida."],
 ["04   EVOLUCIONA","Recoge orbes, elige tarjetas y compra órganos con E junto a la ruina violeta."],
 ["05   REGRESA","En campaña, sigue los indicadores dorados, reúne combustible, vence al jefe y vuelve a la cápsula."]]
 if mobile:
  lines[0][1]="Arrastra el pulgar izquierdo para moverte. Los disparos son automáticos."
  lines[1][1]="Toca POSEER al ver el aro turquesa. El rival debe tener un 75 % de vida o menos."
  lines[2][1]="Toca ESQUIVAR para evitar ataques. Cambia de huésped cuando le quede un 40 % de vida."
  lines[3][1]="Recoge orbes, elige tarjetas y toca ÓRGANOS junto a la ruina violeta."
 for j in lines.size():
  txt(lines[j][0],103,202+j*96,24,LIME,0,.09)
  txt(lines[j][1],103,237+j*96,19,WHITE,0,0,1070)
func field_view():
 var layer=[]
 for d in state.decor:
  var r=game.rel(d.p)
  var p=project(r)
  if absf(p.x-640)>790 or p.y< -40 or p.y>990 or r.y>12:continue
  var s=d.s*49./(1.-r.y*.02788)
  var alpha=.36 if r.length()<3.6 or (absf(r.x)<1.8 and r.y>0 and r.y<6) else .92
  oval(p,s*.33,Color(INK,.29))
  pic(d.id,p-Vector2(0,s*.34),s,Color(1.45,1.34,1.64,alpha),d.p.x<0)
 for j in 90:
  var a=stars[j]
  var p=screen(Vector2(a.x,a.y)+Vector2(sin(state.t+a.x),cos(state.t*.84+a.x))*.24)
  if not Rect2(0,0,1280,720).has_point(p):continue
  light(p,12,Color(LIME,.25))
  draw_circle(p,a.z*3,Color(WHITE,.65))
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
  var p=screen(a.p)
  if absf(p.x-640)>680 or absf(p.y-360)>395:continue
  var c=[CYAN,PINK,GOLD][a.i]
  oval(p,10,Color(INK,.5))
  p.y-=13.+4.*sin(state.t*5.+a.p.x)
  light(p,36,Color(c,.72))
  if a.i==1:
   draw_circle(p,11,PINK)
   draw_line(p-Vector2(6,0),p+Vector2(6,0),WHITE,4)
   draw_line(p-Vector2(0,6),p+Vector2(0,6),WHITE,4)
  else:
   var w=6 if a.i==0 else 9
   poly([p.x-w,p.y,p.x,p.y-w*1.6,p.x+w,p.y,p.x,p.y+w*1.6],c)
   draw_line(p-Vector2(1,w),p-Vector2(w*.6,0),WHITE,2.)
 for a in state.hazards:
  var p=screen(a.p)
  if a.kind==1:
   pic("a9_5",p-Vector2(0,129),136,Color(1.6,1.65,2.))
   draw_dashed_line(p-Vector2(0,105),p,CYAN,3)
  elif a.kind==5:
   pic("a15_13",p,a.r*112,Color(1.35,1.35,1.35))
  elif a.kind==3:pic("a15_9",p,135)
  elif a.kind==2:pic("a15_12",p-Vector2(0,180*a.left),49)
  oval(p,a.r*52,Color(PINK,.36))
  oval(p,a.r*52,PINK,4)
  oval(p,a.r*52*(1.-a.left/a.d),WHITE,2)
  txt("!",p.x,p.y,30,WHITE,1)
 draw_zones()
 for e in state.mobs:
  var p=screen(e.p)
  if e.i>=4 or e.thief:indicator(p,PINK if e.i==4 else GOLD)
  if absf(p.x-640)>780 or p.y< -60 or p.y>950:continue
  if e.charge>.42:
   var end=screen(e.p+e.aim*7.6)
   draw_line(p,end,Color(PINK,.46),50,true)
   draw_dashed_line(p,end,WHITE,3,16)
  layer.append({"p":p,"e":e})
 layer.sort_custom(func(a,b):return a.p.y<b.p.y)
 for o in layer:creature(o.p,o.e)
 # Anchor the sweep to the cast location, between the enemies and rider.
 for f in state.fx:
  if f.k=="whip":
   AttackArt.lash(self,screen(f.p)-Vector2(0,22),1.-f.left/f.d,f.s*116.)
 creature(project(Vector2.ZERO),{})
 mutation_view()
 for f in state.fx:
  var k=f.left/f.d
  var p=screen(f.p)
  var c=Color(f.c,minf(1.,k*2.))
  match f.k:
   "fall":fall_view(f,p,k)
   "bolt":
    var bolt_points=PackedVector2Array([p,p+Vector2(19,-70),p+Vector2(-17,-56),p+Vector2(0,-146)])
    draw_polyline(bolt_points,CYAN,18*k,true)
    draw_polyline(bolt_points,WHITE,8*k,true)
   "burst":
    light(p,113*k*f.s,c)
    oval(p,65*(1.-k)*f.s,c,5*k)
    for j in 12:
     var v=Vector2.RIGHT.rotated(j*2.4)*(1.-k)*f.s*(62+j%5*9)
     draw_line(p+v,p+v*(1.+.46*k),c,6.*k,true)
   "ring":oval(p,49*(1.-k)*f.s,c,9*k)
   "whip":continue
   "salvo":AttackArt.combat(self,f,p)
   "piercing":
    var a=p-Vector2(0,41)
    var b=screen(f.p+f.v)-Vector2(0,34)
    var lead=a.lerp(b,1.-k)
    var tail=a.lerp(b,maxf(0.,.62-k))
    draw_line(tail,lead,Color(GOLD,k*.42),5.,true)
    if k<.42:AttackArt.projectile(self,AttackArt.SPINE,lead,(b-a).angle(),57.,1.-k,Color(1.,1.,.72,k*1.7))
   "arc":
    var end=screen(f.p+f.v)
    var pts=PackedVector2Array()
    for j in 10:
     pts.append(p.lerp(end,j/9.)-Vector2(0,35)+Vector2(0,0 if j in [0,9] else sin(j*1.8+state.t*66.)*14.))
    draw_polyline(pts,c,8.*k,true)
    draw_polyline(pts,WHITE,2.*k,true)
   "drain":
    var orb=p.lerp(screen(f.p+f.v),1.-k)-Vector2(0,40+sin(PI*k)*46)
    light(orb,34,PINK)
    draw_circle(orb,5,WHITE)
   "fang":
    for j in [-1,1]:
     var jaw=p-Vector2(0,40+j*34*k)
     for u in [-1,0,1]:
      var x=jaw.x+u*15
      poly([x-7,jaw.y,x+7,jaw.y,x,jaw.y+j*20],c)
   "beam":
    var end=screen(f.p+f.v)-Vector2(0,36)
    draw_line(p-Vector2(0,36),end,Color(c,.36),42*k*f.s,true)
    draw_line(p-Vector2(0,36),end,c,20*k*f.s,true)
    draw_line(p-Vector2(0,36),end,WHITE,5*k*f.s,true)
   "ray":
    var a=p-Vector2(0,41)
    var b=screen(f.p+f.v)-Vector2(0,34)
    draw_line(a,b,Color(c,.34*k),19*k,true)
    draw_line(a,b,c,8*k,true)
    draw_line(a,b,WHITE,2*k,true)
    light(b,44*k,c)
   _:
    p+=f.v*42*(1.-k)
    txt(f.k,p.x+1,p.y-71,21,Color(INK,c.a),1,.12)
    txt(f.k,p.x,p.y-74,21,c,1,.12)
 for b in state.bolts:spell_view(b)
 if state.clocks.hurt>0:draw_rect(Rect2(0,0,1280,720),Color(PINK,state.clocks.hurt*.6))
func mutation_view():
 var center=screen(state.pos)-Vector2(0,46)
 if state.shield:
  light(center,85,Color(CYAN,.26))
  draw_circle(center,64,Color(CYAN,.32),false,2.,true)
  for j in 3:draw_arc(center,64,state.elapsed*2+j*TAU/3.,state.elapsed*2+j*TAU/3.+1.28,22,CYAN,3,true)
 if state.clocks.cloak>0:oval(screen(state.pos),61,Color(LIME,.66),3.)
 if state.clocks.slow>0:
  draw_rect(Rect2(0,0,1280,720),Color(CYAN,.055))
  for j in 12:
   var v=Vector2.RIGHT.rotated(j*TAU/12.)*Vector2(1,.54)
   draw_line(screen(state.pos)+v*95,screen(state.pos)+v*108,CYAN,3.)
 if state.clocks.clone>0:
  var p=screen(game.clone_point())-Vector2(0,40)
  light(p,68,Color(VIOLET,.65))
  sprite(20,int(state.elapsed*23.)%24,p,93,state.look<0,Color(.58,.75,1.45,.8))
 for j in game.swarm_size():
  var p=screen(game.brood_point(j))-Vector2(0,38+9*sin(state.elapsed*9.+j))
  light(p,31,Color(GOLD,.66))
  sprite(20,int(state.elapsed*31.+j)%24,p,36,state.look<0,Color(1.4,1.,.53))
 for a in state.allies:
  var p=screen(a.p)
  oval(p,33,CYAN,2.)
  if a.unit<0:sprite(20,int(state.elapsed*28.)%24,p-Vector2(0,19),49,state.look<0,Color(1.2,.75,1.5))
  else:sprite(state.planet*5+a.unit,int(state.elapsed*24.)%24,p-Vector2(0,32),84,state.look<0,Color(.52,1.45,1.4,.84))
 for m in state.missiles:
  var p=screen(m.p)-Vector2(0,31)
  var tail=screen(m.p-m.dir*.8)-Vector2(0,31)
  light(p,43,Color(PINK,.6))
  AttackArt.projectile(self,AttackArt.MISSILE,p,(p-tail).angle(),74.,state.elapsed)

func draw_zones():
 for z in state.zones:
  var p=screen(z.p)
  var r=z.radius*49.
  if z.kind=="spore":
   oval(p,r,Color(LIME,.13))
   for j in 11:
    var v=Vector2.RIGHT.rotated(j*2.4+state.elapsed*.86)*Vector2(1,.5)
    var dust=p+v*(r*.09*j)-Vector2(0,fposmod(state.elapsed*22+j*7,51))
    draw_circle(dust,3+j%4,Color(LIME,.55))
  elif z.kind=="vortex":
   oval(p,r,Color(VIOLET,.14))
   oval(p,54,INK)
   draw_set_transform(p,0,Vector2(1,.54))
   for j in 4:
    var a=state.elapsed*4.+j*PI*.5
    var spiral=PackedVector2Array()
    for step in 28:
     spiral.append(Vector2.RIGHT.rotated(a-step*.11)*(27.+(r-27.)*step/28.))
    draw_polyline(spiral,Color(VIOLET,.72),4.,true)
   draw_set_transform(Vector2.ZERO)
  else:oval(p,r,Color(GOLD,.7),3.)

func landmark(loc,id,size,c,label,guide):
 var p=screen(loc)
 if guide:indicator(p,c)
 if absf(p.x-640)>790 or absf(p.y-360)>540:return
 var s=size/(1.-game.rel(loc).y*.02788)
 oval(p,s*.48,Color(INK,.52))
 oval(p,s*.47,c,2)
 light(p,s,Color(c,.34))
 pic(id,p-Vector2(0,s*.4+sin(state.t*3.)*3.),s,Color(1.48,1.46,1.56))
 if label!="":
  panel(p.x-53,p.y+10,106,24,Color(INK,.85))
  txt(label,p.x,p.y+28,14,c,1)
func indicator(p,c):
 var v=p-BASE
 if absf(v.x)<590 and absf(v.y)<254:return
 var u=BASE+v/maxf(absf(v.x)/594.,absf(v.y)/247.)
 draw_set_transform(u,v.angle())
 poly([-10,-13,16,0,-10,13,-5,0],INK)
 poly([-7,-10,12,0,-7,10,-3,0],c)
 draw_set_transform(Vector2.ZERO)
func spell_view(b):
 var p=screen(b.p)-Vector2(0,31)
 var c=SPELL[b.world]
 var k=1.32 if b.boss else 1.
 var v=(p+Vector2(0,31)-screen(b.p-b.dir)).normalized()
 var len_px=minf(83.,b.age*350.)
 var tail=p-v*len_px
 light(p,59*k,Color(c,.95))
 draw_line(tail,p,Color(c,.29),18*k,true)
 for j in 6:
  var f=j/6.
  var pt=p-v*len_px*f+v.orthogonal()*sin(state.elapsed*23.-j)*f*9.
  draw_circle(pt,k*(9.-f*8.),Color(c,1.-f*.65))
 if b.world==1:
  var pts=PackedVector2Array()
  for j in 9:pts.append(p.lerp(tail,j/8.)+v.orthogonal()*sin(j*2.4+state.elapsed*40.)*7.)
  draw_polyline(pts,WHITE,3,true)
 draw_set_transform(p,v.angle(),Vector2.ONE*k)
 if b.world==2:
  poly([-24,0,-4,-11,18,0,-4,11],c)
  poly([-14,0,0,-6,13,0,0,6],WHITE)
 elif b.world==3:
  poly([-37,-13,-22,0,-34,14,6,10,14,0,6,-11],c)
  draw_circle(Vector2.ZERO,10,GOLD)
  draw_circle(Vector2(3,0),6,WHITE)
 else:
  draw_circle(Vector2.ZERO,12,c)
  draw_circle(Vector2.ZERO,7,WHITE)
  draw_arc(Vector2.ZERO,15,state.elapsed*10.,state.elapsed*10.+4.,18,WHITE,2,true)
 draw_set_transform(Vector2.ZERO)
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
 oval(p,s*.44,Color(INK,.44))
 oval(p,s*.28,Color(INK,.4))
 var chosen=not me and state.target==e
 if me or chosen or e.thief:
  var c=LIME if me else (CYAN if chosen else GOLD)
  light(p,s,Color(c,.44))
  oval(p,s*.47,c,3.5)
  if me:
   var v=state.heading*Vector2(1,.56)
   draw_set_transform(p+v*(s*.58),v.angle())
   poly([-6,-8,10,0,-6,8,-2,0],LIME)
   draw_set_transform(Vector2.ZERO)
  else:
   var y=q.y-s*.56-8*sin(state.t*6)
   poly([q.x-12,y-16,q.x+12,y-16,q.x,y-3],c)
  if i<5:
   for j in 6:sprite(index,frame,q+Vector2.RIGHT.rotated(j*TAU/6.)*2.7,s,flip,c*Color(9.,9.,9.,1.),me and state.host>=0)
 if not me and e.elite:
  oval(p,s*.47,GOLD,2.)
  txt("ÉLITE",q.x,q.y-s*.55-3,14,GOLD,1)
 if not me and e.flash>0:light(q,52,WHITE)
 if i==5:pic("a13_14",q,s)
 else:
  var tint=Color(2.2,2.2,2.2) if not me and e.flash>0 else Color.WHITE
  if me and state.clocks.cloak>0:tint=Color(.4,1.,.7,.46)
  sprite(index,frame,q,s,flip,tint,me and state.host>=0)
  if not me and e.cast>0:
   var progress=1.-e.cast/.62
   var hue=SPELL[state.planet]
   var mouth=screen(e.p+e.aim*.48)-Vector2(0,31)
   var spread=1 if e.i==2 else 0
   for j in range(-spread,spread+1):
    var dest=screen(e.p+e.aim.rotated(j*.25)*9.)-Vector2(0,31)
    draw_dashed_line(mouth,dest,Color(hue,.62),2.5,9,true)
   light(mouth,71*progress,hue)
   draw_circle(mouth,5.+10.*progress,hue)
   draw_circle(mouth,3.+5.*progress,WHITE)
   draw_arc(mouth,28.-10.*progress,state.elapsed*6.,state.elapsed*6.+progress*TAU,30,WHITE,2,true)
 if not me and i!=5:state_view(e,p,q,s)
 if not me and (e.h<e.cap or e.thief or i==5):
  bar(p.x-24,q.y-s*.5,48,6,e.h/e.cap,CYAN if chosen else PINK)
# A pair of flat triangular faces keeps particles readable at phone scale.
func shard(p,v,w,c):
 var side=v.normalized().orthogonal()*w
 var mid=p+v*.34
 draw_colored_polygon(PackedVector2Array([p,mid+side,p+v]),c)
 draw_colored_polygon(PackedVector2Array([p,mid-side,p+v]),c.darkened(.38))

func state_view(e,p,q,s):
 var phase=state.elapsed*3.+e.seed
 var radius=s*.34
 if e.weak>0:
  oval(p,radius*1.35,Color("21183da8"))
  for j in 3:
   var a=q+Vector2((j-1)*radius,fposmod(phase*14.+j*12.,37.)-15)
   shard(a,Vector2(0,14),6,ELEMENT.weak)
 if e.ice>0:
  oval(p,radius*1.15,Color(ELEMENT.ice,.36))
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
   draw_polyline(pts,ELEMENT.shock,6,true)
   draw_polyline(pts,WHITE,2,true)
 if e.infection>0:
  var c=ELEMENT.infection
  var root=q+Vector2(0,-radius*.34)
  for j in 3:
   var v=Vector2.RIGHT.rotated(j*TAU/3.+.5)
   draw_polyline(PackedVector2Array([root,root+v*radius*.44+v.orthogonal()*6,root+v*radius*.83]),c,3.,true)
  light(root,22+6*sin(phase*3.),c)
  draw_circle(root,4,WHITE)
 if e.mutant>0:
  for j in [-1,1]:
   var eye=q+Vector2(j*radius*.55,-radius*.6)
   shard(eye,Vector2(j*8,-14),7,ELEMENT.mutant)
   draw_circle(eye,6,ELEMENT.mutant)
   draw_circle(eye,3,INK)
 if e.poison>0:
  for j in 4:
   var a=p+Vector2(cos(j*2.4+phase)*radius,-s*fposmod(phase*.47+j*.25,1.)*.78)
   draw_circle(a,4+j%3,ELEMENT.poison)
   draw_circle(a-Vector2(1,1),2,WHITE)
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
  sprite(f.unit,53,q+flight,88*k+8,f.flip,Color(1.,1.,1.,k),false,age*3.)
  return
 if f.style=="acid" or f.style=="poison":
  oval(p,60*age,c)
 if f.style=="shock":
  for j in 3:
   var a=Vector2.RIGHT.rotated(j*TAU/3.)*age*78.
   draw_polyline(PackedVector2Array([q,q+a*.5+Vector2(-13,12),q+a*.46+Vector2(13,-12),q+a]),c,5*k,true)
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

func streak_hud():
 if state.combo>=2:
  var hue=GOLD if state.combo>=5 else CYAN
  panel(908,117,266,68,Color(INK,.92))
  txt("MASACRE" if state.combo>=50 else "COMBO",927,146,17,hue,0,0,92)
  txt(str(state.combo),1053,146,21,WHITE,1,0,51)
  txt(("×%.1f"%game.multiplier()).replace(".",","),1152,148,25+int(state.clocks.milestone*5),hue,2,0,71)
  bar(929,161,222,8,state.clocks.combo/COMBO_WINDOW,hue)
 if state.clocks.reaction>0:
  var data=REACTIONS[state.reaction_id]
  panel(26,186,298,42,Color(INK,.91))
  txt(data[0].to_upper(),175,214,19,ELEMENT[data[3]],1,.08,271)

func reaction_book():
 txt("REACCIONES",640,66,44,LIME,1,.09)
 txt("Hielo · Camuflaje y Distorsión     /     Fuego · Láser, Misiles y Cuerpo explosivo     /     Infección · Simbiosis y Enjambre",640,109,18,WHITE,1,0,1160)
 for j in REACTIONS.size():
  var row=REACTIONS[j]
  var y=137+j*59
  panel(64,y,1152,51,Color("201a38"))
  draw_rect(Rect2(73,y,5,51),ELEMENT[row[3]])
  txt(row[0],94,y+33,21,ELEMENT[row[3]],0,.05,287)
  txt(row[1],393,y+33,19,WHITE,0,0,317)
  txt(row[2],725,y+33,18,Color("ded5ff"),0,0,469)
 txt("Encadena bajas en 4 s. Con 5, 10, 20, 35 y 50 bajas ganas ×1,2, ×1,5, ×2, ×3 y ×5 puntos.",640,589,19,GOLD,1,0,1140)
 btn("pause","VOLVER",490,617,300,62,true)

func bar(x,y,w,h,frac,c):
 draw_rect(Rect2(x-2,y-2,w+4,h+4),INK)
 draw_rect(Rect2(x,y,w,h),Color("483659"))
 if frac>0:draw_rect(Rect2(x,y,w*minf(1.,frac),h),c)
func timer(a):
 return "%02d:%02d"%[int(a)/60,int(a)%60]
func hud():
 btn("pause","II",1187,22,75,72 if mobile else 51,false,"",25)
 if mobile or state.stick>=0:
  var pad=state.anchor if state.stick>=0 else Vector2(147,512)
  draw_circle(pad,72,Color(INK,.46))
  draw_circle(pad,67,Color(WHITE,.42),false,3,true)
  for j in 4:
   var axis=Vector2.RIGHT.rotated(j*PI/2.)
   draw_line(pad+axis*52,pad+axis*63,Color(WHITE,.6),4,true)
  var thumb=pad+(state.tip-state.anchor).limit_length(56) if state.stick>=0 else pad
  draw_circle(thumb,30,Color(WHITE,.46))
  draw_circle(thumb,30,Color(WHITE,.82),false,2,true)
 if state.planet==4:
  txt(game.planets[4]+"   /   VISTA PREVIA",44,57,22)
  return
 panel(23,18,336,86,Color(INK,.9))
 sprite(20 if state.host<0 else state.planet*5+state.host,27,Vector2(71,60),83,false,Color.WHITE,state.host>=0)
 txt("PARÁSITO D" if state.host<0 else game.species[state.planet][state.host].to_upper(),117,46,18,WHITE,0,.1,144)
 txt("%d / %d"%[ceili(state.hp),ceili(game.maxhp())],335,45,16,LIME,2)
 bar(115,56,216,13,state.hp/game.maxhp(),LIME)
 if state.host>=0:bar(115,77,216,9,state.shell/state.shell_max,CYAN)
 else:txt("SIN HUÉSPED",115,90,13,VIOLET)
 panel(22,111,302,33,Color(INK,.9))
 txt("NV. "+str(state.level),40,134,16)
 bar(105,123,196,8,float(state.xp)/game.need(),VIOLET)
 panel(471,16,338,70,Color(INK,.89))
 txt(timer(state.elapsed),640,53,31,WHITE,1,.08)
 txt(("OLEADA   "+str(state.wave)) if state.endless else game.planets[state.planet].to_upper(),640,75,15,CYAN,1)
 if not state.boss.is_empty():
  bar(444,117,392,13,state.boss.h/state.boss.cap,PINK)
  txt(game.species[state.boss_world][4].to_upper()+("   "+timer(state.clocks.escape) if state.endless else ""),640,109,17,WHITE,1)
 panel(901,18,275,86,Color(INK,.9))
 txt("PUNTOS" if state.endless else "COMBUSTIBLE",921,47,16,GOLD)
 txt(str(state.score) if state.endless else "%d / %d"%[state.fuel,game.goals[state.planet]],1152,47,18,WHITE,2)
 txt("BIOMASA",921,73,16,VIOLET)
 txt(state.mass,1152,73,18,WHITE,2)
 bar(922,85,228,6,float(state.fuel)/game.goals[state.planet] if not state.endless else fmod(state.elapsed,60.)/60.,GOLD)
 if not state.endless:
  panel(22,621,468,77,Color(INK,.88))
  var s=game.missions[state.planet] if state.pieces<3 or not state.core else ("Vuelve a la Semilla" if game.ready_ship() else ("Reúne combustible" if state.defeated else "Derrota al jefe"))
  txt(s,44,651,18,WHITE,0,0,422)
  txt(("PILARES  " if state.planet==2 else "PIEZAS  ")+str(state.pieces)+"/3     "+("JEFE EN "+timer(90-state.elapsed) if state.elapsed<90 else ("JEFE ABATIDO" if state.defeated else "JEFE ACTIVO")),44,680,16,GOLD)
 streak_hud()
 if state.mutation_time>0:
  panel(362,200,556,38,Color(INK,.9))
  txt(state.mutation_message,640,226,20,GOLD,1,.06,522)
 if state.clocks.chain>0:txt("SALTO EXTRA   %.1f"%state.clocks.chain,1139,515,20,LIME,1)
 if state.elite_host:txt("ÉLITE   %.1f"%state.clocks.elite,45,172,19,GOLD)
 if state.clocks.notice>0:
  panel(401,155,478,39,Color(INK,.84))
  txt(state.notice,640,181,18,WHITE,1,0,453)
 if mobile:
  if game.rel(state.shop).length()<2.4:btn("shop","ÓRGANOS",520,575,240,78,true,"",24)
  btn("dash","ESQUIVAR" if state.clocks.dash<=0 else "%.1f"%state.clocks.dash,856,575,173,97,false,"",22)
  btn("possess","POSEER" if state.clocks.possess<=0 else "%.1f"%state.clocks.possess,1048,538,193,115,not state.target.is_empty(),"",27)
  return
 if game.rel(state.shop).length()<2.4:btn("shop","E   ÓRGANOS",540,559,200,49,true,"",19)
 btn("dash","DASH" if state.clocks.dash<=0 else "%.1f"%state.clocks.dash,933,627,119,64,false,"",20)
 btn("possess","POSEER" if state.clocks.possess<=0 else "%.1f"%state.clocks.possess,1060,610,188,81,not state.target.is_empty(),"",26)
 txt("MAYÚS",995,617,14,WHITE,1)
 txt("ESPACIO",1156,599,14,WHITE,1)
func mutation_art(id,center,size):
 var sheet=tex("mutations"+str(int(id/16)))
 var cell=sheet.get_size()/4.
 var region=Rect2(Vector2(id%4,int(id%16/4))*cell,cell).grow(-1.)
 draw_texture_rect_region(sheet,Rect2(center-Vector2.ONE*size*.5,Vector2.ONE*size),region)

func metric(key,m):
 match key:
  "life":return "%d PV"%ceili(m.life)
  "meal":return "%d PV"%ceili(state.hp)
  "range":return ("%.1f m"%m.range).replace(".",",")
  "dash":return ("%.2f s"%m.dash).replace(".",",")
  "elite":return ("%.2f s"%(m.elite+(10. if state.endless else .45))).replace(".",",")
 return "%d %%"%roundi(m[key]*100.)

func price_text(id):
 var key=game.cards[id][2][0]
 if key=="meal":return "Pierdes 4 PV · Mínimo 1"
 var n=Mutations.cost(id,state.perks)
 var amount=("%d"%absf(n) if n==roundf(n) else "%.1f"%absf(n))+(" s" if key=="elite" else " %")
 return ("+" if n>0 else "-")+amount.replace(".",",")+" "+Mutations.LABELS[key].to_lower()

func metrics_view():
 txt("ESTADÍSTICAS",640,84,46,WHITE,1,.1)
 txt("Los porcentajes parten del 100 % base. Fusionar reduce ambos sacrificios a la mitad.",640,125,19,VIOLET,1)
 var j=0
 for key in Mutations.LABELS:
  if key=="meal":continue
  var x=110+540*(j/7)
  var y=158+(j%7)*58
  panel(x,y,520,49,Color("211a40"))
  txt(Mutations.LABELS[key],x+24,y+32,20,WHITE)
  txt(metric(key,state.mods),x+490,y+33,22,CYAN,2)
  j+=1
 txt("Mejor combo   %d bajas     /     Puntos   %d"%[state.best_combo,state.score],640,602,21,GOLD,1)
 btn("pause","VOLVER",490,630,300,58,true)

func mutation_cards():
 txt("NIVEL  %02d"%state.level,640,41,19,LIME,1,.1)
 txt("ELIGE TU MUTACIÓN",640,92,46,WHITE,1,.1)
 for i in state.offer.size():
  var id=state.offer[i]
  var data=game.cards[id]
  var tier=data[3]
  var hue=Mutations.TINT[tier]
  var cx=640+(i-(state.offer.size()-1)*.5)*389.
  var rect=Rect2(cx-179,121,358,501)
  var over=rect.has_point(mouse)
  var y=rect.position.y-(7 if over else 0)
  var pulse=.5+.5*sin(state.t*3.+i*1.5)
  var outer=Rect2(cx-179,y,358,501)
  buttons.append({"id":"card"+str(i),"r":outer.merge(rect)})
  light(Vector2(cx,y+190),268,Color(hue,.11+.07*pulse))
  draw_rect(outer,Color("19152f"))
  draw_rect(Rect2(cx-177,y+2,354,254),Color("020108"))
  mutation_art(id,Vector2(cx,y+144),206)
  AttackArt.preview(self,id,Vector2(cx,y+144),card_seconds)
  draw_rect(Rect2(cx-177,y+2,354,31),hue.darkened(.72))
  for j in tier+1:
   var u=cx-157+j*15
   poly([u-5,y+18,u,y+11,u+5,y+18,u,y+25],hue)
  txt(Mutations.RARITY[tier],cx, y+24,17,hue,1,.08)
  txt("NV. "+str(state.perks[id]+1) if data[4]>1 else ("ÚNICA" if data[4] else "USAR"),cx+163,y+24,15,WHITE,2)
  draw_rect(Rect2(cx-178,y+255,356,2),Color(hue,.55))
  draw_rect(outer,WHITE if over else Color(hue,.56+.37*pulse),false,3.)
  for sign_x in [-1,1]:
   var u=cx+sign_x*179
   var off=fposmod(state.t*114.+i*147.,501.)
   draw_line(Vector2(u,y+off),Vector2(u,y+minf(501.,off+46)),hue,4.)
   draw_line(Vector2(u,y+257),Vector2(u-sign_x*52,y+257),hue,4.)
  txt(data[0].to_upper(),cx,y+300,28,WHITE,1,.08,329)
  var benefit=data[1]
  if id==31:benefit="Obtén "+game.cards[state.bonus_id if state.bonus_id>=0 else 7][0]
  txt(benefit,cx,y+330,20,Color("94ffae"),1,0,325)
  txt(price_text(id),cx,y+356,19,Color("ff8697"),1,0,326)
  var key=data[2][0]
  var before=metric(key,state.mods)
  var after=metric(key,state.previews[id])
  if key=="meal":after="%d PV"%ceili(maxf(1.,state.hp-4.))
  txt(before,cx-23,y+380,18,WHITE,2,0,130)
  txt(after,cx+23,y+380,18,WHITE,0,0,130)
  draw_line(Vector2(cx-12,y+374),Vector2(cx+10,y+374),VIOLET,2)
  poly([cx+5,y+369,cx+13,y+374,cx+5,y+379],VIOLET)
  var buddy=Mutations.partner(id)
  var fusion=""
  var hint=""
  if buddy>=0:
   for pair in Mutations.FUSIONS:
    if id!=pair[0] and id!=pair[1]:continue
    if state.perks[buddy] and not state.perks[id]:fusion=pair[2]
    elif not state.perks[buddy]:hint="Combina con "+game.cards[buddy][0]
    else:hint="Activa · "+pair[2]
  if id==31:
   hint=price_text(state.bonus_id if state.bonus_id>=0 else 7)
   hue=GOLD
  if fusion!="":
   panel(cx-165,y+387,330,29,Color("533b22"))
   txt("FUSIÓN  ·  "+fusion,cx,y+408,17,GOLD,1,.05,309)
  elif hint!="":txt(hint,cx,y+407,17,Color("ff8697") if id==31 else hue,1,0,321)
  elif data[4]>1:
   for j in data[4]:
    draw_rect(Rect2(cx-data[4]*17+j*34,y+399,30,6),hue if j<=state.perks[id] else Color("494761"))
  var label="FUSIONAR" if fusion!="" else "ELEGIR"
  if not mobile:label=str(i+1)+"    "+label
  panel(cx-155,y+424,310,57,WHITE if over else (GOLD if fusion!="" else hue))
  txt(label,cx,y+461,24,INK,1,.11)
 if state.rerolls>0:btn("reroll","CAMBIAR   ×"+str(state.rerolls),237,642,322,55,false,"",19)
 btn("pass",("" if mobile else "0    ")+"RECHAZAR   +%d BIOMASA"%PASS_REWARD,595 if state.rerolls>0 else 428,642,424,55,false,"",19)

func fusion_book():
 txt("FUSIONES",640,78,46,WHITE,1,.1)
 txt("Cada fusión reduce a la mitad los dos sacrificios. Tus mutaciones aparecen a color.",640,115,19,VIOLET,1)
 for j in Mutations.FUSIONS.size():
  var pair=Mutations.FUSIONS[j]
  var x=55+594*(j%2)
  var y=146+147*int(j/2)
  var c=GOLD if j in state.fusions else WHITE
  draw_rect(Rect2(x,y,574,130),Color("191530"))
  draw_rect(Rect2(x,y,4,130),c)
  for index in 2:
   var id=pair[index]
   var center=Vector2(x+44+80*index,y+65)
   mutation_art(id,center,65)
   if not state.perks[id]:draw_rect(Rect2(center-Vector2(33,33),Vector2(66,66)),Color(INK,.72))
   else:draw_rect(Rect2(center-Vector2(33,33),Vector2(66,66)),LIME,false,2)
  txt("+",x+84,y+71,18,c,1)
  txt(pair[2].to_upper(),x+173,y+38,23,c,0,.08,386)
  txt(game.cards[pair[0]][0]+" + "+game.cards[pair[1]][0],x+173,y+70,18,LIME,0,0,385)
  txt(pair[3],x+173,y+100,17,WHITE,0,0,385)
 btn("pause","VOLVER",490,608,300,66,true)

func modal():
 draw_rect(Rect2(0,0,1280,720),Color(INK,.83))
 if state.mode=="cards":mutation_cards()
 elif state.mode=="recipes":fusion_book()
 elif state.mode=="metrics":metrics_view()
 elif state.mode=="reactions":reaction_book()
 elif state.mode=="shop":
  txt("ÓRGANOS   /   "+str(state.mass)+" BIOMASA",640,128,38,VIOLET,1)
  for i in 5:
   var price=30+state.stats[i]*15
   txt(organs[i]+"   "+str(state.stats[i])+"/10",376,221+i*71,22)
   btn("buy"+str(i),"+"+("5" if i==0 else "3")+" %     /     "+str(price),665,186+i*71,244,49,state.mass>=price and state.stats[i]<10,"",19)
  btn("play","CONTINUAR",490,580,300,58,true)
 else:
  var paused=state.mode=="pause"
  txt("PAUSA" if paused else ("EXTRACCIÓN COMPLETA" if state.mode=="win" else "FIN DE LA EXPEDICIÓN"),640,232,59,LIME if state.mode!="lost" else PINK,1,.12)
  txt(timer(state.elapsed)+"      /      "+str(state.kills)+" BAJAS      /      "+str(state.score)+" PUNTOS",640,303,23,WHITE,1)
  btn("play" if paused else "again","CONTINUAR" if paused else "REINTENTAR",478,360,324,68,true)
  btn("home","MENÚ PRINCIPAL",478,447,324,61)
  if paused and state.planet!=4:
   btn("recipes","FUSIONES   %d / 6"%state.fusions.size(),132,529,324,61)
   btn("metrics","ESTADÍSTICAS",478,529,324,61)
   btn("reactions","REACCIONES",824,529,324,61)
   btn("impact","IMPACTO   %d %%"%int(state.impact_scale*100),478,611,324,57,false,"",18)
  audio_btn()
func _draw():
 buttons.clear()
 if state.mode in ["home","select","archive","help"]:
  space()
  match state.mode:
   "home":home()
   "select":selection()
   "archive":archive()
   "help":help()
 else:
  field_view()
  if state.mode=="play":hud()
  else:modal()

# Dirección de movimiento pedida por el teclado o por el stick táctil.
func input_move():
 var v=Vector2(Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),Input.get_axis("ui_up","ui_down")+int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
 if state.stick!=-1:v=(state.tip-state.anchor).limit_length(56)/56.
 return v

# Proyección 2,5D del mundo a la pantalla.
func project(r):
 var k=49./(1.-r.y*.02788)
 var x=r.x*k
 return Vector2(640+x,380+r.y*k*.694+x*x*.00016)+state.shake
func screen(p):
 return project(game.rel(p))
