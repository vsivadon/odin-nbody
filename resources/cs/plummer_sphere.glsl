#version 460

layout(local_size_x = 8, local_size_y = 8, local_size_z = 8) in;

uniform int N;

layout (binding = 0, std430) buffer pos_buffer { vec4 pos[]; };
layout (binding = 1, std430) buffer vel_buffer { vec4 vel[]; };

uint wang_hash(uint x) {
    x = (x ^ 61u) ^ (x >> 16);
    x *= 9u;
    x = x ^ (x >> 4);
    x *= 0x27d4eb2du;
    x = x ^ (x >> 15);
    return x;
}

// RNG state is a uint seed we mutate each call
float rand(inout uint seed) {
    // xorshift-ish / wang mixed
    seed ^= seed << 13;
    seed ^= seed >> 17;
    seed ^= seed << 5;
    // convert to (0,1) but avoid exact 0.0 or 1.0
    // 4294967296.0 == 2^32; division gives [0,1)
    float r = float(seed) / 4294967296.0;
    // clamp into (1e-9, 1.0 - 1e-9) to avoid pow(0,neg) and 1.0 edge
    return clamp(r, 1e-9, 1.0 - 1e-9);
}

float samplePlummerRadius(inout uint seed, float a) {
    float u = rand(seed);   // (0..1)
    return a * (pow(u, -2.0/3.0) - 1.0);
}

vec3 sampleDirection(inout uint seed) {
    float z = rand(seed) * 2.0 - 1.0;
    float t = rand(seed) * 6.28318530718;
    float r = sqrt(1.0 - z*z);
    return vec3(r * cos(t), r * sin(t), z);
}

vec3 initPlummerPosition(inout uint seed, float a) {
    float r = samplePlummerRadius(seed, a);
    vec3 dir = sampleDirection(seed);
    return dir * r;
}



uint idx(uvec3 id) {
  return id.x + id.y*N + id.z*N*N;
}

void main() {
  uvec3 id = gl_GlobalInvocationID;
  if (id.x >= N || id.y >= N || id.z >= N)
    return;
  uint i = idx(id);

  uint seed = uint(id.x * 1973 + id.y * 9277 + id.z * 26699);

  float a = 5.0; // Plummer scale radius

  vec3 p = initPlummerPosition(seed, a);
  pos[i] = vec4(0,0,-10,0.0) + vec4(p, 0.0);

  float w = 10.0;
  vec3 v = vec3(-p.y, p.x, 0.0) * w;
  vel[i] = vec4(v,0.0);
}
