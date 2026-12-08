class_name ManifestationGeometryBuilders
extends RefCounted

## Prozedurale 3D-Geometrie-Baukasten fuer die 7 unverwechselbaren ECHOES-Phaenomenfamilien.
## Ersetzt universelle Atommodell-Ringe durch typspezifische organische, kristalline,
## konvektive, neuronale und raumverzerrende 3D-Silhouetten.


## Erzeugt einen offenen, spitz zulaufenden skulpturalen Energiebogen (keinen geschlossenen Torus!).
static func create_open_arc_mesh(
	radius: float,
	arc_angle_rad: float,
	width: float,
	thickness: float,
	segments: int = 36
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	# 4-eckiger Diamant-Querschnitt entlang des offenen Bogens
	var rings: Array[Array] = []
	for i in range(segments + 1):
		var u := float(i) / float(segments)
		var angle := (u - 0.5) * arc_angle_rad
		var taper := sin(u * PI)
		var w := maxf(0.002, width * pow(taper, 0.72))
		var th := maxf(0.002, thickness * pow(taper, 0.72))
		# Organischer Hoehenschwung entlang des Bogens (nicht planar-starr)
		var lift := sin(u * PI * 2.0) * radius * 0.14 * taper
		var center := Vector3(cos(angle) * radius, lift, sin(angle) * radius)
		var radial := Vector3(cos(angle), 0.0, sin(angle))
		var up := Vector3.UP

		rings.append([
			center + radial * w,
			center + up * th,
			center - radial * w,
			center - up * th,
		])

	for i in range(segments):
		var u0 := float(i) / float(segments)
		var u1 := float(i + 1) / float(segments)
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for k in range(4):
			var kn := (k + 1) % 4
			var v0 := float(k) / 4.0
			var v1 := float(k + 1) / 4.0
			var a: Vector3 = r0[k]
			var b: Vector3 = r1[k]
			var c: Vector3 = r1[kn]
			var d: Vector3 = r0[kn]
			st.set_uv(Vector2(u0, v0))
			st.add_vertex(a)
			st.set_uv(Vector2(u1, v0))
			st.add_vertex(b)
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(c)

			st.set_uv(Vector2(u0, v0))
			st.add_vertex(a)
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(c)
			st.set_uv(Vector2(u0, v1))
			st.add_vertex(d)

	st.generate_normals()
	return st.commit()


## Erzeugt ein fliessendes, kalligrafisches 3D-Spiral-Lichtband (fuer Ursprung/Echo – 0 Ringe!).
static func create_spiral_ribbon_mesh(
	turns: float,
	radius_start: float,
	radius_end: float,
	height_span: float,
	ribbon_width: float,
	phase_offset: float = 0.0,
	segments: int = 52
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)

	var left_pts: Array[Vector3] = []
	var right_pts: Array[Vector3] = []
	for i in range(segments + 1):
		var u := float(i) / float(segments)
		var theta := u * turns * TAU + phase_offset
		var r := lerpf(radius_start, radius_end, u) + sin(u * PI * 3.0) * 0.08 * radius_end
		var y := (u - 0.5) * height_span + cos(u * PI * 2.0 + phase_offset) * height_span * 0.14
		var center := Vector3(cos(theta) * r, y, sin(theta) * r)
		var w := ribbon_width * pow(sin(u * PI), 0.65)
		var binormal := Vector3(-sin(theta) * 0.35, 1.0, cos(theta) * 0.35).normalized()
		left_pts.append(center - binormal * w * 0.5)
		right_pts.append(center + binormal * w * 0.5)

	for i in range(segments):
		var u0 := float(i) / float(segments)
		var u1 := float(i + 1) / float(segments)
		var a := left_pts[i]
		var b := left_pts[i + 1]
		var c := right_pts[i + 1]
		var d := right_pts[i]
		st.set_uv(Vector2(u0, 0.0))
		st.add_vertex(a)
		st.set_uv(Vector2(u1, 0.0))
		st.add_vertex(b)
		st.set_uv(Vector2(u1, 1.0))
		st.add_vertex(c)

		st.set_uv(Vector2(u0, 0.0))
		st.add_vertex(a)
		st.set_uv(Vector2(u1, 1.0))
		st.add_vertex(c)
		st.set_uv(Vector2(u0, 1.0))
		st.add_vertex(d)

	st.generate_normals()
	return st.commit()


## Erzeugt einen geschwungenen organischen Wachstumstrieb / Tentakel oder koronalen Bogen.
static func create_curved_tube_mesh(
	points: Array[Vector3],
	radius_start: float,
	radius_end: float,
	radial_sides: int = 7
) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var count := points.size()
	if count < 2:
		return st.commit()

	var rings: Array[Array] = []
	for i in range(count):
		var u := float(i) / float(count - 1)
		var p := points[i]
		var tangent: Vector3
		if i == 0:
			tangent = (points[1] - points[0]).normalized()
		elif i == count - 1:
			tangent = (points[i] - points[i - 1]).normalized()
		else:
			tangent = (points[i + 1] - points[i - 1]).normalized()
		if tangent.length_squared() < 0.0001:
			tangent = Vector3.UP
		var ref := Vector3.UP if absf(tangent.dot(Vector3.UP)) < 0.92 else Vector3.RIGHT
		var side_x := ref.cross(tangent).normalized()
		var side_z := tangent.cross(side_x).normalized()
		var rad := lerpf(radius_start, radius_end, u)
		var ring: Array[Vector3] = []
		for s in range(radial_sides):
			var a := float(s) * TAU / float(radial_sides)
			ring.append(p + (side_x * cos(a) + side_z * sin(a)) * rad)
		rings.append(ring)

	for i in range(count - 1):
		var u0 := float(i) / float(count - 1)
		var u1 := float(i + 1) / float(count - 1)
		var r0: Array = rings[i]
		var r1: Array = rings[i + 1]
		for s in range(radial_sides):
			var sn := (s + 1) % radial_sides
			var v0 := float(s) / float(radial_sides)
			var v1 := float(s + 1) / float(radial_sides)
			st.set_uv(Vector2(u0, v0))
			st.add_vertex(r0[s])
			st.set_uv(Vector2(u1, v0))
			st.add_vertex(r1[s])
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(r1[sn])

			st.set_uv(Vector2(u0, v0))
			st.add_vertex(r0[s])
			st.set_uv(Vector2(u1, v1))
			st.add_vertex(r1[sn])
			st.set_uv(Vector2(u0, v1))
			st.add_vertex(r0[sn])

	st.generate_normals()
	return st.commit()


## Erzeugt einen kantigen, facettierten Kristall- oder Mineral-Splitter (Oktaeder/Bipyramide).
static func create_crystal_shard_mesh(radius_xy: float, height: float, sides: int = 5) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var top := Vector3(0.0, height * 0.56, 0.0)
	var bot := Vector3(0.0, -height * 0.44, 0.0)
	var mid: Array[Vector3] = []
	for s in range(sides):
		var a := float(s) * TAU / float(sides)
		var asym := 0.85 + 0.30 * fmod(float(s) * 0.618, 1.0)
		mid.append(Vector3(cos(a) * radius_xy * asym, height * 0.05 * sin(a * 2.0), sin(a) * radius_xy * asym))

	for s in range(sides):
		var sn := (s + 1) % sides
		var p0 := mid[s]
		var p1 := mid[sn]
		# Obere Facette (flat normals via add_vertex je Dreieck)
		st.set_uv(Vector2(0.5, 1.0))
		st.add_vertex(top)
		st.set_uv(Vector2(1.0, 0.5))
		st.add_vertex(p1)
		st.set_uv(Vector2(0.0, 0.5))
		st.add_vertex(p0)
		# Untere Facette
		st.set_uv(Vector2(0.5, 0.0))
		st.add_vertex(bot)
		st.set_uv(Vector2(0.0, 0.5))
		st.add_vertex(p0)
		st.set_uv(Vector2(1.0, 0.5))
		st.add_vertex(p1)

	st.generate_normals()
	return st.commit()
