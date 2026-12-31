extends Node
## Short non-musical effects. A private generator leaves campaign randomness untouched.
const RATE=22050
var muted=false
var wind=AudioStreamPlayer.new()
var taps=AudioStreamPlayer.new()
var impacts=AudioStreamPlayer.new()
var labour=AudioStreamPlayer.new()
var rng=RandomNumberGenerator.new()
var contact_cooldown=0.0
var previous_work=-1.0
var previous_hit=null

func _ready():
	rng.seed=301
	for player in [wind,taps,impacts,labour]: add_child(player)
	wind.stream=sample(9.0,"wind")
	wind.volume_db=-18
	taps.stream=sample(0.09,"tap")
	taps.volume_db=-13
	impacts.stream=sample(0.32,"impact")
	impacts.volume_db=-9
	labour.stream=sample(0.22,"chop")
	labour.volume_db=-12
	wind.play()

func sample(seconds:float,kind:String):
	var wav=AudioStreamWAV.new()
	wav.mix_rate=RATE
	wav.format=AudioStreamWAV.FORMAT_16_BITS
	var count=int(seconds*RATE)
	var pcm=PackedByteArray()
	pcm.resize(count*2)
	var low=0.0
	var high=0.0
	for i in count:
		var t=float(i)/RATE
		var noise=rng.randf_range(-1,1)
		low+=0.062*(noise-low)
		high+=0.34*(noise-high)
		var v:float
		match kind:
			"wind":
				var phase=TAU*t/seconds
				v=(low+high*0.11)*(0.68+0.17*sin(phase*2)+0.09*sin(phase*5))
			"tap":
				v=(0.58*high+0.38*sin(4360*t)+0.16*sin(7150*t))*exp(-65*t)
			"impact":
				v=low*2.7*exp(-14*t)+noise*0.46*exp(-57*t)+0.24*sin((764-1120*t)*t)*exp(-22*t)
			"chop":
				v=(high+0.34*sin(1700*t))*exp(-30*t)+0.2*sin(830*t)*exp(-20*t)
		var fade=minf(1.0,minf(i,count-1-i)/(500 if kind=="wind" else 20))
		pcm.encode_s16(2*i,roundi(clampf(v,-1,1)*fade*31000))
	wav.data=pcm
	if kind=="wind":
		wav.loop_mode=AudioStreamWAV.LOOP_FORWARD
		wav.loop_end=count
	return wav

func toggle():
	muted=not muted
	if muted:
		for player in [wind,taps,impacts,labour]: player.stop()
	else: wind.play()

func click():
	if not muted:
		taps.pitch_scale=rng.randf_range(0.96,1.05)
		taps.play()

func _process(delta):
	var g=get_parent().company
	if muted or not g.active or g.paused or g.hud.camp_ui.clock_stopped(): return
	contact_cooldown-=delta
	if g.raid.active:
		if g.raid.marks and contact_cooldown<=0:
			var hit=g.raid.marks.back()
			if hit.age<0.17 and not is_same(hit,previous_hit):
				previous_hit=hit
				impacts.pitch_scale=rng.randf_range(0.85,1.19)
				impacts.play()
				contact_cooldown=0.11
	elif g.work.bursts and g.work.bursts.back()[1]!=previous_work:
		previous_work=g.work.bursts.back()[1]
		var pos=g.work.bursts.back()[0].position
		if Vector2(pos.x,pos.z).distance_to(g.focus)<g.distance:
			labour.pitch_scale=rng.randf_range(0.9,1.14)
			labour.play()

func _exit_tree():
	for player in [wind,taps,impacts,labour]:
		player.stop()
		player.stream=null
