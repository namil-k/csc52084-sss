const PI = 3.14159265;

struct Uniforms {
  mvp        : mat4x4f,
  mv         : mat4x4f,
  lightPos   : vec4f,   // xyz = position, w = intensity
  camPos     : vec4f,   // xyz = position, w = brdfMode (0=Blinn-Phong, 1=GGX)
  lightColor : vec4f,   // rgb = color (linear)
  skinColor  : vec4f,   // rgb = color (linear), w = roughness
}
@group(0) @binding(0) var<uniform> uni: Uniforms;

struct ObjParams {
  color : vec4f, // rgb = albedo, w = matte (1=skin, 0=non-skin)
}
@group(1) @binding(0) var<uniform> obj: ObjParams;
@group(1) @binding(1) var albedoTex : texture_2d<f32>;
@group(1) @binding(2) var albedoSamp : sampler;

struct VertOut {
  @builtin(position) pos      : vec4f,
  @location(0)       nrm      : vec3f,
  @location(1)       worldPos : vec3f,
  @location(2)       uv       : vec2f,
}

@vertex
fn vsMain(
  @location(0) position : vec3f,
  @location(1) normal   : vec3f,
  @location(2) texcoord : vec2f,
) -> VertOut {
  var out : VertOut;
  out.pos = uni.mvp * vec4f(position, 1.0);
  out.nrm = (uni.mv * vec4f(normal, 0.0)).xyz;
  out.worldPos = position;
  out.uv = texcoord;
  return out;
}

fn sqr(x: f32) -> f32 { return x * x; }

fn TrowbridgeReitzNDF(wh: vec3f, n: vec3f, alpha: f32) -> f32 {
  let a2 = sqr(alpha);
  return a2 / (PI * sqr(1.0 + (a2 - 1.0) * sqr(dot(n, wh))));
}

fn SchlickFresnel(wi: vec3f, wh: vec3f, F0: vec3f) -> vec3f {
  return F0 + (1.0 - F0) * pow(1.0 - max(0.0, dot(wi, wh)), 5.0);
}

fn SmithG1(w: vec3f, n: vec3f, alpha: f32) -> f32 {
  let NdotW = max(dot(n, w), 0.001);
  let a2 = sqr(alpha);
  return (2.0 * NdotW) / (NdotW + sqrt(a2 + (1.0 - a2) * sqr(NdotW)));
}

struct GBufferOutput {
  @location(0) diffuse  : vec4f,
  @location(1) specular : vec4f,
  @location(2) depth    : f32,
  @location(3) matte    : f32,
}

@fragment
fn fsMain(in: VertOut) -> GBufferOutput {
  let N = normalize(in.nrm);
  let L = normalize(uni.lightPos.xyz - in.worldPos);
  let V = normalize(uni.camPos.xyz - in.worldPos);
  let H = normalize(L + V);

  let intensity = uni.lightPos.w;
  let lc = uni.lightColor.rgb;
  let matteVal = obj.color.w;
  let roughness = uni.skinColor.w;
  let brdfMode = u32(uni.camPos.w);

  var sc = obj.color.rgb;
  if (matteVal > 0.5) {
    let texSrgb = textureSample(albedoTex, albedoSamp, in.uv).rgb;
    // sRGB → linear
    sc = pow(texSrgb, vec3f(2.2));
  }

  let NdotL = max(0.0, dot(N, L));
  let ambient = 0.08;
  let ir = lc * intensity;

  var diffuse = vec3f(0.0);
  var spec = vec3f(0.0);

  if (brdfMode == 1u) {
    let alpha = max(roughness * roughness, 0.01);
    let F0 = vec3f(0.04);

    if (NdotL > 0.0) {
      let F = SchlickFresnel(L, H, F0);
      let D = TrowbridgeReitzNDF(H, N, alpha);
      let G = SmithG1(L, N, alpha) * SmithG1(V, N, alpha);

      let fd = sc * (vec3f(1.0) - F0) / PI;
      let fs = F * D * G / 4.0;

      diffuse = ir * fd * NdotL + sc * ambient;
      spec = ir * fs * NdotL;
    } else {
      diffuse = sc * ambient;
    }
  } else {
    let NdotH = max(0.0, dot(N, H));
    let shininess = 2.0 / (roughness * roughness + 0.001) - 2.0;
    spec = vec3f(pow(NdotH, shininess) * 0.3 * intensity);
    diffuse = sc * lc * (NdotL * intensity * 0.85 + ambient);
  }

  var out : GBufferOutput;
  out.diffuse = vec4f(diffuse, 1.0);
  out.specular = vec4f(spec, 1.0);
  out.depth = in.pos.w;
  out.matte = matteVal;
  return out;
}
