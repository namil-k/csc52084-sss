// Single-Gaussian separable blur with parameterized sigma

struct GaussParams {
  dir      : vec2f,
  sigma    : f32,   // d'Eon sigma * sssWidth
  fovy     : f32,
}

@group(0) @binding(0) var colorTex : texture_2d<f32>;
@group(0) @binding(1) var depthTex : texture_2d<f32>;
@group(0) @binding(2) var samp     : sampler;
@group(0) @binding(3) var<uniform> params : GaussParams;

const TAPS = 13;
const tap_pos = array<f32, 13>(
  -3.0, -2.5, -2.0, -1.5, -1.0, -0.5, 0.0, 0.5, 1.0, 1.5, 2.0, 2.5, 3.0
);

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
  let colorM = textureSampleLevel(colorTex, samp, in.uv, 0.0);

  let dims = textureDimensions(depthTex);
  let dc = vec2i(in.uv * vec2f(dims));
  let depthM = textureLoad(depthTex, dc, 0).r;

  if (depthM <= 0.0) {
    return colorM;
  }

  let distToProj = 1.0 / tan(0.5 * params.fovy);
  let scale = distToProj / depthM;
  let screenSigma = params.sigma * scale;

  var blurred = vec3f(0.0);
  var totalW = 0.0;

  for (var i = 0; i < TAPS; i++) {
    let t = tap_pos[i];
    let w = exp(-0.5 * t * t);
    let offset = in.uv + t * screenSigma * params.dir;
    let c = textureSampleLevel(colorTex, samp, offset, 0.0).rgb;
    blurred += w * c;
    totalW += w;
  }

  return vec4f(blurred / totalW, colorM.a);
}
