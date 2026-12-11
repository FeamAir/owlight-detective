# Зона 2 — роспись эталонной комнаты (кабинет, VP-STUDY-1) — журнал запросов fal

Потолок **10 USD** на эталон (решение директора 5, `docs/round-tables/2026-12-06-zone2-production.md`). Метод — как r16 сторожки (`zone1-paint-log.md`, «одним кадром по блокауту»): рендер каркаса → развёртка → пол и потолок заранее построены по геометрии комнаты → один проход по всей развёртке (FLUX general, ControlNet Union: глубина + контуры) → ESRGAN ×2 → 4096. Предметы загадок и всё с буквами/цифрами — расчётом, без ИИ. Клиент запросов — `game/art_src/painted/z2/fal_z2.py` (сам ведёт этот журнал и отказывает сверх 10 USD). Цены: flux-general ≈ 0.075 $/Мп (развёртка 2048×1024 ≈ 0.157), ESRGAN ≈ 0.01. В подсказках нет названий проекта, компании и имён героев.

## Запросы

| # | Время (UTC) | Модель | Что | Кол-во | ≈ $ | Итого ≈ $ | Результат |
|---|---|---|---|---|---|---|---|
| 1 | 12-06 02:47 | `fal-ai/flux-general/inpainting` | STUDY-1: одним кадром по блокауту, сид 2601, сила 0.88 | 1 | 0.157 | 0.157 | ok → P1/ (1 файл.) |
| 2 | 12-06 02:48 | `fal-ai/flux-general/inpainting` | STUDY-1: одним кадром по блокауту (стены и пол заготовкой), сид 2603, сила 0.78 | 1 | 0.157 | 0.314 | ok → P3/ (1 файл.) |
| 3 | 12-06 02:48 | `fal-ai/flux-general/inpainting` | STUDY-1: одним кадром по блокауту (стены и пол заготовкой), сид 2602, сила 0.72 | 1 | 0.157 | 0.471 | ok → P2/ (1 файл.) |
| 4 | 12-06 02:49 | `fal-ai/flux-general/inpainting` | STUDY-1: одним кадром по блокауту, вариант промпта 2, сид 2604, сила 0.75 | 1 | 0.157 | 0.628 | ok → P4/ (1 файл.) |
| 5 | 12-06 02:50 | `fal-ai/flux-general/inpainting` | STUDY-1: одним кадром по блокауту, вариант промпта 2, сид 2605, сила 0.75 | 1 | 0.157 | 0.785 | ok → P5/ (1 файл.) |
| 6 | 12-06 02:50 | `fal-ai/esrgan` | STUDY-1: увеличение развёртки x2 (основа P4) | 1 | 0.010 | 0.795 | ok → U4/ (1 файл.) |
| 7 | 12-06 02:56 | `fal-ai/flux-general/inpainting` | STUDY-1: книжный шкаф у башни (вид −141°) | 1 | 0.079 | 0.874 | ok → o_book.d/ (1 файл.) |
| 8 | 12-06 02:58 | `fal-ai/flux-general/inpainting` | STUDY-1: шов 0/360 полосой (стена, столик) | 1 | 0.079 | 0.953 | ok → o_seam.d/ (1 файл.) |
| 9 | 12-06 02:58 | `fal-ai/flux-general/inpainting` | STUDY-1: шов 0/360 у потолка | 1 | 0.079 | 1.032 | ok → o_seam2.d/ (1 файл.) |
| 10 | 12-06 02:59 | `fal-ai/flux-general/inpainting` | STUDY-1: сейф у северной стены (вид −105°) | 1 | 0.079 | 1.111 | ok → o_safe.d/ (1 файл.) |
| 11 | 12-06 03:06 | `fal-ai/flux-general/inpainting` | STUDY-1: стол Тарна и предметы на нём (вид −12°) | 1 | 0.079 | 1.190 | ok → o_desk.d/ (1 файл.) |
| 12 | 12-06 03:06 | `fal-ai/flux-general/inpainting` | STUDY-1: стол Тарна, вариант 2616 | 1 | 0.079 | 1.269 | ok → o_desk2.d/ (1 файл.) |
| 13 | 12-06 03:06 | `fal-ai/flux-general/inpainting` | STUDY-1: стол Тарна, вариант 2617 | 1 | 0.079 | 1.348 | ok → o_desk3.d/ (1 файл.) |
| 14 | 12-06 03:07 | `fal-ai/flux-general/inpainting` | STUDY-1: «Полночь», промокашка, дневник, папка (вид −17°, крупно) | 1 | 0.079 | 1.427 | ok → o_owl.d/ (1 файл.) |
| 15 | 12-06 03:08 | `fal-ai/flux-pro/kontext` | STUDY-1: «Полночь» крупно по каркасу (Kontext) | 1 | 0.040 | 1.467 | ok → K_owl/ (1 файл.) |
| 16 | 12-06 03:09 | `fal-ai/flux-pro/kontext` | STUDY-1: стол целиком по каркасу (Kontext) | 1 | 0.040 | 1.507 | ok → K_desk/ (1 файл.) |
| 17 | 12-06 03:10 | `fal-ai/flux-pro/kontext` | STUDY-1: стол целиком по каркасу, один ящик (Kontext) | 1 | 0.040 | 1.547 | ok → K_desk2/ (1 файл.) |
| 18 | 12-06 03:10 | `fal-ai/flux-pro/kontext` | STUDY-1: стол — убрать лишний лист, деталь совы (Kontext правка) | 1 | 0.040 | 1.587 | ok → K_desk3/ (1 файл.) |
| 19 | 12-06 03:11 | `fal-ai/flux-general/inpainting` | STUDY-1: убрать старую лампу и современный стул справа от стола | 1 | 0.079 | 1.666 | ok → o_lampfix.d/ (1 файл.) |
| 20 | 12-06 03:12 | `fal-ai/flux-general/inpainting` | STUDY-1: убрать старую лампу и стул справа от стола (2) | 1 | 0.079 | 1.745 | ok → o_lampfix2.d/ (1 файл.) |
| 21 | 12-06 03:12 | `fal-ai/flux-general/inpainting` | STUDY-1: убрать торшер справа от стола | 1 | 0.079 | 1.824 | ok → o_lampfix3.d/ (1 файл.) |
| 22 | 12-06 03:14 | `fal-ai/flux-general/inpainting` | STUDY-1: южная стена — вместо двух лишних дверей комод и гравюры | 1 | 0.079 | 1.903 | ok → o_swall.d/ (1 файл.) |
| 23 | 12-06 03:14 | `fal-ai/flux-general/inpainting` | STUDY-1: альков — арка с портьерами, кровать, два пустых крючка | 1 | 0.079 | 1.982 | ok → o_alcove.d/ (1 файл.) |
| 24 | 12-06 03:14 | `fal-ai/flux-general/inpainting` | STUDY-1: кожаное кресло, плед сложен на подлокотнике | 1 | 0.079 | 2.061 | ok → o_armchair.d/ (1 файл.) |
| 25 | 12-06 03:15 | `fal-ai/flux-pro/kontext` | STUDY-1: альков — кровать, крючки (Kontext по каркасу) | 1 | 0.040 | 2.101 | ok → K_al/ (1 файл.) |
| 26 | 12-06 03:15 | `fal-ai/flux-pro/kontext` | STUDY-1: кресло, торшер, столик (Kontext по каркасу) | 1 | 0.040 | 2.141 | ok → K_ac/ (1 файл.) |
| 27 | 12-06 03:15 | `fal-ai/flux-pro/kontext` | STUDY-1: южная стена — комод, гравюры (Kontext по каркасу) | 1 | 0.040 | 2.181 | ok → K_sw/ (1 файл.) |
| 28 | 12-06 03:16 | `fal-ai/flux-pro/kontext` | STUDY-1: кресло — убрать плед со спинки (Kontext правка) | 1 | 0.040 | 2.221 | ok → K_ac2/ (1 файл.) |
| 29 | 12-06 03:39 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_desk (Kontext по рендеру болванки) | 1 | 0.040 | 2.261 | ok → KC_cu_study_desk/ (1 файл.) |
| 30 | 12-06 03:40 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_midnight (Kontext по рендеру болванки) | 1 | 0.040 | 2.301 | ok → KC_cu_study_midnight/ (1 файл.) |
| 31 | 12-06 03:40 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_blotter (Kontext по рендеру болванки) | 1 | 0.040 | 2.341 | ok → KC_cu_study_blotter/ (1 файл.) |
| 32 | 12-06 03:40 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_cup (Kontext по рендеру болванки) | 1 | 0.040 | 2.381 | ok → KC_cu_study_cup/ (1 файл.) |
| 33 | 12-06 03:40 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_drawer (Kontext по рендеру болванки) | 1 | 0.040 | 2.421 | ok → KC_cu_study_drawer/ (1 файл.) |
| 34 | 12-06 03:40 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_safe (Kontext по рендеру болванки) | 1 | 0.040 | 2.461 | ok → KC_cu_study_safe/ (1 файл.) |
| 35 | 12-06 03:40 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_alcove (Kontext по рендеру болванки) | 1 | 0.040 | 2.501 | ok → KC_cu_study_alcove/ (1 файл.) |
| 36 | 12-06 03:41 | `fal-ai/flux-pro/kontext/multi` | STUDY-1: крупный план cu_study_midnight, 2-я попытка (Kontext multi, образец — стол панорамы) | 1 | 0.040 | 2.541 | ok → KC2_cu_study_midnight/ (1 файл.) |
| 37 | 12-06 03:41 | `fal-ai/flux-pro/kontext/multi` | STUDY-1: крупный план cu_study_desk, 2-я попытка (Kontext multi, образец — стол панорамы) | 1 | 0.040 | 2.581 | ok → KC2_cu_study_desk/ (1 файл.) |
| 38 | 12-06 03:41 | `fal-ai/flux-pro/kontext/multi` | STUDY-1: крупный план cu_study_blotter, 2-я попытка (Kontext multi, образец — стол панорамы) | 1 | 0.040 | 2.621 | ok → KC2_cu_study_blotter/ (1 файл.) |
| 39 | 12-06 03:42 | `fal-ai/flux-pro/kontext/multi` | STUDY-1: крупный план cu_study_cup, 2-я попытка (Kontext multi, образец — стол панорамы) | 1 | 0.040 | 2.661 | ok → KC2_cu_study_cup/ (1 файл.) |
| 40 | 12-06 03:42 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cu_study_drawer, 2-я попытка | 1 | 0.040 | 2.701 | ok → KC2_cu_study_drawer/ (1 файл.) |
| 41 | 12-06 03:42 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план «Полночь» — правка совы (Kontext) | 1 | 0.040 | 2.741 | ok → KC3_cu_study_midnight/ (1 файл.) |
| 42 | 12-06 03:42 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план стола — правка совы и стены (Kontext) | 1 | 0.040 | 2.781 | ok → KC3_cu_study_desk/ (1 файл.) |
| 43 | 12-06 03:44 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план desk, кадр с полями (Kontext) | 1 | 0.040 | 2.821 | ok → KP_desk/ (1 файл.) |
| 44 | 12-06 03:44 | `fal-ai/flux-pro/kontext` | STUDY-1: крупный план cup, кадр с полями (Kontext) | 1 | 0.040 | 2.861 | ok → KP_cup/ (1 файл.) |
| 45 | 12-06 03:45 | `fal-ai/flux-pro/kontext` | STUDY-1: стол — дорисовать поля кадра (Kontext) | 1 | 0.040 | 2.901 | ok → KO_desk/ (1 файл.) |
| 46 | 12-06 04:15 | `fal-ai/flux-general/inpainting` | STUDY-1 v2: одним кадром, тёплый свет, сид 2701 | 1 | 0.157 | 3.058 | ok → Q1/ (1 файл.) |
| 47 | 12-06 04:15 | `fal-ai/flux-general/inpainting` | STUDY-1 v2: одним кадром, тёплый свет, сид 2702 | 1 | 0.157 | 3.215 | ok → Q2/ (1 файл.) |
| 48 | 12-06 04:16 | `fal-ai/esrgan` | STUDY-1 v2: увеличение x2 (основа Q1) | 1 | 0.010 | 3.225 | ok → UQ1/ (1 файл.) |
| 49 | 12-06 04:17 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида fern (Kontext по панораме) | 1 | 0.040 | 3.265 | ok → KE_fern/ (1 файл.) |
| 50 | 12-06 04:17 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида corr (Kontext по панораме) | 1 | 0.040 | 3.305 | ok → KE_corr/ (1 файл.) |
| 51 | 12-06 04:17 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида terr (Kontext по панораме) | 1 | 0.040 | 3.345 | ok → KE_terr/ (1 файл.) |
| 52 | 12-06 04:18 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида alc (Kontext по панораме) | 1 | 0.040 | 3.385 | ok → KE_alc/ (1 файл.) |
| 53 | 12-06 04:18 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида corr2 (Kontext по панораме) | 1 | 0.040 | 3.425 | ok → KE_corr2/ (1 файл.) |
| 54 | 12-06 04:18 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида terr2 (Kontext по панораме) | 1 | 0.040 | 3.465 | ok → KE_terr2/ (1 файл.) |
| 55 | 12-06 04:19 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида corr3 (Kontext по панораме) | 1 | 0.040 | 3.505 | ok → KE_corr3/ (1 файл.) |
| 56 | 12-06 04:19 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида terr3 (Kontext по панораме) | 1 | 0.040 | 3.545 | ok → KE_terr3/ (1 файл.) |
| 57 | 12-06 04:19 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: дверь террасы, кадр по проёму (Kontext) | 1 | 0.040 | 3.585 | ok → KE_terr4/ (1 файл.) |
| 58 | 12-06 04:20 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KB_terr по рендеру болванки (Kontext) | 1 | 0.040 | 3.625 | ok → KB_terr/ (1 файл.) |
| 59 | 12-06 04:20 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KB_desk по рендеру болванки (Kontext) | 1 | 0.040 | 3.665 | ok → KB_desk/ (1 файл.) |
| 60 | 12-06 04:21 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: сова на столе — гравировка (Kontext правка) | 1 | 0.040 | 3.705 | ok → KB_desk2/ (1 файл.) |
| 61 | 12-06 04:22 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: стол на панораме — один ящик, сова, предметы (Kontext по панораме) | 1 | 0.040 | 3.745 | ok → KE_desk/ (1 файл.) |
| 62 | 12-06 04:22 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: стол — пол под ним ковром (Kontext правка) | 1 | 0.040 | 3.785 | ok → KB_desk3/ (1 файл.) |
| 63 | 12-06 04:29 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида win (Kontext по панораме) | 1 | 0.040 | 3.825 | ok → KE_win/ (1 файл.) |
| 64 | 12-06 04:29 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: правка вида prints (Kontext по панораме) | 1 | 0.040 | 3.865 | ok → KE_prints/ (1 файл.) |
| 65 | 12-06 04:56 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план desk (Kontext, кадр с полями) | 1 | 0.040 | 3.905 | ok → KC_desk/ (1 файл.) |
| 66 | 12-06 04:56 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план midnight (Kontext, кадр с полями) | 1 | 0.040 | 3.945 | ok → KC_midnight/ (1 файл.) |
| 67 | 12-06 04:56 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план blotter (Kontext, кадр с полями) | 1 | 0.040 | 3.985 | ok → KC_blotter/ (1 файл.) |
| 68 | 12-06 04:56 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план cup (Kontext, кадр с полями) | 1 | 0.040 | 4.025 | ok → KC_cup/ (1 файл.) |
| 69 | 12-06 04:56 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план drawer (Kontext, кадр с полями) | 1 | 0.040 | 4.065 | ok → KC_drawer/ (1 файл.) |
| 70 | 12-06 04:57 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план safe (Kontext, кадр с полями) | 1 | 0.040 | 4.105 | ok → KC_safe/ (1 файл.) |
| 71 | 12-06 04:57 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: крупный план alcove (Kontext, кадр с полями) | 1 | 0.040 | 4.145 | ok → KC_alcove/ (1 файл.) |
| 72 | 12-06 04:58 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KR_midnight (Kontext) | 1 | 0.040 | 4.185 | ok → KR_midnight/ (1 файл.) |
| 73 | 12-06 04:58 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KR_desk (Kontext) | 1 | 0.040 | 4.225 | ok → KR_desk/ (1 файл.) |
| 74 | 12-06 04:58 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KR_blotter (Kontext) | 1 | 0.040 | 4.265 | ok → KR_blotter/ (1 файл.) |
| 75 | 12-06 04:58 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KR_cup (Kontext) | 1 | 0.040 | 4.305 | ok → KR_cup/ (1 файл.) |
| 76 | 12-06 04:58 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KR_safe (Kontext) | 1 | 0.040 | 4.345 | ok → KR_safe/ (1 файл.) |
| 77 | 12-06 04:59 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: KR_alcove (Kontext) | 1 | 0.040 | 4.385 | ok → KR_alcove/ (1 файл.) |
| 78 | 12-06 05:00 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: бювар — низ совы (Kontext правка) | 1 | 0.040 | 4.425 | ok → KR2_blotter/ (1 файл.) |
| 79 | 12-06 05:00 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: альков — два пустых крючка (Kontext правка) | 1 | 0.040 | 4.465 | ok → KR2_alcove/ (1 файл.) |
| 80 | 12-06 05:02 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: сова крупно — крылья из трёх пластин, квадратная головка завода | 1 | 0.040 | 4.505 | ok → KR3_mid/ (1 файл.) |
| 81 | 12-06 05:02 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: сова крупно — крылья пластинами (вторая попытка, кадр по сове) | 1 | 0.040 | 4.545 | ok → KR4_mid/ (1 файл.) |
| 82 | 12-06 05:03 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: стол — сова как на крупном плане (пластины, головка завода) | 1 | 0.040 | 4.585 | ok → KR4_deskowl/ (1 файл.) |
| 83 | 12-06 05:04 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: стол — белая грудка совы | 1 | 0.040 | 4.625 | ok → KR5_deskowl/ (1 файл.) |
| 84 | 12-06 05:04 | `fal-ai/flux-pro/kontext` | STUDY-1 v2: промокашка — низ совы (лапы, донце) | 1 | 0.040 | 4.665 | ok → KR5_blot/ (1 файл.) |
| 85 | 12-06 05:34 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: стол цельный, ковёр без прямоугольника, одно растение | 1 | 0.040 | 4.705 | ok → K_e1/ (1 файл.) |
| 86 | 12-06 05:34 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: папоротник на подставке, ковёр ровный | 1 | 0.040 | 4.745 | ok → K_e1b/ (1 файл.) |
| 87 | 12-06 05:36 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: левый ковёр с узором и бахромой, левый край стола | 1 | 0.040 | 4.785 | ok → K_e2/ (1 файл.) |
| 88 | 12-06 05:37 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: сова в панораме — грудка, пластины крыльев, головка завода | 1 | 0.040 | 4.825 | ok → K_owl/ (1 файл.) |
| 89 | 12-06 05:37 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: сова в панораме — по три пластины на крыле | 1 | 0.040 | 4.865 | ok → K_owl2/ (1 файл.) |
| 90 | 12-06 05:38 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: кресло кожаное коричневое, столик чистый, без призраков | 1 | 0.040 | 4.905 | ok → K_e3/ (1 файл.) |
| 91 | 12-06 05:39 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: пол алькова деревянный в тени | 1 | 0.040 | 4.945 | ok → K_e4/ (1 файл.) |
| 92 | 12-06 05:39 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: ковёр у террасы с узором и бахромой, подсвечники на комоде | 1 | 0.040 | 4.985 | ok → K_e5/ (1 файл.) |
| 93 | 12-06 05:40 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: край красного ковра прямой, без ступеньки | 1 | 0.040 | 5.025 | ok → K_e6/ (1 файл.) |
| 94 | 12-06 05:41 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: ковёр у кресла — убрать швы | 1 | 0.040 | 5.065 | ok → K_e6b/ (1 файл.) |
| 95 | 12-06 05:43 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: край ковра у кресла — прямой, пол под креслом | 1 | 0.040 | 5.105 | ok → K_e7/ (1 файл.) |
| 96 | 12-06 05:43 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: потолок в зените без пятна | 1 | 0.040 | 5.145 | ok → K_z/ (1 файл.) |
| 97 | 12-06 05:45 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: шторы у окна цельные | 1 | 0.040 | 5.185 | ok → K_w/ (1 файл.) |
| 98 | 12-06 06:01 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: кровать в алькове по каркасу | 1 | 0.040 | 5.225 | ok → K_bed/ (1 файл.) |
| 99 | 12-06 06:02 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: альков — свести кровать и стены | 1 | 0.040 | 5.265 | ok → K_bed2/ (1 файл.) |
| 100 | 12-06 06:03 | `fal-ai/flux-pro/kontext` | STUDY-1 v3: альков — панели одной высоты | 1 | 0.040 | 5.305 | ok → K_bed3/ (1 файл.) |
| 101 | 12-06 14:38 | `fal-ai/flux-general/inpainting` | STUDY-2: дорисовка недостающего (точка в арке алькова), сид 2801 | 1 | 0.157 | 5.462 | ok → S2/ (1 файл.) |
| 102 | 12-06 14:39 | `fal-ai/flux-general/inpainting` | STUDY-2: одним кадром по каркасу, основа — перенос кабинета, сила 0.62 | 1 | 0.157 | 5.619 | ok → S3/ (1 файл.) |
| 103 | 12-06 14:40 | `fal-ai/flux-pro/kontext` | STUDY-2: вид на стол из арки алькова (починка переноса) | 1 | 0.040 | 5.659 | ok → K_270/ (1 файл.) |
| 104 | 12-06 14:42 | `fal-ai/flux-pro/kontext/multi` | VP-STUDY-2 вид yaw10 | 1 | 0.040 | 5.699 | ok → K_0/ (1 файл.) |
| 105 | 12-06 14:42 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw150 | 1 | 0.040 | 5.739 | ok → K_150/ (1 файл.) |
| 106 | 12-06 14:42 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw320 | 1 | 0.040 | 5.779 | ok → K_320/ (1 файл.) |
| 107 | 12-06 14:42 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw200 | 1 | 0.040 | 5.819 | ok → K_200/ (1 файл.) |
| 108 | 12-06 14:42 | `fal-ai/flux-pro/kontext/multi` | VP-STUDY-2 вид yaw80 | 1 | 0.040 | 5.859 | ok → K_80/ (1 файл.) |
| 109 | 12-06 14:42 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw80 (без образца) | 1 | 0.040 | 5.899 | ok → K_80b/ (1 файл.) |
| 110 | 12-06 14:42 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw10 (без образца) | 1 | 0.040 | 5.939 | ok → K_0b/ (1 файл.) |
| 111 | 12-06 14:42 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw150 (без образца) | 1 | 0.040 | 5.979 | ok → K_150b/ (1 файл.) |
| 112 | 12-06 14:44 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 правка части вида yaw 90.0 pitch 0.0 (r11) | 1 | 0.079 | 6.058 | ok → c6.png.d/ (1 файл.) |
| 113 | 12-06 14:45 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw85 по каркасу | 1 | 0.040 | 6.098 | ok → K_80c/ (1 файл.) |
| 114 | 12-06 14:46 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 85 pitch -8 (глубина) | 1 | 0.079 | 6.177 | ok → c6.png.d/ (1 файл.) |
| 115 | 12-06 14:46 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 вид yaw85 материалы | 1 | 0.040 | 6.217 | ok → K_85d/ (1 файл.) |
| 116 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 пол yaw240 | 1 | 0.040 | 6.257 | ok → Ku_240_-60/ (1 файл.) |
| 117 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 потолок yaw180 | 1 | 0.040 | 6.297 | ok → Ku_180_55/ (1 файл.) |
| 118 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 потолок yaw90 | 1 | 0.040 | 6.337 | ok → Ku_90_55/ (1 файл.) |
| 119 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 потолок yaw270 | 1 | 0.040 | 6.377 | ok → Ku_270_55/ (1 файл.) |
| 120 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 потолок yaw0 | 1 | 0.040 | 6.417 | ok → Ku_0_55/ (1 файл.) |
| 121 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 портьера yaw25 | 1 | 0.040 | 6.457 | ok → Ku_25_0/ (1 файл.) |
| 122 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 пол yaw0 | 1 | 0.040 | 6.497 | ok → Ku_0_-60/ (1 файл.) |
| 123 | 12-06 14:47 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 пол yaw120 | 1 | 0.040 | 6.537 | ok → Ku_120_-60/ (1 файл.) |
| 124 | 12-06 14:49 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 пол yaw240 (ковёр) | 1 | 0.040 | 6.577 | ok → Kw240/ (1 файл.) |
| 125 | 12-06 14:49 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 пол yaw120 (ковёр) | 1 | 0.040 | 6.617 | ok → Kw120/ (1 файл.) |
| 126 | 12-06 14:49 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 зенит | 1 | 0.040 | 6.657 | ok → Kwz/ (1 файл.) |
| 127 | 12-06 14:50 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 надир (ковёр) | 1 | 0.040 | 6.697 | ok → Kcd/ (1 файл.) |
| 128 | 12-06 14:51 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 убрать штору над шкафом | 1 | 0.040 | 6.737 | ok → Kr200/ (1 файл.) |
| 129 | 12-06 14:53 | `fal-ai/flux-pro/kontext` | VP-STUDY-2 стена у окна | 1 | 0.040 | 6.777 | ok → Kj315/ (1 файл.) |
| 130 | 12-06 16:39 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch -5 (глубина) | 1 | 0.079 | 6.856 | ok → cur.png.d/ (1 файл.) |
| 131 | 12-06 16:42 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch -5 (глубина) | 1 | 0.079 | 6.935 | ok → st_0.d/ (1 файл.) |
| 132 | 12-06 16:42 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 0 | 1 | 0.040 | 6.975 | ok → K_0/ (1 файл.) |
| 133 | 12-06 16:43 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 315 pitch -5 (глубина) | 1 | 0.079 | 7.054 | ok → st_315.d/ (1 файл.) |
| 134 | 12-06 16:43 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 315 | 1 | 0.040 | 7.094 | ok → K_315/ (1 файл.) |
| 135 | 12-06 16:43 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 45 pitch -5 (глубина) | 1 | 0.079 | 7.173 | ok → st_45.d/ (1 файл.) |
| 136 | 12-06 16:44 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 45 | 1 | 0.040 | 7.213 | ok → K_45/ (1 файл.) |
| 137 | 12-06 16:44 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 90 pitch 0 (глубина) | 1 | 0.079 | 7.292 | ok → st_90.d/ (1 файл.) |
| 138 | 12-06 16:45 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 90 | 1 | 0.040 | 7.332 | ok → K_90/ (1 файл.) |
| 139 | 12-06 16:45 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 135 pitch -5 (глубина) | 1 | 0.079 | 7.411 | ok → st_135.d/ (1 файл.) |
| 140 | 12-06 16:45 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 135 | 1 | 0.040 | 7.451 | ok → K_135/ (1 файл.) |
| 141 | 12-06 16:46 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch -5 (глубина) | 1 | 0.079 | 7.530 | ok → st_180.d/ (1 файл.) |
| 142 | 12-06 16:46 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 180 | 1 | 0.040 | 7.570 | ok → K_180/ (1 файл.) |
| 143 | 12-06 16:47 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 225 pitch -5 (глубина) | 1 | 0.079 | 7.649 | ok → st_225.d/ (1 файл.) |
| 144 | 12-06 16:47 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 225 | 1 | 0.040 | 7.689 | ok → K_225/ (1 файл.) |
| 145 | 12-06 16:47 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 270 pitch -5 (глубина) | 1 | 0.079 | 7.768 | ok → st_270.d/ (1 файл.) |
| 146 | 12-06 16:48 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 270 | 1 | 0.040 | 7.808 | ok → K_270/ (1 файл.) |
| 147 | 12-06 16:48 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch 90 (глубина) | 1 | 0.079 | 7.887 | ok → st_up.d/ (1 файл.) |
| 148 | 12-06 16:49 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид up | 1 | 0.040 | 7.927 | ok → K_up/ (1 файл.) |
| 149 | 12-06 16:49 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch -90 (глубина) | 1 | 0.079 | 8.006 | ok → st_down.d/ (1 файл.) |
| 150 | 12-06 16:50 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид down | 1 | 0.040 | 8.046 | ok → K_down/ (1 файл.) |
| 151 | 12-06 16:53 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch -5 (глубина) | 1 | 0.079 | 8.125 | ok → st2_0.d/ (1 файл.) |
| 152 | 12-06 16:53 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 0 | 1 | 0.040 | 8.165 | ok → K2_0/ (1 файл.) |
| 153 | 12-06 16:53 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 90 pitch 0 (глубина) | 1 | 0.079 | 8.244 | ok → st2_90.d/ (1 файл.) |
| 154 | 12-06 16:54 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 90 | 1 | 0.040 | 8.284 | ok → K2_90/ (1 файл.) |
| 155 | 12-06 16:54 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch -5 (глубина) | 1 | 0.079 | 8.363 | ok → st2_180.d/ (1 файл.) |
| 156 | 12-06 16:54 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 180 | 1 | 0.040 | 8.403 | ok → K2_180/ (1 файл.) |
| 157 | 12-06 16:55 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 270 pitch -5 (глубина) | 1 | 0.079 | 8.482 | ok → st2_270.d/ (1 файл.) |
| 158 | 12-06 16:55 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 270 | 1 | 0.040 | 8.522 | ok → K2_270/ (1 файл.) |
| 159 | 12-06 16:56 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 45 pitch -5 (глубина) | 1 | 0.079 | 8.601 | ok → st2_45.d/ (1 файл.) |
| 160 | 12-06 16:56 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 45 | 1 | 0.040 | 8.641 | ok → K2_45/ (1 файл.) |
| 161 | 12-06 16:57 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 135 pitch -5 (глубина) | 1 | 0.079 | 8.720 | ok → st2_135.d/ (1 файл.) |
| 162 | 12-06 16:57 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 135 | 1 | 0.040 | 8.760 | ok → K2_135/ (1 файл.) |
| 163 | 12-06 16:57 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 225 pitch -5 (глубина) | 1 | 0.079 | 8.839 | ok → st2_225.d/ (1 файл.) |
| 164 | 12-06 16:58 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 225 | 1 | 0.040 | 8.879 | ok → K2_225/ (1 файл.) |
| 165 | 12-06 16:58 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 315 pitch -5 (глубина) | 1 | 0.079 | 8.958 | ok → st2_315.d/ (1 файл.) |
| 166 | 12-06 16:58 | `fal-ai/flux-pro/kontext` | VP-CORR-1 материалы вид 315 | 1 | 0.040 | 8.998 | ok → K2_315/ (1 файл.) |
| 167 | 12-06 16:59 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch 90 (глубина) | 1 | 0.079 | 9.077 | ok → st2_up.d/ (1 файл.) |
| 168 | 12-06 16:59 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch -90 (глубина) | 1 | 0.079 | 9.156 | ok → st2_down.d/ (1 файл.) |
| 169 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол 90 | 1 | 0.040 | 9.196 | ok → KD_90/ (1 файл.) |
| 170 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 потолок 0 | 1 | 0.040 | 9.236 | ok → KU_0/ (1 файл.) |
| 171 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол 0 | 1 | 0.040 | 9.276 | ok → KD_0/ (1 файл.) |
| 172 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 потолок 180 | 1 | 0.040 | 9.316 | ok → KU_180/ (1 файл.) |
| 173 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 потолок 90 | 1 | 0.040 | 9.356 | ok → KU_90/ (1 файл.) |
| 174 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол 270 | 1 | 0.040 | 9.396 | ok → KD_270/ (1 файл.) |
| 175 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол 180 | 1 | 0.040 | 9.436 | ok → KD_180/ (1 файл.) |
| 176 | 12-06 17:02 | `fal-ai/flux-pro/kontext` | VP-CORR-1 потолок 270 | 1 | 0.040 | 9.476 | ok → KU_270/ (1 файл.) |
| 177 | 12-06 17:03 | `fal-ai/flux-pro/kontext` | VP-CORR-1 низ стены 270 | 1 | 0.040 | 9.516 | ok → KS_270/ (1 файл.) |
| 178 | 12-06 17:03 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол на север | 1 | 0.040 | 9.556 | ok → KS_180/ (1 файл.) |
| 179 | 12-06 17:03 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол к кабинету | 1 | 0.040 | 9.596 | ok → KS_0/ (1 файл.) |
| 180 | 12-06 17:03 | `fal-ai/flux-pro/kontext` | VP-CORR-1 низ стены 90 | 1 | 0.040 | 9.636 | ok → KS_90/ (1 файл.) |
| 181 | 12-06 17:05 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 0 pitch -72 (глубина) | 1 | 0.079 | 9.715 | ok → fl_0.d/ (1 файл.) |
| 182 | 12-06 17:05 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch -72 (глубина) | 1 | 0.079 | 9.794 | ok → fl_1.d/ (1 файл.) |
| 183 | 12-06 17:05 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол резкость 0 | 1 | 0.040 | 9.834 | ok → KF_0/ (1 файл.) |
| 184 | 12-06 17:06 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол резкость 180 | 1 | 0.040 | 9.874 | ok → KF_180/ (1 файл.) |
| 185 | 12-06 17:06 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол резкость 270 | 1 | 0.040 | 9.914 | ok → KF_270/ (1 файл.) |
| 186 | 12-06 17:06 | `fal-ai/flux-pro/kontext` | VP-CORR-1 пол резкость 90 | 1 | 0.040 | 9.954 | ok → KF_90/ (1 файл.) |
| 187 | 12-06 17:10 | `fal-ai/flux/dev` | VP-CORR-1 текстура wains | 1 | 0.030 | 9.984 | ok → tx_wains/ (1 файл.) |
| 188 | 12-06 17:10 | `fal-ai/flux/dev` | VP-CORR-1 текстура floor | 1 | 0.030 | 10.014 | ok → tx_floor/ (1 файл.) |
| 189 | 12-06 17:20 | `fal-ai/flux-pro/kontext/multi` | VP-CORR-1 башня в окне | 1 | 0.040 | 10.054 | ok → KT1/ (1 файл.) |
| 190 | 12-06 17:20 | `fal-ai/flux-pro/kontext` | VP-CORR-1 башня в окне | 1 | 0.040 | 10.094 | ok → KT2/ (1 файл.) |
| 191 | 12-06 17:21 | `fal-ai/flux-pro/kontext` | VP-CORR-1 башня в окне (зеркально) | 1 | 0.040 | 10.134 | ok → KT3/ (1 файл.) |
| 192 | 12-06 17:23 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 225 pitch -5 (глубина) | 1 | 0.079 | 10.213 | ok → sd1.d/ (1 файл.) |
| 193 | 12-06 17:24 | `fal-ai/flux-pro/kontext` | VP-CORR-1 дверь секретаря | 1 | 0.040 | 10.253 | ok → KD1/ (1 файл.) |
| 194 | 12-06 17:24 | `fal-ai/flux/dev` | VP-CORR-1 текстура дверь секретаря | 1 | 0.030 | 10.283 | ok → tx_door/ (1 файл.) |
| 195 | 12-06 17:28 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch -5 (глубина) | 1 | 0.079 | 10.362 | ok → fe1.d/ (1 файл.) |
| 196 | 12-06 17:29 | `fal-ai/flux-pro/kontext` | VP-CORR-1 конец коридора | 1 | 0.040 | 10.402 | ok → KFE1/ (1 файл.) |
| 197 | 12-06 17:29 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch 0 (глубина) | 1 | 0.079 | 10.481 | ok → fe2.d/ (1 файл.) |
| 198 | 12-06 17:30 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch 0 (глубина) | 1 | 0.079 | 10.560 | ok → fe3.d/ (1 файл.) |
| 199 | 12-06 17:31 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch 0 (глубина) | 1 | 0.079 | 10.639 | ok → fe4.d/ (1 файл.) |
| 200 | 12-06 17:39 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 80 pitch -22 (глубина) | 1 | 0.079 | 10.718 | ok → sill1.d/ (1 файл.) |
| 201 | 12-06 17:59 | `fal-ai/flux/dev` | VP-CORR-1 текстура pnt1 | 1 | 0.030 | 10.748 | ok → tx_pnt1/ (1 файл.) |
| 202 | 12-06 17:59 | `fal-ai/flux/dev` | VP-CORR-1 текстура pnt3 | 1 | 0.030 | 10.778 | ok → tx_pnt3/ (1 файл.) |
| 203 | 12-06 17:59 | `fal-ai/flux/dev` | VP-CORR-1 текстура pnt2 | 1 | 0.030 | 10.808 | ok → tx_pnt2/ (1 файл.) |
| 204 | 12-06 17:59 | `fal-ai/flux/dev` | VP-CORR-1 текстура runner | 1 | 0.030 | 10.838 | ok → tx_runner/ (1 файл.) |
| 205 | 12-06 17:59 | `fal-ai/flux/dev` | VP-CORR-1 текстура paper | 1 | 0.030 | 10.868 | ok → tx_paper/ (1 файл.) |
| 206 | 12-06 18:07 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 272 pitch -30 (глубина) | 1 | 0.079 | 10.947 | ok → cons1.d/ (1 файл.) |
| 207 | 12-06 18:09 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 272 pitch -30 (глубина) | 1 | 0.079 | 11.026 | ok → cons2.d/ (1 файл.) |
| 208 | 12-06 18:10 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 180 pitch -5 (глубина) | 1 | 0.079 | 11.105 | ok → h180.d/ (1 файл.) |
| 209 | 12-06 18:42 | `fal-ai/flux/dev` | VP-LIV-1 текстура leather | 1 | 0.030 | 11.135 | ok → tx_leather/ (1 файл.) |
| 210 | 12-06 18:42 | `fal-ai/flux/dev` | VP-LIV-1 текстура brick | 1 | 0.030 | 11.165 | ok → tx_brick/ (1 файл.) |
| 211 | 12-06 18:42 | `fal-ai/flux/dev` | VP-LIV-1 текстура stone | 1 | 0.030 | 11.195 | ok → tx_stone/ (1 файл.) |
| 212 | 12-06 18:42 | `fal-ai/flux/dev` | VP-LIV-1 текстура rug | 1 | 0.030 | 11.225 | ok → tx_rug/ (1 файл.) |
| 213 | 12-06 18:56 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 135 pitch -26 (глубина) | 1 | 0.079 | 11.304 | ok → v_ch2.d/ (1 файл.) |
| 214 | 12-06 18:56 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 47 pitch -30 (глубина) | 1 | 0.079 | 11.383 | ok → v_ch1.d/ (1 файл.) |
| 215 | 12-06 18:56 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 221 pitch -16 (глубина) | 1 | 0.079 | 11.462 | ok → v_sofa.d/ (1 файл.) |
| 216 | 12-06 18:57 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 135 pitch -26 (глубина) | 1 | 0.079 | 11.541 | ok → v_ch2b.d/ (1 файл.) |
| 217 | 12-06 18:57 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 47 pitch -30 (глубина) | 1 | 0.079 | 11.620 | ok → v_ch1b.d/ (1 файл.) |
| 218 | 12-06 19:26 | `fal-ai/flux/dev` | VP-LIV-1 текстура вид оранжереи | 1 | 0.030 | 11.650 | ok → tx_orangery/ (1 файл.) |
| 219 | 12-06 19:31 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 0 pitch 90 (глубина) | 1 | 0.079 | 11.729 | ok → v_ceil1.d/ (1 файл.) |
| 220 | 12-06 19:32 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -12 (глубина) | 1 | 0.079 | 11.808 | ok → v_fire2.d/ (1 файл.) |
| 221 | 12-06 19:32 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -12 (глубина) | 1 | 0.079 | 11.887 | ok → v_fire1.d/ (1 файл.) |
| 222 | 12-06 19:32 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 221 pitch -16 (глубина) | 1 | 0.079 | 11.966 | ok → v_sofac.d/ (1 файл.) |
| 223 | 12-06 19:32 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 47 pitch -30 (глубина) | 1 | 0.079 | 12.045 | ok → v_ch1c.d/ (1 файл.) |
| 224 | 12-06 19:32 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 135 pitch -26 (глубина) | 1 | 0.079 | 12.124 | ok → v_ch2c.d/ (1 файл.) |
| 225 | 12-06 19:33 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 0 pitch 90 (глубина) | 1 | 0.079 | 12.203 | ok → v_ceil2.d/ (1 файл.) |
| 226 | 12-06 19:33 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 0 pitch 90 (глубина) | 1 | 0.079 | 12.282 | ok → v_ceil3.d/ (1 файл.) |
| 227 | 12-06 19:33 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -12 (глубина) | 1 | 0.079 | 12.361 | ok → v_fire4.d/ (1 файл.) |
| 228 | 12-06 19:33 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -12 (глубина) | 1 | 0.079 | 12.440 | ok → v_fire3.d/ (1 файл.) |
| 229 | 12-06 19:37 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 0 pitch 90 (глубина) | 1 | 0.079 | 12.519 | ok → v_cu.d/ (1 файл.) |
| 230 | 12-06 19:37 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 90 pitch 42 (глубина) | 1 | 0.079 | 12.598 | ok → v_cw.d/ (1 файл.) |
| 231 | 12-06 19:38 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 270 pitch 55 (глубина) | 1 | 0.079 | 12.677 | ok → v_ce.d/ (1 файл.) |
| 232 | 12-06 19:38 | `fal-ai/flux/dev` | VP-LIV-1 текстура rose | 1 | 0.030 | 12.707 | ok → tx_rose/ (1 файл.) |
| 233 | 12-06 19:38 | `fal-ai/flux/dev` | VP-LIV-1 текстура frieze | 1 | 0.030 | 12.737 | ok → tx_frieze/ (1 файл.) |
| 234 | 12-06 20:09 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 319 pitch -21 (глубина) | 1 | 0.079 | 12.816 | ok → v_fb1.d/ (1 файл.) |
| 235 | 12-09 10:12 | `fal-ai/flux/dev` | VP-LIV-1 текстура portrait | 1 | 0.030 | 12.846 | ok → tx_portrait/ (1 файл.) |
| 236 | 12-09 10:12 | `fal-ai/flux/dev` | VP-LIV-1 текстура still | 1 | 0.030 | 12.876 | ok → tx_still/ (1 файл.) |
| 237 | 12-09 10:20 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 135 pitch -26 (глубина) | 1 | 0.079 | 12.955 | ok → w_ch2.d/ (1 файл.) |
| 238 | 12-09 10:20 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 167 pitch -18 (глубина) | 1 | 0.079 | 13.034 | ok → w_plant.d/ (1 файл.) |
| 239 | 12-09 10:20 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 55 pitch 2 (глубина) | 1 | 0.079 | 13.113 | ok → w_book.d/ (1 файл.) |
| 240 | 12-09 10:20 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 35 pitch -32 (глубина) | 1 | 0.079 | 13.192 | ok → w_ch1.d/ (1 файл.) |
| 241 | 12-09 10:21 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 232 pitch -24 (глубина) | 1 | 0.079 | 13.271 | ok → w_sofa.d/ (1 файл.) |
| 242 | 12-09 10:21 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -8 (глубина) | 1 | 0.079 | 13.350 | ok → w_fire.d/ (1 файл.) |
| 243 | 12-09 10:22 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 167 pitch -18 (глубина) | 1 | 0.079 | 13.429 | ok → w_plantb.d/ (1 файл.) |
| 244 | 12-09 10:22 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 232 pitch -24 (глубина) | 1 | 0.079 | 13.508 | ok → w_sofab.d/ (1 файл.) |
| 245 | 12-09 10:22 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -8 (глубина) | 1 | 0.079 | 13.587 | ok → w_fireb.d/ (1 файл.) |
| 246 | 12-09 10:22 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 318 pitch -8 (глубина) | 1 | 0.079 | 13.666 | ok → w_firec.d/ (1 файл.) |
| 247 | 12-09 10:22 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 135 pitch -26 (глубина) | 1 | 0.079 | 13.745 | ok → w_ch2b.d/ (1 файл.) |
| 248 | 12-09 10:43 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 322 pitch 12 (глубина) | 1 | 0.079 | 13.824 | ok → w_mtop102.d/ (1 файл.) |
| 249 | 12-09 10:44 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 322 pitch 12 (глубина) | 1 | 0.079 | 13.903 | ok → w_mtop101.d/ (1 файл.) |
| 250 | 12-09 10:55 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 167 pitch -18 (глубина) | 1 | 0.079 | 13.982 | ошибка: HTTP Error 403: Forbidden |
| 251 | 12-09 10:55 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 167 pitch -18 (глубина) | 1 | 0.079 | 14.061 | ошибка: HTTP Error 403: Forbidden |
| 252 | 12-09 10:56 | `fal-ai/flux-general/inpainting` | VP-LIV-1 вид yaw 167 pitch -18 (глубина) | 1 | 0.079 | 14.140 | ошибка: HTTP Error 403: Forbidden |
| 253 | 12-09 12:14 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 156 pitch -32 (глубина) | 1 | 0.079 | 14.219 | ok → w_plant.d/ (1 файл.) |
| 254 | 12-09 12:14 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 295 pitch -40 (глубина) | 1 | 0.079 | 14.298 | ok → w_cons.d/ (1 файл.) |
| 255 | 12-09 12:15 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 295 pitch -40 (глубина) | 1 | 0.079 | 14.377 | ok → w_cons2.d/ (1 файл.) |
| 256 | 12-09 12:15 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 156 pitch -32 (глубина) | 1 | 0.079 | 14.456 | ok → w_plant2.d/ (1 файл.) |
| 257 | 12-09 12:16 | `fal-ai/flux-general/inpainting` | VP-CORR-1 вид yaw 156 pitch -32 (глубина) | 1 | 0.079 | 14.535 | ok → w_plant3.d/ (1 файл.) |
| 258 | 12-09 12:49 | `fal-ai/flux/dev` | VP-KIT-1 текстура plaster | 1 | 0.030 | 14.565 | ok → tx_plaster/ (1 файл.) |
| 259 | 12-09 12:49 | `fal-ai/flux/dev` | VP-KIT-1 текстура tiles | 1 | 0.030 | 14.595 | ok → tx_tiles/ (1 файл.) |
| 260 | 12-09 12:49 | `fal-ai/flux/dev` | VP-KIT-1 текстура flag | 1 | 0.030 | 14.625 | ok → tx_flag/ (1 файл.) |
| 261 | 12-09 12:58 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 81 pitch -15 (глубина) | 1 | 0.079 | 14.704 | ok → w_north.d/ (1 файл.) |
| 262 | 12-09 12:58 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 166 pitch -26 (глубина) | 1 | 0.079 | 14.783 | ok → w_corner.d/ (1 файл.) |
| 263 | 12-09 12:58 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 332 pitch -14 (глубина) | 1 | 0.079 | 14.862 | ok → w_table.d/ (1 файл.) |
| 264 | 12-09 12:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 326 pitch 0 (глубина) | 1 | 0.079 | 14.941 | ok → w_far.d/ (1 файл.) |
| 265 | 12-09 12:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 274 pitch -10 (глубина) | 1 | 0.079 | 15.020 | ok → w_range.d/ (1 файл.) |
| 266 | 12-09 12:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 326 pitch 0 (глубина) | 1 | 0.079 | 15.099 | ok → w_far2.d/ (1 файл.) |
| 267 | 12-09 12:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 81 pitch -15 (глубина) | 1 | 0.079 | 15.178 | ok → w_north2.d/ (1 файл.) |
| 268 | 12-09 12:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 274 pitch -10 (глубина) | 1 | 0.079 | 15.257 | ok → w_range2.d/ (1 файл.) |
| 269 | 12-09 12:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 166 pitch -26 (глубина) | 1 | 0.079 | 15.336 | ok → w_corner2.d/ (1 файл.) |
| 270 | 12-09 13:01 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 318 pitch 7 (глубина) | 1 | 0.079 | 15.415 | ok → w_herbs.d/ (1 файл.) |
| 271 | 12-09 13:01 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 81 pitch -15 (глубина) | 1 | 0.079 | 15.494 | ok → w_north3.d/ (1 файл.) |
| 272 | 12-09 13:05 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 268 pitch 14 (глубина) | 1 | 0.079 | 15.573 | ok → w_hood.d/ (1 файл.) |
| 273 | 12-09 13:05 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 78 pitch -32 (глубина) | 1 | 0.079 | 15.652 | ok → w_top.d/ (1 файл.) |
| 274 | 12-09 13:46 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 332 pitch -22 (глубина) | 1 | 0.079 | 15.731 | ok → w_table2.d/ (1 файл.) |
| 275 | 12-09 13:46 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 339 pitch -2 (глубина) | 1 | 0.079 | 15.810 | ok → w_dresser2.d/ (1 файл.) |
| 276 | 12-09 13:46 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 316 pitch 9 (глубина) | 1 | 0.079 | 15.889 | ok → w_herbs2.d/ (1 файл.) |
| 277 | 12-09 13:46 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 315 pitch -3 (глубина) | 1 | 0.079 | 15.968 | ok → w_sink2.d/ (1 файл.) |
| 278 | 12-09 13:47 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 248 pitch -40 (глубина) | 1 | 0.079 | 16.047 | ok → w_coal.d/ (1 файл.) |
| 279 | 12-09 13:48 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 332 pitch -22 (глубина) | 1 | 0.079 | 16.126 | ok → w_table3_511.d/ (1 файл.) |
| 280 | 12-09 13:48 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 332 pitch -22 (глубина) | 1 | 0.079 | 16.205 | ok → w_table3_512.d/ (1 файл.) |
| 281 | 12-09 13:49 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 248 pitch -40 (глубина) | 1 | 0.079 | 16.284 | ok → w_coal2.d/ (1 файл.) |
| 282 | 12-09 13:50 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 336 pitch -20 (глубина) | 1 | 0.079 | 16.363 | ok → w_table4.d/ (1 файл.) |
| 283 | 12-09 13:51 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 332 pitch -22 (глубина) | 1 | 0.079 | 16.442 | ошибка: HTTP Error 422: Unprocessable Entity |
| 284 | 12-09 13:51 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 332 pitch -22 (глубина) | 1 | 0.079 | 16.521 | ok → w_table5_531.d/ (1 файл.) |
| 285 | 12-09 13:52 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 331 pitch -20 (глубина) | 1 | 0.079 | 16.600 | ok → w_table6_542.d/ (1 файл.) |
| 286 | 12-09 13:52 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 331 pitch -20 (глубина) | 1 | 0.079 | 16.679 | ok → w_table6_541.d/ (1 файл.) |
| 287 | 12-09 13:58 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 342 pitch -13 (глубина) | 1 | 0.079 | 16.758 | ok → w_table8_551.d/ (1 файл.) |
| 288 | 12-09 13:59 | `fal-ai/flux-general/inpainting` | VP-KIT-1 вид yaw 342 pitch -13 (глубина) | 1 | 0.079 | 16.837 | ok → w_table8_552.d/ (1 файл.) |
| 289 | 12-10 12:00 | `fal-ai/flux/dev` | VP-DIN-1 текстура land | 1 | 0.030 | 16.867 | ok → tx_land/ (1 файл.) |
| 290 | 12-10 12:00 | `fal-ai/flux/dev` | VP-DIN-1 текстура game | 1 | 0.030 | 16.897 | ok → tx_game/ (1 файл.) |
| 291 | 12-10 12:00 | `fal-ai/flux/dev` | VP-DIN-1 текстура lady | 1 | 0.030 | 16.927 | ok → tx_lady/ (1 файл.) |
| 292 | 12-10 12:07 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 119 pitch -15 (глубина) | 1 | 0.079 | 17.006 | ok → w_stand.d/ (1 файл.) |
| 293 | 12-10 12:07 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 358 pitch 12 (глубина) | 1 | 0.079 | 17.085 | ok → w_lamp.d/ (1 файл.) |
| 294 | 12-10 12:07 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 17 pitch -23 (глубина) | 1 | 0.079 | 17.164 | ok → w_chairs_n.d/ (1 файл.) |
| 295 | 12-10 12:07 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 357 pitch -17 (глубина) | 1 | 0.079 | 17.243 | ok → w_table.d/ (1 файл.) |
| 296 | 12-10 12:08 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 359 pitch 0 (глубина) | 1 | 0.079 | 17.322 | ok → w_curt.d/ (1 файл.) |
| 297 | 12-10 12:08 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 13 pitch -3 (глубина) | 1 | 0.079 | 17.401 | ok → w_china.d/ (1 файл.) |
| 298 | 12-10 12:08 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 338 pitch -22 (глубина) | 1 | 0.079 | 17.480 | ok → w_chairs_s.d/ (1 файл.) |
| 299 | 12-10 12:08 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 17 pitch -23 (глубина) | 1 | 0.079 | 17.559 | ok → w_chairs_n2.d/ (1 файл.) |
| 300 | 12-10 12:08 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 338 pitch -22 (глубина) | 1 | 0.079 | 17.638 | ok → w_chairs_s2.d/ (1 файл.) |
| 301 | 12-10 12:10 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 119 pitch -15 (глубина) | 1 | 0.079 | 17.717 | ok → w_stand2.d/ (1 файл.) |
| 302 | 12-10 12:10 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 358 pitch -11 (глубина) | 1 | 0.079 | 17.796 | ok → w_center.d/ (1 файл.) |
| 303 | 12-10 12:10 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 359 pitch -4 (глубина) | 1 | 0.079 | 17.875 | ok → w_cand.d/ (1 файл.) |
| 304 | 12-10 12:10 | `fal-ai/flux-general/inpainting` | VP-DIN-1 вид yaw 119 pitch -15 (глубина) | 1 | 0.079 | 17.954 | ok → w_stand3.d/ (1 файл.) |
| 305 | 12-10 12:31 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 259 pitch -22 (глубина) | 1 | 0.079 | 18.033 | ok → t_desk11.d/ (1 файл.) |
| 306 | 12-10 12:32 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 259 pitch -22 (глубина) | 1 | 0.079 | 18.112 | ok → t_desk21.d/ (1 файл.) |
| 307 | 12-10 12:33 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 259 pitch -22 (глубина) | 1 | 0.079 | 18.191 | ok → t_ref1.d/ (1 файл.) |
| 308 | 12-10 12:34 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 300 pitch -15 (глубина) | 1 | 0.079 | 18.270 | ok → t_win1.d/ (1 файл.) |
| 309 | 12-10 12:35 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 300 pitch -15 (глубина) | 1 | 0.079 | 18.349 | ok → t_win2.d/ (1 файл.) |
| 310 | 12-10 12:36 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 300 pitch -15 (глубина) | 1 | 0.079 | 18.428 | ok → t_slab1.d/ (1 файл.) |
| 311 | 12-10 12:37 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 330 pitch -12 (глубина) | 1 | 0.079 | 18.507 | ok → t_plant1.d/ (1 файл.) |
| 312 | 12-10 12:37 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 330 pitch -12 (глубина) | 1 | 0.079 | 18.586 | ok → t_plant2.d/ (1 файл.) |
| 313 | 12-10 12:38 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 330 pitch -12 (глубина) | 1 | 0.079 | 18.665 | ok → t_plant3.d/ (1 файл.) |
| 314 | 12-10 12:38 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 330 pitch -12 (глубина) | 1 | 0.079 | 18.744 | ok → t_plant4.d/ (1 файл.) |
| 315 | 12-10 12:40 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 345 pitch -50 (глубина) | 1 | 0.079 | 18.823 | ok → t_floor1.d/ (1 файл.) |
| 316 | 12-10 12:54 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 97 pitch -8 (глубина) | 1 | 0.079 | 18.902 | ok → t_arch1.d/ (1 файл.) |
| 317 | 12-10 12:58 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 48 pitch 2 (глубина) | 1 | 0.079 | 18.981 | ok → w_stairs.d/ (1 файл.) |
| 318 | 12-10 12:59 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 0 pitch -2 (глубина) | 1 | 0.079 | 19.060 | ok → w_clock.d/ (1 файл.) |
| 319 | 12-10 12:59 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 245 pitch -6 (глубина) | 1 | 0.079 | 19.139 | ok → w_coat.d/ (1 файл.) |
| 320 | 12-10 12:59 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 223 pitch 2 (глубина) | 1 | 0.079 | 19.218 | ok → w_mirror.d/ (1 файл.) |
| 321 | 12-10 13:00 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 33 pitch -25 (глубина) | 1 | 0.079 | 19.297 | ok → w_suit.d/ (1 файл.) |
| 322 | 12-10 13:00 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 11 pitch -1 (глубина) | 1 | 0.079 | 19.376 | ok → w_phone.d/ (1 файл.) |
| 323 | 12-10 13:00 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 180 pitch 4 (глубина) | 1 | 0.079 | 19.455 | ok → w_fdoor.d/ (1 файл.) |
| 324 | 12-10 13:01 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 337 pitch 0 (глубина) | 1 | 0.079 | 19.534 | ok → w_ldoor.d/ (1 файл.) |
| 325 | 12-10 13:01 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 0 pitch 31 (глубина) | 1 | 0.079 | 19.613 | ok → w_chand.d/ (1 файл.) |
| 326 | 12-10 13:01 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 304 pitch 4 (глубина) | 1 | 0.079 | 19.692 | ok → w_paint.d/ (1 файл.) |
| 327 | 12-10 13:02 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 245 pitch -6 (глубина) | 1 | 0.079 | 19.771 | ok → w2_coat.d/ (1 файл.) |
| 328 | 12-10 13:02 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 223 pitch 2 (глубина) | 1 | 0.079 | 19.850 | ok → w2_mirror.d/ (1 файл.) |
| 329 | 12-10 13:03 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 11 pitch -1 (глубина) | 1 | 0.079 | 19.929 | ok → w2_phone.d/ (1 файл.) |
| 330 | 12-10 13:03 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 180 pitch 4 (глубина) | 1 | 0.079 | 20.008 | ok → w2_fdoor.d/ (1 файл.) |
| 331 | 12-10 13:11 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 124 pitch 8 (глубина) | 1 | 0.079 | 20.087 | ok → w_winE.d/ (1 файл.) |
| 332 | 12-10 13:11 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 236 pitch 8 (глубина) | 1 | 0.079 | 20.166 | ok → w_winW.d/ (1 файл.) |
| 333 | 12-10 13:24 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 340 pitch 0 (глубина) | 1 | 0.079 | 20.245 | ok → t_wall2.d/ (1 файл.) |
| 334 | 12-10 13:25 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 340 pitch 0 (глубина) | 1 | 0.079 | 20.324 | ok → t_wall3.d/ (1 файл.) |
| 335 | 12-10 13:37 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 245 pitch -6 (глубина) | 1 | 0.079 | 20.403 | ok → w3_coat.d/ (1 файл.) |
| 336 | 12-10 13:37 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 221 pitch -8 (глубина) | 1 | 0.079 | 20.482 | ok → t_safe.d/ (1 файл.) |
| 337 | 12-10 14:14 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 68 pitch -20 (глубина) | 1 | 0.079 | 20.561 | ok → t_throw.d/ (1 файл.) |
| 338 | 12-10 14:14 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 52 pitch 34 (глубина) | 1 | 0.079 | 20.640 | ok → t_ceil.d/ (1 файл.) |
| 339 | 12-10 14:16 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 68 pitch -20 (глубина) | 1 | 0.079 | 20.719 | ok → t_throw2.d/ (1 файл.) |
| 340 | 12-10 14:16 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 68 pitch -20 (глубина) | 1 | 0.079 | 20.798 | ok → t_throw3.d/ (1 файл.) |
| 341 | 12-10 14:17 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 68 pitch -20 (глубина) | 1 | 0.079 | 20.877 | ok → t_throw4.d/ (1 файл.) |
| 342 | 12-10 14:22 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 261 pitch -22 (глубина) | 1 | 0.079 | 20.956 | ok → t_lamp.d/ (1 файл.) |
| 343 | 12-10 14:23 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 276 pitch -24 (глубина) | 1 | 0.079 | 21.035 | ok → t_chair.d/ (1 файл.) |
| 344 | 12-10 14:27 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 276 pitch -24 (глубина) | 1 | 0.079 | 21.114 | ok → t_chair2.d/ (1 файл.) |
| 345 | 12-10 14:27 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 261 pitch -22 (глубина) | 1 | 0.079 | 21.193 | ok → t_lamp2.d/ (1 файл.) |
| 346 | 12-10 14:27 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 276 pitch -24 (глубина) | 1 | 0.079 | 21.272 | ok → t_chair3.d/ (1 файл.) |
| 347 | 12-10 14:29 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 276 pitch -24 (глубина) | 1 | 0.079 | 21.351 | ok → t_chair4.d/ (1 файл.) |
| 348 | 12-10 14:29 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 276 pitch -24 (глубина) | 1 | 0.079 | 21.430 | ok → t_chair5.d/ (1 файл.) |
| 349 | 12-10 14:30 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 270 pitch -22 (глубина) | 1 | 0.079 | 21.509 | ok → t_unify.d/ (1 файл.) |
| 350 | 12-10 14:34 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 268 pitch -48 (глубина) | 1 | 0.079 | 21.588 | ok → t_floorwin.d/ (1 файл.) |
| 351 | 12-10 14:35 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 245 pitch -9 (глубина) | 1 | 0.079 | 21.667 | ok → t_coat4.d/ (1 файл.) |
| 352 | 12-10 14:35 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 245 pitch -9 (глубина) | 1 | 0.079 | 21.746 | ok → t_coat5.d/ (1 файл.) |
| 353 | 12-10 14:36 | `fal-ai/flux-general/inpainting` | VP-HALL-1 вид yaw 245 pitch -9 (глубина) | 1 | 0.079 | 21.825 | ok → t_coat6.d/ (1 файл.) |
| 354 | 12-10 15:08 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 75 pitch -72 (глубина) | 1 | 0.079 | 21.904 | ok → t_thr.d/ (1 файл.) |
| 355 | 12-10 15:10 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 261 pitch -22 (глубина) | 1 | 0.079 | 21.983 | ok → t_lamp4.d/ (1 файл.) |
| 356 | 12-10 15:13 | `fal-ai/flux-general/inpainting` | VP-STUDY-2 вид yaw 262 pitch -52 (глубина) | 1 | 0.079 | 22.062 | ok → t_under.d/ (1 файл.) |
| 357 | 12-10 22:26 | `fal-ai/flux-pro/kontext` | Раунд 8: крупный план cu_hall_clock (Kontext по каркасу) | 1 | 0.040 | 22.102 | ok → cu_hall_clock_a/ (1 файл.) |
| 358 | 12-10 22:26 | `fal-ai/flux-pro/kontext` | Раунд 8: крупный план cu_liv_fireplace (Kontext по каркасу) | 1 | 0.040 | 22.142 | ok → cu_liv_fireplace_a/ (1 файл.) |
| 359 | 12-10 22:26 | `fal-ai/flux-pro/kontext` | Раунд 8: крупный план cu_din_buffet (Kontext по каркасу) | 1 | 0.040 | 22.182 | ok → cu_din_buffet_a/ (1 файл.) |
| 360 | 12-10 22:26 | `fal-ai/flux-pro/kontext` | Раунд 8: крупный план cu_din_cards (Kontext по каркасу) | 1 | 0.040 | 22.222 | ok → cu_din_cards_a/ (1 файл.) |
| 361 | 12-10 22:26 | `fal-ai/flux-pro/kontext` | Раунд 8: крупный план cu_liv_box (Kontext по каркасу) | 1 | 0.040 | 22.262 | ok → cu_liv_box_a/ (1 файл.) |
| 362 | 12-10 22:26 | `fal-ai/flux-pro/kontext` | Раунд 8: крупный план cu_kit_bellboard (Kontext по каркасу) | 1 | 0.040 | 22.302 | ok → cu_kit_bellboard_a/ (1 файл.) |
| 363 | 12-10 22:29 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock (по каркасу, контуры) | 1 | 0.086 | 22.388 | ok → cu_hall_clock_g1/ (1 файл.) |
| 364 | 12-10 22:29 | `fal-ai/flux-general/inpainting` | VP-STUDY-1 вид yaw 295 pitch -3 (глубина) | 1 | 0.079 | 22.467 | ok → door1.d/ (1 файл.) |
| 365 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_box (по каркасу, контуры) | 1 | 0.086 | 22.553 | ok → cu_liv_box_g1/ (1 файл.) |
| 366 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_din_cards (по каркасу, контуры) | 1 | 0.086 | 22.639 | ok → cu_din_cards_g1/ (1 файл.) |
| 367 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_fireplace (по каркасу, контуры) | 1 | 0.086 | 22.725 | ok → cu_liv_fireplace_g1/ (1 файл.) |
| 368 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_box (по каркасу, контуры) | 1 | 0.086 | 22.811 | ok → cu_liv_box_g2/ (1 файл.) |
| 369 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_din_cards (по каркасу, контуры) | 1 | 0.086 | 22.897 | ok → cu_din_cards_g2/ (1 файл.) |
| 370 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock (по каркасу, контуры) | 1 | 0.086 | 22.983 | ok → cu_hall_clock_g2/ (1 файл.) |
| 371 | 12-10 22:30 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_fireplace (по каркасу, контуры) | 1 | 0.086 | 23.069 | ok → cu_liv_fireplace_g2/ (1 файл.) |
| 372 | 12-10 22:34 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_fireplace (по каркасу, контуры) | 1 | 0.086 | 23.155 | ok → cu_liv_fireplace_g3/ (1 файл.) |
| 373 | 12-10 22:34 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_phone (по каркасу, контуры) | 1 | 0.086 | 23.241 | ok → cu_hall_phone_g3/ (1 файл.) |
| 374 | 12-10 22:34 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_painting (по каркасу, контуры) | 1 | 0.086 | 23.327 | ok → cu_hall_painting_g3/ (1 файл.) |
| 375 | 12-10 22:34 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_din_reveal (по каркасу, контуры) | 1 | 0.086 | 23.413 | ok → cu_din_reveal_g3/ (1 файл.) |
| 376 | 12-10 22:34 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_din_buffet (по каркасу, контуры) | 1 | 0.086 | 23.499 | ok → cu_din_buffet_g3/ (1 файл.) |
| 377 | 12-10 22:34 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock (по каркасу, контуры) | 1 | 0.086 | 23.585 | ok → cu_hall_clock_g3/ (1 файл.) |
| 378 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_libdoor (по каркасу, контуры) | 1 | 0.086 | 23.671 | ok → cu_hall_libdoor_g3/ (1 файл.) |
| 379 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_box_open (по каркасу, контуры) | 1 | 0.086 | 23.757 | ok → cu_liv_box_open_g3/ (1 файл.) |
| 380 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_basket (по каркасу, контуры) | 1 | 0.086 | 23.843 | ok → cu_liv_basket_g3/ (1 файл.) |
| 381 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_bellcord (по каркасу, контуры) | 1 | 0.086 | 23.929 | ok → cu_liv_bellcord_g3/ (1 файл.) |
| 382 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_album (по каркасу, контуры) | 1 | 0.086 | 24.015 | ok → cu_liv_album_g3/ (1 файл.) |
| 383 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_frame (по каркасу, контуры) | 1 | 0.086 | 24.101 | ok → cu_liv_frame_g3/ (1 файл.) |
| 384 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_mirror (по каркасу, контуры) | 1 | 0.086 | 24.187 | ok → cu_liv_mirror_g3/ (1 файл.) |
| 385 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_bellboard (по каркасу, контуры) | 1 | 0.086 | 24.273 | ok → cu_kit_bellboard_g3/ (1 файл.) |
| 386 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_ledger (по каркасу, контуры) | 1 | 0.086 | 24.359 | ok → cu_kit_ledger_g3/ (1 файл.) |
| 387 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_din_lock (по каркасу, контуры) | 1 | 0.086 | 24.445 | ok → cu_din_lock_g3/ (1 файл.) |
| 388 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_notices (по каркасу, контуры) | 1 | 0.086 | 24.531 | ok → cu_kit_notices_g3/ (1 файл.) |
| 389 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_spices (по каркасу, контуры) | 1 | 0.086 | 24.617 | ok → cu_kit_spices_g3/ (1 файл.) |
| 390 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_teapot (по каркасу, контуры) | 1 | 0.086 | 24.703 | ok → cu_kit_teapot_g3/ (1 файл.) |
| 391 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_corr_felixdoor (по каркасу, контуры) | 1 | 0.086 | 24.789 | ok → cu_corr_felixdoor_g3/ (1 файл.) |
| 392 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_corr_studydoor (по каркасу, контуры) | 1 | 0.086 | 24.875 | ok → cu_corr_studydoor_g3/ (1 файл.) |
| 393 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Р8 VP-STUDY-2 вид yaw 262 pitch -15 (глубина) | 1 | 0.079 | 24.954 | ok → r8_ol1.d/ (1 файл.) |
| 394 | 12-10 22:35 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock_tray (по каркасу, контуры) | 1 | 0.086 | 25.040 | ok → cu_hall_clock_tray_g3/ (1 файл.) |
| 395 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_notices (по каркасу, контуры) | 1 | 0.086 | 25.126 | ok → cu_kit_notices_g4/ (1 файл.) |
| 396 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_spices (по каркасу, контуры) | 1 | 0.086 | 25.212 | ok → cu_kit_spices_g4/ (1 файл.) |
| 397 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_teapot (по каркасу, контуры) | 1 | 0.086 | 25.298 | ok → cu_kit_teapot_g4/ (1 файл.) |
| 398 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_basket (по каркасу, контуры) | 1 | 0.086 | 25.384 | ok → cu_liv_basket_g4/ (1 файл.) |
| 399 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_bellcord (по каркасу, контуры) | 1 | 0.086 | 25.470 | ok → cu_liv_bellcord_g4/ (1 файл.) |
| 400 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_mirror (по каркасу, контуры) | 1 | 0.086 | 25.556 | ok → cu_liv_mirror_g4/ (1 файл.) |
| 401 | 12-10 22:37 | `fal-ai/flux-pro/kontext` | Р8 STUDY-2: сова в профиль (Kontext по виду) | 1 | 0.040 | 25.596 | ok → kd_owl/ (1 файл.) |
| 402 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_corr_studydoor (по каркасу, контуры) | 1 | 0.086 | 25.682 | ok → cu_corr_studydoor_g4/ (1 файл.) |
| 403 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_phone (по каркасу, контуры) | 1 | 0.086 | 25.768 | ok → cu_hall_phone_g4/ (1 файл.) |
| 404 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock_tray (по каркасу, контуры) | 1 | 0.086 | 25.854 | ok → cu_hall_clock_tray_g4/ (1 файл.) |
| 405 | 12-10 22:37 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_frame (по каркасу, контуры) | 1 | 0.086 | 25.940 | ok → cu_liv_frame_g4/ (1 файл.) |
| 406 | 12-10 22:37 | `fal-ai/flux-pro/kontext` | Р8 STUDY-2: кожаное кресло (Kontext по виду) | 1 | 0.040 | 25.980 | ok → kd_chair/ (1 файл.) |
| 407 | 12-10 22:37 | `fal-ai/flux-pro/kontext` | Р8 STUDY-2: банкирская лампа (Kontext по виду) | 1 | 0.040 | 26.020 | ok → kd_lamp/ (1 файл.) |
| 408 | 12-10 22:39 | `fal-ai/flux-pro/kontext` | Р8 STUDY-2: сова, лампа, кресло одним кадром (Kontext по виду) | 1 | 0.040 | 26.060 | ok → kd_all_4112/ (1 файл.) |
| 409 | 12-10 22:39 | `fal-ai/flux-pro/kontext` | Р8 STUDY-2: сова, лампа, кресло одним кадром (Kontext по виду) | 1 | 0.040 | 26.100 | ok → kd_all_4111/ (1 файл.) |
| 410 | 12-10 22:46 | `fal-ai/flux-pro/kontext` | r8 A plant/window kontext | 1 | 0.040 | 26.140 | ok → kpl_502/ (1 файл.) |
| 411 | 12-10 22:46 | `fal-ai/flux-pro/kontext` | r8 A plant/window kontext | 1 | 0.040 | 26.180 | ok → kpl_501/ (1 файл.) |
| 412 | 12-10 22:47 | `fal-ai/flux-pro/kontext` | r8 A window kontext | 1 | 0.040 | 26.220 | ok → kwin_512/ (1 файл.) |
| 413 | 12-10 22:47 | `fal-ai/flux-pro/kontext` | r8 A window kontext | 1 | 0.040 | 26.260 | ok → kwin_511/ (1 файл.) |
| 414 | 12-10 22:48 | `fal-ai/flux-pro/kontext` | r8 A alcove picture/hooks kontext | 1 | 0.040 | 26.300 | ok → kal_522/ (1 файл.) |
| 415 | 12-10 22:48 | `fal-ai/flux-pro/kontext` | r8 A alcove picture/hooks kontext | 1 | 0.040 | 26.340 | ok → kal_521/ (1 файл.) |
| 416 | 12-10 22:49 | `fal-ai/flux-pro/kontext` | r8 A alcove hooks kontext | 1 | 0.040 | 26.380 | ok → khk_531/ (1 файл.) |
| 417 | 12-10 22:49 | `fal-ai/flux-pro/kontext` | r8 A alcove hooks kontext | 1 | 0.040 | 26.420 | ok → khk_532/ (1 файл.) |
| 418 | 12-10 22:49 | `fal-ai/flux-pro/kontext` | r8 A rug kontext | 1 | 0.040 | 26.460 | ok → krug_542/ (1 файл.) |
| 419 | 12-10 22:49 | `fal-ai/flux-pro/kontext` | r8 A rug kontext | 1 | 0.040 | 26.500 | ok → krug_541/ (1 файл.) |
| 420 | 12-10 22:50 | `fal-ai/flux-pro/kontext` | r8 A E portiere kontext | 1 | 0.040 | 26.540 | ok → kpe_551/ (1 файл.) |
| 421 | 12-10 22:50 | `fal-ai/flux-pro/kontext` | r8 A E portiere kontext | 1 | 0.040 | 26.580 | ok → kpe_552/ (1 файл.) |
| 422 | 12-10 22:50 | `fal-ai/flux-pro/kontext` | r8 A W portiere kontext | 1 | 0.040 | 26.620 | ok → kpw_552/ (1 файл.) |
| 423 | 12-10 22:50 | `fal-ai/flux-pro/kontext` | r8 A W portiere kontext | 1 | 0.040 | 26.660 | ok → kpw_551/ (1 файл.) |
| 424 | 12-10 22:54 | `fal-ai/flux-pro/kontext` | r8 A bookcases kontext | 1 | 0.040 | 26.700 | ok → kbk_562/ (1 файл.) |
| 425 | 12-10 22:54 | `fal-ai/flux-pro/kontext` | r8 A bookcases kontext | 1 | 0.040 | 26.740 | ok → kbk_561/ (1 файл.) |
| 426 | 12-10 22:55 | `fal-ai/flux-pro/kontext` | r8 A bookcase2 kontext | 1 | 0.040 | 26.780 | ok → kbk2_572/ (1 файл.) |
| 427 | 12-10 22:55 | `fal-ai/flux-pro/kontext` | r8 A bookcase2 kontext | 1 | 0.040 | 26.820 | ok → kbk2_571/ (1 файл.) |
| 428 | 12-10 22:57 | `fal-ai/flux-pro/kontext` | r8 A window top kontext | 1 | 0.040 | 26.860 | ok → kwt_581/ (1 файл.) |
| 429 | 12-10 22:57 | `fal-ai/flux-pro/kontext` | r8 A window top kontext | 1 | 0.040 | 26.900 | ok → kwt_582/ (1 файл.) |
| 430 | 12-10 22:59 | `fal-ai/flux-pro/kontext` | r8 B STUDY-1 rug kontext | 1 | 0.040 | 26.940 | ok → krg_601/ (1 файл.) |
| 431 | 12-10 22:59 | `fal-ai/flux-pro/kontext` | r8 B STUDY-1 rug kontext | 1 | 0.040 | 26.980 | ok → krg_602/ (1 файл.) |
| 432 | 12-10 22:59 | `fal-ai/flux-pro/kontext` | r8 B STUDY-1 rug kontext | 1 | 0.040 | 27.020 | ok → krg2_603/ (1 файл.) |
| 433 | 12-10 23:00 | `fal-ai/flux-pro/kontext` | r8 B STUDY-1 bookcase top kontext | 1 | 0.040 | 27.060 | ok → kbc_612/ (1 файл.) |
| 434 | 12-10 23:00 | `fal-ai/flux-pro/kontext` | r8 B STUDY-1 bookcase top kontext | 1 | 0.040 | 27.100 | ok → kbc_611/ (1 файл.) |
| 435 | 12-10 23:00 | `fal-ai/flux-pro/kontext` | r8 B STUDY-1 rug corner kontext | 1 | 0.040 | 27.140 | ok → kbp_621/ (1 файл.) |
| 436 | 12-10 23:03 | `fal-ai/flux-general/image-to-image` | Раунд 8: гостиная целиком img2img (s0.72) | 1 | 0.157 | 27.297 | ok → t72.d/ (1 файл.) |
| 437 | 12-10 23:04 | `fal-ai/flux-general/image-to-image` | Раунд 8: гостиная целиком img2img (s0.6) | 1 | 0.157 | 27.454 | ok → t60.d/ (1 файл.) |
| 438 | 12-10 23:04 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext тест | 1 | 0.040 | 27.494 | ok → k215_1/ (1 файл.) |
| 439 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 135 | 1 | 0.040 | 27.534 | ok → klv135/ (1 файл.) |
| 440 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 270 | 1 | 0.040 | 27.574 | ok → klv270/ (1 файл.) |
| 441 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 000 | 1 | 0.040 | 27.614 | ok → klv000/ (1 файл.) |
| 442 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 315 | 1 | 0.040 | 27.654 | ok → klv315/ (1 файл.) |
| 443 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 225 | 1 | 0.040 | 27.694 | ok → klv225/ (1 файл.) |
| 444 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 090 | 1 | 0.040 | 27.734 | ok → klv090/ (1 файл.) |
| 445 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 045 | 1 | 0.040 | 27.774 | ok → klv045/ (1 файл.) |
| 446 | 12-10 23:06 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 180 | 1 | 0.040 | 27.814 | ok → klv180/ (1 файл.) |
| 447 | 12-10 23:07 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 0 pitch -5 (глубина) | 1 | 0.079 | 27.893 | ok → v0.d/ (1 файл.) |
| 448 | 12-10 23:07 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 315 pitch -5 (глубина) | 1 | 0.079 | 27.972 | ok → v315.d/ (1 файл.) |
| 449 | 12-10 23:07 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 45 pitch -5 (глубина) | 1 | 0.079 | 28.051 | ok → v45.d/ (1 файл.) |
| 450 | 12-10 23:07 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 270 pitch -5 (глубина) | 1 | 0.079 | 28.130 | ok → v270.d/ (1 файл.) |
| 451 | 12-10 23:07 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 180 pitch -5 (глубина) | 1 | 0.079 | 28.209 | ok → v180.d/ (1 файл.) |
| 452 | 12-10 23:07 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 225 pitch -5 (глубина) | 1 | 0.079 | 28.288 | ok → v225.d/ (1 файл.) |
| 453 | 12-10 23:08 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 90 pitch -5 (глубина) | 1 | 0.079 | 28.367 | ok → v90.d/ (1 файл.) |
| 454 | 12-10 23:08 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock_tray (по каркасу, контуры) | 1 | 0.086 | 28.453 | ok → cu_hall_clock_tray_g5/ (1 файл.) |
| 455 | 12-10 23:08 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_liv_basket (по каркасу, контуры) | 1 | 0.086 | 28.539 | ok → cu_liv_basket_g5/ (1 файл.) |
| 456 | 12-10 23:08 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_spices (по каркасу, контуры) | 1 | 0.086 | 28.625 | ok → cu_kit_spices_g5/ (1 файл.) |
| 457 | 12-10 23:08 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 210 | 1 | 0.040 | 28.665 | ok → kw210/ (1 файл.) |
| 458 | 12-10 23:08 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 330 | 1 | 0.040 | 28.705 | ok → kw330/ (1 файл.) |
| 459 | 12-10 23:08 | `fal-ai/flux-general/inpainting` | Раунд 8: гостиная VP-LIV-1 вид yaw 135 pitch -5 (глубина) | 1 | 0.079 | 28.784 | ok → v135.d/ (1 файл.) |
| 460 | 12-10 23:08 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 120 | 1 | 0.040 | 28.824 | ok → kw120/ (1 файл.) |
| 461 | 12-10 23:08 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 300 | 1 | 0.040 | 28.864 | ok → kw300/ (1 файл.) |
| 462 | 12-10 23:08 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 060 | 1 | 0.040 | 28.904 | ok → kw060/ (1 файл.) |
| 463 | 12-10 23:08 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_phone (по каркасу, контуры) | 1 | 0.086 | 28.990 | ok → cu_hall_phone_g5/ (1 файл.) |
| 464 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 150 | 1 | 0.040 | 29.030 | ok → kw150/ (1 файл.) |
| 465 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 000 | 1 | 0.040 | 29.070 | ok → kw000/ (1 файл.) |
| 466 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 240 | 1 | 0.040 | 29.110 | ok → kw240/ (1 файл.) |
| 467 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 180 | 1 | 0.040 | 29.150 | ok → kw180/ (1 файл.) |
| 468 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 090 | 1 | 0.040 | 29.190 | ok → kw090/ (1 файл.) |
| 469 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 270 | 1 | 0.040 | 29.230 | ok → kw270/ (1 файл.) |
| 470 | 12-10 23:09 | `fal-ai/flux-pro/kontext` | r8 C гостиная kontext вид 030 | 1 | 0.040 | 29.270 | ok → kw030/ (1 файл.) |
| 471 | 12-10 23:15 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_hall_clock_tray (по каркасу, контуры) | 1 | 0.086 | 29.356 | ok → cu_hall_clock_tray_g6/ (1 файл.) |
| 472 | 12-10 23:17 | `fal-ai/flux-general/inpainting` | Раунд 8: крупный план cu_kit_spices (по каркасу, контуры) | 1 | 0.086 | 29.442 | ok → cu_kit_spices_g6/ (1 файл.) |
| 473 | 12-11 00:07 | `fal-ai/flux-pro/kontext` | r9 N1 bufcups | 1 | 0.040 | 29.482 | ok → 9101/ (1 файл.) |
| 474 | 12-11 00:08 | `fal-ai/flux-pro/kontext` | r9 N1 bufcups | 1 | 0.040 | 29.522 | ok → 9102/ (1 файл.) |
| 475 | 12-11 00:09 | `fal-ai/flux-pro/kontext` | r9 N1 buflock | 1 | 0.040 | 29.562 | ok → 9111/ (1 файл.) |
| 476 | 12-11 00:10 | `fal-ai/flux-pro/kontext` | r9 N1 clk | 1 | 0.040 | 29.602 | ok → 9121/ (1 файл.) |
| 477 | 12-11 00:11 | `fal-ai/flux-pro/kontext` | r9 N1 tt | 1 | 0.040 | 29.642 | ok → 9131/ (1 файл.) |
| 478 | 12-11 00:13 | `fal-ai/flux-pro/kontext` | r9 N1 ttp | 1 | 0.040 | 29.682 | ok → 9141/ (1 файл.) |
| 479 | 12-11 00:14 | `fal-ai/flux-pro/kontext` | r9 ph | 1 | 0.040 | 29.722 | ok → 9151/ (1 файл.) |
| 480 | 12-11 00:15 | `fal-ai/flux-pro/kontext` | r9 N1 bell | 1 | 0.040 | 29.762 | ok → 9161/ (1 файл.) |
| 481 | 12-11 00:16 | `fal-ai/flux-pro/kontext` | r9 N1 bell | 1 | 0.040 | 29.802 | ok → 9162/ (1 файл.) |
| 482 | 12-11 00:18 | `fal-ai/flux-pro/kontext` | r9 N1 spi | 1 | 0.040 | 29.842 | ok → 9171/ (1 файл.) |
| 483 | 12-11 00:19 | `fal-ai/flux-pro/kontext` | r9 N1 spi | 1 | 0.040 | 29.882 | ok → 9172/ (1 файл.) |
| 484 | 12-11 00:20 | `fal-ai/flux-pro/kontext` | r9 N1 fire | 1 | 0.040 | 29.922 | ok → 9181/ (1 файл.) |
| 485 | 12-11 00:22 | `fal-ai/flux-pro/kontext` | r9 N1 rev | 1 | 0.040 | 29.962 | ok → 9191/ (1 файл.) |
| 486 | 12-11 00:23 | `fal-ai/flux-pro/kontext` | r9 N1 mir | 1 | 0.040 | 30.002 | ok → 9201/ (1 файл.) |
| 487 | 12-11 00:24 | `fal-ai/flux-pro/kontext` | r9 N1 box | 1 | 0.040 | 30.042 | ok → 9211/ (1 файл.) |
| 488 | 12-11 00:27 | `fal-ai/flux-pro/kontext` | r9 N1 boxo | 1 | 0.040 | 30.082 | ok → 9221/ (1 файл.) |
| 489 | 12-11 00:28 | `fal-ai/flux-pro/kontext` | r9 N1 desk | 1 | 0.040 | 30.122 | ok → 9231/ (1 файл.) |
| 490 | 12-11 00:29 | `fal-ai/flux-pro/kontext` | r9 N1 dlock | 1 | 0.040 | 30.162 | ok → 9241/ (1 файл.) |
| 491 | 12-11 00:29 | `fal-ai/flux-pro/kontext` | r9 N1 rlock | 1 | 0.040 | 30.202 | ok → 9242/ (1 файл.) |
| 492 | 12-11 12:47 | `fal-ai/flux/dev` | Р10 STUDY: текстура красного ковра | 1 | 0.030 | 30.232 | ok → rug_red/ (1 файл.) |
| 493 | 12-11 12:47 | `fal-ai/flux/dev` | Р10 STUDY: текстура дубового пола | 1 | 0.030 | 30.262 | ok → oak/ (1 файл.) |
| 494 | 12-11 12:57 | `fal-ai/flux-general/inpainting` | Р10 VP-STUDY-2 вид yaw 62 pitch -16 (bed1) | 1 | 0.079 | 30.341 | ok → bed1.d/ (1 файл.) |
| 495 | 12-11 12:58 | `fal-ai/flux-pro/kontext` | Р10 STUDY-2: кровать в алькове — покрывало, подушки (Kontext) | 1 | 0.040 | 30.381 | ok → kbed1/ (1 файл.) |
| 496 | 12-11 12:59 | `fal-ai/flux-general/inpainting` | Р10 VP-STUDY-2 вид yaw 75 pitch 2 (v1) | 1 | 0.079 | 30.460 | ok → v1.d/ (1 файл.) |
| 497 | 12-11 13:01 | `fal-ai/flux-general/inpainting` | Р10 VP-STUDY-2 вид yaw 160 pitch -4 (v2) | 1 | 0.079 | 30.539 | ok → v2.d/ (1 файл.) |
| 498 | 12-11 13:02 | `fal-ai/flux-pro/kontext` | Р10 STUDY-2: убрать призрак кресла, пятна на стене (Kontext) | 1 | 0.040 | 30.579 | ok → kv2a/ (1 файл.) |
| 499 | 12-11 13:05 | `fal-ai/flux-general/inpainting` | Р10 VP-STUDY-2 вид yaw 149 pitch 9 (wtop) | 1 | 0.079 | 30.658 | ok → wtop.d/ (1 файл.) |
| 500 | 12-11 13:15 | `fal-ai/flux-pro/kontext` | Р10 cu_din_buffet: обои и дерево как в комнате | 1 | 0.040 | 30.698 | ok → k_buffet/ (1 файл.) |
| 501 | 12-11 13:15 | `fal-ai/flux-pro/kontext` | Р10 cu_din_cards: чистка перепроекции панорамы | 1 | 0.040 | 30.738 | ok → k_cards/ (1 файл.) |
| 502 | 12-11 13:17 | `fal-ai/flux-pro/v1/fill` | Р10 cu_din_cards: заполнение затенённого (Fill) | 1 | 0.060 | 30.798 | ok → f_cards/ (1 файл.) |
| 503 | 12-11 13:24 | `fal-ai/flux-pro/kontext` | Р10 кухня: вытяжка-колпак и медный чайник | 1 | 0.040 | 30.838 | ok → k_hood/ (1 файл.) |
| 504 | 12-11 13:24 | `fal-ai/flux-pro/kontext` | Р10 кухня: корзина и ведро | 1 | 0.040 | 30.878 | ok → k_bask/ (1 файл.) |
| 505 | 12-11 13:24 | `fal-ai/flux-pro/kontext` | Р10 кухня: доска звонков без свечения | 1 | 0.040 | 30.918 | ok → k_bell/ (1 файл.) |
| 506 | 12-11 13:24 | `fal-ai/flux-pro/kontext` | Р10 кухня: потолочная лампа | 1 | 0.040 | 30.958 | ok → k_lamp/ (1 файл.) |
| 507 | 12-11 13:28 | `fal-ai/flux-pro/kontext` | Р10 cu_kit_teapot: медный чайник как в комнате | 1 | 0.040 | 30.998 | ok → k_tea/ (1 файл.) |
| 508 | 12-11 13:29 | `fal-ai/flux-pro/kontext` | Р10 cu_kit_spices: стена и плитка как в комнате | 1 | 0.040 | 31.038 | ok → k_spi/ (1 файл.) |
| 509 | 12-11 13:29 | `fal-ai/flux-pro/kontext` | Р10 cu_kit_notices: стена и плитка как в комнате | 1 | 0.040 | 31.078 | ok → k_not/ (1 файл.) |
| 510 | 12-11 13:29 | `fal-ai/flux-pro/kontext` | Р10 cu_kit_teapot: плитка как в комнате | 1 | 0.040 | 31.118 | ok → k_tea2/ (1 файл.) |
| 511 | 12-11 13:34 | `fal-ai/flux-pro/kontext` | Р10 патч сейфа VP-STUDY-2: открытый сейф, шкатулка с поднятой крышкой | 1 | 0.040 | 31.158 | ok → k_safe/ (1 файл.) |
| 512 | 12-11 13:36 | `fal-ai/flux-pro/v1/fill` | Р10 cu_study_alcove: заполнение (Fill) | 1 | 0.060 | 31.218 | ok → f_alc/ (1 файл.) |
| 513 | 12-11 13:36 | `fal-ai/flux-pro/kontext/multi` | Р10 cu_study_safe: как в комнате (Kontext multi, образец — перепроекция панорамы) | 1 | 0.040 | 31.258 | ok → k_ssafe/ (1 файл.) |
| 514 | 12-11 13:36 | `fal-ai/flux-pro/kontext` | Р10 cu_study_safe: материалы как в комнате | 1 | 0.040 | 31.298 | ok → k_ssafe2/ (1 файл.) |
| 515 | 12-11 13:37 | `fal-ai/flux-pro/kontext` | Р10 патч сейфа VP-STUDY-2: вторая попытка | 1 | 0.040 | 31.338 | ok → k_safe2/ (1 файл.) |
| 516 | 12-11 13:37 | `fal-ai/flux-pro/kontext` | Р10 cu_study_safe_open: открытый сейф по закрытому | 1 | 0.040 | 31.378 | ok → k_sopen/ (1 файл.) |
| 517 | 12-11 13:37 | `fal-ai/flux-pro/kontext` | Р10 cu_study_safe_open: шкатулка с поднятой крышкой | 1 | 0.040 | 31.418 | ok → k_sopen2/ (1 файл.) |
| 518 | 12-11 13:37 | `fal-ai/flux-pro/kontext` | Р10 патч сейфа VP-STUDY-2: шкатулка с поднятой крышкой | 1 | 0.040 | 31.458 | ok → k_safe3/ (1 файл.) |
| 519 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_box_open — обои как в комнате (Kontext) | 1 | 0.040 | 31.498 | ok → k_lboxo/ (1 файл.) |
| 520 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | HALL-1: cu_hall_clock_tray — пол шахматкой как в холле (Kontext) | 1 | 0.040 | 31.538 | ok → k_htray/ (1 файл.) |
| 521 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_fireplace — стена/камин как в комнате (Kontext) | 1 | 0.040 | 31.578 | ok → k_lfire/ (1 файл.) |
| 522 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_bellcord — обои как в комнате (Kontext) | 1 | 0.040 | 31.618 | ok → k_lbell/ (1 файл.) |
| 523 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_box — обои как в комнате (Kontext) | 1 | 0.040 | 31.658 | ok → k_lbox/ (1 файл.) |
| 524 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_frame — обои как в комнате (Kontext) | 1 | 0.040 | 31.698 | ok → k_lframe/ (1 файл.) |
| 525 | 12-11 13:56 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_mirror — обои как в комнате (Kontext) | 1 | 0.040 | 31.738 | ok → k_lmirror/ (1 файл.) |
| 526 | 12-11 13:57 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_mirror — обои как в комнате, мелкий дамаск (Kontext) | 1 | 0.040 | 31.778 | ok → k_lmirror2/ (1 файл.) |
| 527 | 12-11 13:57 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_bellcord — обои как в комнате, мелкий дамаск (Kontext) | 1 | 0.040 | 31.818 | ok → k_lbell2/ (1 файл.) |
| 528 | 12-11 13:57 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_box_open — обои как в комнате, мелкий дамаск (Kontext) | 1 | 0.040 | 31.858 | ok → k_lboxo2/ (1 файл.) |
| 529 | 12-11 13:57 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_box — обои как в комнате, мелкий дамаск (Kontext) | 1 | 0.040 | 31.898 | ok → k_lbox2/ (1 файл.) |
| 530 | 12-11 13:57 | `fal-ai/flux-pro/kontext` | LIV-1: cu_liv_frame — обои как в комнате, мелкий дамаск (Kontext) | 1 | 0.040 | 31.938 | ok → k_lframe2/ (1 файл.) |
| 531 | 12-11 13:59 | `fal-ai/flux-pro/kontext` | HALL-1: cu_hall_painting — стена вокруг картины как в холле (Kontext) | 1 | 0.040 | 31.978 | ok → k_hpaint/ (1 файл.) |
| 532 | 12-11 13:59 | `fal-ai/flux-pro/kontext` | HALL-1: cu_hall_phone — обои и панели как в холле (Kontext) | 1 | 0.040 | 32.018 | ok → k_hphone/ (1 файл.) |
| 533 | 12-11 13:59 | `fal-ai/flux-pro/kontext` | CORR-1: cu_corr_studydoor — обои/панели/бра как в коридоре (Kontext) | 1 | 0.040 | 32.058 | ok → k_cstudy/ (1 файл.) |
| 534 | 12-11 13:59 | `fal-ai/flux-pro/kontext` | CORR-1: cu_corr_felixdoor — обои/панели/бра как в коридоре (Kontext) | 1 | 0.040 | 32.098 | ok → k_cfelix/ (1 файл.) |
| 535 | 12-11 13:59 | `fal-ai/flux-pro/kontext` | HALL-1: cu_hall_clock — обои и панели как в холле (Kontext) | 1 | 0.040 | 32.138 | ok → k_hclock/ (1 файл.) |
| 536 | 12-11 13:59 | `fal-ai/flux-pro/kontext` | HALL-1: cu_hall_phone — обои как в холле, повтор (Kontext) | 1 | 0.040 | 32.178 | ok → k_hphone2/ (1 файл.) |
| 537 | 12-11 14:15 | `fal-ai/flux-pro/kontext` | KIT-1: стена вокруг вытяжки — копоть, без светлых пятен (Kontext) | 1 | 0.040 | 32.218 | ok → k_hood2/ (1 файл.) |
| 538 | 12-11 18:22 | `fal-ai/flux-general/inpainting` | KIT-1 r11: свип сид 4101 сила 0.68 (1024) | 1 | 0.039 | 32.257 | ok → sw_4101_0.68/ (1 файл.) |
| 539 | 12-11 18:22 | `fal-ai/flux-general/inpainting` | KIT-1 r11: свип сид 4102 сила 0.55 (1024) | 1 | 0.039 | 32.296 | ok → sw_4102_0.55/ (1 файл.) |
| 540 | 12-11 18:22 | `fal-ai/flux-general/inpainting` | KIT-1 r11: свип сид 4101 сила 0.55 (1024) | 1 | 0.039 | 32.335 | ok → sw_4101_0.55/ (1 файл.) |
| 541 | 12-11 18:23 | `fal-ai/flux-general/inpainting` | KIT-1 r11: свип сид 4102 сила 0.68 (1024) | 1 | 0.039 | 32.374 | ok → sw_4102_0.68/ (1 файл.) |
| 542 | 12-11 18:23 | `fal-ai/flux-general/inpainting` | KIT-1 r11: финал сид 4101 сила 0.56 (2048) | 1 | 0.157 | 32.531 | ok → F1/ (1 файл.) |
| 543 | 12-11 18:24 | `fal-ai/flux-general/inpainting` | KIT-1 r11: финал сид 4101 сила 0.50 (2048, канни 0.55) | 1 | 0.157 | 32.688 | ok → F_4101_0.50/ (1 файл.) |
| 544 | 12-11 18:24 | `fal-ai/flux-general/inpainting` | KIT-1 r11: финал сид 4103 сила 0.55 (2048, канни 0.55) | 1 | 0.157 | 32.845 | ok → F_4103_0.55/ (1 файл.) |
| 545 | 12-11 18:24 | `fal-ai/esrgan` | KIT-1 r11: ESRGAN ×2 свипа 4101/0.55 | 1 | 0.010 | 32.855 | ok → E1/ (1 файл.) |
| 546 | 12-11 18:24 | `fal-ai/flux-general/inpainting` | KIT-1 r11: доводка 2048 по свипу 4101 (сила 0.35) | 1 | 0.157 | 33.012 | ok → R1/ (1 файл.) |
| 547 | 12-11 18:26 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид −135 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.052 | ok → K_-135/ (1 файл.) |
| 548 | 12-11 18:26 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид -45 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.092 | ok → KV_-45/ (1 файл.) |
| 549 | 12-11 18:27 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид 15 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.132 | ok → KV_15/ (1 файл.) |
| 550 | 12-11 18:27 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид -165 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.172 | ok → KV_-165/ (1 файл.) |
| 551 | 12-11 18:27 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид -105 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.212 | ok → KV_-105/ (1 файл.) |
| 552 | 12-11 18:27 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид 75 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.252 | ok → KV_75/ (1 файл.) |
| 553 | 12-11 18:27 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид 135 — фотореализм материалов (Kontext) | 1 | 0.040 | 33.292 | ok → KV_135/ (1 файл.) |
| 554 | 12-11 18:29 | `fal-ai/flux-general/inpainting` | KIT-1 r11: вид −105, flux-general + depth/canny, сила 0.5 | 1 | 0.079 | 33.371 | ok → VP_-105/ (1 файл.) |
| 555 | 12-11 18:30 | `fal-ai/flux-general/inpainting` | KIT-1 r11: одним кадром 1920×960, сид 4101, сила 0.45 | 1 | 0.138 | 33.509 | ok → G1/ (1 файл.) |
| 556 | 12-11 18:43 | `fal-ai/flux-pro/kontext` | KIT-1 r11: вид 20 — фотореализм материалов, повтор (Kontext) | 1 | 0.040 | 33.549 | ok → KV_20/ (1 файл.) |
| 557 | 12-11 18:51 | `fal-ai/flux-pro/kontext` | KIT-1 r11: cu_kit_teapot — стены как в новой кухне (Kontext) | 1 | 0.040 | 33.589 | ok → K_teapot/ (1 файл.) |
| 558 | 12-11 18:51 | `fal-ai/flux-pro/kontext` | KIT-1 r11: cu_kit_bellboard — стены как в новой кухне (Kontext) | 1 | 0.040 | 33.629 | ok → K_bellboard/ (1 файл.) |
| 559 | 12-11 18:51 | `fal-ai/flux-pro/kontext` | KIT-1 r11: cu_kit_spices — стены как в новой кухне (Kontext) | 1 | 0.040 | 33.669 | ok → K_spices/ (1 файл.) |
| 560 | 12-11 18:51 | `fal-ai/flux-pro/kontext` | KIT-1 r11: cu_kit_notices — стены как в новой кухне (Kontext) | 1 | 0.040 | 33.709 | ok → K_notices/ (1 файл.) |
| 561 | 12-11 19:14 | `fal-ai/flux-pro/kontext` | pantry door open r12 seed 12 | 1 | 0.040 | 33.749 | ok → k12/ (1 файл.) |
| 562 | 12-11 19:14 | `fal-ai/flux-pro/kontext` | pantry door open r12 seed 11 | 1 | 0.040 | 33.789 | ok → k11/ (1 файл.) |

