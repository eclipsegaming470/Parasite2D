extends Node2D
const LIME=Color("ceff34")
const PINK=Color("ff378f")
const CYAN=Color("45ffeb")
const GOLD=Color("ffcf44")
const WHITE=Color("fffbea")
const INK=Color("0b0921")
const VIOLET=Color("b98aff")
const SIZE=52.
const planets=["Selva de las Fauces","Desierto de los Rayos","Glaciar de Basalto","Caldera de Obsidiana","Cementerio Orbital"]
const species=[
 ["Corredor","Fuerte","Desgarrador","Ariete","Sapo corona"],
 ["Surcaduna","Zancavela","Tenaza de Duna","Látigo de Sílex","Mandíbula de Duna"],
 ["Ariete de basalto","Cangrejo glaciar","Medusa de niebla","Zorro de cristal","Mamut de basalto"],
 ["Galgo de escoria","Caracol de caldera","Víbora de azufre","Medusa de fumarola","Pangolín de escoria"]]
const lives=[[20,30,40,70,550],[24,26,32,32,550],[60,34,22,18,650],[20,46,25,24,620]]
const missions=["Reúne 3 piezas y destruye el núcleo","Atrae el rayo a la costra y recoge 2 piezas","Guía al mamut hasta los 3 pilares","Caza a los 3 ladrones de piezas","Exploración libre"]
const goals=[50,65,50,65,0]
const props=[
 ["11_11","11_12","11_14","11_15","11_16","11_18","12_1","12_8","12_12","12_4","12_2"],
 ["15_5","15_3","15_10","14_17","15_2","15_9","15_6","15_7","14_10"],
 ["11_9","11_10","11_6","11_8","14_18","11_8","14_10","14_18"],
 ["14_15","14_16","11_6","14_17","14_3","14_5","14_10","14_3"],
 ["13_0","13_3","13_4","13_5","13_7","14_18","14_10","14_3"]]
const Mutations=preload("res://mutations.gd")
const cards=Mutations.CARDS
const organs=["Vida","Ataque","Agilidad","Coraza","Simbiosis"]
var mode="home"
var planet=0
var endless=false
var t=0.
var elapsed=0.
var pos=Vector2.ZERO
var heading=Vector2.RIGHT
var move=Vector2.ZERO
var mobs=[]
var bolts=[]
var travel=0.
var look=1
var leap_from=Vector2.ZERO
const SPELL=[Color("ff36c1"),Color("ffd02a"),Color("43e6ff"),Color("ff542b")]
var items=[]
var fx=[]
var hazards=[]
var decor=[]
var marks=[]
var host=-1
var shell=0.
var hp=30.
var fuel=0
var pieces=0
var kills=0
var score=0
var mass=0
var level=1
var xp=0
var wave=1
var stats=[]
var perks=[]
var offer=[]
var fusions=[]
var zones=[]
var missiles=[]
var allies=[]
var shield=false
var revived=false
var memory=-1
var elite_host=false
var shell_max=1.
var mutation_message=""
var mutation_time=0.
var serial=0
var clocks={}
var target={}
var boss={}
var boss_world=0
var rerolls=0
var penalty=0
var defeated=false
var core=false
var shop=Vector2(5,5)
var notice=""
var profile=ConfigFile.new()
var sound=preload("res://sound.gd").new()
var stick=-1
var anchor=Vector2.ZERO
var tip=Vector2.ZERO
var shake=Vector2.ZERO
func record(key):
 return profile.get_value("data",str(planet)+key,0)
func save(key,value):
 profile.set_value("data",str(planet)+key,value)
