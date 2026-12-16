extends SceneTree
var g

func _initialize():run.call_deferred()

func reset():
 g.start()
 g.mobs.clear()
 g.items.clear()
 g.decor.clear()
 g.clocks.spawn=20.
 g.clocks.shot=20.
 g.clocks.notice=0.
 g.impact_scale=1.

func enemy(where=Vector2(3.,0.)):
 g.spawn(3,g.pos+where)
 var e=g.mobs.back()
 e.h=70.
 e.cap=70.
 return e

func capture(label):
 if DisplayServer.get_name()=="headless":return
 g.queue_redraw()
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.ohmygame/"+label+".png")

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.profile=ConfigFile.new()
 g.sound.enabled=false
 g.set_process(false)
 g.mobile=true
 seed(735)
 for id in 32:
  reset()
  g.upgrade()
  g.offer=[id]
  if id==31:g.bonus_id=8
  g.update_previews()
  var key=g.cards[id][2][0]
  var old=g.mods[key]
  var expected=g.previews[id]
  g.choose(0)
  assert(g.mods==expected)
  if id==7:assert(g.hp==26 and g.mass==60)
  else:assert(not is_equal_approx(old,g.mods[key]))
 reset()
 g.upgrade()
 g.act("pass")
 assert(g.mass==15 and g.perks.max()==0 and g.mode=="play")
 g.grant(0)
 assert(is_equal_approx(g.mods.shot,.9))
 g.grant(1)
 assert(is_equal_approx(g.mods.shot,.95))
 assert(is_equal_approx(.8/g.mods.rate,.54/(1.3*.94)))
 for k in 32:
  while g.perks[k]<g.cards[k][4]:g.grant(k)
 assert(g.maxhp()>=12 and g.mods.speed>=.6 and g.mods.taken>=.3)
 for pair in g.Mutations.FUSIONS:
  for k in [pair[0],pair[1]]:
   assert(is_equal_approx(g.Mutations.cost(k,g.perks),g.cards[k][2][1]*.5))
 reset()
 var e=enemy()
 g.apply_state(e,"poison")
 g.damage(e,1.,0.,true,"fire")
 assert(e.h==61. and g.reaction_id==0 and e.poison==0.)
 reset()
 e=enemy()
 g.apply_state(e,"ice")
 g.lightning(g.pos,2.)
 assert(g.reaction_id==1 and e.h==53. and e.ice==0.)
 reset()
 g.grant(9)
 g.grant(16)
 g.hp=10.
 g.damage(enemy(),80.)
 assert(g.reaction_id==2 and g.hp==12.)
 reset()
 e=enemy()
 var other=enemy(Vector2(4,0))
 g.damage(e,1.,0.,true,"acid")
 g.damage(e,1.,0.,true,"shock")
 assert(g.reaction_id==3 and other.h==64. and e.acid==0.)
 reset()
 g.grant(6)
 e=enemy()
 e.h=60.
 g.strike(e,1.,g.LIME)
 g.combat(.01)
 g.possess()
 assert(g.reaction_id==4 and g.host==3 and is_equal_approx(g.shell,70.*1.2*.9))
 reset()
 g.grant(11)
 g.grant(9)
 e=enemy()
 g.damage(e,1.)
 g.apply_state(e,"poison")
 g.status_tick()
 assert(g.reaction_id==5 and e.h==63.)
 reset()
 e=enemy()
 g.apply_state(e,"ice")
 g.sweep(4.,3.,g.PINK)
 assert(g.reaction_id==6 and e.h==55. and g.hit_pause>0)
 reset()
 for j in 50:
  g.register_kill()
  if j+1 in [5,10,20,35,50]:
   assert(is_equal_approx(g.multiplier(),{5:1.2,10:1.5,20:2.,35:3.,50:5.}[j+1]))
 assert(g.combo==50 and g.best_combo==50 and g.mass>300 and g.score>500)
 for j in 125:g.tick(.033)
 assert(g.combo==0 and g.best_combo==50 and g.multiplier()==1.)
 reset()
 var kinds=["bleed","poison","shock","fire","ice","infection","acid","weak","mutant"]
 for j in 9:
  e=enemy(Vector2(-7.8+(j%5)*3.9,-3.2 if j<5 else 3.8))
  e.i=j%4
  e[kinds[j]]=1.
  e.h=50.
 for j in 12:g.register_kill()
 g.react(5,g.pos+Vector2(2.,1.))
 await capture("effects")
 for j in 9:g.damage(g.mobs[0],100.,0.,false,kinds[j])
 assert(g.allies.size()==2)
 for j in 5:g.tick(.03)
 await capture("falls")
 reset()
 for k in [0,3,4,8,10,14,15,16,18,20,21,22]:g.grant(k)
 g.act("pause")
 g.act("metrics")
 await capture("metrics")
 g.act("reactions")
 await capture("reactions")
 g.upgrade()
 g.offer=[8,19,31]
 g.bonus_id=2
 g.update_previews()
 await capture("costs")
 print("PASS: 32 costs and previews, 12 fusion discounts, caps, 7 reactions, larvae, 5 streak tiers, expiry")
 quit()