## Раунд 1 — эталонная комната «кабинет» (VP-STUDY-1), итог

**Метод.** Болванка по spec v2.1-B (точка обзора 12.8/−51.0, сейф на северной стене, бордовый ковёр, жилые вещи: кресло с пледом, торшер, столик, комод с графином, гравюры, бра, шторы). Точный проход расстояний (16 бит) для масок. Панорама одним кадром (flux-general inpainting + ControlNet depth/canny, 2048×1024, P4 сид 2604 сила 0.75) → ×2 ESRGAN → пол и потолок процедурно, освещены по картине. Предметы — Kontext pro по крупным рендерам болванки (стол с совой, южная стена, альков, кресло) и вклейка по маскам мира. Цвет стен вклеек подогнан к панораме (перенос среднего/разброса + плавная поправка освещения), где обе картины — простая стена, оставлена стена панорамы. Стык 0/360 сшит (ΔL 0.4 по seam-проверке).
**Крупные планы** (`game/art_src/painted/cu/cu_study_*.jpg`, 1600×720): Kontext по рендерам болванки; стол и чашка — с полями кадра и подгонкой масштаба к рендеру, чтобы зоны касаний из cu_zones.yaml легли на предметы (проверено наложением).
**Итог:** $2.901 из $10. Кадры игрока (Panini 2340×1080, каждые 15°, наклоны +40/+20/0/−40, верх/низ): `builds/zone2-study-ref/contact.jpg`, лучшие — `builds/zone2-study-ref/best/`. `run_tests.sh` — зелёный.
**Остатки:** за окном летняя зелень; на стуле за столом красная ткань; на северном буфете латунные таблички; у стола несколько ящиков в панораме (в крупном плане — один); коридор за дверью придуман ИИ; потолок простой; торшер у кресла — смесь старого и нового абажура. pano_qa: «на простой поверхности» — картины/гравюры, дорисованные ИИ на стенах (декор, не запрет); касание BOOKCASE 0.19 — падает и на чистой болванке VP-STUDY-2, похоже на проверку (контуры отдельных книг).

