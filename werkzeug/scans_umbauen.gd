extends SceneTree
## Macht aus großen Foto-Scans (glTF) kleine Modelle für die Quest 2.
## Aufruf: godot --headless --path . -s werkzeug/scans_umbauen.gd -- QUELLORDNER
## Quelle: polyhaven.com, Lizenz CC0. Je Modell: Nummern der Teile -> Zahl der Dreiecke.

const PLAN := {
	"tree_stump_01": {0: 4000}, "dead_tree_trunk_02": {0: 5000}, "root_cluster_01": {0: 6000},
	"rock_moss_set_01": {0: 900, 3: 900, 4: 900}, "dry_branches_medium_01": {1: 700, 2: 900},
	"fern_02": {1: 2300, 2: 800, 3: 820}, "nettle_plant": {0: 1500, 4: 1800}, "dandelion_01": {2: 1500, 3: 1300},
	"periwinkle_plant": {0: 1600, 1: 1500, 4: 1400}, "celandine_01": {0: 630, 1: 600, 4: 450},
	"shrub_sorrel_01": {1: 420, 5: 510}, "shrub_04": {0: 5000}, "grass_medium_01": {0: 840, 3: 310, 4: 290, 5: 340},
	"grass_medium_02": {0: 720, 2: 1220, 4: 1670},
}

func _init() -> void:
	var quelle: String = OS.get_cmdline_user_args()[0]
	DirAccess.make_dir_recursive_absolute("res://modelle")
	for k: String in PLAN:
		var doc := GLTFDocument.new()
		var st := GLTFState.new()
		if doc.append_from_file("%s/%s/%s.gltf" % [quelle, k, k], st) != OK:
			push_error(k)
			continue
		var netze := st.get_meshes()
		for i: int in PLAN[k]:
			var im: ImporterMesh = netze[i].mesh
			var a := verkleinern(im.get_surface_arrays(0), PLAN[k][i])
			var m := ArrayMesh.new()
			m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, a)
			ResourceSaver.save(m, "res://modelle/%s_%d.res" % [k, i], ResourceSaver.FLAG_COMPRESS)
			print(k, " ", i, ": ", im.get_surface_arrays(0)[Mesh.ARRAY_INDEX].size() / 3, " -> ", a[Mesh.ARRAY_INDEX].size() / 3, " ", m.get_aabb())
	quit()

static func verkleinern(a: Array, ziel: int) -> Array:
	var index: PackedInt32Array = a[Mesh.ARRAY_INDEX]
	if index.size() / 3 > ziel * 1.15:
		var im := ImporterMesh.new()
		im.add_surface(Mesh.PRIMITIVE_TRIANGLES, a)
		im.generate_lods(60, 25, [])
		var best := index
		for i in im.get_surface_lod_count(0):
			var l := im.get_surface_lod_indices(0, i)
			if absi(l.size() / 3 - ziel) < absi(best.size() / 3 - ziel):
				best = l
		index = best
		a = im.get_surface_arrays(0)
	# Nur die Ecken behalten, die noch gebraucht werden. Mitte unten wird der Nullpunkt.
	var neu := {}
	var p := PackedVector3Array()
	var n := PackedVector3Array()
	var u := PackedVector2Array()
	var t := PackedFloat32Array()
	var j := PackedInt32Array()
	for i in index:
		if not neu.has(i):
			neu[i] = p.size()
			p.append(a[Mesh.ARRAY_VERTEX][i])
			n.append(a[Mesh.ARRAY_NORMAL][i])
			u.append(a[Mesh.ARRAY_TEX_UV][i])
			if a[Mesh.ARRAY_TANGENT]:
				t.append_array(a[Mesh.ARRAY_TANGENT].slice(i * 4, i * 4 + 4))
		j.append(neu[i])
	var lo := p[0]
	var hi := p[0]
	for v in p:
		lo = lo.min(v)
		hi = hi.max(v)
	for i in p.size():
		p[i] -= Vector3((lo.x + hi.x) / 2, lo.y, (lo.z + hi.z) / 2)
	var e := []
	e.resize(Mesh.ARRAY_MAX)
	e[Mesh.ARRAY_VERTEX] = p
	e[Mesh.ARRAY_NORMAL] = n
	e[Mesh.ARRAY_TEX_UV] = u
	if t.size() > 0:
		e[Mesh.ARRAY_TANGENT] = t
	e[Mesh.ARRAY_INDEX] = j
	return e
