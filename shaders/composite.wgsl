struct CompParams {
  debugMode      : u32,  // 0=final, 1=diffuse, 2=specular, 3=depth, 4=matte, 5=bloom
  bloomEnabled   : u32,
  bloomIntensity : f32,
  pad0           : u32,
}

@group(0) @binding(0) var diffuseTex : texture_2d<f32>;
@group(0) @binding(1) var specTex    : texture_2d<f32>;
@group(0) @binding(2) var matteTex   : texture_2d<f32>;
@group(0) @binding(3) var depthTex   : texture_2d<f32>;
@group(0) @binding(4) var bloomTex   : texture_2d<f32>;
@group(0) @binding(5) var samp       : sampler;
@group(0) @binding(6) var<uniform> params : CompParams;

struct VertOut {
  @builtin(position) pos : vec4f,
  @location(0)       uv  : vec2f,
}

@vertex
fn vsMain(@builtin(vertex_index) vi : u32) -> VertOut {
  var pos = array<vec2f, 3>(
    vec2f(-1.0, -1.0),
    vec2f( 3.0, -1.0),
    vec2f(-1.0,  3.0),
  );
  var out : VertOut;
  out.pos = vec4f(pos[vi], 0.0, 1.0);
  out.uv = (pos[vi] + 1.0) * 0.5;
  out.uv.y = 1.0 - out.uv.y;
  return out;
}

@fragment
fn fsMain(in: VertOut) -> @location(0) vec4f {
  let diff = textureSampleLevel(diffuseTex, samp, in.uv, 0.0).rgb;
  let spec = textureSampleLevel(specTex, samp, in.uv, 0.0).rgb;
  let matte = textureSampleLevel(matteTex, samp, in.uv, 0.0).r;
  let bloom = textureSampleLevel(bloomTex, samp, in.uv, 0.0).rgb;

  let dims = textureDimensions(depthTex);
  let dc = vec2i(in.uv * vec2f(dims));
  let depth = textureLoad(depthTex, dc, 0).r;

  let bg = vec3f(0.08, 0.08, 0.1);

  if (params.debugMode == 1u) { return vec4f(diff, 1.0); }
  if (params.debugMode == 2u) { return vec4f(spec, 1.0); }
  if (params.debugMode == 3u) { let d = depth / 5.0; return vec4f(d, d, d, 1.0); }
  if (params.debugMode == 4u) { return vec4f(matte, matte, matte, 1.0); }
  if (params.debugMode == 5u) { return vec4f(bloom, 1.0); }

  var hdr = diff + spec;

  if (params.bloomEnabled == 1u) {
    hdr += bloom * params.bloomIntensity;
  }

  let mapped = hdr / (hdr + vec3f(1.0));
  let srgb = pow(mapped, vec3f(1.0 / 2.2));

  // matte=1: skin (SSS applied), matte=0: non-skin or background
  if (depth > 0.0 && matte < 0.5) {
    // non-skin object: show tone-mapped but no SSS
    return vec4f(srgb, 1.0);
  }
  let color = srgb * matte + bg * (1.0 - matte);
  return vec4f(color, 1.0);
}
