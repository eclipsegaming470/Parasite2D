extends RefCounted
# Dibujado de los modales (pausa, tienda, recetas, métricas, reacciones y tarjetas de mutación). Dibuja sobre el lienzo (main.gd, cv) y solo lee el estado: sin reglas de juego.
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

func reaction_book():
 cv.txt("REACCIONES",640,66,44,LIME,1,.09)
 cv.txt("Hielo · Camuflaje y Distorsión     /     Fuego · Láser, Misiles y Cuerpo explosivo     /     Infección · Simbiosis y Enjambre",640,109,18,WHITE,1,0,1160)
 for j in REACTIONS.size():
  var row=REACTIONS[j]
  var y=137+j*59
  cv.panel(64,y,1152,51,Color("201a38"))
  cv.draw_rect(Rect2(73,y,5,51),ELEMENT[row[3]])
  cv.txt(row[0],94,y+33,21,ELEMENT[row[3]],0,.05,287)
  cv.txt(row[1],393,y+33,19,WHITE,0,0,317)
  cv.txt(row[2],725,y+33,18,Color("ded5ff"),0,0,469)
 cv.txt("Encadena bajas en 4 s. Con 5, 10, 20, 35 y 50 bajas ganas ×1,2, ×1,5, ×2, ×3 y ×5 puntos.",640,589,19,GOLD,1,0,1140)
 cv.btn("pause","VOLVER",490,617,300,62,true)

func mutation_art(id,center,size):
 var sheet=cv.tex("mutations"+str(int(id/16)))
 var cell=sheet.get_size()/4.
 var region=Rect2(Vector2(id%4,int(id%16/4))*cell,cell).grow(-1.)
 cv.draw_texture_rect_region(sheet,Rect2(center-Vector2.ONE*size*.5,Vector2.ONE*size),region)

func metric(key,m):
 match key:
  "life":return "%d PV"%ceili(m.life)
  "meal":return "%d PV"%ceili(state.hp)
  "range":return ("%.1f m"%m.range).replace(".",",")
  "dash":return ("%.2f s"%m.dash).replace(".",",")
  "elite":return ("%.2f s"%(m.elite+(10. if state.endless else .45))).replace(".",",")
 return "%d %%"%roundi(m[key]*100.)

func price_text(id):
 var key=game.cards[id][2][0]
 if key=="meal":return "Pierdes 4 PV · Mínimo 1"
 var n=Mutations.cost(id,state.perks)
 var amount=("%d"%absf(n) if n==roundf(n) else "%.1f"%absf(n))+(" s" if key=="elite" else " %")
 return ("+" if n>0 else "-")+amount.replace(".",",")+" "+Mutations.LABELS[key].to_lower()

func metrics_view():
 cv.txt("ESTADÍSTICAS",640,84,46,WHITE,1,.1)
 cv.txt("Los porcentajes parten del 100 % base. Fusionar reduce ambos sacrificios a la mitad.",640,125,19,VIOLET,1)
 var j=0
 for key in Mutations.LABELS:
  if key=="meal":continue
  var x=110+540*(j/7)
  var y=158+(j%7)*58
  cv.panel(x,y,520,49,Color("211a40"))
  cv.txt(Mutations.LABELS[key],x+24,y+32,20,WHITE)
  cv.txt(metric(key,state.mods),x+490,y+33,22,CYAN,2)
  j+=1
 cv.txt("Mejor combo   %d bajas     /     Puntos   %d"%[state.best_combo,state.score],640,602,21,GOLD,1)
 cv.btn("pause","VOLVER",490,630,300,58,true)

