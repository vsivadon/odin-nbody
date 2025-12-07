package glhf

import gl "vendor:OpenGL"

VertexArray :: u32
VertexBuffer :: u32


/* Create a Vertex Array Buffer. */
create_vao :: proc() -> VertexArray {
	vao: VertexArray
	gl.GenVertexArrays(1, &vao)
	bind_vao(vao)
	return vao
}

/* Destroy a VertexArrayBuffer. */
destroy_vao :: proc(vao: ^VertexArray) {
	gl.DeleteVertexArrays(1, vao)
}

/* Bind a Vertex Array Buffer. */
bind_vao :: proc(vao: VertexArray) {
	gl.BindVertexArray(vao)
}
