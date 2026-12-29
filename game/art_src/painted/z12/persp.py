#!/usr/bin/env python3
"""persp.py — gnomonic view of an equirect panorama and the way back.
  view PANO YAW PITCH FOV SIZE OUT.png          → perspective view
  back PANO YAW PITCH FOV EDITED.png OUT_PANO   → pano pixels inside the view resampled from the edited view"""
import sys, numpy as np, cv2
def rot(yaw, pitch):
    y, p = np.radians(yaw), np.radians(pitch)
    Ry = np.array([[np.cos(y), 0, np.sin(y)], [0, 1, 0], [-np.sin(y), 0, np.cos(y)]])
    Rx = np.array([[1, 0, 0], [0, np.cos(p), -np.sin(p)], [0, np.sin(p), np.cos(p)]])
    return Ry @ Rx
def dirs_to_eq(d, W, H):
    lon = np.arctan2(d[..., 0], d[..., 2]); lat = np.arcsin(np.clip(d[..., 1], -1, 1))
    return ((np.degrees(lon) % 360) / 360 * W).astype(np.float32), ((90 - np.degrees(lat)) / 180 * H).astype(np.float32)
cmd = sys.argv[1]
if cmd == "view":
    pano, yaw, pitch, fov, n, out = sys.argv[2], *map(float, sys.argv[3:6]), int(sys.argv[6]), sys.argv[7]
    P = cv2.imread(pano); H, W = P.shape[:2]
    f = n / 2 / np.tan(np.radians(fov / 2)); u, v = np.meshgrid(np.arange(n) - n / 2 + .5, np.arange(n) - n / 2 + .5)
    d = np.stack([u, -v, np.full_like(u, f)], -1); d /= np.linalg.norm(d, axis=-1, keepdims=True)
    d = d @ rot(yaw, pitch).T; mx, my = dirs_to_eq(d, W, H)
    cv2.imwrite(out, cv2.remap(P, mx, my, cv2.INTER_CUBIC, borderMode=cv2.BORDER_WRAP))
else:
    pano, yaw, pitch, fov, ed, out = sys.argv[2], *map(float, sys.argv[3:6]), sys.argv[6], sys.argv[7]
    P = cv2.imread(pano); H, W = P.shape[:2]; E = cv2.imread(ed); n = E.shape[0]
    f = n / 2 / np.tan(np.radians(fov / 2))
    xs, ys = np.meshgrid(np.arange(W) + .5, np.arange(H) + .5)
    lon = np.radians(xs / W * 360); lat = np.radians(90 - ys / H * 180)
    d = np.stack([np.cos(lat) * np.sin(lon), np.sin(lat), np.cos(lat) * np.cos(lon)], -1)
    c = d @ rot(yaw, pitch)                     # into camera space
    ok = c[..., 2] > 1e-3
    u = np.where(ok, c[..., 0] / np.maximum(c[..., 2], 1e-3) * f + n / 2 - .5, -1).astype(np.float32)
    v = np.where(ok, -c[..., 1] / np.maximum(c[..., 2], 1e-3) * f + n / 2 - .5, -1).astype(np.float32)
    inside = ok & (u > 2) & (u < n - 3) & (v > 2) & (v < n - 3)
    S = cv2.remap(E, u, v, cv2.INTER_CUBIC)
    # only where the edit differs from the untouched view (the rest of the pano stays bit-identical)
    O = cv2.imread(sys.argv[8]) if len(sys.argv) > 8 else None
    if O is not None:
        D = cv2.remap(O, u, v, cv2.INTER_CUBIC); diff = (np.abs(S.astype(int) - D.astype(int)).sum(-1) > 3)
        inside &= cv2.dilate(diff.astype(np.uint8), np.ones((3, 3))) > 0
    P[inside] = S[inside]; cv2.imwrite(out, P, [cv2.IMWRITE_JPEG_QUALITY, 93])
