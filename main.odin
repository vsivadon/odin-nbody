package main

import "glhf"
import "glhf/primitives"

import "vendor:glfw"

GL_MAJOR_VERSION :: 4
GL_MINOR_VERSION :: 6

main :: proc() {
	using glhf

	N :: 18
	width: i32 = 1200
	height: i32 = 800

	// Window (and GLFW/GL initialization)
	window := initialize(width, height, "NBody")
	defer terminate(window)

	// Camera
	camera := create_camera()
	projection := get_projection(&camera, width, height)

	// Event Handler
	last_frame_time: f32 = 0
	event_handler := create_event_handler(window)
	event_callback_data: EventCallbackData
	set_callback_data(&event_callback_data, &event_handler, &camera)

	// Create Points
	mesh, pos_ssbo := primitives.create_points_from_ssbo(N)
	defer primitives.destroy_points_from_ssbo(&mesh, &pos_ssbo)

	for (!glfw.WindowShouldClose(window)) {
		glfw.PollEvents()
		dt := get_dt(&last_frame_time)
		process_input(event_handler, &camera, dt)
		clear_color()

		// Update projection
		projection = get_projection(&camera, width, height)

		// Draw points
		primitives.draw_points_from_ssbo(&mesh, pos_ssbo, &camera, &projection)

		glfw.SwapBuffers((window))
	}
}