func start():
 elapsed=0.
 pos=Vector2(0,3)
 heading=Vector2.RIGHT
 look=1
 travel=0.
 for a in [bolts,mobs,items,fx,hazards,decor,marks,stats,perks,offer,fusions,zones,missiles,allies]:a.clear()
 shield=false
 revived=false
 elite_host=false
 serial=0
 memory=-1
 mutation_time=0.
 for i in 5:stats.append(0)
 for i in cards.size():perks.append(0)
 host=-1
 shell=0.
 hp=30.
 fuel=0
 pieces=0
 kills=0
 score=0
 wave=1
 level=1
 xp=0
 mass=0
 defeated=false
 core=planet!=0
 boss={}
 boss_world=planet
 rerolls=0
 penalty=0
 target={}
 clocks={"volley":.56,"fire":0.,"shot":.15,"attack":0.,"immune":1.,"dash":0.,"boost":0.,"possess":0.,"spawn":0.,"notice":0.,"storm":4.,"hurt":0.,"jump":0.,"regen":5.,"whip":1.,"rest":0.,"escape":0.,"rumble":0.}
 for key in ["chain","cloak","slow","memory","echo","clone","copy","shield","elite","electric","laser","missile","swarm","vortex","blood","status"]:
  clocks[key]=0.
 mode="play"
 stick=-1
 for i in 237:
  var p=Vector2(randf_range(-26,26),randf_range(-26,26))
  if p.length()<3.5 or p.distance_to(pos)<4.:continue
  var idx=randi()%props[planet].size()
  decor.append({"p":p,"id":"a"+props[planet][idx],"s":randf_range(2.35,3.7) if idx<4 else randf_range(.62,1.95)})
 if planet<4:
  if not endless:
   for i in 3:
    var p=Vector2.RIGHT.rotated(-.35+i*TAU/3)*(10+i*4)
    marks.append({"p":p,"i":i})
    if planet==3:spawn(i,p,true)
   if planet==0:spawn(5,Vector2(-10,-10))
  for i in (60 if endless else 23):
   spawn(i%4,Vector2.RIGHT.rotated(i*2.4)*randf_range(6.,20.))
  spawn(0,pos+Vector2(3.6,1.6))
  spawn(1,pos+Vector2(-4,-3))
  for i in 42:
   drop(Vector2(randf_range(-25,25),randf_range(-25,25)),2)
  say("Debilita y posee al rival marcado" if planet!=2 or endless else "El mamut llegará en 90 s")
 if sound.enabled:sound.music.play()
func rel(p):
 return (p-pos+Vector2.ONE*26.).posmod(SIZE)-Vector2.ONE*26.
func project(r):
 var k=49./(1.-r.y*.02788)
 var x=r.x*k
 return Vector2(640+x,380+r.y*k*.694+x*x*.00016)+shake
func screen(p):
 return project(rel(p))
func maxhp():
 return 30.*(1.+.05*stats[0])*pow(.9,perks[8])
func need():
 return 4+level*2
func ready_ship():
 return defeated and core and pieces==3 and fuel>=goals[planet]
func say(s):
 notice=s
 clocks.notice=2.6
func spawn(i,p,thief=false):
 var life=80 if i==5 else lives[boss_world if i==4 else planet][i]
 if endless and i<4:life*=1.+.12*(wave-1+penalty)
 var e={"cast":0.,"recoil":0.,"walk":randf(),"moving":true,"i":i,"p":p,"h":float(life),"cap":life,"thief":thief,"wait":randf_range(2.4,6.5),"flash":0.,"charge":0.,"aim":Vector2.ZERO,"seed":randf()*9.,"dir":-1}
 e.bleed=0.
 e.poison=0.
 e.elite=false
 if i<4 and not thief:
  serial+=1
  if serial%11==0:
   e.elite=true
   e.cap*=1.5
   e.h=e.cap
 mobs.append(e)
 if i<4:save("seen"+str(i),1)
 if i==4:
  boss=e
  e.wait=1.
  profile.set_value("data",str(boss_world)+"seen4",1)
  clocks.escape=90.
  say(species[boss_world][4].to_upper())
  sound.play("boom")
func drop(p,i):
 items.append({"p":p,"i":i})
func effect(p,c,kind="burst",s=1.,dur=.34,v=Vector2.ZERO):
 fx.append({"p":p,"c":c,"k":kind,"s":s,"d":dur,"left":dur,"v":v})
