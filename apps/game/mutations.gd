extends RefCounted

# Name, benefit, [cost stat, per-rank change], rarity, rank cap.
const CARDS = [
 ["Cadencia","+30 % de cadencia",["shot",-10],0,4],
 ["Espinas","+1 espina por ráfaga",["rate",-12],0,4],
 ["Tentáculos","Barrido cada 1,7 s",["speed",-8],1,3],
 ["Ácido","Estallido corrosivo en área",["shot",-15],1,3],
 ["Regeneración","+2 PV cada 5 s",["power",-10],0,4],
 ["Magnetismo","+1,6 m de atracción",["pickup",-10],0,3],
 ["Simbiosis","+40 % de alcance e infección",["shell",-10],1,3],
 ["Festín","+60 de biomasa",["meal",-4],0,0],
 ["Frenesí","+50 % de daño",["life",-20],1,3],
 ["Hemorragia","Sangrado durante 4 s",["shot",-8],0,3],
 ["Bioelectricidad","Descarga entre 4 rivales",["range",-10],2,3],
 ["Esporas tóxicas","Nubes de veneno al matar",["speed",-6],2,3],
 ["Mandíbula voraz","Ejecuta comunes bajo 15 %",["life",-12],3,1],
 ["Láser ocular","Láser incendiario cada 3 s",["dash",20],3,2],
 ["Misiles orgánicos","Dos misiles de fuego cada 3 s",["rate",-10],2,2],
 ["Caparazón","-25 % de daño recibido",["speed",-15],1,1],
 ["Vampirismo","+1 PV por baja",["pickup",-40],1,2],
 ["Muda de piel","Revive una vez con 50 % PV",["life",-15],3,1],
 ["Barrera celular","Bloquea un golpe cada 10 s",["life",-10],2,1],
 ["Camuflaje","Esquiva con hielo y sigilo 2 s",["dash",25],2,1],
 ["Salto parasitario","Salto extra en 2 s",["shell",-15],3,1],
 ["Dominación","Posee rivales al 90 % de vida",["decay",25],2,1],
 ["Cuerpo explosivo","Detona al dejar un cuerpo",["duration",-20],3,1],
 ["Memoria genética","Copia el ataque previo 6 s",["host",-15],3,1],
 ["Simbiosis perfecta","+60 % de duración del cuerpo",["speed",-20],2,1],
 ["Infección múltiple","Tu exhuésped lucha 8 s",["decay",20],3,1],
 ["Usurpador","Posee élites al 40 % por 8 s",["elite",5],4,1],
 ["Enjambre","Dos crías que infectan",["shot",-10],2,2],
 ["Agujero biológico","Vórtice debilitante cada 7 s",["range",-15],3,1],
 ["Distorsión temporal","Al poseer, enfría y frena 3 s",["dash",20],3,1],
 ["Duplicación celular","Clon por 5 s cada 12 s",["power",-15],4,1],
 ["Evolución inestable","Otra mutación al azar",["taken",10],4,1]
]
const RARITY = ["COMÚN","INUSUAL","RARA","ÉPICA","LEGENDARIA"]
const TINT = [Color("eeeaff"),Color("70ff9a"),Color("50ceff"),Color("ce8cff"),Color("ffbf44")]
const WEIGHTS = [45,30,15,8,2]
const FUSIONS = [
 [3,11,"Pandemia","El ácido contagia veneno entre rivales."],
 [2,10,"Tormenta neural","El barrido también encadena rayos."],
 [1,0,"Ametralladora ósea","Las ráfagas perforan y disparan más rápido."],
 [16,4,"Sangre eterna","Las bajas aceleran la regeneración."],
 [27,30,"Reina de la colmena","El clon invoca cuatro crías adicionales."],
 [22,20,"Reacción en cadena","Cada explosión produce dos detonaciones más."]
]

static func partner(id):
 for pair in FUSIONS:
  if id==pair[0]:return pair[1]
  if id==pair[1]:return pair[0]
 return -1

const LABELS={
 "shot":"Daño de ráfaga","rate":"Cadencia","speed":"Velocidad","power":"Daño global",
 "pickup":"Curación de objetos","shell":"Resistencia del huésped","meal":"Vida actual",
 "life":"Vida máxima","range":"Alcance de ataque","dash":"Recarga de esquiva",
 "decay":"Deterioro","duration":"Duración del huésped","host":"Ataque del huésped",
 "elite":"Recarga tras élite","taken":"Daño recibido"
}

static func cost(id,ranks):
 var mate=partner(id)
 return CARDS[id][2][1]*(.5 if mate>=0 and ranks[mate]>0 else 1.)

# Rebuild from base so fusion discounts apply retroactively and never stack twice.
static func modifiers(ranks,organs):
 var m={}
 for key in LABELS:m[key]=1.
 m.elite=0.
 for k in ranks.size():
  if not ranks[k] or k==7:continue
  var key=CARDS[k][2][0]
  if key=="elite":m.elite=cost(k,ranks)
  else:m[key]*=pow(1.+cost(k,ranks)*.01,ranks[k])
 m.life=maxf(12.,30.*(1.+.05*organs[0])*m.life)
 m.speed=maxf(.6,m.speed*(1.+.03*organs[2]))
 m.taken=maxf(.3,m.taken*(1.-.03*organs[3])*(.75 if ranks[15] else 1.))
 m.power*=(1.+.5*ranks[8])*(1.+.03*organs[1])
 m.rate*=1.+.3*ranks[0]
 if ranks[0] and ranks[1]:m.rate*=.8/.54
 m.duration*=1.6 if ranks[24] else 1.
 m.decay*=1.-organs[4]*.03
 m.dash*=2.1
 m.range*=7.
 return m

static func draw(perks,excluded):
 var pools=[[],[],[],[],[]]
 for k in CARDS.size():
  var card=CARDS[k]
  if k in excluded or (card[4]>0 and perks[k]>=card[4]):continue
  pools[card[3]].append(k)
 var total=0
 for tier in pools.size():
  if not pools[tier].is_empty():total+=WEIGHTS[tier]
 if total==0:return -1
 var roll=randi_range(1,total)
 for tier in pools.size():
  if pools[tier].is_empty():continue
  roll-=WEIGHTS[tier]
  if roll<=0:return pools[tier].pick_random()
 return -1
