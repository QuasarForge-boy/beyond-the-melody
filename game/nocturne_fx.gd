extends RefCounted
## Visual echoes only. The eight folio recordings keep their own titles and cues.
const FOLIO = [0, 1, 2, 4, 5, 6, 7, 9]
const NUMERALS = ["I", "II", "III", "IV", "V", "VI", "VII", "VIII", "IX", "X"]
const MOVEMENTS = [
	{"id":1, "zh":"阴影序曲", "en":"Overture of Shadows",
	 "effect_zh":"倍增灯火与日光，显出魔力脉流与传送轨迹。", "effect_en":"Multiplies light and traces magic and teleport beams.",
	 "cost_zh":"光影低语，激起恐惧与偏执。", "cost_en":"Whispering shadows bring fear and paranoia."},
	{"id":2, "zh":"余晖波莱罗舞曲", "en":"Afterglow Bolero",
	 "effect_zh":"驱散战栗，强心充能三十六小时，可为护盾注入魔力。", "effect_en":"Dispels fear and fuels a shield with 36 hours of racing vitality.",
	 "cost_zh":"为第三乐章强心，沉迷变奏却会恍惚忘我。", "cost_en":"Primes the heart for the March, but its variations can induce a trance."},
	{"id":3, "zh":"潮汐进行曲", "en":"March of the Tides",
	 "effect_zh":"放慢时间感，引导灵魂靠近苍穹边缘。", "effect_en":"Slows perceived time and guides the soul to the Firmament.",
	 "cost_zh":"令人眩晕惊惧，未先奏波莱罗舞曲则难以承受。", "cost_en":"Vertigo and dread overwhelm a heart unprepared by the Bolero."},
	{"id":4, "zh":"黑暗奏鸣曲", "en":"Sonata of Darkness",
	 "effect_zh":"曲终复明，获得直面黑夜的定力。露娜曾以此治愈眼疾。", "effect_en":"Restores sight and resolve at the close. Luna once healed a plague of the eyes.",
	 "cost_zh":"中途光色尽失，演奏者暂时失明。", "cost_en":"Light and colour drain away in temporary blindness."},
	{"id":5, "zh":"星之圆舞曲", "en":"Waltz of the Stars",
	 "effect_zh":"融合第二、三乐章，仰望星空时心安顿悟。", "effect_en":"Weaves the Bolero and March into peace and insight under the stars.",
	 "cost_zh":"数日后因思念失散的姐妹而孤独难眠。", "cost_en":"Days later, longing for a lost sister steals sleep."},
	{"id":6, "zh":"月之挽歌", "en":"Lunar Dirge",
	 "effect_zh":"昔日明月帝国的集合令，以酷寒统一军阵步伐。", "effect_en":"An imperial muster that binds marching ranks through cold.",
	 "cost_zh":"曲终酷寒增至三倍，唯有重奏前五章才能解冻。", "cost_en":"The curse triples the cold. Only replaying movements I–V brings warmth."},
	{"id":7, "zh":"夜之悲歌", "en":"Elegy of Night",
	 "effect_zh":"借四颗附魔音石与护盾或唤夜者，开启通往遗忘领域的裂缝。", "effect_en":"Four enchanted stones and a shield, or Nightbringer, open a rift to oblivion.",
	 "cost_zh":"无防护时回声消失，瘫痪失忆后被抛至荒野。", "cost_en":"Without protection, silence, paralysis and amnesia precede exile in the wilds."},
	{"id":8, "zh":"暮光安魂曲", "en":"Twilight Requiem",
	 "effect_zh":"洋红与蓝光揭开被篡改的历史，显现迷失世界，稳住记忆与神志。", "effect_en":"Magenta and blue reveal rewritten history and the lost world, anchoring memory.",
	 "cost_zh":"反复依赖令心智逼近疯狂，甚至每小时须奏十遍。", "cost_en":"Dependence risks madness and can demand ten repetitions an hour."},
	{"id":9, "zh":"孤寂的二重奏", "en":"Duet of Solitude",
	 "effect_zh":"唯有与阿丽娅合奏，才能开启终章。", "effect_en":"Only a duet with Aria opens the final movement.",
	 "cost_zh":"残谱摧折理智，凡俗乐手合奏无效。", "cost_en":"The fragments shatter reason. No mortal partner can complete it."},
	{"id":10, "zh":"破晓将至", "en":"Before the Dawn",
	 "effect_zh":"依序完成前九章后可破除诅咒，重返生者领域。", "effect_en":"After I–IX in order, breaks the curse and restores the world of the living.",
	 "cost_zh":"历史被覆写，三年的爱、记忆与羁绊尽失。天琴放弃演奏。", "cost_en":"Rewriting history erases three years of love, memory and bonds. Lyra declines."}
]

var active := -1
var timer := 0.0
var phase := 0.0
var _intensity := 1.0
var banner := 0.0
var _cursor := -1
var _stars := []

func _init() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 6233
	for i in 96:
		_stars.append(Vector3(rng.randf_range(24, 1896), rng.randf(), rng.randf_range(0.6, 1.5)))

func clear() -> void:
	active = -1
	_cursor = -1
	timer = 0.0
	phase = 0.0
	banner = 0.0

func trigger(movement_idx: int, duration := 4.5, intensity := 1.0) -> void:
	active = clampi(movement_idx, 0, MOVEMENTS.size() - 1)
	_cursor = active
	timer = maxf(0.01, duration)
	_intensity = clampf(intensity, 0.0, 1.0)
	phase = 0.0
	banner = 0.0