func mutation_cards():
 cv.txt("NIVEL  %02d"%state.level,640,41,19,LIME,1,.1)
 cv.txt("ELIGE TU MUTACIÓN",640,92,46,WHITE,1,.1)
 for i in state.offer.size():
  var id=state.offer[i]
  var data=game.cards[id]
  var tier=data[3]
  var hue=Mutations.TINT[tier]
  var cx=640+(i-(state.offer.size()-1)*.5)*389.
  var rect=Rect2(cx-179,121,358,501)
  var over=rect.has_point(cv.mouse)
  var y=rect.position.y-(7 if over else 0)
  var pulse=.5+.5*sin(state.t*3.+i*1.5)
  var outer=Rect2(cx-179,y,358,501)
  cv.buttons.append({"id":"card"+str(i),"r":outer.merge(rect)})
  cv.light(Vector2(cx,y+190),268,Color(hue,.11+.07*pulse))
  cv.draw_rect(outer,Color("19152f"))
  cv.draw_rect(Rect2(cx-177,y+2,354,254),Color("020108"))
  mutation_art(id,Vector2(cx,y+144),206)
  AttackArt.preview(cv,id,Vector2(cx,y+144),cv.card_seconds)
  cv.draw_rect(Rect2(cx-177,y+2,354,31),hue.darkened(.72))
  for j in tier+1:
   var u=cx-157+j*15
   cv.poly([u-5,y+18,u,y+11,u+5,y+18,u,y+25],hue)
  cv.txt(Mutations.RARITY[tier],cx, y+24,17,hue,1,.08)
  cv.txt("NV. "+str(state.perks[id]+1) if data[4]>1 else ("ÚNICA" if data[4] else "USAR"),cx+163,y+24,15,WHITE,2)
  cv.draw_rect(Rect2(cx-178,y+255,356,2),Color(hue,.55))
  cv.draw_rect(outer,WHITE if over else Color(hue,.56+.37*pulse),false,3.)
  for sign_x in [-1,1]:
   var u=cx+sign_x*179
   var off=fposmod(state.t*114.+i*147.,501.)
   cv.draw_line(Vector2(u,y+off),Vector2(u,y+minf(501.,off+46)),hue,4.)
   cv.draw_line(Vector2(u,y+257),Vector2(u-sign_x*52,y+257),hue,4.)
  cv.txt(data[0].to_upper(),cx,y+300,28,WHITE,1,.08,329)
  var benefit=data[1]
  if id==31:benefit="Obtén "+game.cards[state.bonus_id if state.bonus_id>=0 else 7][0]
  cv.txt(benefit,cx,y+330,20,Color("94ffae"),1,0,325)
  cv.txt(price_text(id),cx,y+356,19,Color("ff8697"),1,0,326)
  var key=data[2][0]
  var before=metric(key,state.mods)
  var after=metric(key,state.previews[id])
  if key=="meal":after="%d PV"%ceili(maxf(1.,state.hp-4.))
  cv.txt(before,cx-23,y+380,18,WHITE,2,0,130)
  cv.txt(after,cx+23,y+380,18,WHITE,0,0,130)
  cv.draw_line(Vector2(cx-12,y+374),Vector2(cx+10,y+374),VIOLET,2)
  cv.poly([cx+5,y+369,cx+13,y+374,cx+5,y+379],VIOLET)
  var buddy=Mutations.partner(id)
  var fusion=""
  var hint=""
  if buddy>=0:
   for pair in Mutations.FUSIONS:
    if id!=pair[0] and id!=pair[1]:continue
    if state.perks[buddy] and not state.perks[id]:fusion=pair[2]
    elif not state.perks[buddy]:hint="Combina con "+game.cards[buddy][0]
    else:hint="Activa · "+pair[2]
  if id==31:
   hint=price_text(state.bonus_id if state.bonus_id>=0 else 7)
   hue=GOLD
  if fusion!="":
   cv.panel(cx-165,y+387,330,29,Color("533b22"))
   cv.txt("FUSIÓN  ·  "+fusion,cx,y+408,17,GOLD,1,.05,309)
  elif hint!="":cv.txt(hint,cx,y+407,17,Color("ff8697") if id==31 else hue,1,0,321)
  elif data[4]>1:
   for j in data[4]:
    cv.draw_rect(Rect2(cx-data[4]*17+j*34,y+399,30,6),hue if j<=state.perks[id] else Color("494761"))
  var label="FUSIONAR" if fusion!="" else "ELEGIR"
  if not cv.mobile:label=str(i+1)+"    "+label
  cv.panel(cx-155,y+424,310,57,WHITE if over else (GOLD if fusion!="" else hue))
  cv.txt(label,cx,y+461,24,INK,1,.11)
 if state.rerolls>0:cv.btn("reroll","CAMBIAR   ×"+str(state.rerolls),237,642,322,55,false,"",19)
 cv.btn("pass",("" if cv.mobile else "0    ")+"RECHAZAR   +%d BIOMASA"%PASS_REWARD,595 if state.rerolls>0 else 428,642,424,55,false,"",19)

