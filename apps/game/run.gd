extends Node2D
const LIME=Color("ceff34")
const PINK=Color("ff378f")
const CYAN=Color("45ffeb")
const GOLD=Color("ffcf44")
const WHITE=Color("fffbea")
const INK=Color("0b0921")
const VIOLET=Color("b98aff")
const SIZE=52.
const Catalog=preload("res://data/catalog.gd")
var planets=Catalog.planet_names()
var species=Catalog.species_names()
var lives=Catalog.lives()
var missions=Catalog.missions()
var goals=Catalog.goals()
var props=Catalog.props()
const AttackArt=preload("res://attack_art.gd")
const Mutations=preload("res://mutations.gd")
var cards=Mutations.CARDS
# Fachada: mismas variables que antes, ahora guardadas en state (core/run_state.gd). Se quita en la spec run-composition.
const RunStateScript=preload("res://core/run_state.gd")
var state=RunStateScript.new()
var mode:
 get:return state.mode
 set(v):state.mode=v
var planet:
 get:return state.planet
 set(v):state.planet=v
var endless:
 get:return state.endless
 set(v):state.endless=v
var t:
 get:return state.t
 set(v):state.t=v
var elapsed:
 get:return state.elapsed
 set(v):state.elapsed=v
var pos:
 get:return state.pos
 set(v):state.pos=v
var heading:
 get:return state.heading
 set(v):state.heading=v
var move:
 get:return state.move
 set(v):state.move=v
var mobs:
 get:return state.mobs
 set(v):state.mobs=v
var bolts:
 get:return state.bolts
 set(v):state.bolts=v
var travel:
 get:return state.travel
 set(v):state.travel=v
var look:
 get:return state.look
 set(v):state.look=v
var leap_from:
 get:return state.leap_from
 set(v):state.leap_from=v
var items:
 get:return state.items
 set(v):state.items=v
var fx:
 get:return state.fx
 set(v):state.fx=v
var hazards:
 get:return state.hazards
 set(v):state.hazards=v
var decor:
 get:return state.decor
 set(v):state.decor=v
var marks:
 get:return state.marks
 set(v):state.marks=v
var host:
 get:return state.host
 set(v):state.host=v
var shell:
 get:return state.shell
 set(v):state.shell=v
var hp:
 get:return state.hp
 set(v):state.hp=v
var fuel:
 get:return state.fuel
 set(v):state.fuel=v
var pieces:
 get:return state.pieces
 set(v):state.pieces=v
var kills:
 get:return state.kills
 set(v):state.kills=v
var score:
 get:return state.score
 set(v):state.score=v
var mass:
 get:return state.mass
 set(v):state.mass=v
var level:
 get:return state.level
 set(v):state.level=v
var xp:
 get:return state.xp
 set(v):state.xp=v
var wave:
 get:return state.wave
 set(v):state.wave=v
var stats:
 get:return state.stats
 set(v):state.stats=v
var perks:
 get:return state.perks
 set(v):state.perks=v
var mods:
 get:return state.mods
 set(v):state.mods=v
var previews:
 get:return state.previews
 set(v):state.previews=v
var bonus_id:
 get:return state.bonus_id
 set(v):state.bonus_id=v
var host_base:
 get:return state.host_base
 set(v):state.host_base=v
var impact_scale:
 get:return state.impact_scale
 set(v):state.impact_scale=v
var hit_pause:
 get:return state.hit_pause
 set(v):state.hit_pause=v
var offer:
 get:return state.offer
 set(v):state.offer=v
var fusions:
 get:return state.fusions
 set(v):state.fusions=v
var zones:
 get:return state.zones
 set(v):state.zones=v
var missiles:
 get:return state.missiles
 set(v):state.missiles=v
var allies:
 get:return state.allies
 set(v):state.allies=v
var shield:
 get:return state.shield
 set(v):state.shield=v
var revived:
 get:return state.revived
 set(v):state.revived=v
var memory:
 get:return state.memory
 set(v):state.memory=v
var elite_host:
 get:return state.elite_host
 set(v):state.elite_host=v
var shell_max:
 get:return state.shell_max
 set(v):state.shell_max=v
var mutation_message:
 get:return state.mutation_message
 set(v):state.mutation_message=v
var mutation_time:
 get:return state.mutation_time
 set(v):state.mutation_time=v
var serial:
 get:return state.serial
 set(v):state.serial=v
var clocks:
 get:return state.clocks
 set(v):state.clocks=v
var target:
 get:return state.target
 set(v):state.target=v
var boss:
 get:return state.boss
 set(v):state.boss=v
var boss_world:
 get:return state.boss_world
 set(v):state.boss_world=v
var rerolls:
 get:return state.rerolls
 set(v):state.rerolls=v
var penalty:
 get:return state.penalty
 set(v):state.penalty=v
var defeated:
 get:return state.defeated
 set(v):state.defeated=v
var core:
 get:return state.core
 set(v):state.core=v
var shop:
 get:return state.shop
 set(v):state.shop=v
var combo:
 get:return state.combo
 set(v):state.combo=v
var best_combo:
 get:return state.best_combo
 set(v):state.best_combo=v
var reaction_id:
 get:return state.reaction_id
 set(v):state.reaction_id=v
var reaction_count:
 get:return state.reaction_count
 set(v):state.reaction_count=v
var critical_meter:
 get:return state.critical_meter
 set(v):state.critical_meter=v