## Раунд 2 — кабинет v2 (VP-STUDY-1), итог

**Болванка.** Шкаф у башни — настоящий стеллаж (полки 0.4 м, глубина 0.38, корешки разной ширины и тона, наклонённые книги, стопки, карниз). Стол на ножках с одним ящиком. Альков — ниша с аркой (косяки, перемычка, своды), карниз и две собранные портьеры, без столба посреди пола. Жилые мелочи: подсвечники со свечами на комоде, плетёная корзина для бумаг, бумаги на столике, папоротник на подставке. Каминные часы не ставились — v2.1-D запрещает часы с читаемым временем/заводными отверстиями. VP-STUDY-2 перенесён в проём арки (запасной вариант spec; 15.1/−49.45 — иначе ниша закрывала HS-STUDY-ALCOVE и на шов 0/360 ложился угол башни).
**Панорама** одним кадром по болванке (flux-general inpainting + ControlNet depth/canny, Q1 сид 2701 сила 0.76, тёплый вечерний свет, стены тёмная олива) → ×2 ESRGAN → пол и дощатый потолок процедурно → точечные правки Kontext (коридор в полутьме, терраса и окно — осень, папоротник, гравюры, стол с одним ящиком, сова) по рендерам болванки или кадрам игрока с подгонкой (`pastev.py`, `pastediff.py`) → тёплая градация от ламп (`grade.py`) → шов 0/360.
**Крупные планы** — Kontext по рендерам с полями кадра (`padk.py prep/fit`); точечные правки — вырез вокруг предмета, правка, обратная подгонка (`fitcrop.py`). Сова «Полночь» на столе, промокашке и крупно — латунь, белая грудка, квадратная головка завода, крылья пластинами. Ящик — прежний v1. Зоны касаний проверены наложением (`ovl.py`).
**Итог:** $4.665 из $10. Листы: `builds/zone2-study-ref/v2/` (contact.jpg — кадры каждые 15°, study_vs_gate.jpg — «кабинет — сторожка», closeups.jpg — крупные планы с зонами). `run_tests.sh` — зелёный.
**Остатки:** у алькова два растения; кресло бежевое; в зените лёгкое пятно; сова в панораме мелкая (вклейка по болванке); маски свечения ламп pano_fx старые (`render_fx_masks.sh` перерисовывает и зону 1 — не запускал). pano_qa: VP-STUDY-2 и коридор — ещё болванка (расхождение «комната ↔ комната»), «на простой поверхности» — картины на стенах, дорисованные ИИ.