func fusion_book():
 cv.txt("FUSIONES",640,78,46,WHITE,1,.1)
 cv.txt("Cada fusión reduce a la mitad los dos sacrificios. Tus mutaciones aparecen a color.",640,115,19,VIOLET,1)
 for j in Mutations.FUSIONS.size():
  var pair=Mutations.FUSIONS[j]
  var x=55+594*(j%2)
  var y=146+147*int(j/2)
  var c=GOLD if j in state.fusions else WHITE
  cv.draw_rect(Rect2(x,y,574,130),Color("191530"))
  cv.draw_rect(Rect2(x,y,4,130),c)
  for index in 2:
   var id=pair[index]
   var center=Vector2(x+44+80*index,y+65)
   mutation_art(id,center,65)
   if not state.perks[id]:cv.draw_rect(Rect2(center-Vector2(33,33),Vector2(66,66)),Color(INK,.72))
   else:cv.draw_rect(Rect2(center-Vector2(33,33),Vector2(66,66)),LIME,false,2)
  cv.txt("+",x+84,y+71,18,c,1)
  cv.txt(pair[2].to_upper(),x+173,y+38,23,c,0,.08,386)
  cv.txt(game.cards[pair[0]][0]+" + "+game.cards[pair[1]][0],x+173,y+70,18,LIME,0,0,385)
  cv.txt(pair[3],x+173,y+100,17,WHITE,0,0,385)
 cv.btn("pause","VOLVER",490,608,300,66,true)

func modal():
 cv.draw_rect(Rect2(0,0,1280,720),Color(INK,.83))
 if state.mode=="cards":mutation_cards()
 elif state.mode=="recipes":fusion_book()
 elif state.mode=="metrics":metrics_view()
 elif state.mode=="reactions":reaction_book()
 elif state.mode=="shop":
  cv.txt("ÓRGANOS   /   "+str(state.mass)+" BIOMASA",640,128,38,VIOLET,1)
  for i in 5:
   var price=30+state.stats[i]*15
   cv.txt(organs[i]+"   "+str(state.stats[i])+"/10",376,221+i*71,22)
   cv.btn("buy"+str(i),"+"+("5" if i==0 else "3")+" %     /     "+str(price),665,186+i*71,244,49,state.mass>=price and state.stats[i]<10,"",19)
  cv.btn("play","CONTINUAR",490,580,300,58,true)
 else:
  var paused=state.mode=="pause"
  if state.endless and state.mode=="lost":
   death_screen()
   cv.audio_btn()
   return
  cv.txt("PAUSA" if paused else ("EXTRACCIÓN COMPLETA" if state.mode=="win" else "FIN DE LA EXPEDICIÓN"),640,232,59,LIME if state.mode!="lost" else PINK,1,.12)
  cv.txt(cv.timer(state.elapsed)+"      /      "+str(state.kills)+" BAJAS      /      "+str(state.score)+" PUNTOS",640,303,23,WHITE,1)
  cv.btn("play" if paused else "again","CONTINUAR" if paused else "REINTENTAR",478,360,324,68,true)
  cv.btn("home","MENÚ PRINCIPAL",478,447,324,61)
  if paused and state.planet!=4:
   cv.btn("recipes","FUSIONES   %d / 6"%state.fusions.size(),132,529,324,61)
   cv.btn("metrics","ESTADÍSTICAS",478,529,324,61)
   cv.btn("reactions","REACCIONES",824,529,324,61)
   cv.btn("impact","IMPACTO   %d %%"%int(state.impact_scale*100),478,611,324,57,false,"",18)
  cv.audio_btn()

# Fin de una partida de Supervivencia: el tiempo sobrevivido en grande, los puntos y lo que faltó para el récord.
func death_screen():
 cv.txt("FIN DE LA EXPEDICIÓN",640,130,34,PINK,1,.12)
 cv.txt(cv.timer(state.elapsed),640,262,112,WHITE,1,.06)
 cv.txt("TIEMPO SOBREVIVIDO",640,300,18,VIOLET,1,.12)
 cv.txt(str(state.score)+" PUNTOS      /      "+str(state.kills)+" BAJAS",640,356,28,GOLD,1)
 if state.new_record:cv.txt("¡NUEVO RÉCORD!",640,402,32,LIME,1,.1)
 elif state.record_before>0:cv.txt("Faltaron %d puntos para el récord (%d)"%[state.record_before-state.score+1,state.record_before],640,402,22,WHITE,1)
 cv.btn("again","REINTENTAR",440,440,400,78,true)
 cv.btn("home","MENÚ PRINCIPAL",478,540,324,61)
