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
 g.start()
 g.mobs.clear()
 g.items.clear()
 g.clocks.shot=5.
 g.clocks.spawn=10.

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.profile=ConfigFile.new()
 g.sound.enabled=false
 g.set_process(false)
 g.mobile=true
 seed(6129)
 reset()
 assert(g.cards.size()==32)
 # Check the bundled font without relying on platform-specific fallback fonts.
 var glyphs=g.FONT.get_supported_chars()
 for id in g.cards.size():
  for letter in g.cards[id][0]+g.cards[id][1]+g.price_text(id):
   assert(glyphs.contains(letter),"Missing card glyph: "+letter)
 var counts=[0,0,0,0,0]
 for j in 5000:
  g.upgrade()
  assert(g.offer.size()==3 and g.offer[0]!=g.offer[1] and g.offer[2] not in g.offer.slice(0,2))
  counts[g.cards[g.offer[0]][3]]+=1
 for j in 5:assert(absf(counts[j]/50.-g.Mutations.WEIGHTS[j])<2.5)
 print("First card per tier / 5000: ",counts)
 g.offer=[15,0,8]
 await capture("cadencia")
 g.grant(0)
 g.level=3
 g.offer=[1,10,26]
 await capture("choices")
 if DisplayServer.get_name()!="headless":
  var e=InputEventScreenTouch.new()
  e.index=0
  e.position=Vector2(253,370)
  e.pressed=true
  g._input(e)
 else:g.choose(0)
 assert(g.mode=="play" and 2 in g.fusions)
 g.grant(4)
 g.grant(22)
 g.act("pause")
 g.act("recipes")
 await capture("recipes")
 reset()
 for k in [15,17,18,19]:g.grant(k)
 g.clocks.immune=0.
 g.hurt(10.)
 assert(is_equal_approx(g.hp,30.*.85*.9) and not g.shield)
 g.clocks.immune=0.
 g.hurt(10.)
 assert(is_equal_approx(g.hp,30.*.85*.9-7.5))
 g.clocks.immune=0.
 g.hurt(100.)
 assert(g.revived and is_equal_approx(g.hp,g.maxhp()*.5))
 g.dash()
 assert(g.clocks.cloak>0)
 reset()
 for k in [20,21,22,23,24,25,26,29]:g.grant(k)
 g.spawn(0,g.pos+Vector2(2,0))
 g.mobs[0].h=17.
 g.combat(.01)
 g.possess()
 assert(g.host==0 and g.clocks.chain>0 and g.clocks.slow>0)
 g.spawn(1,g.pos+Vector2(2,0))
 g.mobs[0].elite=true
 g.mobs[0].h=10.
 g.clocks.attack=1.
 g.combat(.01)
 g.possess()
 assert(g.elite_host and g.host==1 and g.memory==0 and g.allies.size()==1 and g.clocks.chain==0.)
 g.clocks.elite=.01
 g.tick(.03)
 assert(g.host==-1 and g.allies.size()==2)
 reset()
 g.grant(9)
 g.grant(11)
 g.grant(16)
 g.grant(4)
 g.grant(3)
 g.hp=12.
 g.spawn(0,g.pos+Vector2(2,0))
 g.spawn(0,g.pos+Vector2(2,1))
 var prey=g.mobs[0]
 g.damage(prey,3.)
 assert(prey.bleed==4.)
 g.process_mutations(.016)
 assert(is_equal_approx(prey.h,20.-4.*.95))
 g.damage(prey,18.)
 assert(g.kills==1 and g.hp==14. and g.clocks.blood>0)
 g.process_mutations(.016)
 assert(g.mobs[0].poison>=1.)
 reset()
 for k in 32:
  if k!=31:g.grant(k)
 assert(g.fusions.size()==6 and g.mass==60)
 g.clocks.shot=0.
 g.clocks.whip=0.
 for j in 12:
  g.spawn(3,g.pos+Vector2.RIGHT.rotated(j*TAU/12.)*4.)
 g.tick(.02)
 assert(g.swarm_size()==6 and g.missiles.size()==2 and not g.zones.is_empty())
 for j in 6:g.tick(.02)
 await capture("mutant")
 for j in 300:
  if g.mode=="cards":g.choose(0)
  g.tick(.02)
 assert(g.kills>0 and g.mode!="lost")
 reset()
 assert(g.fusions.is_empty() and not g.shield and g.zones.is_empty() and g.allies.is_empty())
 for j in 70:
  g.upgrade()
  for k in g.offer:assert(not g.cards[k][4] or g.perks[k]<g.cards[k][4])
  # Festín is repeatable. Exhaust upgrades first so reaching the cap is deterministic.
  g.choose(1 if g.offer[0]==7 and g.offer.size()>1 else 0)
 assert(g.perks.min()>0 and g.offer==[7])
 print("PASS: 32 cards, six fusions, caps, status, defenses, possession, swarm, reset")
 quit()