func damage(e,n,push=0.,direct=true):
 if e.h<=0:return
 if e.i==4:n=90.*n/(90.+n*2.)
 e.h-=n
 if direct and perks[9]>0:e.bleed=4.
 if perks[12] and e.i<4 and not e.thief and not e.elite and e.h>0 and e.h<e.cap*.15:
  effect(e.p,PINK,"fang",1.,.24)
  e.h=0.
 if e.i==4 and planet==2 and not endless and pieces<3:e.h=maxf(e.h,e.cap*.15)
 if e.i<4 and not e.thief:e.p+=rel(e.p).normalized()*push
 e.flash=.1
 if direct and fx.size()<90:effect(e.p,WHITE,str(roundi(n)),.8,.52,Vector2(randf_range(-1.,1.),-2))
 if e.h>0:return
 mobs.erase(e)
 effect(e.p,GOLD if e.i>=4 else PINK,"burst",2. if e.i>=4 else 1.)
 sound.play("boom" if e.i>=4 else "hit",-11)
 if e.i==5:
  core=true
  say("Núcleo destruido")
  return
 if e.thief:
  pieces+=1
  say("Pieza recuperada")
 kills+=1
 if perks[16]:
  hp=minf(maxhp(),hp+perks[16])
  effect(e.p,PINK,"drain",1.,.35,rel(e.p)*-1.)
  if 3 in fusions:clocks.blood=4.
 if perks[11]:zone(e.p,"spore",2.2,3.)
 fuel+=2
 mass+=6
 score+=10
 var key=str(boss_world if e.i==4 else planet)+"kills"+str(e.i)
 profile.set_value("data",key,profile.get_value("data",key,0)+1)
 drop(e.p,0)
 if randf()<.15:drop(e.p,1)
 if e.i==4:
  boss={}
  defeated=true
  score+=500
  if endless:rerolls+=1
  clocks.rest=15. if endless else 0.
  xp+=need()
  say("¡Jefe abatido!   +500")
func hurt(n):
 if clocks.immune>0:return
 if shield:
  shield=false
  clocks.shield=10.
  clocks.immune=.72
  effect(pos,CYAN,"burst",1.4)
  return
 clocks.immune=.72
 clocks.hurt=.3
 clocks.rumble=.18
 sound.play("hit")
 n*=(1.-.03*stats[3])*(.8 if perks[15] else 1.)*(1.1 if perks[31] else 1.)
 if host>=0:
  shell-=n
 else:hp-=n
 if hp<=0 and perks[17] and not revived:
  revived=true
  hp=maxhp()*.5
  clocks.immune=2.
  effect(pos,GOLD,"burst",2.)
  say("Muda de piel   /   Segunda vida")
 elif hp<=0:finish(false)
func finish(ok):
 mode="win" if ok else "lost"
 sound.music.stop()
 sound.play("leap" if ok else "boom")
 if endless:save("best",maxi(score,record("best")))
 if ok:save("won",1)
 profile.save("user://parasite.cfg")
func possess():
 if mode!="play":return
 if target.is_empty() or not mobs.has(target) or (host>=0 and shell>shell_max*.4 and clocks.chain<=0):
  say(("Busca un rival al 90 % de vida o menos" if perks[21] else "Busca un rival al 75 % de vida o menos") if host<0 or clocks.chain>0 else "Cambia de cuerpo al 40 % de vida")
  return
 var e=target
 var chained=clocks.chain>0
 mobs.erase(e)
 if host>=0:abandon()
 leap_from=pos
 travel=e.walk
 host=e.i
 shell=e.cap
 shell_max=e.cap
 elite_host=e.elite
 clocks.elite=8. if elite_host else 0.
 if perks[29]:
  clocks.slow=3.
  effect(e.p,CYAN,"ring",6.,.65)
 save("host"+str(host),1)
 effect(pos,CYAN,"ray",2.,.28,rel(e.p))
 pos+=rel(e.p)
 target={}
 clocks.chain=2. if perks[20] and not chained else 0.
 clocks.possess=0. if clocks.chain>0 else (10. if endless else .45)
 clocks.jump=.4
 clocks.immune=1.
 clocks.attack=0.
 sound.play("leap")
 effect(pos,CYAN,"burst",2.)
 say("Posesión  /  "+species[planet][host])
func dash():
 if mode!="play" or clocks.dash>0:return
 clocks.dash=2.1
 clocks.boost=.18
 if perks[19]:clocks.cloak=2.
 clocks.immune=maxf(clocks.immune,.34)
 effect(pos,LIME,"burst",.85)
 sound.play("shot")
