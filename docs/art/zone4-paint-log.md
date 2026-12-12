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
| 28 | 12-12 00:28 | `fal-ai/flux-pro/kontext` | DOC-1 вешалка с сюртуком (Kontext) | 1 | 0.040 | 1.203 | ok → KO_coat/ (1 файл.) |
| 29 | 12-12 00:49 | `fal-ai/flux-general/inpainting` | DOC-1 окно и шторы по прямым (flux inpaint) | 1 | 0.079 | 1.282 | ok → KW1/ (1 файл.) |
| 30 | 12-12 00:52 | `fal-ai/flux-pro/kontext` | DOC-1 мягкий саквояж (Kontext) | 1 | 0.040 | 1.322 | ok → KO_bag2/ (1 файл.) |
| 31 | 12-12 00:53 | `fal-ai/flux-general/inpainting` | DOC-1 мягкий саквояж (flux inpaint) | 1 | 0.037 | 1.359 | ok → KB_bag/ (1 файл.) |
| 32 | 12-12 00:53 | `fal-ai/flux-general/inpainting` | DOC-1 мягкий саквояж, проба 2 (flux inpaint) | 1 | 0.037 | 1.396 | ok → KB_bag2/ (1 файл.) |
| 33 | 12-12 00:53 | `fal-ai/flux-pro/kontext` | DOC-1 саквояж раскрыть (Kontext) | 1 | 0.040 | 1.436 | ok → KO_bag3/ (1 файл.) |
| 34 | 12-12 00:54 | `fal-ai/flux-general/inpainting` | DOC-1 саквояж раскрытый, проба 3 (flux inpaint) | 1 | 0.037 | 1.473 | ok → KB_bag3/ (1 файл.) |
| 35 | 12-12 01:02 | `fal-ai/flux-general/inpainting` | cu_doc_desk: крупный план по каркасу (контуры) | 1 | 0.086 | 1.559 | ok → cu_doc_desk_4402/ (1 файл.) |
| 36 | 12-12 01:02 | `fal-ai/flux-general/inpainting` | cu_doc_window: крупный план по каркасу (контуры) | 1 | 0.086 | 1.645 | ok → cu_doc_window_4406/ (1 файл.) |
| 37 | 12-12 01:02 | `fal-ai/flux-general/inpainting` | cu_doc_kit_open: крупный план по каркасу (контуры) | 1 | 0.086 | 1.731 | ok → cu_doc_kit_open_4404/ (1 файл.) |
| 38 | 12-12 01:02 | `fal-ai/flux-general/inpainting` | cu_doc_scales: крупный план по каркасу (контуры) | 1 | 0.086 | 1.817 | ok → cu_doc_scales_4405/ (1 файл.) |
| 39 | 12-12 01:02 | `fal-ai/flux-general/inpainting` | cu_doc_kit: крупный план по каркасу (контуры) | 1 | 0.086 | 1.903 | ok → cu_doc_kit_4403/ (1 файл.) |
| 40 | 12-12 01:02 | `fal-ai/flux-general/inpainting` | cu_doc_bag: крупный план по каркасу (контуры) | 1 | 0.086 | 1.989 | ok → cu_doc_bag_4401/ (1 файл.) |
| 41 | 12-12 01:02 | `fal-ai/flux-pro/kontext` | cu_doc_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 2.029 | ok → cu_doc_desk_k1/ (1 файл.) |
| 42 | 12-12 01:02 | `fal-ai/flux-pro/kontext` | cu_doc_scales: крупный план (Kontext по каркасу) | 1 | 0.040 | 2.069 | ok → cu_doc_scales_k1/ (1 файл.) |
| 43 | 12-12 01:02 | `fal-ai/flux-pro/kontext` | cu_doc_kit: крупный план (Kontext по каркасу) | 1 | 0.040 | 2.109 | ok → cu_doc_kit_k1/ (1 файл.) |
| 44 | 12-12 01:03 | `fal-ai/flux-general/inpainting` | cu_doc_scales: крупный план по каркасу (контуры) | 1 | 0.086 | 2.195 | ok → cu_doc_scales_4415/ (1 файл.) |
| 45 | 12-12 01:03 | `fal-ai/flux-general/inpainting` | cu_doc_desk: крупный план по каркасу (контуры) | 1 | 0.086 | 2.281 | ok → cu_doc_desk_4412/ (1 файл.) |
| 46 | 12-12 01:03 | `fal-ai/flux-general/inpainting` | cu_doc_bag: крупный план по каркасу (контуры) | 1 | 0.086 | 2.367 | ok → cu_doc_bag_4421/ (1 файл.) |
| 47 | 12-12 01:03 | `fal-ai/flux-general/inpainting` | cu_doc_kit_open: крупный план по каркасу (контуры) | 1 | 0.086 | 2.453 | ok → cu_doc_kit_open_4424/ (1 файл.) |
| 48 | 12-12 01:03 | `fal-ai/flux-general/inpainting` | cu_doc_kit: крупный план по каркасу (контуры) | 1 | 0.086 | 2.539 | ok → cu_doc_kit_4423/ (1 файл.) |
| 49 | 12-12 01:03 | `fal-ai/flux-general/inpainting` | cu_doc_window: крупный план по каркасу (контуры) | 1 | 0.086 | 2.625 | ok → cu_doc_window_4426/ (1 файл.) |
| 50 | 12-12 01:04 | `fal-ai/flux-general/inpainting` | cu_doc_bag: раскрыть саквояж (flux inpaint) | 1 | 0.040 | 2.665 | ok → cu_doc_bag_open/ (1 файл.) |
| 51 | 12-12 01:05 | `fal-ai/flux-general/inpainting` | DOC-1 аптечка как в каркасе (flux inpaint) | 1 | 0.079 | 2.744 | ok → KK1/ (1 файл.) |
| 52 | 12-12 01:06 | `fal-ai/flux-general/inpainting` | cu_cons_palm: крупный план по каркасу (контуры) | 1 | 0.086 | 2.830 | ok → cu_cons_palm_4502/ (1 файл.) |
| 53 | 12-12 01:06 | `fal-ai/flux-general/inpainting` | cu_cons_pump_open: крупный план по каркасу (контуры) | 1 | 0.086 | 2.916 | ok → cu_cons_pump_open_4507/ (1 файл.) |
| 54 | 12-12 01:06 | `fal-ai/flux-general/inpainting` | cu_cons_pipes: крупный план по каркасу (контуры) | 1 | 0.086 | 3.002 | ok → cu_cons_pipes_4503/ (1 файл.) |
| 55 | 12-12 01:07 | `fal-ai/flux-general/inpainting` | cu_cons_pump: крупный план по каркасу (контуры) | 1 | 0.086 | 3.088 | ok → cu_cons_pump_4506/ (1 файл.) |
| 56 | 12-12 01:07 | `fal-ai/flux-general/inpainting` | cu_cons_plants_n: крупный план по каркасу (контуры) | 1 | 0.086 | 3.174 | ok → cu_cons_plants_n_4505/ (1 файл.) |
| 57 | 12-12 01:07 | `fal-ai/flux-general/inpainting` | cu_cons_plants: крупный план по каркасу (контуры) | 1 | 0.086 | 3.260 | ok → cu_cons_plants_4504/ (1 файл.) |
| 58 | 12-12 01:08 | `fal-ai/flux-general/inpainting` | cu_cons_bench: крупный план по каркасу (контуры) | 1 | 0.086 | 3.346 | ok → cu_cons_bench_4501/ (1 файл.) |
| 59 | 12-12 01:08 | `fal-ai/flux-general/inpainting` | cu_cons_plants: крупный план по каркасу (контуры) | 1 | 0.086 | 3.432 | ok → cu_cons_plants_4514/ (1 файл.) |
| 60 | 12-12 01:08 | `fal-ai/flux-general/inpainting` | cu_cons_plants_n: крупный план по каркасу (контуры) | 1 | 0.086 | 3.518 | ok → cu_cons_plants_n_4515/ (1 файл.) |
| 61 | 12-12 01:08 | `fal-ai/flux-general/inpainting` | cu_cons_pipes: крупный план по каркасу (контуры) | 1 | 0.086 | 3.604 | ok → cu_cons_pipes_4513/ (1 файл.) |
| 62 | 12-12 01:08 | `fal-ai/flux-general/inpainting` | cu_cons_palm: крупный план по каркасу (контуры) | 1 | 0.086 | 3.690 | ok → cu_cons_palm_4512/ (1 файл.) |
| 63 | 12-12 01:09 | `fal-ai/flux-general/inpainting` | cu_cons_plants: крупный план по каркасу (контуры) | 1 | 0.086 | 3.776 | ok → cu_cons_plants_4524/ (1 файл.) |
| 64 | 12-12 01:10 | `fal-ai/flux-general/inpainting` | cu_gard_plan: крупный план по каркасу (контуры) | 1 | 0.086 | 3.862 | ok → cu_gard_plan_4602/ (1 файл.) |
| 65 | 12-12 01:11 | `fal-ai/flux-general/inpainting` | cu_maze_chapel: крупный план по каркасу (контуры) | 1 | 0.086 | 3.948 | ok → cu_maze_chapel_4603/ (1 файл.) |
| 66 | 12-12 01:11 | `fal-ai/flux-general/inpainting` | cu_maze_dial: крупный план по каркасу (контуры) | 1 | 0.086 | 4.034 | ok → cu_maze_dial_4604/ (1 файл.) |
| 67 | 12-12 01:11 | `fal-ai/flux-general/inpainting` | cu_gard_gate: крупный план по каркасу (контуры) | 1 | 0.086 | 4.120 | ok → cu_gard_gate_4601/ (1 файл.) |
| 68 | 12-12 01:11 | `fal-ai/flux-general/inpainting` | cu_maze_statues: крупный план по каркасу (контуры) | 1 | 0.086 | 4.206 | ok → cu_maze_statues_4605/ (1 файл.) |
| 69 | 12-12 01:11 | `fal-ai/flux-general/inpainting` | cu_liv_orangery: крупный план по каркасу (контуры) | 1 | 0.086 | 4.292 | ok → cu_liv_orangery_4608/ (1 файл.) |
| 70 | 12-12 01:11 | `fal-ai/flux-general/inpainting` | cu_gal_cuckoo_weight: крупный план по каркасу (контуры) | 1 | 0.086 | 4.378 | ok → cu_gal_cuckoo_weight_4606/ (1 файл.) |
| 71 | 12-12 01:12 | `fal-ai/flux-general/inpainting` | cu_kit_pantry: крупный план по каркасу (контуры) | 1 | 0.086 | 4.464 | ok → cu_kit_pantry_4607/ (1 файл.) |
| 72 | 12-12 01:12 | `fal-ai/flux-general/inpainting` | cu_gard_gate: крупный план по каркасу (контуры) | 1 | 0.086 | 4.550 | ok → cu_gard_gate_4611/ (1 файл.) |
| 73 | 12-12 01:14 | `fal-ai/flux-general/inpainting` | CONS-1 одним кадром 2048 сид 4701 сила 0.86 | 1 | 0.157 | 4.707 | ok → F1/ (1 файл.) |
| 74 | 12-12 01:14 | `fal-ai/esrgan` | CONS-1 ESRGAN x2 | 1 | 0.010 | 4.717 | ok → F1x2/ (1 файл.) |
| 75 | 12-12 01:15 | `fal-ai/flux-general/inpainting` | CONS-1 одним кадром, листва мягче, сид 4702 | 1 | 0.157 | 4.874 | ok → F2/ (1 файл.) |
| 76 | 12-12 01:16 | `fal-ai/flux-general/inpainting` | CONS-1 сведение F1+F2, сила 0.5 | 1 | 0.157 | 5.031 | ok → F3/ (1 файл.) |
| 77 | 12-12 01:16 | `fal-ai/esrgan` | CONS-1 F3 ESRGAN x2 | 1 | 0.010 | 5.041 | ok → F3x2/ (1 файл.) |
| 78 | 12-12 01:17 | `fal-ai/flux-general/inpainting` | CONS-1 крона пальмы без фонаря | 1 | 0.013 | 5.054 | ok → palm_fix/ (1 файл.) |
| 79 | 12-12 01:17 | `fal-ai/flux-general/inpainting` | CONS-1 крона пальмы, повтор (чёрный кадр) | 1 | 0.013 | 5.067 | ok → palm_fix2/ (1 файл.) |
| 80 | 12-12 01:17 | `fal-ai/flux-general/inpainting` | CONS-1 ствол пальмы | 1 | 0.006 | 5.073 | ok → trunk_fix/ (1 файл.) |
| 81 | 12-12 01:18 | `fal-ai/flux-general/inpainting` | CONS-1 растение на тумбе слева | 1 | 0.004 | 5.077 | ok → egL_fix/ (1 файл.) |
| 82 | 12-12 01:18 | `fal-ai/flux-general/inpainting` | CONS-1 большое дерево в кадке справа | 1 | 0.010 | 5.087 | ok → egR_fix/ (1 файл.) |
| 83 | 12-12 01:18 | `fal-ai/flux-general/inpainting` | CONS-1 большое дерево справа, повтор | 1 | 0.010 | 5.097 | ok → egR_fix2/ (1 файл.) |
| 84 | 12-12 01:20 | `fal-ai/flux-general/inpainting` | CONS-1 лампа и чашки на скамье | 1 | 0.011 | 5.108 | ok → res/ (1 файл.) |
| 85 | 12-12 01:20 | `fal-ai/flux-general/inpainting` | CONS-1 насос, вентили, расписание | 1 | 0.025 | 5.133 | ok → res/ (1 файл.) |
| 86 | 12-12 01:20 | `fal-ai/flux-general/inpainting` | CONS-1 лампа и чашки, повтор | 1 | 0.011 | 5.144 | ok → res/ (1 файл.) |
| 87 | 12-12 01:20 | `fal-ai/flux-general/inpainting` | CONS-1 лампа и чашки крупно | 1 | 0.079 | 5.223 | ok → res/ (1 файл.) |
| 88 | 12-12 01:21 | `fal-ai/flux-general/inpainting` | CONS-1 общее сведение заплаток, сила 0.42 | 1 | 0.157 | 5.380 | ok → F4/ (1 файл.) |
| 89 | 12-12 01:24 | `fal-ai/esrgan` | CONS-1 F4 ESRGAN x2 | 1 | 0.010 | 5.390 | ok → F4x2/ (1 файл.) |
| 90 | 12-12 01:26 | `fal-ai/flux-general/inpainting` | CONS-1 стена у двери в гостиную (шов 180°) | 1 | 0.009 | 5.399 | ok → res/ (1 файл.) |
| 91 | 12-12 01:29 | `fal-ai/flux-general/inpainting` | GARD-1 сумерки одним кадром, сид 4801 | 1 | 0.157 | 5.556 | ok → F1/ (1 файл.) |
| 92 | 12-12 01:30 | `fal-ai/flux-general/inpainting` | GARD-1 второй проход: изгородь, тёмные стены, окна | 1 | 0.157 | 5.713 | ok → F2/ (1 файл.) |
| 93 | 12-12 01:31 | `fal-ai/esrgan` | GARD-1 ESRGAN x2 | 1 | 0.010 | 5.723 | ok → F1x2/ (1 файл.) |
| 94 | 12-12 01:31 | `fal-ai/flux-general/inpainting` | GARD-1 живая изгородь лабиринта | 1 | 0.053 | 5.776 | ok → res/ (1 файл.) |
| 95 | 12-12 01:32 | `fal-ai/flux-general/inpainting` | GARD-1 изгородь, повтор без карты глубины | 1 | 0.025 | 5.801 | ok → res2/ (1 файл.) |
| 96 | 12-12 01:32 | `fal-ai/flux-general/inpainting` | GARD-1 столбик таблички | 1 | 0.026 | 5.827 | ok → res/ (1 файл.) |
| 97 | 12-12 01:35 | `fal-ai/flux-general/inpainting` | GARD-1 дом в сумерках, окна (bl) | 1 | 0.027 | 5.854 | ok → res/ (1 файл.) |
| 98 | 12-12 01:35 | `fal-ai/flux-general/inpainting` | GARD-1 дом в сумерках, окна (br) | 1 | 0.011 | 5.865 | ok → res/ (1 файл.) |
| 99 | 12-12 01:37 | `fal-ai/flux-general/inpainting` | MAZE-C сумерки одним кадром, сид 4901 | 1 | 0.157 | 6.022 | ok → F1/ (1 файл.) |
| 100 | 12-12 01:38 | `fal-ai/esrgan` | MAZE-C ESRGAN x2 | 1 | 0.010 | 6.032 | ok → F1x2/ (1 файл.) |
| 101 | 12-12 01:38 | `fal-ai/flux-general/inpainting` | MAZE-C изгородь, часть 1 | 1 | 0.022 | 6.054 | ok → res0/ (1 файл.) |
| 102 | 12-12 01:38 | `fal-ai/flux-general/inpainting` | MAZE-C изгородь, часть 2 | 1 | 0.022 | 6.076 | ok → res1/ (1 файл.) |
| 103 | 12-12 01:39 | `fal-ai/flux-general/inpainting` | MAZE-C солнечные часы без гномона | 1 | 0.063 | 6.139 | ok → res/ (1 файл.) |
| 104 | 12-12 01:48 | `fal-ai/flux-general/inpainting` | MAZE-C часовня за изгородью | 1 | 0.052 | 6.191 | ok → res/ (1 файл.) |
| 105 | 12-12 01:48 | `fal-ai/flux-general/inpainting` | MAZE-C часовня, второй проход фактуры | 1 | 0.052 | 6.243 | ok → res2/ (1 файл.) |
| 106 | 12-12 01:53 | `fal-ai/flux-general/inpainting` | scene_supper: крупный план по каркасу (контуры) | 1 | 0.086 | 6.329 | ok → scene_supper_4950/ (1 файл.) |
| 107 | 12-12 01:54 | `fal-ai/flux-general/inpainting` | scene_supper: крупный план по каркасу (контуры) | 1 | 0.086 | 6.415 | ok → scene_supper_4951/ (1 файл.) |
| 108 | 12-12 01:54 | `fal-ai/flux-general/inpainting` | night1_hall: крупный план по каркасу (контуры) | 1 | 0.086 | 6.501 | ok → night1_hall_4960/ (1 файл.) |
| 109 | 12-12 01:55 | `fal-ai/flux-pro/kontext` | night1_hall: крупный план (Kontext по каркасу) | 1 | 0.040 | 6.541 | ok → night1_hall_k1/ (1 файл.) |
| 110 | 12-12 01:56 | `fal-ai/flux-pro/kontext` | night1_dining: крупный план (Kontext по каркасу) | 1 | 0.040 | 6.581 | ok → night1_dining_k1/ (1 файл.) |
| 111 | 12-12 01:56 | `fal-ai/flux-pro/kontext` | night1_dining: крупный план (Kontext по каркасу) | 1 | 0.040 | 6.621 | ok → night1_dining_k2/ (1 файл.) |

