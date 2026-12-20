extends RefCounted
## Two short mono loops, synthesised once. Silence between the metal taps is the inhale.
const RATE = 22050
var chain_loop
var fire_loop

func loop(samples):
	var clip = AudioStreamWAV.new()
	clip.format = AudioStreamWAV.FORMAT_16_BITS
	clip.mix_rate = RATE
	clip.loop_mode = AudioStreamWAV.LOOP_FORWARD
	clip.loop_end = samples.size()/2
	clip.data = samples
	return clip

func chains():
	if chain_loop:return chain_loop
	var pcm = PackedByteArray()
	pcm.resize(roundi(RATE*4.8)*2)
	for hit in [.16,.234,.89,1.51,1.59]:
		for i in int(RATE*.48):
			var t = i/float(RATE)
			var k = (roundi(hit*RATE)+i)*2
			var tone = sin(TAU*t*(1350.+hit*60.))+.5*sin(TAU*t*2473.)+.31*sin(TAU*t*3539.)
			pcm.encode_s16(k,pcm.decode_s16(k)+roundi(4800.*tone*exp(-t*16.)*smoothstep(0.,.003,t)))
	chain_loop = loop(pcm)
	return chain_loop

func fire():
	if fire_loop:return fire_loop
	var random = RandomNumberGenerator.new()
	random.seed = 3418
	var pcm = PackedByteArray()
	pcm.resize(RATE*12)
	var low = 0.
	var pop = 0.
	for i in RATE*6:
		var noise = random.randf_range(-1.,1.)
		low = lerpf(low,noise,.065)
		if random.randf()<.00026:pop = random.randf_range(.07,.4)
		pop *= .993
		var fade = smoothstep(0.,240.,minf(i,RATE*6-i))
		pcm.encode_s16(i*2,roundi(23500.*fade*(.24*low+noise*pop)))
	fire_loop = loop(pcm)
	return fire_loop