## Раунд 3 — кабинет v3, чистовая полировка (VP-STUDY-1), итог

**Способ.** Точечные правки поверх v2: кадр панорамы → Kontext pro → обратно в панораму по разнице или по заданной области (`pastediff.py`, `vview.py`), мелкое — вручную (шов ковра, пластины крыльев совы).
**Сделано.** Стол цельный, с двумя торцами и ножками; ковёр под столом без прямоугольника. Синие ковры (у стола и у террасы) — персидские, с узором и бахромой. Кресло — коричневая кожа; столик у кресла — орех на одной ножке с листками, без цветов. Зелёный «призрак» лампы и цветной мазок на стене убраны. Альков: деревянный пол в тени, кровать с кремовым покрывалом по месту каркаса (касание HS-STUDY-ALCOVE 0.81). Растение одно — папоротник на подставке; на комоде вместо куста — подсвечники со свечами. Сова в панораме: латунь, белая грудка, головка завода, по три пластины на крыле (швы дорисованы). Ступенька красного ковра у кресла выпрямлена. Шторы у окна цельные, без блоков. Пятно в зените — потолок переписан.
**Маски свечения.** `render_fx_masks.sh --only=VP-…` — новый ключ: рендерит только сцену этих точек и обновляет только их маски и строки `pano_fx.yaml` (зона 1 не тронута, проверено по контрольным суммам). Обновлены VP-STUDY-1/2.
**Итог:** $5.305 из $10. Листы: `builds/zone2-study-ref/v3/` (contact.jpg, best/, study_vs_gate.jpg, v2_vs_v3.jpg, closeups.jpg). `run_tests.sh` — зелёный. pano_qa: по кабинету VP-STUDY-1 касания все «ok»; остаются VP-STUDY-2 (болванка, дверь HS-STUDY-ADJDOOR частично закрыта совой на столе) и «комната ↔ комната» с нерасписанными VP-CORR-1/VP-STUDY-2.
**Остатки:** на стене алькова над панелями слабый шов; панели в нише разной высоты (задняя стена выше); переход к потолку новой середины виден как мягкая полоса на курсах 90/270.

