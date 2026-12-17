extends SceneTree

var g
var render=false

func _initialize():
 render=DisplayServer.get_name()!="headless"
 run.call_deferred()

func setup():
 g.game.start()
 g.state.mobs.clear()
 g.state.items.clear()
 g.state.clocks.notice=0.
 g.state.clocks.spawn=10.
 g.state.clocks.shot=0.
 g.state.clocks.whip=0.
 g.state.clocks.attack=5.
 g.state.pos=Vector2(-6.,4.)
 g._process(0.)

func shot(label):
 if not render:return
 g.queue_redraw()
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.ohmygame/"+label+".png")

func fx_count(kind):
 return g.state.fx.filter(func(f):return f.k==kind).size()

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_input(false)
 g.mobile=true
 g.game.profile=ConfigFile.new()
 g.game.sound.enabled=false
 seed(1237)
 setup()
 g.game.upgrade()
 g.state.level=3
 g.state.offer=[1,2,3]
 var record="--record" in OS.get_cmdline_user_args()
 for i in range(0,72,1 if record else 12):
  g._process(.05)
  g.card_seconds=i*.05
  await shot("preview_%02d"%i)
 assert(g.state.elapsed==0 and g.state.fx.is_empty())
 g.state.offer=[0,14,3]
 g.card_seconds=2.1
 await shot("preview_extra")
 setup()
 g.game.spawn(3,g.state.pos+Vector2(5,0))
 var victim=g.state.mobs[0]
 g.game.grant(1)
 g.game.grant(1)
 g.game.combat(0.)
 assert(fx_count("salvo")==3 and is_equal_approx(victim.h,53.))
 var shots=g.state.fx.filter(func(f):return f.k=="salvo")
 assert(shots[0].bend<0 and shots[2].bend>0)
 g._process(.068)
 await shot("spine_fan")
 setup()
 for id in [1,1,2,3,14]:g.game.grant(id)
 for delta in [Vector2(2.9,0),Vector2(-2.9,.75),Vector2(-1,-3.1),Vector2(4.3,0),Vector2(1.6,4.8)]:
  g.game.spawn(3,g.state.pos+delta)
 g.state.host=0
 g.state.host_base=20.
 g.state.shell=20.
 g.state.shell_max=20.
 g.game.combat(0.)
 assert(fx_count("salvo")==3 and fx_count("whip")==1)
 assert(g.state.mobs[0].acid>0 and g.state.mobs[3].acid>0)
 assert(g.state.mobs[1].acid==0 and g.state.mobs[4].h==70.)
 assert(g.state.missiles.size()==2)
 for j in 32:
  g._process(.025)
  if record:await shot("combat_%02d"%j)
  if j in [1,6,10,15,21]:await shot("attacks_%d"%j)
 assert(fx_count("whip")==0 and fx_count("salvo")==0)
 g.game.grant(0)
 g.game.grant(10)
 g.state.clocks.whip=0.
 g.state.clocks.shot=0.
 g.game.combat(0.)
 assert(fx_count("piercing")>0 and fx_count("arc")>0)
 g._process(.1)
 await shot("attack_fusions")
 setup()
 assert(g.state.fx.is_empty())
 print("PASS: preview, fan, mounted splash, range, expiry, fusions, reset")
 quit()
