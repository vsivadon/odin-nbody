#version 460

layout(local_size_x = 8, local_size_y = 8, local_size_z = 8) in;

uniform int N;

layout (binding = 0, std430) buffer vel_buffer { vec4 vel[]; };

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

float samplePlummerVelocityMag(inout uint seed, float r, float a)
{
    // Escape velocity factor for Plummer (G=M=1)
    float vesc = sqrt(2.0) * pow(1.0 + (r*r)/(a*a), -0.25);

    // We sample x = v / vesc from f(x) = x^2 (1 - x^2)^{7/2}
    const int MAX_TRIES = 32;
    for (int i = 0; i < MAX_TRIES; ++i)
    {
        float x = rand(seed);          // in (0,1)
        float y = rand(seed) * 0.3;    // envelope scale
                                               // (0.3 > max(f(x)) which is ~0.21)
        float fx = x*x * pow(1.0 - x*x, 3.5);  // stable: domain is 0<x<1

        if (y < fx)
            return x * vesc;                  // accept
    }

    // fallback (extremely rare) — near the distribution peak
    return 0.5 * vesc;
}

vec3 sampleDirection(inout uint seed) {
    float z = rand(seed) * 2.0 - 1.0;
    float t = rand(seed) * 6.28318530718;
    float r = sqrt(max(0.0, 1.0 - z*z));
    return vec3(r * cos(t), r * sin(t), z);
}

vec3 samplePlummerVelocity(inout uint seed, float r, float a)
{
    float vmag = samplePlummerVelocityMag(seed, r, a);
    vec3 dir = sampleDirection(seed);
    return dir * vmag;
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

  float a = 5.0;

  float r = samplePlummerRadius(seed, a);
  vec3 p = sampleDirection(seed) * r;

  vec3 v = samplePlummerVelocity(seed, r, a);
}