func upgrade():
 mode="cards"
 stick=-1
 offer=[]
 for slot in 3:
  var id=Mutations.draw(perks,offer)
  if id<0:break
  offer.append(id)
 sound.play("leap")

func grant(k):
 perks[k]+=1
 if k==7:mass+=60
 if k==8:hp=minf(hp,maxhp())
 if k==18:shield=true
 if k==30:clocks.copy=0.
 for index in Mutations.FUSIONS.size():
  var pair=Mutations.FUSIONS[index]
  if index not in fusions and perks[pair[0]] and perks[pair[1]]:
   fusions.append(index)
   mutation_message="FUSIÓN   /   "+pair[2]
   effect(pos,GOLD,"burst",1.8)
   sound.play("fusion")
func choose(i):
 if mode!="cards" or i<0 or i>=offer.size():return
 var k=offer[i]
 mutation_message=cards[k][0]
 grant(k)
 if k==31:
  var bonus=Mutations.draw(perks,[7,31])
  if bonus<0:bonus=7
  grant(bonus)
  mutation_message=cards[bonus][0]+"   •   "+mutation_message
 mutation_time=3.
 hp=minf(maxhp(),hp+3.)
 mode="play"
func buy(i):
 var price=30+stats[i]*15
 if stats[i]<10 and mass>=price:
  mass-=price
  stats[i]+=1
  if i==0:hp+=1.5
  sound.play("pick")
func danger(p,r,delay,kind=0):
 hazards.append({"kind":kind,"p":p,"r":r,"left":delay,"d":delay})
func strike(e,power,color):
 effect(pos,color,"ray",1.,.13,rel(e.p))
 damage(e,power,.12)
func sweep(radius,power,color):
 effect(pos,color,"ring",radius)
 for e in mobs.duplicate():
  if rel(e.p).length()<radius:damage(e,power,1.25)
# A cast locks on before release. A dodge never redirects a spell.
func launch(e):
 var world=boss_world if e.i==4 else planet
 var count=5 if e.i==4 else (3 if e.i==2 else 1)
 var speed=[7.8,9.,8.5,7.2][world]
 for index in count:
  var dir=e.aim.rotated((index-(count-1)*.5)*.25)
  bolts.append({"world":world,"p":e.p+dir*.48,"dir":dir,"speed":speed,"life":1.72,"age":0.,"boss":e.i==4})
 e.recoil=.18
 effect(e.p,SPELL[world],"ring",.75,.22)
 sound.play("spell",-13)
func advance_spells(dt):
 for b in bolts.duplicate():
  b.life-=dt
  b.age+=dt
  b.p+=b.dir*b.speed*dt
  var hit=rel(b.p).length()<(.73 if b.boss else .57)
  if hit or b.life<=0.:
   bolts.erase(b)
   effect(b.p,SPELL[b.world],"burst",.64 if hit else .34,.2)
   if hit and clocks.boost<=0:hurt(6 if b.boss else 3)
# Only powered movement advances the feet. Separation and knockback are slides.
func walk_enemy(e,delta):
 e.p+=delta
 var distance=delta.length()
 e.moving=distance>.0001
 if not e.moving:return
 if absf(delta.x)>.045*distance:e.dir=1 if delta.x>0 else -1
 var stride=[1.02,.95,1.24,1.14,2.18][e.i]
 e.walk=fposmod(e.walk+distance/stride,1.)
func offset_between(a,b):
 return (b-a+Vector2.ONE*26.).posmod(SIZE)-Vector2.ONE*26.

func zone(p,kind,r,duration):
 if zones.size()>=20:
  for old in zones:
   if old.kind=="spore":
    zones.erase(old)
    break
 zones.append({"p":p,"kind":kind,"radius":r,"left":duration,"pulse":0.})

func abandon():
 if perks[23]:
  memory=host
  clocks.memory=6.
 if perks[25]:
  if allies.size()>=4:allies.pop_front()
  allies.append({"p":pos,"unit":host,"left":8.,"shot":0.})
 if perks[22]:
  blast(pos,3.6,22.)
  if 5 in fusions:zone(pos,"aftershock",3.6,.72)
 host=-1
 elite_host=false

