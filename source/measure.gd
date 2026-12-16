extends SceneTree
func _initialize():
	for id in ["rain_tears_hooded","boundary_cold_shiver","calm_smile","wistful_ear_droop","serene_acceptance","folio","honeycomb","stitch","alder","umber","iris"]:
		var img=Image.load_from_file("res://art/cast/"+id+".png")
		var sz=img.get_size()
		print(id)
		for j in range(340,491,5):
			var prev=false
			var spans=[]
			for i in 500:
				var state=img.get_pixel(i*sz.x/500,j*sz.y/500).a>.3
				if state!=prev:spans.append(i)
				prev=state
			print(j," ",spans)
	quit()

