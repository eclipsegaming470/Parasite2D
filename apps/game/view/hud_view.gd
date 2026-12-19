extends RefCounted
# Dibujado de el HUD de partida (vida, cáscara, nivel, tiempo, jefe, combustible y racha). Dibuja sobre el lienzo (main.gd, cv) y solo lee el estado: sin reglas de juego.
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

func streak_hud():
 if state.combo>=2:
  var hue=GOLD if state.combo>=5 else CYAN
  cv.panel(908,117,266,68,Color(INK,.92))
  cv.txt("MASACRE" if state.combo>=50 else "COMBO",927,146,17,hue,0,0,92)
  cv.txt(str(state.combo),1053,146,21,WHITE,1,0,51)
  cv.txt(("×%.1f"%game.multiplier()).replace(".",","),1152,148,25+int(state.clocks.milestone*5),hue,2,0,71)
  cv.bar(929,161,222,8,state.clocks.combo/COMBO_WINDOW,hue)
 if state.clocks.reaction>0:
  var data=REACTIONS[state.reaction_id]
  cv.panel(26,186,298,42,Color(INK,.91))
  cv.txt(data[0].to_upper(),175,214,19,ELEMENT[data[3]],1,.08,271)

func hud():
 cv.btn("pause","II",1187,22,75,72 if cv.mobile else 51,false,"",25)
 if cv.mobile or state.stick>=0:
  var pad=state.anchor if state.stick>=0 else Vector2(147,512)
  cv.draw_circle(pad,72,Color(INK,.46))
  cv.draw_circle(pad,67,Color(WHITE,.42),false,3,true)
  for j in 4:
   var axis=Vector2.RIGHT.rotated(j*PI/2.)
   cv.draw_line(pad+axis*52,pad+axis*63,Color(WHITE,.6),4,true)
  var thumb=pad+(state.tip-state.anchor).limit_length(56) if state.stick>=0 else pad
  cv.draw_circle(thumb,30,Color(WHITE,.46))
  cv.draw_circle(thumb,30,Color(WHITE,.82),false,2,true)
 if state.planet==4:
  cv.txt(game.planets[4]+"   /   VISTA PREVIA",44,57,22)
  return
 cv.panel(23,18,336,86,Color(INK,.9))
 cv.sprite(20 if state.host<0 else state.planet*5+state.host,27,Vector2(71,60),83,false,Color.WHITE,state.host>=0)
 cv.txt("PARÁSITO D" if state.host<0 else game.species[state.planet][state.host].to_upper(),117,46,18,WHITE,0,.1,144)
 cv.txt("%d / %d"%[ceili(state.hp),ceili(game.maxhp())],335,45,16,LIME,2)
 cv.bar(115,56,216,13,state.hp/game.maxhp(),LIME)
 if state.host>=0:cv.bar(115,77,216,9,state.shell/state.shell_max,CYAN)
 else:cv.txt("SIN HUÉSPED",115,90,13,VIOLET)
 cv.panel(22,111,302,33,Color(INK,.9))
 cv.txt("NV. "+str(state.level),40,134,16)
 cv.bar(105,123,196,8,float(state.xp)/game.need(),VIOLET)
 cv.panel(471,16,338,70,Color(INK,.89))
 cv.txt(cv.timer(state.elapsed),640,53,31,WHITE,1,.08)
 cv.txt(("OLEADA   "+str(state.wave)) if state.endless else game.planets[state.planet].to_upper(),640,75,15,CYAN,1)
 if not state.boss.is_empty():
  cv.bar(444,117,392,13,state.boss.h/state.boss.cap,PINK)
  cv.txt(game.species[state.boss_world][4].to_upper()+("   "+cv.timer(state.clocks.escape) if state.endless else ""),640,109,17,WHITE,1)
 cv.panel(901,18,275,86,Color(INK,.9))
 cv.txt("PUNTOS" if state.endless else "COMBUSTIBLE",921,47,16,GOLD)
 cv.txt(str(state.score) if state.endless else "%d / %d"%[state.fuel,game.goals[state.planet]],1152,47,18,WHITE,2)
 cv.txt("BIOMASA",921,73,16,VIOLET)
 cv.txt(state.mass,1152,73,18,WHITE,2)
 cv.bar(922,85,228,6,float(state.fuel)/game.goals[state.planet] if not state.endless else fmod(state.elapsed,60.)/60.,GOLD)
 if not state.endless:
  cv.panel(22,621,468,77,Color(INK,.88))
  var s=game.missions[state.planet] if state.pieces<3 or not state.core else ("Vuelve a la Semilla" if game.ready_ship() else ("Reúne combustible" if state.defeated else "Derrota al jefe"))
  cv.txt(s,44,651,18,WHITE,0,0,422)
  cv.txt(("PILARES  " if state.planet==2 else "PIEZAS  ")+str(state.pieces)+"/3     "+("JEFE EN "+cv.timer(90-state.elapsed) if state.elapsed<90 else ("JEFE ABATIDO" if state.defeated else "JEFE ACTIVO")),44,680,16,GOLD)
 streak_hud()
 alerts()
 record_hint()
 performance_hint()
 if state.mutation_time>0:
  cv.panel(362,200,556,38,Color(INK,.9))
  cv.txt(state.mutation_message,640,226,20,GOLD,1,.06,522)
 if state.clocks.chain>0:cv.txt("SALTO EXTRA   %.1f"%state.clocks.chain,1139,515,20,LIME,1)
 if state.elite_host:cv.txt("ÉLITE   %.1f"%state.clocks.elite,45,172,19,GOLD)
 if state.clocks.notice>0:
  cv.panel(401,155,478,39,Color(INK,.84))
  cv.txt(state.notice,640,181,18,WHITE,1,0,453)
 if cv.mobile:
  if game.rel(state.shop).length()<2.4:cv.btn("shop","ÓRGANOS",520,575,240,78,true,"",24)
  cv.btn("dash","ESQUIVAR" if state.clocks.dash<=0 else "%.1f"%state.clocks.dash,856,575,173,97,false,"",22)
  cv.btn("possess","POSEER" if state.clocks.possess<=0 else "%.1f"%state.clocks.possess,1048,538,193,115,not state.target.is_empty(),"",27)
  return
 if game.rel(state.shop).length()<2.4:cv.btn("shop","E   ÓRGANOS",540,559,200,49,true,"",19)
 cv.btn("dash","DASH" if state.clocks.dash<=0 else "%.1f"%state.clocks.dash,933,627,119,64,false,"",20)
 cv.btn("possess","POSEER" if state.clocks.possess<=0 else "%.1f"%state.clocks.possess,1060,610,188,81,not state.target.is_empty(),"",26)
 cv.txt("MAYÚS",995,617,14,WHITE,1)
 cv.txt("ESPACIO",1156,599,14,WHITE,1)