const organs=["Vida","Ataque","Agilidad","Coraza","Simbiosis"]
const SPELL=[Color("ff36c1"),Color("ffd02a"),Color("43e6ff"),Color("ff542b")]
const PASS_REWARD=15
var notice=""
var profile=ConfigFile.new()
var sound=preload("res://sound.gd").new()
var stick=-1
var anchor=Vector2.ZERO
var tip=Vector2.ZERO
var shake=Vector2.ZERO
const ELEMENT={
 "bleed":Color("ff3457"),"poison":Color("93ed35"),"fire":Color("ff7425"),
 "shock":Color("57adff"),"ice":Color("95faff"),"infection":Color("c570ff"),
 "acid":Color("ffda42"),"weak":Color("9077ce"),"mutant":Color("ff68bf"),
 "whip":Color("ff83ce"),"critical":Color("ffeb85")
}
const REACTIONS=[
 ["Combustión tóxica","Veneno + fuego","Explosión en área","fire"],
 ["Fractura molecular","Hielo + electricidad","Rompe el hielo e inflige daño","ice"],
 ["Drenaje sanguíneo","Sangrado + vampirismo","Recupera 1 PV extra por baja","bleed"],
 ["Sobrecarga","Ácido + electricidad","Descarga en área","shock"],
 ["Asimilación","Infección + posesión","El huésped gana 20 % de resistencia","infection"],
 ["Sepsis","Veneno + sangrado","Duplica el daño de ambos estados","poison"],
 ["Quebrantamiento","Hielo + tentáculos","Gran impacto al romper el hielo","whip"]
]
const COMBO_WINDOW=4.
const STATUS_TIMERS=["ice","shock","weak","infection","acid","mutant","lock"]

func multiplier():
 if state.combo>=50:return 5.
 if state.combo>=35:return 3.
 if state.combo>=20:return 2.
 if state.combo>=10:return 1.5
 if state.combo>=5:return 1.2
 return 1.

func register_kill():
 state.combo+=1
 state.best_combo=maxi(state.combo,state.best_combo)
 state.clocks.combo=COMBO_WINDOW
 state.score+=roundi(10*multiplier())
 state.mass+=6
 if state.combo in [5,10,20,35,50]:
  state.mass+=roundi(5*multiplier())
  sound.play("fusion",-14)
  state.clocks.milestone=1.

func impact():
 if state.clocks.impact>0 or state.impact_scale<=0:return
 state.clocks.impact=.48
 state.hit_pause=.042*state.impact_scale
 state.clocks.rumble=maxf(.12,state.clocks.rumble)

func react(id,p):
 state.reaction_count+=1
 if state.clocks.reaction<1. or id==4:
  state.reaction_id=id
  state.clocks.reaction=1.4
 var c=ELEMENT[REACTIONS[id][3]]
 effect(p,c,"ring",1.9,.38)
 if id in [0,3]:
  effect(p,c,"burst",1.18,.3)
  for other in state.mobs.duplicate():
   if offset_between(p,other.p).length()<2.65:
    damage(other,8. if id==0 else 6.,.22,false,REACTIONS[id][3])
 if id in [0,1,6]:impact()

func apply_state(e,kind):
 if e.i==5 or e.h<=0:return
 match kind:
  "fire":e.fire=2.5
  "poison":e.poison=maxf(e.poison,2. if 0 in state.fusions else 1.)
  "shock":e.shock=.34
  "acid":e.acid=3.
  "ice":e.ice=2.5
  "infection":e.infection=3.
  "weak":e.weak=2.5
 if e.poison>0 and e.bleed>0 and not e.sepsis:
  e.sepsis=true
  react(5,e.p)
 if e.lock>0:return
 var id=-1
 if e.poison>0 and e.fire>0:id=0
 elif e.ice>0 and e.shock>0:id=1
 elif e.acid>0 and e.shock>0:id=3
 elif kind=="whip" and e.ice>0:id=6
 if id<0:return
 e.lock=1.
 if id==0:
  e.poison=0.
  e.fire=0.
  e.sepsis=false
 elif id==3:e.acid=0.
 else:e.ice=0.
 react(id,e.p)
 if id in [1,6]:damage(e,15. if id==1 else 12.,.3,false,"ice")

func status_tick():
 for e in state.mobs.duplicate():
  if e.bleed>0:
   damage(e,state.perks[9]*(2 if e.sepsis else 1),0.,false,"bleed")
   e.bleed-=.5
  if e.poison>0 and e.h>0:
   if 0 in state.fusions and e.poison>1.:
    var other=closest(e.p,2.8,[e])
    if not other.is_empty() and other.poison<=0:
     other.poison=e.poison-.5
     apply_state(other,"poison")
     effect(e.p,LIME,"ray",1.,.14,offset_between(e.p,other.p))
   damage(e,state.perks[11]*(4 if e.sepsis else 2),0.,false,"poison")
   e.poison-=.5
  if e.fire>0 and e.h>0:
   damage(e,1.5,0.,false,"fire")
   e.fire-=.5
  if e.poison<=0 or e.bleed<=0:e.sepsis=false

func death_view(e,kind):
 var key=kind
 if key not in ELEMENT:
  key="infection" if e.infection>0 else ("ice" if e.ice>0 else ("acid" if e.acid>0 else "bleed"))
 if e.infection>0 and e.i<4:
  for j in [-1,1]:
   if state.allies.size()>=6:break
   state.allies.append({"p":e.p+Vector2(j*.38,0),"unit":-1,"left":3.,"shot":.32,"side":j})
 if key=="critical" or e.i==4:impact()
 if e.i>=4:effect(e.p,GOLD,"burst",1.8)
 if e.i==5:return
 if state.fx.size()<95 and rel(e.p).length()<15.:
  effect(e.p,ELEMENT[key],"fall",1.,.48,rel(e.p).normalized())
  state.fx.back().style=key
  state.fx.back().unit=(state.boss_world if e.i==4 else state.planet)*5+e.i
  state.fx.back().flip=e.dir<0

func record(key):
 return profile.get_value("data",str(state.planet)+key,0)
func save(key,value):
 profile.set_value("data",str(state.planet)+key,value)
