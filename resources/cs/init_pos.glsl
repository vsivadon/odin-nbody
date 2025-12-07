#version 460

layout(local_size_x = 8, local_size_y = 1, local_size_z = 1) in;

uniform int N;

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer colors_buffer { vec3 colors[]; };

void main() {
  uint i = gl_GlobalInvocationID.x;

  if (i >= N)
    return;

  float xpos = -2 + float(i);
  pos[i] = vec4(xpos, 0, -5, 0);

  // if (i == 0)
  //   pos[i] = vec3(-1, -1, -5);
  // else if (i == 1)
  //   pos[i] = vec3(1, -1, -5);
  // else if (i == 2)
  //   pos[i] = vec3(0, 1, -5);
  // else
  //   pos[i] = vec3(0, 0, -5);
}
