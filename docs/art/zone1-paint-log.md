# Зона 1 — роспись панорам и встраивание людей (бриф 38) — журнал запросов fal

Потолок **20 USD** на встраивание фигур VP-ALLEY-1 и дневные панорамы всей зоны 1 (VP-GATE-1, VP-GATE-2, VP-ALLEY-2, VP-PATH-1, VP-PIER-1, крупные планы). Метод — как в пилоте 02 (`pilot-02-log.md`): FLUX Kontext [pro] по видам каркаса + склейка `tools/pano_paint.py`; люди — модели Rodin, спрайты подгоняются под роспись `tools/sprite_match.py`. Цены и лицензии — в `pilot-02-log.md` (Kontext pro 0,04 $ / изображение, коммерческое через fal; IC-Light v2 на fal — 0,1 $ / Мп, licenseType commercial — проверен, пока не нужен).

## Запросы

| # | Время (UTC) | Модель | Что | Кол-во | ≈ $ | Итого ≈ $ | Результат |
|---|---|---|---|---|---|---|---|
| 1 | 12-02 10:19 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): VP-ALLEY-1 правка (без следов, верх башни) | 1 | 0.040 | 0.040 | ok → v5/ (1 файл.) |
| 2 | 12-02 10:19 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 0.0): VP-ALLEY-1 правка (без следов, верх башни) | 1 | 0.040 | 0.080 | ok → v6/ (1 файл.) |
| 3 | 12-02 10:19 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): VP-ALLEY-1 правка (без следов, верх башни) | 1 | 0.040 | 0.120 | ok → v7/ (1 файл.) |
| 4 | 12-02 10:19 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): VP-ALLEY-1 правка (без следов, верх башни) | 1 | 0.040 | 0.160 | ok → v10/ (1 файл.) |
| 5 | 12-02 10:19 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): VP-ALLEY-1 правка (без следов, верх башни) | 1 | 0.040 | 0.200 | ok → v11/ (1 файл.) |
| 6 | 12-02 10:20 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 18 (yaw 45.0, pitch 52.0): VP-ALLEY-1 правка (без следов, верх башни) | 1 | 0.040 | 0.240 | ok → v18/ (1 файл.) |
| 7 | 12-02 10:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): VP-ALLEY-1 земля (единый гравий) | 1 | 0.040 | 0.280 | ok → v8/ (1 файл.) |
| 8 | 12-02 10:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): VP-ALLEY-1 земля (единый гравий) | 1 | 0.040 | 0.320 | ok → v9/ (1 файл.) |
| 9 | 12-02 10:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0): VP-ALLEY-1 земля (единый гравий) | 1 | 0.040 | 0.360 | ok → v13/ (1 файл.) |
| 10 | 12-02 10:25 | `fal-ai/flux-pro/kontext/multi` | VP-ALLEY-1 вид 8: Kontext multi (образец земли/неба из росписи) | 1 | 0.040 | 0.400 | ok → v8/ (1 файл.) |
| 11 | 12-02 10:25 | `fal-ai/flux-pro/kontext/multi` | VP-ALLEY-1 вид 9: Kontext multi (образец земли/неба из росписи) | 1 | 0.040 | 0.440 | ok → v9/ (1 файл.) |
| 12 | 12-02 10:25 | `fal-ai/flux-pro/kontext/multi` | VP-ALLEY-1 вид 10: Kontext multi (образец земли/неба из росписи) | 1 | 0.040 | 0.480 | ok → v10/ (1 файл.) |
| 13 | 12-02 10:25 | `fal-ai/flux-pro/kontext/multi` | VP-ALLEY-1 вид 11: Kontext multi (образец земли/неба из росписи) | 1 | 0.040 | 0.520 | ok → v11/ (1 файл.) |
| 14 | 12-02 10:26 | `fal-ai/flux-pro/kontext/multi` | VP-ALLEY-1 вид 13: Kontext multi (образец земли/неба из росписи) | 1 | 0.040 | 0.560 | ok → v13/ (1 файл.) |
| 15 | 12-02 10:26 | `fal-ai/flux-pro/kontext/multi` | VP-ALLEY-1 вид 14: Kontext multi (образец земли/неба из росписи) | 1 | 0.040 | 0.600 | ok → v14/ (1 файл.) |
| 16 | 12-02 10:36 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): VP-ALLEY-1 земля (тёмный утоптанный грунт) | 1 | 0.040 | 0.640 | ok → v8/ (1 файл.) |
| 17 | 12-02 10:36 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): VP-ALLEY-1 земля (тёмный утоптанный грунт) | 1 | 0.040 | 0.680 | ok → v9/ (1 файл.) |
| 18 | 12-02 10:37 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0): VP-ALLEY-1 земля (тёмный утоптанный грунт) | 1 | 0.040 | 0.720 | ok → v13/ (1 файл.) |
| 19 | 12-02 11:00 | `fal-ai/iclight-v2` | VP-ALLEY-1 veronica_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 0.825 | ok → veronica_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 20 | 12-02 11:00 | `fal-ai/iclight-v2` | VP-ALLEY-1 felix_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 0.930 | ok → felix_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 21 | 12-02 11:00 | `fal-ai/iclight-v2` | VP-ALLEY-1 martha_porch@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.035 | ok → martha_porch@VP-ALLEY-1.iclight/ (1 файл.) |
| 22 | 12-02 11:00 | `fal-ai/iclight-v2` | VP-ALLEY-1 car_porch@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.140 | ok → car_porch@VP-ALLEY-1.iclight/ (1 файл.) |
| 23 | 12-02 11:01 | `fal-ai/iclight-v2` | VP-ALLEY-1 veronica_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.245 | ok → veronica_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 24 | 12-02 11:01 | `fal-ai/iclight-v2` | VP-ALLEY-1 veronica_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.350 | ok → veronica_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 25 | 12-02 11:01 | `fal-ai/iclight-v2` | VP-ALLEY-1 felix_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.455 | ok → felix_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 26 | 12-02 11:02 | `fal-ai/iclight-v2` | VP-ALLEY-1 martha_porch@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.560 | ok → martha_porch@VP-ALLEY-1.iclight/ (1 файл.) |
| 27 | 12-02 11:02 | `fal-ai/iclight-v2` | VP-ALLEY-1 car_porch@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 1.665 | ok → car_porch@VP-ALLEY-1.iclight/ (1 файл.) |
| 28 | 12-02 11:14 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0 (yaw 0.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.705 | ok → v0/ (1 файл.) |
| 29 | 12-02 11:15 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1 (yaw 45.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.745 | ok → v1/ (1 файл.) |
| 30 | 12-02 11:15 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 2 (yaw 90.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.785 | ok → v2/ (1 файл.) |
| 31 | 12-02 11:15 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 3 (yaw 135.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.825 | ok → v3/ (1 файл.) |
| 32 | 12-02 11:15 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 4 (yaw 180.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.865 | ok → v4/ (1 файл.) |
| 33 | 12-02 11:15 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.905 | ok → v5/ (1 файл.) |
| 34 | 12-02 11:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.945 | ok → v6/ (1 файл.) |
| 35 | 12-02 11:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7 (yaw 315.0, pitch 0.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 1.985 | ok → v7/ (1 файл.) |
| 36 | 12-02 11:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 8 (yaw 0.0, pitch -55.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.025 | ok → v8/ (1 файл.) |
| 37 | 12-02 11:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 9 (yaw 90.0, pitch -55.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.065 | ok → v9/ (1 файл.) |
| 38 | 12-02 11:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 10 (yaw 180.0, pitch -55.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.105 | ok → v10/ (1 файл.) |
| 39 | 12-02 11:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 11 (yaw 270.0, pitch -55.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.145 | ok → v11/ (1 файл.) |
| 40 | 12-02 11:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 13 (yaw 0.0, pitch -90.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.185 | ok → v13/ (1 файл.) |
| 41 | 12-02 11:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 14 (yaw 0.0, pitch 40.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.225 | ok → v14/ (1 файл.) |
| 42 | 12-02 11:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 15 (yaw 90.0, pitch 40.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.265 | ok → v15/ (1 файл.) |
| 43 | 12-02 11:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 16 (yaw 180.0, pitch 40.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.305 | ok → v16/ (1 файл.) |
| 44 | 12-02 11:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 17 (yaw 270.0, pitch 40.0): VP-GATE-1 K (зона 1) | 1 | 0.040 | 2.345 | ok → v17/ (1 файл.) |
| 45 | 12-02 11:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 0 (yaw 0.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.385 | ok → v0/ (1 файл.) |
| 46 | 12-02 11:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 1 (yaw 45.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.425 | ok → v1/ (1 файл.) |
| 47 | 12-02 11:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 2 (yaw 90.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.465 | ok → v2/ (1 файл.) |
| 48 | 12-02 11:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 3 (yaw 135.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.505 | ok → v3/ (1 файл.) |
| 49 | 12-02 11:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 4 (yaw 180.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.545 | ok → v4/ (1 файл.) |
| 50 | 12-02 11:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 5 (yaw 225.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.585 | ok → v5/ (1 файл.) |
| 51 | 12-02 11:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 6 (yaw 270.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.625 | ok → v6/ (1 файл.) |
| 52 | 12-02 11:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 7 (yaw 315.0, pitch 0.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.665 | ok → v7/ (1 файл.) |
| 53 | 12-02 11:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 8 (yaw 0.0, pitch -55.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.705 | ok → v8/ (1 файл.) |
| 54 | 12-02 11:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 9 (yaw 90.0, pitch -55.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.745 | ok → v9/ (1 файл.) |
| 55 | 12-02 11:20 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 10 (yaw 180.0, pitch -55.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.785 | ok → v10/ (1 файл.) |
| 56 | 12-02 11:20 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 11 (yaw 270.0, pitch -55.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.825 | ok → v11/ (1 файл.) |
| 57 | 12-02 11:20 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 12 (yaw 0.0, pitch 90.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.865 | ok → v12/ (1 файл.) |
| 58 | 12-02 11:20 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 13 (yaw 0.0, pitch -90.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.905 | ok → v13/ (1 файл.) |
| 59 | 12-02 11:20 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 14 (yaw 0.0, pitch 40.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.945 | ok → v14/ (1 файл.) |
| 60 | 12-02 11:21 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 15 (yaw 90.0, pitch 40.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 2.985 | ok → v15/ (1 файл.) |
| 61 | 12-02 11:21 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 16 (yaw 180.0, pitch 40.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 3.025 | ok → v16/ (1 файл.) |
| 62 | 12-02 11:21 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 17 (yaw 270.0, pitch 40.0): VP-GATE-2 K (зона 1) | 1 | 0.040 | 3.065 | ok → v17/ (1 файл.) |
| 63 | 12-02 11:21 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 0 (yaw 0.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.105 | ok → v0/ (1 файл.) |
| 64 | 12-02 11:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 1 (yaw 45.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.145 | ok → v1/ (1 файл.) |
| 65 | 12-02 11:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 2 (yaw 90.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.185 | ok → v2/ (1 файл.) |
| 66 | 12-02 11:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 3 (yaw 135.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.225 | ok → v3/ (1 файл.) |
| 67 | 12-02 11:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 4 (yaw 180.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.265 | ok → v4/ (1 файл.) |
| 68 | 12-02 11:22 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 5 (yaw 225.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.305 | ok → v5/ (1 файл.) |
| 69 | 12-02 11:23 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 6 (yaw 270.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.345 | ok → v6/ (1 файл.) |
| 70 | 12-02 11:23 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 7 (yaw 315.0, pitch 0.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.385 | ok → v7/ (1 файл.) |
| 71 | 12-02 11:23 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 8 (yaw 0.0, pitch -55.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.425 | ok → v8/ (1 файл.) |
| 72 | 12-02 11:23 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 9 (yaw 90.0, pitch -55.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.465 | ok → v9/ (1 файл.) |
| 73 | 12-02 11:23 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 10 (yaw 180.0, pitch -55.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.505 | ok → v10/ (1 файл.) |
| 74 | 12-02 11:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 11 (yaw 270.0, pitch -55.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.545 | ok → v11/ (1 файл.) |
| 75 | 12-02 11:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 13 (yaw 0.0, pitch -90.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.585 | ok → v13/ (1 файл.) |
| 76 | 12-02 11:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 14 (yaw 0.0, pitch 40.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.625 | ok → v14/ (1 файл.) |
| 77 | 12-02 11:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 15 (yaw 90.0, pitch 40.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.665 | ok → v15/ (1 файл.) |
| 78 | 12-02 11:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 16 (yaw 180.0, pitch 40.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.705 | ok → v16/ (1 файл.) |
| 79 | 12-02 11:25 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 17 (yaw 270.0, pitch 40.0): VP-ALLEY-2 K (зона 1) | 1 | 0.040 | 3.745 | ok → v17/ (1 файл.) |
| 80 | 12-02 11:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 0 (yaw 0.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 3.785 | ok → v0/ (1 файл.) |
| 81 | 12-02 11:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 1 (yaw 45.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 3.825 | ok → v1/ (1 файл.) |
| 82 | 12-02 11:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 2 (yaw 90.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 3.865 | ok → v2/ (1 файл.) |
| 83 | 12-02 11:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 3 (yaw 135.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 3.905 | ok → v3/ (1 файл.) |
| 84 | 12-02 11:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 4 (yaw 180.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 3.945 | ok → v4/ (1 файл.) |
| 85 | 12-02 11:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 5 (yaw 225.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 3.985 | ok → v5/ (1 файл.) |
| 86 | 12-02 11:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 6 (yaw 270.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.025 | ok → v6/ (1 файл.) |
| 87 | 12-02 11:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 7 (yaw 315.0, pitch 0.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.065 | ok → v7/ (1 файл.) |
| 88 | 12-02 11:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 8 (yaw 0.0, pitch -55.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.105 | ok → v8/ (1 файл.) |
| 89 | 12-02 11:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 9 (yaw 90.0, pitch -55.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.145 | ok → v9/ (1 файл.) |
| 90 | 12-02 11:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 10 (yaw 180.0, pitch -55.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.185 | ok → v10/ (1 файл.) |
| 91 | 12-02 11:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 11 (yaw 270.0, pitch -55.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.225 | ok → v11/ (1 файл.) |
| 92 | 12-02 11:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 13 (yaw 0.0, pitch -90.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.265 | ok → v13/ (1 файл.) |
| 93 | 12-02 11:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 14 (yaw 0.0, pitch 40.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.305 | ok → v14/ (1 файл.) |
| 94 | 12-02 11:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 15 (yaw 90.0, pitch 40.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.345 | ok → v15/ (1 файл.) |
| 95 | 12-02 11:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 16 (yaw 180.0, pitch 40.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.385 | ok → v16/ (1 файл.) |
| 96 | 12-02 11:28 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 17 (yaw 270.0, pitch 40.0): VP-PATH-1 K (зона 1) | 1 | 0.040 | 4.425 | ok → v17/ (1 файл.) |
| 97 | 12-02 11:28 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 0 (yaw 0.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.465 | ok → v0/ (1 файл.) |
| 98 | 12-02 11:28 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 1 (yaw 45.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.505 | ok → v1/ (1 файл.) |
| 99 | 12-02 11:28 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 2 (yaw 90.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.545 | ok → v2/ (1 файл.) |
| 100 | 12-02 11:28 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 3 (yaw 135.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.585 | ok → v3/ (1 файл.) |
| 101 | 12-02 11:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 4 (yaw 180.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.625 | ok → v4/ (1 файл.) |
| 102 | 12-02 11:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 5 (yaw 225.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.665 | ok → v5/ (1 файл.) |
| 103 | 12-02 11:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 6 (yaw 270.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.705 | ok → v6/ (1 файл.) |
| 104 | 12-02 11:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 7 (yaw 315.0, pitch 0.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.745 | ok → v7/ (1 файл.) |
| 105 | 12-02 11:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 8 (yaw 0.0, pitch -55.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.785 | ok → v8/ (1 файл.) |
| 106 | 12-02 11:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 9 (yaw 90.0, pitch -55.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.825 | ok → v9/ (1 файл.) |
| 107 | 12-02 11:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 10 (yaw 180.0, pitch -55.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.865 | ok → v10/ (1 файл.) |
| 108 | 12-02 11:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 11 (yaw 270.0, pitch -55.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.905 | ok → v11/ (1 файл.) |
| 109 | 12-02 11:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 13 (yaw 0.0, pitch -90.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.945 | ok → v13/ (1 файл.) |
| 110 | 12-02 11:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 14 (yaw 0.0, pitch 40.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 4.985 | ok → v14/ (1 файл.) |
| 111 | 12-02 11:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 15 (yaw 90.0, pitch 40.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 5.025 | ok → v15/ (1 файл.) |
| 112 | 12-02 11:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 16 (yaw 180.0, pitch 40.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 5.065 | ok → v16/ (1 файл.) |
| 113 | 12-02 11:31 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 17 (yaw 270.0, pitch 40.0): VP-PIER-1 K (зона 1) | 1 | 0.040 | 5.105 | ok → v17/ (1 файл.) |
| 114 | 12-02 11:45 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 3 (yaw 135.0, pitch 0.0): VP-GATE-1 K2 (без лишних домов) | 1 | 0.040 | 5.145 | ok → v3/ (1 файл.) |
| 115 | 12-02 11:45 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 4 (yaw 180.0, pitch 0.0): VP-GATE-1 K2 (без лишних домов) | 1 | 0.040 | 5.185 | ok → v4/ (1 файл.) |
| 116 | 12-02 11:45 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 0.0): VP-GATE-1 K2 (без лишних домов) | 1 | 0.040 | 5.225 | ok → v5/ (1 файл.) |
| 117 | 12-02 11:45 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 0.0): VP-GATE-1 K2 (без лишних домов) | 1 | 0.040 | 5.265 | ok → v6/ (1 файл.) |
| 118 | 12-02 11:45 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7 (yaw 315.0, pitch 0.0): VP-GATE-1 K2 (без лишних домов) | 1 | 0.040 | 5.305 | ok → v7/ (1 файл.) |
| 119 | 12-02 11:46 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 0 (yaw 0.0, pitch 0.0): VP-ALLEY-2 K2 (без лишних домов) | 1 | 0.040 | 5.345 | ok → v0/ (1 файл.) |
| 120 | 12-02 11:46 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 6 (yaw 270.0, pitch 0.0): VP-ALLEY-2 K2 (без лишних домов) | 1 | 0.040 | 5.385 | ok → v6/ (1 файл.) |
| 121 | 12-02 11:46 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 7 (yaw 315.0, pitch 0.0): VP-ALLEY-2 K2 (без лишних домов) | 1 | 0.040 | 5.425 | ok → v7/ (1 файл.) |
| 122 | 12-02 11:46 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 0 (yaw 0.0, pitch 0.0): VP-PATH-1 K2 (без лишних домов) | 1 | 0.040 | 5.465 | ok → v0/ (1 файл.) |
| 123 | 12-02 11:46 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 1 (yaw 45.0, pitch 0.0): VP-PATH-1 K2 (без лишних домов) | 1 | 0.040 | 5.505 | ok → v1/ (1 файл.) |
| 124 | 12-02 11:47 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 2 (yaw 90.0, pitch 0.0): VP-PATH-1 K2 (без лишних домов) | 1 | 0.040 | 5.545 | ok → v2/ (1 файл.) |
| 125 | 12-02 11:47 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 6 (yaw 270.0, pitch 0.0): VP-PATH-1 K2 (без лишних домов) | 1 | 0.040 | 5.585 | ok → v6/ (1 файл.) |
| 126 | 12-02 11:47 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 0 (yaw 0.0, pitch 0.0): VP-PIER-1 K2 (без лишних домов) | 1 | 0.040 | 5.625 | ok → v0/ (1 файл.) |
| 127 | 12-02 11:47 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 1 (yaw 45.0, pitch 0.0): VP-PIER-1 K2 (без лишних домов) | 1 | 0.040 | 5.665 | ok → v1/ (1 файл.) |
| 128 | 12-02 11:47 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 2 (yaw 90.0, pitch 0.0): VP-PIER-1 K2 (без лишних домов) | 1 | 0.040 | 5.705 | ok → v2/ (1 файл.) |
| 129 | 12-02 11:48 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 8 (yaw 0.0, pitch -55.0): VP-PIER-1 K2 (без лишних домов) | 1 | 0.040 | 5.745 | ok → v8/ (1 файл.) |
| 130 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-GATE-1 martha_gate@VP-GATE-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 5.850 | ok → martha_gate@VP-GATE-1.iclight/ (1 файл.) |
| 131 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-GATE-1 car_gate@VP-GATE-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 5.955 | ok → car_gate@VP-GATE-1.iclight/ (1 файл.) |
| 132 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-ALLEY-1 veronica_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.060 | ok → veronica_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 133 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-ALLEY-1 felix_fount@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.165 | ok → felix_fount@VP-ALLEY-1.iclight/ (1 файл.) |
| 134 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-ALLEY-1 martha_porch@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.270 | ok → martha_porch@VP-ALLEY-1.iclight/ (1 файл.) |
| 135 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-ALLEY-1 car_porch@VP-ALLEY-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.375 | ok → car_porch@VP-ALLEY-1.iclight/ (1 файл.) |
| 136 | 12-02 12:08 | `fal-ai/iclight-v2` | VP-ALLEY-2 veronica_fount@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.480 | ok → veronica_fount@VP-ALLEY-2.iclight/ (1 файл.) |
| 137 | 12-02 12:09 | `fal-ai/iclight-v2` | VP-ALLEY-2 felix_fount@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.585 | ok → felix_fount@VP-ALLEY-2.iclight/ (1 файл.) |
| 138 | 12-02 12:09 | `fal-ai/iclight-v2` | VP-ALLEY-2 martha_porch@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.690 | ok → martha_porch@VP-ALLEY-2.iclight/ (1 файл.) |
| 139 | 12-02 12:09 | `fal-ai/iclight-v2` | VP-ALLEY-2 car_porch@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 6.795 | ok → car_porch@VP-ALLEY-2.iclight/ (1 файл.) |
| 140 | 12-02 12:11 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 0 (yaw 0.0, pitch 0.0): VP-GATE-2 K2 (ящик для ключей) | 1 | 0.040 | 6.835 | ok → v0/ (1 файл.) |
| 141 | 12-02 12:11 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 7 (yaw 315.0, pitch 0.0): VP-GATE-2 K2 (ящик для ключей) | 1 | 0.040 | 6.875 | ok → v7/ (1 файл.) |
| 142 | 12-02 12:14 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0 (yaw 0.0, pitch 0.0): VP-GATE-1 вид 0 (точнее ворота, seed 5) | 1 | 0.040 | 6.915 | ok → v0/ (1 файл.) |
| 143 | 12-02 12:14 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0 (yaw 0.0, pitch 0.0): VP-GATE-1 вид 0 (точнее ворота, seed 9) | 1 | 0.040 | 6.955 | ok → v0/ (1 файл.) |
| 144 | 12-02 12:19 | `fal-ai/flux-pro/kontext` | Крупный план cu_gate_pillars: роспись Kontext | 1 | 0.040 | 6.995 | ok → cu_gate_pillars/ (1 файл.) |
| 145 | 12-02 12:19 | `fal-ai/flux-pro/kontext` | Крупный план cu_gate_recorder: роспись Kontext | 1 | 0.040 | 7.035 | ok → cu_gate_recorder/ (1 файл.) |
| 146 | 12-02 12:19 | `fal-ai/flux-pro/kontext` | Крупный план cu_gate_weatherrec: роспись Kontext | 1 | 0.040 | 7.075 | ok → cu_gate_weatherrec/ (1 файл.) |
| 147 | 12-02 12:20 | `fal-ai/flux-pro/kontext` | Крупный план cu_gate_keybox_open: роспись Kontext | 1 | 0.040 | 7.115 | ok → cu_gate_keybox_open/ (1 файл.) |
| 148 | 12-02 12:20 | `fal-ai/flux-pro/kontext` | Крупный план cu_alley_fountain: роспись Kontext | 1 | 0.040 | 7.155 | ok → cu_alley_fountain/ (1 файл.) |
| 149 | 12-02 12:20 | `fal-ai/flux-pro/kontext` | Крупный план cu_alley_barrel: роспись Kontext | 1 | 0.040 | 7.195 | ok → cu_alley_barrel/ (1 файл.) |
| 150 | 12-02 12:20 | `fal-ai/flux-pro/kontext` | Крупный план cu_alley_terrace: роспись Kontext | 1 | 0.040 | 7.235 | ok → cu_alley_terrace/ (1 файл.) |
| 151 | 12-02 12:20 | `fal-ai/flux-pro/kontext` | Крупный план cu_pier_scene_v14: роспись Kontext | 1 | 0.040 | 7.275 | ok → cu_pier_scene_v14/ (1 файл.) |
| 152 | 12-02 12:21 | `fal-ai/flux-pro/kontext` | Крупный план cu_gate_keybox_open: роспись Kontext (правка) | 1 | 0.040 | 7.315 | ok → r2_cu_gate_keybox_open/ (1 файл.) |
| 153 | 12-02 12:21 | `fal-ai/flux-pro/kontext` | Крупный план cu_alley_barrel: роспись Kontext (правка) | 1 | 0.040 | 7.355 | ok → r2_cu_alley_barrel/ (1 файл.) |
| 154 | 12-02 12:22 | `fal-ai/flux-pro/kontext` | Крупный план pier0: роспись Kontext (правка) | 1 | 0.040 | 7.395 | ok → r2_pier0/ (1 файл.) |
| 155 | 12-02 12:22 | `fal-ai/flux-pro/kontext` | Крупный план pier1: роспись Kontext (правка) | 1 | 0.040 | 7.435 | ok → r2_pier1/ (1 файл.) |
| 156 | 12-02 12:23 | `fal-ai/flux-pro/kontext` | cu_gate_keybox_open: убрать ключи (правка) | 1 | 0.040 | 7.475 | ok → r3_kb/ (1 файл.) |
| 157 | 12-02 12:23 | `fal-ai/flux-pro/kontext` | cu_alley_barrel: вода естественная (правка) | 1 | 0.040 | 7.515 | ok → r3_bar/ (1 файл.) |
| 158 | 12-02 12:24 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 0 (yaw 0.0, pitch 0.0): VP-PIER-1 вид 0 (спасательный круг, удочка, будка; seed 31) | 1 | 0.040 | 7.555 | ok → v0/ (1 файл.) |
| 159 | 12-02 12:25 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 0 (yaw 0.0, pitch 0.0): VP-PIER-1 вид 0 (спасательный круг, удочка, будка; seed 47) | 1 | 0.040 | 7.595 | ok → v0/ (1 файл.) |
| 160 | 12-02 12:30 | `fal-ai/iclight-v2` | VP-GATE-1 martha_gate@VP-GATE-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 7.700 | ok → martha_gate@VP-GATE-1.iclight/ (1 файл.) |
| 161 | 12-02 12:30 | `fal-ai/iclight-v2` | VP-GATE-1 car_gate@VP-GATE-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 7.805 | ok → car_gate@VP-GATE-1.iclight/ (1 файл.) |
| 162 | 12-02 12:30 | `fal-ai/iclight-v2` | VP-ALLEY-2 veronica_fount@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 7.910 | ok → veronica_fount@VP-ALLEY-2.iclight/ (1 файл.) |
| 163 | 12-02 12:30 | `fal-ai/iclight-v2` | VP-ALLEY-2 felix_fount@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 8.015 | ok → felix_fount@VP-ALLEY-2.iclight/ (1 файл.) |
| 164 | 12-02 12:31 | `fal-ai/iclight-v2` | VP-ALLEY-2 martha_porch@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 8.120 | ok → martha_porch@VP-ALLEY-2.iclight/ (1 файл.) |
| 165 | 12-02 12:31 | `fal-ai/iclight-v2` | VP-ALLEY-2 car_porch@VP-ALLEY-2: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 8.225 | ok → car_porch@VP-ALLEY-2.iclight/ (1 файл.) |
| 166 | 12-02 12:32 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 0.0): VP-GATE-1 виды 5–6 (озеро вдали) | 1 | 0.040 | 8.265 | ok → v5/ (1 файл.) |
| 167 | 12-02 12:33 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 0.0): VP-GATE-1 виды 5–6 (озеро вдали) | 1 | 0.040 | 8.305 | ok → v6/ (1 файл.) |

Итого по журналу (02.12): **≈ 8,31 $** из 20 $ (167 запросов). Счёт fal сверить в кабинете.

## Итог зоны 1 (дневные панорамы и крупные планы)
- Расписаны все 6 точек: VP-GATE-1, VP-GATE-2 (интерьер), VP-ALLEY-1, VP-ALLEY-2, VP-PATH-1, VP-PIER-1 — `game/art_src/painted/<панорама>.jpg`, параметры склейки — `game/art_src/painted/stitch.json`.
- Перерисованы по видам, где Kontext сдвинул важное: GATE-1 вид 0 (4 столба и медальоны под оверлеи GATE-01; 3 сида), GATE-1 виды 3–7 и 6 (лишние дома, пруд под машиной), GATE-2 вид 0 (ящик для ключей стал дверью), ALLEY-2 0/6/7, PATH-1 0/1/2/6, PIER-1 0/1/2/8 (лишние дома, спасательный круг и удочка на местах зон).
- Люди и машина во всех точках зоны 1 — модели Rodin + IC-Light v2 с постоянным сидом и описанием на персонажа (`characters_relight.json`) + `sprite_match.py`.
- Метки головоломок рисует движок поверх росписи: следы ALLEY-01 (`MARK-ALLEY-TRACKS`), пальто и шляпа PIER-01 (`MARK-PIER-COAT`).
- Крупные планы: 7 расписаны (`game/art_src/painted/cu/`), ключ GATE-03 перенесён на крючок росписи (`layer_rects.json`). `cu_pier_scene_v14` (поиск PIER-01) **оставлен рендером**: Kontext дважды испортил кадр (второе пальто при склейке половин, искажения) — нужен отдельный способ.
| 168 | 12-02 12:42 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 4 (yaw 180.0, pitch 0.0): VP-ALLEY-2 вид 4 (фонтан на месте, seed 61) | 1 | 0.040 | 8.345 | ok → v4/ (1 файл.) |
| 169 | 12-02 12:42 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 4 (yaw 180.0, pitch 0.0): VP-ALLEY-2 вид 4 (фонтан на месте, seed 73) | 1 | 0.040 | 8.385 | ok → v4/ (1 файл.) |
| 170 | 12-02 12:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-2 вид 4 (yaw 180.0, pitch 0.0): VP-ALLEY-2 вид 4 (img2img + depth/canny, шаг 1) | 1 | 0.079 | 8.464 | ok → v4/ (1 файл.) |
| 171 | 12-02 12:45 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 4: Kontext поверх img2img (шаг 2) | 1 | 0.040 | 8.504 | ok → paint_i4k/ (1 файл.) |
| 172 | 12-02 12:46 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-2 вид 3 (yaw 135.0, pitch 0.0): VP-ALLEY-2 вид 4 (img2img + depth/canny, шаг 1) | 1 | 0.079 | 8.583 | ok → v3/ (1 файл.) |
| 173 | 12-02 12:46 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-2 вид 5 (yaw 225.0, pitch 0.0): VP-ALLEY-2 вид 4 (img2img + depth/canny, шаг 1) | 1 | 0.079 | 8.662 | ok → v5/ (1 файл.) |
| 174 | 12-02 12:46 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 3: Kontext поверх img2img (шаг 2) | 1 | 0.040 | 8.702 | ok → paint_i3k/ (1 файл.) |
| 175 | 12-02 12:47 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 5: Kontext поверх img2img (шаг 2) | 1 | 0.040 | 8.742 | ok → paint_i5k/ (1 файл.) |
| 176 | 12-02 12:52 | `fal-ai/iclight-v2` | VP-GATE-1 martha_gate@VP-GATE-1: перелит IC-Light v2 (1 Мп) | 1 | 0.105 | 8.847 | ok → martha_gate@VP-GATE-1.iclight/ (1 файл.) |
| 177 | 12-02 12:55 | `fal-ai/flux-general/image-to-image` | VP-GATE-1 вид 0 (yaw 0.0, pitch 0.0): VP-GATE-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 8.926 | ok → v0/ (1 файл.) |
| 178 | 12-02 12:55 | `fal-ai/flux-general/image-to-image` | VP-GATE-1 вид 1 (yaw 45.0, pitch 0.0): VP-GATE-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.005 | ok → v1/ (1 файл.) |
| 179 | 12-02 12:55 | `fal-ai/flux-general/image-to-image` | VP-GATE-1 вид 7 (yaw 315.0, pitch 0.0): VP-GATE-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.084 | ok → v7/ (1 файл.) |
| 180 | 12-02 12:55 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0: два шага (2: Kontext реализм) | 1 | 0.040 | 9.124 | ok → paint_ts2_0/ (1 файл.) |
| 181 | 12-02 12:56 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1: два шага (2: Kontext реализм) | 1 | 0.040 | 9.164 | ok → paint_ts2_1/ (1 файл.) |
| 182 | 12-02 12:56 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7: два шага (2: Kontext реализм) | 1 | 0.040 | 9.204 | ok → paint_ts2_7/ (1 файл.) |
| 183 | 12-02 12:56 | `fal-ai/flux-general/image-to-image` | VP-PIER-1 вид 0 (yaw 0.0, pitch 0.0): VP-PIER-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.283 | ok → v0/ (1 файл.) |
| 184 | 12-02 12:56 | `fal-ai/flux-general/image-to-image` | VP-PIER-1 вид 1 (yaw 45.0, pitch 0.0): VP-PIER-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.362 | ok → v1/ (1 файл.) |
| 185 | 12-02 12:56 | `fal-ai/flux-general/image-to-image` | VP-PIER-1 вид 7 (yaw 315.0, pitch 0.0): VP-PIER-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.441 | ok → v7/ (1 файл.) |
| 186 | 12-02 12:57 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 0: два шага (2: Kontext реализм) | 1 | 0.040 | 9.481 | ok → paint_ts2_0/ (1 файл.) |
| 187 | 12-02 12:57 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 1: два шага (2: Kontext реализм) | 1 | 0.040 | 9.521 | ok → paint_ts2_1/ (1 файл.) |
| 188 | 12-02 12:57 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 7: два шага (2: Kontext реализм) | 1 | 0.040 | 9.561 | ok → paint_ts2_7/ (1 файл.) |
| 189 | 12-02 12:57 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7: кроны вместо «металла» (правка) | 1 | 0.040 | 9.601 | ok → paint_ts3_7/ (1 файл.) |
| 190 | 12-02 13:03 | `fal-ai/flux-general/image-to-image` | VP-PIER-1 вид 2 (yaw 90.0, pitch 0.0): VP-PIER-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.680 | ok → v2/ (1 файл.) |
| 191 | 12-02 13:03 | `fal-ai/flux-general/image-to-image` | VP-PIER-1 вид 8 (yaw 0.0, pitch -55.0): VP-PIER-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.759 | ok → v8/ (1 файл.) |
| 192 | 12-02 13:03 | `fal-ai/flux-general/image-to-image` | VP-PIER-1 вид 9 (yaw 90.0, pitch -55.0): VP-PIER-1 два шага (1: img2img+depth/canny) | 1 | 0.079 | 9.838 | ok → v9/ (1 файл.) |
| 193 | 12-02 13:03 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 2: два шага (2: Kontext реализм) | 1 | 0.040 | 9.878 | ok → paint_ts2_2/ (1 файл.) |
| 194 | 12-02 13:03 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 8: два шага (2: Kontext реализм) | 1 | 0.040 | 9.918 | ok → paint_ts2_8/ (1 файл.) |
| 195 | 12-02 13:04 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 9: два шага (2: Kontext реализм) | 1 | 0.040 | 9.958 | ok → paint_ts2_9/ (1 файл.) |
| 196 | 12-02 13:10 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 1: без лишней будки (правка) | 1 | 0.040 | 9.998 | ok → paint_ts4_1/ (1 файл.) |

## Раунд 2 (02.12): «фигуры как вклеенные»
- **Два шага для точных видов:** `flux-general/image-to-image` (0,9, depth 0,75 + canny 0,55) по рендеру каркаса → Kontext «фотореализм, ничего не двигать». Расположение — как в каркасе (медианный сдвиг краёв 0–2 px), реализм — от Kontext. Так переписаны ALLEY-2 виды 3–5 (фонтан на месте, без второго навершия и бледного пятна), GATE-1 виды 0, 1, 7 (столбы и медальоны точно под оверлеями GATE-01, без мягкого шва слева), PIER-1 виды 0, 1, 2, 7 (без размытой полосы справа).
- **Фигуры:** мягкость по детализации росписи вокруг (глубина резкости) с общей мягкостью для фигур на одном расстоянии; матовый край мягче на 1–2 px росписи, цвет за силуэтом — цвет фигуры (без тёмного контура); подсветка края светом фона сильнее; контактная тень вдоль нижнего контура (колёса, подошвы); машина на GATE-1 опущена на нарисованную дорогу (`VP-GATE-1_sprite_place.json`); Марта на GATE-1 — IC-Light слабее (0,45) + 40 % лица из 3D-рендера.
| 197 | 12-03 03:02 | `fal-ai/flux-general/image-to-image` | VP-GATE-1 пояс 360° (раунд 3, шаг 1: img2img+depth/canny, 2048) | 1 | 0.118 | 10.116 | ok → gen_base/ (1 файл.) |
| 198 | 12-03 03:02 | `fal-ai/flux-general/image-to-image` | VP-GATE-1 пояс 360° (раунд 3, шаг 1: img2img+depth/canny, 2048) | 1 | 0.118 | 10.234 | ok → gen_base/ (1 файл.) |
| 199 | 12-03 03:04 | `fal-ai/flux-pro/kontext` | VP-GATE-1 пояс: шаг 2 Kontext, плитка 1/6 (раунд 3) | 1 | 0.040 | 10.274 | ok → gen_k_0/ (1 файл.) |
| 200 | 12-03 03:04 | `fal-ai/flux-pro/kontext` | VP-GATE-1 пояс: шаг 2 Kontext, плитка 2/6 (раунд 3) | 1 | 0.040 | 10.314 | ok → gen_k_1/ (1 файл.) |
| 201 | 12-03 03:04 | `fal-ai/flux-pro/kontext` | VP-GATE-1 пояс: шаг 2 Kontext, плитка 3/6 (раунд 3) | 1 | 0.040 | 10.354 | ok → gen_k_2/ (1 файл.) |
| 202 | 12-03 03:04 | `fal-ai/flux-pro/kontext` | VP-GATE-1 пояс: шаг 2 Kontext, плитка 4/6 (раунд 3) | 1 | 0.040 | 10.394 | ok → gen_k_3/ (1 файл.) |
| 203 | 12-03 03:05 | `fal-ai/flux-pro/kontext` | VP-GATE-1 пояс: шаг 2 Kontext, плитка 5/6 (раунд 3) | 1 | 0.040 | 10.434 | ok → gen_k_4/ (1 файл.) |
| 204 | 12-03 03:05 | `fal-ai/flux-pro/kontext` | VP-GATE-1 пояс: шаг 2 Kontext, плитка 6/6 (раунд 3) | 1 | 0.040 | 10.474 | ok → gen_k_5/ (1 файл.) |
| 205 | 12-03 03:07 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1 (yaw 45.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.514 | ok → v1/ (1 файл.) |
| 206 | 12-03 03:07 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7 (yaw 315.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.554 | ok → v7/ (1 файл.) |
| 207 | 12-03 03:08 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 2 (yaw 90.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.594 | ok → v2/ (1 файл.) |
| 208 | 12-03 03:08 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.634 | ok → v6/ (1 файл.) |
| 209 | 12-03 03:08 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 3 (yaw 135.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.674 | ok → v3/ (1 файл.) |
| 210 | 12-03 03:08 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.714 | ok → v5/ (1 файл.) |
| 211 | 12-03 03:09 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 4 (yaw 180.0, pitch 0.0): раунд 3, по порядку | 1 | 0.040 | 10.754 | ok → v4/ (1 файл.) |
| 212 | 12-03 03:09 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 8 (yaw 0.0, pitch -55.0): раунд 3, по порядку | 1 | 0.040 | 10.794 | ok → v8/ (1 файл.) |
| 213 | 12-03 03:09 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 9 (yaw 90.0, pitch -55.0): раунд 3, по порядку | 1 | 0.040 | 10.834 | ok → v9/ (1 файл.) |
| 214 | 12-03 03:10 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 11 (yaw 270.0, pitch -55.0): раунд 3, по порядку | 1 | 0.040 | 10.874 | ok → v11/ (1 файл.) |
| 215 | 12-03 03:11 | `fal-ai/flux-general/inpainting` | VP-GATE-1 вид 1 (yaw 45.0, pitch 0.0): раунд 3, дорисовка маской | 1 | 0.079 | 10.953 | ok → v1/ (1 файл.) |
| 216 | 12-03 03:11 | `fal-ai/flux-general/inpainting` | VP-GATE-1 вид 2 (yaw 90.0, pitch 0.0): раунд 3, дорисовка маской | 1 | 0.079 | 11.032 | ok → v2/ (1 файл.) |
| 217 | 12-03 03:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.072 | ok → v0/ (1 файл.) |
| 218 | 12-03 03:16 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.112 | ok → v1/ (1 файл.) |
| 219 | 12-03 03:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.152 | ok → v1/ (1 файл.) |
| 220 | 12-03 03:17 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.192 | ok → v7/ (1 файл.) |
| 221 | 12-03 03:18 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.232 | ok → v2/ (1 файл.) |
| 222 | 12-03 03:18 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.272 | ok → v6/ (1 файл.) |
| 223 | 12-03 03:18 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.312 | ok → v3/ (1 файл.) |
| 224 | 12-03 03:19 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.352 | ok → v5/ (1 файл.) |
| 225 | 12-03 03:19 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.392 | ok → v4/ (1 файл.) |
| 226 | 12-03 03:20 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.432 | ok → v0/ (1 файл.) |
| 227 | 12-03 03:22 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.472 | ok → v1/ (1 файл.) |
| 228 | 12-03 03:23 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.512 | ok → v2/ (1 файл.) |
| 229 | 12-03 03:24 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.552 | ok → v3/ (1 файл.) |
| 230 | 12-03 03:26 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.592 | ok → v4/ (1 файл.) |
| 231 | 12-03 03:27 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.632 | ok → v7/ (1 файл.) |
| 232 | 12-03 03:28 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.672 | ok → v6/ (1 файл.) |
| 233 | 12-03 03:29 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.712 | ok → v5/ (1 файл.) |
| 234 | 12-03 03:31 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.752 | ok → v0/ (1 файл.) |
| 235 | 12-03 03:32 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.792 | ok → v1/ (1 файл.) |
| 236 | 12-03 03:33 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.832 | ok → v2/ (1 файл.) |
| 237 | 12-03 03:34 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.872 | ok → v3/ (1 файл.) |
| 238 | 12-03 03:35 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.912 | ok → v4/ (1 файл.) |
| 239 | 12-03 03:37 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.952 | ok → v7/ (1 файл.) |
| 240 | 12-03 03:38 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 11.992 | ok → v6/ (1 файл.) |
| 241 | 12-03 03:39 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.032 | ok → v5/ (1 файл.) |
| 242 | 12-03 03:41 | `fal-ai/flux-pro/kontext` | VP-GATE-1: правка «без второго фронтона у сторожки» (yaw 57, pitch 4, fov 44) | 1 | 0.040 | 12.072 | ok → k/ (1 файл.) |
| 243 | 12-03 03:42 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 8 (yaw 45.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.112 | ok → v8/ (1 файл.) |
| 244 | 12-03 03:43 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 9 (yaw 135.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.152 | ok → v9/ (1 файл.) |
| 245 | 12-03 03:45 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 10 (yaw 225.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.192 | ok → v10/ (1 файл.) |
| 246 | 12-03 03:46 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 11 (yaw 315.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.232 | ok → v11/ (1 файл.) |
| 247 | 12-03 03:48 | `fal-ai/flux-pro/kontext` | VP-GATE-1 вид 13 (yaw 0.0, pitch -90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.272 | ok → v13/ (1 файл.) |
| 248 | 12-03 03:50 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.312 | ok → v0/ (1 файл.) |
| 249 | 12-03 03:52 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.352 | ok → v1/ (1 файл.) |
| 250 | 12-03 03:52 | `fal-ai/flux-pro/kontext` | портрет для диалога: martha (рендер модели → Kontext) | 1 | 0.040 | 12.392 | ok → gen_martha/ (1 файл.) |
| 251 | 12-03 03:53 | `fal-ai/flux-pro/kontext` | портрет для диалога: veronica (рендер модели → Kontext) | 1 | 0.040 | 12.432 | ok → gen_veronica/ (1 файл.) |
| 252 | 12-03 03:53 | `fal-ai/flux-pro/kontext` | портрет для диалога: felix (рендер модели → Kontext) | 1 | 0.040 | 12.472 | ok → gen_felix/ (1 файл.) |
| 253 | 12-03 03:53 | `fal-ai/flux-pro/kontext/multi` | портрет для диалога: clara (рендер модели → Kontext) | 1 | 0.040 | 12.512 | ошибка результата HTTP 422 |
| 254 | 12-03 03:53 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.552 | ok → v2/ (1 файл.) |
| 255 | 12-03 03:53 | `fal-ai/flux-pro/kontext/multi` | портрет для диалога: clara (рендер модели → Kontext) | 1 | 0.040 | 12.592 | ok → gen_clara/ (1 файл.) |
| 256 | 12-03 03:55 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.632 | ok → v3/ (1 файл.) |
| 257 | 12-03 03:55 | `fal-ai/birefnet/v2` | портрет martha: вырезать фон (BiRefNet) | 1 | 0.002 | 12.634 | ok → matte_martha/ (1 файл.) |
| 258 | 12-03 03:55 | `fal-ai/birefnet/v2` | портрет veronica: вырезать фон (BiRefNet) | 1 | 0.002 | 12.636 | ok → matte_veronica/ (1 файл.) |
| 259 | 12-03 03:55 | `fal-ai/birefnet/v2` | портрет felix: вырезать фон (BiRefNet) | 1 | 0.002 | 12.638 | ok → matte_felix/ (1 файл.) |
| 260 | 12-03 03:55 | `fal-ai/birefnet/v2` | портрет clara: вырезать фон (BiRefNet) | 1 | 0.002 | 12.640 | ok → matte_clara/ (1 файл.) |
| 261 | 12-03 03:56 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.680 | ok → v4/ (1 файл.) |
| 262 | 12-03 03:57 | `fal-ai/flux-pro/kontext` | предмет item_owl: рендер → фото (Kontext) | 1 | 0.040 | 12.720 | ok → gen_item_owl/ (1 файл.) |
| 263 | 12-03 03:57 | `fal-ai/birefnet/v2` | предмет item_owl: вырезать фон (BiRefNet) | 1 | 0.002 | 12.722 | ok → matte_item_owl/ (1 файл.) |
| 264 | 12-03 03:57 | `fal-ai/flux-pro/kontext` | предмет doc_ticket: рендер → фото (Kontext) | 1 | 0.040 | 12.762 | ok → gen_doc_ticket/ (1 файл.) |
| 265 | 12-03 03:57 | `fal-ai/birefnet/v2` | предмет doc_ticket: вырезать фон (BiRefNet) | 1 | 0.002 | 12.764 | ok → matte_doc_ticket/ (1 файл.) |
| 266 | 12-03 03:57 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 12.804 | ok → v7/ (1 файл.) |
| 267 | 12-03 03:57 | `fal-ai/flux-pro/kontext` | предмет item_glasses: рендер → фото (Kontext) | 1 | 0.040 | 12.844 | ok → gen_item_glasses/ (1 файл.) |
| 268 | 12-03 03:57 | `fal-ai/birefnet/v2` | предмет item_glasses: вырезать фон (BiRefNet) | 1 | 0.002 | 12.846 | ok → matte_item_glasses/ (1 файл.) |
| 269 | 12-03 03:57 | `fal-ai/flux-pro/kontext` | предмет item_study_key: рендер → фото (Kontext) | 1 | 0.040 | 12.886 | ok → gen_item_study_key/ (1 файл.) |
| 270 | 12-03 03:57 | `fal-ai/birefnet/v2` | предмет item_study_key: вырезать фон (BiRefNet) | 1 | 0.002 | 12.888 | ok → matte_item_study_key/ (1 файл.) |
| 271 | 12-03 03:58 | `fal-ai/flux-pro/kontext` | предмет doc_ticket: рендер → фото (Kontext) | 1 | 0.040 | 12.928 | ok → gen_doc_ticket/ (1 файл.) |
| 272 | 12-03 03:58 | `fal-ai/birefnet/v2` | предмет doc_ticket: вырезать фон (BiRefNet) | 1 | 0.002 | 12.930 | ok → matte_doc_ticket/ (1 файл.) |
| 273 | 12-03 03:58 | `fal-ai/flux-pro/kontext` | предмет doc_ticket: рендер → фото (Kontext) | 1 | 0.040 | 12.970 | ok → gen_doc_ticket/ (1 файл.) |
| 274 | 12-03 03:58 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.010 | ok → v6/ (1 файл.) |
| 275 | 12-03 03:58 | `fal-ai/birefnet/v2` | предмет doc_ticket: вырезать фон (BiRefNet) | 1 | 0.002 | 13.012 | ok → matte_doc_ticket/ (1 файл.) |
| 276 | 12-03 03:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.052 | ok → v5/ (1 файл.) |
| 277 | 12-03 04:00 | `fal-ai/flux-pro/kontext` | Крупный план cu_pier_scene_v14 (PIER-01): роспись Kontext, раунд 3 (поля до 21:9) | 1 | 0.040 | 13.092 | ok → k1/ (1 файл.) |
| 278 | 12-03 04:00 | `fal-ai/flux-pro/kontext` | cu_pier_scene_v14: предмет «coat» (раунд 3) | 1 | 0.040 | 13.132 | ok → k_coat/ (1 файл.) |
| 279 | 12-03 04:01 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 8 (yaw 45.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.172 | ok → v8/ (1 файл.) |
| 280 | 12-03 04:01 | `fal-ai/flux-pro/kontext` | cu_pier_scene_v14: предмет «oilskin» (раунд 3) | 1 | 0.040 | 13.212 | ok → k_oilskin/ (1 файл.) |
| 281 | 12-03 04:01 | `fal-ai/flux-pro/kontext` | cu_pier_scene_v14: предмет «lamp_bucket» (раунд 3) | 1 | 0.040 | 13.252 | ok → k_lamp_bucket/ (1 файл.) |
| 282 | 12-03 04:01 | `fal-ai/flux-pro/kontext` | cu_pier_scene_v14: предмет «souwester» (раунд 3) | 1 | 0.040 | 13.292 | ok → k_souwester/ (1 файл.) |
| 283 | 12-03 04:01 | `fal-ai/flux-pro/kontext` | cu_pier_scene_v14: предмет «leaves» (раунд 3) | 1 | 0.040 | 13.332 | ok → k_leaves/ (1 файл.) |
| 284 | 12-03 04:02 | `fal-ai/flux-general/inpainting` | cu_pier_scene_v14: предмет «coat» (раунд 3, дорисовка маской) | 1 | 0.088 | 13.420 | ok → i_coat/ (1 файл.) |
| 285 | 12-03 04:02 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 9 (yaw 135.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.460 | ok → v9/ (1 файл.) |
| 286 | 12-03 04:02 | `fal-ai/flux-general/inpainting` | cu_pier_scene_v14: предмет «souwester» (раунд 3, дорисовка маской) | 1 | 0.019 | 13.479 | ok → i_souwester/ (1 файл.) |
| 287 | 12-03 04:02 | `fal-ai/flux-general/inpainting` | cu_pier_scene_v14: предмет «puddle_l» (раунд 3, дорисовка маской) | 1 | 0.034 | 13.513 | ok → i_puddle_l/ (1 файл.) |
| 288 | 12-03 04:02 | `fal-ai/flux-general/inpainting` | cu_pier_scene_v14: предмет «puddle_r» (раунд 3, дорисовка маской) | 1 | 0.042 | 13.555 | ok → i_puddle_r/ (1 файл.) |
| 289 | 12-03 04:04 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 10 (yaw 225.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.595 | ok → v10/ (1 файл.) |
| 290 | 12-03 04:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 11 (yaw 315.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.635 | ok → v11/ (1 файл.) |
| 291 | 12-03 04:07 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.675 | ok → v13/ (1 файл.) |
| 292 | 12-03 04:09 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.715 | ok → v0/ (1 файл.) |
| 293 | 12-03 04:09 | `fal-ai/flux-pro/kontext` | знак «owl» резьбой в камне (prominent) | 1 | 0.040 | 13.755 | ok → owl_prominent/ (1 файл.) |
| 294 | 12-03 04:09 | `fal-ai/flux-pro/kontext` | знак «owl» резьбой в камне (standard) | 1 | 0.040 | 13.795 | ok → owl_standard/ (1 файл.) |
| 295 | 12-03 04:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 13.835 | ok → v1/ (1 файл.) |
| 296 | 12-03 04:10 | `fal-ai/flux-pro/kontext` | знак «key» резьбой в камне (prominent) | 1 | 0.040 | 13.875 | ok → key_prominent/ (1 файл.) |
| 297 | 12-03 04:10 | `fal-ai/flux-pro/kontext` | знак «key» резьбой в камне (standard) | 1 | 0.040 | 13.915 | ok → key_standard/ (1 файл.) |
| 298 | 12-03 04:10 | `fal-ai/flux-pro/kontext` | знак «gear» резьбой в камне (prominent) | 1 | 0.040 | 13.955 | ok → gear_prominent/ (1 файл.) |
| 299 | 12-03 04:11 | `fal-ai/flux-pro/kontext` | знак «gear» резьбой в камне (standard) | 1 | 0.040 | 13.995 | ok → gear_standard/ (1 файл.) |
| 300 | 12-03 04:11 | `fal-ai/flux-pro/kontext` | знак «moon» резьбой в камне (prominent) | 1 | 0.040 | 14.035 | ok → moon_prominent/ (1 файл.) |
| 301 | 12-03 04:11 | `fal-ai/flux-pro/kontext` | знак «moon» резьбой в камне (standard) | 1 | 0.040 | 14.075 | ok → moon_standard/ (1 файл.) |
| 302 | 12-03 04:11 | `fal-ai/flux-pro/kontext` | знак «lantern» резьбой в камне (prominent) | 1 | 0.040 | 14.115 | ok → lantern_prominent/ (1 файл.) |
| 303 | 12-03 04:11 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.155 | ok → v2/ (1 файл.) |
| 304 | 12-03 04:11 | `fal-ai/flux-pro/kontext` | знак «lantern» резьбой в камне (standard) | 1 | 0.040 | 14.195 | ok → lantern_standard/ (1 файл.) |
| 305 | 12-03 04:12 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.235 | ok → v3/ (1 файл.) |
| 306 | 12-03 04:13 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.275 | ok → v4/ (1 файл.) |
| 307 | 12-03 04:15 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.315 | ok → v7/ (1 файл.) |
| 308 | 12-03 04:16 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.355 | ok → v6/ (1 файл.) |
| 309 | 12-03 04:17 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.395 | ok → v5/ (1 файл.) |
| 310 | 12-03 04:17 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1: правка «верх башни целиком» (yaw 46, pitch 34, fov 62) | 1 | 0.040 | 14.435 | ok → k/ (1 файл.) |
| 311 | 12-03 04:18 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 8 (yaw 45.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.475 | ok → v8/ (1 файл.) |
| 312 | 12-03 04:19 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1: правка «верх башни целиком» (yaw 46, pitch 40, fov 64) | 1 | 0.040 | 14.515 | ok → k/ (1 файл.) |
| 313 | 12-03 04:20 | `fal-ai/flux-pro/kontext` | слой IT-STUDY-KEY на крупном плане ящика: ключ с биркой (Kontext) | 1 | 0.040 | 14.555 | ok → k/ (1 файл.) |
| 314 | 12-03 04:20 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 9 (yaw 135.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.595 | ok → v9/ (1 файл.) |
| 315 | 12-03 04:21 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.635 | ok → v0/ (1 файл.) |
| 316 | 12-03 04:21 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 10 (yaw 225.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.675 | ok → v10/ (1 файл.) |
| 317 | 12-03 04:22 | `fal-ai/flux-pro/kontext` | основание совы (вид снизу) для экрана осмотра: дерево (Kontext) | 1 | 0.040 | 14.715 | ok → k/ (1 файл.) |
| 318 | 12-03 04:22 | `fal-ai/birefnet/v2` | основание совы: вырезать фон (BiRefNet) | 1 | 0.002 | 14.717 | ok → m/ (1 файл.) |
| 319 | 12-03 04:22 | `fal-ai/flux-pro/kontext` | чаша крупно: каменная стенка (фон под шкалу, Kontext) | 1 | 0.040 | 14.757 | ok → k/ (1 файл.) |
| 320 | 12-03 04:22 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.797 | ok → v1/ (1 файл.) |
| 321 | 12-03 04:23 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 11 (yaw 315.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.837 | ok → v11/ (1 файл.) |
| 322 | 12-03 04:23 | `fal-ai/flux-pro/kontext` | слой MARK-PIER-COAT на VP-PIER-1: пальто и шляпа на мостках (Kontext) | 1 | 0.040 | 14.877 | ok → k/ (1 файл.) |
| 323 | 12-03 04:23 | `fal-ai/birefnet/v2` | пальто на мостках: вырезать (BiRefNet) | 1 | 0.002 | 14.879 | ok → m/ (1 файл.) |
| 324 | 12-03 04:24 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.919 | ok → v2/ (1 файл.) |
| 325 | 12-03 04:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 13 (yaw 0.0, pitch -90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.959 | ok → v13/ (1 файл.) |
| 326 | 12-03 04:25 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 14.999 | ok → v3/ (1 файл.) |
| 327 | 12-03 04:25 | `fal-ai/flux-pro/kontext` | ложная чаша-поилка (сложный уровень) на крупном плане фонтана (Kontext) | 1 | 0.040 | 15.039 | ok → k/ (1 файл.) |
| 328 | 12-03 04:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.079 | ok → v0/ (1 файл.) |
| 329 | 12-03 04:26 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.119 | ok → v4/ (1 файл.) |
| 330 | 12-03 04:27 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «без сарая у пруда» (yaw 34, pitch -3, fov 40) | 1 | 0.040 | 15.159 | ok → k/ (1 файл.) |
| 331 | 12-03 04:27 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «пятно в небе у дерева» (yaw 330, pitch 18, fov 50) | 1 | 0.040 | 15.199 | ok → k/ (1 файл.) |
| 332 | 12-03 04:27 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.239 | ok → v7/ (1 файл.) |
| 333 | 12-03 04:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.279 | ok → v1/ (1 файл.) |
| 334 | 12-03 04:28 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.319 | ok → v6/ (1 файл.) |
| 335 | 12-03 04:28 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.359 | ok → v2/ (1 файл.) |
| 336 | 12-03 04:30 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.399 | ok → v3/ (1 файл.) |
| 337 | 12-03 04:30 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.439 | ok → v5/ (1 файл.) |
| 338 | 12-03 04:31 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.479 | ok → v4/ (1 файл.) |
| 339 | 12-03 04:31 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 14 (yaw 45.0, pitch 55.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.519 | ok → v14/ (1 файл.) |
| 340 | 12-03 04:32 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.559 | ok → v7/ (1 файл.) |
| 341 | 12-03 04:33 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 15 (yaw 135.0, pitch 55.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.599 | ok → v15/ (1 файл.) |
| 342 | 12-03 04:33 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.639 | ok → v6/ (1 файл.) |
| 343 | 12-03 04:34 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 16 (yaw 225.0, pitch 55.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.679 | ok → v16/ (1 файл.) |
| 344 | 12-03 04:34 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.719 | ok → v5/ (1 файл.) |
| 345 | 12-03 04:36 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 17 (yaw 315.0, pitch 55.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.759 | ok → v17/ (1 файл.) |
| 346 | 12-03 04:36 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 8 (yaw 45.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.799 | ok → v8/ (1 файл.) |
| 347 | 12-03 04:37 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 18 (yaw 0.0, pitch 90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.839 | ok → v18/ (1 файл.) |
| 348 | 12-03 04:37 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 9 (yaw 135.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.879 | ok → v9/ (1 файл.) |
| 349 | 12-03 04:39 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 8 (yaw 45.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.919 | ok → v8/ (1 файл.) |
| 350 | 12-03 04:39 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 10 (yaw 225.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.959 | ok → v10/ (1 файл.) |
| 351 | 12-03 04:40 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 9 (yaw 135.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 15.999 | ok → v9/ (1 файл.) |
| 352 | 12-03 04:40 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 11 (yaw 315.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.039 | ok → v11/ (1 файл.) |
| 353 | 12-03 04:42 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 10 (yaw 225.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.079 | ok → v10/ (1 файл.) |
| 354 | 12-03 04:42 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 13 (yaw 0.0, pitch -90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.119 | ok → v13/ (1 файл.) |
| 355 | 12-03 04:43 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 11 (yaw 315.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.159 | ok → v11/ (1 файл.) |
| 356 | 12-03 04:44 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 0 (yaw 0.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.199 | ok → v0/ (1 файл.) |
| 357 | 12-03 04:45 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид 13 (yaw 0.0, pitch -90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.239 | ok → v13/ (1 файл.) |
| 358 | 12-03 04:45 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 1 (yaw 45.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.279 | ok → v1/ (1 файл.) |
| 359 | 12-03 04:46 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 2 (yaw 90.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.319 | ok → v2/ (1 файл.) |
| 360 | 12-03 04:47 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 3 (yaw 135.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.359 | ok → v3/ (1 файл.) |
| 361 | 12-03 04:48 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «размытое пятно у стола с самописцами» (yaw 100, pitch -22, fov 64) | 1 | 0.040 | 16.399 | ok → k/ (1 файл.) |
| 362 | 12-03 04:48 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 4 (yaw 180.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.439 | ok → v4/ (1 файл.) |
| 363 | 12-03 04:50 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 7 (yaw 315.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.479 | ok → v7/ (1 файл.) |
| 364 | 12-03 04:51 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 6 (yaw 270.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.519 | ok → v6/ (1 файл.) |
| 365 | 12-03 04:52 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 5 (yaw 225.0, pitch 8.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.559 | ok → v5/ (1 файл.) |
| 366 | 12-03 04:53 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 8 (yaw 45.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.599 | ok → v8/ (1 файл.) |
| 367 | 12-03 04:55 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 9 (yaw 135.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.639 | ok → v9/ (1 файл.) |
| 368 | 12-03 04:57 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 10 (yaw 225.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.679 | ok → v10/ (1 файл.) |
| 369 | 12-03 04:58 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 11 (yaw 315.0, pitch -62.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.719 | ok → v11/ (1 файл.) |
| 370 | 12-03 05:00 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид 13 (yaw 0.0, pitch -90.0, fov 100.0): раунд 3, чистка по порядку | 1 | 0.040 | 16.759 | ok → v13/ (1 файл.) |
| 371 | 12-03 05:27 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «дерево из чаши фонтана → каменная сова (раунд 3)» (yaw 158, pitch 8, fov 40) | 1 | 0.040 | 16.799 | ok → k/ (1 файл.) |
| 372 | 12-03 05:27 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «шов у пруда и куста (раунд 3)» (yaw 46, pitch -2, fov 40) | 1 | 0.040 | 16.839 | ok → k/ (1 файл.) |
| 373 | 12-03 05:30 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «листва на крыше без дерева (раунд 3)» (yaw 67, pitch 30, fov 34) | 1 | 0.040 | 16.879 | ok → k/ (1 файл.) |
| 374 | 12-03 05:47 | `fal-ai/flux-pro/kontext/text-to-image` | чаша крупно: гранит стенки (текстура, раунд 4 B) | 1 | 0.040 | 16.919 | ok → granite/ (1 файл.) |
| 375 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | билет: старый картон (текстура, раунд 4 B) | 1 | 0.040 | 16.959 | пусто |
| 376 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | вступление S3: стол под донцем (раунд 4 B) | 1 | 0.040 | 16.999 | ok → desk/ (1 файл.) |
| 377 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | вступление S1: контора (раунд 4 B) | 1 | 0.040 | 17.039 | ok → s1/ (1 файл.) |
| 378 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | вступление S2: письмо (раунд 4 B) | 1 | 0.040 | 17.079 | ok → s2/ (1 файл.) |
| 379 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | вступление S4: купе (раунд 4 B) | 1 | 0.040 | 17.119 | ok → s4/ (1 файл.) |
| 380 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | вступление S5: перрон в тумане (раунд 4 B) | 1 | 0.040 | 17.159 | ok → s5/ (1 файл.) |
| 381 | 12-03 05:48 | `fal-ai/flux-pro/kontext/text-to-image` | чаша крупно: гранит стенки (текстура, раунд 4 B) | 1 | 0.040 | 17.199 | ok → granite2/ (1 файл.) |
| 382 | 12-03 05:49 | `fal-ai/flux-pro/kontext/text-to-image` | билет: старый картон (текстура, раунд 4 B) | 1 | 0.040 | 17.239 | ok → paper2/ (1 файл.) |
| 383 | 12-03 05:49 | `fal-ai/flux-pro/kontext` | вступление S4: убрать дефекты (вторая сова, номер на табличке) | 1 | 0.040 | 17.279 | ok → s4_fix/ (1 файл.) |
| 384 | 12-03 05:49 | `fal-ai/flux-pro/kontext` | вступление S5: убрать дефекты (современная жёлтая разметка перрона) | 1 | 0.040 | 17.319 | ok → s5_fix/ (1 файл.) |
| 385 | 12-03 05:50 | `fal-ai/flux-pro/kontext` | вступление S5: убрать дефекты (современная жёлтая разметка перрона) | 1 | 0.040 | 17.359 | ok → s5_fix2/ (1 файл.) |
| 386 | 12-03 05:50 | `fal-ai/flux-pro/kontext` | вступление S4: убрать дефекты (вторая сова, номер на табличке) | 1 | 0.040 | 17.399 | ok → s4_fix2/ (1 файл.) |
| 387 | 12-03 07:03 | `fal-ai/flux-pro/kontext/text-to-image` | GATE-01: латунная пластина замка (текстура, раунд 5 B) | 1 | 0.040 | 17.439 | ok → brass/ (1 файл.) |
| 388 | 12-03 07:03 | `fal-ai/flux-pro/kontext/text-to-image` | GATE-03: дуб ящика (текстура, раунд 5 B) | 1 | 0.040 | 17.479 | ok → oak/ (1 файл.) |
| 389 | 12-03 07:03 | `fal-ai/flux-pro/kontext/text-to-image` | GATE-03: пустой циферблат (текстура, раунд 5 B) | 1 | 0.040 | 17.519 | ok → dial/ (1 файл.) |
| 390 | 12-03 07:03 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: мокрый мелкий гравий дорожки (текстура, раунд 5 B) | 1 | 0.040 | 17.559 | ok → gravel/ (1 файл.) |
| 391 | 12-03 07:04 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: газон у дорожки (текстура, раунд 5 B) | 1 | 0.040 | 17.599 | ok → grass/ (1 файл.) |
| 392 | 12-03 07:04 | `fal-ai/flux-pro/kontext/text-to-image` | чаша крупно: стенка гранитной чаши (текстура, раунд 5 B) | 1 | 0.040 | 17.639 | ok → wall/ (1 файл.) |
| 393 | 12-03 07:04 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: мокрый мелкий гравий дорожки (текстура, раунд 5 B) | 1 | 0.040 | 17.679 | ok → gravel2/ (1 файл.) |
| 394 | 12-03 07:04 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: газон у дорожки (текстура, раунд 5 B) | 1 | 0.040 | 17.719 | ok → grass2/ (1 файл.) |
| 395 | 12-03 07:10 | `fal-ai/flux-pro/kontext` | ALLEY-01: убрать дефекты текстуры земли (тёмные пятна, листья) | 1 | 0.040 | 17.759 | ok → gravel_fix/ (1 файл.) |
| 396 | 12-03 07:19 | `fal-ai/flux-pro/kontext` | VP-PIER-1: правка «убрать дерево в воде» (yaw 24.8, pitch 14, fov 64), раунд 5 | 1 | 0.040 | 17.799 | ok → k/ (1 файл.) |
| 397 | 12-03 07:23 | `fal-ai/flux-pro/kontext` | VP-PIER-1: правка «ровный свет на горе, без полосы» (yaw 50, pitch 14, fov 56), раунд 5 | 1 | 0.040 | 17.839 | ok → k/ (1 файл.) |
| 398 | 12-03 07:33 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «окно: без серого пятна, живой вид» (yaw 54, pitch 5, fov 50), раунд 5 | 1 | 0.040 | 17.879 | ok → k/ (1 файл.) |
| 399 | 12-03 07:33 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «стык штукатурки и кирпича, без размытых лучей» (yaw 22, pitch 6, fov 64), раунд 5 | 1 | 0.040 | 17.919 | ok → k/ (1 файл.) |
| 400 | 12-03 07:34 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «пол: без белой дымки, без круглой заплатки» (yaw 0, pitch -70, fov 100), раунд 5 | 1 | 0.040 | 17.959 | ok → k/ (1 файл.) |
| 401 | 12-03 07:35 | `fal-ai/flux-pro/kontext` | VP-GATE-1: правка «гравий под ногами резкий, без лиловых пятен» (yaw 0, pitch -62, fov 95), раунд 5 | 1 | 0.040 | 17.999 | ok → k/ (1 файл.) |
| 402 | 12-03 07:36 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «ровная резкость на стыке, без тёмной полосы на дорожке» (yaw 230, pitch -2, fov 62), раунд 5 | 1 | 0.040 | 18.039 | ok → k/ (1 файл.) |
| 403 | 12-03 07:37 | `fal-ai/flux-pro/kontext` | VP-PATH-1: правка «без листвы на коньке крыши и белого кольца на башне» (yaw 172, pitch 30, fov 50), раунд 5 | 1 | 0.040 | 18.079 | ok → k/ (1 файл.) |
| 404 | 12-03 07:43 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «второй стык штукатурки и кирпича (запад)» (yaw 282, pitch 4, fov 70), раунд 5 | 1 | 0.040 | 18.119 | ok → k/ (1 файл.) |
| 405 | 12-03 07:45 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: тропа через газон, вид сверху (подложка, раунд 5b B) | 1 | 0.040 | 18.159 | ok → pathfull/ (1 файл.) |
| 406 | 12-03 07:45 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: мокрая земля тропы (текстура, раунд 5b B) | 1 | 0.040 | 18.199 | ok → mud/ (1 файл.) |
| 407 | 12-03 07:45 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: мокрая гравийная аллея (текстура, раунд 5b B) | 1 | 0.040 | 18.239 | ok → drive/ (1 файл.) |
| 408 | 12-03 07:46 | `fal-ai/flux-pro/kontext/text-to-image` | ALLEY-01: газон с опавшими листьями (текстура, раунд 5b B) | 1 | 0.040 | 18.279 | ok → lawn/ (1 файл.) |
| 409 | 12-03 07:47 | `fal-ai/flux-pro/kontext` | ALLEY-01: убрать дефекты подложки (швы, пузырчатая грязь), раунд 5b B | 1 | 0.040 | 18.319 | ok → ground_fix/ (1 файл.) |
| 410 | 12-03 07:54 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «цельное дерево с мягкой кроной, гора и небо за ним без разрыва» (yaw 332, pitch 18, fov 62), раунд 5 | 1 | 0.040 | 18.359 | ok → k/ (1 файл.) |
| 411 | 12-03 07:56 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2: правка «цельное дерево с мягкой кроной, ствол на месте (вид ниже, до корней)» (yaw 332, pitch 10, fov 80), раунд 5 | 1 | 0.040 | 18.399 | ok → k/ (1 файл.) |
| 412 | 12-03 08:29 | `fal-ai/flux-pro/kontext` | VP-PIER-1: пальто — свет, тени перил и тень касания под сцену (вид yaw 0, pitch −21, fov 24), раунд 6 | 1 | 0.040 | 18.439 | ok → k/ (1 файл.) |
| 413 | 12-03 08:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1: правка «убрать второй (маленький) сарай в конце мостков» (yaw 357, pitch 3, fov 34), раунд 5 | 1 | 0.040 | 18.479 | ok → k/ (1 файл.) |
| 414 | 12-03 08:30 | `fal-ai/flux-pro/kontext` | VP-PIER-1: правка «убрать второй сарай в конце мостков (без шестов и сетей)» (yaw 357, pitch 3, fov 34), раунд 5 | 1 | 0.040 | 18.519 | ok → k/ (1 файл.) |
| 415 | 12-03 08:32 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «стена без плоских панелей (запад, у печки)» (yaw 268, pitch 10, fov 70), раунд 5 | 1 | 0.040 | 18.559 | ok → k/ (1 файл.) |
| 416 | 12-03 08:32 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «стена без плоских панелей (северо-запад, над самописцем)» (yaw 315, pitch 10, fov 70), раунд 5 | 1 | 0.040 | 18.599 | ok → k/ (1 файл.) |
| 417 | 12-03 08:32 | `fal-ai/flux-pro/kontext` | VP-GATE-2: правка «убрать плоские светлые листы со стены (над самописцем)» (yaw 315, pitch 10, fov 70), раунд 5 | 1 | 0.040 | 18.639 | ok → k/ (1 файл.) |
| 418 | 12-03 16:43 | `fal-ai/flux-general/image-to-image` | образец: фонтан, сова и 4 чаши (r8) (шаг 1) | 1 | 0.079 | 18.718 | ok → s1/ (1 файл.) |
| 419 | 12-03 16:43 | `fal-ai/flux-pro/kontext` | образец: фонтан, сова и 4 чаши (r8) (шаг 2) | 1 | 0.040 | 18.758 | ok → s2/ (1 файл.) |
| 420 | 12-03 16:44 | `fal-ai/flux-general/image-to-image` | образец: лодочный сарай у мостков, вид с мостков (r8) (шаг 1) | 1 | 0.079 | 18.837 | ok → s1/ (1 файл.) |
| 421 | 12-03 16:44 | `fal-ai/flux-general/image-to-image` | образец: сарай и длинные мостки, вид с тропы (r8) (шаг 1) | 1 | 0.079 | 18.916 | ok → s1/ (1 файл.) |
| 422 | 12-03 16:44 | `fal-ai/flux-pro/kontext` | образец: лодочный сарай у мостков, вид с мостков (r8) (шаг 2) | 1 | 0.040 | 18.956 | ok → s2/ (1 файл.) |
| 423 | 12-03 16:44 | `fal-ai/flux-pro/kontext` | образец: сарай и длинные мостки, вид с тропы (r8) (шаг 2) | 1 | 0.040 | 18.996 | ok → s2/ (1 файл.) |
| 424 | 12-03 16:44 | `fal-ai/flux-general/image-to-image` | образец: сторожка снаружи (r8) (шаг 1) | 1 | 0.079 | 19.075 | ok → s1/ (1 файл.) |
| 425 | 12-03 16:44 | `fal-ai/flux-general/image-to-image` | образец: погодный самописец у окна (r8) (шаг 1) | 1 | 0.079 | 19.154 | ok → s1/ (1 файл.) |
| 426 | 12-03 16:44 | `fal-ai/flux-pro/kontext` | образец: погодный самописец у окна (r8) (шаг 2) | 1 | 0.040 | 19.194 | ok → s2/ (1 файл.) |
| 427 | 12-03 16:45 | `fal-ai/flux-pro/kontext` | образец: сторожка снаружи (r8) (шаг 2) | 1 | 0.040 | 19.234 | ok → s2/ (1 файл.) |
| 428 | 12-03 16:45 | `fal-ai/flux-general/image-to-image` | образец: самописец ворот на тумбе (r8) (шаг 1) | 1 | 0.079 | 19.313 | ok → s1/ (1 файл.) |
| 429 | 12-03 16:45 | `fal-ai/flux-pro/kontext` | образец: самописец ворот на тумбе (r8) (шаг 2) | 1 | 0.040 | 19.353 | ok → s2/ (1 файл.) |
| 430 | 12-03 16:46 | `fal-ai/flux-general/image-to-image` | образец: башня с часами и дом (r8) (шаг 1) | 1 | 0.079 | 19.432 | ok → s1/ (1 файл.) |
| 431 | 12-03 16:46 | `fal-ai/flux-pro/kontext` | образец: башня с часами и дом (r8) (шаг 2) | 1 | 0.040 | 19.472 | ok → s2/ (1 файл.) |
| 432 | 12-03 16:46 | `fal-ai/flux-pro/kontext` | образец shed_pier: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.512 | ok → s2/ (1 файл.) |
| 433 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец tower: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.552 | ok → s2/ (1 файл.) |
| 434 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец gatehouse: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.592 | ok → s2/ (1 файл.) |
| 435 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец weatherrec: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.632 | ok → s2/ (1 файл.) |
| 436 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец fountain: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.672 | ok → s2/ (1 файл.) |
| 437 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец gaterec: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.712 | ok → s2/ (1 файл.) |
| 438 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец pier_long: Kontext прямо по блокауту (r8) (шаг 2) | 1 | 0.040 | 19.752 | ok → s2/ (1 файл.) |
| 439 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец pier_long2: Kontext по блокауту, 2-я попытка (r8) (шаг 2) | 1 | 0.040 | 19.792 | ok → s2/ (1 файл.) |
| 440 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец gaterec2: Kontext — настоящий прибор (r8) (шаг 2) | 1 | 0.040 | 19.832 | ok → s2/ (1 файл.) |
| 441 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец weatherrec2: Kontext — настоящий прибор (r8) (шаг 2) | 1 | 0.040 | 19.872 | ok → s2/ (1 файл.) |
| 442 | 12-03 16:47 | `fal-ai/flux-pro/kontext` | образец tower2: Kontext по блокауту, 2-я попытка (r8) (шаг 2) | 1 | 0.040 | 19.912 | ok → s2/ (1 файл.) |
| 443 | 12-03 16:48 | `fal-ai/flux-pro/kontext` | образец tower3: правка — один тёмный циферблат, деревья (r8) (шаг 2) | 1 | 0.040 | 19.952 | ok → s2/ (1 файл.) |
| 444 | 12-03 16:48 | `fal-ai/flux-pro/kontext` | образец tower4: циферблат на правую (южную) грань (r8) (шаг 2) | 1 | 0.040 | 19.992 | ok → s2/ (1 файл.) |
| 445 | 12-03 16:58 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 пояс: шаг 2 Kontext, плитка 1/6 (раунд 3) | 1 | 0.040 | 20.032 | ok → gen_k_0/ (1 файл.) |
| 446 | 12-03 16:58 | `fal-ai/flux-pro/kontext` | VP-PATH-1 пояс: шаг 2 Kontext, плитка 1/6 (раунд 3) | 1 | 0.040 | 20.072 | ok → gen_k_0/ (1 файл.) |
| 447 | 12-03 16:58 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 пояс: шаг 2 Kontext, плитка 2/6 (раунд 3) | 1 | 0.040 | 20.112 | ok → gen_k_1/ (1 файл.) |
| 448 | 12-03 16:58 | `fal-ai/flux-pro/kontext` | VP-PATH-1 пояс: шаг 2 Kontext, плитка 2/6 (раунд 3) | 1 | 0.040 | 20.152 | ok → gen_k_1/ (1 файл.) |
| 449 | 12-03 16:58 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 пояс: шаг 2 Kontext, плитка 3/6 (раунд 3) | 1 | 0.040 | 20.192 | ok → gen_k_2/ (1 файл.) |
| 450 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-PATH-1 пояс: шаг 2 Kontext, плитка 3/6 (раунд 3) | 1 | 0.040 | 20.232 | ok → gen_k_2/ (1 файл.) |
| 451 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 пояс: шаг 2 Kontext, плитка 4/6 (раунд 3) | 1 | 0.040 | 20.272 | ok → gen_k_3/ (1 файл.) |
| 452 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-PATH-1 пояс: шаг 2 Kontext, плитка 4/6 (раунд 3) | 1 | 0.040 | 20.312 | ok → gen_k_3/ (1 файл.) |
| 453 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 пояс: шаг 2 Kontext, плитка 5/6 (раунд 3) | 1 | 0.040 | 20.352 | ok → gen_k_4/ (1 файл.) |
| 454 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-PATH-1 пояс: шаг 2 Kontext, плитка 5/6 (раунд 3) | 1 | 0.040 | 20.392 | ok → gen_k_4/ (1 файл.) |
| 455 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 пояс: шаг 2 Kontext, плитка 6/6 (раунд 3) | 1 | 0.040 | 20.432 | ok → gen_k_5/ (1 файл.) |
| 456 | 12-03 16:59 | `fal-ai/flux-pro/kontext` | VP-PATH-1 пояс: шаг 2 Kontext, плитка 6/6 (раунд 3) | 1 | 0.040 | 20.472 | ok → gen_k_5/ (1 файл.) |
| 457 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 0 (yaw 0.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.512 | ok → k0/ (1 файл.) |
| 458 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 0 (yaw 0.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.552 | ok → k0/ (1 файл.) |
| 459 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 1 (yaw 45.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.592 | ok → k1/ (1 файл.) |
| 460 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 7 (yaw 315.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.632 | ok → k7/ (1 файл.) |
| 461 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 7 (yaw 315.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.672 | ok → k7/ (1 файл.) |
| 462 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 1 (yaw 45.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.712 | ok → k1/ (1 файл.) |
| 463 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 2 (yaw 90.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.752 | ok → k2/ (1 файл.) |
| 464 | 12-03 17:06 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 8 (yaw 0.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.792 | ok → k8/ (1 файл.) |
| 465 | 12-03 17:07 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 6 (yaw 270.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.832 | ok → k6/ (1 файл.) |
| 466 | 12-03 17:07 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 2 (yaw 90.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.872 | ok → k2/ (1 файл.) |
| 467 | 12-03 17:07 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 3 (yaw 135.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.912 | ok → k3/ (1 файл.) |
| 468 | 12-03 17:07 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 6 (yaw 270.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.952 | ok → k6/ (1 файл.) |
| 469 | 12-03 17:07 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 5 (yaw 225.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 20.992 | ok → k5/ (1 файл.) |
| 470 | 12-03 17:07 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 3 (yaw 135.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.032 | ok → k3/ (1 файл.) |
| 471 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 4 (yaw 180.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.072 | ok → k4/ (1 файл.) |
| 472 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 5 (yaw 225.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.112 | ok → k5/ (1 файл.) |
| 473 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 12 (yaw 175.0, pitch 48.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.152 | ok → k12/ (1 файл.) |
| 474 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 4 (yaw 180.0, pitch 8.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.192 | ok → k4/ (1 файл.) |
| 475 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 8 (yaw 0.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.232 | ok → k8/ (1 файл.) |
| 476 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 9 (yaw 90.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.272 | ok → k9/ (1 файл.) |
| 477 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 9 (yaw 90.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.312 | ok → k9/ (1 файл.) |
| 478 | 12-03 17:08 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 10 (yaw 180.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.352 | ok → k10/ (1 файл.) |
| 479 | 12-03 17:09 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 11 (yaw 270.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.392 | ok → k11/ (1 файл.) |
| 480 | 12-03 17:09 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид 11 (yaw 270.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.432 | ok → k11/ (1 файл.) |
| 481 | 12-03 17:09 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид 10 (yaw 180.0, pitch -50.0): перерисовка по блокауту, по порядку (r8) | 1 | 0.040 | 21.472 | ok → k10/ (1 файл.) |
| 482 | 12-03 17:15 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/0 (yaw 0.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.512 | ok → R1_ring_k0/ (1 файл.) |
| 483 | 12-03 17:15 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/0 (yaw 0.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.552 | ok → A2_ring_k0/ (1 файл.) |
| 484 | 12-03 17:15 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/0 (yaw 0.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.592 | ok → P1_ring_k0/ (1 файл.) |
| 485 | 12-03 17:15 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/0 (yaw 0.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.632 | ok → G2_ring_k0/ (1 файл.) |
| 486 | 12-03 17:15 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/1 (yaw 36.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.672 | ok → R1_ring_k1/ (1 файл.) |
| 487 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/1 (yaw 36.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.712 | ok → A2_ring_k1/ (1 файл.) |
| 488 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/1 (yaw 36.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.752 | ok → G2_ring_k1/ (1 файл.) |
| 489 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/1 (yaw 36.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.792 | ok → P1_ring_k1/ (1 файл.) |
| 490 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/9 (yaw 324.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.832 | ok → R1_ring_k9/ (1 файл.) |
| 491 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/9 (yaw 324.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.872 | ok → A2_ring_k9/ (1 файл.) |
| 492 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/9 (yaw 324.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.912 | ok → P1_ring_k9/ (1 файл.) |
| 493 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/9 (yaw 324.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.952 | ok → G2_ring_k9/ (1 файл.) |
| 494 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/2 (yaw 72.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 21.992 | ok → R1_ring_k2/ (1 файл.) |
| 495 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/2 (yaw 72.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.032 | ok → A2_ring_k2/ (1 файл.) |
| 496 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/2 (yaw 72.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.072 | ok → P1_ring_k2/ (1 файл.) |
| 497 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/2 (yaw 72.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.112 | ok → G2_ring_k2/ (1 файл.) |
| 498 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/8 (yaw 288.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.152 | ok → R1_ring_k8/ (1 файл.) |
| 499 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/8 (yaw 288.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.192 | ok → A2_ring_k8/ (1 файл.) |
| 500 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/8 (yaw 288.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.232 | ok → P1_ring_k8/ (1 файл.) |
| 501 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/8 (yaw 288.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.272 | ok → G2_ring_k8/ (1 файл.) |
| 502 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/3 (yaw 108.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.312 | ok → R1_ring_k3/ (1 файл.) |
| 503 | 12-03 17:16 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/3 (yaw 108.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.352 | ok → A2_ring_k3/ (1 файл.) |
| 504 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/3 (yaw 108.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.392 | ok → P1_ring_k3/ (1 файл.) |
| 505 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/3 (yaw 108.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.432 | ok → G2_ring_k3/ (1 файл.) |
| 506 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/7 (yaw 252.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.472 | ok → R1_ring_k7/ (1 файл.) |
| 507 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/7 (yaw 252.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.512 | ok → G2_ring_k7/ (1 файл.) |
| 508 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/7 (yaw 252.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.552 | ok → A2_ring_k7/ (1 файл.) |
| 509 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/7 (yaw 252.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.592 | ok → P1_ring_k7/ (1 файл.) |
| 510 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/4 (yaw 144.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.632 | ok → R1_ring_k4/ (1 файл.) |
| 511 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/4 (yaw 144.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.672 | ok → G2_ring_k4/ (1 файл.) |
| 512 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/4 (yaw 144.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.712 | ok → A2_ring_k4/ (1 файл.) |
| 513 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/4 (yaw 144.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.752 | ok → P1_ring_k4/ (1 файл.) |
| 514 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/6 (yaw 216.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.792 | ok → R1_ring_k6/ (1 файл.) |
| 515 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/6 (yaw 216.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.832 | ok → G2_ring_k6/ (1 файл.) |
| 516 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/6 (yaw 216.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.872 | ok → A2_ring_k6/ (1 файл.) |
| 517 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/6 (yaw 216.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.912 | ok → P1_ring_k6/ (1 файл.) |
| 518 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/5 (yaw 180.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.952 | ok → R1_ring_k5/ (1 файл.) |
| 519 | 12-03 17:17 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_ring/5 (yaw 180.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 22.992 | ok → G2_ring_k5/ (1 файл.) |
| 520 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_ring/5 (yaw 180.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.032 | ok → A2_ring_k5/ (1 файл.) |
| 521 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_ring/5 (yaw 180.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.072 | ok → P1_ring_k5/ (1 файл.) |
| 522 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_sq/0 (yaw 0.0, pitch -90.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.112 | ok → R1_sq_k0/ (1 файл.) |
| 523 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/1 (yaw 0.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.152 | ok → G2_sq_k1/ (1 файл.) |
| 524 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_sq/1 (yaw 175.0, pitch 48.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.192 | ok → A2_sq_k1/ (1 файл.) |
| 525 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_sq/1 (yaw 188.0, pitch 40.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.232 | ok → P1_sq_k1/ (1 файл.) |
| 526 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/2 (yaw 90.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.272 | ok → G2_sq_k2/ (1 файл.) |
| 527 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_sq/0 (yaw 0.0, pitch -90.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.312 | ok → A2_sq_k0/ (1 файл.) |
| 528 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_sq/0 (yaw 0.0, pitch -90.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.352 | ok → P1_sq_k0/ (1 файл.) |
| 529 | 12-03 17:18 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/3 (yaw 180.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.392 | ok → G2_sq_k3/ (1 файл.) |
| 530 | 12-03 17:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/4 (yaw 270.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.432 | ok → G2_sq_k4/ (1 файл.) |
| 531 | 12-03 17:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/5 (yaw 0.0, pitch 90.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.472 | ok → G2_sq_k5/ (1 файл.) |
| 532 | 12-03 17:19 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/0 (yaw 0.0, pitch -90.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.512 | ok → G2_sq_k0/ (1 файл.) |
| 533 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/4 (yaw 156.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.552 | ok → A2b_ring_k4/ (1 файл.) |
| 534 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/9 (yaw 329.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.592 | ok → P1b_ring_k9/ (1 файл.) |
| 535 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/0 (yaw 60.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.632 | ok → G2b_ring_k0/ (1 файл.) |
| 536 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/0 (yaw 0.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.672 | ok → R1_ring_k0/ (1 файл.) |
| 537 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/0 (yaw 5.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.712 | ok → P1b_ring_k0/ (1 файл.) |
| 538 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/5 (yaw 192.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.752 | ok → A2b_ring_k5/ (1 файл.) |
| 539 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/4 (yaw 204.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.792 | ok → G2b_ring_k4/ (1 файл.) |
| 540 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/6 (yaw 216.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.832 | ok → R1_ring_k6/ (1 файл.) |
| 541 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/8 (yaw 348.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.872 | ok → G2b_ring_k8/ (1 файл.) |
| 542 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/3 (yaw 120.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.912 | ok → A2b_ring_k3/ (1 файл.) |
| 543 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/5 (yaw 185.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.952 | ok → P1b_ring_k5/ (1 файл.) |
| 544 | 12-03 17:24 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/1 (yaw 36.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 23.992 | ok → R1_ring_k1/ (1 файл.) |
| 545 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/9 (yaw 24.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.032 | ok → G2b_ring_k9/ (1 файл.) |
| 546 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/6 (yaw 228.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.072 | ok → A2b_ring_k6/ (1 файл.) |
| 547 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/8 (yaw 293.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.112 | ok → P1b_ring_k8/ (1 файл.) |
| 548 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/9 (yaw 324.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.152 | ok → R1_ring_k9/ (1 файл.) |
| 549 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/2 (yaw 84.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.192 | ok → A2b_ring_k2/ (1 файл.) |
| 550 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/1 (yaw 96.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.232 | ok → G2b_ring_k1/ (1 файл.) |
| 551 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/1 (yaw 41.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.272 | ok → P1b_ring_k1/ (1 файл.) |
| 552 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/5 (yaw 180.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.312 | ok → R1_ring_k5/ (1 файл.) |
| 553 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/3 (yaw 168.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.352 | ok → G2b_ring_k3/ (1 файл.) |
| 554 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/4 (yaw 149.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.392 | ok → P1b_ring_k4/ (1 файл.) |
| 555 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/7 (yaw 264.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.432 | ok → A2b_ring_k7/ (1 файл.) |
| 556 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/2 (yaw 72.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.472 | ok → R1_ring_k2/ (1 файл.) |
| 557 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/8 (yaw 288.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.512 | ok → R1_ring_k8/ (1 файл.) |
| 558 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/6 (yaw 221.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.552 | ok → P1b_ring_k6/ (1 файл.) |
| 559 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/1 (yaw 48.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.592 | ok → A2b_ring_k1/ (1 файл.) |
| 560 | 12-03 17:25 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/2 (yaw 132.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.632 | ok → G2b_ring_k2/ (1 файл.) |
| 561 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/5 (yaw 240.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.672 | ok → G2b_ring_k5/ (1 файл.) |
| 562 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/2 (yaw 77.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.712 | ok → P1b_ring_k2/ (1 файл.) |
| 563 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/8 (yaw 300.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.752 | ok → A2b_ring_k8/ (1 файл.) |
| 564 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/7 (yaw 252.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.792 | ok → R1_ring_k7/ (1 файл.) |
| 565 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/7 (yaw 312.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.832 | ok → G2b_ring_k7/ (1 файл.) |
| 566 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/0 (yaw 12.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.872 | ok → A2b_ring_k0/ (1 файл.) |
| 567 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/7 (yaw 257.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.912 | ok → P1b_ring_k7/ (1 файл.) |
| 568 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/3 (yaw 108.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.952 | ok → R1_ring_k3/ (1 файл.) |
| 569 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/6 (yaw 276.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 24.992 | ok → G2b_ring_k6/ (1 файл.) |
| 570 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/9 (yaw 336.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.032 | ok → A2b_ring_k9/ (1 файл.) |
| 571 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/3 (yaw 113.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.072 | ok → P1b_ring_k3/ (1 файл.) |
| 572 | 12-03 17:26 | `fal-ai/flux-pro/kontext` | VP-PIER-1 вид R1_ring/4 (yaw 144.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.112 | ok → R1_ring_k4/ (1 файл.) |
| 573 | 12-03 17:27 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/1 (yaw 0.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.152 | ok → G2_sq_k1/ (1 файл.) |
| 574 | 12-03 17:27 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2_sq/1 (yaw 175.0, pitch 48.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.192 | ok → A2_sq_k1/ (1 файл.) |
| 575 | 12-03 17:27 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1_sq/1 (yaw 188.0, pitch 40.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.232 | ok → P1_sq_k1/ (1 файл.) |
| 576 | 12-03 17:27 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/2 (yaw 90.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.272 | ok → G2_sq_k2/ (1 файл.) |
| 577 | 12-03 17:27 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/3 (yaw 180.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.312 | ok → G2_sq_k3/ (1 файл.) |
| 578 | 12-03 17:27 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/4 (yaw 270.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.352 | ошибка: HTTP Error 422: Unprocessable Entity |
| 579 | 12-03 17:30 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/4 (yaw 270.0, pitch 55.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.392 | ошибка: HTTP Error 422: Unprocessable Entity |
| 580 | 12-03 17:32 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2_sq/5 (yaw 0.0, pitch 90.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.432 | ok → G2_sq_k5/ (1 файл.) |
| 581 | 12-03 17:34 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/2 (yaw 84.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.472 | ok → A2b_ring_k2_r2/ (1 файл.) |
| 582 | 12-03 17:34 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/1 (yaw 48.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.512 | ok → A2b_ring_k1_r2/ (1 файл.) |
| 583 | 12-03 17:34 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/7 (yaw 312.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.552 | ok → G2b_ring_k7_r2/ (1 файл.) |
| 584 | 12-03 17:34 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/8 (yaw 300.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.592 | ok → A2b_ring_k8_r2/ (1 файл.) |
| 585 | 12-03 17:34 | `fal-ai/flux-pro/kontext` | VP-GATE-2 вид G2b_ring/6 (yaw 276.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.632 | ok → G2b_ring_k6_r2/ (1 файл.) |
| 586 | 12-03 17:35 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2b_ring/9 (yaw 336.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.672 | ok → A2b_ring_k9_r2/ (1 файл.) |
| 587 | 12-03 17:36 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/8 (yaw 293.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.712 | ok → P1b_ring_k8_r2/ (1 файл.) |
| 588 | 12-03 17:36 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/6 (yaw 221.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.752 | ok → P1b_ring_k6_r2/ (1 файл.) |
| 589 | 12-03 17:42 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/8 (yaw 293.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.792 | ok → P1b_ring_k8_r3/ (1 файл.) |
| 590 | 12-03 17:43 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1b_ring/6 (yaw 221.0, pitch -8.0): перерисовка по блокауту по порядку (r8) | 1 | 0.040 | 25.832 | ok → P1b_ring_k6_r3/ (1 файл.) |
| 591 | 12-03 17:45 | `fal-ai/flux-pro/kontext` | P1 правка вида yaw -125 pitch 2 (r8) | 1 | 0.040 | 25.872 | ok → v0_-125_2/ (1 файл.) |
| 592 | 12-03 17:45 | `fal-ai/flux-pro/kontext` | P1 правка вида yaw -125 pitch 2 (r8) | 1 | 0.040 | 25.912 | ok → v0_-125_2b/ (1 файл.) |
| 593 | 12-03 17:46 | `fal-ai/flux-pro/kontext` | P1 правка вида yaw 45 pitch 2 (r8) | 1 | 0.040 | 25.952 | ok → v1_45_2/ (1 файл.) |
| 594 | 12-03 17:46 | `fal-ai/flux-pro/kontext` | P1 правка вида yaw 95 pitch 2 (r8) | 1 | 0.040 | 25.992 | ok → v2_95_2/ (1 файл.) |
| 595 | 12-03 17:47 | `fal-ai/flux-pro/kontext` | P1 правка вида yaw 140 pitch 2 (r8) | 1 | 0.040 | 26.032 | ok → v3_140_2/ (1 файл.) |
| 596 | 12-03 17:50 | `fal-ai/flux-pro/kontext` | G2 правка вида yaw 38 pitch -28 (r8) | 1 | 0.040 | 26.072 | ok → v0_38_-28/ (1 файл.) |
| 597 | 12-03 17:50 | `fal-ai/flux-pro/kontext` | G2 правка вида yaw -88 pitch 4 (r8) | 1 | 0.040 | 26.112 | ok → v1_-88_4/ (1 файл.) |
| 598 | 12-03 17:51 | `fal-ai/flux-pro/kontext` | G2 правка вида yaw -88 pitch 4 (r8) | 1 | 0.040 | 26.152 | ok → v0_-88_4/ (1 файл.) |
| 599 | 12-03 17:51 | `fal-ai/flux-pro/kontext` | G2 правка вида yaw 38 pitch -20 (r8) | 1 | 0.040 | 26.192 | ok → v1_38_-20w/ (1 файл.) |
| 600 | 12-03 18:01 | `fal-ai/flux-pro/kontext` | крупный план фонтана: вода, 4 чаши, сова (r8) | 1 | 0.040 | 26.232 | ok → fountain/ (1 файл.) |
| 601 | 12-03 18:02 | `fal-ai/flux-pro/v1/fill` | крупный план фонтана: края после выравнивания чаш (r8) | 1 | 0.050 | 26.282 | ok → fountain_fill/ (1 файл.) |
| 602 | 12-03 18:03 | `fal-ai/flux-pro/v1/fill` | крупный план gate_recorder: расширение образца в ширину (r8) | 1 | 0.050 | 26.332 | ok → gate_recorder_fill/ (1 файл.) |
| 603 | 12-03 18:04 | `fal-ai/flux-pro/v1/fill` | крупный план gate_weatherrec: расширение образца в ширину (r8) | 1 | 0.050 | 26.382 | ok → gate_weatherrec_fill/ (1 файл.) |
| 604 | 12-03 18:04 | `fal-ai/flux-pro/v1/fill` | крупный план gate_recorder: край без лишних предметов (r8) | 1 | 0.050 | 26.432 | ok → gate_recorder_fill2/ (1 файл.) |
| 605 | 12-03 18:04 | `fal-ai/flux-pro/v1/fill` | крупный план gate_weatherrec: край без лишних предметов (r8) | 1 | 0.050 | 26.482 | ok → gate_weatherrec_fill2/ (1 файл.) |
| 606 | 12-03 18:06 | `fal-ai/flux-pro/kontext` | G1 правка вида yaw 20 pitch 6 (r8) | 1 | 0.040 | 26.522 | ok → v0_20_6/ (1 файл.) |
| 607 | 12-03 18:09 | `fal-ai/flux-pro/kontext` | A1 правка вида yaw 0 pitch -10 (r8) | 1 | 0.040 | 26.562 | ok → v0_0_-10/ (1 файл.) |
| 608 | 12-03 18:10 | `fal-ai/flux-pro/kontext` | A1 правка вида yaw 180 pitch -6 (r8) | 1 | 0.040 | 26.602 | ok → v1_180_-6/ (1 файл.) |
| 609 | 12-03 18:10 | `fal-ai/flux-pro/kontext` | A1 правка вида yaw -25 pitch -38 (r8) | 1 | 0.040 | 26.642 | ok → v2_-25_-38/ (1 файл.) |
| 610 | 12-03 18:13 | `fal-ai/flux-pro/kontext` | A1 правка вида yaw -105 pitch -40 (r8) | 1 | 0.040 | 26.682 | ok → v3_-105_-40/ (1 файл.) |
| 611 | 12-03 18:13 | `fal-ai/flux-pro/kontext` | A1 правка вида yaw 160 pitch -42 (r8) | 1 | 0.040 | 26.722 | ok → v4_160_-42/ (1 файл.) |
| 612 | 12-03 18:16 | `fal-ai/flux-pro/kontext` | P1t правка вида yaw -172 pitch 26 (r8) | 1 | 0.040 | 26.762 | ok → v0_-172_26/ (1 файл.) |
| 613 | 12-03 18:21 | `fal-ai/flux-pro/kontext` | P1s правка вида yaw 30 pitch -4 (r8) | 1 | 0.040 | 26.802 | ok → v0_30_-4/ (1 файл.) |
| 614 | 12-03 18:23 | `fal-ai/flux-pro/kontext` | A2g правка вида yaw 0 pitch -30 (r8) | 1 | 0.040 | 26.842 | ok → v0_0_-30/ (1 файл.) |
| 615 | 12-03 18:23 | `fal-ai/flux-pro/kontext` | A2g правка вида yaw 186 pitch -24 (r8) | 1 | 0.040 | 26.882 | ok → v1_186_-24/ (1 файл.) |
| 616 | 12-03 18:24 | `fal-ai/flux-pro/kontext` | A2r правка вида yaw 186 pitch -24 (r8) | 1 | 0.040 | 26.922 | ok → v0_186_-24/ (1 файл.) |
| 617 | 12-03 18:43 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_sq/1 (yaw 175.0, pitch 48.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 26.962 | ok → A2c_sq_k1/ (1 файл.) |
| 618 | 12-03 18:43 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_sq/1 (yaw 188.0, pitch 40.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.002 | ok → P1c_sq_k1/ (1 файл.) |
| 619 | 12-03 18:43 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/4 (yaw 156.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.042 | ok → A2c_ring_k4/ (1 файл.) |
| 620 | 12-03 18:43 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/9 (yaw 329.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.082 | ok → P1c_ring_k9/ (1 файл.) |
| 621 | 12-03 18:44 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/5 (yaw 192.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.122 | ok → A2c_ring_k5/ (1 файл.) |
| 622 | 12-03 18:44 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/0 (yaw 5.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.162 | ok → P1c_ring_k0/ (1 файл.) |
| 623 | 12-03 18:44 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/3 (yaw 120.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.202 | ok → A2c_ring_k3/ (1 файл.) |
| 624 | 12-03 18:44 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/5 (yaw 185.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.242 | ok → P1c_ring_k5/ (1 файл.) |
| 625 | 12-03 18:45 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/8 (yaw 293.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.282 | ok → P1c_ring_k8/ (1 файл.) |
| 626 | 12-03 18:45 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/6 (yaw 228.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.322 | ok → A2c_ring_k6/ (1 файл.) |
| 627 | 12-03 18:45 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/2 (yaw 84.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.362 | ok → A2c_ring_k2/ (1 файл.) |
| 628 | 12-03 18:45 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/1 (yaw 41.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.402 | ok → P1c_ring_k1/ (1 файл.) |
| 629 | 12-03 18:45 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/7 (yaw 264.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.442 | ok → A2c_ring_k7/ (1 файл.) |
| 630 | 12-03 18:45 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/4 (yaw 149.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.482 | ok → P1c_ring_k4/ (1 файл.) |
| 631 | 12-03 18:46 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/1 (yaw 48.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.522 | ok → A2c_ring_k1/ (1 файл.) |
| 632 | 12-03 18:46 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/6 (yaw 221.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.562 | ok → P1c_ring_k6/ (1 файл.) |
| 633 | 12-03 18:46 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/8 (yaw 300.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.602 | ok → A2c_ring_k8/ (1 файл.) |
| 634 | 12-03 18:47 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/2 (yaw 77.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.642 | ok → P1c_ring_k2/ (1 файл.) |
| 635 | 12-03 18:47 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/0 (yaw 12.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.682 | ok → A2c_ring_k0/ (1 файл.) |
| 636 | 12-03 18:47 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/7 (yaw 257.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.722 | ok → P1c_ring_k7/ (1 файл.) |
| 637 | 12-03 18:47 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A2c_ring/9 (yaw 336.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.762 | ok → A2c_ring_k9/ (1 файл.) |
| 638 | 12-03 18:48 | `fal-ai/flux-pro/kontext` | VP-PATH-1 вид P1c_ring/3 (yaw 113.0, pitch -8.0): перерисовка по блокауту по порядку (r9) | 1 | 0.040 | 27.802 | ok → P1c_ring_k3/ (1 файл.) |
| 639 | 12-03 19:03 | `fal-ai/flux-pro/kontext` | A1r9 правка вида yaw -121 pitch -5 (r8) | 1 | 0.040 | 27.842 | ok → v0_-121_-5/ (1 файл.) |
| 640 | 12-03 19:03 | `fal-ai/flux-pro/kontext` | G1r9 правка вида yaw 1.5 pitch 3 (r8) | 1 | 0.040 | 27.882 | ok → v0_1.5_3/ (1 файл.) |
| 641 | 12-03 19:04 | `fal-ai/flux-pro/kontext` | A1r9 правка вида yaw -37.1 pitch -6.9 (r8) | 1 | 0.040 | 27.922 | ok → v1_-37.1_-6.9/ (1 файл.) |
| 642 | 12-03 19:10 | `fal-ai/flux-pro/kontext` | A2r9 правка вида yaw 103 pitch 8 (r8) | 1 | 0.040 | 27.962 | ok → v0_103_8/ (1 файл.) |
| 643 | 12-03 19:10 | `fal-ai/flux-pro/kontext` | P1r9 правка вида yaw -135 pitch 8 (r8) | 1 | 0.040 | 28.002 | ok → v0_-135_8/ (1 файл.) |
| 644 | 12-03 19:10 | `fal-ai/flux-pro/kontext` | P1r9 правка вида yaw -95 pitch 8 (r8) | 1 | 0.040 | 28.042 | ok → v1_-95_8/ (1 файл.) |
| 645 | 12-03 19:10 | `fal-ai/flux-pro/kontext` | A2r9 правка вида yaw 150 pitch -22 (r8) | 1 | 0.040 | 28.082 | ok → v1_150_-22/ (1 файл.) |
| 646 | 12-03 19:11 | `fal-ai/flux-pro/kontext` | P1r9 правка вида yaw 55 pitch 2 (r8) | 1 | 0.040 | 28.122 | ok → v2_55_2/ (1 файл.) |
| 647 | 12-03 19:11 | `fal-ai/flux-pro/kontext` | A2r9 правка вида yaw -165 pitch -22 (r8) | 1 | 0.040 | 28.162 | ok → v2_-165_-22/ (1 файл.) |
| 648 | 12-03 19:11 | `fal-ai/flux-pro/kontext` | P1r9 правка вида yaw 90 pitch 2 (r8) | 1 | 0.040 | 28.202 | ok → v3_90_2/ (1 файл.) |
| 649 | 12-03 19:11 | `fal-ai/flux-pro/kontext` | A2r9 правка вида yaw -85 pitch 8 (r8) | 1 | 0.040 | 28.242 | ok → v3_-85_8/ (1 файл.) |
| 650 | 12-03 19:11 | `fal-ai/flux-pro/kontext` | P1r9 правка вида yaw 140 pitch 10 (r8) | 1 | 0.040 | 28.282 | ok → v4_140_10/ (1 файл.) |
| 651 | 12-03 19:11 | `fal-ai/flux-pro/kontext` | A2r9 правка вида yaw -45 pitch 8 (r8) | 1 | 0.040 | 28.322 | ok → v4_-45_8/ (1 файл.) |
| 652 | 12-03 19:21 | `fal-ai/flux-pro/kontext` | A2r9b правка вида yaw -85 pitch 8 (r8) | 1 | 0.040 | 28.362 | ok → v0_-85_8/ (1 файл.) |
| 653 | 12-03 19:21 | `fal-ai/flux-pro/kontext` | P1r9b правка вида yaw -135 pitch 8 (r8) | 1 | 0.040 | 28.402 | ok → v0_-135_8/ (1 файл.) |
| 654 | 12-03 19:22 | `fal-ai/flux-pro/kontext` | A2r9b правка вида yaw -45 pitch 8 (r8) | 1 | 0.040 | 28.442 | ok → v1_-45_8/ (1 файл.) |
| 655 | 12-03 19:22 | `fal-ai/flux-pro/kontext` | P1r9b правка вида yaw -95 pitch 8 (r8) | 1 | 0.040 | 28.482 | ok → v1_-95_8/ (1 файл.) |
| 656 | 12-03 19:29 | `fal-ai/flux-pro/kontext` | P1r9c правка вида yaw 52 pitch -8 (r8) | 1 | 0.040 | 28.522 | ok → v0_52_-8/ (1 файл.) |
| 657 | 12-03 20:06 | `fal-ai/flux-pro/kontext` | A1r10 правка вида yaw 70 pitch -35 (r8) | 1 | 0.040 | 28.562 | ok → v0_70_-35/ (1 файл.) |
| 658 | 12-03 20:07 | `fal-ai/flux-pro/kontext` | A1r10 правка вида yaw 38 pitch 46 (r8) | 1 | 0.040 | 28.602 | ok → v1_38_46/ (1 файл.) |
| 659 | 12-03 20:07 | `fal-ai/flux-pro/kontext` | A1r10 правка вида yaw 8 pitch 12 (r8) | 1 | 0.040 | 28.642 | ok → v2_8_12/ (1 файл.) |
| 660 | 12-03 20:14 | `fal-ai/flux-pro/kontext` | G2r10 правка вида yaw 54 pitch -16 (r8) | 1 | 0.040 | 28.682 | ok → v0_54_-16/ (1 файл.) |
| 661 | 12-03 20:15 | `fal-ai/flux-pro/kontext` | G2r10 правка вида yaw -146 pitch -14 (r8) | 1 | 0.040 | 28.722 | ok → v1_-146_-14/ (1 файл.) |
| 662 | 12-03 20:16 | `fal-ai/flux-pro/kontext` | G2r10 правка вида yaw 54 pitch -16 (r8) | 1 | 0.040 | 28.762 | ok → v0_54_-16b/ (1 файл.) |
| 663 | 12-03 20:19 | `fal-ai/flux-pro/kontext` | P1r10 правка вида yaw 36 pitch 4 (r8) | 1 | 0.040 | 28.802 | ok → v0_36_4/ (1 файл.) |
| 664 | 12-03 20:20 | `fal-ai/flux-pro/kontext` | P1r10 правка вида yaw 31 pitch 2 (r8) | 1 | 0.040 | 28.842 | ok → v0_31_2b/ (1 файл.) |
| 665 | 12-03 20:50 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A3m/3 (yaw 135.0, pitch -5.0): перерисовка начисто, сшивка по-новому (r11) | 1 | 0.040 | 28.882 | ok → A3m_k3/ (1 файл.) |
| 666 | 12-03 20:51 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A3m/4 (yaw 180.0, pitch -5.0): перерисовка начисто, сшивка по-новому (r11) | 1 | 0.040 | 28.922 | ok → A3m_k4/ (1 файл.) |
| 667 | 12-03 20:58 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/4 (yaw 180.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 28.981 | ok → A3m_k4_inp/ (1 файл.) |
| 668 | 12-03 20:59 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/4 (yaw 180.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.040 | ok → A3m_k4_inpb/ (1 файл.) |
| 669 | 12-03 21:05 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/4 (yaw 180.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.099 | ok → A3m_k4_inpc/ (1 файл.) |
| 670 | 12-03 21:07 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3u/2 (yaw 180.0, pitch 50.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.158 | ok → A3u_k2_inp/ (1 файл.) |
| 671 | 12-03 21:08 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/2 (yaw 90.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.217 | ok → A3m_k2_inp/ (1 файл.) |
| 672 | 12-03 21:08 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/5 (yaw 225.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.276 | ok → A3m_k5_inp/ (1 файл.) |
| 673 | 12-03 21:09 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/1 (yaw 45.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.335 | ok → A3m_k1_inp/ (1 файл.) |
| 674 | 12-03 21:09 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/6 (yaw 270.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.394 | ok → A3m_k6_inp/ (1 файл.) |
| 675 | 12-03 21:10 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/0 (yaw 0.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.453 | ok → A3m_k0_inp/ (1 файл.) |
| 676 | 12-03 21:10 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/7 (yaw 315.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.512 | ok → A3m_k7_inp/ (1 файл.) |
| 677 | 12-03 21:11 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3u/1 (yaw 90.0, pitch 50.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.571 | ok → A3u_k1_inp/ (1 файл.) |
| 678 | 12-03 21:11 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3u/0 (yaw 0.0, pitch 50.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.630 | ok → A3u_k0_inp/ (1 файл.) |
| 679 | 12-03 21:12 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3u/3 (yaw 270.0, pitch 50.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.689 | ok → A3u_k3_inp/ (1 файл.) |
| 680 | 12-03 21:12 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3d/2 (yaw 180.0, pitch -55.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.748 | ok → A3d_k2_inp/ (1 файл.) |
| 681 | 12-03 21:13 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3d/1 (yaw 90.0, pitch -55.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 29.807 | ok → A3d_k1_inp/ (1 файл.) |
| 682 | 12-03 21:17 | `fal-ai/flux-pro/kontext` | VP-ALLEY-2 вид A3m/1 (yaw 45.0, pitch -5.0): перерисовка начисто, сшивка по-новому (r11) | 1 | 0.040 | 29.847 | ok → A3m_k1K/ (1 файл.) |
| 683 | 12-03 21:22 | `fal-ai/flux-general/inpainting` | ALLEY-2: панорама одним кадром по блокауту, пробный (r11) | 1 | 0.157 | 30.004 | ok → E1/ (1 файл.) |
| 684 | 12-03 21:24 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 вид A3m/1 (yaw 45.0, pitch -5.0): дорисовка маской по блокауту, сшивка по-новому (r11) | 1 | 0.059 | 30.063 | ok → A3m_k1_inps/ (1 файл.) |
| 685 | 12-03 21:25 | `fal-ai/flux-general/inpainting` | ALLEY-2: панорама одним кадром поверх старой (сила 0.8), пробный (r11) | 1 | 0.157 | 30.220 | ok → E2/ (1 файл.) |
| 686 | 12-03 21:27 | `fal-ai/flux-general/inpainting` | ALLEY-2: башня и фонтан по канону, на целой панораме (r11) | 1 | 0.157 | 30.377 | ok → E3/ (1 файл.) |
| 687 | 12-03 21:27 | `fal-ai/esrgan` | ALLEY-2: увеличение панорамы x2 (r11) | 1 | 0.010 | 30.387 | пустой ответ |
| 688 | 12-03 21:27 | `fal-ai/esrgan` | ALLEY-2: увеличение панорамы x2 (r11) | 1 | 0.010 | 30.397 | ok → E2up/ (1 файл.) |
| 689 | 12-03 21:31 | `fal-ai/flux-general/inpainting` | ALLEY-2: панорама одним кадром поверх сборки (сила 0.72) (r11) | 1 | 0.157 | 30.554 | ok → E4/ (1 файл.) |
| 690 | 12-03 21:43 | `fal-ai/flux-pro/kontext` | W1 правка вида yaw 75 pitch 30 (r8) | 1 | 0.040 | 30.594 | ok → v0_75_30/ (1 файл.) |
| 691 | 12-03 21:46 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 75.0 pitch 30.0 (r11) | 1 | 0.079 | 30.673 | ok → C3.png.d/ (1 файл.) |
| 692 | 12-03 21:47 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 0.0 pitch -28.0 (r11) | 1 | 0.079 | 30.752 | ok → C4.png.d/ (1 файл.) |
| 693 | 12-03 21:48 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 0.0 pitch -28.0 (r11) | 1 | 0.079 | 30.831 | ok → C5.png.d/ (1 файл.) |
| 694 | 12-03 21:49 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 0.0 pitch -28.0 (r11) | 1 | 0.079 | 30.910 | ok → C5b.png.d/ (1 файл.) |
| 695 | 12-03 21:50 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 180.0 pitch -50.0 (r11) | 1 | 0.079 | 30.989 | ok → C6.png.d/ (1 файл.) |
| 696 | 12-03 21:51 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 180.0 pitch -50.0 (r11) | 1 | 0.079 | 31.068 | ok → C6b.png.d/ (1 файл.) |
| 697 | 12-03 21:52 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 180.0 pitch -50.0 (r11) | 1 | 0.079 | 31.147 | ok → C6c.png.d/ (1 файл.) |
| 698 | 12-03 21:53 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 270.0 pitch -55.0 (r11) | 1 | 0.079 | 31.226 | ok → C8.png.d/ (1 файл.) |
| 699 | 12-03 21:54 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 90.0 pitch -55.0 (r11) | 1 | 0.079 | 31.305 | ok → C9.png.d/ (1 файл.) |
| 700 | 12-03 21:54 | `fal-ai/flux-general/inpainting` | VP-ALLEY-2 правка части вида yaw 0.0 pitch -55.0 (r11) | 1 | 0.079 | 31.384 | ok → C10.png.d/ (1 файл.) |
| 701 | 12-03 22:16 | `fal-ai/flux-general/inpainting` | PATH-1: сектор у 69° — панорама одним кадром поверх старой (r11) | 1 | 0.157 | 31.541 | ok → PE1/ (1 файл.) |
| 702 | 12-03 22:18 | `fal-ai/esrgan` | PATH-1 апскейл панорамы 2x (r11) | 1 | 0.010 | 31.551 | ok → PE1up/ (1 файл.) |
| 703 | 12-03 22:20 | `fal-ai/flux-general/inpainting` | VP-PATH-1 правка части вида yaw 52.0 pitch -2.0 (r11) | 1 | 0.059 | 31.610 | ok → P2a.png.d/ (1 файл.) |
| 704 | 12-03 22:22 | `fal-ai/flux-general/inpainting` | VP-PATH-1 правка части вида yaw 15.0 pitch -2.0 (r11) | 1 | 0.059 | 31.669 | ok → P2b.png.d/ (1 файл.) |
| 705 | 12-03 22:23 | `fal-ai/flux-general/inpainting` | VP-PATH-1 правка части вида yaw 95.0 pitch -2.0 (r11) | 1 | 0.059 | 31.728 | ok → P2c.png.d/ (1 файл.) |
| 706 | 12-03 22:24 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1957..3322 (r11) | 1 | 0.091 | 31.819 | ok → P2d.png.d/ (1 файл.) |
| 707 | 12-03 22:25 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1957..3322 (r11) | 1 | 0.091 | 31.910 | ok → P2e.png.d/ (1 файл.) |
| 708 | 12-03 22:29 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1600..2300 (r11) | 1 | 0.026 | 31.936 | ok → P2g.png.d/ (1 файл.) |
| 709 | 12-03 23:11 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1957..3322 (r11) | 1 | 0.042 | 31.978 | ok → S1.png.d/ (1 файл.) |
| 710 | 12-03 23:12 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1957..3322 (r11) | 1 | 0.042 | 32.020 | ok → S2.png.d/ (1 файл.) |
| 711 | 12-03 23:13 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1650..3500 (r11) | 1 | 0.057 | 32.077 | ok → S3.png.d/ (1 файл.) |
| 712 | 12-03 23:15 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1700..3050 (r11) | 1 | 0.018 | 32.095 | ok → S7.png.d/ (1 файл.) |
| 713 | 12-03 23:54 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 2639..3959 (r11) | 1 | 0.069 | 32.164 | ok → g2r.png.d/ (1 файл.) |
| 714 | 12-03 23:55 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 560..1510 (r11) | 1 | 0.046 | 32.210 | ok → rect_A1_clean.png.d/ (1 файл.) |
| 715 | 12-03 23:58 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 2880..3440 (r11) | 1 | 0.025 | 32.235 | ok → w3.png.d/ (1 файл.) |
| 716 | 12-04 00:01 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 500..780 (r11) | 1 | 0.002 | 32.237 | ok → x1.png.d/ (1 файл.) |
| 717 | 12-04 00:02 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 3410..3650 (r11) | 1 | 0.003 | 32.240 | ok → x2.png.d/ (1 файл.) |
| 718 | 12-04 00:02 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 3400..3920 (r11) | 1 | 0.004 | 32.244 | ok → x3.png.d/ (1 файл.) |
| 719 | 12-04 00:05 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 500..780 (r11) | 1 | 0.002 | 32.246 | ok → f3.png.d/ (1 файл.) |
| 720 | 12-04 00:06 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 500..780 (r11) | 1 | 0.002 | 32.248 | ok → f3.png.d/ (1 файл.) |
| 721 | 12-04 00:23 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 380..1400 (r11) | 1 | 0.025 | 32.273 | ok → d2.png.d/ (1 файл.) |
| 722 | 12-04 00:30 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 3380..3960 (r11) | 1 | 0.017 | 32.290 | ok → h6.png.d/ (1 файл.) |
| 723 | 12-04 00:34 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1830..2214 (r11) | 1 | 0.019 | 32.309 | ok → h9r.png.d/ (1 файл.) |
| 724 | 12-04 00:57 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1712..2677 (r11) | 1 | 0.044 | 32.353 | ok → l2.png.d/ (1 файл.) |
| 725 | 12-04 00:57 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 2467..2767 (r11) | 1 | 0.005 | 32.358 | ok → l3.png.d/ (1 файл.) |
| 726 | 12-04 00:59 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 430..750 (r11) | 1 | 0.007 | 32.365 | ok → n2.png.d/ (1 файл.) |
| 727 | 12-04 00:59 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 460..660 (r11) | 1 | 0.002 | 32.367 | ok → n3.png.d/ (1 файл.) |
| 728 | 12-04 10:28 | `fal-ai/flux-general/inpainting` | PIER-1: панорама одним кадром (r15) | 1 | 0.157 | 32.524 | ok → P1/ (1 файл.) |
| 729 | 12-04 10:29 | `fal-ai/flux-general/inpainting` | PIER-1: панорама одним кадром, ближе к блокауту (r15) | 1 | 0.157 | 32.681 | ok → P2/ (1 файл.) |
| 730 | 12-04 10:30 | `fal-ai/flux-general/inpainting` | PIER-1: мостки и будка по блокауту поверх цельного кадра (r15) | 1 | 0.157 | 32.838 | ok → P3/ (1 файл.) |
| 731 | 12-04 10:31 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 750..1010 (r11) | 1 | 0.003 | 32.841 | ok → P5.png.d/ (1 файл.) |
| 732 | 12-04 10:32 | `fal-ai/esrgan` | PIER-1: увеличение панорамы x2 (r15) | 1 | 0.010 | 32.851 | ok → P4up/ (1 файл.) |
| 733 | 12-04 10:33 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 210..594 (r11) | 1 | 0.010 | 32.861 | ok → tv3.png.d/ (1 файл.) |
| 734 | 12-04 10:35 | `fal-ai/flux-general/inpainting` | PATH-1: панорама одним кадром (r15) | 1 | 0.157 | 33.018 | ok → T1/ (1 файл.) |
| 735 | 12-04 10:35 | `fal-ai/flux-general/inpainting` | PATH-1: панорама одним кадром, проба 2 (r15) | 1 | 0.157 | 33.175 | ok → T2/ (1 файл.) |
| 736 | 12-04 10:37 | `fal-ai/flux-general/inpainting` | PATH-1: башня, дом, сарай и мостки по блокауту (r15) | 1 | 0.157 | 33.332 | ok → T4/ (1 файл.) |
| 737 | 12-04 10:39 | `fal-ai/esrgan` | PATH-1: увеличение панорамы x2 (r15) | 1 | 0.010 | 33.342 | ok → T2up/ (1 файл.) |
| 738 | 12-04 10:41 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1700..2400 (r11) | 1 | 0.046 | 33.388 | ok → P8r.png.d/ (1 файл.) |
| 739 | 12-04 10:41 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1700..2400 (r11) | 1 | 0.092 | 33.480 | ok → T4r.png.d/ (1 файл.) |
| 740 | 12-04 10:42 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1700..2400 (r11) | 1 | 0.092 | 33.572 | ok → T4r.png.d/ (1 файл.) |
| 741 | 12-04 10:43 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1550..2550 (r11) | 1 | 0.067 | 33.639 | ok → T5r.png.d/ (1 файл.) |
| 742 | 12-04 10:45 | `fal-ai/flux-general/inpainting` | PATH-1: одним кадром, тропа к мосткам (r15) | 1 | 0.157 | 33.796 | ok → T6/ (1 файл.) |
| 743 | 12-04 10:45 | `fal-ai/esrgan` | PATH-1: увеличение панорамы x2 (r15) | 1 | 0.010 | 33.806 | ok → T6up/ (1 файл.) |
| 744 | 12-04 10:48 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 2350..3250 (r11) | 1 | 0.019 | 33.825 | ok → T9u.png.d/ (1 файл.) |
| 745 | 12-04 10:49 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1700..2400 (r11) | 1 | 0.051 | 33.876 | ok → T10r.png.d/ (1 файл.) |
| 746 | 12-04 10:50 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 0..1024 (r11) | 1 | 0.079 | 33.955 | ok → nd2.png.d/ (1 файл.) |
| 747 | 12-04 11:00 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 2120..3970 (r11) | 1 | 0.068 | 34.023 | ok → P11a.png.d/ (1 файл.) |
| 748 | 12-04 11:01 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 100..1640 (r11) | 1 | 0.057 | 34.080 | ok → P11.png.d/ (1 файл.) |
| 749 | 12-04 11:02 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 480..800 (r11) | 1 | 0.010 | 34.090 | ok → P12.png.d/ (1 файл.) |
| 750 | 12-04 11:06 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 800..1360 (r11) | 1 | 0.017 | 34.107 | ok → P13.png.d/ (1 файл.) |
| 751 | 12-04 11:06 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 800..1360 (r11) | 1 | 0.019 | 34.126 | ok → P13.png.d/ (1 файл.) |
| 752 | 12-04 11:11 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1500..2050 (r11) | 1 | 0.015 | 34.141 | ok → T13.png.d/ (1 файл.) |
| 753 | 12-04 11:12 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1400..1900 (r11) | 1 | 0.010 | 34.151 | ok → T14.png.d/ (1 файл.) |
| 754 | 12-04 11:16 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1450..1800 (r11) | 1 | 0.006 | 34.157 | ok → P15.png.d/ (1 файл.) |
| 755 | 12-04 11:20 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 3400..3900 (r11) | 1 | 0.015 | 34.172 | ok → P16a.png.d/ (1 файл.) |
| 756 | 12-04 11:20 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 220..700 (r11) | 1 | 0.014 | 34.186 | ok → P16.png.d/ (1 файл.) |
| 757 | 12-04 11:20 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 220..700 (r11) | 1 | 0.014 | 34.200 | ok → P16.png.d/ (1 файл.) |
| 758 | 12-04 11:25 | `fal-ai/flux-general/inpainting` | PATH-1 полоса панорамы 1450..1900 (r11) | 1 | 0.008 | 34.208 | ok → T16.png.d/ (1 файл.) |
| 759 | 12-04 11:51 | `fal-ai/flux-general/inpainting` | GATE-2: одним кадром по блокауту (r16) | 1 | 0.157 | 34.365 | ok → P2/ (1 файл.) |
| 760 | 12-04 11:52 | `fal-ai/flux-general/inpainting` | GATE-1: одним кадром по блокауту (r16) | 1 | 0.157 | 34.522 | ok → P1/ (1 файл.) |
| 761 | 12-04 11:56 | `fal-ai/flux-general/inpainting` | ALLEY-1: панорама одним кадром (r16) | 1 | 0.157 | 34.679 | ok → A1/ (1 файл.) |
| 762 | 12-04 11:56 | `fal-ai/flux-general/inpainting` | GATE-1: одним кадром от старой панорамы по блокауту (r16) | 1 | 0.157 | 34.836 | ok → P1b/ (1 файл.) |
| 763 | 12-04 11:56 | `fal-ai/flux-general/inpainting` | GATE-2: одним кадром от старой панорамы по блокауту (r16) | 1 | 0.157 | 34.993 | ok → P2b/ (1 файл.) |
| 764 | 12-04 11:57 | `fal-ai/esrgan` | ALLEY-1: увеличение панорамы x2 (r16) | 1 | 0.010 | 35.003 | ok → A1up/ (1 файл.) |
| 765 | 12-04 11:57 | `fal-ai/flux-general/inpainting` | GATE-1: одним кадром от старой панорамы по блокауту (r16) | 1 | 0.157 | 35.160 | ok → P1c/ (1 файл.) |
| 766 | 12-04 11:57 | `fal-ai/flux-general/inpainting` | GATE-2: одним кадром от старой панорамы по блокауту (r16) | 1 | 0.157 | 35.317 | ok → P2c/ (1 файл.) |
| 767 | 12-04 11:58 | `fal-ai/esrgan` | GATE-1: увеличение панорамы x2 (r16) | 1 | 0.010 | 35.327 | ok → U1/ (1 файл.) |
| 768 | 12-04 11:58 | `fal-ai/esrgan` | GATE-2: увеличение панорамы x2 (r16) | 1 | 0.010 | 35.337 | ok → U2/ (1 файл.) |
| 769 | 12-04 12:02 | `fal-ai/flux-general/inpainting` | ALLEY-1 озеро слева полоса 540..1420 (r16) | 1 | 0.024 | 35.361 | ok → C3.png.d/ (1 файл.) |
| 770 | 12-04 12:02 | `fal-ai/flux-general/inpainting` | ALLEY-1 газон справа полоса 3260..3820 (r16) | 1 | 0.012 | 35.373 | ok → C4.png.d/ (1 файл.) |
| 771 | 12-04 12:04 | `fal-ai/flux-general/inpainting` | GATE-1: шов 0/360 полосой 1700..2500 (r16) | 1 | 0.054 | 35.427 | ok → C3r.png.d/ (1 файл.) |
| 772 | 12-04 12:05 | `fal-ai/flux-general/inpainting` | ALLEY-1: земля и небо одним кадром вокруг прежних построек (r16) | 1 | 0.157 | 35.584 | ok → A2/ (1 файл.) |
| 773 | 12-04 12:06 | `fal-ai/flux-general/inpainting` | ALLEY-1: земля и небо поверх сборки, сила 0.6 (r16) | 1 | 0.157 | 35.741 | ok → A3/ (1 файл.) |
| 774 | 12-04 12:11 | `fal-ai/flux-general/inpainting` | ALLEY-1 справа: газон вместо стены и будки полоса 3150..3700 (r16) | 1 | 0.012 | 35.753 | ok → D3.png.d/ (1 файл.) |
| 775 | 12-04 12:28 | `fal-ai/flux-general/inpainting` | ALLEY-1 справа: деревья аллеи, гармонизация полоса 3180..3700 (r16) | 1 | 0.033 | 35.786 | ok → D3b.png.d/ (1 файл.) |
| 776 | 12-04 12:57 | `fal-ai/flux-general/inpainting` | GATE-2: ящик для ключей, проба ИИ — отклонена (r16) | 1 | 0.016 | 35.802 | ok → D4.png.d/ (1 файл.) |
| 777 | 12-04 13:03 | `fal-ai/flux-general/inpainting` | GATE-2: вешалка (r16) | 1 | 0.079 | 35.881 | ok → E1_vr.png.d/ (1 файл.) |
| 778 | 12-04 13:07 | `fal-ai/flux-general/inpainting` | GATE-2: зонт (r16) | 1 | 0.079 | 35.960 | ok → E2_vr.png.d/ (1 файл.) |
| 779 | 12-04 13:09 | `fal-ai/flux-general/inpainting` | GATE-2: пейзаж в раме (r16) | 1 | 0.079 | 36.039 | ok → Fpaint_vr.png.d/ (1 файл.) |
| 780 | 12-04 13:10 | `fal-ai/flux-general/inpainting` | GATE-2: кресло, плед, ковёр, полка, пейзаж (r16) | 1 | 0.079 | 36.118 | ok → Fa2_vr.png.d/ (1 файл.) |
| 781 | 12-04 13:11 | `fal-ai/flux-general/inpainting` | GATE-2: корзина с дровами и кочерга (r16) | 1 | 0.079 | 36.197 | ok → Fb_vr.png.d/ (1 файл.) |
| 782 | 12-04 13:12 | `fal-ai/flux-general/inpainting` | GATE-2: корзина с дровами и кочерга, 2-й вариант (r16) | 1 | 0.079 | 36.276 | ok → Fb2_vr.png.d/ (1 файл.) |
| 783 | 12-04 13:14 | `fal-ai/flux-general/inpainting` | GATE-2: герань и мелочи на столе (r16) | 1 | 0.079 | 36.355 | ok → Fc_vr.png.d/ (1 файл.) |
| 784 | 12-04 13:14 | `fal-ai/flux-general/inpainting` | GATE-2: стакан, чернильница, пресс-папье (r16) | 1 | 0.079 | 36.434 | ok → Fd_vr.png.d/ (1 файл.) |
| 785 | 12-04 13:15 | `fal-ai/flux-general/inpainting` | GATE-2: стакан, чернильница, пресс-папье, 2-й вариант (r16) | 1 | 0.079 | 36.513 | ok → Fe_vr.png.d/ (1 файл.) |
| 786 | 12-04 13:27 | `fal-ai/flux-general/inpainting` | ALLEY-1 крона у флигеля полоса 3130..3450 (r16) | 1 | 0.015 | 36.528 | ok → D3e.png.d/ (1 файл.) |
| 787 | 12-04 14:00 | `fal-ai/flux-general/inpainting` | GATE-2: ящик для ключей, живописный проход (r16) | 1 | 0.079 | 36.607 | ok → pv_ai1.png.d/ (1 файл.) |
| 788 | 12-04 14:01 | `fal-ai/flux-general/inpainting` | GATE-2: ящик для ключей, фактура дуба (r16) | 1 | 0.079 | 36.686 | ok → pv_ai2.png.d/ (1 файл.) |
| 789 | 12-04 15:54 | `fal-ai/flux-general/inpainting` | PATH-1: низ стены крыла и тропа у башни после переноса дома с ALLEY (r17) | 1 | 0.024 | 36.710 | ok → F1.png.d/ (1 файл.) |
| 790 | 12-04 15:55 | `fal-ai/flux-general/inpainting` | PATH-1: низ стены крыла и тропа у башни, вариант 2 (r17) | 1 | 0.024 | 36.734 | ok → F2.png.d/ (1 файл.) |
| 791 | 12-04 15:56 | `fal-ai/flux-general/inpainting` | PATH-1: тропа вверх к башне (к развилке) (r17) | 1 | 0.024 | 36.758 | ok → F4.png.d/ (1 файл.) |
| 792 | 12-04 16:00 | `fal-ai/flux-general/inpainting` | PIER-1: убрать моторную лодку с человеком у берега (r17) | 1 | 0.014 | 36.772 | ok → Q1.png.d/ (1 файл.) |
| 793 | 12-04 16:01 | `fal-ai/flux-general/inpainting` | PIER-1: вода между мостками и сараем без размытых заплат (r17) | 1 | 0.061 | 36.833 | ok → Q2.png.d/ (1 файл.) |
| 794 | 12-04 16:12 | `fal-ai/flux-general/inpainting` | PATH-1: деревья у торца крыла и свес крыши (r17) | 1 | 0.015 | 36.848 | ok → P6.png.d/ (1 файл.) |
| 795 | 12-04 17:31 | `fal-ai/flux-general/inpainting` | PATH-1: гравийная тропа вверх по склону к развилке (r18) | 1 | 0.005 | 36.853 | ok → G1.png.d/ (1 файл.) |
| 796 | 12-04 18:25 | `fal-ai/flux-general/inpainting` | ALLEY-1: деревья аллеи цельные, без обрубков VP-ALLEY-1 правка части вида yaw 128.0 pitch 28.0 (r19) | 1 | 0.079 | 36.932 | ok → A1.jpg.d/ (1 файл.) |
| 797 | 12-04 18:26 | `fal-ai/flux-general/inpainting` | PIER-1: убрать каменные обломки в воде у мостков (r18) | 1 | 0.018 | 36.950 | ok → R1.png.d/ (1 файл.) |
| 798 | 12-04 18:29 | `fal-ai/flux-general/inpainting` | ALLEY-1: дерево у калитки цельное, обломок за стенкой убран VP-ALLEY-1 правка части вида yaw 85.0 pitch 30.0 (r19) | 1 | 0.079 | 37.029 | ok → A2.jpg.d/ (1 файл.) |
| 799 | 12-04 18:29 | `fal-ai/flux-general/inpainting` | PIER-1: вода на месте обломков, мягкая текстура (r18) | 1 | 0.018 | 37.047 | ok → R3.png.d/ (1 файл.) |
| 800 | 12-04 18:30 | `fal-ai/flux-general/inpainting` | ALLEY-1: дерево у калитки цельное (повтор) VP-ALLEY-1 правка части вида yaw 85.0 pitch 30.0 (r19) | 1 | 0.079 | 37.126 | ok → A2b.jpg.d/ (1 файл.) |
| 801 | 12-04 18:31 | `fal-ai/flux-general/inpainting` | ALLEY-1: дерево у калитки цельное (повтор 2) VP-ALLEY-1 правка части вида yaw 85.0 pitch 30.0 (r19) | 1 | 0.079 | 37.205 | ok → A2c.jpg.d/ (1 файл.) |
| 802 | 12-04 18:32 | `fal-ai/flux-general/inpainting` | ALLEY-1: дерево у калитки — ствол продолжен в крону VP-ALLEY-1 правка части вида yaw 85.0 pitch 30.0 (r19) | 1 | 0.079 | 37.284 | ok → A2d.jpg.d/ (1 файл.) |
| 803 | 12-04 18:32 | `fal-ai/flux-general/inpainting` | ALLEY-1: деревья у ворот — чёткие кроны, без обрубков VP-ALLEY-1 правка части вида yaw 195.0 pitch 25.0 (r19) | 1 | 0.079 | 37.363 | ok → A3.jpg.d/ (1 файл.) |
| 804 | 12-04 18:36 | `fal-ai/flux-general/inpainting` | ALLEY-1: башня ровной ширины до земли, корпус с едиными этажами VP-ALLEY-1 правка части вида yaw 45.0 pitch 15.0 (r19) | 1 | 0.079 | 37.442 | ok → H1.jpg.d/ (1 файл.) |
| 805 | 12-04 18:40 | `fal-ai/flux-general/inpainting` | ALLEY-1: кроны аллеи целиком в кадре (без края вида) VP-ALLEY-1 правка части вида yaw 130.0 pitch 42.0 (r19) | 1 | 0.079 | 37.521 | ok → T1.jpg.d/ (1 файл.) |
| 806 | 12-04 18:41 | `fal-ai/flux-general/inpainting` | ALLEY-1: деревья у ворот — чёткие кроны, без края вида VP-ALLEY-1 правка части вида yaw 198.0 pitch 42.0 (r19) | 1 | 0.079 | 37.600 | ok → T2.jpg.d/ (1 файл.) |
| 807 | 12-04 18:50 | `fal-ai/flux-general/inpainting` | ALLEY-1: деревья у ворот — чёткие кроны (без края вида) VP-ALLEY-1 правка части вида yaw 195.0 pitch 25.0 (r19) | 1 | 0.079 | 37.679 | ok → K1.jpg.d/ (1 файл.) |
| 808 | 12-04 18:55 | `fal-ai/flux-general/inpainting` | ALLEY-1: стык крон аллеи (край вида) — кроны с естественным контуром VP-ALLEY-1 правка части вида yaw 172 pitch 40 (r19) | 1 | 0.079 | 37.758 | ok → M2.jpg.d/ (1 файл.) |
| 809 | 12-04 19:38 | `fal-ai/flux-general/inpainting` | ALLEY-1: правый край крон аллеи — естественный контур (без рваного края) VP-ALLEY-1 правка части вида yaw 158 pitch 40 (r19) | 1 | 0.079 | 37.837 | ok → M3.jpg.d/ (1 файл.) |
| 810 | 12-04 19:38 | `fal-ai/flux-general/inpainting` | ALLEY-1: правый край крон аллеи — естественный контур (2) VP-ALLEY-1 правка части вида yaw 158 pitch 40 (r19) | 1 | 0.044 | 37.881 | ok → M4.jpg.d/ (1 файл.) |
| 811 | 12-04 19:50 | `fal-ai/flux-general/inpainting` | PIER-1: берег, сарай у начала укороченных мостков, одним кадром (r20) | 1 | 0.157 | 38.038 | ok → E1/ (1 файл.) |
| 812 | 12-04 19:50 | `fal-ai/flux-general/inpainting` | PIER-1: берег и сарай у начала мостков, проба 2 (r20) | 1 | 0.157 | 38.195 | ok → E2/ (1 файл.) |
| 813 | 12-04 19:53 | `fal-ai/esrgan` | PIER-1: увеличение x2 (r20) | 1 | 0.010 | 38.205 | ok → E2up/ (1 файл.) |
| 814 | 12-04 19:56 | `fal-ai/flux-general/inpainting` | PIER-1: берег и сарай, проход по склейке (r20) | 1 | 0.157 | 38.362 | ok → E3/ (1 файл.) |
| 815 | 12-04 19:56 | `fal-ai/esrgan` | PIER-1: увеличение x2, проход 2 (r20) | 1 | 0.010 | 38.372 | ok → E3up/ (1 файл.) |
| 816 | 12-04 19:57 | `fal-ai/flux-general/inpainting` | PIER-1: башня на холме и шов панорамы за сараем (r20) | 1 | 0.033 | 38.405 | ok → C3r.png.d/ (1 файл.) |
| 817 | 12-04 20:00 | `fal-ai/flux-general/inpainting` | PIER-1: сарай у начала мостков, дверь с замком (r20) | 1 | 0.041 | 38.446 | ok → C5r.png.d/ (1 файл.) |
| 818 | 12-04 20:05 | `fal-ai/flux-general/inpainting` | PATH-1: короткие мостки и сарай у их начала (r20) | 1 | 0.013 | 38.459 | ok → path_r20a.png.d/ (1 файл.) |
| 819 | 12-06 05:33 | `fal-ai/flux-general/inpainting` | PATH-1: голое дерево у сарая, цельные ветки (r27 К3) | 1 | 0.042 | 38.501 | ok → p1_2.png.d/ (1 файл.) |
| 820 | 12-06 05:34 | `fal-ai/flux-pro/kontext` | PATH-1: голое дерево у сарая, правка Kontext (r27 К3) | 1 | 0.040 | 38.541 | ok → p1_2.png.d/ (1 файл.) |
| 821 | 12-06 05:39 | `fal-ai/flux-pro/kontext` | GATE-1: крона в проёме ворот, правый край (r27 О1) | 1 | 0.040 | 38.581 | ok → g1_1.png.d/ (1 файл.) |
| 822 | 12-06 05:43 | `fal-ai/flux-pro/kontext` | GATE-1: проезд за воротами и низ створок (r27 О3) | 1 | 0.040 | 38.621 | ok → g1_4.png.d/ (1 файл.) |
| 823 | 12-06 05:44 | `fal-ai/flux-pro/kontext` | GATE-1: створки и проезд за воротами, 2-я попытка (r27 О3) | 1 | 0.040 | 38.661 | ok → g1_4b.png.d/ (1 файл.) |
| 824 | 12-06 05:51 | `fal-ai/flux-pro/kontext` | PIER-1: бурая полоса у берега → вода и берег (r27 О9) | 1 | 0.040 | 38.701 | ok → pi_1.png.d/ (1 файл.) |
| 825 | 12-06 05:58 | `fal-ai/flux-pro/kontext` | PIER-1: берег справа, склон и кромка у воды (r27 О7) | 1 | 0.040 | 38.741 | ok → pi_4.png.d/ (1 файл.) |
| 826 | 12-06 06:40 | `fal-ai/flux-pro/kontext` | PATH-1: вода у правого берега и дальний берег (r28 Р1) | 1 | 0.040 | 38.781 | ok → p1_1.png.d/ (1 файл.) |
| 827 | 12-06 06:46 | `fal-ai/flux-pro/kontext` | PATH-1: ближняя стена дома, чёткая кладка и окна (r28 Р2) | 1 | 0.040 | 38.821 | ok → p1_2.png.d/ (1 файл.) |
| 828 | 12-06 06:50 | `fal-ai/flux-pro/kontext` | PIER-1: деревья на берегу, ветви и листва (r28 Р3) | 1 | 0.040 | 38.861 | ok → pi_1.png.d/ (1 файл.) |
| 829 | 12-06 06:54 | `fal-ai/flux-pro/kontext` | PIER-1: деревья на склоне справа, ветви и листва (r28 Р3) | 1 | 0.040 | 38.901 | ok → pi_2.png.d/ (1 файл.) |
| 830 | 12-06 06:57 | `fal-ai/flux-pro/kontext` | PIER-1: деревья на склоне справа, 2-я попытка (r28 Р3) | 1 | 0.040 | 38.941 | ok → pi_2.png.d/ (1 файл.) |
| 831 | 12-06 07:01 | `fal-ai/flux-pro/kontext` | PIER-1: деревья за сараем, ветви и листва (r28 Р3) | 1 | 0.040 | 38.981 | ok → pi_3.png.d/ (1 файл.) |
| 832 | 12-06 07:08 | `fal-ai/flux-pro/kontext` | ALLEY-2: кромка газона и гравия, вид -70/-40 (r28 Р4) | 1 | 0.040 | 39.021 | ok → a2_k1.png.d/ (1 файл.) |
| 833 | 12-06 14:31 | `fal-ai/flux-pro/kontext` | ALLEY-1: крыло справа от башни одним зданием (r31) | 1 | 0.040 | 39.061 | ok → k1/ (1 файл.) |
| 834 | 12-06 14:38 | `fal-ai/flux-general/inpainting` | ALLEY-1: фасад крыла одним куском, seed 3102 (r31) | 1 | 0.079 | 39.140 | ok → s3102/ (1 файл.) |
| 835 | 12-06 14:38 | `fal-ai/flux-general/inpainting` | ALLEY-1: фасад крыла одним куском, seed 3102 (r31) | 1 | 0.079 | 39.219 | ok → s3102/ (1 файл.) |
| 836 | 12-06 19:18 | `fal-ai/flux-general/inpainting` | ALLEY-1: крыло по новому каркасу одним кадром, seed 3301 (r33) | 1 | 0.091 | 39.310 | ok → s3301_1.0_0.65/ (1 файл.) |
| 837 | 12-06 19:22 | `fal-ai/flux-general/inpainting` | ALLEY-1: крыло по новому каркасу одним кадром, seed 3302 (r33) | 1 | 0.091 | 39.401 | ok → s3302_0.88_0.6/ (1 файл.) |
| 838 | 12-06 19:22 | `fal-ai/flux-general/inpainting` | ALLEY-1: крыло по новому каркасу одним кадром, seed 3303 (r33) | 1 | 0.091 | 39.492 | ok → s3303_0.88_0.6/ (1 файл.) |

## Раунд 3 (03.12): чистые панорамы, предметы, портреты, знаки резьбой

Итого раунда ≈ **$6.9** (строки раунда 3 выше), всего по журналу **$16.88** (потолок $30, порог отчёта $25).

Что сделано и как:
- **Панорамы зоны 1 (все 6)** — `tools/pano_seq.py clean`: Kontext по кольцу из 8 видов (pitch 8, fov 100) + 4 вида вниз и надир
  (GATE-2 — и вверх), промпт только «убрать дефекты» (без описания сцены — иначе Kontext придумывает предметы); затем
  точечные правки `patch` (GATE-1 фронтон, ALLEY-1 верх башни, ALLEY-2 сарай, дерево в чаше фонтана → каменная сова,
  листва на крыше, GATE-2 мазок), `sky` (гладкое небо выше ~35°), `wrapseam` (шов на yaw 180).
  Новые доводочные скрипты без затрат: `tools/pano_skygrad.py` (верх неба — ровный градиент, без колец «вихря»),
  `tools/pano_skyfill.py` (пятно неба заливается гладкой подгонкой, деревья не трогаются), `tools/pano_vseam.py`
  (вертикальный перепад света внутри панорамы). Зоны касаний проверены наложением (медианы 0–0.35°; гравий ALLEY 1.18° и
  выход PIER→PATH 2.9° — зоны на текстуре грунта, края там слабые).
- **Крупный план PZ-PIER-01** — `tools/cu_paint.py` (Kontext весь кадр + предметы по маскам ID-прохода, пальто/зюйдвестка/лужи —
  flux inpainting); рамки предметов прежние.
- **Предметы** — `tools/item_paint.py`, `tools/icon_finish.py`; донце совы `assets/items/owl_base.png`; слои ключа и пальто.
- **Портреты** (Марта, Вероника, Феликс, Клара) — те же 3D-модели + проход лица Kontext, вырезка BiRefNet:
  `art_src/render_portraits.gd`, `tools/portrait_finish.py` → `assets/portraits/`.
- **Знаки на медальонах и чашах** — `tools/sign_paint.py`: форма знака движка → Kontext «резьба в камне» (выразительный и
  выветренный стиль) → текстура-код света для `relief.gdshader`; ложная поилка (сложный) — тот же метод.

Не сработало (деньги потрачены, результат не используется): текстура окна «чаша крупно» (не та геометрия); правка Kontext
шва у пруда ALLEY-2 (Kontext повторил шов — исправлено скриптом); перезапуск чистки с «круговым» полем света
(дал полосы и потерю кроны — откат).

## Раунд 4, программист B (03.12): вступление, чаша крупно, билет

Строки 374–386, **$0.52** (13 запросов; строка 375 — пустой ответ, учтена как потраченная). Всего по журналу **$17.40**.
Модель `fal-ai/flux-pro/kontext/text-to-image` (картинки) и `fal-ai/flux-pro/kontext` (только «убрать дефекты»).
Исходники — `game/art_src/b_r4/<имя>/00.png`, готовое:
- вступление S1, S2, S4, S5 — `assets/intro/intro_s*_*.webp` (S1: вырезки на стене размыты, чтобы не читались «слова»;
  S4: Kontext убрал вторую сову и номер на табличке, оставшаяся сова возвращена из исходника по маске;
  S5: Kontext убрал современную жёлтую разметку перрона — со второй попытки, первая дала пересвет и не используется);
- S3 — стол `assets/intro/intro_s3_desk.webp`, на нём донце совы `assets/items/owl_base.png` + знаки резьбой (движок);
- чаша крупно — гранит `assets/cu/bowl_granite.webp` (тон подогнан к камню чаш; вторая попытка «крупный гранит» вышла
  терраццо и не используется);
- билет — старый картон `assets/items/ticket_paper.webp` (первая попытка 21:9 — пустой ответ).

## Раунд 5, программист B (03.12): головоломки GATE-01, GATE-03, ALLEY-01 — подложки

Строки 387–395, **$0.36** (9 запросов); итог журнала после строки 395 — **$17.76**. Лимит раунда $1.20 не превышен.
Модель `fal-ai/flux-pro/kontext/text-to-image` (текстуры) и `fal-ai/flux-pro/kontext` (одна чистка «убрать дефекты»).
Исходники — `game/art_src/b_r5/<имя>/00.png`, готовое (только подложки, экраны собирает движок):
- латунь кодового замка — `assets/puzzles/lock_brass.webp` (обрезка, состаривание, синие царапины приведены к латуни);
- дуб ящика — `assets/puzzles/box_oak.webp` (затемнён и обесцвечен);
- эмалевый циферблат в латунном ободе — `assets/puzzles/clock_dial.webp` (вырезан по кругу; цифры и стрелки — движок);
- мокрая земля аллеи — `assets/puzzles/alley_earth.webp` (вторая попытка gravel2 + чистка Kontext «убрать дефекты»);
- трава у дорожки — `assets/puzzles/alley_grass.webp` (вторая попытка).
Не используются: первая земля и трава (не тот материал), стенка гранитной чаши (стр. 392: вышла гранитной кладкой с водой, чаша крупно оставлена на граните раунда 4).

## Раунд 5, художник (03.12): швы, призрак и пальто на мостках, небо (приёмка r4: 1, 2, 16–19, 22, 23)

Строки 396–404, **$0.36** (9 запросов Kontext pro, лимит раунда $1.30). Всего по журналу — по последней строке таблицы.
Скрипты и параметры — `game/art_src/painted/r5/` (запросы — `fal_log.py`, сам дописывает строку сюда и не даёт выйти за лимит;
трата раунда — `spend_r5.txt`). Kontext везде — узкая правка одного вида (`kpatch.py`): в панораму идёт только то, что
изменилось, внутри рамки; для «резкости» с `lowfreq` — свет и цвет остаются от исходника, от Kontext берётся только деталь.
- **VP-ALLEY-2, шов yaw ~337 (блокер 1)** — бесплатно, `fix_alley2_seam.py`: небо и дымка за кроной заново из гладкой
  модели чистого неба вокруг (ниже линии горы/холма ничего не трогается), «висящая скала» убрана, отрезанная левая
  половина кроны достроена отражением правой (уже и ниже — без симметрии). Шов yaw ~225 (17) — Kontext «одинаковая
  резкость, без тёмной полосы на дорожке», только нижняя часть вида.
- **VP-PIER-1 (блокер 2)** — дерево в воде убрано Kontext (вместе с отражением); тонкая ветка без кроны в небе и полоса
  засветки у башни — бесплатно (`fixlib.sky_clean`); бирюзовая вертикальная полоса на горе и воде справа — бесплатно
  (`pier_teal.py`, сдвиг цветности); правка Kontext «ровный свет на горе» (стр. 397) **не используется** — дала прямоугольную
  заплатку. Серая полоса-призрак — это туман и рябь движка по маске эффектов каркаса, которая не совпадает с росписью
  (мостки и сарай считались водой): маска `assets/pano_fx/pan_pier_n1_day_fx.png` пересчитана по росписи
  (`fx_from_paint.py`: дерево и тёплые отражения — не вода, у горизонта вес воды снижен, небо — только настоящее небо).
  Тот же пересчёт — для VP-PATH-1 (туман лежал на крыше сарая), VP-GATE-1 и VP-ALLEY-1 (у VP-ALLEY-2 эффектов нет).
  Рябь на прудах GATE-1 и PATH-1 от этого почти пропала (тёплые отражения считаются «не водой») — сознательно: лучше
  без ряби, чем туман и рябь на постройках.
  Пальто: слой `assets/layers/MARK-PIER-COAT_at_pier_at_VP-PIER-1.png` подогнан под доски в новом месте
  (`coat_layer.py`); само место (крупно, в центре мостков) — правка `item_layers.yaml`, её делает директор.
- **Небо всех уличных точек, кроме VP-ALLEY-1** (18, 19, 23) — бесплатно, `skyfix.py` + `fixlib.sky_global`: выше линии
  горизонта каждого столбца небо — гладкая модель самого себя (полиномы по высоте, сглаживание вбок), мелкие острова
  «листвы без ствола» внутри неба считаются небом, солнце и облака у горизонта не трогаются; шов на yaw 180 смягчён.
  VP-ALLEY-1 оставлена как была: там тот же приём дал бирюзовые пятна у башни.
- **VP-PATH-1 (18)** — Kontext: клок листвы на коньке крыши убран (часы на башне сохранены — рамка правки их обходит).
- **VP-GATE-2 (16, 22)** — Kontext тремя узкими правками: за окном настоящий вид на осенние холмы и без серого круга;
  стык штукатурки и кирпича — неровный отбитый край, без размытых лучей (ящик для ключей не трогался — рамка обходит его);
  круглая «заплатка» (диск с тенью) на полу убрана; второй ровный стык (запад, над столом) — тоже отбитый край (стр. 404).
- **VP-GATE-1 (23)** — Kontext «гравий резкий» внизу (только деталь, свет исходника); лиловые полосы гравия остались.
  Мягкая вертикальная полоса в небе (yaw ~136) — бесплатно, `fixlib.sky_clean`.

## Раунд 5b, программист B (03.12): ALLEY-01 — подложка развилки

Строки 405–409, **$0.20** (5 запросов); итог журнала после строки 409 — **$18.32**. За раунд 5 у B всего $0.56 из $1.20.
Исходники — `game/art_src/b_r5/{pathfull,mud,drive,lawn,ground_fix}/00.png`; сборка — `game/art_src/b_r5/alley_comp.py` → Kontext → `alley_finish.py` (пути внутри скриптов — к scratchpad, поправить при повторе)
(газон `lawn` + грязь `mud` + гравий `drive`, рваные края тропы шумом, затем Kontext «убрать дефекты» — `ground_fix`;
поверх него возвращена мелкая фактура грязи, листья с газона, грязь вынесена на аллею, колеи шин вдавлены в гравий).
Готово: `assets/puzzles/alley_ground.webp` (1600×720, весь кадр). Отпечатки, ямки с водой и затоптанное рисует движок.
Не используются: `pathfull` (тропа поперёк кадра и лужа — взят только как проба), `alley_earth` удалён.

## Раунд 5, художник, доработка (03.12): дерево на развилке, пальто на мостках

Строки 410–411, **$0.08** (2 запроса); у художника за раунд 5 всего **$0.44** из $1.30; итог журнала после строки 411 — **$18.40**.
- **VP-ALLEY-2 (1)** — правое дерево (yaw ~330) перерисовано Kontext целиком: цельная мягкая крона, ствол и корни на месте,
  небо ровное, линия дальних холмов идёт за стволом без разрыва и без светлого прямоугольника (стр. 411; стр. 410 —
  проба с узким видом, дерево съехало влево, не используется). Конфиг `r5/k/a2_tree2.json`. В маске эффектов
  (`pano_fx/pan_alley_fork_day_fx.png`, yaw 305–355) крона и небо приведены к новой картине.
- **Пальто (2)** — слой `MARK-PIER-COAT_at_pier_at_VP-PIER-1.png` вырезан из картинки загадки (`cu/cu_pier_scene_v14.jpg`):
  то же бежевое двубортное пальто с тёмной подкладкой и коричневой шляпой; сжато под низкий взгляд с мостков (шляпа меньше,
  чем плоское пальто), свет подогнан к доскам, мягкая тень на доски. Бесплатно, `r5/coat_from_cu.py PANO 0 -21 16`.
  Место для блокаута: yaw 0, pitch −21, ширина 16°, высота 5.23° (картинка 980×343).

## Раунд 6, художник (03.12): штукатурка в сторожке, пальто вписано в сцену, второй сарай (приёмка r5: Н1, Н2, вопрос)

Строки 412–417, **$0.24** (6 запросов); у художника за раунды 5–6 всего **$0.68** из $1.30; итог журнала после строки 417 — **$18.64**.
- **Н1, VP-GATE-2 (270–315°)** — Kontext не справился (стр. 415–417: «панели» оставлял или превращал в кирпичную колонну, убирал
  рейку) — не используются. Сделано бесплатно скриптами `r5/wallfix.py` (`r5/w/g2b.json`, `g2a.json`, `g2a2.json`): плоские листы
  заменены той же шершавой известковой штукатуркой — их свет сведён к штукатурке вокруг, мелкий рельеф взят с фактурного участка
  стены, рейка, труба и провод сохранены; ровных краёв нет. Ниша между кирпичом (yaw ~233–246) — `r5/plaster_break.py`
  (`r5/w/g2c_break.json`): штукатурка обломана у кирпича неровным краем с кромкой и тенью от неё.
- **Н2, пальто** — слой заново: `r5/coat_from_cu.py PANO 0.01 -21 19.99 6.99` (под место, выставленное программистом; тёплый
  вечерний свет досок, полосы теней перил продолжены по пальто, тень касания под краем; сукно сверху сухое — это улика, spec)
  → `r5/coat_harmonize.py … --apply`: один проход Kontext по составному виду (стр. 412), назад в слой — с альфой слоя, свет вида
  возвращён. Форма и место не менялись.
- **Второй сарай** — маленький сарай в конце мостков (yaw ~357) убран (стр. 414; стр. 413 — добавил шест с сетью, не используется):
  за ним вода, камыш, деревья; лодка у мостков стала светлой лодкой в камыше. Маска эффектов мостков пересобрана `fx_from_paint.py`.

## Раунд 8, художник (03.12): образцы ключевых предметов (строки 418–444)

Расход раунда на этом этапе **$1.35** (лимит раунда $10). Всего по журналу — в последней строке таблицы.

- Виды блокаута для образцов: `art_src/render_guides.gd` и копия со свободной камерой `art_src/painted/r5/render_sample.gd`
  (`--eye=x;y;z`, для башни целиком). Генерация: `art_src/painted/r8/sample.py` (клиент `r5/fal_r8.py`, лимит $10).
- Попытка 1 (стр. 418–431): двухшаговый способ (flux-general img2img 0.9 + depth/canny, затем Kontext «move nothing») —
  результат остаётся «блокаутом в фотофильтре»: сова-шары стала диском, сарай бетонный, самописцы игрушечные. Не принят.
- Попытка 2 (стр. 432–444): Kontext прямо по рендеру блокаута с описанием материалов («keep camera, positions,
  outlines; add nothing»). Форма и место держатся, предметы читаются. Доводка правками Kontext: башня — один тёмный
  циферблат без стрелок, шары → настоящее дерево (стр. 443); мостки — будка в конце (стр. 439); оба самописца —
  латунный барабан с лентой вместо белого цилиндра (стр. 440–441). Стр. 444 (перенос циферблата на другую грань) — не принят.
- Листы образцов: `builds/zone1-r8/samples/` (блокаут | образец | описание). Состояние «до» по предметам со всех точек:
  `builds/zone1-r8/before/obj_*.jpg` (`art_src/painted/r8/objsheet.py`).

## Раунд 8, художник (03.12): перерисовки, точечные правки, крупные планы (строки 445–616)

Расход раунда **$8.28** из $10 (`art_src/painted/r5/spend_r8.txt`). Не закоммичено.

- **Полностью заново по блокауту** (после правок программиста 110a0dc): ALLEY-2, PATH-1, PIER-1, GATE-2. Инструмент
  `art_src/painted/r8/seqpaint2.py`: виды по кругу (10 × 92°, pitch −8) по порядку, каждый вид — Kontext по входу «уже
  нарисованное + блокаут там, где ещё пусто», назад — только непокрашенное и 24 px перехода; ключевые предметы в центрах
  первых видов → без полупрозрачных двойников. Кроны в блокауте — цвет × текстура листвы (`foliage.png`), плоская
  земля — цвет × текстура травы/гравия (`tex_*.png`, ключ `pretex`).
- Доводка без ИИ: `r8/finish.py` (зенит и надир: push-pull; под ногами — земля «со сдвигом» по плоскости: доски мостков,
  гравий, пол; выравнивание неба; циферблаты — тёмный размытый диск `--dial`, лишний циферблат — камень снизу `--erase`),
  `r8/skyrect.py` (призрак башни в небе PATH-1), `r8/drumfix.py` (погодный самописец GATE-2: лента с сеткой, два пера,
  два следа чернил), `r8/g1_lock.py` (кодовая пластина у двери сторожки), `r8/pier_blob.py` (серое пятно под пальто).
- Правки по готовой картинке: `r8/editpass.py` (Kontext в режиме правки, совмещение масштаб+сдвиг, назад только
  изменённое). GATE-1: дверь сторожки, башня в конце аллеи; ALLEY-1: сова одной фигурой, 4 чаши, одна дорога назад,
  колеи вместо лотков; ALLEY-2: гравий вместо плоских пятен; GATE-2: убрана отдельно стоящая перегородка.
  Неудачные (не применены): правка крон-шаров (стр. 591–595), самописец крупно (стр. 596, 599 — Kontext сдвигал кадр),
  башня PATH-1 по блокауту (стр. 612), шов на S6 (стр. 613).
- Крупные планы: `cu_alley_fountain` — правка старого кадра по образцу + выравнивание чаш под точки касания
  (`closeup_screen.gd` BOWLS) + края дорисованы flux fill (стр. 600–601); `cu_gate_recorder`, `cu_gate_weatherrec` —
  образцы, расширенные в ширину flux fill, лишние предметы по краям убраны (стр. 602–605).
- Слой пальто `MARK-PIER-COAT` — прежнее нарисованное пальто, подогнано под свет новой панорамы (`r5/coat_layer.py`,
  место 3.46/−18.52, 15.41×5.52°, с тенью).
- Маски эффектов: `r8/fx_r8.py` (PIER-1, вода по самой картинке), `r5/fx_from_paint.py` (ALLEY-2, PATH-1); GATE-2 — пустая.
- Листы «один предмет со всех точек»: `builds/zone1-r8/after/obj_*.jpg`; точки касания на новой картинке:
  `builds/zone1-r8/after/hotspots_check.jpg`; снимки игры `builds/zone1-r8/panos/`. Прежние файлы — в черновике художника.

## Раунд 9, художник (03.12): ALLEY-2, PATH-1, ALLEY-1, GATE-1, ключ GATE-2 (строки 617–656)

Расход раунда **$1.60** из $2.0 (40 запросов Kontext, `art_src/painted/r5/spend_r9.txt`); всего по журналу **$28.52**
(потолок $29). Не закоммичено. Точки касания и маркеры не трогал.

- **Полная перерисовка ALLEY-2 и PATH-1 по блокауту** (строки 617–640; `r8/seqpaint2.py` с новым `r8/pretex2.py`:
  камень на стенах по нормалям блокаута — в `r5/render_sample.gd` добавлен проход `normal`; гравий/трава по плоскости,
  колеи как следы шин, рваные кроны; ключ `match: false` отключает общее подравнивание цвета, дававшее тёмные виды).
  Не принята: швы между видами, ломаный надир, башня PATH-1 выше блокаута, у ALLEY-2 удвоенные крылья.
  Попробованы без ИИ `r9/gaincomp.py`, `r9/seamfix.py`, `r9/seamlines.py` — швы мягче, но картинка в целом хуже раунда 8.
- **Вместо этого — правки панорам раунда 8** (строки 641–656; Kontext по виду → `r9/maskedit.py`: совмещение и
  бесшовная вклейка только в заданных прямоугольниках):
  - ALLEY-2: стены камнем, колеи — следы шин в гравии, ближние кроны естественнее; небо выровнено `r9/skylevel.py`,
    призрак в небе залит `r9/skyfill.py`.
  - PATH-1: дом камнем, два дерева, стоявших в воде, убраны; небо и вода выровнены (`r9/skylevel.py`,
    `r9/waterlevel.py`), часть швов смягчена.
  - ALLEY-1: коричневый ящик на yaw ≈ −120 убран (по блокауту сарай и мостки с этой точки закрыты склоном — рисовать
    их там нельзя); бочка деревянная, как на ALLEY-2.
  - GATE-1: дом в конце аллеи под башней (`r9/g1_house.py`: вырезан из правки Kontext, ужат по месту, дымка).
  - GATE-2: ключ `IT-STUDY-KEY` перерисован (`r9/key_layer.py`: латунный ключ — кольцо с отверстием, бородка, два
    зубца, контур; место слоя прежнее) и пять латунных крючков в ящике (`r9/keybox_hooks.py`), ключ на среднем.
- Маски эффектов: PATH-1 — заново (`r8/fx_r8.py`, вода только у озера); ALLEY-2 — старая маска + новое небо и кроны
  в окне аллеи (новая полная маска считала каменные стены кронами); ALLEY-1, GATE-1, GATE-2 — прежние.
- Листы `builds/zone1-r8/after/obj_*.jpg` пересобраны. Прежние панорамы — в черновике художника (`*_pre_r9.*`).
- **Не вышло:** башня PATH-1 по размеру блокаута (осталась малая башня раунда 8); кроны-«леденцы» на PATH-1 и в
  дальней аллее ALLEY-2; остаточные швы (ступени травы на PATH-1, вода у yaw ≈ 31 и 69); ступенька неба справа от
  башни на ALLEY-2 (была и до раунда 9; локальное выравнивание её не берёт).

## Раунд 10, художник (03.12): правки по приёмке r7 почти без ИИ (строки 657–664)

Расход раунда **$0.32** из $1.0 (8 запросов Kontext, `art_src/painted/r5/spend_r10.txt`, клиент `r5/fal_r10.py`);
всего по журналу **$28.84** (потолок $30). ALLEY-2 не перерисовывал. Не закоммичено. Точки касания и маркеры не трогал.
Скрипты — `art_src/painted/r10/` (общие функции вида — `vlib.py`).

- **GATE-1, дом в конце аллеи (Б2)** — тот же дом, что с ALLEY-1: медовый бутовый камень, тёмная черепица, две трубы,
  портик с тёмной дверью. Источник — Kontext-снимок фасада с ALLEY-1 без совы и фонтана (стр. 659, только как
  источник), вырезан, вписан в место блокаута (как в r9), дымка дали; вклеен в панораму до r9, ближний столб ворот
  остаётся впереди (`g1_house2.py`).
- **ALLEY-1, верх башни (Б3)** — зубцы убраны в небо, поставлена четырёхскатная сланцевая крыша со шпилем, как на
  PATH-1/PIER-1: крыша вырезана из Kontext-снимка (стр. 658, Kontext сместил кадр — только источник) и посажена по
  перспективе — две грани аффинно на углы верха стен и вершину на оси башни (`a1_roof.py`). В маске эффектов (G, небо)
  крыша снята с неба. Размытый циферблат больше не вылезает на небо над зубцами.
- **ALLEY-1, обрубок стенки посреди двора** — убран (Kontext, стр. 657 → `r9/maskedit.py` только в прямоугольнике),
  зерно асфальта возвращено (`grain.py`).
- **PIER-1, листья-«звёздочки» на настиле (З7)** — нарисованы в самой панораме (не в маске эффектов); убраны без ИИ:
  найдены по цвету на настиле в двух видах вдоль досок, залиты доской того же ряда (`pier_stars.py`). Размытая
  заплатка у ног подогнана по тону к настилу дальше, золотой мазок на её краю убран (`pier_patch.py`).
- **Белые/серые «дыры» в кронах (З8)** — PIER-1 (180–270°) и PATH-1 (225–315°): плоские светлые пятна, окружённые
  листвой, заполнены листвой со стороны (`crown_holes.py`). На ALLEY-2 тот же приём закрашивал настоящее небо между
  деревьями — не применён (ALLEY-2 ждёт перерисовки).
- **GATE-2, самописцы (З10)** — вместо белых цилиндров латунные: погодный — горизонтальный барабан с латунными торцами
  и бумагой в сетку под стеклом, трубка к дождемеру сохранена (стр. 662; стр. 660 убирала трубку — не принята), два
  пера и две линии чернил дорисованы вручную (`g2_pens.py`); самописец ворот — латунная рама и барабан (стр. 661,
  вклеен без автосовмещения: `r9/maskedit.py` с `NOALIGN=1`).
- **PATH-1, шов около 31° (Д1)** — Kontext его не лечит (стр. 663 сместил кадр и добавил мостки, стр. 664 оставил шов).
  Без ИИ: полоса 70 px вдоль шва пересобрана — небо из чистого неба (концы веток уходят в небо), холмы и вода по
  строкам с двух сторон (`p1_seam31.py`). Резкого стыка и светлой линии нет; на воде в полосе — мягкие горизонтальные
  полосы, лесистый мысок у шва размыт.
- Листы `builds/zone1-r8/after/obj_*.jpg` пересобраны. Прежние панорамы — `*_pre_r10.*` в черновике художника.

## Раунд 11, художник (03.12): ALLEY-2 начисто, PATH-1 — башня и швы у 31°/69° (строки 665–708)

Расход раунда **$3.09** из $8 (`art_src/painted/r5/spend_r11.txt`, клиент `r5/fal_r11.py`); всего по журналу
**$31.94** (потолок $40). Не закоммичено. Точки касания и маркеры не трогал. Скрипты — `art_src/painted/r11/`.

- **ALLEY-2 — перерисовка одним кадром на всю панораму** вместо «вид за видом»: блокаут собран в равнопромежуточную
  развёртку (`blk_eq.py`: цвет, глубина, контуры, нормали, кроны), по ней один проход flux inpainting с ControlNet
  глубина + контуры (`eqpaint.py`, стр. 666–678 — пробы, рабочая E2), апскейл ESRGAN, стык 0°/360° выровнен по
  строкам (`wrapfix.py`). Небо, газон, аллея, озеро, гравий — без швов. Предметы, нарисованные по видам против
  блокаута (крыло, бочка, фасад, фонтан с совой и чашами, низ башни, дом), вклеены в этот кадр только по силуэтам,
  земля — только у подножий, цвет подтянут по земле, склейка многополосная (`a2_comp.py`); отдельные места — по виду
  (`viewinp.py`). Верх башни (пирамида, шпиль, тёмные пустые циферблаты) — из прежней росписи (`a2_tower.py`), ствол
  от стыка до крыш пересобран из её же камня (`a2_shaft.py`, без ИИ). Чаша фонтана у ствола — `a2_bowl.py`.
  Гравий: зерно из чистого образца по виду вниз (`gravel_detail.py`), дальняя полоса у горизонта — тем же приёмом
  (`farband.py`, фонтан и ступени не трогает); следы шин — по тёмным полосам блокаута (`ruts.py`). Отпечатки у
  353°/−33° сохранены (маска `keep_hs`).
- **PATH-1**: башня поднята до высоты блокаута (`p1_tower.py`, без ИИ). Шов у 69° и остатки у 31°: вода, холмы и
  небо сектора −8…112° перерисованы одной полосой развёртки (`stripinp.py`, стр. 707; стр. 703–706 — пробы по видам
  давали новые швы на краях), левый край у мостков — `stripinp.py` (стр. 708); ступени тона в небе убраны
  выравниванием (`sky_level.py`, в т. ч. светлый прямоугольник слева от башни), вода у мостков — тем же способом.
  Сарай, мостки, деревья, дом не менялись.
- Маски эффектов обеих панорам — заново (`r8/fx_r8.py` + `r11/fx_r11.py`): PATH-1 — вода только на озере; ALLEY-2 —
  кроны только у деревьев (камень башни больше не «крона»), вода — чаша фонтана и полоска озера в конце аллеи.
- Листы `builds/zone1-r8/after/obj_*.jpg` пересобраны; снимки игры — `builds/zone1-r11/panos/` (048–061 ALLEY-2,
  062–074 PATH-1), вступление — `builds/zone1-r11/intro/` (S6 — 016/018, S7 — 020). Тесты: ALL TESTS PASSED.
- **Не моё, но видно в игре:** «чёрная трещина» на ALLEY-2 (игра 0°/−45°) — это не роспись, а слой движка
  `MARK-ALLEY-TRACKS_at_fork_at_VP-ALLEY-2` (рендер блокаута 367×270 px на 89°×30°: цепочка следов с этой точки
  сливается в тёмную полосу). В самой панораме на этом месте видны отпечатки.
- **Осталось:** на PATH-1 «ступени травы» и коробки склона 225–315° (З9) и разрыв дорожки вниз — не трогал;
  слабый светлый круг в небе около 50–60° PATH-1; крыло ALLEY-2 плосковато; слева от фонтана ALLEY-2 участок гравия
  гладкий (освещённый). Прежние панорамы и маски — `*_pre_r11*` в черновике художника.
- **Доработка (по решению директора): слой следов `MARK-ALLEY-TRACKS` на ALLEY-2.** Рендер блокаута с этой точки был
  одной тёмной полосой через газон («трещина»). Нарисованная замена — `art_src/painted/layers/MARK-ALLEY-TRACKS_at_fork_at_VP-ALLEY-2.png`
  (`r11/tracks_layer.py`, без ИИ, $0): цепочка подошв с каблуком, протектором и валиком гравия, построенная на плоскости
  земли в перспективе спрайта (та же математика, что в движке), по нарисованной цепочке на тропе. Место и размер слоя
  прежние, `item_layers.yaml` не тронут. `sprite_match.py layers` её подхватывает, но берёт цвет земли из прямоугольника
  развёртки — на этом спрайте шириной 89° в следы попадал зелёный газон; поэтому вдавливание сделано той же формулой
  с точной выборкой (`tracks_layer.py --press`). Попутно: `sprite_match.py layers` повторно «вдавливает» уже вдавленные
  слои других точек (сырые рендеры в `masks/` старше выходов) — эти файлы возвращены из git. Снимки:
  `builds/zone1-r11b/tracks/`, `builds/zone1-r11b/panos/`.
- **Доработка 2 (по решению директора): слой следов на ALLEY-1 и PATH-1, дальний берег PATH-1.** Расход $0.159
  (стр. 709–712 журнала fal; 709 — проба, отброшена: ИИ снова рисовал горы).
  - Слой `MARK-ALLEY-TRACKS` — нарисованные замены `art_src/painted/layers/…_VP-ALLEY-1.png` и `…_VP-PATH-1.png`
    (`r11/tracks_layer.py`, теперь с настройками по точкам, `VP=… python3 tracks_layer.py OUT`; без ИИ). ALLEY-1:
    отпечатки на местах отпечатков рендера блокаута (две цепочки, у въезда — несколько затоптанных), дно отпечатка
    темнее (`SHADE0`), иначе на асфальте не видно. PATH-1: рендер блокаута там — четыре длинные полосы (тропа в горку),
    поэтому две цепочки проложены по нарисованной тропе. Вдавлено точной выборкой (`--press`), `sprite_match` не
    запускался. Место и размер слоёв прежние; ALLEY-2 при этом не изменился (побайтно). PIER-1 — не трогал: слой
    2.7°×1.7°, в игре не заметен.
  - PATH-1, дальний берег −8…112° (фактически от дерева у сарая до деревьев справа, −22…+128°): горы заменены низкими
    лесистыми холмами, как на PIER-1/ALLEY-1/ALLEY-2. Порядок: ручная подкладка низкого силуэта холмов, неба и
    отражения (`hills_init.py` в черновике), затем `stripinp.py` (стр. 711, сила 0.74), убран дальний синий хребет и
    пятно у косы, полоса ещё раз (стр. 712, сила 0.62), убран диск солнца в седловине, `sky_level.py` (−40…150°).
    Коса с деревьями, мостки, сарай, деревья не менялись. Маска эффектов — заново (`fx_r8` + `fx_r11 path`), слой
    следов PATH-1 перевдавлен по новой панораме. Прежняя панорама — `r12/old/` в черновике.
  - Снимки: `builds/zone1-r11c/shots/`, лист дальнего берега с четырёх точек — `builds/zone1-r11c/shore_sheet.jpg`.

## Раунд 12 (приёмка r8 не прошла) — ALLEY-2 под ALLEY-1, колея, ходики GATE-2

- Расход ≈ $0.15 (счётчик 3.253 → 3.406), строки 713–720 журнала fal. Не закоммичено.
- Крыло у бочки на ALLEY-2: южный фронтон крыла взят с самой ALLEY-1 (выпрямлен по плоскости z = −53 блокаута,
  статуя и бочка вычищены копией кладки) и спроецирован на ALLEY-2 (`wing.py`, масштаб 0.82, угол −5.3 → −5.5).
  Бутовый камень, деревянный фронтон и окна — те же, что со двора. Добавлена статуя «дама с фонарём» на её месте из
  ALLEY-1 (силуэт из кадра ALLEY-1 + тень, затем `stripinp`, сила 0.5, seed 1803).
- Тон ALLEY-2: небо — усиление по небу ALLEY-1 в том же мировом направлении (`grade.py`, затем ещё раз `skyonly.py`,
  0.8, предел ±0.35 лог.), остальное — к статистике цвета ALLEY-1 (K 0.7), малиновая листва → золотая (~30°).
  Аллея перерисована (`stripinp`, сила 0.6, seed 1801): золотой закат, без малиновой дымки. Дом — тёплое усиление
  (`house.py`). Шов неба на стыке прохода аллеи (рамка ~232°) сглажен (`seamfix2.py` + горизонтальная размывка неба).
- Колея: две острые колеи шин по маршруту машины (±0.72 м, ширина 17 см, валики), через HS-ALLEY-RUTS и к стоянке
  у крыла (`ruts2.py`, без ИИ). Старые размытые полосы-«тени» выровнены.
- Убраны: современная машина у ворот (`stripinp`, seed 1804, первый вариант; второй — сарай на стволе — отброшен),
  лоскут на гравии (без ИИ: свой тон + зерно снизу), лишнее мансардное окно на доме. Маска эффектов слита из новой
  (`fx_r8` + `fx_r11`) и старой (вода озера).
- Не трогал: на ALLEY-2 нет прямой подъездной дороги со столбами к воротам (на ALLEY-1 есть, ~180°); главный дом на
  ALLEY-2 всё ещё серее, чем на ALLEY-1; шпиль/диски башни (З4), радиальная размазка гравия (З5), восточный дом,
  правые окна крыши.
- Ходики GATE-2 (сложный): `r11/wallclock.py` (без ИИ, процедурно). `game/assets/layers/gate_wallclock_body.png`
  600×1200 (1:2, игра 9.3°×18.6°), циферблат: центр 300,348 px, радиус 180 px; `gate_wallclock_pendulum.png` 167×488,
  подвес — верхний центр; подвес в корпусе 300,606 px. В `viewpoints.yaml` (единственная строка): `face {u 0.5,
  v 0.29, r 0.30}`, `pendulum {pivot_u 0.5, pivot_v 0.505, width_deg 2.6, height_deg 7.6}`. Проверка
  `shots_wallclock.gd`: 10:35, стрелки по центру.
- Снимки: `builds/zone1-r12/shots/`, лист «ALLEY-1 и ALLEY-2 рядом» — `builds/zone1-r12/sheet_a1_a2.jpg`.
  Прежняя ALLEY-2 — `r13/old/` в черновике.

## Раунд 13 — ALLEY-2: дорога к воротам, главный дом и башня как на ALLEY-1

- Расход ≈ $0.06 (счётчик 3.406 → 3.467), строки 721–723 журнала fal. Не закоммичено.
- Подъездная дорога (~250–295°): гравий с колеёй перенесён с самой ALLEY-1 по плоскости земли блокаута
  (`r11/drive.py`, ширина 0.85 от блокаута — как нарисовано на ALLEY-1), два невысоких столба с открытыми
  чугунными створками — с ALLEY-1, на том же месте в мире (±2.7 м, z −37.4, как их видно с ALLEY-1), затем
  `stripinp` (сила 0.42, seed 1901), обочины вернул к газону ALLEY-2 (`r11/verge.py`). Газон на месте дороги убран.
  У ALLEY-2 нет метки «К воротам» (выходы только к ALLEY-1 и к озеру); дорога видна и ведёт к развилке у ALLEY-1.
- Главный дом (~113–163°): фасад, крыша, дерево за крышей и часть восточного крыла перенесены с ALLEY-1 через
  геометрию блокаута (`r11/house4.py`, проверка видимости с обеих точек). Портик (на ALLEY-1 закрыт совой) и
  стык с крылом — `stripinp` (сила 0.78, seed 1902): кремовые колонны, фронтон, ореховая дверь, ступени.
  Сова фонтана возвращена из исходника. Старый крест и труба над крышей — небо.
- Башня: ствол выровнен в медовый камень ALLEY-1 (`r11/tower.py`), плющ и тёмная полоса тени убраны, затем
  `stripinp` (сила 0.5, seed 1903) — кладка. Верх с тёмными дисками не трогал — часы не читаются.
- Небо вверху уже совпадало с ALLEY-1 в тех же направлениях (разница 2–5 единиц), не менял.
- Маска эффектов: дом, дерево, башня, столбы — не небо; залитое небо — небо.
- Снимки: `builds/zone1-r13/shots/`, лист сверки обновлён — `builds/zone1-r12/sheet_a1_a2.jpg` (+ «К воротам»).

## Раунд 14 — ALLEY-2: озеро и флигель с ALLEY-1, цифры ходиков

- Расход ≈ $0.06 (счётчик 3.467 → 3.525). Не закоммичено.
- Озеро (ALLEY-2 −40…70°): середина вида — озеро между лесистыми холмами, стриженые шары у крыла — перенесена
  с ALLEY-1 по тому же мировому направлению (`r11/lake.py`), края и передний газон — `stripinp` (0.8, seed 1904);
  появившийся домик справа замазан (`stripinp` 0.95, seed 1905). Широкая гладь, луг и оранжевый куст убраны.
  Вода в маске эффектов — с ALLEY-1 + левый залив.
- Флигель (ALLEY-2 ~184–236°): двухэтажный флигель с дверью на террасу, ступенями, дверью в башне и садовой
  стенкой с калиткой — перенос с ALLEY-1 через плоскость x = 8 блокаута (`r11/annex.py`, видимость с обеих
  точек, башня перекрывает). Хвост чужого дома за калиткой — `stripinp` (0.95, seed 1906), солнечная звезда,
  которую нарисовал ИИ (seed 1907), убрана копией крон. Павильон с красной дверью убран.
- Ходики: римские цифры поставлены прямо (не по радиусу), VIII и IIII чуть ближе к центру; IIII — как в старых
  ходиках. `wallclock.py` исправлен, картинки пересобраны, размеры и доли прежние. shots_wallclock: 10:35.
- Не сделано (п. 4, по времени): статуя на газон, стык колей, сова, толщина башни.
- Снимки: `builds/zone1-r14/`, лист сверки `builds/zone1-r12/sheet_a1_a2.jpg` (+ озеро, флигель).

## Раунд 15 — PIER-1 и PATH-1 перерисованы целиком (жалоба на снимки v4)

- Расход ≈ $1.84 (счётчик 3.525 → 5.366), seeds 1601–1628. Не закоммичено. Прежние панорамы, маски эффектов и
  слой следов PATH-1 — в черновике художника `r16/old/`.
- Метод раунда 11 (как ALLEY-2): рендер блокаута → развёртка (`r11/blk_eq.py`) → одна перерисовка всей развёртки
  (`r11/eqpaint.py`, глубина + контуры) → ESRGAN x2 → 4096. Покадровых кусков раунда 8 больше нет.
- PIER-1: основа — seed 1601/1604 (мостки и ближняя вода заново по блокауту). Из прежней панорамы по контуру
  вклеены будка с ведром, жёлобом и плащом, спасательный круг, удочка, сарай с дверью на 195°. Слой пальто не трогал.
  Доработки: поднос на настиле убран копией досок; «стеклянные полки» над перилами — вода (подгонка линии перил по
  развёртке + `stripinp` 0.6, seeds 1617–1618); шов справа от сарая, размытая крона (seed 1621), призрак у будки
  (1624), тёмные пятна под перилами (1625 + заливка), сбитые доски у будки, чёрточка в небе.
- PATH-1: основа — seed 1613 по нарисованной от руки одной тропе (назад к развилке → под ногами → к мосткам).
  Вклеены сарай, мостки с будкой; второй (лишний) причал убран; диски часов — тёмная бронза (не читаются).
  Под ногами и до самых мостков — ровный мелкий гравий (процедурно, без ИИ: в виде строго вниз масштаб один);
  ореол за крышей сарая (seed 1623); дальний берег посередине был светлым обрывом — теперь низкий лес;
  розовое пятно на воде (след второго причала) приглушено. Слой следов перевдавлен (`tracks_layer.py --press`).
- Обе: стык 0/360 перерисован полосой, небо выше 25° сглажено, зенит без лучей и дуг, надир без пятен.
  Маски эффектов — заново (`fx_r8` + своя вода/кроны, небо только где в блокауте пусто).
- Приёмка: снимки через 30° на высотах −60, −30, 0, +30, +60, плюс вниз и вверх, плюс точки касания —
  `builds/zone1-r15/shots/` (133 кадра), просмотрен каждый.
- Осталось (мелочь): у руин на PIER-1 лишние каменные блоки; вода за перилами на −60° местами мягкая; на PATH-1
  особняк бледный (не медовый), склон у края кадра на −60° размыт; отпечатки слоя следов вблизи похожи на люки.

## Раунд 16 — GATE-1 и GATE-2 перерисованы целиком (дефекты `docs/qa/zone1-sweep-r1.md` №1–13)

- Расход ≈ $1.02 (строки 759–768, 771; seeds 1701–1707). Не закоммичено. Прежние панорамы и маски — `builds/r16-old/`.
- Метод раунда 15: рендер блокаута → развёртка → один проход по всей развёртке (глубина + контуры, начальный кадр —
  старая панорама, где земля/пол/потолок заранее заменены ровной заготовкой) → ESRGAN x2 → 4096.
  Для GATE-2 блокаут отрендерен с дальностью 20 м (при 200 м глубина комнаты — 8 ступеней, отсюда «кольца»).
- GATE-1: основа seed 1705 (ветвистые кроны со стволами, без шаров; холмы). Из прежней панорамы по контуру вклеены
  сторожка целиком (дверь, табличка с замком на 36.5°/−2.3°) и вид в проём ворот (дом и башня, циферблат не читается).
  Столбы с медальонами — из нового прохода, места медальонов совпали с накладками (в пределах 2°). Дорога и площадка под ногами —
  мелкий гравий в мировых координатах (процедурно, без ИИ, с учётом перспективы) — без лоскутов, луж и розовых полос;
  газон — из прохода. Шов 0/360: деревья — полосой (seed 1707), дорога — заливкой.
- GATE-2: основа seed 1706. Пол — сплошные дубовые доски, потолок — доски с балками: обе плоскости построены по
  геометрии комнаты (процедурно, свет взят из прохода), калейдоскопа и многоугольников нет. Стиль один (около 1900 г.):
  пластикового окна и батареи нет. Ящик для ключа вклеен из прежней панорамы на 341.6° (крючки под слоем ключа на месте),
  место под стенные часы (104.4°/15.3°) — чистая красная стена. Самописец, журнал, барабан — из прохода, на своих точках.
  Убраны: розетки, выключатель, табличка с надписью, круглые настенные предметы (похожи на часы), витрина с вазами.
- Маски эффектов: GATE-1 — заново (`fx_r8` + небо только где в блокауте пусто; воды нет — пруда в новой картинке нет);
  GATE-2 — без изменений (всё нули).
- Приёмка: `shots_sweep` (124 кадра) + 15 кадров точек касания — `builds/zone1-r16/shots_gate/`, просмотрен каждый.
  `run_tests.sh` — зелёный.
- Осталось (мелочь): на GATE-1 у части крон (210°, 300° на +30°) мазок «как от ветра»; край газона у гравия
  с рыжей каймой (читается как листья); на GATE-2 у стыка потолка и стены местами торцы досок; окно GATE-2 —
  двустворчатое с ручкой-рычагом.

### Раунд 16, доработки GATE-2: ящик для ключей и обстановка сторожки

- Ящик для ключей (341.6°) нарисован заново по геометрии блокаута (`GH_KEYBOX`), без ИИ, с расчётом каждого луча:
  задняя стенка вплотную к стене, видна правая боковина, карниз и низ уходят к той же точке, что плинтус и стык с потолком.
  Тёмный дуб, стеклянная дверца; вместо скважины — латунный диск с рисками (без цифр); белая бирка на ручке.
  Внутри светлее, над ящиком лампа-шар на кронштейне, тень от неё мягкая. Шесть крючков; под третьим — место слоя ключа;
  на пустых — выцветшие бирки и светлые следы снятых ключей. Проба ИИ (строка 776) отклонена: стёрла следы ключей,
  на диске появились значки, похожие на буквы. Кадры: `builds/zone1-r16/keybox/` (общий вид, 2×, ±30°, −30° по высоте).
- Расхождения, данные не правились: слой `IT-STUDY-KEY_at_keybox_at_VP-GATE-2` — горизонтальный ключ без бирки,
  на панораме около 11×4 пикс.; крупный план `cu_gate_keybox_open` — дверца целиком стеклянная, без диска и бирки,
  5 крючков, без следов ключей, тёмная внутренность, настольная лампа слева.
- Обстановка (строки 777–785, seeds 1709–1717, ≈ $0.71): вешалка-доска с латунными колышками, на ней пальто и фуражка
  (доску перерисовал вручную по перспективе стены — у ИИ она шла против линий стены и крючок-кольцо читался как глаз);
  у белой стены — стул с пледом, ковёр, пейзаж в тёмной раме, книжная полка с толстыми книгами без надписей
  и керосиновым фонарём сверху (полка закрыла розетку); у печи — корзина с поленьями и кочерга; на подоконнике — герань;
  на конце стола — стакан в подстаканнике, чернильница, пресс-папье (нарисованы вручную: ИИ превращал их в флаконы и рамки).
  Метод: грубый набросок вещей в перспективе кадра → ИИ дорисовывает (сила 0.5–0.6) → на панораму переносятся только
  сами вещи с тенью, стена и пол остаются прежними. Отклонены: зонт (ИИ нарисовал розетку), первый вариант корзины
  (кадка и вилы), склеенные мелочи на столе (две попытки). Снята картина с подписью у самописца (около 220°).
- Часов, циферблатов, цифр, надписей, ключей вне ящика нет; место часов (104.4°/15.3°) — чистая стена; все новые вещи
  дальше 10° от точек касания. Пол, потолок, окна, дверь не тронуты.
- Приёмка: `shots_sweep` GATE-2 (61 кадр) — `builds/zone1-r16/gate2_room/sweep/`, 7 кадров точек касания —
  `builds/zone1-r16/gate2_room/hotspots/`; просмотрен каждый. `run_tests.sh` — зелёный.
- Осталось (мелочь): зонта нет; плед в крупную клетку чуть «мультяшный»; мелочи на столе вблизи упрощённые.

### Раунд 16, доработка: ключ «Кабинет» и крупный план открытого ящика (без ИИ, $0)

- Слой `IT-STUDY-KEY` на VP-GATE-2. Раньше в слое была видна только «закорючка»: закрытая стеклянная дверца
  в блокауте непрозрачная и закрывала ключ на 90 %. Теперь в `blockout.gd` (только Takeable ключа) ключ
  висит вертикально на крючке № 3: кольцо, стержень, бородка, светлая бирка на нитке под ним. Он поставлен сразу
  перед дверцей и уменьшен к глазу точки, поэтому с VP-GATE-2 ложится точно на нарисованный крючок.
  `render_layers.sh`: 340.2°/2.16°, 0.79°×4.32°, не закрыт. Нарисованная замена —
  `art_src/painted/layers/…_VP-GATE-2.png` (`keyshape.py`: те же размеры, свет ящика, отблеск стекла).
- На панораме у крючка № 3 добавлен светлый след ключа, как у остальных: после взятия крючок пустой, со следом.
- Побочное действие `render_layers.sh`: sprite_match пересчитал следы на аллее и пальто на пирсе, а скрипт
  удалил слои стенных часов `gate_wallclock_*`. Всё это возвращено из git без изменений.
- Крупный план `cu_gate_keybox_open` нарисован заново расчётом по тем же размерам, что ящик на панораме:
  - вся передняя стенка — дверца на петлях справа, открыта на 45°;
  - на ней латунный диск с рисками (без цифр), ручка с белой биркой;
  - внутри светло, свет сверху: 6 крючков, на пустых выцветшие бирки и светлые следы ключей;
  - слой ключа — на крючке № 3, его место задано в `layer_rects.json`;
  - камера спереди-слева: так видны и внутренность, и наружная сторона дверцы.
- Экран головоломки PZ-GATE-03 (рисует `clock_lock_screen.gd`, программист) с ящиком не сходится:
  - 5 крючков;
  - в центре большой циферблат с цифрами (данные головоломки);
  - внутри темно;
  - дверца открывается влево;
  - бирка с надписью внизу слева.
  Это записано для программиста, код не правился.
- Кадры: `builds/zone1-r16/key2/`:
  - общий вид, зум 2×, крупно у ключа — до и после взятия;
  - крупный план до и после взятия;
  - экран головоломки;
  - прежние файлы — в `old/`.

  `run_tests.sh` — зелёный.

## GATE-2: живописный проход по ящику для ключей (r16, key3)

- ИИ-проходы № 787 и № 788 (img2img по ящику, ≈$0.16) отклонены:
  - на стекле появились штрихи, похожие на буквы;
  - упростился диск;
  - дуб стал гладким;
  - сдвинулась филёнка.
  В игру они не вошли.
- Вместо ИИ сделан расчётный проход в координатах поверхностей, поэтому контуры не меняются:
  - дуб с волокнами, годичными кольцами и порами;
  - латунь диска, ручки и крючков с патиной и потёртостями;
  - лёгкая пыль на стекле дверцы;
  - тёплый свет сверху;
  - мазки и мягкое сглаживание только внутри контура ящика; крючки, бирки, диск и бирка ручки защищены масками.
  Скрипты: `scratchpad/k3/` (`tex.py`, `cu3.py`, `cupaint.py`, `kb3.py`, `ppaint.py`).
- Обновлены:
  - `pan_gate_n2_day.jpg` — меняется только область ящика;
  - `cu_gate_keybox_open.jpg`;
  - слой ключа на крупном плане: латунь ярче, блик, тёмный контур; рамка та же.
- Не менялись: слой ключа на панораме, `layer_rects.json`, `item_layers.yaml`, зоны касания.
- Кадры: `builds/zone1-r16/key3/`:
  - панорама: общий вид, зум 2×, крупно у ключа — до и после взятия;
  - крупный план до и после взятия.

  `run_tests.sh` — зелёный.

## Раунд 16 (ALLEY) — ALLEY-1 перерисована целиком, ALLEY-2 без швов (дефекты `docs/qa/zone1-sweep-r1.md` №14–27)

- Расход ≈ $0.58 из $2.5 (9 вызовов fal, все на ALLEY-1; ALLEY-2 — без ИИ). Общий счётчик `spend_r11.txt` — 7.844
  при пределе 8.00 в `fal_r11.py` (его тратит и художник GATE): дальше ИИ почти недоступен. Не закоммичено.
- Прежние панорамы, маски эффектов и слои следов — `builds/r16-alley-old/`; скрипты раунда —
  `builds/r16-alley-old/scripts_r16a/` (`a1_run.sh`, `a2_run.sh` — порядок шагов).
- **ALLEY-1.** Вся панорама одним проходом по развёртке блокаута (seed 1651, ESRGAN ×2), затем из прежней панорамы
  по контуру вклеены дома, башня, фонтан с совой, статуя, бочка, ступени, ворота со стеной, низкая стенка, столбы —
  точки касания на прежних местах. Вид на озеро — прежний + полоса `stripinp` (seed 1652); правая аллея и крона у
  флигеля — `stripinp` (1657, 1658). Земля под ногами — без ИИ: мелкий гравий, уложенный на плоскость земли
  (масштаб по расстоянию, у надира ровный тон — без «звезды» и клиньев). Небо — плавное, зенит сглажен, светлые
  ореолы у веток убраны. Стык 0/360 сведён. Циферблат башни — тёмная бронза, стрелки не читаются (канон).
  Бирюзовые пятна на камне башни и блик у её края убраны. Деревья дальнего плана — ветвистые.
- **ALLEY-2** (правка только дефектов, без ИИ):
  - разрез на 55°: тон газона сведён по строкам, светлая полоса неба у стены крыла заменена небом;
  - разрез на 110° и тон неба: небо выровнено к плавному (вместе с закатным светом у горизонта), призрачный
    «силуэт» над озером не появляется; кольца-ореолы и серый обрубок у крыши флигеля (−170°) — небо;
  - земля: радиальная смазка и «штампы» заменены гравием на плоскости земли (тон ALLEY-2), ближний газон —
    процедурная трава только у надира (ниже −36°); две свежие колеи (HS-ALLEY-RUTS) нарисованы заново по
    прежним местам, тонкие, с валиком;
  - циферблаты — тёмная бронза (как на ALLEY-1 и PATH-1), не плоские диски;
  - ближние стены — мелкая фактура камня вместо гладкой смазки (слабо).
- Маски эффектов обеих точек — заново (`fx_r8`): небо и кроны новые, вода — прежняя (фонтан и озеро на тех же местах).
  Слои следов `MARK-ALLEY-TRACKS` на ALLEY-1/ALLEY-2 перевдавлены по новым панорамам (`tracks_layer.py --press`),
  рисунок и место прежние; `item_layers.yaml`, точки касания и якоря не тронуты.
- Приёмка: `shots_sweep.gd --vps=VP-ALLEY-1,VP-ALLEY-2` — `builds/zone1-r16-alley/alley1/`, `alley2/` (124 кадра),
  точки касания и слои следов — `alley1_tp/`, `alley2_tp/` (19 кадров), листы для просмотра — `_sheets/`.
  Просмотрен каждый кадр. `run_tests.sh` — ALL TESTS PASSED.
- Осталось (мелочь): на ALLEY-2 ближняя стена крыла слева (30–60°) всё ещё мягкая, у кромки газона на
  210–300° мягкая тень; тропа к озеру вдали (60°, −60) чуть размыта; на ALLEY-1 у верхушек деревьев есть
  редкие светлые точки; следы на ALLEY-1 (слой) на новом гравии видны слабее, чем на ALLEY-2.
- **Доработка по приёмке r2 (`docs/qa/zone1-sweep-r2.md`), без ИИ, $0:**
  - Б1, ALLEY-2, шов на 180°: его внёс шаг сведения краёв 0/360 (`wrapall`), который сдвигал тон полосы у края по
    строкам и ломал бортик фонтана, изгородь и гравий. На ALLEY-2 этот шаг убран — края исходной панорамы и так
    сходились. Детектор: перепад на стыке 4.4 (было 5.9), бортик целый.
  - Б2, ALLEY-1, «панель» в небе на 180°: небо в просвете аллеи у стыка заменено ровным небом по строкам (медиана
    открытого неба вокруг); облако со срезом убрано; у кроны на 134° прямой край клона разбит листвой. Детектор:
    стык 0/360 — перепад 1.5, плохих строк 0 (было 52).
  - З6, ALLEY-1: оранжевый срез низкой стенки у калитки — торец из того же серого камня, чуть темнее, со швами кладки.
  - З7, ALLEY-2: циферблаты — светлая бронза с тёмными метками (читаются как часы, стрелок нет). Форма башни не тронута.
  - З26, ALLEY-2: ближняя стена крыла (30–75°) — рисунок бутовой кладки поверх мягкой штукатурки.
  - Кадры: `builds/zone1-r16-alley-r2/` — полный обход (124), стык ровно на 180° и ±5° на −40/0/+40 (`*_wrap/`, 18),
    точки касания (`*_tp/`, 19); просмотрен каждый. `run_tests.sh` — зелёный.
- **Доработка r17 (решение 42), без ИИ, $0:** циферблаты башни на ALLEY-2 возвращены к канону и к виду ALLEY-1 —
  тёмная бронза, стрелки не читаются, метки едва видны (`dial.py` с настройками по умолчанию, тот же рисунок, что на
  ALLEY-1). Остальная панорама не менялась. Вырезка башни с циферблатом ALLEY-1 для PATH-1 —
  `builds/zone1-r17/tower_ref_alley1.png` (+ крупно `dial_ref_alley1_zoom.png`); кадры циферблатов обеих точек —
  `builds/zone1-r17/alley{1,2}_dial_p40/p58.png`. `run_tests.sh` — зелёный.
- **Доработка r17, верх башни на ALLEY-2 по ALLEY-1, без ИИ, $0:** ствол башни (грани запад x=5.5 и юг z=−51.5 —
  их видно с обеих точек) перенесён с ALLEY-1 лучами через бокс блокаута (5.5,0,−56)–(10,24.6,−51.5), с учётом
  флигеля и его кровли как загораживающих; тон камня — с ALLEY-1. Колокольня, карниз и шпиль старой версии — в небо.
  Кровля — пирамида (свес 0.4 м, вершина 52 м — подобрано, чтобы пропорция крыши в кадре совпала с ALLEY-1); обе
  видимые грани кровли взяты с картины ALLEY-1 (треугольник в треугольник через 3D-пересечение луча с гранью).
  Циферблат — только на южной грани (на ALLEY-1 он на ней же; с ALLEY-2 она узкая, справа); на западной грани,
  где на ALLEY-1 циферблата нет, его больше нет и на ALLEY-2. Скрипт — `builds/r16-alley-old/scripts_r17/tower17.py` (локально); маска эффектов
  и слой колеи ALLEY-2 пересобраны. Кадры: `builds/zone1-r17/tower_compare2.jpg`, обход `builds/zone1-r17/sweep2/`.
- **Доработка r19 (замечания владельца по APK v5), ИИ $0.99:** ALLEY-1 — деревья аллеи у фонтана перерисованы
  цельными (ствол сужается и ветвится в крону, без срезов и дупел); оранжевое пятно справа — чёткие дубы с ветками;
  дерево у калитки — ствол продолжен в крону без уступа, рваный «обломок» за стенкой убран (небо и деревья). Башня —
  ровной ширины до земли, лишняя дверь на её правой грани убрана; корпус справа от башни — единый камень, окна
  второго этажа на одной высоте, сплошной межэтажный карниз, кровля по перспективе блокаута; окно первого этажа
  слева от арочной двери, как с ALLEY-2 и PATH-1. Двери башни, арочная дверь с лестницей, стеклянная дверь террасы,
  точки касания и фигуры не тронуты. Небо в правленых местах сведено к исходному. ALLEY-2 не менялась.
  Кадры: `builds/zone1-r19-alley/` (обход, взгляд вверх +20/+30/+40 через 30°, стык, `house_compare.jpg`,
  `before_after.jpg`). Исходники и скрипты — `builds/r19-alley-old/` (локально).
- **r19, блокер QA r5 (Б1), без ИИ:** висячее дерево над воротами (ствол обрезан снизу, крона срезана стыком
  0/360) убрано — полоса 163–206° над землёй взята с исходной картины (до r19): небо и дальние кроны, деревья по краям
  стоят на газоне. seam_check стыка 0/360: 194 → 0 строк. Кадры стыка — `builds/zone1-r19-alley/b1fix/`.
- **r24, замечания владельца по APK v7 (ALLEY-1), без ИИ ($0):** вертикальные срезы крон (≈102°, ≈146°, ≈163°, 187°)
  убраны. Небо в полосе 96–215° собрано заново по гладкой модели неба, без ореолов и ступеней тона. Кроны отделены
  от неба чёткой маской, на границах ≈105° и ≈147° дописана рваная листва зеркалом соседней кроны. Крыло справа от
  башни получило скатную шиферную крышу с вальмой с южного торца. Крыша построена лучами по геометрии крыла:
  карниз по нарисованному (прямой в 3D, h 7.76 м), конёк на x=13 м. Конёк поднят до 12.2 м против 10.7 м в блокауте:
  с этой точки при блокаутном коньке видна полоска шифера в ~1°. Шиферный цвет — как у крыла на ALLEY-2.
  Загнутый вниз край карниза на углу (≈103°) убран. Дуга карниза в кадре — от проекции Панини, в 3D линия прямая.
  Проверка в игре: 2340×1080, Панини, курсы через 15°, наклон 0/+20/+40 — `builds/zone1-r24/after/`.
  До/после — `builds/zone1-r24/compare.jpg`. seam_check: стык 0/360 — 0, кандидатов 56 → 51. Старые файлы —
  `builds/r24-alley-old/`.
- **r25, QA r9 (Д1–Д3, Д5–Д8), без ИИ ($0).** Крыло справа от башни: конёк 12.2 м на ALLEY-1, ALLEY-2, PATH-1 и в
  блокауте (`blockout_house.gd`, `blockout.gd`: высота крыши крыла 3.2 → 4.7). На ALLEY-2 и PATH-1 крыша построена
  лучами по геометрии крыла (западный скат + вальма; башня закрывает по нарисованному краю). Шифер на трёх точках
  приведён к одной медиане (≈118/120/110 — среднее трёх точек). PATH-1 ≈205°: срезанный вертикально кусок старой крыши
  и плоская полоса убраны, фон за ними — отражением соседних деревьев; торец — каменная кладка по плоскости z=−44,
  обрезан по линии травы, свес и подшивка карниза. ALLEY-1: прямые края крон 162.8°, 117.4°, 107.8° и 156.7°
  разбиты рваными лопастями листвы; белое «окно» и серый клин на стволе у 117° закрыты; лиловые кроны 103–116° и
  126–158° переведены в охру соседних; небо 208–335° очищено от крапинок и пятен; пятна на гравии ≈326° и у основания
  столба ворот (≈165°: вырезка QA «≈120°» совпадает с этим местом) закрыты; оливковые мазки и рваная граница газона
  148–290° сглажены. Рыжее пятно на низкой стенке ≈129° (−10°) не тронуто. fx перепечены только в изменённых местах,
  слой следов ALLEY-1 перевдавлен. cut_check ALLEY-1: годно, 0 мест. Кадры: `builds/zone1-r25/sweep/`, до/после и
  три вида крыла — `builds/zone1-r25/compare.jpg`. Старые файлы — `builds/r25-old/`.
  r25b (новые проверки `pano_qa`): каркас крыла — двускатная до конца конька (z −48.05) + квадратная пирамида на
  южном торце, то есть та же вальма, что нарисована (curve_check по крылу: годно на трёх точках). Дом на ALLEY-1
  приглушён (×0.925 по маске дома из каркаса, мягкий край): ΔE с ALLEY-2 / PATH-1 / PIER-1 10.5/10.4/10.3 → 7.0/7.2/6.7.
  r26 (QA r10 Н1–Н5, без ИИ, $0). Н1 ALLEY-1: светлая полоса газона 143–161.5° (−1…−6°) сведена с соседним газоном
  мягким краем; бывшее пятно ≈129° закрыто мягким переносом газона снизу, оставшиеся рыжие мазки перекрашены в цвет
  соседней травы (только сильно рыжие пиксели, без прямоугольника). Н2 PATH-1 ≈205–212°: дерево за торцом крыла —
  сдвигом соседней листвы вместо зеркала, ствол сохранён, верх кроны из r25. Н3 PATH-1: плоская «ступенька» леса −1…15.5°
  заменена соседней полосой леса (−18…−1°) с наклоном нижней кромки к правой части; светлая розовая «панель» на воде
  выровнена по низкой частоте (широкое сглаживание по курсу), шов у −0.4° закрыт продолжением ряби; прямой верх тёмного
  отражения 67–99° растворён в воде волнистой мягкой кромкой. Н4 ALLEY-2: тёмная полоса на гравии 180–255° поднята до
  тона соседнего гравия (газон исключён), тёмное пятно у основания башни осветлено по эталону стены выше, дверь и край
  фонтана не тронуты. Н5 PATH-1: лимонный фасад крыла у башни переведён в медовый тон (цветность взята с того же
  фасада правее), яркость ×0.93. fx перепечены только в изменённых местах, слой следов не задет. Кадры:
  `builds/zone1-r26/sweep/`, до/после — `builds/zone1-r26/compare.jpg`, старые файлы — `builds/r26-old/`.
  r27 (QA r11 К1–К5 и О1–О11; ИИ 7 вызовов, строки журнала 819–825, итого $0.282). К1 PATH-1 15–165°: клин отражения
  снят, вода между берегом и серединой собрана заново по строкам; отражение берега висит от самой кромки, темнее у
  берега, светлеет и рвётся рябью к середине. К2 ALLEY-2 165–210°: шпиль выпрямлен в прямом виде (камень пирамиды
  взят с её же низа, карниз и вогнутая полоса убраны), ось совпадает со стволом башни. К3 PATH-1: голое дерево у сарая —
  ветви целиком (Kontext по маске, строка 820; первый пробный вызов строки 819 отброшен), лишние светлые пиксели
  приведены к цвету воды. К4 ALLEY-2 45–90°: шум и пятно на стене западного крыла сглажены по низкой частоте,
  зерно камня возвращено. К5 ALLEY-1 ≈315–330°: мутный прямоугольник у бочки и тёмная полоса у статуи закрыты
  мягким переносом соседнего газона. GATE-1: О1 шов кроны за воротами (Kontext, 821); О2 тень под сторожкой
  выровнена; О3 проезд и створки ворот (Kontext, 823; вызов 822 отброшен) — створки плотные; О4 рыжая бахрома на
  краю газона перекрашена в тон соседней травы; слой следов MARK-ALLEY-TRACKS перепечатан по новому гравию.
  GATE-2 (копия до правки — `builds/zone1-r27/GATE-2_before_r27_copy.jpg`): О5 балки потолка выпрямлены в виде
  сверху, светлая полоса под ними снята; О6 пятно за ключницей сглажено (предметы исключены); цвет, свет и общий
  вид не менялись, fx оставлены прежние. PIER-1: О9 бурая полоса у берега → вода (Kontext, 824), шов у −118° закрыт;
  О8 тёмная плашка на воде снята; О7 край газона у воды — мягкий, со скатом к воде (Kontext, 825); О10 ушла вместе
  с перерисовкой воды; О11 блик на дальнем холме заменён тоном холма с его фактурой. fx перепечены на пяти уличных
  точках. pano_qa — ГОДНО, run_tests — всё прошло. Кадры: `builds/zone1-r27/sweep/`, до/после —
  `builds/zone1-r27/compare.jpg`, старые файлы — `builds/r27-old/`.
  r28 (QA r12 Р1–Р5; ИИ 7 вызовов, строки журнала 826–832, итого $0.280). Р1 PATH-1 45–135°: вода у правого берега и
  полоса луга у дальнего берега перерисованы (Kontext, 826) — гладкая вода с мягким отражением, у дальнего берега
  естественная кромка; вставлено только по маске воды, ближний берег не тронут. Р2 PATH-1: ближняя стена дома — чёткая
  кладка и окна (Kontext, 827), цвет подогнан по низкой частоте той же стены. Р3 PIER-1: кроны деревьев на берегу в трёх
  местах (у дома, на склоне справа, за сараем) — ветви и листва (Kontext, 828, 830, 831; 829 отброшен — сдвинул деревья
  и добавил сарай); из Kontext взяты только кроны и стволы, небо оставлено своё. Р4 ALLEY-2 и Р5 GATE-1: граница газона
  и гравия сглажена по всему кругу ниже −11° (маска газона сглажена с учётом проекции, по краю — трава из глубины газона
  и гравий из глубины гравия, мягкий переход с травинками); у ALLEY-2 часть у фонтана и статуи исключена. Вызов 832
  (ALLEY-2, Kontext по кромке) отброшен — дорисовал лишний газон. Слой следов на ALLEY-2 перекрашен под новый грунт
  (только цвет под изменённым грунтом, разрешение и форма прежние); слой у GATE-1 не задет (он выше −11°). fx перепечены
  только в изменённых местах. pano_qa — ГОДНО, run_tests — всё прошло. Кадры: `builds/zone1-r28/sweep/`, до/после —
  `builds/zone1-r28/compare.jpg`, старые файлы — `builds/r28-old/`.
  r29 (QA r13 Н1–Н4, без ИИ, $0). Н1 PIER-1: кроны и небо вокруг них на курсах 135–260° возвращены к r27 (`dfda8bc`),
  переход по курсу мягкий (±3°); кроны r28 вне этого сектора оставлены. Подкрутку резкости старых крон не делал —
  чисто не выходит, оставлено как в r27. Н2 PIER-1 ≈51–64°, −4…−7°: белые пятна-«лебеди» на дальней воде закрыты
  водой той же строки с рябью снизу. Н4 PIER-1 ≈228–256°: вертикальная ступенька тона на газоне у сарая выровнена
  (тон каждой полосы газона подогнан к широкому среднему по курсу, только трава). Н3 ALLEY-2 268–350°, −12…−60°: край
  газона сведён к плавной кривой (подгонка по курсу, у концов сектора — к старому краю), гравию под ним возвращено
  зерно с той же высоты по наклону; остальной круг ALLEY-2 не тронут. Слой следов ALLEY-2 перекрашен под новый грунт
  (форма прежняя). fx перепечены только в изменённых местах. pano_qa — ГОДНО, run_tests — всё прошло. Кадры:
  `builds/zone1-r29/sweep/`, до/после — `builds/zone1-r29/compare.jpg`, старые файлы — `builds/r29-old/`.
  r30 (QA r14, без ИИ, $0). PIER-1: все места, где r28 менял кроны и небо, найдены по разнице пикселей r28 (`92e2ad1`)
  и r27 (`dfda8bc`): курсы ≈100–150° и ≈190–320°, наклон −3.5…+43°. Они возвращены к r27 по этой маске (расширена и
  размыта, мягкий край); граница стилей у 260° ушла. Правки r29 (лебеди на воде, ступенька на газоне) сохранены;
  после правки панорама вне них совпадает с r27. fx перепечены только в изменённых местах. Кадры:
  `builds/zone1-r30/sweep/`, старые файлы — `builds/r30-old/`.
  r31 (замечание владельца по v8, ИИ $0.198). Крыло справа от башни (ALLEY-1, курс ≈60–110°) выглядело как два здания:
  высокая стена с карнизом и перед ней низкая пристройка со своей полосой крыши и ступенькой. Блокаут не менялся: в
  `blockout.gd` крыло — один объём (8×7.5×40, вальмовая крыша), пристройки нет, обзор с ALLEY-2/PATH-1 не задет.
  Фасад переписан одним куском в прямолинейном кадре (курс 76°, наклон 15°): flux-general/inpainting с canny-рамкой
  (ровные ряды кладки, тяга между этажами, 4 окна наверху в ряд, внизу окно, арочная дверь, стеклянная дверь, 2 окна,
  водосток); крыша, карниз, ступени, башня и дерево вне маски. Журнал: строка 833 — Kontext ($0.04, отброшен: убрал
  башню), 834 — inpaint ($0.079, отброшен: выступ-рамка вокруг стеклянной двери), 835 — inpaint ($0.079, принят).
  Цвет подогнан к старой тёплой кладке (поканальный множитель + насыщенность + плавный градиент яркости; стекло и белые
  рамы почти не трогались). Касание HS-ALLEY-TERRACE: стеклянная дверь на росписи и раньше стояла левее и ниже двери
  каркаса (сдвиг 2.4°, проходило на 0.52); после перерисовки контур ослаб (0.41) и проверка упала. Дверь перенесена
  на место каркаса (шире, выше, под тягой), под ней — каменная площадка-ступень (платформа 0.4 м из каркаса),
  водосток переставлен между правыми окнами; совпадение 0.48, проверка проходит. Решение 42: на ALLEY-2 и PATH-1 была
  та же двойная стена — туда тот же фасад (водосток на новом месте, двери у своих ступеней) перенесён
  без ИИ (перспективное преобразование по дверям и карнизу, цвет под местный свет); щель у башни, где стояла
  пристройка, закрыта теневой гранью башни. fx: в заменённой области кроны и небо с фасада сняты (fx_r8 принимал
  стену за кроны), остальное как было. Кадры: `builds/zone1-r31/frames/`, `sheet_alley1.jpg`, до/после с кадром
  владельца — `builds/zone1-r31/compare.jpg`, ALLEY-2/PATH-1 — `alley2_before_after.jpg`, `path1_before_after.jpg`;
  старые файлы — `builds/r31-old/`.
  r32 (QA r16, без ИИ, $0). Только ALLEY-1. Н1: в r31 при переносе на панораму маска не захватила старую дверь —
  перед новой двустворчатой дверью осталась старая створка, плюс серая плита-вклейка. Теперь место старой двери и
  столб грубой кладки между дверями закрыты новой стеной (камень из простенка между окнами); одна дверь на месте
  каркаса, вокруг неё тёмный откос (дверь в нише); плиты нет — ступени вытянуты вверх по высоте и сами доходят до
  порога (площадка 0.4 м каркаса). Касание HS-ALLEY-TERRACE — 0.34, проходит. Н1б: светлый остаток старой стены
  справа от фасада заменён небом. Н1г: стена приглушена (насыщенность ниже, оттенок к жёлтому, как у башни),
  мелкая фактура камня усилена и добавлена крупная пятнистость. Н3: прямой край кроны на курсе 150°, +45…+48°
  сделан рваным (построчный сдвиг края с шумом); `cut_check` ALLEY-1 — годно. fx не менялись (на месте правок
  эффектов нет, крона у 150° сохранила своё). Кадры в проекции точки (d 0.6, s 0.2): `builds/zone1-r32/frames/`, `sheet_alley1.jpg`,
  до/после — `builds/zone1-r32/compare.jpg`; старые файлы — `builds/r32-old/`.
  r33 (владелец отклонил крыло в v9; ИИ 3 вызова, $0.273, строки 836–838). Крыло пересобрано в каркасе
  (`art_src/blockout.gd`, блок «east wing»): вальмовая крыша с выносом 0.4 м, подшивная доска и карниз, межэтажный
  пояс, цоколь, руст (квадры) на обоих углах, водосточная труба с воронкой на свободном углу (9, −44); три окна
  второго этажа; на первом этаже одна застеклённая двустворчатая дверь (x 9, z −47.3) в каменном обрамлении
  с перемычкой и фонарём; арочная дверь убрана (стена). Каменное крыльцо: площадка 0.85 м (пол дома), три ступени,
  боковые щёки с плитой. Перила и площадка 0.4 м убраны. Роспись: вид ALLEY-1 (yaw 80, pitch 12, поле 86°,
  1344×896 — с запасом под зум 1.15) — крыло, башня и земля перед ними одним кадром, flux-general inpainting
  + canny по рёбрам каркаса, затравка — текстура камня башни по классам каркаса (стена/крыша/крыльцо/стекло);
  принят seed 3303, сила 0.88. Тон и разброс камня стены подведены к освещённой грани башни, мелкая фактура
  взята с башни; земля перед крыльцом — по асфальту аллеи. ALLEY-2 и PATH-1 (решение 42): тот же рисунок
  перенесён по геометрии каркаса (каждый пиксель крыла → его точка в мире → пиксель ALLEY-1, с проверкой
  глубины); южная грань, видная только с PATH-1, — камень стены в тени; старые окна и арочная дверь там убраны.
  fx: на новом крыле кроны и даль (G, B) обнулены. Касание HS-ALLEY-TERRACE — по двери каркаса: в
  `art_src/painted/VP-ALLEY-1_anchors.json` 81.6°/+0.3° (было 76.6°/−2.0°), через `pano_bake.py` обновлены
  `pano_anchors.yaml` и `hotspots.yaml`; obj_match 0.92. От каркаса: `render_panos.sh --scene=slice01` обновил
  `assets/map/map_grounds.jpg` (новая крыша на карте); раскрашенные панорамы сохранены. Не тронуто:
  копия террасы в `blockout_house.gd` (чужой файл). Бюджет: сумма по журналу $39.49 из $40 (решение 43).
  PIER-1 тоже видит крыло издали (≈14°): pano_qa поймал разницу тона ALLEY-1 ↔ PIER-1 (ΔE 10.8), поэтому крыло
  перенесено и туда тем же способом; остаток старой высокой крыши за новой вальмой заменён небом с ветками.
  Кадры: `builds/zone1-r33/` (VP-ALLEY-1_y*_p*.jpg, листы ALLEY-1/ALLEY-2/PATH-1/PIER-1, `owner_compare.jpg`);
  старые файлы — `builds/r33-old/`.
  r34 (QA r18 В1–В4, без ИИ, $0). Форма r33 оставлена; материал стены заменён фасадом r32 (кадр ALLEY-1 yaw 80,
  pitch 12, поле 86°). Плоскость стены та же (x 9), поэтому кладка r32 ложится без деформации; окна, арочная дверь,
  труба и пояс r32 сняты клонированием кладки по рядам (полоса чистой кладки между окнами, со сдвигом на каждый
  ряд). Пояс r32 перенесён по столбцам на высоту пояса каркаса (3.85–4.05 м). Окно r32 (переплёт, стекло
  с отражением, подоконник) поставлено гомографией на три окна каркаса; стеклянная двустворчатая дверь r32 с
  квадратным переплётом — на дверь каркаса; обрамление и перемычка — та же кладка, светлее и мельче. Угловые камни —
  рисунок r33 × зерно кладки, цоколь и стена подведены по тону к освещённой грани башни, мягкая тень башни на левой
  части стены. Крыльцо: насыщенность −40 %, фактура ступеней r32, грязь. Перенос на ALLEY-2, PATH-1, PIER-1 — как в
  r33; на ALLEY-2 у основания крыла вместо асфальта с ALLEY-1 теперь гравий этой же точки (В4). Касание
  HS-ALLEY-TERRACE: obj_match 0.57. Кадры, лист «скриншот владельца / r33 / r34» и крупный кадр крыла:
  `builds/zone1-r34/`.
  r35 (QA r19 Н1–Н4, В1, В3, без ИИ, $0). Окна, дверь и тень башни r34 оставлены. Н1: серая полоса у двери была
  маской крыльца, захватившей низ двери (x 8.9 < 9.0); крыльцо больше не заходит на стену выше площадки — створки
  до порога. Обрамление и перемычка двери вернулись по каркасу (наличник, перемычка с двумя швами, тёмный откос),
  материал — кладка r35. Левая створка — зеркало ровной правой створки r32 (перекоса нет), между ними притвор.
  На ALLEY-2 невидимая с ALLEY-1 грань левой тумбы закрашивается камнем крыльца, а не размытым соседом (двойника
  нет). В1: кладка собрана заново кусками из трёх чистых полос r32 по рядам (ряды по швам r32), куски случайной
  длины, часть отражена, у каждого свой тон, вертикальные швы; поверх — мелкая фактура башни (high-pass, у каждого
  ряда свой сдвиг). Цвет сведён к башне/дому: замер `builds/zone1-qa-r19/scripts/measure.py` на кадре игры
  yaw 75: стена 7.1 / 6.9 (было 4.0 / 4.0), башня 7.2, дом 6.2–6.4; цвет (190,153,99), было (203,161,88).
  Н2: гравий перед крылом — гравий r32 этой же точки, место старых ступеней — клон гравия из тех же рядов левее,
  края размыты (18 px). Цоколь — кладка ×0.86; крыльцо — тон и форма r33 после вертикального медианного фильтра
  (полосы-«доски» ушли), камень и зерно ступеней r32, грязь. Н3: по окну r32 слева и справа от двери на осях окон
  второго этажа (только роспись, касаний нет). Фонарь — лампа с башни. Водосток перекрашен в чёрный чугун, синий
  ореол снят. Перенос на ALLEY-2, PATH-1, PIER-1 — как в r33. obj_match HS-ALLEY-TERRACE 0.73. Кадры, листы,
  «скриншот владельца / r34 / r35», дверь ×2, замер: `builds/zone1-r35/`.
  r36 (замечание владельца по v10, `builds/zone1-owner-v10/owner_gable.jpg`; без ИИ, $0). Кадр владельца —
  VP-ALLEY-1, курс ≈312, наклон ≈40, увеличение ≈1.3 (не ALLEY-2; статуя с колоколом стоит у ALLEY-1). Щипец
  южного торца западного (служебного) крыла (x −15…−5.5, z −53) был деревянной обшивкой выше и уже каркаса, с
  рваным левым краем, отдельной доской справа, медным «заломом» под коньком и трубой, слитой с обшивкой; на
  четырёх точках он был разный. Каркас: крыша крыла 45° (конёк 12.0 м, было 10.0 — при 31° щипец снизу с ALLEY-1
  читался как плоская крыша), труба 1.0×0.9 м за щипцом, верх 13.5 м (`blockout.gd`, крыло). Роспись построена
  лучами по этой геометрии, одинаково на ALLEY-1, ALLEY-2, PATH-1, PIER-1 (`builds/zone1-r36/gable.py`): каменный
  щипец заподлицо со стеной (кладка из стены этой же точки, куски по рядам, низкие частоты — от стены прямо под
  щипцом, переход по линии верха старой стены, тень под свесом), свес 0.3 м с ровными тёмными досками по скатам
  и карнизу, шифер на видимом скате (PIER-1), отдельная труба с карнизом и двумя горшками. Выше силуэта — небо
  (квадратичный градиент по окрестному небу + размытая разность, шов не виден). Привязка к росписи: на ALLEY-1
  крыло нарисовано в 1.16 раза крупнее каркаса — модель масштабирована от юго-восточного угла; восточный карниз
  ALLEY-1 обрезан у главного дома (z −60.7), на ALLEY-2 узкая восточная стена не тронута. fx: G/B пересчитаны
  по долям неба/нового. Кадры щипца с 4 точек (0/+20/+40), лист «скриншот владельца / было / стало»:
  `builds/zone1-r36/`; копии до правки — `builds/r36-old/`.
  r37 (замечания директора по r36: «картонный» щипец; без ИИ, $0). Каркас: крыша крыла 54° (конёк 14.0 м) — при
  45° глаз ALLEY-1 был ниже плоскости восточного ската и скат геометрически не был виден; при 54° он виден с
  ALLEY-1 полосой, западный — с PIER-1. Труба на коньке в 4.5 м за щипцом (z −57.9…−57.0, верх 15.5 м). Роспись
  снова от r35 тем же `gable.py`: скаты — каменная плитка по рядам (0.21 м, разбежка швов, тон каждой плитки),
  цвет и зерно — кровля главного дома с ALLEY-1, свет по нормали ската, коньковый ряд, тень трубы на скате.
  Свес 0.3 м: торцевая доска обрезана по низу карниза, на ALLEY-1 модель наклонена по линии верха стены
  (сдвиг −0.066 м/м), левый конец свеса теперь у угла стены, а не ниже. Кладка щипца: мелкая разница тона по
  камням (±5 %) и затенение к коньку (до −13 %); цвет стены под щипцом ограничен ±10 % (без тёмных пятен у
  водостока). С ALLEY-2 труба закрыта щипцом (по геометрии). На ALLEY-1 дальний конец кровли крыла уходит за
  нарисованную кровлю главного дома (её угол оставлен поверх, curve_check по коньку годно). Листы «скриншот владельца / r36 / r37» и кадры
  0/+20/+40 с четырёх точек: `builds/zone1-r37/`; копии r36 — `builds/r37-old/`.
  r38 (QA r21 Щ1–Щ4, `docs/qa/zone1-sweep-r21.md`; без ИИ, $0). Щ1: на ALLEY-2 глаз стоит в 0.5 м от плоскости
  восточной стены, и уходящий назад восточный карниз (доска, подшив, скат) ложился чёрным клином до высоты окна.
  Теперь восточный свес на ALLEY-2 только у угла щипца (z ≥ −53.6); правее — небо, стена угла доведена до
  нарисованного края (x −5.21), чугунный водосток продолжен до свеса. Щ2: кладка щипца — «лоскутами» без
  смешивания (min-cut по шву, без размытия) из стены этой же точки под щипцом, в той же плоскости и масштабе; окна,
  статуя, фонарь — исключены; источник не повторяется (окна-источники не перекрываются); у угла лоскуты берутся из
  того же столбца — угловые камни идут вверх до карниза. Тон — по стене прямо под щипцом (по столбцам, с угловыми
  камнями), крупные пятна сняты; стык со старой стеной идёт по шву кладки (min-cut), ровной полосы нет. Замер QA
  на кадре 315°/+40°/×1.3: щипец 4.9–5.5 (было 3.8–3.9) при стене 4.9; цвет (200–202, 142–144, 68–69) при стене
  (213, 154, 75) — лёгкое затенение к коньку −5 %. Щ3: труба — кирпич по рядам (0.075 м, разбежка, раствор), цвета
  кирпичей — выборка с трубы главного дома на ALLEY-1 (`chim_body.npy`), колпак — тон её колпака; фактура 4.6 (было
  2.9, у трубы дома 5.7). Кромки скатов: край плитки разной толщины по рядам в тоне кровли, тень под плиткой на
  доске, волокно доски вдоль ската. Щ4: ветер (fx B) снят со стен, статуй, столбов, кромок крыш и решёток — по
  блокауту (здания, статуи, столбы ближе 30 м), на ALLEY-1 в окне 290–312° ещё и по цвету (не листва); затронуты
  ALLEY-1 (стена крыла и статуя), ALLEY-2 (угол крыла у окна), PIER-1 (кромка крыши сарая), GATE-1 (прутья
  ограды); PATH-1 и GATE-2 чистые. Маски этих точек сделаны по росписи, а не блокаутом, поэтому `render_fx_masks.sh
  --only` их бы испортил (вернул кроны блокаута) — правка точечная, в самих PNG. Скрипты: `builds/zone1-r38/`;
  листы «скриншот владельца / r37 / r38», кадр ALLEY-2 90°/+20° до/после, замеры, съёмка «живой картинки» — там же;
  копии r37 — `builds/r38-old/`. «Живая картинка» (скрипт QA r21, ALLEY-1 300°/+10°, 4 кадра через 0.7 с): на
  стене и статуе движется 179 px против 2276 в r37 (остаток — падающие листья). pano_qa ГОДНО, run_tests ALL PASSED.

### r17, решение 42 — PATH-1 и PIER-1: дом, башня и сарай по канону других точек (художник-2)
- **Метод.** Дом, крылья и башня на PATH-1 перенесены с ALLEY-1/ALLEY-2 через геометрию блокаута (выпуклые тела
  `_house`, трассировка лучей из PATH-1, выборка с проверкой видимости и с вырезом статуи, бочки, совы и фонтана).
  Скрытые грани взяты зеркально с видимых; крыши — процедурная черепица (сланец; у башни высокая пирамида, как на
  ALLEY-1). Башня: светлый камень, циферблат на южной грани — тёмная бронза, стрелки не читаются (по
  `tower_ref_alley1.png` / `dial_ref_alley1_zoom.png`). Старый кремовый дом, синие таблички, белый ящик и надписи
  на двери убраны; места в мире прежние. Тропа к развилке дорисована процедурно.
  Сарай на PATH-1 переведён в канон PIER-1: серая крыша, тёмные доски, под ним вместо камней — вода и три сваи.
  PIER-1: лодка с человеком убрана (вода), размытые пятна на воде между мостками и сараем заменены ровной водой.
  С PATH-1 эта лодка не видна (проверено по геометрии и кадрам).
- **ИИ:** $0.162, строки 789–794 (сиды 1731–1736); отклонены F2 (ворота гаража, фонарь) и F4 (клумба). Итог журнала ≈ $36.85.
- **Файлы:** `game/assets/pano/pan_path_n1_day.jpg`, `game/art_src/painted/pan_path_n1_day.jpg`,
  `game/assets/pano_fx/pan_path_n1_day_fx.png` (небо над старым домом, вода под сваями, новые стены);
  `pan_pier_n1_day.jpg` (assets и art_src), маска PIER не менялась. Точки касания, маркеры, слой следов, плащ — не тронуты.
- **Кадры:** `builds/zone1-r17/sweep/` (path1, pier1 — по 62), стык 0/360 ±5° — `builds/zone1-r17/wrap/` (27),
  сравнение — `builds/zone1-r17/compare42.jpg`. Просмотрен каждый. `run_tests.sh` — зелёный.
- **Остатки:** южная стена западного крыла мягковата (сильное увеличение с ALLEY-2); южный торец восточного крыла —
  узкая полоса; ИИ добавил маленькую дверь погреба и короткую дорожку вдоль крыла.
- **Расхождение:** на ALLEY-2 циферблаты на двух гранях башни (западной и южной), на ALLEY-1 — только на южной.
  PATH-1 сделан как ALLEY-1.

### r18 — QA r3 Н1–Н3: PATH-1 после переноса дома, сторожка снаружи (художник-2)
- **Н1, PATH-1, вид к развилке (180°).**
  - Тропа за меткой: гравий от тропы под ногами до гребня склона. Ось и сужение — по блокауту (FORK_PATH и рельеф `h()`): тропа уходит за гребень на ≈ +4.5°, дальше её закрывает склон. Сначала тропа построена по геометрии, потом один проход ИИ на силе 0.6 только по маске тропы.
  - Прямой шов света и тени на газоне заменён плавным переходом по строкам.
  - Нижняя часть башни у левого края: сквозное небо и «срез» закрыты кладкой той же башни, край прямой.
  - Светлый столб между крылом и башней убран: стена и крыша главного дома продолжены до башни.
  - Торец восточного крыла — цельная узкая стена из медового камня с тенью под свесом и щипцовой доской; полосы и голубое «стекло» убраны.
- **Н2, флигель.**
  - Южный торец (z = −53) заново спроецирован с картины ALLEY-2 через плоскость блокаута. Окна стоят там же, где на ALLEY-2; верх — те же вертикальные доски того же цвета, силуэт по ALLEY-2.
  - На развёртке статуя заменена кладкой, нижнее правое окно восстановлено по верхнему, растянутый угол и низ заменены соседней кладкой.
  - Узор «зигзаг», заплата, два вида цоколя и дверь погреба, добавленная ИИ в r17, ушли.
  - Маска fx (небо) поправлена под новый силуэт и закрытые места.
- **Н3, сторожка.**
  - По блокауту дверь на западной стене, у юго-западного угла; окно на южной (щипцовой) стене. GATE-2 этому соответствует, правка — в GATE-1.
  - На GATE-1 угол был нарисован, но не читался. Южная грань переведена в тень, у угла светлое ребро и водосточная труба. Окно осталось на южной грани, на месте окна блокаута.
  - Дверь снаружи теперь как изнутри: тёмный орех, четыре филёнки, латунная ручка-рычаг.
  - Кодовая панель, точка касания HS-GATE-LOCK и метки не тронуты. GATE-2 не менялся.
- **ИИ:** $0.005, строка 795 (сид 1801). Итог журнала ≈ $36.85.
- **Файлы:** `pan_path_n1_day.jpg` и `pan_gate_n1_day.jpg` (assets и art_src), `pano_fx/pan_path_n1_day_fx.png`.
- **Кадры:**
  - `builds/zone1-r18/sweep/` — path1, gate1, gate2, по 62 кадра;
  - `builds/zone1-r18/wrap/` — стык ±5° на −40/0/+40, PATH-1 и GATE-1;
  - лист `builds/zone1-r18/gatehouse_compare.jpg`.
  - Просмотрен каждый кадр. `run_tests.sh` — зелёный.
- **Остатки:**
  - у основания южного торца флигеля несколько тёмных пятен-«потёков»;
  - тропа к гребню гладковата, мелкого гравия мало;
  - внутри GATE-2 на двери две ручки, снаружи одна;
  - малое окно GATE-2 на северной стороне в блокауте не значится, но снаружи его не видно.

### r19 — деревья при взгляде вверх (GATE-1, PATH-1, PIER-1, GATE-2) и обломки руины у мостков PIER-1 (художник-2)
- **Деревья.** Кадры +20/+30/+40° через 30° по кругу на четырёх точках: `builds/zone1-r19/before/` (144), листы `builds/zone1-r19/sheets/`. Просмотрен каждый кадр. Обрубков, срезанных верхушек, дупел на срезе и размытых крон без веток не найдено. На GATE-2 в окне видно цельное голое дерево. Правок нет.
- **PIER-1, руина в воде** (≈ 300–318° по панораме, левее мостков у метки «Наверх, на тропу»). Кладка и блоки вместе с отражением заменены ровной водой: тёплое отражение берега справа переходит в светлую воду слева. Перила, доски, сарай, будка и точки касания не тронуты. В маске fx на месте обломков теперь вода.
  - Первый проход ИИ (сид 1802) дорисовал отражение несуществующего дерева, отклонён. Вместо него переход по строкам, затем мягкий проход ИИ (сид 1803, сила 0.55) и ручная правка у перил.
- **ИИ:** $0.036, строки 797 и 799. Итог журнала на момент записи ≈ $37.6 (вместе с параллельной работой по ALLEY).
- **Файлы:** `pan_pier_n1_day.jpg` (assets и art_src), `pano_fx/pan_pier_n1_day_fx.png`.
- **Кадры:** `builds/zone1-r19/pier_ruin/sweep/` (полный обход, 62), `builds/zone1-r19/pier_ruin/wrap/` (стык ±5°). Просмотрены.

### r20 — укороченные мостки: сарай у их начала (PIER-1, PATH-1) (художник-2)
- **Повод:** блокаут 3f0f115 — мостки 13 м вместо 22, точка PIER-1 сдвинута к берегу на 9 м, сарай в 3.9 м за ней, дверь с замком смотрит на точку (HS-PIER-SHED 204.3°/−10.8°).
- **PIER-1.** Вперёд (≈ 30–150° от будки до правого берега) картина прежняя: будка, бушлат, круг, удочка, ведро не тронуты. Задняя половина перерисована по новому блокауту:
  - берег, склон, деревья, дом и башня — проход ИИ по текущей картине с ControlNet (глубина + контуры), затем проход по склейке (сила 0.6) и ESRGAN x2;
  - шов на стыке 0/360 и тёмная башня — отдельный проход по полосе (башня медового камня, тёмная шатровая крыша);
  - сарай: сначала нарисован по блокауту вручную (тёмные вертикальные доски, серая сланцевая крыша, дощатая дверь, широкие ворота для лодки, латунная накладка замка у точки касания), затем мягкий проход ИИ (сила 0.62). Замок в ~1.5° от HS-PIER-SHED;
  - камней руины в воде нет; дальний берег прежний;
  - стыки старой и новой частей по небу и воде (≈ 152° и 83°) выровнены по цвету.
  - Отклонено: первый проход (E1) — мультяшный (мягкая маска и подложка из блокаута).
- **PATH-1.** Перерисован только участок мостков: мостки короче, сарай у их начала на берегу, серая сланцевая крыша, тёмные доски; будка у конца мостков. Подложка — блокаут, перекрашенный под картину, затем проход ИИ (сила 0.8). Стены сарая притемнены под PIER-1, на торце дощатая дверь с латунной накладкой. Остальная панорама не менялась.
- **Маски fx:** PIER-1 — вперёд прежняя, сзади вода по блокауту (сарай, мостки, берег — без воды), небо и кроны по новой картине. PATH-1 — переделан только участок мостков: вода по блокауту, без сарая и мостков. Слой следов и слой бушлата не трогал.
- **ИИ:** $0.578, строки 811–818. Итог журнала ≈ $38.46.
- **Файлы:** `pan_pier_n1_day.jpg`, `pan_path_n1_day.jpg` (assets и art_src), `pano_fx/pan_pier_n1_day_fx.png`, `pano_fx/pan_path_n1_day_fx.png`.
- **Кадры:** `builds/zone1-r20/sweep/` (pier1, path1 — по 62), `builds/zone1-r20/wrap/` (стык ±5° на −40/0/+40), `builds/zone1-r20/compare.jpg` (сарай и мостки с обеих точек), `builds/zone1-r20/pier1_door_210.jpg` (дверь с замком). Просмотрен каждый кадр.
- **Остатки:**
  - с PATH-1 сарай виден с торца, дверь на нём маленькая и плоская; ворот для лодки с этой точки не видно;
  - у сарая на PIER-1 у угла свисает верёвка, дорисованная ИИ;
  - верхушка дерева за сараем на PATH-1 чуть срезана по горизонтали (≈ 1°);
  - вода у правого берега PIER-1 (вперёд, прежняя часть) местами размыта.
- **Доводка r20 (без ИИ), решение 42:**
  - PATH-1, торец сарая к мосткам: переделан по геометрии блокаута. Щипец заменён скатом вальмовой крыши из того же сланца, как на PIER-1. На стене нарисованы тёмные вертикальные доски, слева дощатая дверь с латунной накладкой замка, справа широкие двустворчатые ворота; пропорции сняты с PIER-1.
  - PIER-1: убрана верёвка с кольцом у угла сарая.
  - PATH-1: верхушка дерева за сараем дорисована куполом вместо горизонтального среза.
  - Кадры: `builds/zone1-r20/sweep2/` (обход PATH-1 и PIER-1), лист `builds/zone1-r20/compare2.jpg`.

### r21 — QA r5: дом и башня с мостков, форма сарая, вода, деревья у берега (PIER-1, PATH-1) (художник-2)
- **Метод:** без ИИ ($0). Перенос по геометрии блокаута (как в r17), рендер сарая по блокауту, ручные заливки.
- **З1, решение 42 — дом и башня с PIER-1 (≈ 180°).** Старый кремовый дом и башня с часами заменены переносом с ALLEY-1, ALLEY-2 и PATH-1 по геометрии блокаута: медовый камень, крылья, узкая башня с шатровой крышей, тёмный циферблат без читаемых стрелок. Левый конец крыла достроен по фасаду той же точки. Деревья перед домом сохранены; небо за старой башней восстановлено, ветви дерева справа плавно уходят в небо.
- **Форма сарая.** Обе точки сверены с блокаутом (≈ 3.5 × 4 м, двускатная крыша, конёк вдоль мостков). На PATH-1 сарай перерисован заново по геометрии (короче, как в блокауте: торец и бок, тёмные доски, сланцевая крыша); под старым силуэтом дорисованы вода, берег и крона. На PIER-1 щипец над дверью теперь из досок, крыша по блокауту.
- **З2 — светлая «плита» на воде (≈ 80–120°, наклон −30).** Причина в маске fx: прямоугольник без воды у дальнего берега. Маска воды доведена до берега; в картине выровнен шов воды по всей высоте.
- **З3 — деревья в воде.** Под двумя группами деревьев (≈ 110–135° и ≈ 255–285°) дорисован берег: трава по соседнему склону, мягкий край, тёмная мокрая кромка, отражение в воде. В маске fx там больше не вода.
- **Не тронуто:** точки касания, слои, остальная картина.
- **Файлы:** `pan_pier_n1_day.jpg`, `pan_path_n1_day.jpg` (assets и art_src), `pano_fx/pan_pier_n1_day_fx.png`, `pano_fx/pan_path_n1_day_fx.png`.
- **Кадры:** `builds/zone1-r21/sweep/` (pier1, path1 — полный обход, 124), `builds/zone1-r21/wrap/` (стык 0/360), `builds/zone1-r21/compare.jpg` (дом, башня и сарай с ALLEY-1, PATH-1, PIER-1; с ALLEY-1 сарай закрыт склоном). Просмотрены.
- **Остатки:** новый берег под деревьями читается немного плоским; на PIER-1 у трубы дома остался небольшой обрывок старой кровли.

### r22 — QA r6: небо, берег, дом, крыша сарая (только PIER-1) (художник-2)
- **Метод:** без ИИ ($0), ручная правка и расчёт по картинке.
- **Б1, небо 165–195°.** Небо задней половины (≈ 60–300° по курсу, от зенита до линии деревьев) перерисовано сплошным плавным градиентом. Градиент подобран по чистому небу соседних участков, прямоугольники вклейки r17–r21 убраны. Ветви деревьев сохранены: исправлен только тон неба за ними. Угол башни сдвинут с линии стыка 0/360 на ≈ 0.8° (грань сжата, общая ширина прежняя), шов стыка сглажен на 5 px по стене башни. Seam_check стыка: 10 плохих строк и ΔL 2.5 (r5: 19 и 3.4, r6: 117 и 8.8); над горизонтом на 150–215° кандидатов нет.
- **З1, берег под деревьями ≈ 110–135°.** «Островок» и размытый ил заменены одним травяным склоном, который продолжает газон справа. Тон и освещение взяты с самого газона, ниже он плавно темнеет. Кромка неровная и тёмная, вода у неё с отражением склона. Деревья стоят на склоне. Маска воды fx переделана по новому берегу.
- **З2, дом.** Серые корпуса приведены к медовому тону соседних. Кровля левого корпуса — ровный скат из сланца, конёк правого — ровная линия. Остаток старой крыши у трубы убран, труба перерисована.
- **М2, крыша сарая.** Снизу с мостков видны только кромка ската и левый свес. Они сделаны из того же сланца, что на PATH-1; щипец остался дощатым.
- **Файлы:** `pan_pier_n1_day.jpg` (assets и art_src), `pano_fx/pan_pier_n1_day_fx.png`.
- **Кадры:** `builds/zone1-r22/sweep/` (полный обход PIER-1, 62), `builds/zone1-r22/wrap/`, `builds/zone1-r22/compare.jpg` (до/после по пунктам), `builds/zone1-r22/seam_check.txt`. Просмотрены.
- **Остатки:** у пирса вода у нового берега чуть светлее дальней; на боковой грани башни у стыка лёгкое размытие шириной ≈ 5 px.

## r23 — замечания владельца по v6 (без ИИ, решение 48)

- **PIER-1, вид «на тропу».** Клин светлой воды между низом газона и перилами мостков (yaw ≈ 140–170°) переписан травяным склоном до перил: цвет газона продолжен, фактура взята со склона. В fx на новой земле R = 0. Обрезанный плоско фронтон западного крыла (из-за этого крыша с мостков выглядела «сломанной») достроен треугольником по блокауту: конёк ≈ (3906, 742) в развёртке, доски, свес, кровельная кромка. В fx на фронтоне G = 0 и B = 0.
- **Крыльцо, решение 42.** По блокауту у двустворчатой двери одна площадка. В v6 сбоку была ещё лестница к арочной двери: на ALLEY-1 она стояла за лестницей застеклённой двери («две лестницы одна перед другой»), на ALLEY-2 тоже была. Лишняя лестница убрана на обеих точках: на её месте стена, арочная дверь опущена до земли. Лестница у застеклённой двери на ALLEY-1 не тронута. PATH-1 и PIER-1 этого крыльца не видят.
- **Сова.** На ALLEY-1 сова в порядке, не тронута. На ALLEY-2 вместо совы была «ваза» с бесформенной головой: её заменила сова с ALLEY-1, сжатая по ширине (вид в три четверти) и подогнанная по тону и свету. Окно за совой восстановлено.
- **Проверки.** Шов 0/360: PIER 10 строк (как в r22), ALLEY-1 0, ALLEY-2 47 (было 49). Лист сравнения: `builds/zone1-r23/compare.jpg`. Отчёт seam_check: `builds/zone1-r23/seam_check.txt`.
- **r23b, решение 42.** На ALLEY-2 у застеклённой двери вместо плоской полосы теперь четыре ступени. Камень ступеней взят с ALLEY-1, ширина и положение — по площадке блокаута (симметрично двери, как её видно с ALLEY-2). Шов 0/360 на ALLEY-2: 46 строк. Новых швов seam_check в месте правки не нашёл. Лист с крыльцом с двух точек рядом: `builds/zone1-r23/compare2.jpg`.
