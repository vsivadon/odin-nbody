package primitives

import glhf ".."

import "core:math"
import gl "vendor:OpenGL"

PointsManager :: struct {
	mesh:      glhf.Mesh,
	pos_ssbo:  glhf.SSBO,
	vel_ssbo:  glhf.SSBO,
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
	pos_ssbo := create_points_ssbo(N)
	vel_ssbo := create_vel_ssbo(N)
	update_cs := create_update_cs(N)
	return {mesh, pos_ssbo, vel_ssbo, update_cs, N}
}

/* Clean what's been created with `create_points_from_ssbo` function. */
destroy_points :: proc(points: ^PointsManager) {
	glhf.destroy_mesh(&points.mesh)
	glhf.destroy_ssbo(&points.pos_ssbo)
	glhf.destroy_ssbo(&points.vel_ssbo)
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

update :: proc(points: PointsManager) {
	using glhf, points

	bind_ssbos_update(points)
	n_wgroup := cast(u32)math.ceil(f32(N / 3.0 + 1) / 8.0)
	run_compute_shader(update_cs, {n_wgroup, n_wgroup, n_wgroup})
	wait_compute_shader()
}


/* See create_points_from_ssbo */
@(private)
create_points_ssbo :: proc(N: i32) -> glhf.SSBO {
	ssbo := glhf.create_ssbo(4 * N * N * N, f32)
	glhf.init_ssbo_3D(ssbo, "resources/cs/init_pos.glsl", N)

	return ssbo
}

/* See create_points_from_ssbo */
@(private)
create_vel_ssbo :: proc(N: i32) -> glhf.SSBO {
	ssbo := glhf.create_ssbo(4 * N * N * N, f32)
	glhf.init_ssbo_3D(ssbo, "resources/cs/init_vel.glsl", N)

	return ssbo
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
	bind_shader(mesh.shader)
	shader_set(mesh.shader, "N", N)
	bind_vao(mesh.vao)
}

@(private)
bind_ssbos_update :: proc(points: PointsManager) {
	using glhf, points
	bind_ssbo_to_shader(pos_ssbo, update_cs, 0)
	bind_ssbo_to_shader(vel_ssbo, update_cs, 1)
	shader_set(update_cs, "N", N)
}
