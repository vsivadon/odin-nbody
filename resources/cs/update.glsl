#version 460

layout(local_size_x = 8, local_size_y = 8, local_size_z = 8) in;

uniform int N;
// uniform float dt;

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer vel_buffer { vec4 vel[]; };
layout (binding = 2, std430) buffer rho_buffer { float rho[]; };

const float G = 0.1f;
const float eps = 0.1;
const float dt = 0.005;
const float max_acc = 100.0;

uint idx(uvec3 id) {
  return id.x + id.y*N + id.z*N*N;
}

vec4 get_acc(vec4 posi, uint i, inout float density) {
  vec4 acc = vec4(0.0);

  for (int j=0 ; j<N*N*N ; j++) {
    if (i==j) continue;

    // Distance
    vec4 d = pos[j] - posi;
    // float dmag = 1e-7 + sqrt(d.x*d.x + d.y*d.y + d.z*d.z);
    float idmag = inversesqrt(d.x*d.x + d.y*d.y + d.z*d.z);

    vec4 dunit = vec4(d.x*idmag, d.y*idmag, d.z*idmag, 0.0);

    acc += dunit * G * idmag*idmag;
    density += idmag;
  }
  // return acc;
  return clamp(acc, -max_acc, max_acc);
}

void main() {
  uvec3 id = gl_GlobalInvocationID;
  if (id.x >= N || id.y >= N || id.z >= N)
    return;
  uint i = idx(id);

  float density = 0.0;
  vec4 acc = get_acc(pos[i], i, density);
  vel[i] += acc * dt ;

  pos[i] += vel[i] * dt;
  rho[i] = density;

  // barrier();

  // acc = get_acc(pos[i], i);
  // vel[i] += acc * dt * 0.5;
}
