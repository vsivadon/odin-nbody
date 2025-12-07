package glhf

import "base:runtime"
import "vendor:glfw"

EventCallbackData :: struct {
	event_handler: ^EventHandler,
	camera:        ^Camera,
}
EventHandler :: struct {
	lastX, lastY: f32,
	firstMouse:   bool,
	window:       glfw.WindowHandle,
}

create_event_handler :: proc(window: glfw.WindowHandle) -> EventHandler {
	event_handler := EventHandler{0, 0, true, window}

	glfw.SetInputMode(window, glfw.CURSOR, glfw.CURSOR_NORMAL)

	glfw.SetCursorPosCallback(window, mouse_callback)
	glfw.SetScrollCallback(window, scroll_callback)

	return event_handler
}

process_input :: proc(event_handler: EventHandler, camera: ^Camera, dt: f32) {
	if glfw.GetKey(event_handler.window, glfw.KEY_ESCAPE) == glfw.PRESS {
		glfw.SetWindowShouldClose(event_handler.window, true)
	}

	if glfw.GetKey(event_handler.window, glfw.KEY_W) == glfw.PRESS {
		process_camera_keyboard_input(camera, .FORWARD, dt)
	}
	if glfw.GetKey(event_handler.window, glfw.KEY_S) == glfw.PRESS {
		process_camera_keyboard_input(camera, .BACKWARD, dt)
	}
	if glfw.GetKey(event_handler.window, glfw.KEY_A) == glfw.PRESS {
		process_camera_keyboard_input(camera, .LEFT, dt)
	}
	if glfw.GetKey(event_handler.window, glfw.KEY_D) == glfw.PRESS {
		process_camera_keyboard_input(camera, .RIGHT, dt)
	}
}

mouse_callback :: proc "c" (window: glfw.WindowHandle, xpos, ypos: f64) {
	event_callback_data := cast(^EventCallbackData)glfw.GetWindowUserPointer(window)
	event_handler := event_callback_data.event_handler
	camera := event_callback_data.camera

	xpos := f32(xpos)
	ypos := f32(ypos)

	if event_handler.firstMouse {
		event_handler.lastX = xpos
		event_handler.lastY = ypos
		event_handler.firstMouse = false
	}

	xoffset := xpos - event_handler.lastX
	yoffset := event_handler.lastY - ypos

	event_handler.lastX = xpos
	event_handler.lastY = ypos

	if glfw.GetMouseButton(window, glfw.MOUSE_BUTTON_RIGHT) != glfw.PRESS {
		return
	}

	context = runtime.default_context()
	process_camera_mouse_input(camera, xoffset, yoffset)
}

scroll_callback :: proc "c" (window: glfw.WindowHandle, xoffset, yoffset: f64) {
	event_callback_data := cast(^EventCallbackData)glfw.GetWindowUserPointer(window)
	event_handler := event_callback_data.event_handler
	camera := event_callback_data.camera

	context = runtime.default_context()
	process_camera_scroll_input(camera, f32(yoffset))
}

/* Set data to be accessed within callback functions. */
set_callback_data :: proc(
	event_callback_data: ^EventCallbackData,
	event_handler: ^EventHandler,
	camera: ^Camera,
) {
	event_callback_data^ = EventCallbackData{event_handler, camera}
	glfw.SetWindowUserPointer(event_handler.window, event_callback_data)
}
