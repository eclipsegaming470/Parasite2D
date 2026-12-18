extends RefCounted
# Dibujado de los menús de inicio (fondo, inicio, selección de planeta, archivo y ayuda). Dibuja sobre el lienzo (main.gd, cv) y solo lee el estado: sin reglas de juego.
# Las primitivas (txt, panel, btn...) y los botones siguen en main.gd; aquí se llaman como cv.<nombre>.

const Palette=preload("res://core/palette.gd")
const LIME=Palette.LIME
const PINK=Palette.PINK
const CYAN=Palette.CYAN
const GOLD=Palette.GOLD
const WHITE=Palette.WHITE
const VIOLET=Palette.VIOLET
const SPELL=Palette.SPELL
const INK=Color("0b0921")
const Run=preload("res://run.gd")
const ELEMENT=Run.ELEMENT
const REACTIONS=Run.REACTIONS
const COMBO_WINDOW=Run.COMBO_WINDOW
const PASS_REWARD=Run.PASS_REWARD
const AttackArt=Run.AttackArt
const Mutations=Run.Mutations
const organs=Run.organs

var cv
var state
var game

func _init(canvas):
 cv=canvas
 state=canvas.state
 game=canvas.game

func space():
 for a in cv.stars:
  var p=Vector2(fposmod(a.x-state.t*5.*a.z,1280),a.y)
  var c=Color(WHITE,.38+.28*sin(a.x+state.t*2.))
  cv.draw_circle(p,a.z*1.9,c)
  if a.z>.94:
   cv.draw_line(p-Vector2(0,6),p+Vector2(0,6),c,1.4)
   cv.draw_line(p-Vector2(5,0),p+Vector2(5,0),c,1.4)
 for j in 12:
  var p=Vector2(fposmod(j*829.-state.t*90.,1620.)-150,fposmod(j*121.+state.t*35.,820.)-50)
  cv.draw_line(p,p+Vector2(110,-43),Color(VIOLET,.21),1.+j%3,true)
func home():
 var p=Vector2(930,353)
 cv.light(p,498,Color("ba8016f9"))
 for j in 20:
  var v=Vector2.RIGHT.rotated(j*2.4+state.t*.025)
  cv.draw_colored_polygon(PackedVector2Array([p+v*170,p+v*(315+j%5*46),p+v.rotated(.05+j%3*.035)*220]),Color(PINK,.32) if j%3==0 else Color(VIOLET,.18))
 cv.draw_circle(p,261,Color("fb348c"))
 var disk=PackedVector2Array()
 var shades=PackedColorArray()
 for j in 150:
  var v=Vector2.RIGHT.rotated(j*TAU/150.)
  disk.append(p+v*247.)
  shades.append(GOLD.lerp(PINK,.5+v.y*.5))
 cv.draw_polygon(disk,shades)
 for j in 3:
  cv.draw_arc(p,267+j*10,state.t*.3+j*2.,state.t*.3+j*2.+1.7,90,Color(WHITE,.5),2,true)
 cv.draw_set_transform(p,-.39,Vector2(1,.33))
 cv.draw_arc(Vector2.ZERO,381,0,TAU,128,PINK,13,true)
 cv.draw_arc(Vector2.ZERO,394,0,TAU,128,Color(WHITE,.8),3,true)
 cv.draw_set_transform(Vector2.ZERO)
 var h=p+Vector2(14*sin(state.t*.75),16*sin(state.t*1.72)+9)
 var angle=.07*sin(state.t*1.25)-.075
 var pose=24+int(state.t*12.)%24
 cv.sprite(20,pose,h+Vector2(9,19),702,true,Color("a5070423"),false,angle)
 cv.sprite(20,pose,h,702,true,Color.WHITE,false,angle)
 for offset in [Vector2(-82,-1),Vector2(-165,-25)]:
  cv.light(h+offset.rotated(angle),44,Color(1.,.36,.015,.4))
 for j in 24:
  var v=Vector2.RIGHT.rotated(j*2.34+state.t*.09)
  var a=p+v*(307.+sin(j*17.)*66.)
  var k=4+j%6
  cv.draw_colored_polygon(PackedVector2Array([a-v*k,a+v.orthogonal()*k*.6,a+v*k*1.7]),LIME if j%3==0 else PINK)
 for j in 3:cv.panel(87+j*16,114,13,20,PINK)
 cv.txt("DEBILITA    /    POSEE    /    SOBREVIVE",150,132,18,LIME,0,.13)
 for j in 4:cv.panel(57+j*18,252+j*6,485-j*23,14-j*2,PINK)
 for j in 3:cv.txt("PARASITE",66-j*3,262-j*6,126,[PINK,INK,WHITE][j],0,.19,564)
 cv.btn("campaign","CAMPAÑA",91,345,400,74,true,"planet",30)
 cv.btn("survival","SUPERVIVENCIA",80,439,400,72,false,"skull",27)
 cv.btn("archive","ARCHIVO",70,532,236,55,false,"book",20)
 cv.btn("help","¿CÓMO JUGAR?",309,532,163,55,false,"",16)
 cv.audio_btn()