func blast(p,r,n):
 effect(p,Color("ff6b26"),"burst",r*.68,.42)
 sound.play("boom",-13)
 for e in mobs.duplicate():
  if offset_between(p,e.p).length()<r:damage(e,n,.5)

func closest(p,r,skip=[]):
 var found={}
 var limit=r*r
 for e in mobs:
  if e in skip:continue
  var d=offset_between(p,e.p).length_squared()
  if d<limit:
   found=e
   limit=d
 return found

func lightning(origin,n):
 var hit=[]
 for j in 4:
  var e=closest(origin,6. if j==0 else 4.5,hit)
  if e.is_empty():break
  hit.append(e)
  effect(origin,CYAN,"arc",1.,.27,offset_between(origin,e.p))
  origin=e.p
  damage(e,n)
 if not hit.is_empty():sound.play("spark",-16)

func pierce(origin,direction,length,width,n,c,skip={}):
 var axis=direction.normalized() if direction.length_squared()>.001 else heading
 effect(origin,c,"beam",width,.2,axis*length)
 for e in mobs.duplicate():
  if e==skip:continue
  var delta=offset_between(origin,e.p)
  if delta.dot(axis)>0. and delta.dot(axis)<length and absf(delta.cross(axis))<width:
   damage(e,n)

func swarm_size():
 return perks[27]*2+(4 if 4 in fusions and clocks.clone>0 else 0)
func brood_point(j):
 return pos+Vector2.RIGHT.rotated(elapsed*2.4+TAU*j/maxi(1,swarm_size()))*(1.55+.23*sin(elapsed*5.+j))
func clone_point():
 return pos+Vector2(-1.55*look,-.65)

func process_mutations(dt):
 mutation_time=maxf(0.,mutation_time-dt)
 if perks[18] and clocks.shield<=0:shield=true
 if perks[30] and clocks.copy<=0:
  clocks.copy=12.
  clocks.clone=5.
  effect(clone_point(),VIOLET,"burst")
 if 3 in fusions and clocks.blood>0:clocks.regen=maxf(0.,clocks.regen-2.*dt)
 for a in allies.duplicate():
  a.left-=dt
  if a.left<=0:
   allies.erase(a)
   continue
  var delta=offset_between(a.p,pos+Vector2.RIGHT.rotated(elapsed+a.unit*2.)*2.3)
  a.p+=delta.limit_length(dt*6.)
  a.shot-=dt
  if a.shot<=0:
   a.shot=.72
   var victim=closest(a.p,7.)
   if not victim.is_empty():
    effect(a.p,CYAN,"ray",1.,.17,offset_between(a.p,victim.p))
    damage(victim,7.)
 for m in missiles.duplicate():
  m.left-=dt
  if m.target.h<=0 or not mobs.has(m.target):m.target=closest(m.p,9.)
  if m.target.is_empty() or m.left<=0:
   missiles.erase(m)
   continue
  var delta=offset_between(m.p,m.target.p)
  m.dir=m.dir.lerp(delta.normalized(),minf(1.,dt*10.)).normalized()
  m.p+=m.dir*dt*11.
  if delta.length()<.65:
   missiles.erase(m)
   effect(m.p,PINK,"burst",.95)
   damage(m.target,10.*perks[14])
 for z in zones.duplicate():
  z.left-=dt
  if z.left<=0:
   zones.erase(z)
   continue
  z.pulse-=dt
  if z.kind=="aftershock":
   if z.left<=.48 and z.pulse<=0:
    z.pulse=.28
    blast(z.p,z.radius,12.)
   continue
  if z.kind=="spore" and z.pulse>0:continue
  z.pulse=.5
  for e in mobs.duplicate():
   var delta=offset_between(e.p,z.p)
   if delta.length()>z.radius:continue
   if z.kind=="spore":
    e.poison=maxf(e.poison,2. if 0 in fusions else 1.)
   elif e.i<4 and not e.thief:
    e.p+=delta.limit_length(5.5*dt)
 if clocks.status<=0 and (perks[9] or perks[11]):
  clocks.status=.5
  for e in mobs.duplicate():
   if e.bleed>0:
    e.bleed-=.5
    damage(e,perks[9],0.,false)
   if e.poison>0 and e.h>0:
    if 0 in fusions and e.poison>1.:
     var other=closest(e.p,2.8,[e])
     if not other.is_empty() and other.poison<=0:
      other.poison=e.poison-.5
      effect(e.p,LIME,"ray",1.,.14,offset_between(e.p,other.p))
    e.poison-=.5
    damage(e,2.*perks[11],0.,false)

