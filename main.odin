package main

import "base:intrinsics"
import "core:fmt"
import "core:math/linalg"
import "glhf"
import "glhf/primitives"

import gl "vendor:OpenGL"
import "vendor:glfw"

GL_MAJOR_VERSION :: 4
GL_MINOR_VERSION :: 6

main :: proc() {
	using glhf

	width: i32 = 1000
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

	// Points
	vertices := []primitives.PointsVertex {
		// --- Pos ----- Color ---
		{pos = {-1, -1, -5}, color = {1, 0, 0}},
		{pos = {1, -1, -5}, color = {0, 1, 0}},
		{pos = {0, 1, -5}, color = {0, 0, 1}},
	}
	mesh := primitives.create_points(vertices)
	defer destroy_mesh(&mesh)

	init()

	for (!glfw.WindowShouldClose(window)) {
		glfw.PollEvents()
		dt := get_dt(&last_frame_time)
		process_input(event_handler, &camera, dt)
		clear_color()

		// Update projection
		projection = get_projection(&camera, width, height)

		draw_point_mesh(&mesh, &camera, &projection)

		update()
		draw()

		glfw.SwapBuffers((window))
	}

	exit()
}

init :: proc() {
}
update :: proc() {
}

draw :: proc() {

	// Own drawing code here
}

// Termination code
exit :: proc() {
}
