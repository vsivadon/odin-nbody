package test

import "core:testing"

import gl "vendor:OpenGL"

import "../glhf"

@(test)
fail_shader_file_read :: proc(t: ^testing.T) {
	using glhf

	files := [1]string{"dummy"}
	types := [1]gl.Shader_Type{.VERTEX_SHADER}
	shader, ok := load_shader(files, types)
	testing.expect(t, !ok, "Shader load from dummy file did not return ok=false")
}

@(test)
fail_shader_compile :: proc(t: ^testing.T) {
	using glhf

	// Initialize OpenGL
	window := initialize(1, 1, "1")
	defer terminate(window)

	files := [1]string{"resources/test/vertex.glsl"}
	types := [1]gl.Shader_Type{.VERTEX_SHADER}
	shader, ok := load_shader(files, types)
	testing.expect(t, !ok, "Shader shouldn't have compiled")
}
