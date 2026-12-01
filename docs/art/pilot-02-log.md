# Арт-пилот 02 (реалистичная роспись поверх 3D-каркаса) — журнал запросов fal

Решение владельца № 34; потолок **15 USD**. Точка: VP-ALLEY-1 (двор с фонтаном), затем VP-GATE-1. Каждый запрос — строка ниже; «≈ $» — оценка по прайсу страницы модели fal на 01.12. В запросах нет названия проекта и личных данных; картинки владельца (скриншоты чужих игр) на вход генерации **не подаются** — стиль задаётся текстом и нашими же генерациями (иначе риск сходства с чужими работами).

## Цены и лицензии (страницы моделей fal, 01.12)

| Модель (fal) | Цена | Лицензия выхода | Применение |
|---|---|---|---|
| `fal-ai/flux-general` (FLUX.1 [dev] + ControlNet Union InstantX: depth, canny) | 0,075 $ / мегапиксель | коммерческое через fal (licenseType commercial); веса InstantX ControlNet — Apache-2.0-совместимая лицензия FLUX dev через fal | роспись видов панорамы по глубине и контурам |
| `fal-ai/flux-pro/kontext` | 0,04 $ / изображение | коммерческое через fal | правки, люди по описанию |
| `fal-ai/flux/dev` | 0,025 $ / мегапиксель | коммерческое через fal | концепты |
| `fal-ai/hyper3d/rodin` | 0,40 $ / генерация | коммерческое через fal | 3D людей |

## Запросы

| # | Время (UTC) | Модель | Что | Кол-во | ≈ $ | Итого ≈ $ | Результат |
|---|---|---|---|---|---|---|---|
| 1 | 12-01 01:36 | `fal-ai/flux-general` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль A1 | 1 | 0.079 | 0.079 | ok → v0/ (1 файл.) |
| 2 | 12-01 01:36 | `fal-ai/flux-general` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): стиль A1 | 1 | 0.079 | 0.158 | ok → v7/ (1 файл.) |
| 3 | 12-01 01:37 | `fal-ai/flux-general` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.237 | ok → v0/ (1 файл.) |
| 4 | 12-01 01:37 | `fal-ai/flux-general` | VP-ALLEY-1 вид 1 (yaw 45.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.316 | ok → v1/ (1 файл.) |
| 5 | 12-01 01:37 | `fal-ai/flux-general` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.395 | ok → v2/ (1 файл.) |
| 6 | 12-01 01:37 | `fal-ai/flux-general` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.474 | ok → v3/ (1 файл.) |
| 7 | 12-01 01:38 | `fal-ai/flux-general` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.553 | ok → v4/ (1 файл.) |
| 8 | 12-01 01:38 | `fal-ai/flux-general` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.632 | ok → v5/ (1 файл.) |
| 9 | 12-01 01:38 | `fal-ai/flux-general` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.711 | ok → v6/ (1 файл.) |
| 10 | 12-01 01:38 | `fal-ai/flux-general` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): стиль A2 | 1 | 0.079 | 0.790 | ok → v7/ (1 файл.) |
| 11 | 12-01 01:38 | `fal-ai/flux-general` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): стиль A2 | 1 | 0.079 | 0.869 | ok → v8/ (1 файл.) |
| 12 | 12-01 01:38 | `fal-ai/flux-general` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): стиль A2 | 1 | 0.079 | 0.948 | ok → v9/ (1 файл.) |
| 13 | 12-01 01:39 | `fal-ai/flux-general` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): стиль A2 | 1 | 0.079 | 1.027 | ok → v10/ (1 файл.) |
| 14 | 12-01 01:39 | `fal-ai/flux-general` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): стиль A2 | 1 | 0.079 | 1.106 | ok → v11/ (1 файл.) |
| 15 | 12-01 01:39 | `fal-ai/flux-general` | VP-ALLEY-1 вид 12 (yaw 0.0, pitch 60.0): стиль A2 | 1 | 0.079 | 1.185 | ok → v12/ (1 файл.) |
| 16 | 12-01 01:42 | `fal-ai/flux-general` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль A3 | 1 | 0.079 | 1.264 | ok → v0/ (1 файл.) |
| 17 | 12-01 01:42 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль B1 (img2img 0.8) | 1 | 0.079 | 1.343 | ok → v0/ (1 файл.) |
| 18 | 12-01 01:42 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): стиль B1 (img2img 0.8) | 1 | 0.079 | 1.422 | ok → v7/ (1 файл.) |
| 19 | 12-01 01:43 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль B2 (img2img 0.94) | 1 | 0.079 | 1.501 | ok → v0/ (1 файл.) |
| 20 | 12-01 01:43 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): стиль B2 (img2img 0.94) | 1 | 0.079 | 1.580 | ok → v7/ (1 файл.) |
| 21 | 12-01 01:43 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 1.659 | ok → v0/ (1 файл.) |
| 22 | 12-01 01:43 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 1 (yaw 45.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 1.738 | ok → v1/ (1 файл.) |
| 23 | 12-01 01:44 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 1.817 | ok → v2/ (1 файл.) |
| 24 | 12-01 01:44 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 1.896 | ok → v3/ (1 файл.) |
| 25 | 12-01 01:44 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 1.975 | ok → v4/ (1 файл.) |
| 26 | 12-01 01:44 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.054 | ok → v5/ (1 файл.) |
| 27 | 12-01 01:44 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.133 | ok → v6/ (1 файл.) |
| 28 | 12-01 01:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.212 | ok → v7/ (1 файл.) |
| 29 | 12-01 01:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.291 | ok → v8/ (1 файл.) |
| 30 | 12-01 01:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.370 | ok → v9/ (1 файл.) |
| 31 | 12-01 01:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.449 | ok → v10/ (1 файл.) |
| 32 | 12-01 01:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.528 | ok → v11/ (1 файл.) |
| 33 | 12-01 01:45 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 12 (yaw 0.0, pitch 60.0): стиль B3 (img2img 0.95) | 1 | 0.079 | 2.607 | ok → v12/ (1 файл.) |
