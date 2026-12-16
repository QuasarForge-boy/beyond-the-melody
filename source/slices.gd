extends SceneTree
# Native asset import for the two-up original paintings. Only discard transparent margins.
func _initialize():
	var library=ProjectSettings.globalize_path("res://art/cast/")
	var sheets={
		"sunlit":["calm_smile","wistful_ear_droop"],
		"solitude":["rain_tears_hooded","boundary_cold_shiver"],
		"answering":["lyre_eyes_closed","serene_acceptance"],
		"friends":["honeycomb","stitch"],
		"readers":["folio","alder"],
		"parade":["umber","iris"]}
	for key in sheets:
		var path=ProjectSettings.globalize_path("res://../source/paint/"+key+".png")
		if !FileAccess.file_exists(path): continue
		var img=Image.load_from_file(path)
		var w=img.get_width()
		var h=img.get_height()
		var split=w/2
		var smallest=INF
		for col in range(int(w*.427),int(w*.573)):
			var weight=absf(col-w*.5)*.002
			for j in h: weight+=img.get_pixel(col,j).a
			if weight<smallest:
				split=col
				smallest=weight
		print(key," ",img.get_size()," divide ",split," cut weight ",smallest)
		for side in 2:
			var first=0 if !side else split
			var last=split if !side else w
			var x1=last
			var x2=first
			var y1=h
			var y2=0
			for i in range(first,last):
				for j in h:
					if img.get_pixel(i,j).a>.42:
						x1=mini(x1,i)
						x2=maxi(x2,i)
						y1=mini(j,y1)
						y2=maxi(j,y2)
			var out=Image.create(x2-x1+25,y2-y1+25,false,Image.FORMAT_RGBA8)
			img.convert(Image.FORMAT_RGBA8)
			out.blit_rect(img,Rect2i(x1-11,y1-11,x2-x1+23,y2-y1+23),Vector2i(1,1))
			var id=sheets[key][side]
			print(id," ",out.get_size()," ",out.save_png(library+id+".png"))
	quit()