### Раунд 4, VP-STUDY-2 (точка у ниши) — итог
- Метод: перенос готового кабинета VP-STUDY-1 на точку 2 по глубине каркаса (`z2/reproj.py`), дыры — тёплый каркас; потом правка по видам Kontext (стол, портьеры, стена у окна, пол, потолок) и ниша с кроватью: FLUX inpainting с глубиной каркаса (`z2/vinp.py`) + Kontext по материалам. Сплошная роспись всей панорамы за раз с этой близкой точки не годится (стены «плывут», лишний светильник) — строки 101–102.
- Итог: `art_src/painted/pan_study_n2_day.jpg`; листы `builds/zone2-study-ref/s2/` (contact, best/, study2_vs_gate.jpg, qa/).
- Траты точки: строки 103–129, ≈ $1.12 (всего по журналу $6.777).
- Касания STUDY-2 (сейф 0.60, ниша 0.49, терраса 0.40) — ок. Осталось: окно и торшер на STUDY-2 смещены от каркаса на ~8–15° (взяты с росписи точки 1); стыки STUDY-1↔STUDY-2 по цвету ok (ΔE 3.0), по одной общей поверхности — нет.
- ref_dir для pano_qa: `builds/zone2-blockout/` — панорамы каркаса дома без росписи (`scratchpad bake_ref.py`: render_panos.gd → pano_bake без подмены росписью).

