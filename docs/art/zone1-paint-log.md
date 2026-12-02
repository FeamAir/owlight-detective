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
