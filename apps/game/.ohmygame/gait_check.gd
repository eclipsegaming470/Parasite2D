extends SceneTree
const Binder=preload("res://sprite_source/puppets.gd")
func _initialize():
 check.call_deferred()
func check():
 var feet=0
 var failures=0
 for id in Binder.LEGS:
  var frames=load("res://art/motion/unit%d.res"%id).get_meta("frames")
  var vertices=[]
  for n in 24:vertices.append(frames[n].surface_get_arrays(0)[0])
  for leg in Binder.LEGS[id]:
   feet+=1
   var foot=Vector2(leg[4],leg[5])*Binder.N/280.
   var v=roundi(foot.x)+(Binder.N+1)*roundi(foot.y)
   var start=posmod(roundi(-leg[6]*24),24)
   var contact=vertices[start][v]
   var release=vertices[(start+8)%24][v]
   var airborne=vertices[(start+16)%24][v]
   if contact.x<=release.x or airborne.y>=(contact.y+release.y)*.5:
    failures+=1
    print("check ",id," leg ",leg," ",contact,release,airborne)
 print("feet ",feet," failures ",failures)
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.sound.enabled=false
 g.start()
 g.mobs.clear()
 g.spawn(0,g.pos+Vector2(6,0),true)
 var e=g.mobs[0]
 g.combat(.016)
 assert(e.dir==1)
 e.p=g.pos+Vector2(0,2)
 for n in 3:g.combat(.016)
 assert(e.dir==1)
 e.p=g.pos-Vector2(4,0)
 g.combat(.016)
 assert(e.dir==-1)
 e.thief=false
 e.charge=.4
 e.aim=Vector2.LEFT
 g.combat(.016)
 assert(e.dir==-1)
 g.stick=1
 g.tip=Vector2.LEFT*56.
 g.tick(.016)
 assert(g.look==-1)
 g.tip=Vector2.RIGHT*56.
 g.tick(.016)
 assert(g.look==1)
 assert(g.sound.music.playback_type==AudioServer.PLAYBACK_TYPE_STREAM)
 print("steering, charge, thief and stream OK")
 quit()