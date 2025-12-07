package glhf

import "core:math"
import gl "vendor:OpenGL"

Mesh :: struct {
	vbo:          VertexBuffer,
	vao:          VertexArray,
	shader:       Shader,
	n_primitives: i32,
	vsizes:       []i32, // Vertex attrib sizes
}

/*
  Create a Mesh.
  ------------
  Parameters :
    vsizes : vertex attributes sizes
    n_points : number of points to the mesh
    shader : Mesh's shader
    vertex_data: array of vertex data
 */
create_mesh_points_3D :: proc(
	vsizes: []i32,
	n_points: i32,
	shader: Shader,
	vertex_data: rawptr,
) -> Mesh {
	mesh: Mesh

	// Buffer infos
	mesh.n_primitives = n_points
	mesh.vsizes = vsizes

	// Vbo
	gl.GenBuffers(1, &mesh.vbo)
	gl.BindBuffer(gl.ARRAY_BUFFER, mesh.vbo)
	n_f32_per_vertex := math.sum(vsizes)
	vertex_per_primitive: i32 = 1
	size := size_of(f32) * n_points * vertex_per_primitive * n_f32_per_vertex
	gl.BufferData(gl.ARRAY_BUFFER, int(size), vertex_data, gl.STATIC_DRAW)

	// Vao
	mesh.vao = create_vao()
	bind_vao(mesh.vao)
	for i in 0 ..< len(vsizes) {
		gl.VertexAttribPointer(
			u32(i),
			vsizes[i],
			gl.FLOAT,
			false,
			size_of(f32) * n_f32_per_vertex,
			uintptr(size_of(f32) * math.sum(vsizes[:i])),
		)
		gl.EnableVertexAttribArray(u32(i))
	}

	// Shader
	mesh.shader = shader

	return mesh
}

destroy_mesh :: proc(mesh: ^Mesh) {
	gl.DeleteBuffers(1, &mesh.vbo)
	destroy_vao(&mesh.vao)
	destroy_shader(mesh.shader)
}

set_vertices :: proc(mesh: ^Mesh, vertices: []f32) {
	gl.BindBuffer(gl.ARRAY_BUFFER, mesh.vbo)
	gl.BufferSubData(gl.ARRAY_BUFFER, 0, len(vertices) * size_of(f32), &vertices[0])
}

draw_point_mesh :: proc(mesh: ^Mesh, camera: ^Camera, proj: ^matrix[4, 4]f32) {
	bind_shader(mesh.shader)
	view := get_view_matrix(camera)
	shader_set(mesh.shader, "view", &view)
	shader_set(mesh.shader, "projection", proj)
	shader_set(mesh.shader, "N", mesh.n_primitives)
	bind_vao(mesh.vao)
	// gl.DrawArrays(gl.POINTS, 0, mesh.n_primitives)
	gl.DrawArraysInstanced(gl.POINTS, 0, 1, mesh.n_primitives)
}