func start():
 state.elapsed=0.
 state.pos=Vector2(0,3)
 state.heading=Vector2.RIGHT
 state.look=1
 state.travel=0.
 for a in [state.bolts,state.mobs,state.items,state.fx,state.hazards,state.decor,state.marks,state.stats,state.perks,state.offer,state.fusions,state.zones,state.missiles,state.allies]:a.clear()
 state.shield=false
 state.revived=false
 state.elite_host=false
 state.serial=0
 state.memory=-1
 state.mutation_time=0.
 for i in 5:state.stats.append(0)
 for i in cards.size():state.perks.append(0)
 state.mods=Mutations.modifiers(state.perks,state.stats)
 state.hit_pause=0.
 state.impact_scale=profile.get_value("options","impact",1.)
 state.host=-1
 state.shell=0.
 state.hp=30.
 state.fuel=0
 state.pieces=0
 state.kills=0
 state.score=0
 state.combo=0
 state.best_combo=0
 state.reaction_id=-1
 state.reaction_count=0
 state.critical_meter=0
 state.wave=1
 state.level=1
 state.xp=0
 state.mass=0
 state.defeated=false
 state.core=state.planet!=0
 state.boss={}
 state.boss_world=state.planet
 state.rerolls=0
 state.penalty=0
 state.target={}
 state.clocks={"volley":.56,"fire":0.,"shot":.15,"attack":0.,"immune":1.,"dash":0.,"boost":0.,"possess":0.,"spawn":0.,"notice":0.,"storm":4.,"hurt":0.,"jump":0.,"regen":5.,"whip":1.,"rest":0.,"escape":0.,"rumble":0.}
 for key in ["chain","cloak","slow","memory","echo","clone","copy","shield","elite","electric","laser","missile","swarm","vortex","blood","status","impact","combo","reaction","milestone"]:
  state.clocks[key]=0.
 state.mode="play"
 stick=-1
 for i in 237:
  var p=Vector2(randf_range(-26,26),randf_range(-26,26))
  if p.length()<3.5 or p.distance_to(state.pos)<4.:continue
  var idx=randi()%props[state.planet].size()
  state.decor.append({"p":p,"id":"a"+props[state.planet][idx],"s":randf_range(2.35,3.7) if idx<4 else randf_range(.62,1.95)})
 if state.planet<4:
  if not state.endless:
   for i in 3:
    var p=Vector2.RIGHT.rotated(-.35+i*TAU/3)*(10+i*4)
    state.marks.append({"p":p,"i":i})
    if state.planet==3:spawn(i,p,true)
   if state.planet==0:spawn(5,Vector2(-10,-10))
  for i in (60 if state.endless else 23):
   spawn(i%4,Vector2.RIGHT.rotated(i*2.4)*randf_range(6.,20.))
  spawn(0,state.pos+Vector2(3.6,1.6))
  spawn(1,state.pos+Vector2(-4,-3))
  for i in 42:
   drop(Vector2(randf_range(-25,25),randf_range(-25,25)),2)
  say("Debilita y posee al rival marcado" if state.planet!=2 or state.endless else "El mamut llegará en 90 s")
 if sound.enabled:sound.music.play()
func rel(p):
 return (p-state.pos+Vector2.ONE*26.).posmod(SIZE)-Vector2.ONE*26.
func project(r):
 var k=49./(1.-r.y*.02788)
 var x=r.x*k
 return Vector2(640+x,380+r.y*k*.694+x*x*.00016)+shake
func screen(p):
 return project(rel(p))
func maxhp():
 return state.mods.life
func need():
 return 4+state.level*2
func ready_ship():
 return state.defeated and state.core and state.pieces==3 and state.fuel>=goals[state.planet]
func say(s):
 notice=s
 state.clocks.notice=2.6
func spawn(i,p,thief=false):
 var life=80 if i==5 else lives[state.boss_world if i==4 else state.planet][i]
 if state.endless and i<4:life*=1.+.12*(state.wave-1+state.penalty)
 var e={"cast":0.,"recoil":0.,"walk":randf(),"moving":true,"i":i,"p":p,"h":float(life),"cap":life,"thief":thief,"wait":randf_range(2.4,6.5),"flash":0.,"charge":0.,"aim":Vector2.ZERO,"seed":randf()*9.,"dir":-1}
 for key in ["bleed","poison","ice","shock","fire","weak","infection","acid","mutant","lock"]:e[key]=0.
 e.sepsis=false
 e.elite=false
 if i<4 and not thief:
  state.serial+=1
  if state.serial%11==0:
   e.elite=true
   e.cap*=1.5
   e.h=e.cap
 state.mobs.append(e)
 if i<4:save("seen"+str(i),1)
 if i==4:
  state.boss=e
  e.wait=1.
  profile.set_value("data",str(state.boss_world)+"seen4",1)
  state.clocks.escape=90.
  say(species[state.boss_world][4].to_upper())
  sound.play("boom")
func drop(p,i):
 state.items.append({"p":p,"i":i})
func effect(p,c,kind="burst",s=1.,dur=.34,v=Vector2.ZERO):
 if state.fx.size()>=110:state.fx.pop_front()
 state.fx.append({"p":p,"c":c,"k":kind,"s":s,"d":dur,"left":dur,"v":v})