func special_attacks(near,power):
 if perks[10] and clocks.electric<=0:
  lightning(pos,6.*power*perks[10])
  clocks.electric=2.
 if perks[13] and clocks.laser<=0:
  pierce(pos,rel(near[0].p),12.,.78,18.*power*perks[13],Color("ff5935"))
  sound.play("spark",-11)
  clocks.laser=3.
 if perks[14] and clocks.missile<=0:
  for j in 2:
   missiles.append({"p":pos,"target":near[j%near.size()],"dir":heading.rotated(-1.35+j*2.7),"left":2.})
  clocks.missile=3.
 if perks[27] and clocks.swarm<=0:
  for j in swarm_size():
   var p=brood_point(j)
   var enemy=near[j%near.size()]
   if enemy.h>0:
    effect(p,GOLD,"ray",1.,.115,offset_between(p,enemy.p))
    damage(enemy,2.5*power)
  clocks.swarm=.95
 if perks[28] and clocks.vortex<=0:
  zone(near[0].p,"vortex",4.8,2.5)
  clocks.vortex=7.

func host_attack(unit,near,power):
 if (planet*4+unit) in [2,3,5,6,8,9,10]:
  if rel(near[0].p).length()<4.5:sweep(4.6,14.*power,CYAN)
  else:return false
 else:
  var count=3 if planet==3 or unit==3 else (2 if planet==1 else 1)
  for j in count:strike(near[j%near.size()],(9. if count==1 else 5.)*power,CYAN)
 return true