### Раунд 4, VP-CORR-1 (восточный коридор) — итог
- Метод: последовательная роспись видов (flux-inpainting + глубина/контуры каркаса) → проход материалов Kontext только под маской шага;
  пол, панели и стены у камеры, потолок и стена с дверью секретаря — геометрически, плоскими текстурами на реальных плоскостях
  (`scratchpad z2/c1`: geo2.py, door.py, plaster.py, ceil.py; полная пересборка — chain.sh, запросы к fal берутся из кэша).
- Башня в окне: квадратная, медово-известняковая, с угловыми камнями; циферблаты затемнены, стрелок не разобрать (DLG-CORR-002).
- Дверь секретаря — на месте каркаса (A −2.67…−1.72), полоска тёплого света под дверью с тенями двух ног.
- Конец коридора: без двери/окна, тусклый уход к холлу.
- Траты точки: строки VP-CORR (72 запроса) ≈ $3.94; лимит в fal_z2.py поднят до $45 (лимит зоны 2, раунд 4).
- Листы: `builds/zone2-study-ref/corr1/` (corr1_vs_gate.jpg, contact.jpg, best/, frames/, qa/). run_tests — зелёный (191).
- pano_qa: касания дверей кабинета (0.49) и секретаря (0.53) — ок; окно HS-CORR-WINDOW — BAD (контур 0.10: переплёт окна
  на росписи выше/уже, чем в каркасе; касание при этом попадает в стекло). Стык CORR-1 ↔ STUDY-1 ΔE 24.9 — в кабинете
  проём в коридор расписан тёмным, пока коридора не было; нужно перенести вид коридора в проём кабинета.

