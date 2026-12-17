extends Node2D
const Palette=preload("res://core/palette.gd")
const LIME=Palette.LIME
const PINK=Palette.PINK
const CYAN=Palette.CYAN
const GOLD=Palette.GOLD
const WHITE=Palette.WHITE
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
const MutationSystemScript=preload("res://core/mutation_system.gd")
var mutation_core=_make_mutation_core()
const PossessionSystemScript=preload("res://core/possession_system.gd")
var possession_core=_make_possession_core()
const CombatSystemScript=preload("res://core/combat_system.gd")
var combat_core=_make_combat_core()
const AttackSystemScript=preload("res://core/attack_system.gd")
const EnemySystemScript=preload("res://core/enemy_system.gd")
var attack_core=_make_attack_core()
var enemy_core=EnemySystemScript.new(state,combat_core)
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
const SPELL=Palette.SPELL
const PASS_REWARD=MutationSystemScript.PASS_REWARD
var notice=""
var profile=ConfigFile.new()
var sound=preload("res://sound.gd").new()
var stick=-1
var anchor=Vector2.ZERO
var tip=Vector2.ZERO
var shake=Vector2.ZERO
const ELEMENT=CombatSystemScript.ELEMENT
const REACTIONS=CombatSystemScript.REACTIONS
const COMBO_WINDOW=CombatSystemScript.COMBO_WINDOW
const STATUS_TIMERS=["ice","shock","weak","infection","acid","mutant","lock"]

func multiplier():return combat_core.multiplier()
func register_kill():combat_core.register_kill()
func impact():combat_core.impact()
func react(id,p):combat_core.react(id,p)
func apply_state(e,kind):combat_core.apply_state(e,kind)
func status_tick():combat_core.status_tick()
func death_view(e,kind):combat_core.death_view(e,kind)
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
func _make_mutation_core():
 var m=MutationSystemScript.new(state)
 m.sound_requested.connect(func(n):sound.play(n))
 m.message_requested.connect(func(text):say(text))
 m.fusion_unlocked.connect(func():effect(state.pos,GOLD,"burst",1.8))
 return m
func _make_possession_core():
 var m=PossessionSystemScript.new(state,species)
 m.message_requested.connect(func(text):say(text))
 m.sound_requested.connect(func(n):sound.play(n))
 m.effect_requested.connect(func(p,color_name,kind,size,duration,v):effect(p,LIME if color_name=="lime" else CYAN,kind,size,duration,v))
 m.host_possessed.connect(func(h):save("host"+str(h),1))
 m.reaction_requested.connect(func(id,p):react(id,p))
 m.freeze_requested.connect(func(e):apply_state(e,"ice"))
 m.blast_requested.connect(func(p,r,power):blast(p,r,power))
 m.aftershock_requested.connect(func(p,r,duration):zone(p,"aftershock",r,duration))
 return m
func _make_combat_core():
 var m=CombatSystemScript.new(state)
 m.effect_requested.connect(func(p,c,kind,size,duration,v):effect(p,c,kind,size,duration,v))
 m.sound_requested.connect(func(n,db):sound.play(n,db))
 m.message_requested.connect(func(text):say(text))
 m.drop_requested.connect(func(p,i):drop(p,i))
 m.kill_counted.connect(func(key):profile.set_value("data",key,profile.get_value("data",key,0)+1))
 m.run_finished.connect(func(won):finish(won))
 return m
func _make_attack_core():
 var m=AttackSystemScript.new(state,combat_core,mutation_core)
 m.volley_requested.connect(func(origin,enemy,slot,count,clone):show_volley(origin,enemy,slot,count,clone))
 m.whip_requested.connect(func(p,radius):effect(p,PINK,"whip",radius,AttackArt.SWEEP))
 return m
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
func damage(e,n,push=0.,direct=true,kind=""):combat_core.damage(e,n,push,direct,kind)
func hurt(n):combat_core.hurt(n)
func finish(ok):
 state.mode="win" if ok else "lost"
 sound.music.stop()
 sound.play("leap" if ok else "boom")
 if state.endless:save("best",maxi(state.score,record("best")))
 if ok:save("won",1)
 profile.save("user://parasite.cfg")
func possess():possession_core.possess()
func dash():possession_core.dash()
func abandon():possession_core.abandon()
func upgrade():
 stick=-1
 mutation_core.upgrade()
func update_previews():mutation_core.update_previews()
func decline():mutation_core.decline()
func refresh_stats():mutation_core.refresh_stats()
func grant(k):mutation_core.grant(k)
func choose(i):mutation_core.choose(i)
func buy(i):mutation_core.buy(i)
func danger(p,r,delay,kind=0):enemy_core.danger(p,r,delay,kind)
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

func strike(e,power,color,slot=0,count=1):attack_core.strike(e,power,color,slot,count)
func sweep(radius,power,color):attack_core.sweep(radius,power,color)
func launch(e):enemy_core.launch(e)
func advance_spells(dt):enemy_core.advance_spells(dt)
func walk_enemy(e,delta):enemy_core.walk_enemy(e,delta)
func offset_between(a,b):
 return (b-a+Vector2.ONE*26.).posmod(SIZE)-Vector2.ONE*26.

func zone(p,kind,r,duration):combat_core.zone(p,kind,r,duration)
func blast(p,r,n):attack_core.blast(p,r,n)
func closest(p,r,skip=[]):return combat_core.closest(p,r,skip)
func lightning(origin,n):attack_core.lightning(origin,n)
func pierce(origin,direction,length,width,n,c,skip={}):attack_core.pierce(origin,direction,length,width,n,c,skip)
func swarm_size():
 return mutation_core.swarm_size()
func brood_point(j):
 return mutation_core.brood_point(j)
func clone_point():
 return mutation_core.clone_point()

func process_mutations(dt):attack_core.process_mutations(dt)
func special_attacks(near,power):attack_core.special_attacks(near,power)
func host_attack(unit,near,power):return attack_core.host_attack(unit,near,power)
func combat(dt):
 if state.clocks.slow>0:dt*=.45
 var near=enemy_core.step(dt)
 if near.is_empty() or state.mode!="play":return
 attack_core.fire(near)
func smash(p):enemy_core.smash(p)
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
