package primitives

import glhf ".."

import "core:math"
import gl "vendor:OpenGL"

/* Structure to define vertices for `create_points` function */
PointsVertex :: struct {
	pos:   [3]f32,
	color: [3]f32,
}

/*
  Create mesh points from array of PointsVertex. Use it like :
    ```
    vertices := []primitives.PointsVertex {
      // --- Pos ----- Color ---
      {pos = {-1, -1, -5}, color = {1, 0, 0}},
      {pos = {1, -1, -5}, color = {0, 1, 0}},
      {pos = {0, 1, -5}, color = {0, 0, 1}},
    }
    mesh := primitives.create_points(vertices)
    defer destroy_mesh(&mesh)

    draw_point_mesh(&mesh, &camera, &projection)
    ```
*/
create_points :: proc(vertices: []PointsVertex) -> glhf.Mesh {
	using glhf

	// Shader
	files := [2]string{"resources/from_ssbo/vertex.glsl", "resources/basic/frag.glsl"}
	types := [2]gl.Shader_Type{.VERTEX_SHADER, .FRAGMENT_SHADER}
	shader, ok := load_shader(files, types)

	// Vertex attrib sizes
	vsizes := []i32{3, 3}

	n_points := i32(len(vertices))

	return create_mesh_points_3D(vsizes, n_points, shader, &vertices[0])
}

/* See create_points_from_ssbo */
@(private)
create_points_mesh_from_ssbo :: proc(n_points: i32) -> glhf.Mesh {
	using glhf

	// Mesh
	mesh: Mesh
	//
	mesh.n_primitives = n_points * n_points * n_points
	// Shader
	files := [2]string{"resources/from_ssbo/vertex.glsl", "resources/basic/frag.glsl"}
	types := [2]gl.Shader_Type{.VERTEX_SHADER, .FRAGMENT_SHADER}
	shader, ok := load_shader(files, types)
	mesh.shader = shader
	// Vao
	mesh.vao = create_vao()
	bind_vao(mesh.vao)

	return mesh
}

/* See create_points_from_ssbo */
@(private)
create_points_ssbo :: proc(n_points: i32) -> glhf.SSBO {
	using glhf

	ssbo := create_ssbo(4 * n_points * n_points * n_points, f32)

	// Initialize with compute shader
	files := [1]string{"resources/cs/init_pos.glsl"}
	types := [1]gl.Shader_Type{.COMPUTE_SHADER}
	cs, ok := load_shader(files, types)
	defer destroy_shader(cs)

	// Bind SSBO - Shader
	bind_ssbo_to_shader(ssbo, cs, 0)
	shader_set(cs, "N", n_points)

	// Run
	n_wgroup := cast(u32)math.ceil(f32(n_points / 3.0 + 1) / 8.0)
	run_compute_shader(cs, {n_wgroup, n_wgroup, n_wgroup})
	wait_compute_shader()

	return ssbo
}

/* 
   Create a Mesh and a SSBO representing "points" in 3D space
   Usage :
   ```
    mesh, pos_ssbo := primitives.create_points_from_ssbo(N)
    defer primitives.destroy_points_from_ssbo(&mesh, &pos_ssbo)
    ...
		primitives.draw_points_from_ssbo(&mesh, pos_ssbo, &camera, &projection)
   ```
 */
create_points_from_ssbo :: proc(n_points: i32) -> (glhf.Mesh, glhf.SSBO) {
	mesh := create_points_mesh_from_ssbo(n_points)
	pos_ssbo := create_points_ssbo(n_points)
	return mesh, pos_ssbo
}

/* Clean what's been created with `create_points_from_ssbo` function. */
destroy_points_from_ssbo :: proc(mesh: ^glhf.Mesh, ssbo: ^glhf.SSBO) {
	glhf.destroy_mesh(mesh)
	glhf.destroy_ssbo(ssbo)
}

/*
   Draw a Mesh and SSBO created from create_points_from_ssbo
   Usage :
   ```
    mesh, pos_ssbo := primitives.create_points_from_ssbo(N)
    defer primitives.destroy_points_from_ssbo(&mesh, &pos_ssbo)
    ...
		primitives.draw_points_from_ssbo(&mesh, pos_ssbo, &camera, &projection)
   ```
*/
draw_points_from_ssbo :: proc(
	mesh: ^glhf.Mesh,
	pos_ssbo: glhf.SSBO,
	camera: ^glhf.Camera,
	proj: ^matrix[4, 4]f32,
) {
	using glhf

	bind_ssbo_to_shader(pos_ssbo, mesh.shader, 0)
	bind_shader(mesh.shader)
	view := get_view_matrix(camera)
	shader_set(mesh.shader, "view", &view)
	shader_set(mesh.shader, "projection", proj)
	shader_set(mesh.shader, "N", mesh.n_primitives)
	bind_vao(mesh.vao)
	gl.DrawArraysInstanced(gl.POINTS, 0, 1, mesh.n_primitives)
}
