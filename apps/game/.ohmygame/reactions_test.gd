extends SceneTree
var g

func _initialize():run.call_deferred()

func reset():
 g.game.start()
 g.state.mobs.clear()
 g.state.items.clear()
 g.state.decor.clear()
 g.state.clocks.spawn=20.
 g.state.clocks.shot=20.
 g.state.clocks.notice=0.
 g.state.impact_scale=1.

func enemy(where=Vector2(3.,0.)):
 g.game.spawn(3,g.state.pos+where)
 var e=g.state.mobs.back()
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
 g.game.profile=ConfigFile.new()
 g.game.sound.enabled=false
 g.set_process(false)
 g.mobile=true
 seed(735)
 for id in 32:
  reset()
  g.game.upgrade()
  g.state.offer=[id]
  if id==31:g.state.bonus_id=8
  g.game.update_previews()
  var key=g.game.cards[id][2][0]
  var old=g.state.mods[key]
  var expected=g.state.previews[id]
  g.game.choose(0)
  assert(g.state.mods==expected)
  if id==7:assert(g.state.hp==26 and g.state.mass==60)
  else:assert(not is_equal_approx(old,g.state.mods[key]))
 reset()
 g.game.upgrade()
 g.act("pass")
 assert(g.state.mass==15 and g.state.perks.max()==0 and g.state.mode=="play")
 g.game.grant(0)
 assert(is_equal_approx(g.state.mods.shot,.9))
 g.game.grant(1)
 assert(is_equal_approx(g.state.mods.shot,.95))
 assert(is_equal_approx(.8/g.state.mods.rate,.54/(1.3*.94)))
 for k in 32:
  while g.state.perks[k]<g.game.cards[k][4]:g.game.grant(k)
 assert(g.game.maxhp()>=12 and g.state.mods.speed>=.6 and g.state.mods.taken>=.3)
 for pair in g.game.Mutations.FUSIONS:
  for k in [pair[0],pair[1]]:
   assert(is_equal_approx(g.game.Mutations.cost(k,g.state.perks),g.game.cards[k][2][1]*.5))
 reset()
 var e=enemy()
 g.game.apply_state(e,"poison")
 g.game.damage(e,1.,0.,true,"fire")
 assert(e.h==61. and g.state.reaction_id==0 and e.poison==0.)
 reset()
 e=enemy()
 g.game.apply_state(e,"ice")
 g.game.lightning(g.state.pos,2.)
 assert(g.state.reaction_id==1 and e.h==53. and e.ice==0.)
 reset()
 g.game.grant(9)
 g.game.grant(16)
 g.state.hp=10.
 g.game.damage(enemy(),80.)
 assert(g.state.reaction_id==2 and g.state.hp==12.)
 reset()
 e=enemy()
 var other=enemy(Vector2(4,0))
 g.game.damage(e,1.,0.,true,"acid")
 g.game.damage(e,1.,0.,true,"shock")
 assert(g.state.reaction_id==3 and other.h==64. and e.acid==0.)
 reset()
 g.game.grant(6)
 e=enemy()
 e.h=60.
 g.game.strike(e,1.,g.LIME)
 g.game.combat(.01)
 g.game.possess()
 assert(g.state.reaction_id==4 and g.state.host==3 and is_equal_approx(g.state.shell,70.*1.2*.9))
 reset()
 g.game.grant(11)
 g.game.grant(9)
 e=enemy()
 g.game.damage(e,1.)
 g.game.apply_state(e,"poison")
 g.game.status_tick()
 assert(g.state.reaction_id==5 and e.h==63.)
 reset()
 e=enemy()
 g.game.apply_state(e,"ice")
 g.game.sweep(4.,3.,g.PINK)
 assert(g.state.reaction_id==6 and e.h==55. and g.state.hit_pause>0)
 reset()
 for j in 50:
  g.game.register_kill()
  if j+1 in [5,10,20,35,50]:
   assert(is_equal_approx(g.game.multiplier(),{5:1.2,10:1.5,20:2.,35:3.,50:5.}[j+1]))
 assert(g.state.combo==50 and g.state.best_combo==50 and g.state.mass>300 and g.state.score>500)
 for j in 125:g.game.tick(.033)
 assert(g.state.combo==0 and g.state.best_combo==50 and g.game.multiplier()==1.)
 reset()
 var kinds=["bleed","poison","shock","fire","ice","infection","acid","weak","mutant"]
 for j in 9:
  e=enemy(Vector2(-7.8+(j%5)*3.9,-3.2 if j<5 else 3.8))
  e.i=j%4
  e[kinds[j]]=1.
  e.h=50.
 for j in 12:g.game.register_kill()
 g.game.react(5,g.state.pos+Vector2(2.,1.))
 await capture("effects")
 for j in 9:g.game.damage(g.state.mobs[0],100.,0.,false,kinds[j])
 assert(g.state.allies.size()==2)
 for j in 5:g.game.tick(.03)
 await capture("falls")
 reset()
 for k in [0,3,4,8,10,14,15,16,18,20,21,22]:g.game.grant(k)
 g.act("pause")
 g.act("metrics")
 await capture("metrics")
 g.act("reactions")
 await capture("reactions")
 g.game.upgrade()
 g.state.offer=[8,19,31]
 g.state.bonus_id=2
 g.game.update_previews()
 await capture("costs")
 print("PASS: 32 costs and previews, 12 fusion discounts, caps, 7 reactions, larvae, 5 streak tiers, expiry")
 quit()
