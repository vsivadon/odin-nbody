#version 460

layout(local_size_x = 8, local_size_y = 8, local_size_z = 8) in;

uniform int N;

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer colors_buffer { vec3 colors[]; };

uint idx(uvec3 id) {
  return id.x + id.y*N + id.z*N*N;
}

void main() {
  uvec3 id = gl_GlobalInvocationID;

  if (id.x >= N || id.y >= N || id.z >= N)
    return;

  uint i = idx(id);

  float dx = 1.0;
  float offset = -N*dx;
  float x = id.x * dx;
  float y = id.y * dx;
  float z = -5 + id.z * dx;

  pos[i] = vec4(x, y, z, 0);
}