func damage(e,n,push=0.,direct=true,kind=""):
 if e.h<=0:return
 if direct and e.i!=5:
  if state.perks[9]:e.bleed=4.
  if state.perks[31] and e.i<4:e.mutant=2.
  if state.perks[6] and kind=="shot":e.infection=3.
  apply_state(e,kind)
  if e.h<=0:return
  if kind=="shot":
   state.critical_meter+=1
   if state.critical_meter%8==0:
    n*=1.5
    kind="critical"
    effect(e.p,GOLD,"¡CRÍTICO!",1.,.55,Vector2(0,-2.6))
    impact()
 n*=state.mods.power*(1.2 if e.acid>0 else 1.)
 if e.i==4:n=90.*n/(90.+n*2.)
 e.h-=n
 if state.perks[12] and e.i<4 and not e.thief and not e.elite and e.h>0 and e.h<e.cap*.15:
  effect(e.p,PINK,"fang",1.,.24)
  e.h=0.
 if e.i==4 and state.planet==2 and not state.endless and state.pieces<3:e.h=maxf(e.h,e.cap*.15)
 if e.i<4 and not e.thief:e.p+=rel(e.p).normalized()*push
 e.flash=.1
 if direct and state.fx.size()<90:effect(e.p,WHITE,str(roundi(n)),.8,.52,Vector2(randf_range(-1.,1.),-2))
 if e.h>0:return
 state.mobs.erase(e)
 death_view(e,kind)
 sound.play("boom" if e.i>=4 else "hit",-11)
 if e.i==5:
  state.core=true
  say("Núcleo destruido")
  return
 if e.thief:
  state.pieces+=1
  say("Pieza recuperada")
 state.kills+=1
 if state.perks[16]:
  if e.bleed>0:react(2,e.p)
  state.hp=minf(maxhp(),state.hp+state.perks[16]+int(e.bleed>0))
  effect(e.p,PINK,"drain",1.,.35,rel(e.p)*-1.)
  if 3 in state.fusions:state.clocks.blood=4.
 if state.perks[11]:zone(e.p,"spore",2.2,3.)
 state.fuel+=2
 register_kill()
 var key=str(state.boss_world if e.i==4 else state.planet)+"kills"+str(e.i)
 profile.set_value("data",key,profile.get_value("data",key,0)+1)
 drop(e.p,0)
 if randf()<.15:drop(e.p,1)
 if e.i==4:
  state.boss={}
  state.defeated=true
  state.score+=500
  if state.endless:state.rerolls+=1
  state.clocks.rest=15. if state.endless else 0.
  state.xp+=need()
  say("¡Jefe abatido!   +500")
func hurt(n):
 if state.clocks.immune>0:return
 if state.shield:
  state.shield=false
  state.clocks.shield=10.
  state.clocks.immune=.72
  effect(state.pos,CYAN,"burst",1.4)
  return
 state.clocks.immune=.72
 state.clocks.hurt=.3
 state.clocks.rumble=.18
 sound.play("hit")
 n*=state.mods.taken
 if state.host>=0:
  state.shell-=n
 else:state.hp-=n
 state.hp=maxf(0.,state.hp)
 if state.hp<=0 and state.perks[17] and not state.revived:
  state.revived=true
  state.hp=maxhp()*.5
  state.clocks.immune=2.
  effect(state.pos,GOLD,"burst",2.)
  say("Muda de piel   /   Segunda vida")
 elif state.hp<=0:finish(false)
func finish(ok):
 state.mode="win" if ok else "lost"
 sound.music.stop()
 sound.play("leap" if ok else "boom")
 if state.endless:save("best",maxi(state.score,record("best")))
 if ok:save("won",1)
 profile.save("user://parasite.cfg")
func possess():
 if state.mode!="play":return
 if state.target.is_empty() or not state.mobs.has(state.target) or (state.host>=0 and state.shell>state.shell_max*.4 and state.clocks.chain<=0):
  say(("Busca un rival al 90 % de vida o menos" if state.perks[21] else "Busca un rival al 75 % de vida o menos") if state.host<0 or state.clocks.chain>0 else "Cambia de cuerpo al 40 % de vida")
  return
 var e=state.target
 var chained=state.clocks.chain>0
 state.mobs.erase(e)
 if state.host>=0:abandon()
 state.leap_from=state.pos
 state.travel=e.walk
 state.host=e.i
 state.host_base=e.cap
 if e.infection>0:
  state.host_base*=1.2
  react(4,e.p)
 state.shell_max=state.host_base*state.mods.shell
 state.shell=state.shell_max
 state.elite_host=e.elite
 state.clocks.elite=8. if state.elite_host else 0.
 if state.perks[29]:
  state.clocks.slow=3.
  for enemy in state.mobs.duplicate():
   if offset_between(enemy.p,e.p).length()<6.:apply_state(enemy,"ice")
  effect(e.p,CYAN,"ring",6.,.65)
 save("host"+str(state.host),1)
 effect(state.pos,CYAN,"ray",2.,.28,rel(e.p))
 state.pos+=rel(e.p)
 state.target={}
 state.clocks.chain=2. if state.perks[20] and not chained and not state.elite_host else 0.
 state.clocks.possess=0. if state.clocks.chain>0 else (10. if state.endless else .45)
 if state.elite_host:state.clocks.possess+=state.mods.elite
 state.clocks.jump=.4
 state.clocks.immune=1.
 state.clocks.attack=0.
 sound.play("leap")
 effect(state.pos,CYAN,"burst",2.)
 say("Posesión  /  "+species[state.planet][state.host])
func dash():
 if state.mode!="play" or state.clocks.dash>0:return
 state.clocks.dash=state.mods.dash
 state.clocks.boost=.18
 if state.perks[19]:state.clocks.cloak=2.
 state.clocks.immune=maxf(state.clocks.immune,.34)
 effect(state.pos,LIME,"burst",.85)
 sound.play("shot")
func upgrade():
 state.mode="cards"
 stick=-1
 state.offer=[]
 for slot in 3:
  var id=Mutations.draw(state.perks,state.offer)
  if id<0:break
  state.offer.append(id)
 state.bonus_id=Mutations.draw(state.perks,[7,31]) if 31 in state.offer else -1
 update_previews()
 sound.play("leap")

func update_previews():
 state.previews.clear()
 for id in cards.size():
  var next=state.perks.duplicate()
  next[id]+=1
  if id==31 and state.bonus_id>=0:next[state.bonus_id]+=1
  state.previews.append(Mutations.modifiers(next,state.stats))

func decline():
 if state.mode!="cards":return
 state.mass+=PASS_REWARD
 state.mode="play"
 say("Sin mutación   /   +%d de biomasa"%PASS_REWARD)
 sound.play("pick")

func refresh_stats():
 state.mods=Mutations.modifiers(state.perks,state.stats)
 state.hp=minf(state.hp,maxhp())
 if state.host>=0:
  var fraction=state.shell/state.shell_max
  state.shell_max=state.host_base*state.mods.shell
  state.shell=state.shell_max*fraction

