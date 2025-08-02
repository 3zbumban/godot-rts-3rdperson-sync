class_name ThreeDraw

extends Node

# Called when the node enters the scene tree for the first time.
func _ready():
	#var line = ThreeDraw.new().draw_line(Vector3.ZERO, Vector3.RIGHT * 0.5)
	#add_child(line)
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta):
	pass

func draw_box(pos: Vector3, color: Color=Color.BLUE, cast_shadow: bool = false, scale: float = 0.2) -> MeshInstance3D:
	var red_box = MeshInstance3D.new()
	var mesh = BoxMesh.new()
	var red_mat = StandardMaterial3D.new()
	red_mat.albedo_color = color
	mesh.size = Vector3(0.2, 0.2, 0.2)
	mesh.material = red_mat
	red_box.mesh = mesh
	red_box.cast_shadow = cast_shadow
	red_box.position = pos
	#print("draw_box %s", red_box)
	return red_box

func draw_line(pos1: Vector3, pos2: Vector3, color: Color = Color.ALICE_BLUE, cast_shadow: bool = false) -> MeshInstance3D:
	var line_mesh = MeshInstance3D.new()
	var imm_mesh = ImmediateMesh.new()
	
	var line_mat = StandardMaterial3D.new()
	line_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	line_mat.albedo_color = color  # 🔥 must be set before surface_begin
	
	imm_mesh.surface_begin(Mesh.PRIMITIVE_LINES, line_mat)
	imm_mesh.surface_add_vertex(pos1)
	imm_mesh.surface_add_vertex(pos2)		
	imm_mesh.surface_end()
		
	line_mesh.mesh = imm_mesh
	line_mesh.cast_shadow = cast_shadow
	
	# Optional: also override material to ensure it's visible
	line_mesh.material_override = line_mat
	
	return line_mesh

func draw_thick_line(pos1: Vector3, pos2: Vector3, color: Color = Color.ALICE_BLUE, radius: float = 0.02) -> MeshInstance3D:
	var line = MeshInstance3D.new()
	var mesh = CylinderMesh.new()
	
	var length = pos1.distance_to(pos2)
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	mesh.radial_segments = 12
	
	var mat = StandardMaterial3D.new()
	mat.albedo_color = color
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mesh.material = mat
	
	line.mesh = mesh
	
	# Calculate direction and basis manually:
	var direction = (pos2 - pos1).normalized()
	
	# Default Cylinder points UP (along +Y), so create basis that aligns Y to direction
	var up = Vector3.UP
	var axis = up.cross(direction)
	var angle = acos(up.dot(direction))
	
	var basis = Basis()
	if axis.length_squared() > 0.0001:
		basis = Basis(axis.normalized(), angle)
	else:
		basis = Basis() # no rotation needed if directions equal
	
	line.transform = Transform3D(basis, pos1 + direction * length * 0.5)
	
	return line

func child_and_rm_after_timeout(nodeList: Array, timeout: float = 0.2):
	for node: Node in nodeList:
		if node is Node:
			self.add_child(node)
			self.get_tree().create_timer(timeout).timeout.connect(func():
				node.queue_free()
				)
		else:
			print("Error: its not a node so cannot add or remove")
