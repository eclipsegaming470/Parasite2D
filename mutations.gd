extends RefCounted

# Stable atlas order. Name, two lines of copy, rarity, rank cap (0 = consumable).
const CARDS = [
 ["Cadencia","Aumenta un 25 % la","frecuencia de disparo.",0,4],
 ["Espinas","Lanza una espina extra","en cada ráfaga.",0,4],
 ["Tentáculos","Barre y empuja a los rivales","cercanos cada 1,7 s.",1,3],
 ["Ácido","El primer impacto de cada","ráfaga causa daño en área.",1,3],
 ["Regeneración","Recupera 2 PV","cada 5 segundos.",0,4],
 ["Magnetismo","Atrae orbes y recursos","desde un 48 % más lejos.",0,3],
 ["Simbiosis","Aumenta un 30 % el","alcance de posesión.",1,3],
 ["Festín","Recibe 60 de biomasa","para comprar órganos.",0,0],
 ["Frenesí","Gana un 40 % de daño.","Pierdes un 10 % de vida máx.",1,3],
 ["Hemorragia","Tus ataques provocan","sangrado durante 4 s.",0,3],
 ["Bioelectricidad","Cada 2 s, una descarga","salta entre 4 enemigos.",2,3],
 ["Esporas tóxicas","Cada baja deja una nube","de veneno durante 3 s.",2,3],
 ["Mandíbula voraz","Ejecuta rivales comunes","por debajo del 15 % de vida.",3,1],
 ["Láser ocular","Un rayo perfora enemigos","en línea recta cada 3 s.",3,2],
 ["Misiles orgánicos","Lanza dos larvas guiadas","cada 3 segundos.",2,2],
 ["Caparazón","Reduce un 20 % el daño","de los ataques recibidos.",1,1],
 ["Vampirismo","Recupera 1 PV","por cada baja.",1,2],
 ["Muda de piel","Evita una muerte y vuelve","con la mitad de tu vida.",3,1],
 ["Barrera celular","Bloquea un impacto.","Se recarga en 10 s.",2,1],
 ["Camuflaje","Al esquivar, los enemigos","te pierden de vista 2 s.",2,1],
 ["Salto parasitario","Tras poseer, salta a otro","huésped en menos de 2 s.",3,1],
 ["Dominación","Posee a rivales con hasta","el 90 % de su vida.",2,1],
 ["Cuerpo explosivo","Al dejar un cuerpo, detónalo","para dañar a los rivales.",3,1],
 ["Memoria genética","Conserva el ataque anterior","durante 6 segundos.",3,1],
 ["Simbiosis perfecta","Tu huésped se deteriora","un 40 % más despacio.",2,1],
 ["Infección múltiple","El huésped que dejas","lucha a tu lado 8 s.",3,1],
 ["Usurpador","Controla élites al 40 %","de vida o menos por 8 s.",4,1],
 ["Enjambre","Dos crías te acompañan","y atacan a tus rivales.",2,2],
 ["Agujero biológico","Cada 7 s, un vórtice atrae","enemigos durante 2,5 s.",3,1],
 ["Distorsión temporal","Al poseer, ralentiza rivales","y proyectiles durante 3 s.",3,1],
 ["Duplicación celular","Un clon replica tus ráfagas","5 s de cada 12.",4,1],
 ["Evolución inestable","Obtén otra mutación al azar.","Recibirás un 10 % más de daño.",4,1]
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