func header(title):
 cv.txt(title,60,104,53,WHITE,0,.13)
 cv.panel(60,119,1160,3,Color("584276"),0)
 cv.panel(60,116,145,7,PINK)
 cv.btn("home","VOLVER",1050,51,165,46,false,"",18)
func selection():
 header("SUPERVIVENCIA" if state.endless else "CAMPAÑA")
 cv.txt("ELIGE TU PLANETA",640,179,22,LIME,1,.11)
 for j in 5:
  var x=51+j*237
  var r=Rect2(x,212,226,408)
  cv.buttons.append({"r":r,"id":"world"+str(j)})
  var on=r.has_point(cv.mouse)
  var c=LIME if on else VIOLET
  cv.draw_rect(r,Color("17142f"))
  var a=cv.tex("sky"+str(j))
  cv.draw_texture_rect_region(a,Rect2(x,212,226,218),Rect2(100,0,250,250))
  cv.txt("0"+str(j+1),x+15,253,26,c)
  cv.light(Vector2(x+113,398),126,Color("9625074f"))
  if j<4:cv.sprite(j*5+4,int(state.t*28.)%24 if on else 24+int(state.t*12.)%24,Vector2(x+113,371),194,true)
  else:cv.pic("a13_4",Vector2(x+113,380),171)
  cv.txt(game.planets[j],x+113,497,18,WHITE,1,0,207)
  var k=str(j)
  var info="VISTA PREVIA" if j==4 else ("RÉCORD   "+str(game.profile.get_value("data",k+game.survival_core.record_key(),0)) if state.endless else ("COMPLETADO" if game.profile.get_value("data",k+"won",0) else str(game.goals[j])+"  COMBUSTIBLE"))
  cv.txt(info,x+113,533,14,c,1)
  cv.draw_rect(Rect2(x,565,226,55),c if on else Color("322654"))
  cv.txt("EXPLORAR" if j==4 else "JUGAR   >>",x+113,600,20,INK if on else WHITE,1,.12)
  cv.draw_rect(r,c if on else Color("574479"),false,3)
func archive():
 header("ARCHIVO XENOBIOLÓGICO")
 cv.btn("prev","<",355,154,65,46)
 cv.btn("next",">",860,154,65,46)
 cv.txt(game.planets[cv.page],640,189,28,LIME,1)
 for i in 5:
  var x=49+i*238
  var key=str(cv.page)
  var n=game.profile.get_value("data",key+"kills"+str(i),0)
  var seen=game.profile.get_value("data",key+"seen"+str(i),0)
  var opened=n>=(20 if i<4 else 1)
  var taken=game.profile.get_value("data",key+"host"+str(i),0)
  cv.panel(x,245,228,355,Color("201939"))
  cv.txt(game.species[cv.page][i] if seen else "???",x+115,293,20,WHITE,1,0,201)
  var center=Vector2(x+114,397)
  cv.sprite(cv.page*5+i,int(state.t*28.)%24,center,167,false,Color.WHITE if opened else INK)
  if opened and taken:cv.sprite(cv.page*5+i,int(state.t*28.)%24,center+Vector2(52,35),110,false,Color.WHITE,true)
  cv.txt(str(n)+" BAJAS",x+114,521,18,LIME if opened else VIOLET,1)
  cv.txt(str(game.lives[cv.page][i])+" PV" if opened else ("JEFE" if i==4 else "REQUIERE 20"),x+114,558,15,WHITE,1)
func help():
 header("CÓMO JUGAR")
 var lines=[
 ["01   MUÉVETE","WASD, flechas o arrastra. El parásito dispara solo al rival más cercano."],
 ["02   POSEE","Pulsa ESPACIO o POSEER cuando veas el aro turquesa. El rival debe tener 75 % de vida o menos."],
 ["03   ESQUIVA","Usa MAYÚS o DASH para atravesar ataques. Cambia de huésped cuando le quede un 40 % de vida."],
 ["04   EVOLUCIONA","Recoge orbes, elige tarjetas y compra órganos con E junto a la ruina violeta."],
 ["05   REGRESA","En campaña, sigue los indicadores dorados, reúne combustible, vence al jefe y vuelve a la cápsula."]]
 if cv.mobile:
  lines[0][1]="Arrastra el pulgar izquierdo para moverte. Los disparos son automáticos."
  lines[1][1]="Toca POSEER al ver el aro turquesa. El rival debe tener un 75 % de vida o menos."
  lines[2][1]="Toca ESQUIVAR para evitar ataques. Cambia de huésped cuando le quede un 40 % de vida."
  lines[3][1]="Recoge orbes, elige tarjetas y toca ÓRGANOS junto a la ruina violeta."
 for j in lines.size():
  cv.txt(lines[j][0],103,202+j*96,24,LIME,0,.09)
  cv.txt(lines[j][1],103,237+j*96,19,WHITE,0,0,1070)