### Раунд 4, VP-CORR-1 — второй проход (богаче) и проём кабинета — итог
- Коридор целиком пересчитан лучами в настоящей геометрии каркаса (`scratchpad z2/c1/corr_render.py`): западная стена
  в 0.638 м от точки (раньше по ошибке считалась 0.91 — отсюда «плывущее» окно), восточная 0.898, торец 2.298, потолок 3.14,
  поворот в полосу холла. Поверхности — плоские текстуры: обои с мелким дамаском (медовые), ореховые панели с филёнками,
  карниз, дубовый пол, дорожка с ясным узором; 3 картины в золочёных рамах, 6 бра, консоль (ваза и часы — один проход
  inpainting), три окна точно по каркасу (рама, откос, подоконник, переплёт, бордовые шторы как в кабинете), вид за окном —
  прежний (башня, фонтан), солнечные пятна с тенями переплёта, свет под дверью секретаря.
- Таблички на дверях подняты на высоту каркаса (кабинет 1.62 м, секретарь 1.50 м), ручки с той же стороны, что замки.
- Проём кабинета (VP-STUDY-1): вид коридора из точки кабинета тем же рендером, заменены только пиксели внутри проёма.
  Вне проёма JPEG пересохранён с исходными таблицами: побайтно файл другой, по пикселям — среднее 0.14, у 0.5 % пикселей >3
  (без утилиты для замены блоков JPEG иначе нельзя).
- pano_qa: касания коридора все ok (окно 0.85, двери 0.62/0.65); стыки CORR↔STUDY-1 ok (ΔE 4.2), STUDY-1↔STUDY-2 ok (8.8).
  BAD: HALL-1↔CORR-1 ΔE 17.3 — холл ещё не расписан (серый каркас), уйдёт при росписи холла. «Лишнее на ровной стене» —
  картины, бра, консоль, шторы (их просили). run_tests — зелёный.
- Траты второго прохода ≈ $0.39; коридор всего ≈ $4.33. Листы: `builds/zone2-study-ref/corr2/`.

### Раунд 4, VP-LIV-1 (гостиная, новая точка −8.4, −81.2) — итог
- Сразу лучами в геометрии каркаса (`builds/zone2-study-ref/liv1/liv_render.py`): грани стен 0.638/0.898 от наружных и
  перегородок по `_faces`, потолок 3.14; камин — выступ 2.6×0.9 до потолка, топка с кирпичом в глубину 0.4, очаг, решётка,
  планка; панель плиток 3×3 (слоновая кость с синим штрихом на NW/W/SW/S, роза ветров в центре, северный луч латунный,
  пустые гнёзда N/NE/E/SE); полка и подполка, шкатулка с латунной крышкой; корзина с поленьями и плитками в газете;
  стойка кочерги; шнур звонка; столик с альбомом (латунные уголки, срез страниц); рамка с копией фото (normal);
  торшер; диван и 2 кресла в контурах каркаса (кожа — inpainting по маске силуэта); двери салона (двустворчатая)
  и оранжереи (полотно в толще стены, два остеклённых поля, как в каркасе); открытая дверь в холл — пиксели каркаса холла.
- Кочерга и ручное зеркало — предметы-слои движка (take_begin), в панораму не вписаны; на месте кочерги — стойка.
- Обои — шалфейный дамаск, ореховые панели, карниз, розетка на потолке; ковёр гладкий с тёмной каймой (решение 27.11);
  2 картины, 2 бра, бордовые шторы, вид в сад; солнечные пятна от окон с тенями мебели.
- pano_qa: все касания ok без расширенных hit — камин 0.96, шкатулка 0.81, кочерга 0.69, шнур 0.99, альбом 0.92,
  рамка 0.99, салон 0.63, оранжерея 0.42; стык 0/360 ok; холл↔гостиная ok (ΔE 0.5 / 8.9). «Лишнее на ровной стене» — 38
  (панели, картины, бра, кайма ковра, шторы). run_tests — зелёный.
- Траты: 4 текстуры ($0.12) + 5 inpainting мебели ($0.395) = $0.515; всего по зоне 11.620.
- Листы: `builds/zone2-study-ref/liv1/` (liv_study_corr.jpg, album_frame_poker.jpg, touch_compare.jpg, qa/).

### Раунд 4, VP-LIV-1 — второй проход (камин, потолок, мебель, оранжерея, свет) — итог
- Камин: каменный портал целиком до полки (каннелированные пилястры, перемычка, капители), полка лежит на портале;
  затем inpainting по маске портала, топки, очага и полки — без панели плиток и шкатулки. Панель 3×3 и роза ветров
  возвращены из закоммиченной панорамы (29dd93e) пиксель в пиксель; после сохранения в JPEG — среднее отличие 0.6 уровня.
- Потолок: тёплая штукатурка, рамка из лепного фриза (текстура), вторая тонкая тяга, лепная розетка (текстура),
  тени к углам. Три прохода inpainting по потолку отброшены: почти ничего не меняли или ломали линии стен.
- Диван и кресла: новый inpainting по силуэтам каркаса — кожа со складками и бликами, подушки, гвоздики, честерфилд.
- Оранжерея: в стёклах вид оранжереи (текстура), размыт как сквозь стекло, с бликом; резкий вид ронял касание до 0.00.
- Свет: тёплые бра, тени в вертикальных углах и под потолком, тёплая подкраска (слабая: сильная уводила стык холла
  room_liv за порог 10), фактура ворса ковра.
- pano_qa: касания — камин 0.94, шкатулка 0.81, кочерга 0.63, шнур 0.99, альбом 0.92, рамка 0.97, салон 0.65,
  оранжерея 0.67; стык 0/360 ok; холл↔гостиная ok (ΔE 0.5 / 9.3). run_tests — зелёный.
- Траты второго прохода: $1.20 (13 inpainting + 3 текстуры + 1 отброшенная топка); всего по зоне 12.816.
- Листы: `builds/zone2-study-ref/liv2/` (liv_study_corr.jpg с первым проходом для сравнения, qa/).

### Раунд 4, VP-LIV-1 — третий проход (тон кабинета, обжитость; решение 53) — итог
- Тон: обои глубже (оливковый дамаск), потолок — тёмные доски как в кабинете (лепной фриз и розетка сняты, карниз
  оставлен), свет тёплый от торшера и бра, углы и линия потолка темнее. Стык с холлом в пороге (room_liv ΔE 6.9).
- Обжитость (только роспись, без новых касаний): книжный шкаф с книгами у окна, кадка с деревцем у окна; диван с
  подушками; журнальный столик с газетой, чашкой на блюдце, очками и вазой с цветами; подушки на обоих креслах,
  у кресла корзина с клубками и стопка книг; на камине часы, подсвечник, фото в рамке; большое растение в кадке у
  двери в оранжерею; три новые картины (портрет, пейзаж, натюрморт); маленький коврик у очага. Ковёр гладкий.
- Места касаний и меток свободны: зеркало и кочерга не нарисованы (слой движка), место зеркала на полке пустое.
  Панель 3×3 и роза ветров возвращены из закоммиченной панорамы второго прохода; шкатулка — из базового рендера.
- Метод: процедурный рендер (liv_render, прокси предметов) → 6 inpainting по маскам предметов → полка камина
  отдельным inpainting → растение у оранжереи доделано без ИИ (силуэт куста по маске, фон из рендера без прокси).
- Строки 250–252 — отказ fal (HTTP 403: «Exhausted balance»), денег не стоили; баланс fal закончился.
- Траты третьего прохода: $1.087 (2 текстуры + 11 inpainting); по журналу всего 14.140, фактически ≈ 13.903.
- Листы: `builds/zone2-study-ref/liv3/` (liv_vs_study.jpg, liv_closeups.jpg, qa/).

### Раунд 4, VP-CORR-1 — третий проход (тон кабинета, мелочи; решение 53) — итог
- Темнее: обои глубже (медовый дамаск темнее), общий свет 0.80 → 0.68, бра теплее и сильнее. Затемнение перенесено
  на закоммиченную панораму через отношение «новый рендер / старый рендер» (`c1/corr_render3.py`), роспись консоли сохранена.
  Стык холл↔коридор стал лучше: ΔE 17.3 → 10.9 (остаток — цвет: холл ещё серый каркас); коридор↔кабинет 4.2 → 0.7.
- Мелочи (прокси в рендере → inpainting, без новых касаний): на консоли письма с марками и связка ключей; рядом
  латунная подставка с чёрным зонтом и тростью; у западной стены между окном и картиной — подставка красного дерева
  с горшком цветов. Коврик у двери не клал: у двери кабинета пол занят меткой выхода, у двери секретаря — полоса света
  (FX-FELIX-STRIP), у холла — метка выхода.
- pano_qa: касания коридора ok (кабинет 0.62, секретарь 0.64, окно 0.87); run_tests — зелёный.
- Траты: $0.395 (5 inpainting, строки 253–257).
- Листы: `builds/zone2-study-ref/corr3/` (corr_before_after.jpg, corr_closeups.jpg, qa/).

### Раунд 4, VP-KIT-1 — первый проход (сразу в правиле 53: тёмный тёплый тон, обжитость) — итог
- Каркас сохранён до росписи: `builds/zone2-blockout/kit/`. Роспись строго по каркасу: каждый пиксель панорамы
  получил точку в мире из прохода дистанции, стены/пол/потолок перекрашены процедурно с освещением каркаса.
- Тон: охристая штукатурка, тёмно-зелёная плитка до пояса с деревянным поясом и плинтусом, пол — каменные плиты,
  потолок — тёмные доски с балками; углы и линия потолка темнее. Проход к буфетной расписан в видимой части.
- Обжитость (только роспись, без новых касаний): чёрная плита с латунной рейкой и полотенцем, вытяжка с медной
  полосой; полка с горшками и кастрюлями, рейка с поварёшками; сосновый шкафчик с хлебом на доске и крынкой;
  корзина с картошкой и метла в углу; буфет с тарелками, мойка, пучки трав под потолком; стол со стульями.
- Места касаний и меток не тронуты (щит звонков, флажок, дверь погреба, книга Марты, ящик, кошелёк, квитанции,
  прейскурант, почтовые сборы, чайник, банки с пропуском, дверь буфетной — возвращаются из каркаса).
- pano_qa: все 7 касаний кухни ok (щит 0.70, буфетная 0.67, погреб 0.68, книга 0.93, объявления 0.95, чайник 1.00,
  специи 0.82); стык 0/360 ok; фигура Марты ok. Предупреждения «лишнее на гладкой стене» — это нарисованные
  предметы (полки на северной стене, полотенце на плите), ожидаемо. run_tests — зелёный.
- Найдено: в проходе дистанции каркаса (`render_sample_z2`, dist) байт R нелинеен ниже 57 — старый разбор
  (`eqdist.py`, им делался кабинет) смещал пол и стены на ~0.2 м; для кухни исправлено таблицей (`eqdist2.py`).
  Общий инструмент не правил.
- Траты: $1.117 (3 текстуры + 13 inpainting, строки 258–273).
- Листы и скрипты: `builds/zone2-study-ref/kit1/` (kit_before_after.jpg, kit_closeups.jpg, qa/, *.py).

### Раунд 4, VP-KIT-1 — второй проход («как будто никто не живёт») — итог
- Пол: каждая плита каркаса разбита на 4 (≈0.54 м), камень чётче, швы, разный тон плит; пятна от окон и лампы
  ярче и теплее (`kit_render2.py`, перенесено на панораму только по пикселям пола, `floor_apply.py`).
- Стол: тарелка с морковью и овощами, мисочка, доска под книгой, кружка, узорная дорожка. Книга, кошелёк, квитанции,
  ящик — из каркаса. Вписано только по столешнице и узкой полосе над ней, фон не перерисован (`tablecomp.py`).
- Мойка: вместо белого ящика — каменная мойка с медным краном, над ней медные сковороды, на подоконниках банки и травы в горшках.
- Пучки трав под потолком — настоящие сухие пучки; буфет плотно заставлен посудой; у плиты ведро с углём, корзина и поленья.
- Глубина: кухня пересчитана в новом формате (`dist_code: 2`, `distcode.decode`, `eqdist3.py`) — совпадает с моей
  исправленной глубиной первого прохода в пределах 1 мм, маски остались верными.
- pano_qa: все 7 касаний ok (щит 0.69, буфетная 0.69, погреб 0.66, книга 0.94, объявления 0.95, чайник 1.00, специи 0.82),
  Марта ok; 8 «лишнее на гладкой стене» — нарисованные предметы (2 новых — ведро с углём у плиты). run_tests — зелёный.
- Траты: строки 274–288: 14 inpainting по $0.079 = $1.106; строка 283 — отказ fal (HTTP 422), если списан — $1.185.
- Листы и скрипты: `builds/zone2-study-ref/kit2/` (kit2_before_after.jpg, qa/, *.py).

### Раунд 5, VP-DIN-1 — столовая (правило 53) — итог
- Копия каркаса до росписи: `builds/zone2-blockout/din/`. Глубина в новом формате (`distcode`, `eqdist3.py`).
- Основа процедурная по точкам каркаса (`din_render.py`): тёмные штофные обои, ореховые панели до пояса, плинтус,
  карниз, дощатый пол, ковёр под столом, тёмный дощатый потолок с балками; затем картины в золочёных рамах
  (пейзаж, натюрморт с дичью, портрет дамы, малый пейзаж — `din_props.py`).
- Вписано (inpainting): длинный стол со скатертью и приборами, канделябр на дальнем конце (не закрывает карточки),
  мягкие стулья с обеих сторон, люстра, шторы с ламбрекеном, жардиньерка с цветами, горка с фарфором у западной
  стены. Буфет — предмет загадки — оставлен по каркасу: только ореховая фактура дверец, стекло притемнено,
  чашки/щель/замок не тронуты (`buffet_wood.py`).
- Лестница на VP-DIN-1 (старое замечание pano_qa): видна в дверь холла; контур в каркасе совпадает, низкое сходство —
  от низкого контраста самого каркаса холла в проёме, не от росписи. Закрывается переносом расписанного холла в проём.
- Траты: строки 289–304: 3 текстуры по $0.03 + 13 inpainting по $0.079 = $1.117.

### Раунд 5, VP-STUDY-2 — стол и мебель по каркасу — итог
- Сверка с каркасом (новый формат): STUDY-1 верна; на STUDY-2 стол был нарисован боком ящиками к зрителю, а по каркасу
  он стоит торцом, стул — у окна; лишний шкаф слева, сейф внутри шкафа, другой цветок. Ошибка — STUDY-2.
- Исправлено без касания STUDY-1: роспись STUDY-1 перенесена в STUDY-2 через геометрию каркаса (`reproj.py`,
  совпадает на 85% панорамы: шкафы, сейф, окно, кресло, ковры — те же предметы, что на STUDY-1); стол дописан
  торцом с той же совой, зелёной лампой, чашкой и рамкой; стул у окна; стена у окна, угол с папоротником на подставке,
  пол у подставки. Сейф — с STUDY-1, сделан чётче для карточки. Альков оставлен прежним.
- Траты: строки 305–315, 333, 334, 336: 14 inpainting по $0.079 = $1.106 (последние три — чёткость сейфа и стены).

### Раунд 5, VP-HALL-1 — холл (правило 53, по каркасу в новом формате) — итог
- Копия каркаса до росписи: `builds/zone2-blockout/hall/`. Глубина в новом формате (`eqdist3.py`).
- Основа процедурная по точкам каркаса (`hall_render.py`): тёмные штофные обои в тоне коридора, ореховые панели
  до 1.2 м, плинтус, карниз; пол — мраморная шахматка (кремовая/почти чёрная плитка, прожилки), точно по плоскости
  пола; тёмный дощатый потолок с балками; тёплый свет на стене над лестницей (чтобы марш читался из гостиной).
- Вписано по своим маскам (inpainting): лестница, часы, вешалка, зеркало, чемодан, телефон, входная дверь, дверь
  библиотеки, люстра, картина, окна. Не тронуто: расписание автобусов, циферблат, скважина двери библиотеки.
- Проёмы: в холл перенесены расписанные столовая, гостиная и коридор (`rp.py`), южный проход коридора — в палитре
  коридора (`passage.py`). Обратно: расписанный холл перенесён в проёмы столовой и гостиной (`rp_back.py`) —
  `pan_liv_n1_day.jpg` изменён только в проёме холла.
