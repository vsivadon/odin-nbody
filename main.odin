package main

import "core:math"

import "glhf"
import "glhf/primitives"

import "vendor:glfw"

GL_MAJOR_VERSION :: 4
GL_MINOR_VERSION :: 6

main :: proc() {
	using glhf

	N :: 8
	width: i32 = 1200
	height: i32 = 800

	// Window (and GLFW/GL initialization)
	window := initialize(width, height, "NBody")
	defer terminate(window)

	// Camera
	camera := create_camera(width, height)

	// Event Handler
	last_frame_time: f32 = 0
	event_handler := create_event_handler(window)
	event_callback_data: EventCallbackData
	set_callback_data(&event_callback_data, &event_handler, &camera)

	// Create Points
	points := primitives.create_points(N)
	defer primitives.destroy_points(&points)

	// Update points Compute Shader
	cs, ok := load_shader({"resources/cs/update.glsl"}, {.COMPUTE_SHADER})
	defer destroy_shader(cs)
	// Bind SSBO - Shader
	bind_ssbo_to_shader(points.pos_ssbo, cs, 0)
	shader_set(cs, "N", N)


	for (!glfw.WindowShouldClose(window)) {
		glfw.PollEvents()
		dt := get_dt(&last_frame_time)
		process_input(event_handler, &camera, dt)
		clear_color()

		// Update projection
		set_projection(&camera, width, height)

		// Run
		n_wgroup := cast(u32)math.ceil(f32(N / 3.0 + 1) / 8.0)
		run_compute_shader(cs, {n_wgroup, n_wgroup, n_wgroup})
		wait_compute_shader()

		// Draw points
		primitives.draw_points(&points, &camera)

		glfw.SwapBuffers((window))
	}
}