func grant(k):
 state.perks[k]+=1
 refresh_stats()
 if state.mode=="cards":update_previews()
 if k==7:
  state.mass+=60
  state.hp=maxf(1.,state.hp-4.)
 if k==18:state.shield=true
 if k==30:state.clocks.copy=0.
 for index in Mutations.FUSIONS.size():
  var pair=Mutations.FUSIONS[index]
  if index not in state.fusions and state.perks[pair[0]] and state.perks[pair[1]]:
   state.fusions.append(index)
   state.mutation_message="FUSIÓN   /   "+pair[2]
   effect(state.pos,GOLD,"burst",1.8)
   sound.play("fusion")
func choose(i):
 if state.mode!="cards" or i<0 or i>=state.offer.size():return
 var k=state.offer[i]
 state.mode="play"
 state.mutation_message=cards[k][0]
 grant(k)
 if k==31:
  var bonus=state.bonus_id if state.bonus_id>=0 else 7
  grant(bonus)
  state.mutation_message=cards[bonus][0]+"   •   "+state.mutation_message
 state.mutation_time=3.
 if k!=7 and not (k==31 and state.bonus_id<0):state.hp=minf(maxhp(),state.hp+3.)
 state.mode="play"
func buy(i):
 var price=30+state.stats[i]*15
 if state.stats[i]<10 and state.mass>=price:
  state.mass-=price
  var previous=maxhp()
  state.stats[i]+=1
  refresh_stats()
  state.hp+=maxhp()-previous
  sound.play("pick")
func danger(p,r,delay,kind=0):
 state.hazards.append({"kind":kind,"p":p,"r":r,"left":delay,"d":delay})
func show_volley(origin,enemy,slot,count,clone=false):
 var delta=offset_between(origin,enemy.p)
 var kind=AttackArt.SPINE if state.perks[1] else AttackArt.DART
 if slot==0 and state.perks[3]:kind=AttackArt.ACID
 if clone and kind==AttackArt.ACID:kind=AttackArt.SPINE if state.perks[1] else AttackArt.DART
 var tint=Color(.8,.62,1.,.72) if clone else Color.WHITE
 var duration=AttackArt.FLIGHT+(AttackArt.BURST if kind==AttackArt.ACID else AttackArt.HIT)
 effect(origin,tint,"salvo",kind,duration,delta)
 var spread=slot-(count-1)*.5
 state.fx.back().bend=spread*minf(35.,96./count)

func strike(e,power,color,slot=0,count=1):
 if color!=CYAN and (state.perks[0] or state.perks[1] or state.perks[3]):show_volley(state.pos,e,slot,count)
 else:effect(state.pos,color,"ray",1.,.13,rel(e.p))
 damage(e,power,.12,true,"host" if color==CYAN else "shot")
func sweep(radius,power,color):
 if color!=PINK:effect(state.pos,color,"ring",radius)
 for e in state.mobs.duplicate():
  if rel(e.p).length()<radius:damage(e,power,1.25,true,"whip" if color==PINK else "host")
# A cast locks on before release. A dodge never redirects a spell.
func launch(e):
 var world=state.boss_world if e.i==4 else state.planet
 var count=5 if e.i==4 else (3 if e.i==2 else 1)
 var speed=[7.8,9.,8.5,7.2][world]
 for index in count:
  var dir=e.aim.rotated((index-(count-1)*.5)*.25)
  state.bolts.append({"world":world,"p":e.p+dir*.48,"dir":dir,"speed":speed,"life":1.72,"age":0.,"boss":e.i==4,"strength":.65 if e.weak>0 else 1.})
 e.recoil=.18
 effect(e.p,SPELL[world],"ring",.75,.22)
 sound.play("spell",-13)
func advance_spells(dt):
 for b in state.bolts.duplicate():
  b.life-=dt
  b.age+=dt
  b.p+=b.dir*b.speed*dt
  var hit=rel(b.p).length()<(.73 if b.boss else .57)
  if hit or b.life<=0.:
   state.bolts.erase(b)
   effect(b.p,SPELL[b.world],"burst",.64 if hit else .34,.2)
   if hit and state.clocks.boost<=0:hurt((6 if b.boss else 3)*b.strength)
# Only powered movement advances the feet. Separation and knockback are slides.
func walk_enemy(e,delta):
 e.p+=delta
 var distance=delta.length()
 e.moving=distance>.0001
 if not e.moving:return
 if absf(delta.x)>.045*distance:e.dir=1 if delta.x>0 else -1
 var stride=[1.02,.95,1.24,1.14,2.18][e.i]
 e.walk=fposmod(e.walk+distance/stride,1.)
func offset_between(a,b):
 return (b-a+Vector2.ONE*26.).posmod(SIZE)-Vector2.ONE*26.

func zone(p,kind,r,duration):
 if state.zones.size()>=20:
  for old in state.zones:
   if old.kind=="spore":
    state.zones.erase(old)
    break
 state.zones.append({"p":p,"kind":kind,"radius":r,"left":duration,"pulse":0.})

func abandon():
 if state.perks[23]:
  state.memory=state.host
  state.clocks.memory=6.
 if state.perks[25]:
  if state.allies.size()>=4:state.allies.pop_front()
  state.allies.append({"p":state.pos,"unit":state.host,"left":8.,"shot":0.})
 if state.perks[22]:
  blast(state.pos,3.6,22.)
  if 5 in state.fusions:zone(state.pos,"aftershock",3.6,.72)
 state.host=-1
 state.elite_host=false

func blast(p,r,n):
 effect(p,Color("ff6b26"),"burst",r*.68,.42)
 sound.play("boom",-13)
 for e in state.mobs.duplicate():
  if offset_between(p,e.p).length()<r:damage(e,n,.5,true,"fire")

