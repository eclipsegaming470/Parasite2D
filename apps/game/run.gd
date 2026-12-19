extends RefCounted
const Palette=preload("res://core/palette.gd")
const LIME=Palette.LIME
const PINK=Palette.PINK
const CYAN=Palette.CYAN
const GOLD=Palette.GOLD
const WHITE=Palette.WHITE
const INK=Color("0b0921")
const VIOLET=Color("b98aff")
const Torus=preload("res://core/torus.gd")
const SIZE=Torus.SIZE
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
const SurvivalSystemScript=preload("res://core/survival_system.gd")
var survival_core=SurvivalSystemScript.new(state,Catalog.survival(),Catalog.hunters(),Catalog.boss_seconds())
var enemy_core=EnemySystemScript.new(state,combat_core,survival_core)
var _survival_wired=_wire_survival()
const WorldSystemScript=preload("res://core/world_system.gd")
var world_core=_make_world_core()
const organs=["Vida","Ataque","Agilidad","Coraza","Simbiosis"]
const SPELL=Palette.SPELL
const PASS_REWARD=MutationSystemScript.PASS_REWARD
const SaveServiceScript=preload("res://services/save_service.gd")
var save_service=SaveServiceScript.new()
var profile:
 get:return save_service.config
 set(v):save_service.config=v
var sound=preload("res://sound.gd").new()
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
 return save_service.planet_record(state.planet,key)
func save(key,value):
 save_service.set_planet_record(state.planet,key,value)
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
 state.impact_scale=save_service.option("impact",1.)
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
 state.target={}
 state.clocks={"volley":.56,"fire":0.,"shot":.15,"attack":0.,"immune":1.,"dash":0.,"boost":0.,"possess":0.,"spawn":0.,"notice":0.,"storm":4.,"hurt":0.,"jump":0.,"regen":5.,"whip":1.,"rest":0.,"escape":0.,"rumble":0.}
 for key in ["chain","cloak","slow","memory","echo","clone","copy","shield","elite","electric","laser","missile","swarm","vortex","blood","status","impact","combo","reaction","milestone"]:
  state.clocks[key]=0.
 state.mode="play"
 state.stick=-1
 survival_core.reset(record(survival_core.record_key()) if state.endless else 0)
 world_core.populate()
 if sound.enabled:sound.music.play()
func rel(p):
 return (p-state.pos+Vector2.ONE*26.).posmod(SIZE)-Vector2.ONE*26.
func maxhp():
 return state.mods.life
func need():
 return combat_core.need()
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
 m.kill_counted.connect(func(key):save_service.increment(key))
 m.run_finished.connect(func(won):finish(won))
 return m
func _make_attack_core():
 var m=AttackSystemScript.new(state,combat_core,mutation_core)
 m.volley_requested.connect(func(origin,enemy,slot,count,clone):show_volley(origin,enemy,slot,count,clone))
 m.whip_requested.connect(func(p,radius):effect(p,PINK,"whip",radius,AttackArt.SWEEP))
 return m
func _wire_survival():
 survival_core.sound_requested.connect(func(n,v):sound.play(n,v))
 combat_core.boss_loot=survival_core.balance.boss_loot
 combat_core.xp_base=survival_core.balance.xp_need_base
 combat_core.xp_growth=survival_core.balance.xp_need_growth
 return true
func _make_world_core():
 var m=WorldSystemScript.new(state,combat_core,enemy_core,survival_core,lives,species,props)
 m.message_requested.connect(func(text):say(text))
 m.progress_recorded.connect(func(key,per_planet):
  if per_planet:save(key,1)
  else:save_service.set_data(key,1))
 return m
func say(s):
 state.notice=s
 state.clocks.notice=2.6
func spawn(i,p,thief=false):world_core.spawn(i,p,thief)
func drop(p,i):world_core.drop(p,i)
func effect(p,c,kind="burst",s=1.,dur=.34,v=Vector2.ZERO):
 if state.fx.size()>=110:state.fx.pop_front()
 state.fx.append({"p":p,"c":c,"k":kind,"s":s,"d":dur,"left":dur,"v":v})
func damage(e,n,push=0.,direct=true,kind=""):combat_core.damage(e,n,push,direct,kind)
func hurt(n):combat_core.hurt(n)
func finish(ok):
 state.mode="win" if ok else "lost"
 sound.music.stop()
 sound.play("leap" if ok else "boom")
 if state.endless:save(survival_core.record_key(),survival_core.finish_run())
 if ok:save("won",1)
 save_service.flush()
func possess():possession_core.possess()
func dash():possession_core.dash()
func abandon():possession_core.abandon()
func upgrade():
 state.stick=-1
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
 state.shake=Vector2(randf_range(-1,1),randf_range(-1,1))*state.clocks.rumble*25.*state.impact_scale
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
 world_core.update(dt)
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
