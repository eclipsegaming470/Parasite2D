extends RefCounted

const Catalog = preload("res://data/catalog.gd")

# Name, benefit, [cost stat, per-rank change], rarity, rank cap. The data lives in res://data/.
static var CARDS = Catalog.mutation_cards()
static var RARITY = Catalog.rarity_names()
static var TINT = Catalog.rarity_tints()
static var WEIGHTS = Catalog.rarity_weights()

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