func closest(p,r,skip=[]):
 var found={}
 var limit=r*r
 for e in state.mobs:
  if e in skip:continue
  var d=offset_between(p,e.p).length_squared()
  if d<limit:
   found=e
   limit=d
 return found

func lightning(origin,n):
 var hit=[]
 for j in 4:
  var e=closest(origin,6. if j==0 else 4.5,hit)
  if e.is_empty():break
  hit.append(e)
  effect(origin,CYAN,"arc",1.,.27,offset_between(origin,e.p))
  origin=e.p
  damage(e,n,0.,true,"shock")
 if not hit.is_empty():sound.play("spark",-16)

func pierce(origin,direction,length,width,n,c,skip={}):
 var axis=direction.normalized() if direction.length_squared()>.001 else state.heading
 if c!=GOLD:effect(origin,c,"beam",width,.2,axis*length)
 else:effect(origin,c,"piercing",width,.21,axis*length)
 for e in state.mobs.duplicate():
  if e==skip:continue
  var delta=offset_between(origin,e.p)
  if delta.dot(axis)>0. and delta.dot(axis)<length and absf(delta.cross(axis))<width:
   damage(e,n,0.,true,"fire" if c!=GOLD else "shot")

func swarm_size():
 return state.perks[27]*2+(4 if 4 in state.fusions and state.clocks.clone>0 else 0)
func brood_point(j):
 return state.pos+Vector2.RIGHT.rotated(state.elapsed*2.4+TAU*j/maxi(1,swarm_size()))*(1.55+.23*sin(state.elapsed*5.+j))
func clone_point():
 return state.pos+Vector2(-1.55*state.look,-.65)

func process_mutations(dt):
 state.mutation_time=maxf(0.,state.mutation_time-dt)
 if state.perks[18] and state.clocks.shield<=0:state.shield=true
 if state.perks[30] and state.clocks.copy<=0:
  state.clocks.copy=12.
  state.clocks.clone=5.
  effect(clone_point(),VIOLET,"burst")
 if 3 in state.fusions and state.clocks.blood>0:state.clocks.regen=maxf(0.,state.clocks.regen-2.*dt)
 for a in state.allies.duplicate():
  a.left-=dt
  if a.left<=0:
   state.allies.erase(a)
   continue
  var delta=offset_between(a.p,state.pos+Vector2.RIGHT.rotated(state.elapsed+a.unit*2.+a.get("side",0))*2.3)
  a.p+=delta.limit_length(dt*6.)
  a.shot-=dt
  if a.shot<=0:
   a.shot=.72
   var victim=closest(a.p,7.)
   if not victim.is_empty():
    effect(a.p,CYAN,"ray",1.,.17,offset_between(a.p,victim.p))
    damage(victim,3. if a.unit<0 else 7.)
 for m in state.missiles.duplicate():
  m.left-=dt
  if m.target.h<=0 or not state.mobs.has(m.target):m.target=closest(m.p,9.)
  if m.target.is_empty() or m.left<=0:
   state.missiles.erase(m)
   continue
  var delta=offset_between(m.p,m.target.p)
  m.dir=m.dir.lerp(delta.normalized(),minf(1.,dt*10.)).normalized()
  m.p+=m.dir*dt*11.
  if delta.length()<.65:
   state.missiles.erase(m)
   effect(m.p,PINK,"burst",.95)
   damage(m.target,10.*state.perks[14],0.,true,"fire")
 for z in state.zones.duplicate():
  z.left-=dt
  if z.left<=0:
   state.zones.erase(z)
   continue
  z.pulse-=dt
  if z.kind=="aftershock":
   if z.left<=.48 and z.pulse<=0:
    z.pulse=.28
    blast(z.p,z.radius,12.)
   continue
  if z.kind=="spore" and z.pulse>0:continue
  z.pulse=.5
  for e in state.mobs.duplicate():
   var delta=offset_between(e.p,z.p)
   if delta.length()>z.radius:continue
   if z.kind=="spore":
    apply_state(e,"poison")
   elif e.i<4 and not e.thief:
    e.weak=2.5
    e.p+=delta.limit_length(5.5*dt)
 if state.clocks.status<=0:
  state.clocks.status=.5
  status_tick()

func special_attacks(near,power):
 if state.perks[10] and state.clocks.electric<=0:
  lightning(state.pos,6.*power*state.perks[10])
  state.clocks.electric=2.
 if state.perks[13] and state.clocks.laser<=0:
  pierce(state.pos,rel(near[0].p),12.,.78,18.*power*state.perks[13],Color("ff5935"))
  sound.play("spark",-11)
  state.clocks.laser=3.
 if state.perks[14] and state.clocks.missile<=0:
  for j in 2:
   state.missiles.append({"p":state.pos,"target":near[j%near.size()],"dir":state.heading.rotated(-1.35+j*2.7),"left":2.})
  state.clocks.missile=3.
 if state.perks[27] and state.clocks.swarm<=0:
  for j in swarm_size():
   var p=brood_point(j)
   var enemy=near[j%near.size()]
   if enemy.h>0:
    effect(p,GOLD,"ray",1.,.115,offset_between(p,enemy.p))
    damage(enemy,2.5*power,0.,true,"infection")
  state.clocks.swarm=.95
 if state.perks[28] and state.clocks.vortex<=0:
  zone(near[0].p,"vortex",4.8,2.5)
  state.clocks.vortex=7.

func host_attack(unit,near,power):
 if (state.planet*4+unit) in [2,3,5,6,8,9,10]:
  if rel(near[0].p).length()<4.5:sweep(4.6,14.*power,CYAN)
  else:return false
 else:
  var count=3 if state.planet==3 or unit==3 else (2 if state.planet==1 else 1)
  for j in count:strike(near[j%near.size()],(9. if count==1 else 5.)*power,CYAN)
 return true