func combat(dt):
 if clocks.slow>0:dt*=.45
 var near=[]
 var best=INF
 target={}
 var grid={}
 var can=clocks.possess<=0 and (host<0 or clocks.chain>0 or shell<=shell_max*.4)
 for e in mobs.duplicate():
  var r=rel(e.p)
  var d=r.length()
  var i=e.i
  if d<7.:near.append(e)
  var threshold=.4 if e.elite else (.9 if perks[21] else .75)
  if can and i<4 and not e.thief and (not e.elite or perks[26]) and d<=5.*(1.+perks[6]*.3+stats[4]*.03) and e.h<=e.cap*threshold:
   var priority=d-heading.dot(r.normalized())*.85
   if priority<best:
    target=e
    best=priority
  e.flash-=dt
  if i==5:continue
  e.moving=false
  e.recoil=maxf(0.,e.recoil-dt)
  if e.cast>0:
   e.cast=maxf(0.,e.cast-dt)
   if e.cast==0:launch(e)
   continue
  if clocks.cloak>0 and e.charge<=0:continue
  if not e.thief and e.charge<=0 and absf(r.x)>.22:e.dir=-1 if r.x>0 else 1
  e.wait-=dt
  var big=i==4
  var speed=[2.15,1.22,1.72,1.55,2.35][i]*(1.+minf(.95,elapsed*.0018))
  if e.thief:
   if d<7:
    walk_enemy(e,r.normalized()*dt*2.75)
   continue
  if not big and clocks.volley<=0 and e.charge<=0 and d>4. and d<9.5 and e.wait<5.4 and bolts.size()<10:
   e.cast=.62
   e.aim=-r.normalized()
   e.wait=randf_range(6.,8.)
   clocks.volley=maxf(.68,1.22-elapsed*.003)
   continue
  if d<15. and not big and e.charge<=0:
   var cell=Vector2i((r/1.4).floor())
   for offset in [Vector2i.ZERO,Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
    if grid.has(cell+offset):
     var diff=r-grid[cell+offset]
     var space=1.36-diff.length()
     if space>0:e.p+=diff.normalized()*space*minf(.5,dt*6.)
   grid[cell]=r
  if big and planet==2 and not endless and d<3.:smash(e.p)
  if e.charge>0:
   if absf(e.aim.x)>.045:e.dir=1 if e.aim.x>0 else -1
   e.charge-=dt
   if e.charge<.42:
    e.p+=e.aim*dt*18.
    if big and planet==2 and not endless:smash(e.p)
  elif d<6 and e.wait<=0 and planet*4+i in [5,6,9,10,13,14,15] and not big:
   e.wait=5.+randf()*3.
   danger(pos,1.32,1.18)
  elif d<8 and e.wait<=0 and (big or planet*4+i in [3,4,8,11,12]):
   e.wait=3.2 if big else 5.
   if big:
    e.aim=-r.normalized()
    launch(e)
   if big and boss_world<=1:
    if boss_world==0:
     for j in [-1,0,1]:danger(pos+Vector2(j*2.7,0).rotated(elapsed),1.85,1.1,2)
    else:
     for j in 5:danger(pos+r.normalized()*(j-2)*2.,1.55,.85+j*.19,3)
   elif big and boss_world==2 and d<3.4:
    danger(e.p,3.7,.92,4)
    if not endless:smash(e.p)
   elif big and boss_world==3 and d>5.5:
    for j in 6:danger(pos+Vector2.RIGHT.rotated(j*TAU/6.)*2.75,1.5,1.05)
    danger(pos,1.55,1.4)
   else:
    e.aim=-r.normalized()
    e.charge=1.22
  elif d>.68:
   walk_enemy(e,-r.normalized().rotated(sin(elapsed*2.+e.seed)*.19)*dt*speed)
  if d<(1.45 if big else .8):hurt(8 if big else 3+i*.65)
 if near.is_empty() or mode!="play":return
 near.sort_custom(func(a,b):return rel(a.p).length_squared()<rel(b.p).length_squared())
 var power=(1.+.4*perks[8]+.04*(level-1))*(1.+.03*stats[1])
 if clocks.shot<=0:
  clocks.shot=(.54 if 2 in fusions else .8)/(1.+.25*perks[0])
  clocks.fire=.18
  sound.play("shot",-13)
  for j in (1+perks[1]+int(stats[1]/2)):
   var e=near[j%near.size()]
   if clocks.clone>0:
    effect(clone_point(),VIOLET,"ray",1.,.18,offset_between(clone_point(),e.p))
    damage(e,(3. if j==0 else 5.)*power)
   if 2 in fusions:pierce(pos,rel(e.p),10.,.38,3.*power,GOLD,e)
   if e.i==4 and j>0 and near.size()==1:
    strike(e,2.*power,GOLD)
    continue
   strike(e,(3. if j==0 else 7.)*power,LIME if j==0 else GOLD)
   if perks[3]>0 and j==0:
    effect(e.p,LIME,"ring",1.7)
    for a in near:
     if offset_between(a.p,e.p).length()<1.7:
      if 0 in fusions:a.poison=3.
      damage(a,perks[3]*4.)
 if perks[2]>0 and clocks.whip<=0:
  sweep(3.4,10.*perks[2]*power,PINK)
  effect(pos,PINK,"whip",3.4,.39)
  if 1 in fusions:lightning(pos,8.*power)
  clocks.whip=1.7
 if host>=0 and clocks.attack<=0:
  if host_attack(host,near,power*(1.6 if elite_host else 1.)):clocks.attack=.48/(1.+perks[0]*.12)
 if clocks.memory>0 and clocks.echo<=0:
  if host_attack(memory,near,power*.6):clocks.echo=.58
 special_attacks(near,power)
func smash(p):
 for m in marks.duplicate():
  if rel(m.p).distance_to(rel(p))<2.65:
   marks.erase(m)
   pieces+=1
   effect(m.p,GOLD,"burst",2.)
   sound.play("boom")
func tick(dt):
 elapsed+=dt
 var had_chain=clocks.chain>0
 for key in clocks:clocks[key]=maxf(0.,clocks[key]-dt)
 if endless and had_chain and clocks.chain<=0:clocks.possess=8.
 shake=Vector2(randf_range(-1,1),randf_range(-1,1))*clocks.rumble*25.
 move=Vector2(Input.get_axis("ui_left","ui_right")+int(Input.is_key_pressed(KEY_D))-int(Input.is_key_pressed(KEY_A)),Input.get_axis("ui_up","ui_down")+int(Input.is_key_pressed(KEY_S))-int(Input.is_key_pressed(KEY_W))).normalized()
 if stick!=-1:move=(tip-anchor).limit_length(56)/56.
 if move.length()>.1 and clocks.boost<=0:heading=move.normalized()
 if absf(heading.x)>.05:look=1 if heading.x>0 else -1
 var previous=pos
 if clocks.boost>0:
  effect(pos,LIME,"ring",.6,.16)
  pos+=heading*dt*20.
 else:pos+=move*dt*5.35*(1.+stats[2]*.03)
 if clocks.boost<=0:
  var stride=2.55 if host<0 else 1.58
  travel=fposmod(travel+pos.distance_to(previous)/stride,1.)
 for a in fx.duplicate():
  a.left-=dt
  if a.left<=0:fx.erase(a)
 if planet==4:return
 if host>=0:
  shell-=dt*shell_max*.042*(1.-stats[4]*.03)*(.6 if perks[24] else 1.)
  if shell<=0 or (elite_host and clocks.elite<=0):
   abandon()
   clocks.chain=0.
   clocks.immune=1.4
   pos-=heading*1.35
   effect(pos,PINK,"burst",1.45)
   say("¡Expulsado! Busca otro cuerpo")
 process_mutations(dt)
 if clocks.regen<=0:
  clocks.regen=5.
  hp=minf(maxhp(),hp+perks[4]*2.)
 if endless:
  var n=1+int(elapsed/60)
  if wave<n:
   wave=n
   say("Oleada "+str(wave))
   if wave%5==0:
    for j in int(mobs.size()/2):mobs.pop_back()
    boss_world=(int(wave/5)-1)%3
    spawn(4,pos+Vector2(0,-9))
  if not boss.is_empty() and clocks.escape<=0:
   mobs.erase(boss)
   boss={}
   penalty+=1
   say("El jefe escapó • Horda reforzada")
 elif elapsed>=90 and boss.is_empty() and not defeated:
  spawn(4,pos+Vector2(0,-9))
 if clocks.spawn<=0 and clocks.rest<=0:
  clocks.spawn=.44 if endless else .85
  var cap=mini(400,50+10*wave) if endless else mini(48,22+int(elapsed/5))
  if endless and not boss.is_empty():cap=int(cap/2)
  if mobs.size()<cap:spawn(randi()%4,pos+Vector2.RIGHT.rotated(randf()*TAU)*13.)
 for m in marks.duplicate():
  if planet==0 or (planet==1 and m.i<2):
   if rel(m.p).length()<1.45:
    marks.erase(m)
    pieces+=1
    sound.play("pick")
    effect(m.p,GOLD,"burst")
    say("Pieza recuperada")
 if planet==1 and clocks.storm<=0:
  danger(pos,2.1,1.35,1)
  clocks.storm=5.
 for h in hazards.duplicate():
  h.left-=dt
  if h.left<=0:
   hazards.erase(h)
   if h.kind==1:effect(h.p,CYAN,"bolt",1.,.37)
   if h.kind==2:danger(h.p,h.r*.9,1.8,5)
   effect(h.p,PINK,"burst",h.r)
   if rel(h.p).length()<h.r:hurt(7)
   for m in marks.duplicate():
    if h.kind==1 and planet==1 and m.i==2 and rel(h.p).distance_to(rel(m.p))<2.7:
     marks.erase(m)
     pieces+=1
     say("Giroscopio liberado")
 for a in items.duplicate():
  var r=rel(a.p)
  if r.length()<3.3+perks[5]*1.6:
   a.p-=r.normalized()*dt*12.
   if r.length()<.68:
    items.erase(a)
    sound.play("pick",-14)
    if a.i==0:xp+=3
    if a.i==1:hp=minf(maxhp(),hp+7.)
    if a.i==2:
     fuel+=4
     mass+=5
     xp+=1
 advance_spells(dt*.45 if clocks.slow>0 else dt)
 if mode!="play":return
 combat(dt)
 if mode!="play":return
 if not target.is_empty() and target.h<=0:target={}
 if xp>=need():
  xp-=need()
  level+=1
  upgrade()
 elif not endless and ready_ship() and rel(Vector2.ZERO).length()<2.:finish(true)
