extends Node
var sounds={}
var enabled=true
var music: AudioStreamPlayer
func synth(f,end,dur,noise=0.0):
 var wave=AudioStreamWAV.new()
 wave.mix_rate=22050
 wave.format=AudioStreamWAV.FORMAT_16_BITS
 var data=PackedByteArray()
 var count=int(22050*dur)
 data.resize(count*2)
 var phase=0.
 for i in count:
  var t=float(i)/count
  phase+=TAU*lerpf(f,end,t)/22050.
  var a=sin(phase)*(.78-noise)+sin(phase*2)*.12+randf_range(-noise,noise)
  data.encode_s16(i*2,int(a*26000*(1-t)*(1-t)*minf(1.,i*.04)))
 wave.data=data
 return wave
func _ready():
 sounds.spark=synth(1610.,90.,.23,.18)
 sounds.fusion=synth(265.,1370.,.76)
 sounds.spell=synth(1250.,155.,.34,.05)
 sounds.lash=synth(308.,50.,.33,.24)
 sounds.spines=synth(1280.,205.,.14,.15)
 sounds.acid=synth(215.,730.,.23,.42)
 sounds.shot=synth(790.,98.,.14)
 sounds.hit=synth(153.,30.,.21,.39)
 sounds.pick=synth(820.,1470.,.16)
 sounds.boom=synth(110.,24.,.45,.31)
 sounds.leap=synth(110.,960.,.45,.08)
 sounds.ui=synth(495.,740.,.19)
 var loop=AudioStreamWAV.new()
 loop.mix_rate=22050
 loop.format=AudioStreamWAV.FORMAT_16_BITS
 var data=PackedByteArray()
 var beat=2362
 data.resize(beat*128*2)
 var bass=[55.,55.,65.406,49.]
 for j in 128:
  var hz=bass[j/32]
  for i in beat:
   var t=i/22050.
   var a=0.
   var b=t+(j%4)*beat/22050.
   a+=.43*sin(6.283*(48.*b+2.2*(1.-exp(-42.*b))))*exp(-13.*b)
   if j%4>=2:a+=.23*(sin(TAU*hz*b)+.38*sin(TAU*hz*2*b))*sin(PI*i/beat)
   if j%8==4:a+=randf_range(-.25,.25)*exp(-26*t)
   if j%2==0:a+=randf_range(-.15,.15)*exp(-65*t)
   if j%8 in [0,3,6]:
    var note=hz*[4.,6.,8.,12.,8.,6.,4.,8.][(j/3)%8]
    a+=.105*sin(TAU*note*t+sin(TAU*note*2*t)*.5)*exp(-32*t)
   data.encode_s16((beat*j+i)*2,int(a*22000))
 loop.data=data
 loop.loop_end=128*beat
 loop.loop_mode=AudioStreamWAV.LOOP_FORWARD
 music=AudioStreamPlayer.new()
 add_child(music)
 # The Web sample backend duplicates the full WAV every time it loops.
 # Use the streaming mixer for music and one-shots in the preview.
 music.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
 music.stream=loop
 music.volume_db=-12
func play(id,db=-7):
 if not enabled or get_child_count()>22:return
 var player=AudioStreamPlayer.new()
 add_child(player)
 player.playback_type=AudioServer.PLAYBACK_TYPE_STREAM
 player.stream=sounds[id]
 player.pitch_scale=randf_range(.93,1.08)
 player.volume_db=db
 player.finished.connect(player.queue_free)
 player.play()