func combat(dt):
 if state.clocks.slow>0:dt*=.45
 var near=[]
 var best=INF
 state.target={}
 var grid={}
 var can=state.clocks.possess<=0 and (state.host<0 or state.clocks.chain>0 or state.shell<=state.shell_max*.4)
 for e in state.mobs.duplicate():
  var r=rel(e.p)
  var d=r.length()
  var i=e.i
  if d<state.mods.range:near.append(e)
  var threshold=.4 if e.elite else minf(1.,(.9 if state.perks[21] else .75)+(.12 if e.infection>0 else 0.))
  if can and i<4 and not e.thief and (not e.elite or state.perks[26]) and d<=5.*(1.+state.perks[6]*.4+state.stats[4]*.03) and e.h<=e.cap*threshold:
   var priority=d-state.heading.dot(r.normalized())*.85
   if priority<best:
    state.target=e
    best=priority
  e.flash-=dt
  if i==5:continue
  e.moving=false
  if e.shock>0 and i<4:continue
  e.recoil=maxf(0.,e.recoil-dt)
  if e.cast>0:
   e.cast=maxf(0.,e.cast-dt)
   if e.cast==0:launch(e)
   continue
  if state.clocks.cloak>0 and e.charge<=0:continue
  if not e.thief and e.charge<=0 and absf(r.x)>.22:e.dir=-1 if r.x>0 else 1
  e.wait-=dt
  var big=i==4
  var speed=[2.15,1.22,1.72,1.55,2.35][i]*(1.+minf(.95,state.elapsed*.0018))
  if e.ice>0:speed*=.75 if big else .4
  if e.thief:
   if d<7:
    walk_enemy(e,r.normalized()*dt*(1.1 if e.ice>0 else 2.75))
   continue
  if not big and state.clocks.volley<=0 and e.charge<=0 and d>4. and d<9.5 and e.wait<5.4 and state.bolts.size()<10:
   e.cast=.62
   e.aim=-r.normalized()
   e.wait=randf_range(6.,8.)
   state.clocks.volley=maxf(.68,1.22-state.elapsed*.003)
   continue
  if d<15. and not big and e.charge<=0:
   var cell=Vector2i((r/1.4).floor())
   for offset in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
    if grid.has(cell+offset):
     var diff=r-grid[cell+offset]
     var space=1.36-diff.length()
     if space>0:e.p+=diff.normalized()*space*minf(.5,dt*6.)
   grid[cell]=r
  if big and state.planet==2 and not state.endless and d<3.:smash(e.p)
  if e.charge>0:
   if absf(e.aim.x)>.045:e.dir=1 if e.aim.x>0 else -1
   e.charge-=dt
   if e.charge<.42:
    e.p+=e.aim*dt*18.
    if big and state.planet==2 and not state.endless:smash(e.p)
  elif d<6 and e.wait<=0 and state.planet*4+i in [5,6,9,10,13,14,15] and not big:
   e.wait=5.+randf()*3.
   danger(state.pos,1.32,1.18)
  elif d<8 and e.wait<=0 and (big or state.planet*4+i in [3,4,8,11,12]):
   e.wait=3.2 if big else 5.
   if big:
    e.aim=-r.normalized()
    launch(e)
   if big and state.boss_world<=1:
    if state.boss_world==0:
     for j in [-1,0,1]:danger(state.pos+Vector2(j*2.7,0).rotated(state.elapsed),1.85,1.1,2)
    else:
     for j in 5:danger(state.pos+r.normalized()*(j-2)*2.,1.55,.85+j*.19,3)
   elif big and state.boss_world==2 and d<3.4:
    danger(e.p,3.7,.92,4)
    if not state.endless:smash(e.p)
   elif big and state.boss_world==3 and d>5.5:
    for j in 6:danger(state.pos+Vector2.RIGHT.rotated(j*TAU/6.)*2.75,1.5,1.05)
    danger(state.pos,1.55,1.4)
   else:
    e.aim=-r.normalized()
    e.charge=1.22
  elif d>.68:
   walk_enemy(e,-r.normalized().rotated(sin(state.elapsed*(8. if e.mutant>0 else 2.)+e.seed)*(1.18 if e.mutant>0 else .19))*dt*speed)
  if d<(1.45 if big else .8):hurt((8 if big else 3+i*.65)*(.65 if e.weak>0 else 1.))
 if near.is_empty() or state.mode!="play":return
 near.sort_custom(func(a,b):return rel(a.p).length_squared()<rel(b.p).length_squared())
 var power=1.+.04*(state.level-1)
 if state.clocks.shot<=0:
  state.clocks.shot=.8/state.mods.rate
  state.clocks.fire=.18
  sound.play("spines" if state.perks[1] else "shot",-13)
  var volley=power*state.mods.shot
  var count=1+state.perks[1]+int(state.stats[1]/2)
  for j in count:
   var e=near[j%near.size()]
   if state.clocks.clone>0:
    show_volley(clone_point(),e,j,count,true)
    damage(e,(3. if j==0 else 5.)*volley)
   if 2 in state.fusions:pierce(state.pos,rel(e.p),10.,.38,3.*volley,GOLD,e)
   if e.i==4 and j>0 and near.size()==1:
    strike(e,2.*volley,GOLD,j,count)
    continue
   strike(e,(3. if j==0 else 7.)*volley,LIME if j==0 else GOLD,j,count)
   if state.perks[3]>0 and j==0:
    sound.play("acid",-16)
    for a in near:
     if offset_between(a.p,e.p).length()<1.7:
      if 0 in state.fusions:a.poison=3.
      damage(a,state.perks[3]*4.,0.,true,"acid")
 if state.perks[2]>0 and state.clocks.whip<=0:
  sweep(3.4,10.*state.perks[2]*power,PINK)
  effect(state.pos,PINK,"whip",3.4,AttackArt.SWEEP)
  sound.play("lash",-12)
  if 1 in state.fusions:lightning(state.pos,8.*power)
  state.clocks.whip=1.7
 if state.host>=0 and state.clocks.attack<=0:
  if host_attack(state.host,near,power*state.mods.host*(1.6 if state.elite_host else 1.)):state.clocks.attack=.48/(1.+state.perks[0]*.12)
 if state.clocks.memory>0 and state.clocks.echo<=0:
  if host_attack(state.memory,near,power*.6):state.clocks.echo=.58
 special_attacks(near,power)