- pano_qa: шов холл↔коридор ΔE 0.8 (было 10.9), холл↔гостиная 0.2, холл↔столовая 0.2; лестница HALL 0.74,
  LIV 0.47, DIN 0.33 (было BAD 0.20); касания холла все ok; остались только «лишнее» (нарисованные предметы).
  Карточки перерезаны (`cut_cards.py --stale`: вешалка, зеркало, чемодан, шнур звонка, сейф). run_tests — зелёный.
- Траты: строки 316–332, 335: 18 inpainting по $0.079 = $1.422.
- Листы и скрипты: `builds/zone2-study-ref/r5/` (din/hall/study_desk_before_after.jpg, tone_compare.jpg,
  cards_zone2.jpg, qa/, scripts/).

### Раунд 6, VP-STUDY-2 — исправления по QA zone2-sweep-r1 (К1, К2, С1, С3, Н4) — итог
- К1/С3 альков: внутри ниши (только x 13.4–17.05, z > −48.62 по каркасу) возвращена прежняя чистая роспись; восточная
  стена ниши, где лёг рваный перенос с STUDY-1, написана заново (текстура западной стены ниши под светом каркаса),
  на ней картина «гора» STUDY-1 на её настоящем месте и два пустых крючка у изголовья; потолок ниши — тёмные доски;
  коричневый плед убран — кровать под белым покрывалом, как с STUDY-1 (`alc_fix.py`, `throw_fix.py`).
- К2 стол: сова — вклейка совы STUDY-1 (бронза, белая грудка) в масштабе фигуры каркаса, за лампой; лампа — тёмно-зелёный
  абажур, не горит, бирюзовое свечение снято; за столом — кожаное кресло с каретной стяжкой (спинка по старому креслу
  STUDY-2), стол на новом месте не тронут (`desk_fix.py`, `chair_init.py`, `desk_comp.py`).
- Н4: плоский лоскут пола у окна — ковёр по границе каркаса (x < 16.3) + полоса досок до стены (`floor_fix.py`);
  корешки книг в двух шкафах — резкость (`books_sharp.py`).
- С1 холл: на вешалке три чёрных зонта (один вписан, два дорисованы по месту, `umbrellas.py`), карточка вешалки перерезана.
- pano_qa: касания STUDY-2 — сейф 0.79, альков 0.64 (было 0.34), терраса 0.62; STUDY-1↔STUDY-2 ΔE 0.5/0.8; «лишнее» на
  STUDY-2 20 (было 23), у алькова осталась одна отметка — картина «гора» (её видно и с STUDY-1). STUDY-1 не тронут.
- Траты: строки 337–353: 17 inpainting по $0.079 = $1.343.
- Листы и скрипты: `builds/zone2-study-ref/r6/` (study_r6_sheet.jpg, qa/, scripts/).

### Раунд 7, VP-STUDY-2 — малый круг по QA zone2-sweep-r2 (П1, Н1, Н3) — итог
- П1: пол у входа в альков переписан в плоскости пола (сетка 5 мм): ёлка из чистой середины ниши перенесена вперёд
  с её собственным шагом (0.29 м) поверх старой «плиты» и красной полосы; порог до края ковра (z −48.6 по каркасу) —
  ковёр, стык смягчён одним inpainting (`alcfloor.py`).
- Н1: лампа — зелёный абажур (лесной зелёный, как на STUDY-1 и крупном плане), не горит: пятно света и резкая тень на
  столе сняты (`lamp_fix.py` + одно inpainting).
- Н3: светлые линии на ковре под столом убраны, нижняя часть ближней ножки стола снова ореховая; доски у окна —
  длинные половицы вдоль стены, без «брусчатки» (`floor_fix2.py` + одно inpainting).
- pano_qa: касания STUDY-2 — сейф 0.77, альков 0.64, терраса 0.62; STUDY-1↔STUDY-2 ΔE 0.5/0.8; «лишнее» на STUDY-2 18.
  run_tests — зелёный.
- Траты: строки 354–356: 3 inpainting по $0.079 = $0.237.
- Листы и скрипты: `builds/zone2-study-ref/r7/` (study_r7_sheet.jpg, qa/, scripts/).

### Раунд 8 (12-10) — «сделай всё как положено»: STUDY-2, правки STUDY-1, гостиная, 24 крупных плана

- A. STUDY-2 (`pan_study_n2_day.jpg`): цветок на одной точёной подставке, пятно света со стены убрано, окно и подоконник
  вычищены, карниз с латунной штангой; картина в алькове выпрямлена, вместо мусора — планка с двумя пустыми крючками;
  кляксы на ковре убраны; портьеры — расчётом (бархат со складками во всю высоту), без «шва»; сова в профиль; одна
  банкирская лампа; одно кожаное кресло; потолок без диагонального шва и ряби; края шкафов подчищены; дверь секретаря
  дорисована (перенос с STUDY-1 по геометрии).
- B. STUDY-1 (`pan_study_n1_day.jpg`), только по списку: заплатка ковра у алькова → ровный пол (её нет в блокауте),
  лишние предметы со шкафа сняты, синий клин у угла ковра убран. Значок замка — это HS-STUDY-ADJDOOR (дверь секретаря,
  yaw 295.5): данные верны, на картинке не было нарисовано двери; теперь дверь есть на обеих точках.
- C. Гостиная (`pan_liv_n1_day.jpg`): 12 видов Kontext в стиле кабинета/столовой → выравнивание → сшивка; плитка над
  камином, шкатулка, альбомы, рамка — оригинал пикселями; стеклянная дверь — матовая расчётом; дверь в салон
  (HS-LIV-SALON) возвращена с прежней росписи (иначе касание 0.10).
- D. 24 крупных плана зон hall/corr/liv/din/kit — заново, без наложений интерфейса; элементы загадок вклеены из
  оригиналов попиксельно (разница ≤ 2.5, шум JPEG). 7 крупных планов кабинета не менялись.
- Проверки: cut_cards --stale ok; pano_qa — касания все ok (SALON 0.59), швы ok; вердикт «не годно» только из-за
  «лишнего на гладком» (182, было 176 в r7) — та же причина, что и раньше. run_tests — ALL TESTS PASSED.
- Траты: строки 357–472, всего $7.38: A $1.08 · B $0.32 · C $1.79 · D $4.20.
- Листы: `builds/zone2-study-ref/r8/` (A_/B_/C_ … before_after.jpg, D_closeups_1/2.jpg, qa/).

### Раунд 9 (12-11) — QA r4: элементы загадок в стиле крупных планов

- N1. Элементы загадок переписаны в стиле своих планов, без «вклейки со свечением»; значения прежние:
  чашки 2–6 и «призрак» между полками (`cu_din_buffet`), замок буфета (`cu_din_buffet`, `cu_din_lock`),
  циферблат — эмаль под стеклом, стрелки и окошки сняты с оригинала поверх (`cu_hall_clock`), расписание
  на часах и у телефона (`cu_hall_clock`, `cu_hall_phone`), щит звонков (`cu_kit_bellboard`), банки специй
  (`cu_kit_spices`), изразцы камина (`cu_liv_fireplace`). Метод: Kontext по вырезу → выравнивание → вклейка
  по маске; знаки, стрелки, пиктограммы и крест накладываются заново с оригинала.
  Проверки: циферблат — тёмные метки IoU 0.83 (0.88 без добавленного минутного круга); расписание 6×4 → 6×4
  (часы и телефон); специи 12 банок, оттенок каждой ±1–4°; звонки — пиктограммы IoU 0.99; изразцы — метки
  IoU 0.97, крест 0.85, 4 пустых гнезда пустые; буфет — 6 мест, пустое блюдце на 4-м месте, как было.
- N2. Шкатулка: жёлтое пятно убрано; на `cu_liv_box_open` крышка открыта, внутри пусто. 4 светящиеся точки
  на крышке были заготовкой (в spec их нет), на открытой крышке их не видно.
- N3. Белый шар над камином — это слой ручного зеркальца; переписан в латунь/стекло/эбен (4 слоя зеркальца).
- N4. `cu_study_desk`: зелёная банкирская лампа с куполом, сова в профиль — как на новом STUDY-2.
- N5. `cu_din_reveal`: паспорт часов и ключ — настоящие предметы (слои того же размера и места).
- N6. Перечень цен в лавке: строку закрывает плашка реплики — это раскладка интерфейса, не рисунок; не трогал.
- Замечания: текст «Шестое блюдце пустое», а пустое место четвёртое из шести (в spec — третье); угол
  изразцовой панели внизу `cu_liv_box*` — только приглушён; зелёная полоса на полке специй слегка волнистая.
- Тесты: на HEAD data_build красный (данные зоны 3). Рецепт «три файла из b70b9ac~1» не дал зелёного
  (43 ошибки; strings_zone3_stub.yaml в b70b9ac~1 нет). Мой прогон: копия дерева `builds/wt-r9` = код b70b9ac +
  `game/data` из d90bfba + мои 11 крупных планов и 7 слоёв → run_tests: ALL TESTS PASSED (192 unit, smoke 0, smoke2 OK).
- Траты: строки 473–491, $0.76.
- Листы: `builds/zone2-study-ref/r9/` (n1_*, n2_*, n3_*, n4_*, n5_*, contact.jpg, verify.json).

### Раунд 10 (12-11) — замечания владельца к APK v13 (второй художник)
Метод тот же: сначала геометрия/форма (по глубине панорам и каркасу), потом краска; fal только для материалов
и заслонённых мест. Исходники до правок: scratchpad `r10/bak/` (панорамы, патч сейфа, 22 крупных плана).
- **Столовая (п.1).** cu_din_cards — перепроекция камеры крупного плана по карте глубины pan_din (обои, люстра,
  ковёр, шторы, тарелки — из комнаты), Fill на заслонённое, карточки рассадки — из старого кадра на места зон.
  cu_din_buffet — Kontext (обои/дерево как в комнате) + тон; cu_din_lock, cu_din_reveal — тон под комнату.
- **Остальные крупные планы зоны 2 против комнат.** Коридор (felixdoor, studydoor): бежевые обои в мелкий ромб,
  филёнчатые панели, латунные бра с абажуром — как на pan_corr. Холл: clock (панели до пояса), phone (обои ближе
  к коричневым), painting (без деревянной арки — стена с обоями), clock_tray (пол — шахматка холла вместо чёрного
  камня; лоток с предметами — исходные пиксели). Гостиная: fireplace (кремовая грудь камина, зелёные обои,
  шнур звонка перерисован в зоне), bellcord, mirror, box (мелкий оливковый дамаск как в комнате), frame (полоса
  обоев). Кабинет: alcove — перепроекция с нового n2; safe / safe_open — Kontext по материалам комнаты.
  Не менял: cu_liv_album/basket/box_open, cu_study_desk/blotter/cup/drawer/midnight (совпадают), cu_kit_ledger.
- **Кухня (п.2).** Стены — фактура штукатурки по плоскостям, темнее и теплее (правило 53); вытяжка — медный
  колпак; чайник — потемневшая медь (и в cu_kit_teapot); лампа — эмалевый подвес; доска звонков без свечения;
  лист — тень, гвоздики, объём; корзина и ведро — настоящие. Крупные планы кухни — те же стены/плитка.
- **Кабинет, STUDY-2 (п.3–4).** Вид из алькова собран заново одним изображением: единый дощатый потолок, арка,
  стена алькова, пол ёлочкой с порогом, кровать с бельём, без призрака за креслом, без светлого прямоугольника,
  карниз, ковёр — персидский (кайма + медальон) по геометрии ковра. STUDY-1: тот же ковёр (решение 42 —
  одинаково с обеих точек), малый ковёр у шкафа сохранён, старый контур ковра убран.
- **Дверь на террасу (п.5).** На новом n2 дверь открыта целиком (yaw 138.2–146.7, pitch −13.5…+3.3).
  HS-STUDY-TERRACE: якорь и pos → yaw 142.4, pitch −5.0, size 17.0. На n1 дверь не двигалась.
- **Патч сейфа STUDY-2 (п.6).** Ручки сверху видны, внутри шкатулка с поднятой крышкой; совмещён с новым n2.
- Проверки: cut_cards — 2 карточки кабинета перерезаны (остальные «нет картинки» — зона 4, панорам ещё нет);
  pano_qa --zone 2 — только швы (годно): остальное не собирается, пока blockout_zone4.gd не компилируется;
  run_tests — data/smoke/smoke2 зелёные, 5 падений unit — точки и крупные планы зоны 4 (не мои).
- Траты: строки 492–536, $1.98 (лимит $9).
- Листы до/после: `docs/art/zone2-r10/*.png`.

## Раунд 10b — доработка по замечаниям директора (кухня, cu_hall_phone, бра в алькове)
- **Кухня pan_kit_n1_day:** пол заменён процедурной старой терракотовой плиткой в мировых координатах (швы, сколы, потёртые дорожки, пятна; свет и контактные тени взяты из прежней картинки; корзины/ведро/поленья на полу сохранены маской). Стены темнее и неровные: пятна, подтёки, грязь у плитки и потолка, копоть над плитой и вокруг трубы вытяжки. Убраны светлые «призрачные» прямоугольники вокруг вытяжки (остатки блокаут-короба) и серая «тряпка» на трубе. Тёплый неровный свет: пятно от лампы над столом, края комнаты темнее. Судомойня за дверью: каменный пол темнее, жёлтые стены приглушены. Головоломки (табло звонков, объявления, специи, чайник, книга) не тронуты.
- Крупные планы кухни: cu_kit_notices, cu_kit_bellboard, cu_kit_teapot — штукатурка затемнена ×0.84 под новую стену (предметы головоломок защищены). cu_kit_spices оставлен как был (маска давала пятна).
- **cu_hall_phone:** лиловые обои переведены в тёплый коричнево-золотой тон холла (узор сохранён; табло расписания, телефон, часы не тронуты).
- **Бра в алькове:** с VP-STUDY-1 правая стена алькова (x≈13.54) не видна — она обращена от точки обзора и закрыта простенком арки (проверено по глубине: точка бра на 0.6–0.7 м дальше видимой поверхности). По решению 42 не возвращаем.
- Расход fal: $0.04 (одна Kontext-правка вытяжки, использован лишь фрагмент). Листы: docs/art/zone2-r10/kitchen_r10b.png, hall_phone_r10b.png.

## Раунд 11 — кухня VP-KIT-1 «как кабинет» (второй художник)
- **Одним кадром (flux-general + ControlNet depth/canny по каркасу кухни):** свип 1024 (сиды 4101/4102 × сила 0.55/0.68),
  затем 2048 (выдаёт 1920×960) — три прогона и доводка по увеличенному свипу. На большом размере модель почти не держит
  исходную картину даже при силе 0.35–0.5: доска объявлений превращалась в дверь, вытяжка — в бирюзовый ящик, коврик — в
  лоскутный, щит звонков исчезал. Свип 1024 держит расстановку, но слишком мягкий для 4096. В финал не пошло.
- **Что пошло в финал — правки Kontext по кадрам игрока (как в кабинете, р. 2–3):** 6 видов 90° (курсы −165, −105, −45,
  20, 75, 135, наклон −5) → Kontext («настоящая фотография служебной кухни ~1890: плитка ручной работы, неровная, разного
  тона, кракелюр; старая известковая штукатурка с копотью и пятнами; потёртое дерево, чугун, медь; ничего не двигать»).
  Каждый вид: подгонка масштаб+сдвиг, для предметов (плита, вытяжка, шкафчик, стол) — ещё и местная подгонка блоками
  (стены не гнутся), тон и свет — от прежней панорамы на низких частотах, светлые пятна и трещины штукатурки приглушены.
  Виды сведены с узкими переходами (без двоения), только на стенах/предметах кухни; пол (терракота 10b) и потолок — по
  плоскостям, прежние. Общий свет поднят: медиана 26 → 37 (гостиная 41, библиотека 46; правило 53 — темнее кабинета).
- **Загадки на месте:** щит звонков, флажок, дверь кладовой, объявления (прейскурант, сборы), специи, чайник, книга Марты,
  дверь погреба — точно из прежней панорамы по маскам каркаса (id), вокруг чайника убран второй «чайник» Kontext.
  Касания проверены наложением: `docs/art/zone2-r11/kitchen_hotspots.png` — все на своих предметах. Якоря не менялись.
- Новый декор от Kontext: низкий буфет у восточной стены (курс ~30°, между щитом и дверью погреба; касаний не закрывает).
- **Крупные планы кухни** не перерисовывались: 4 попытки Kontext (объявления, щит, специи, чайник) меняли кадр или цвет банок
  (загадка) — оставлены прежние; cu_kit_notices/bellboard/teapot возвращены к яркости р. 10 (стена панорамы снова той же яркости).
- Траты: строки 538–560, **$1.491** из $2 (итог журнала 33.709). Листы: `docs/art/zone2-r11/` (kitchen_vs_study — кадры каждые
  30°, `_down` — взгляд вниз −35°, kitchen_before_after, kitchen_hotspots). Скрипты: `builds/zone2-r11-kit/`.
- Замечено, не моё: слой `pantry_open_at_VP-KIT-1.png` (дверь кладовой после ужина) — ещё рендер каркаса, на расписанной
  кухне будет выглядеть чужим; его надо расписать поверх новой панорамы (render_patches.sh, kit painted.png).

## Раунд 12 — слой «дверь кладовой открыта» VP-KIT-1 (второй художник)
- Кит `render_patches.sh --kit` → кадр слоя 503×1241 (рамка не менялась, patch_layers.yaml тот же). В проём расписанной кухни
  вставлен каркас открытой двери → Kontext pro (2 сида, взят 11) → проём выровнен по внутренней кромке коробки (масштаб 0.785),
  яркость подогнана по плитке/наличнику, резкость сведена к плотности панорамы (÷2.2).
- Альфа — только проём (наличник, щит звонков и пол остаются из панорамы): шва нет, старый жёлтый ореол на щите убран.
  Исходник: `game/art_src/painted/patches/pantry_open_at_VP-KIT-1.png`; лист `docs/art/zone2-r12/pantry_before_after.jpg`.
- Траты: строки 561–562, **$0.08** из $0.5 (итог журнала 33.789).
