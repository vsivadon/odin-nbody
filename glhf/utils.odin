package glhf

import gl "vendor:OpenGL"
import "vendor:glfw"

get_dt :: proc(last_frame_time: ^f32) -> f32 {
	current_time := f32(glfw.GetTime())
	dt := current_time - last_frame_time^
	last_frame_time^ = current_time
	return dt
}

clear_color :: proc() {
	gl.ClearColor(0, 0, 0, 1)
	gl.Clear(gl.COLOR_BUFFER_BIT | gl.DEPTH_BUFFER_BIT)
}