func smash(p):
 for m in state.marks.duplicate():
  if rel(m.p).distance_to(rel(p))<2.65:
   state.marks.erase(m)
   state.pieces+=1
   effect(m.p,GOLD,"burst",2.)
   sound.play("boom")
func tick(dt):
 state.elapsed+=dt
 var had_chain=state.clocks.chain>0
 for key in state.clocks:state.clocks[key]=maxf(0.,state.clocks[key]-dt)
 if state.clocks.combo<=0:state.combo=0
 if state.endless and had_chain and state.clocks.chain<=0:state.clocks.possess=8.
 shake=Vector2(randf_range(-1,1),randf_range(-1,1))*state.clocks.rumble*25.*state.impact_scale
 state.move=Vector2(Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),Input.get_axis("ui_up","ui_down")+int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
 if stick!=-1:state.move=(tip-anchor).limit_length(56)/56.
 if state.move.length()>.1 and state.clocks.boost<=0:state.heading=state.move.normalized()
 if absf(state.heading.x)>.05:state.look=1 if state.heading.x>0 else -1
 var previous=state.pos
 if state.clocks.boost>0:
  effect(state.pos,LIME,"ring",.6,.16)
  state.pos+=state.heading*dt*20.
  if state.perks[19]:
   for enemy in state.mobs.duplicate():
    if rel(enemy.p).length()<2.35 and enemy.ice<2.:apply_state(enemy,"ice")
 else:state.pos+=state.move*dt*5.35*state.mods.speed
 if state.clocks.boost<=0:
  var stride=2.55 if state.host<0 else 1.58
  state.travel=fposmod(state.travel+state.pos.distance_to(previous)/stride,1.)
 for a in state.fx.duplicate():
  a.left-=dt
  if a.left<=0:state.fx.erase(a)
 if state.planet==4:return
 if state.host>=0:
  state.shell-=dt*state.shell_max*.042*state.mods.decay/state.mods.duration
  if state.shell<=0 or (state.elite_host and state.clocks.elite<=0):
   abandon()
   state.clocks.chain=0.
   state.clocks.immune=1.4
   state.pos-=state.heading*1.35
   effect(state.pos,PINK,"burst",1.45)
   say("¡Expulsado! Busca otro cuerpo")
 for e in state.mobs:
  for key in STATUS_TIMERS:
   if e[key]>0:e[key]=maxf(0.,e[key]-dt)
 process_mutations(dt)
 if state.clocks.regen<=0:
  state.clocks.regen=5.
  state.hp=minf(maxhp(),state.hp+state.perks[4]*2.)
 if state.endless:
  var n=1+int(state.elapsed/60)
  if state.wave<n:
   state.wave=n
   say("Oleada "+str(state.wave))
   if state.wave%5==0:
    for j in int(state.mobs.size()/2):state.mobs.pop_back()
    state.boss_world=(int(state.wave/5)-1)%3
    spawn(4,state.pos+Vector2(0,-9))
  if not state.boss.is_empty() and state.clocks.escape<=0:
   state.mobs.erase(state.boss)
   state.boss={}
   state.penalty+=1
   say("El jefe escapó • Horda reforzada")
 elif state.elapsed>=90 and state.boss.is_empty() and not state.defeated:
  spawn(4,state.pos+Vector2(0,-9))
 if state.clocks.spawn<=0 and state.clocks.rest<=0:
  state.clocks.spawn=.44 if state.endless else .85
  var cap=mini(400,50+10*state.wave) if state.endless else mini(48,22+int(state.elapsed/5))
  if state.endless and not state.boss.is_empty():cap=int(cap/2)
  if state.mobs.size()<cap:spawn(randi()%4,state.pos+Vector2.RIGHT.rotated(randf()*TAU)*13.)
 for m in state.marks.duplicate():
  if state.planet==0 or (state.planet==1 and m.i<2):
   if rel(m.p).length()<1.45:
    state.marks.erase(m)
    state.pieces+=1
    sound.play("pick")
    effect(m.p,GOLD,"burst")
    say("Pieza recuperada")
 if state.planet==1 and state.clocks.storm<=0:
  danger(state.pos,2.1,1.35,1)
  state.clocks.storm=5.
 for h in state.hazards.duplicate():
  h.left-=dt
  if h.left<=0:
   state.hazards.erase(h)
   if h.kind==1:effect(h.p,CYAN,"bolt",1.,.37)
   if h.kind==2:danger(h.p,h.r*.9,1.8,5)
   effect(h.p,PINK,"burst",h.r)
   if rel(h.p).length()<h.r:hurt(7)
   for m in state.marks.duplicate():
    if h.kind==1 and state.planet==1 and m.i==2 and rel(h.p).distance_to(rel(m.p))<2.7:
     state.marks.erase(m)
     state.pieces+=1
     say("Giroscopio liberado")
 for a in state.items.duplicate():
  var r=rel(a.p)
  if r.length()<3.3+state.perks[5]*1.6:
   a.p-=r.normalized()*dt*12.
   if r.length()<.68:
    state.items.erase(a)
    sound.play("pick",-14)
    if a.i==0:state.xp+=3
    if a.i==1:state.hp=minf(maxhp(),state.hp+7.*state.mods.pickup)
    if a.i==2:
     state.fuel+=4
     state.mass+=5
     state.xp+=1
 advance_spells(dt*.45 if state.clocks.slow>0 else dt)
 if state.mode!="play":return
 combat(dt)
 if state.mode!="play":return
 if not state.target.is_empty() and state.target.h<=0:state.target={}
 if state.xp>=need():
  state.xp-=need()
  state.level+=1
  upgrade()
 elif not state.endless and ready_ship() and rel(Vector2.ZERO).length()<2.:finish(true)
