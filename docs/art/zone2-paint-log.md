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

## Раунд 1 — эталонная комната «кабинет» (VP-STUDY-1), итог

**Метод.** Болванка по spec v2.1-B (точка обзора 12.8/−51.0, сейф на северной стене, бордовый ковёр, жилые вещи: кресло с пледом, торшер, столик, комод с графином, гравюры, бра, шторы). Точный проход расстояний (16 бит) для масок. Панорама одним кадром (flux-general inpainting + ControlNet depth/canny, 2048×1024, P4 сид 2604 сила 0.75) → ×2 ESRGAN → пол и потолок процедурно, освещены по картине. Предметы — Kontext pro по крупным рендерам болванки (стол с совой, южная стена, альков, кресло) и вклейка по маскам мира. Цвет стен вклеек подогнан к панораме (перенос среднего/разброса + плавная поправка освещения), где обе картины — простая стена, оставлена стена панорамы. Стык 0/360 сшит (ΔL 0.4 по seam-проверке).
**Крупные планы** (`game/art_src/painted/cu/cu_study_*.jpg`, 1600×720): Kontext по рендерам болванки; стол и чашка — с полями кадра и подгонкой масштаба к рендеру, чтобы зоны касаний из cu_zones.yaml легли на предметы (проверено наложением).
**Итог:** $2.901 из $10. Кадры игрока (Panini 2340×1080, каждые 15°, наклоны +40/+20/0/−40, верх/низ): `builds/zone2-study-ref/contact.jpg`, лучшие — `builds/zone2-study-ref/best/`. `run_tests.sh` — зелёный.
**Остатки:** за окном летняя зелень; на стуле за столом красная ткань; на северном буфете латунные таблички; у стола несколько ящиков в панораме (в крупном плане — один); коридор за дверью придуман ИИ; потолок простой; торшер у кресла — смесь старого и нового абажура. pano_qa: «на простой поверхности» — картины/гравюры, дорисованные ИИ на стенах (декор, не запрет); касание BOOKCASE 0.19 — падает и на чистой болванке VP-STUDY-2, похоже на проверку (контуры отдельных книг).