func cycle() -> void:
	# Keep the preview position across a natural fade, reset on exit or Off.
	if _cursor == MOVEMENTS.size() - 1:
		clear()
	else:
		trigger(_cursor + 1)

func tick(dt: float) -> void:
	if active < 0:
		return
	phase += dt
	timer = maxf(0.0, timer - dt)
	banner = smoothstep(0.0, 0.48, phase) * smoothstep(0.0, 0.9, timer)
	if timer == 0.0:
		active = -1

func draw(c, g, show_title := true) -> void:
	if active < 0 or banner <= 0.0:
		return
	var a := _intensity * banner
	var center := Vector2(960, 540)
	match active:
		0:
			for x in [0, 1620]:
				c.draw_texture_rect(g.halo, Rect2(x - 300, -460, 900, 2000), false, Color("231747", a * 0.32))
			g.light(c, center, 1180, Color("ffedb8", a * (0.17 + 0.23 * exp(-phase))))
			g.light(c, center, 500, Color("ffffec", a * 0.2))
		1:
			for i in 4:
				var u := fposmod(phase * 0.48 + (i % 2) * 0.13 + floorf(i * 0.5) * 0.5, 1.0)
				var pulse := a * sin(PI * u)
				c.draw_arc(center, 80 + 770 * u, 0, TAU, 160, Color("ffaf54", pulse * 0.09), 17, true)
				c.draw_arc(center, 80 + 770 * u, 0, TAU, 160, Color("ffda85", pulse * 0.42), 2, true)
		2, 6, 8:
			_ribbons(c, a)
		3:
			var u := smoothstep(0.45, 2.8, phase)
			c.draw_rect(g.Rect, Color("100d26", a * 0.56 * (1.0 - u)))
			g.light(c, center, 1400, Color("fff5df", a * 0.17 * u))
		4, 7, 9:
			if active == 9:
				c.draw_texture_rect(g.halo, Rect2(-900, 42, 3720, 1050), false, Color("ffae84", a * 0.39))
			_motes(c, g, a)
		5:
			for i in 3:
				var r := 487.0 + i * 29 + 9 * sin(phase * 1.6 - i)
				c.draw_set_transform(center, 0, Vector2(1.79, 1))
				c.draw_arc(Vector2.ZERO, r, 0, TAU, 192, Color("a1daff", a * 0.12), 26, true)
				c.draw_arc(Vector2.ZERO, r, 0, TAU, 192, Color("e7ffff", a * 0.52), 2, true)
				c.draw_set_transform(Vector2.ZERO)
				for j in 36:
					var p := center + Vector2.from_angle(j * TAU / 36 + i * 0.04) * Vector2(1.79, 1) * r
					g.collect.reader.ornament(c, p, Color("cef5ff", a * 0.8), 5 + 3 * sin(j + phase))
	if !show_title:return
	var score = MOVEMENTS[active]
	var caption = g.d.nocturneLabel + " " + NUMERALS[active] + "  ·  " + (score.zh if g.locale == "zh_CN" else score.en)
	c.draw_texture_rect(g.halo, Rect2(610, -43, 700, 136), false, Color("110d29", 0.93 * banner))
	g.collect.reader.fit(g, c, caption, Vector2(960, 37), 546, g.italic, 26, Color("fff0c2", banner))

func _ribbons(c, a: float) -> void:
	for i in (5 if active == 2 else 2):
		var points := PackedVector2Array()
		var tint := Color("8bc2e4")
		for j in 161:
			var u := j / 160.0
			var x := u * 1920
			match active:
				2:
					points.append(Vector2(x, 420 + i * 81 + 235 * sin(PI * u) + 19 * sin(phase * 1.4 + 9 * u - i * 0.5)))
				6:
					tint = Color("ae77ff" if i == 0 else "67efbf")
					points.append(Vector2(x, 375 - 236 * sin(PI * u) + 15 * sin(18 * u + phase * 2 + 2 * i)))
				8:
					tint = Color("bcf4cb" if i == 0 else "ce98ff")
					var angle := TAU * u
					var orbit := Vector2(451 * cos(angle), 255 * sin(angle)).rotated((i * 2 - 1) * (0.28 + 0.1 * sin(phase)))
					points.append(Vector2(791 + i * 338, 503) + orbit)
		c.draw_polyline(points, Color(tint, a * 0.08), 32, true)
		c.draw_polyline(points, Color(tint, a * 0.19), 8, true)
		c.draw_polyline(points, Color(tint, a * 0.62), 1.8, true)
		if active == 8:
			var p = points[int(phase * 32 + i * 80) % 160]
			c.draw_circle(p, 6, Color("ffe4a0", a), true, -1, true)

func _motes(c, g, a: float) -> void:
	for i in _stars.size():
		var star: Vector3 = _stars[i]
		var u := fposmod(star.y - phase * star.z * (0.014 if active == 4 else 0.073), 1.0)
		var pos := Vector2(star.x + 17 * sin(i + phase * 0.8), 25 + u * (440 if active == 4 else 855))
		var tint := Color("fff6cd")
		if active == 7:
			tint = Color("ff71df" if i % 2 else "61caff")
		var glow := a * sin(PI * u) * (0.76 + 0.24 * sin(i + phase * 2))
		g.light(c, pos, star.z * 31, Color(tint, glow * 0.58))
		g.collect.reader.ornament(c, pos, Color(tint, glow), star.z * (8 if active == 7 else 5))
		c.draw_circle(pos, 1.7 * star.z, Color("fffcec", glow), true, -1, true)
