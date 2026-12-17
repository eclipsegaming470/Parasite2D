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
const MenuViewScript=preload("res://view/menu_view.gd")
var menu_view=MenuViewScript.new(self)
const HudViewScript=preload("res://view/hud_view.gd")
var hud_view=HudViewScript.new(self)
const ModalViewScript=preload("res://view/modal_view.gd")
var modal_view=ModalViewScript.new(self)
const FieldViewScript=preload("res://view/field_view.gd")
var field_view=FieldViewScript.new(self)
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
func bar(x,y,w,h,frac,c):
 draw_rect(Rect2(x-2,y-2,w+4,h+4),INK)
 draw_rect(Rect2(x,y,w,h),Color("483659"))
 if frac>0:draw_rect(Rect2(x,y,w*minf(1.,frac),h),c)
func timer(a):
 return "%02d:%02d"%[int(a)/60,int(a)%60]
func _draw():
 buttons.clear()
 if state.mode in ["home","select","archive","help"]:
  menu_view.space()
  match state.mode:
   "home":menu_view.home()
   "select":menu_view.selection()
   "archive":menu_view.archive()
   "help":menu_view.help()
 else:
  field_view.field_view()
  if state.mode=="play":hud_view.hud()
  else:modal_view.modal()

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
