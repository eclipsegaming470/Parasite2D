extends SceneTree

var g
var render=false

func _initialize():
 render=DisplayServer.get_name()!="headless"
 run.call_deferred()

func setup():
 g.start()
 g.mobs.clear()
 g.items.clear()
 g.clocks.notice=0.
 g.clocks.spawn=10.
 g.clocks.shot=0.
 g.clocks.whip=0.
 g.clocks.attack=5.
 g.pos=Vector2(-6.,4.)
 g._process(0.)

func shot(label):
 if not render:return
 g.queue_redraw()
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.ohmygame/"+label+".png")

func fx_count(kind):
 return g.fx.filter(func(f):return f.k==kind).size()

func run():
 g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.set_process_input(false)
 g.mobile=true
 g.profile=ConfigFile.new()
 g.sound.enabled=false
 seed(1237)
 setup()
 g.upgrade()
 g.level=3
 g.offer=[1,2,3]
 var record="--record" in OS.get_cmdline_user_args()
 for i in range(0,72,1 if record else 12):
  g._process(.05)
  g.card_seconds=i*.05
  await shot("preview_%02d"%i)
 assert(g.elapsed==0 and g.fx.is_empty())
 g.offer=[0,14,3]
 g.card_seconds=2.1
 await shot("preview_extra")
 setup()
 g.spawn(3,g.pos+Vector2(5,0))
 var victim=g.mobs[0]
 g.grant(1)
 g.grant(1)
 g.combat(0.)
 assert(fx_count("salvo")==3 and is_equal_approx(victim.h,53.))
 var shots=g.fx.filter(func(f):return f.k=="salvo")
 assert(shots[0].bend<0 and shots[2].bend>0)
 g._process(.068)
 await shot("spine_fan")
 setup()
 for id in [1,1,2,3,14]:g.grant(id)
 for delta in [Vector2(2.9,0),Vector2(-2.9,.75),Vector2(-1,-3.1),Vector2(4.3,0),Vector2(1.6,4.8)]:
  g.spawn(3,g.pos+delta)
 g.host=0
 g.host_base=20.
 g.shell=20.
 g.shell_max=20.
 g.combat(0.)
 assert(fx_count("salvo")==3 and fx_count("whip")==1)
 assert(g.mobs[0].acid>0 and g.mobs[3].acid>0)
 assert(g.mobs[1].acid==0 and g.mobs[4].h==70.)
 assert(g.missiles.size()==2)
 for j in 32:
  g._process(.025)
  if record:await shot("combat_%02d"%j)
  if j in [1,6,10,15,21]:await shot("attacks_%d"%j)
 assert(fx_count("whip")==0 and fx_count("salvo")==0)
 g.grant(0)
 g.grant(10)
 g.clocks.whip=0.
 g.clocks.shot=0.
 g.combat(0.)
 assert(fx_count("piercing")>0 and fx_count("arc")>0)
 g._process(.1)
 await shot("attack_fusions")
 setup()
 assert(g.fx.is_empty())
 print("PASS: preview, fan, mounted splash, range, expiry, fusions, reset")
 quit()
