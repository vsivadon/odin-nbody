package primitives

import glhf ".."

import gl "vendor:OpenGL"

PointsVertex :: struct {
	pos:   [3]f32,
	color: [3]f32,
}

/*
  Create mesh points from array of PointsVertex. Use it like :
    ```
    vertices := []primitives.PointsVertex {
      // --- Pos ----- Color ---
      {pos = {-1, -1, -5}, color = {1, 0, 0}},
      {pos = {1, -1, -5}, color = {0, 1, 0}},
      {pos = {0, 1, -5}, color = {0, 0, 1}},
    }
    mesh := primitives.create_points(vertices)
    defer destroy_mesh(&mesh)

    draw_point_mesh(&mesh, &camera, &projection)
    ```
*/
create_points :: proc(vertices: []PointsVertex) -> glhf.Mesh {
	using glhf

	// Shader
	files := [2]string{"resources/basic/vertex.glsl", "resources/basic/frag.glsl"}
	types := [2]gl.Shader_Type{.VERTEX_SHADER, .FRAGMENT_SHADER}
	shader, ok := load_shader(files, types)

	// Vertex attrib sizes
	vsizes := []i32{3, 3}

	n_points := i32(len(vertices))

	return create_mesh_points_3D(vsizes, n_points, shader, &vertices[0])
}
