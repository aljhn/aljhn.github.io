#define PI 3.14159265359
#define TWO_PI 6.28318530718

uniform vec2 resolution;

uniform mat4 inverseProjectionMatrix;
uniform mat4 inverseViewMatrix;

uniform float time;

uniform vec3 backgroundColor;
uniform float colorStrength;

uniform int gridSize;
uniform sampler3D gradientTexture;

out vec4 outColor;

vec3 gradient(ivec3 p) {
    ivec3 coord = ivec3(
        ((p.x % gridSize) + gridSize) % gridSize,
        ((p.y % gridSize) + gridSize) % gridSize,
        ((p.z % gridSize) + gridSize) % gridSize
    );

    return texelFetch(gradientTexture, coord, 0).xyz;
}

float noise(vec3 p) {
    ivec3 i = ivec3(floor(p));
    vec3 f = fract(p);

    vec3 u = f * f * f * (f * (f * 6.0 - 15.0) + 10.0);

    float n000 = dot(gradient(i + ivec3(0, 0, 0)), f - vec3(0, 0, 0));
    float n100 = dot(gradient(i + ivec3(1, 0, 0)), f - vec3(1, 0, 0));
    float n010 = dot(gradient(i + ivec3(0, 1, 0)), f - vec3(0, 1, 0));
    float n110 = dot(gradient(i + ivec3(1, 1, 0)), f - vec3(1, 1, 0));

    float n001 = dot(gradient(i + ivec3(0, 0, 1)), f - vec3(0, 0, 1));
    float n101 = dot(gradient(i + ivec3(1, 0, 1)), f - vec3(1, 0, 1));
    float n011 = dot(gradient(i + ivec3(0, 1, 1)), f - vec3(0, 1, 1));
    float n111 = dot(gradient(i + ivec3(1, 1, 1)), f - vec3(1, 1, 1));

    float nx00 = mix(n000, n100, u.x);
    float nx10 = mix(n010, n110, u.x);
    float nx01 = mix(n001, n101, u.x);
    float nx11 = mix(n011, n111, u.x);

    float nxy0 = mix(nx00, nx10, u.y);
    float nxy1 = mix(nx01, nx11, u.y);

    return 2.0 * mix(nxy0, nxy1, u.z);
}

float multiscaleNoise(vec3 p, int octaves) {
    float value = 0.0;
    float amplitude = 0.5;
    float frequency = 2.0;
    float totalAmplitude = 0.0;

    for (int i = 0; i < octaves; i++) {
        value += amplitude * noise(p);
        totalAmplitude += amplitude;

        p *= frequency;
        amplitude *= 0.5;
    }

    return value / totalAmplitude;
}

vec3 domainWarp(vec3 p, float time, int octaves) {
    float period = 60.0;
    float frequency = TWO_PI / period;

    float speed = 0.05;
    float radius = speed * period / TWO_PI;

    float phase = frequency * time;
    float rcos = radius * cos(phase);
    float rsin = radius * sin(phase);

    float x = multiscaleNoise(p + vec3(0.0, rcos, rsin), octaves);
    float y = multiscaleNoise(p + vec3(rsin, 0.0, rcos), octaves);
    float z = multiscaleNoise(p + vec3(rcos, rsin, 0.0), octaves);

    return vec3(x, y, z);
}

void main() {
    vec2 ndc = (gl_FragCoord.xy / resolution) * 2.0 - 1.0;

    vec4 cameraPosition = inverseProjectionMatrix * vec4(ndc, 1.0, 1.0);
    cameraPosition /= cameraPosition.w;

    vec3 rayDirection = normalize(mat3(inverseViewMatrix) * cameraPosition.xyz);

    float noiseScale = 3.0;
    float warpStrength = 2.0;

    vec3 p = rayDirection * noiseScale;
    vec3 displacement = domainWarp(p, time, 3);
    float n = multiscaleNoise(p + warpStrength * displacement, 4);
    vec3 fragColor = backgroundColor + vec3(n * colorStrength);
    outColor = vec4(fragColor, 1.0);
}
