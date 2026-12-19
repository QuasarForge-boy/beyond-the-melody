extends RefCounted
# Two separate slots. The recovery copy survives interruption between the renames.
const FIELDS=["stage","act","age","x","cam","rain","cold","t","lines","index","reading","after","options","pick","choices","song","cursor","played","heard","demo","phrase_gap","paper_age","quality"]
const LIFE=["faces","comfort","events","era","moves"]
var prefix="user://"
func file(slot):
	return prefix+slot+".leaf"
func exists(slot):
	return FileAccess.file_exists(file(slot)) or FileAccess.file_exists(file(slot)+".bak")
func write_slot(g,slot):
	var data={"schema":1,"language":g.locale,"visit":g.collect.visit,"life":{},"facing":g.lyra.facing}
	for k in FIELDS: data[k]=g.get(k)
	for k in LIFE: data.life[k]=g.mem.get(k)
	var name=file(slot)
	var f=FileAccess.open(name+".new",FileAccess.WRITE)
	if !f:return false
	f.store_var(data)
	f.flush()
	var ok=f.get_error()==OK
	f.close()
	if !ok: return false
	if FileAccess.file_exists(name):
		if FileAccess.file_exists(name+".bak"): DirAccess.remove_absolute(name+".bak")
		if DirAccess.rename_absolute(name,name+".bak")!=OK: return false
	return DirAccess.rename_absolute(name+".new",name)==OK
func read_leaf(path):
	if !FileAccess.file_exists(path):return null
	var f=FileAccess.open(path,FileAccess.READ)
	if !f or f.get_length()>400000 or f.get_length()<12: return null
	var data=f.get_var(false)
	f.close()
	if !(data is Dictionary) or data.get("schema")!=1 or !data.has_all(FIELDS) or !data.has("life"): return null
	if !data.life.has_all(LIFE) or data.life.faces.size()!=3:return null
	if data.stage not in ["desk","intro","page","popup","vista","lane","pass","dream","veil","coda","home","end"]:return null
	if data.act<0 or data.act>10 or data.song < -1 or data.song>4 or data.quality not in [0,1,2]:return null
	if !data.lines.is_empty() and (data.index<0 or data.index>=data.lines.size()):return null
	return data
func restore(g,slot):
	var data=read_leaf(file(slot))
	if data==null:data=read_leaf(file(slot)+".bak")
	if data==null:return false
	for k in FIELDS: g.set(k,data[k])
	for k in LIFE: g.mem.set(k,data.life[k])
	if g.town:g.town.reset(g.HOMES,g.mem.moves)
	if g.song>=0 and g.played>=g.TUNES[g.song].size() and g.phrase_gap<=0.:
		g.demo=0.
		g.phrase_gap=1.6
	g.collect.visit=data.get("visit",false)
	g.reset_motion()
	g.lyra.facing=data.facing
	g.velocity=0.
	g.target=-1.
	g.focus=-1
	g.scene_before=null
	g.cut=0.
	g.msg_time=0.
	g.lockout=false
	g.paused=false
	g.journal=false
	g.handoff=false
	g.pulse.fill(0.)
	g.prepare_ink()
	if g.after=="second" and g.index in [8,9,10]:
		g.handoff=true
		g.letter(4,g.d.signature,686,305,548,g.pen,44,true)
	if data.get("language","en")!=g.locale:g.collect.translate()
	g.collect.focus=-1
	g.apply_quality()
	return true

