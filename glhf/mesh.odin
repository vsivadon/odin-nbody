package glhf

import gl "vendor:OpenGL"

Mesh :: struct {
	vao:          VertexArray,
	shader:       Shader,
	n_primitives: i32,
}

create_mesh :: proc(
	n_primitives: i32,
	shader_files: []string,
	shader_types: []gl.Shader_Type,
) -> Mesh {
	mesh: Mesh

	// Vao
	mesh.vao = create_vao()
	bind_vao(mesh.vao)

	//
	mesh.n_primitives = n_primitives

	// Shader
	shader, ok := load_shader(shader_files, shader_types)
	mesh.shader = shader

	return mesh
}

destroy_mesh :: proc(mesh: ^Mesh) {
	destroy_vao(&mesh.vao)
	destroy_shader(mesh.shader)
}
