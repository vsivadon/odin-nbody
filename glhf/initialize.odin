package glhf

import "base:runtime"
import "core:fmt"

import gl "vendor:OpenGL"
import "vendor:glfw"

initialize :: proc(width, height: i32, title: cstring) -> glfw.WindowHandle {
	// Set GLFW config
	glfw.WindowHint(glfw.RESIZABLE, 1)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 4)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 6)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
	glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, 1)
	glfw.SetErrorCallback(error_callback)

	// Initialize GLFW
	if !glfw.Init() do panic("GLFW has failed to load")

	window := glfw.CreateWindow(width, height, title, nil, nil)
	if window == nil do panic("GLFW has failed to load the window")

	glfw.MakeContextCurrent(window)
	glfw.SwapInterval(1)

	glfw.SetFramebufferSizeCallback(window, size_callback)

	gl.load_up_to(4, 6, glfw.gl_set_proc_address)
	gl.Enable(gl.DEPTH_TEST)

	return window
}

terminate :: proc(window: glfw.WindowHandle) {
	glfw.DestroyWindow(window)
	glfw.Terminate()
}

@(private = "file")
error_callback :: proc "c" (code: i32, desc: cstring) {
	context = runtime.default_context()
	fmt.println(desc, code)
}

// Called when glfw keystate changes
key_callback :: proc "c" (window: glfw.WindowHandle, key, scancode, action, mods: i32) {
	// Exit program on escape pressed
	if key == glfw.KEY_ESCAPE {
		glfw.SetWindowShouldClose(window, true)
	}
}

// Called when glfw window changes size
size_callback :: proc "c" (window: glfw.WindowHandle, width, height: i32) {
	// Set the OpenGL viewport size
	gl.Viewport(0, 0, width, height)
}
