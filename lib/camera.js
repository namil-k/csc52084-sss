// lib/camera.js — orbit camera (yaw/pitch/radius)

import { mat4Identity, mat4Perspective } from './math.js';

export function getCameraPosition(camera) {
  return [
    camera.target[0] + camera.radius * Math.cos(camera.pitch) * Math.sin(camera.yaw),
    camera.target[1] + camera.radius * Math.sin(camera.pitch),
    camera.target[2] + camera.radius * Math.cos(camera.pitch) * Math.cos(camera.yaw),
  ];
}

export function pan(camera, dx, dy) {
  const cosYaw = Math.cos(camera.yaw);
  const sinYaw = Math.sin(camera.yaw);

  const rightX = cosYaw;
  const rightZ = -sinYaw;

  const scale = camera.radius * camera.panSpeed;

  camera.target[0] -= (rightX * dx) * scale;
  camera.target[1] -= dy * scale;
  camera.target[2] -= (rightZ * dx) * scale;
}

export function lookAt(out, eye, target, up) {
  let zx = eye[0] - target[0];
  let zy = eye[1] - target[1];
  let zz = eye[2] - target[2];

  let len = Math.hypot(zx, zy, zz);
  zx /= len; zy /= len; zz /= len;

  let xx = up[1] * zz - up[2] * zy;
  let xy = up[2] * zx - up[0] * zz;
  let xz = up[0] * zy - up[1] * zx;

  len = Math.hypot(xx, xy, xz);
  xx /= len; xy /= len; xz /= len;

  const yx = zy * xz - zz * xy;
  const yy = zz * xx - zx * xz;
  const yz = zx * xy - zy * xx;

  out[0]  = xx; out[1]  = yx; out[2]  = zx; out[3]  = 0;
  out[4]  = xy; out[5]  = yy; out[6]  = zy; out[7]  = 0;
  out[8]  = xz; out[9]  = yz; out[10] = zz; out[11] = 0;
  out[12] = -(xx * eye[0] + xy * eye[1] + xz * eye[2]);
  out[13] = -(yx * eye[0] + yy * eye[1] + yz * eye[2]);
  out[14] = -(zx * eye[0] + zy * eye[1] + zz * eye[2]);
  out[15] = 1;
}

export function updateCamera(camera) {
  const eye = getCameraPosition(camera);
  lookAt(camera.viewMat, eye, camera.target, camera.up);
}

export function createCamera(aspect) {
  const camera = {};
  camera.modelMat = mat4Identity();
  camera.viewMat  = mat4Identity();

  camera.fov    = Math.PI / 4.0;
  camera.aspect = aspect;
  camera.near   = 0.1;
  camera.far    = 10000.0;
  camera.projMat = mat4Perspective(camera.fov, camera.aspect, camera.near, camera.far);

  camera.yaw    = 0;
  camera.pitch  = 0;
  camera.radius = 3.0;

  camera.target = [0.0, 0.0, 0.0];
  camera.up     = [0, 1, 0];

  camera.rotateSpeed = 0.005;
  camera.zoomSpeed   = 0.001;
  camera.panSpeed    = 0.002;

  camera.minRadius = 0.5;
  camera.maxRadius = 10000;

  camera.dragging = false;
  camera.panning  = false;
  camera.lastX    = 0;
  camera.lastY    = 0;

  return camera;
}