## Пилот — гостевая доктора VP-DOC-1 (второй художник)
- Каркас: проходы точки (render_sample_z2, 10 видов) → equirect 4096 (расстояния, нормали, id); богатый каркас по
  рецепту библиотеки (`room4.py`): тёмно-оливковые полосатые обои над ореховой панелью, карниз, дощатый пол,
  потолок — гладкая известковая штукатурка.
- Одним кадром flux-general + ControlNet depth/canny: свип 1024 (сиды 4101/4102 × сила 0.60/0.72) → финал 2048,
  сид 4101, сила 0.62 → ESRGAN ×2. Пол и потолок — по плоскостям, свет с росписи.
- Kontext по 6 кадрам игрока: «материалы + предметы» (строки 7–13) и «только материалы» (14–19); в сборку взяты
  −150/−90/−30 из второго прохода, 30/90/150 из первого (окно с крышей оранжереи в сумерках, кровать, дверь).
- Предметы загадок — точечными правками Kontext на узких кадрах и вклейкой по маскам: весы с двумя чашками и ящик
  с 6 латунными гирями (HS-DOC-SCALES), дубовая аптечка с латунной оковкой на комоде (HS-DOC-KIT), раскрытый
  чёрный саквояж на кресле (HS-DOC-BAG), раскрытый журнал, футляр пенсне и лампа с зелёным абажуром на столе
  (HS-DOC-DESK). Пузырьков, надписей, картин и знаков нет; лабиринта за окном нет.
- Вешалка с сюртуком вместо доски каркаса, потолочная лампа — латунь с опаловым шаром, умывальник с тёмным
  зеркалом; батарея и овальная картина убраны; ковёр — персидский узор по плоскости пола (приглушён).
- Яркость (медиана по поясу стен): гостевая 50, гостиная 51, кабинет 58 — решение 53.
- Касания не двигались, все на своих предметах (`docs/art/zone4-r1/doc_hotspots.jpg`).
- Не сделано в пилоте: следы шва полос обоев у вешалки (верх-лево), лёгкий след старой лампы у весов; в
  `pano_qa.yaml` нет зоны 4 (проверка не запускается).
- Траты пилота: строки 1–28, **$1.203** из $1.5.
- Листы `docs/art/zone4-r1/`: doc_vs_study (каждые 30°), doc_vs_study_down (−35°), doc_before_after,
  doc_hotspots, doc_pano_small. Скрипты — `builds/zone4-paint-doc/scripts/`, каркас-исходник там же.
