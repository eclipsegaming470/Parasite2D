extends SceneTree
func _initialize():
 test.call_deferred()
func touch(g,i,p,down):
 var e=InputEventScreenTouch.new()
 e.index=i
 e.position=p
 e.pressed=down
 g._input(e)
func test():
 var g=load("res://main.tscn").instantiate()
 root.add_child(g)
 g.set_process(false)
 g.sound.enabled=false
 g.mobile=true
 g.profile=ConfigFile.new()
 g.start()
 g._process(.016)
 await RenderingServer.frame_post_draw
 touch(g,0,Vector2(143,500),true)
 var drag=InputEventScreenDrag.new()
 drag.index=0
 drag.position=Vector2(209,500)
 g._input(drag)
 g._process(.033)
 assert(g.stick==0 and g.move.x>.9)
 touch(g,1,Vector2(912,630),true)
 touch(g,1,Vector2(912,630),false)
 assert(g.clocks.dash>0 and g.stick==0)
 g.mobs[-2].h=8
 g.target=g.mobs[-2]
 touch(g,1,Vector2(1130,574),true)
 assert(g.host>=0 and g.stick==0)
 for i in 16:g._process(.033)
 await RenderingServer.frame_post_draw
 root.get_texture().get_image().save_png("res://.ohmygame/touch.png")
 touch(g,0,Vector2(202,500),false)
 assert(g.stick==-1)
 g.notification(Node.NOTIFICATION_APPLICATION_PAUSED)
 assert(g.mode=="pause")
 g.notification(Node.NOTIFICATION_WM_GO_BACK_REQUEST)
 assert(g.mode=="play")
 print("PASS: simultaneous movement/dash/possession, lift, pause and Android back")
 quit()
