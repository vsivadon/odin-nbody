package primitives

import glhf ".."
import "core:fmt"

import "core:math"
import gl "vendor:OpenGL"

PointsManager :: struct {
	mesh:      glhf.Mesh,
	pos_ssbo:  glhf.SSBO,
	vel_ssbo:  glhf.SSBO,
	rho_ssbo:  glhf.SSBO,
	update_cs: glhf.ComputeShader,
	N:         i32,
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
	pos_ssbo, vel_ssbo, rho_ssbo := create_ssbos(N)
	update_cs := create_update_cs(N)
	return {mesh, pos_ssbo, vel_ssbo, rho_ssbo, update_cs, N}
}

/* Clean what's been created with `create_points_from_ssbo` function. */
destroy_points :: proc(points: ^PointsManager) {
	glhf.destroy_mesh(&points.mesh)
	glhf.destroy_ssbo(&points.pos_ssbo)
	glhf.destroy_ssbo(&points.vel_ssbo)
	glhf.destroy_ssbo(&points.rho_ssbo)
	glhf.destroy_shader(points.update_cs)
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
draw_points :: proc(points: PointsManager, camera: ^glhf.Camera) {
	using glhf, points

	bind_ssbo_draw(points)
	view := get_view_matrix(camera)
	shader_set(mesh.shader, "view", &view)
	shader_set(mesh.shader, "projection", &camera.projection)
	gl.DrawArraysInstanced(gl.POINTS, 0, 1, N * N * N)
}

update :: proc(points: PointsManager, dt: f32) {
	using glhf, points

	bind_ssbos_update(points, dt)
	n_wgroup := cast(u32)math.ceil(f32(N + 1) / 8.0)
	run_compute_shader(update_cs, {n_wgroup, n_wgroup, n_wgroup})
	wait_compute_shader()
}


/* See create_points_from_ssbo */
@(private)
create_ssbos :: proc(N: i32) -> (glhf.SSBO, glhf.SSBO, glhf.SSBO) {
	using glhf

	pos_ssbo := glhf.create_ssbo(4 * N * N * N, f32)
	vel_ssbo := glhf.create_ssbo(4 * N * N * N, f32)
	rho_ssbo := glhf.create_ssbo(N * N * N, f32)

	// Initialize with compute shader
	cs, ok := load_shader({"resources/cs/plummer_sphere.glsl"}, {.COMPUTE_SHADER})
	defer destroy_shader(cs)

	// Bind SSBO - Shader
	bind_ssbo_to_shader(pos_ssbo, cs, 0)
	bind_ssbo_to_shader(vel_ssbo, cs, 1)
	shader_set(cs, "N", N)

	// Run
	n_wgroup := cast(u32)math.ceil(f32(N + 1) / 8.0)
	run_compute_shader(cs, {n_wgroup, n_wgroup, n_wgroup})
	wait_compute_shader()

	return pos_ssbo, vel_ssbo, rho_ssbo
}

/* See create_points_from_ssbo */
@(private)
create_update_cs :: proc(N: i32) -> glhf.ComputeShader {
	cs, ok := glhf.load_shader({"resources/cs/update.glsl"}, {.COMPUTE_SHADER})
	return cs
}

@(private)
bind_ssbo_draw :: proc(points: PointsManager) {
	using glhf, points
	bind_ssbo_to_shader(pos_ssbo, mesh.shader, 0)
	bind_ssbo_to_shader(vel_ssbo, mesh.shader, 1)
	bind_ssbo_to_shader(rho_ssbo, mesh.shader, 2)
	bind_shader(mesh.shader)
	shader_set(mesh.shader, "N", N)
	bind_vao(mesh.vao)
}

@(private)
bind_ssbos_update :: proc(points: PointsManager, dt: f32) {
	using glhf, points
	bind_ssbo_to_shader(pos_ssbo, update_cs, 0)
	bind_ssbo_to_shader(vel_ssbo, update_cs, 1)
	bind_ssbo_to_shader(rho_ssbo, update_cs, 2)
	shader_set(update_cs, "N", N)
	shader_set(update_cs, "dt", dt)
}
