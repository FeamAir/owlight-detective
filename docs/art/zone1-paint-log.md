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