# Avisos de ráfaga y cerco: flechas en el borde de la pantalla hacia donde saldrán los enemigos.
func alerts():
 for a in state.alerts:
  var pulse=.55+.45*sin(state.t*24.)
  for d in a.dirs:
   var edge=cv.project(d*9.)
   edge=Vector2(clampf(edge.x,56.,1224.),clampf(edge.y,150.,670.))
   var out=(edge-Vector2(640,380)).normalized()
   var side=out.orthogonal()
   cv.draw_colored_polygon(PackedVector2Array([edge+out*18.,edge-out*10.+side*14.,edge-out*10.-side*14.]),Color(PINK,pulse))

# Supervivencia: cuántos puntos faltan para el récord del mapa, discreto bajo el marcador.
func record_hint():
 if not state.endless or state.record_before<=0:return
 var missing=game.survival_core.points_to_record()
 if missing>0:cv.txt("RÉCORD  "+str(state.record_before)+"   /   FALTAN "+str(missing),1036,116,14,Color(WHITE,.62),1)
 else:cv.txt("¡NUEVO RÉCORD!",1036,116,16,GOLD,1)

# Solo en las compilaciones de depuración: FPS, enemigos y llamadas de dibujado, para medir el rendimiento jugando.
func performance_hint():
 if not OS.is_debug_build():return
 var calls=int(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME))
 cv.txt("FPS %d   ENEMIGOS %d   DIBUJOS %d"%[int(Engine.get_frames_per_second()),state.mobs.size(),calls],1268,703,13,Color(WHITE,.5),2)
