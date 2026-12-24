# booktone.py: cu_study_bookcase (Kontext fit, row 33) toned to the bookcase as the painted study shows it
# (pan_study_n1_day, yaw 227.2, pitch -2.3, fov 60): Lab mean/std moved 70 % towards the room's bookcase crop.
# Run in the zone 10 scratch dir: reads kc/study_bookcase_f.png and w/room_bk.png (the room view), writes kc/study_bookcase_b.png.
import cv2, numpy as np
a = cv2.imread('kc/study_bookcase_f.png'); r = cv2.imread('w/room_bk.png')[130:500, 235:505]
A = cv2.cvtColor(a, cv2.COLOR_BGR2LAB).astype(np.float32); R = cv2.cvtColor(r, cv2.COLOR_BGR2LAB).astype(np.float32)
ma, sa = A.reshape(-1, 3).mean(0), A.reshape(-1, 3).std(0); mr, sr = R.reshape(-1, 3).mean(0), R.reshape(-1, 3).std(0)
k = 0.7; T = (A - ma) * (1 + k * (sr / sa - 1)) + ma + k * (mr - ma)
cv2.imwrite('kc/study_bookcase_b.png', cv2.cvtColor(np.clip(T, 0, 255).astype(np.uint8), cv2.COLOR_LAB2BGR))
