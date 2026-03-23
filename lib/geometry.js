// lib/geometry.js — mesh primitives and normal computation

import { vec3Add, vec3Sub, vec3Cross, vec3Normalize } from './math.js';

// ── Normal computation ────────────────────────────────────────────────────────

export function computeNormals(mesh) {
  const numOfTri = mesh.indices.length / 3;
  const length   = mesh.normals.length;

  for (let i = 0; i < length; ++i) mesh.normals[i] = 0.0;

  for (let i = 0; i < numOfTri; ++i) {
    const v0 = mesh.indices[3 * i];
    const v1 = mesh.indices[3 * i + 1];
    const v2 = mesh.indices[3 * i + 2];

    const p0 = [mesh.positions[3*v0], mesh.positions[3*v0+1], mesh.positions[3*v0+2]];
    const p1 = [mesh.positions[3*v1], mesh.positions[3*v1+1], mesh.positions[3*v1+2]];
    const p2 = [mesh.positions[3*v2], mesh.positions[3*v2+1], mesh.positions[3*v2+2]];

    const nt = vec3Normalize(vec3Cross(vec3Sub(p1, p0), vec3Sub(p2, p1)));

    mesh.normals[3*v0]   += nt[0]; mesh.normals[3*v0+1] += nt[1]; mesh.normals[3*v0+2] += nt[2];
    mesh.normals[3*v1]   += nt[0]; mesh.normals[3*v1+1] += nt[1]; mesh.normals[3*v1+2] += nt[2];
    mesh.normals[3*v2]   += nt[0]; mesh.normals[3*v2+1] += nt[1]; mesh.normals[3*v2+2] += nt[2];
  }

  for (let i = 0; i < length / 3; ++i) {
    const ni  = [mesh.normals[3*i], mesh.normals[3*i+1], mesh.normals[3*i+2]];
    const nni = vec3Normalize(ni);
    mesh.normals[3*i]   = nni[0];
    mesh.normals[3*i+1] = nni[1];
    mesh.normals[3*i+2] = nni[2];
  }
}

// ── Primitives ────────────────────────────────────────────────────────────────

export function createQuad(origin, edge0, edge1) {
  const a = vec3Add(origin, edge0);
  const b = vec3Add(a, edge1);
  const c = vec3Add(origin, edge1);

  const positions = origin.concat(a).concat(b).concat(c);
  const n         = vec3Cross(edge0, edge1);
  const normals   = n.concat(n).concat(n).concat(n);
  const indices   = [0, 1, 2, 0, 2, 3];

  return {
    positions: new Float32Array(positions),
    normals:   new Float32Array(normals),
    indices:   new Uint32Array(indices),
  };
}

export function createSphere(radius, latitudeRes, longitudeRes) {
  const positions = [];
  const normals   = [];
  const indices   = [];

  for (let lat = 0; lat <= latitudeRes; lat++) {
    const theta    = (lat * Math.PI) / latitudeRes;
    const sinTheta = Math.sin(theta);
    const cosTheta = Math.cos(theta);

    for (let lon = 0; lon <= longitudeRes; lon++) {
      const phi    = (lon * 2 * Math.PI) / longitudeRes;
      const sinPhi = Math.sin(phi);
      const cosPhi = Math.cos(phi);

      const x = cosPhi * sinTheta;
      const y = cosTheta;
      const z = sinPhi * sinTheta;

      positions.push(radius * x, radius * y, radius * z);
      normals.push(x, y, z);
    }
  }

  for (let lat = 0; lat < latitudeRes; lat++) {
    for (let lon = 0; lon < longitudeRes; lon++) {
      const first  = lat * (longitudeRes + 1) + lon;
      const second = first + longitudeRes + 1;
      indices.push(first, first + 1, second, second, first + 1, second + 1);
    }
  }

  return {
    positions: new Float32Array(positions),
    normals:   new Float32Array(normals),
    indices:   new Uint32Array(indices),
  };
}
