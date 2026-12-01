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
| 34 | 12-01 01:49 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): стиль B4 | 1 | 0.079 | 2.686 | ok → v0/ (1 файл.) |
| 35 | 12-01 01:50 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 1 (yaw 45.0, pitch 0.0): стиль B4 | 1 | 0.079 | 2.765 | ok → v1/ (1 файл.) |
| 36 | 12-01 01:50 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 0.0): стиль B4 | 1 | 0.079 | 2.844 | ok → v2/ (1 файл.) |
| 37 | 12-01 01:50 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): стиль B4 | 1 | 0.079 | 2.923 | ok → v3/ (1 файл.) |
| 38 | 12-01 01:50 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): стиль B4 | 1 | 0.079 | 3.002 | ok → v4/ (1 файл.) |
| 39 | 12-01 01:50 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): стиль B4 | 1 | 0.079 | 3.081 | ok → v5/ (1 файл.) |
| 40 | 12-01 01:52 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 0.0): стиль B4 | 1 | 0.079 | 3.160 | ok → v6/ (1 файл.) |
| 41 | 12-01 01:54 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): стиль B4 | 1 | 0.079 | 3.239 | ok → v7/ (1 файл.) |
| 42 | 12-01 01:54 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): стиль B4 | 1 | 0.079 | 3.318 | ok → v8/ (1 файл.) |
| 43 | 12-01 01:54 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): стиль B4 | 1 | 0.079 | 3.397 | ok → v9/ (1 файл.) |
| 44 | 12-01 01:55 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): стиль B4 | 1 | 0.079 | 3.476 | ok → v10/ (1 файл.) |
| 45 | 12-01 01:56 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): стиль B4 | 1 | 0.079 | 3.555 | ok → v11/ (1 файл.) |
| 46 | 12-01 01:56 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 12 (yaw 0.0, pitch 90.0): стиль B4 | 1 | 0.079 | 3.634 | ok → v12/ (1 файл.) |
| 47 | 12-01 01:56 | `fal-ai/flux-general/image-to-image` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0): стиль B4 | 1 | 0.079 | 3.713 | ok → v13/ (1 файл.) |
| 48 | 12-01 01:58 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 0: Kontext Pro — рестайл рендера каркаса | 1 | 0.040 | 3.753 | ok → v0/ (1 файл.) |
| 49 | 12-01 01:58 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 7: Kontext Pro — рестайл рендера каркаса | 1 | 0.040 | 3.793 | ok → v7/ (1 файл.) |
| 50 | 12-01 01:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 3.833 | ok → v0/ (1 файл.) |
| 51 | 12-01 01:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 1 (yaw 45.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 3.873 | ok → v1/ (1 файл.) |
| 52 | 12-01 01:59 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 3.913 | ok → v2/ (1 файл.) |
| 53 | 12-01 02:00 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 3.953 | ok → v3/ (1 файл.) |
| 54 | 12-01 02:00 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 3.993 | ok → v4/ (1 файл.) |
| 55 | 12-01 02:00 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 4.033 | ok → v5/ (1 файл.) |
| 56 | 12-01 02:00 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 4.073 | ok → v6/ (1 файл.) |
| 57 | 12-01 02:00 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): Kontext K1 | 1 | 0.040 | 4.113 | ok → v7/ (1 файл.) |
| 58 | 12-01 02:01 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): Kontext K1 | 1 | 0.040 | 4.153 | ok → v8/ (1 файл.) |
| 59 | 12-01 02:01 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): Kontext K1 | 1 | 0.040 | 4.193 | ok → v9/ (1 файл.) |
| 60 | 12-01 02:01 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): Kontext K1 | 1 | 0.040 | 4.233 | ok → v10/ (1 файл.) |
| 61 | 12-01 02:01 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): Kontext K1 | 1 | 0.040 | 4.273 | ok → v11/ (1 файл.) |
| 62 | 12-01 02:01 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 12 (yaw 0.0, pitch 90.0): Kontext K1 | 1 | 0.040 | 4.313 | ok → v12/ (1 файл.) |
| 63 | 12-01 02:02 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0): Kontext K1 | 1 | 0.040 | 4.353 | ok → v13/ (1 файл.) |
| 64 | 12-01 02:04 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 0 (yaw 0.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.393 | ok → v0/ (1 файл.) |
| 65 | 12-01 02:04 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 1 (yaw 45.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.433 | ok → v1/ (1 файл.) |
| 66 | 12-01 02:04 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.473 | ok → v2/ (1 файл.) |
| 67 | 12-01 02:04 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.513 | ok → v3/ (1 файл.) |
| 68 | 12-01 02:04 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.553 | ok → v4/ (1 файл.) |
| 69 | 12-01 02:05 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.593 | ok → v5/ (1 файл.) |
| 70 | 12-01 02:05 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 6 (yaw 270.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.633 | ok → v6/ (1 файл.) |
| 71 | 12-01 02:05 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 7 (yaw 315.0, pitch 0.0): Kontext K2 (по видам) | 1 | 0.040 | 4.673 | ok → v7/ (1 файл.) |
| 72 | 12-01 02:05 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): Kontext K2 (по видам) | 1 | 0.040 | 4.713 | ok → v8/ (1 файл.) |
| 73 | 12-01 02:05 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): Kontext K2 (по видам) | 1 | 0.040 | 4.753 | ok → v9/ (1 файл.) |
| 74 | 12-01 02:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): Kontext K2 (по видам) | 1 | 0.040 | 4.793 | ok → v10/ (1 файл.) |
| 75 | 12-01 02:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): Kontext K2 (по видам) | 1 | 0.040 | 4.833 | ok → v11/ (1 файл.) |
| 76 | 12-01 02:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 12 (yaw 0.0, pitch 90.0): Kontext K2 (по видам) | 1 | 0.040 | 4.873 | ok → v12/ (1 файл.) |
| 77 | 12-01 02:06 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0): Kontext K2 (по видам) | 1 | 0.040 | 4.913 | ok → v13/ (1 файл.) |
| 78 | 12-01 02:09 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): Kontext K3 (правка видов) | 1 | 0.040 | 4.953 | ok → v3/ (1 файл.) |
| 79 | 12-01 02:09 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): Kontext K3 (правка видов) | 1 | 0.040 | 4.993 | ok → v4/ (1 файл.) |
| 80 | 12-01 02:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): Kontext K3 (правка видов) | 1 | 0.040 | 5.033 | ok → v5/ (1 файл.) |
| 81 | 12-01 02:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 8 (yaw 0.0, pitch -55.0): Kontext K3 (правка видов) | 1 | 0.040 | 5.073 | ok → v8/ (1 файл.) |
| 82 | 12-01 02:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 9 (yaw 90.0, pitch -55.0): Kontext K3 (правка видов) | 1 | 0.040 | 5.113 | ok → v9/ (1 файл.) |
| 83 | 12-01 02:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 10 (yaw 180.0, pitch -55.0): Kontext K3 (правка видов) | 1 | 0.040 | 5.153 | ok → v10/ (1 файл.) |
| 84 | 12-01 02:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 11 (yaw 270.0, pitch -55.0): Kontext K3 (правка видов) | 1 | 0.040 | 5.193 | ok → v11/ (1 файл.) |
| 85 | 12-01 02:10 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 13 (yaw 0.0, pitch -90.0): Kontext K3 (правка видов) | 1 | 0.040 | 5.233 | ok → v13/ (1 файл.) |
| 86 | 12-01 02:13 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 3 (yaw 135.0, pitch 0.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.273 | ok → v3/ (1 файл.) |
| 87 | 12-01 02:13 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 4 (yaw 180.0, pitch 0.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.313 | ok → v4/ (1 файл.) |
| 88 | 12-01 02:13 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 5 (yaw 225.0, pitch 0.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.353 | ok → v5/ (1 файл.) |
| 89 | 12-01 02:13 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 14 (yaw 0.0, pitch 40.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.393 | ok → v14/ (1 файл.) |
| 90 | 12-01 02:13 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 15 (yaw 90.0, pitch 40.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.433 | ok → v15/ (1 файл.) |
| 91 | 12-01 02:14 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 16 (yaw 180.0, pitch 40.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.473 | ok → v16/ (1 файл.) |
| 92 | 12-01 02:14 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 17 (yaw 270.0, pitch 40.0): Kontext K4 (пейзаж/верх) | 1 | 0.040 | 5.513 | ok → v17/ (1 файл.) |
| 93 | 12-01 02:14 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 15 (yaw 90.0, pitch 40.0): Kontext K5 (верх, правка) | 1 | 0.040 | 5.553 | ok → v15/ (1 файл.) |
| 94 | 12-01 02:14 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 16 (yaw 180.0, pitch 40.0): Kontext K5 (верх, правка) | 1 | 0.040 | 5.593 | ok → v16/ (1 файл.) |
| 95 | 12-01 02:18 | `fal-ai/flux-pro/kontext` | VP-ALLEY-1 вид 2 (yaw 90.0, pitch 0.0): Kontext K6 (калитка) | 1 | 0.040 | 5.633 | ok → v2/ (1 файл.) |
| 96 | 12-01 02:20 | `fal-ai/flux/dev` | Персонаж veronica: концепт, реализм (1 вариант) | 1 | 0.020 | 5.653 | ok → veronica/ (1 файл.) |
| 97 | 12-01 02:20 | `fal-ai/flux/dev` | Персонаж felix: концепт, реализм (1 вариант) | 1 | 0.020 | 5.673 | ok → felix/ (1 файл.) |
| 98 | 12-01 02:20 | `fal-ai/flux/dev` | Персонаж marta: концепт, реализм (1 вариант) | 1 | 0.020 | 5.693 | ok → marta/ (1 файл.) |
| 99 | 12-01 02:20 | `fal-ai/flux/dev` | Персонаж car: концепт, реализм (1 вариант) | 1 | 0.020 | 5.713 | ok → car/ (1 файл.) |
| 100 | 12-01 02:20 | `fal-ai/flux-pro/kontext` | Персонаж veronica: вид сзади (Kontext) | 1 | 0.040 | 5.753 | ok → veronica_back/ (1 файл.) |
| 101 | 12-01 02:21 | `fal-ai/flux-pro/kontext` | Персонаж felix: вид сзади (Kontext) | 1 | 0.040 | 5.793 | ok → felix_back/ (1 файл.) |
| 102 | 12-01 02:21 | `fal-ai/flux-pro/kontext` | Персонаж marta: вид сзади (Kontext) | 1 | 0.040 | 5.833 | ok → marta_back/ (1 файл.) |
| 103 | 12-01 02:22 | `fal-ai/hyper3d/rodin` | Персонаж veronica: 3D (Rodin medium, спереди+сзади) | 1 | 0.400 | 6.233 | ok → veronica_3d/ (1 файл.) |
| 104 | 12-01 02:23 | `fal-ai/hyper3d/rodin` | Персонаж felix: 3D (Rodin medium, спереди+сзади) | 1 | 0.400 | 6.633 | ok → felix_3d/ (1 файл.) |
| 105 | 12-01 02:25 | `fal-ai/hyper3d/rodin` | Персонаж marta: 3D (Rodin medium, спереди+сзади) | 1 | 0.400 | 7.033 | ok → marta_3d/ (1 файл.) |
| 106 | 12-01 02:26 | `fal-ai/hyper3d/rodin` | Персонаж car: 3D (Rodin medium, спереди+сзади) | 1 | 0.400 | 7.433 | ok → car_3d/ (1 файл.) |
| 107 | 12-01 02:28 | `fal-ai/flux-pro/kontext` | Сравнение: Вероника и Феликс вписаны в роспись вида 1 (Kontext) | 1 | 0.040 | 7.473 | ok → paintin/ (1 файл.) |

Итого по журналу: **≈ 7,47 $** из 15 $ (107 запросов, отказов нет). Счёт fal сверить в кабинете.

## Что сравнивали на одном виде (VP-ALLEY-1, вид 0) и что выбрано

| Способ | Цена вида | Итог |
|---|---|---|
| FLUX dev + ControlNet Union (глубина + контуры), генерация с нуля (`flux-general`) | 0,079 $ | богаче деталями, но форма «плывёт» (фонтан → ваза, колеи → шланг), свет разный от вида к виду; взгляд вниз рисует фасады на земле |
| FLUX dev img2img по рендеру каркаса + ControlNet (сила 0,82–0,95) | 0,079 $ | форма держится, но остаётся «пластилиновым» каркасом; шары-деревья не уходят |
| **FLUX Kontext [pro] — «перерисуй этот рендер фотореалистично, ничего не двигай»** + **своё описание содержимого каждого вида** | **0,04 $** | **выбран**: реализм, золотой час, композиция и предметы на местах; дешевле вдвое. Без описания по видам дорисовывает лишнее (фонтан в каждом виде, дом в конце аллеи) |

Панорама = 18 видов (8 по кругу 90°, 4 вверх 40°, 4 вниз 55°, надир; зенит заменён градиентом неба), склейка `game/tools/pano_paint.py stitch` (вес к центру вида, общая яркость по перекрытиям). Готовая роспись лежит в `game/art_src/painted/pan_alley_n1_day.jpg` — `pano_bake.py` берёт её вместо рендера, повторная сборка каркаса её не затирает.

Люди и машина: FLUX dev концепт → Kontext вид сзади → Rodin (2 вида) → `model_clean.py`; в сцене каркаса, рендер спрайтом тем же светом (VP-ALLEY-1). Для сравнения: те же люди, вписанные в роспись Kontext, — свет идеален, но кадр пересобирается целиком (сдвиг всего вида), людей нельзя убрать по сюжету — для персонажей не годится.
