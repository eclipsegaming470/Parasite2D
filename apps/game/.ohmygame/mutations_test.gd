extends SceneTree

var g
func _initialize():
 run.call_deferred()

func capture(label):
 if DisplayServer.get_name()=="headless":return
 g.queue_redraw()
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.ohmygame/"+label+".png")

func reset():
 g.game.start()
 g.state.mobs.clear()
 g.state.items.clear()
 g.state.clocks.shot=5.
 g.state.clocks.spawn=10.

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.game.profile=ConfigFile.new()
 g.game.sound.enabled=false
 g.set_process(false)
 g.mobile=true
 seed(6129)
 reset()
 assert(g.game.cards.size()==32)
 # Check the bundled font without relying on platform-specific fallback fonts.
 var glyphs=g.FONT.get_supported_chars()
 for id in g.game.cards.size():
  for letter in g.game.cards[id][0]+g.game.cards[id][1]+g.modal_view.price_text(id):
   assert(glyphs.contains(letter),"Missing card glyph: "+letter)
 var counts=[0,0,0,0,0]
 for j in 5000:
  g.game.upgrade()
  assert(g.state.offer.size()==3 and g.state.offer[0]!=g.state.offer[1] and g.state.offer[2] not in g.state.offer.slice(0,2))
  counts[g.game.cards[g.state.offer[0]][3]]+=1
 for j in 5:assert(absf(counts[j]/50.-g.game.Mutations.WEIGHTS[j])<2.5)
 print("First card per tier / 5000: ",counts)
 g.state.offer=[15,0,8]
 await capture("cadencia")
 g.game.grant(0)
 g.state.level=3
 g.state.offer=[1,10,26]
 await capture("choices")
 if DisplayServer.get_name()!="headless":
  var e=InputEventScreenTouch.new()
  e.index=0
  e.position=Vector2(253,370)
  e.pressed=true
  g._input(e)
 else:g.game.choose(0)
 assert(g.state.mode=="play" and 2 in g.state.fusions)
 g.game.grant(4)
 g.game.grant(22)
 g.act("pause")
 g.act("recipes")
 await capture("recipes")
 reset()
 for k in [15,17,18,19]:g.game.grant(k)
 g.state.clocks.immune=0.
 g.game.hurt(10.)
 assert(is_equal_approx(g.state.hp,30.*.85*.9) and not g.state.shield)
 g.state.clocks.immune=0.
 g.game.hurt(10.)
 assert(is_equal_approx(g.state.hp,30.*.85*.9-7.5))
 g.state.clocks.immune=0.
 g.game.hurt(100.)
 assert(g.state.revived and is_equal_approx(g.state.hp,g.game.maxhp()*.5))
 g.game.dash()
 assert(g.state.clocks.cloak>0)
 reset()
 for k in [20,21,22,23,24,25,26,29]:g.game.grant(k)
 g.game.spawn(0,g.state.pos+Vector2(2,0))
 g.state.mobs[0].h=17.
 g.game.combat(.01)
 g.game.possess()
 assert(g.state.host==0 and g.state.clocks.chain>0 and g.state.clocks.slow>0)
 g.game.spawn(1,g.state.pos+Vector2(2,0))
 g.state.mobs[0].elite=true
 g.state.mobs[0].h=10.
 g.state.clocks.attack=1.
 g.game.combat(.01)
 g.game.possess()
 assert(g.state.elite_host and g.state.host==1 and g.state.memory==0 and g.state.allies.size()==1 and g.state.clocks.chain==0.)
 g.state.clocks.elite=.01
 g.game.tick(.03)
 assert(g.state.host==-1 and g.state.allies.size()==2)
 reset()
 g.game.grant(9)
 g.game.grant(11)
 g.game.grant(16)
 g.game.grant(4)
 g.game.grant(3)
 g.state.hp=12.
 g.game.spawn(0,g.state.pos+Vector2(2,0))
 g.game.spawn(0,g.state.pos+Vector2(2,1))
 var prey=g.state.mobs[0]
 g.game.damage(prey,3.)
 assert(prey.bleed==4.)
 g.game.process_mutations(.016)
 assert(is_equal_approx(prey.h,20.-4.*.95))
 g.game.damage(prey,18.)
 assert(g.state.kills==1 and g.state.hp==14. and g.state.clocks.blood>0)
 g.game.process_mutations(.016)
 assert(g.state.mobs[0].poison>=1.)
 reset()
 for k in 32:
  if k!=31:g.game.grant(k)
 assert(g.state.fusions.size()==6 and g.state.mass==60)
 g.state.clocks.shot=0.
 g.state.clocks.whip=0.
 for j in 12:
  g.game.spawn(3,g.state.pos+Vector2.RIGHT.rotated(j*TAU/12.)*4.)
 g.game.tick(.02)
 assert(g.game.swarm_size()==6 and g.state.missiles.size()==2 and not g.state.zones.is_empty())
 for j in 6:g.game.tick(.02)
 await capture("mutant")
 for j in 300:
  if g.state.mode=="cards":g.game.choose(0)
  g.game.tick(.02)
 assert(g.state.kills>0 and g.state.mode!="lost")
 reset()
 assert(g.state.fusions.is_empty() and not g.state.shield and g.state.zones.is_empty() and g.state.allies.is_empty())
 for j in 70:
  g.game.upgrade()
  for k in g.state.offer:assert(not g.game.cards[k][4] or g.state.perks[k]<g.game.cards[k][4])
  # Festín is repeatable. Exhaust upgrades first so reaching the cap is deterministic.
  g.game.choose(1 if g.state.offer[0]==7 and g.state.offer.size()>1 else 0)
 assert(g.state.perks.min()>0 and g.state.offer==[7])
 print("PASS: 32 cards, six fusions, caps, status, defenses, possession, swarm, reset")
 quit()
