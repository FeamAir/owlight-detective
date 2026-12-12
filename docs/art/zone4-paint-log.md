# Роспись зоны 4 — журнал (второй художник)

Панорамы VP-DOC-1, VP-CONS-1, VP-GARD-1, VP-MAZE-C, крупные планы и кадры зоны 4 (задание директора, шаг 4 решения 55).
Слои-заплатки зон 1–3 (gardengate, docdoor, din_after_supper) — у первого художника, его траты в `zone3-paint-log.md`.
Лимит зоны — $8, пилот VP-DOC-1 — ≤ $1.5. Все запросы fal — через прокси (`game/art_src/painted/z4/fal_z4.py`).

## Траты

| # | Время (UTC) | Модель | Что | Шт. | $ | Итого $ | Итог |
|---|---|---|---|---|---|---|---|
| 1 | 12-11 23:45 | `fal-ai/flux-general/inpainting` | DOC-1 свип 1024 сид 4101 сила 0.72 | 1 | 0.039 | 0.039 | ok → sw_4101_0.72/ (1 файл.) |
| 2 | 12-11 23:45 | `fal-ai/flux-general/inpainting` | DOC-1 свип 1024 сид 4102 сила 0.60 | 1 | 0.039 | 0.078 | ok → sw_4102_0.60/ (1 файл.) |
| 3 | 12-11 23:45 | `fal-ai/flux-general/inpainting` | DOC-1 свип 1024 сид 4101 сила 0.60 | 1 | 0.039 | 0.117 | ok → sw_4101_0.60/ (1 файл.) |
| 4 | 12-11 23:45 | `fal-ai/flux-general/inpainting` | DOC-1 свип 1024 сид 4102 сила 0.72 | 1 | 0.039 | 0.156 | ok → sw_4102_0.72/ (1 файл.) |
| 5 | 12-11 23:46 | `fal-ai/flux-general/inpainting` | DOC-1 финал 2048 сид 4101 сила 0.62 | 1 | 0.157 | 0.313 | ok → F1/ (1 файл.) |
| 6 | 12-11 23:46 | `fal-ai/esrgan` | DOC-1 ESRGAN x2 | 1 | 0.010 | 0.323 | ok → F1x2/ (1 файл.) |
| 7 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 потолочная лампа (Kontext) | 1 | 0.040 | 0.363 | ok → KL/ (1 файл.) |
| 8 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 вид -90: материалы + предметы (Kontext) | 1 | 0.040 | 0.403 | ok → KM_-90/ (1 файл.) |
| 9 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 вид 150: материалы + предметы (Kontext) | 1 | 0.040 | 0.443 | ok → KM_150/ (1 файл.) |
| 10 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 вид -150: материалы + предметы (Kontext) | 1 | 0.040 | 0.483 | ok → KM_-150/ (1 файл.) |
| 11 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 вид -30: материалы + предметы (Kontext) | 1 | 0.040 | 0.523 | ok → KM_-30/ (1 файл.) |
| 12 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 вид 90: материалы + предметы (Kontext) | 1 | 0.040 | 0.563 | ok → KM_90/ (1 файл.) |
| 13 | 12-11 23:49 | `fal-ai/flux-pro/kontext` | DOC-1 вид 30: материалы + предметы (Kontext) | 1 | 0.040 | 0.603 | ok → KM_30/ (1 файл.) |
| 14 | 12-11 23:52 | `fal-ai/flux-pro/kontext` | DOC-1 вид -30: только материалы (Kontext) | 1 | 0.040 | 0.643 | ok → KM_-30/ (1 файл.) |
| 15 | 12-11 23:52 | `fal-ai/flux-pro/kontext` | DOC-1 вид -90: только материалы (Kontext) | 1 | 0.040 | 0.683 | ok → KM_-90/ (1 файл.) |
| 16 | 12-11 23:52 | `fal-ai/flux-pro/kontext` | DOC-1 вид -150: только материалы (Kontext) | 1 | 0.040 | 0.723 | ok → KM_-150/ (1 файл.) |
| 17 | 12-11 23:52 | `fal-ai/flux-pro/kontext` | DOC-1 вид 30: только материалы (Kontext) | 1 | 0.040 | 0.763 | ok → KM_30/ (1 файл.) |
| 18 | 12-11 23:52 | `fal-ai/flux-pro/kontext` | DOC-1 вид 90: только материалы (Kontext) | 1 | 0.040 | 0.803 | ok → KM_90/ (1 файл.) |
| 19 | 12-11 23:52 | `fal-ai/flux-pro/kontext` | DOC-1 вид 150: только материалы (Kontext) | 1 | 0.040 | 0.843 | ok → KM_150/ (1 файл.) |
| 20 | 12-11 23:57 | `fal-ai/flux-pro/kontext` | DOC-1 стол с журналом (Kontext) | 1 | 0.040 | 0.883 | ok → KO_desk/ (1 файл.) |
| 21 | 12-11 23:57 | `fal-ai/flux-pro/kontext` | DOC-1 весы и гири (Kontext) | 1 | 0.040 | 0.923 | ok → KO_scales/ (1 файл.) |
| 22 | 12-11 23:57 | `fal-ai/flux-pro/kontext` | DOC-1 аптечка на комоде (Kontext) | 1 | 0.040 | 0.963 | ok → KO_chest/ (1 файл.) |
| 23 | 12-11 23:57 | `fal-ai/flux-pro/kontext` | DOC-1 саквояж (Kontext) | 1 | 0.040 | 1.003 | ok → KO_bag/ (1 файл.) |
| 24 | 12-11 23:57 | `fal-ai/flux-pro/kontext` | DOC-1 весы и гири, проба 2 (Kontext) | 1 | 0.040 | 1.043 | ok → KO_scales2/ (1 файл.) |
| 25 | 12-11 23:57 | `fal-ai/flux-pro/kontext` | DOC-1 стол с журналом, проба 2 (Kontext) | 1 | 0.040 | 1.083 | ok → KO_desk2/ (1 файл.) |
| 26 | 12-12 00:03 | `fal-ai/flux-pro/kontext` | DOC-1 стол с журналом, проба 3 (Kontext) | 1 | 0.040 | 1.123 | ok → KO_desk3/ (1 файл.) |
| 27 | 12-12 00:03 | `fal-ai/flux-pro/kontext` | DOC-1 весы и гири, проба 3 (Kontext) | 1 | 0.040 | 1.163 | ok → KO_scales3/ (1 файл.) |
