package primitives

import glhf ".."

import "core:math"
import gl "vendor:OpenGL"

PointsManager :: struct {
	mesh:     glhf.Mesh,
	pos_ssbo: glhf.SSBO,
}

/* See create_points_from_ssbo */
@(private)
create_points_ssbo :: proc(n_points: i32) -> glhf.SSBO {
	using glhf

	ssbo := create_ssbo(4 * n_points * n_points * n_points, f32)

	// Initialize with compute shader
	cs, ok := load_shader({"resources/cs/init_pos.glsl"}, {.COMPUTE_SHADER})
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
create_points :: proc(N: i32) -> PointsManager {
	mesh := glhf.create_mesh(
		N * N * N,
		{"resources/points/vertex.glsl", "resources/points/frag.glsl"},
		{.VERTEX_SHADER, .FRAGMENT_SHADER},
	)
	pos_ssbo := create_points_ssbo(N)
	return {mesh, pos_ssbo}
}

/* Clean what's been created with `create_points_from_ssbo` function. */
destroy_points :: proc(points: ^PointsManager) {
	glhf.destroy_mesh(&points.mesh)
	glhf.destroy_ssbo(&points.pos_ssbo)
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
draw_points :: proc(points: ^PointsManager, camera: ^glhf.Camera) {
	using glhf
	using points

	bind_ssbo_to_shader(pos_ssbo, mesh.shader, 0)
	bind_shader(mesh.shader)
	view := get_view_matrix(camera)
	shader_set(mesh.shader, "view", &view)
	shader_set(mesh.shader, "projection", &camera.projection)
	shader_set(mesh.shader, "N", mesh.n_primitives)
	bind_vao(mesh.vao)
	gl.DrawArraysInstanced(gl.POINTS, 0, 1, mesh.n_primitives)
}
