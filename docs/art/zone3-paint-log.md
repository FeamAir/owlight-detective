# Зона 3 — роспись четырёх комнат и их крупных планов — журнал запросов fal

Шаг 4 решения 55. Лимит **12 USD** (поручение директора). Канон: `docs/levels/slice-03-spec.md` v0.3 (4.4, 5.x, 13.2), расстановка заморожена по `docs/qa/zone3-blockout-r2.md`. Метод — как принятый дом зоны 2 (гостиная, раунд 8): каркасная панорама → виды → FLUX Kontext [pro] по каждому виду → выравнивание по каркасу → сшивка обратно в развёртку. Элементы загадок рисуются сразу в стиле кадра; всё, что меняется по уровню (номера, даты, таблички, бусины, шары с номерами), — слои движка, в роспись не впекается. Клиент запросов — `game/art_src/painted/z3/fal_z3.py` (сам ведёт этот журнал и отказывает сверх 12 USD). Цена Kontext pro ≈ 0.04 $ за кадр. В подсказках нет названий проекта, компании и имён героев.

## Запросы

| # | Время (UTC) | Модель | Что | Кол-во | ≈ $ | Итого ≈ $ | Результат |
|---|---|---|---|---|---|---|---|
| 1 | 12-11 03:54 | `fal-ai/flux-pro/kontext` | lib: вид h060 | 1 | 0.040 | 0.040 | ok → k_h060/ (1 файл.) |
| 2 | 12-11 03:54 | `fal-ai/flux-pro/kontext` | lib: вид h120 | 1 | 0.040 | 0.080 | ok → k_h120/ (1 файл.) |
| 3 | 12-11 03:54 | `fal-ai/flux-pro/kontext` | lib: вид h030 | 1 | 0.040 | 0.120 | ok → k_h030/ (1 файл.) |
| 4 | 12-11 03:54 | `fal-ai/flux-pro/kontext` | lib: вид h090 | 1 | 0.040 | 0.160 | ok → k_h090/ (1 файл.) |
| 5 | 12-11 03:54 | `fal-ai/flux-pro/kontext` | lib: вид h000 | 1 | 0.040 | 0.200 | ok → k_h000/ (1 файл.) |
| 6 | 12-11 03:56 | `fal-ai/flux-general/inpainting` | bil: одним кадром по каркасу, сила 0.78 | 1 | 0.157 | 0.357 | ok → E1/ (1 файл.) |
| 7 | 12-11 03:57 | `fal-ai/flux-general/inpainting` | lib: одним кадром по каркасу, сила 0.78 | 1 | 0.157 | 0.514 | ok → E1/ (1 файл.) |
| 8 | 12-11 03:57 | `fal-ai/flux-general/inpainting` | jul: одним кадром по каркасу, сила 0.78 | 1 | 0.157 | 0.671 | ok → E1/ (1 файл.) |
| 9 | 12-11 03:57 | `fal-ai/flux-general/inpainting` | gal: одним кадром по каркасу, сила 0.78 | 1 | 0.157 | 0.828 | ok → E1/ (1 файл.) |
| 10 | 12-11 03:58 | `fal-ai/flux-pro/kontext` | lib: вид h180 | 1 | 0.040 | 0.868 | ok → ek_h180/ (1 файл.) |
| 11 | 12-11 03:58 | `fal-ai/flux-pro/kontext` | lib: вид h090 | 1 | 0.040 | 0.908 | ok → ek_h090/ (1 файл.) |
| 12 | 12-11 04:00 | `fal-ai/flux-general/image-to-image` | lib: вид 4 по каркасу (глубина+контуры), сила 0.72 | 1 | 0.079 | 0.987 | ok → V1_v4/ (1 файл.) |
| 13 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | lib: вид 2 по каркасу (глубина+контуры), сила 0.72 | 1 | 0.079 | 1.066 | ok → V1_v2/ (1 файл.) |
| 14 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | bil: вид 4 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.145 | ok → V2_v4/ (1 файл.) |
| 15 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | jul: вид 2 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.224 | ok → V2_v2/ (1 файл.) |
| 16 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | jul: вид 0 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.303 | ok → V2_v0/ (1 файл.) |
| 17 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | jul: вид 4 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.382 | ok → V2_v4/ (1 файл.) |
| 18 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | jul: вид 1 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.461 | ok → V2_v1/ (1 файл.) |
| 19 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | bil: вид 0 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.540 | ok → V2_v0/ (1 файл.) |
| 20 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | jul: вид 3 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.619 | ok → V2_v3/ (1 файл.) |
| 21 | 12-11 04:01 | `fal-ai/flux-general/image-to-image` | bil: вид 1 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.698 | ok → V2_v1/ (1 файл.) |
| 22 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | bil: вид 2 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.777 | ok → V2_v2/ (1 файл.) |
| 23 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | bil: вид 3 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.856 | ok → V2_v3/ (1 файл.) |
| 24 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | lib: вид 0 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 1.935 | ok → V2_v0/ (1 файл.) |
| 25 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | lib: вид 2 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.014 | ok → V2_v2/ (1 файл.) |
| 26 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | gal: вид 4 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.093 | ok → V2_v4/ (1 файл.) |
| 27 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | gal: вид 0 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.172 | ok → V2_v0/ (1 файл.) |
| 28 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | lib: вид 1 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.251 | ok → V2_v1/ (1 файл.) |
| 29 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | bil: вид 5 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.330 | ok → V2_v5/ (1 файл.) |
| 30 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | jul: вид 8 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.409 | ok → V2_v8/ (1 файл.) |
| 31 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | bil: вид 6 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.488 | ok → V2_v6/ (1 файл.) |
| 32 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | jul: вид 9 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.567 | ok → V2_v9/ (1 файл.) |
| 33 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | bil: вид 7 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.646 | ok → V2_v7/ (1 файл.) |
| 34 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | lib: вид 5 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.725 | ok → V2_v5/ (1 файл.) |
| 35 | 12-11 04:02 | `fal-ai/flux-general/image-to-image` | lib: вид 6 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.804 | ok → V2_v6/ (1 файл.) |
| 36 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 5 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.883 | ok → V2_v5/ (1 файл.) |
| 37 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 3 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 2.962 | ok → V2_v3/ (1 файл.) |
| 38 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 6 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.041 | ok → V2_v6/ (1 файл.) |
| 39 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | lib: вид 4 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.120 | ok → V2_v4/ (1 файл.) |
| 40 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | lib: вид 9 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.199 | ok → V2_v9/ (1 файл.) |
| 41 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | lib: вид 7 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.278 | ok → V2_v7/ (1 файл.) |
| 42 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | lib: вид 8 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.357 | ok → V2_v8/ (1 файл.) |
| 43 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | lib: вид 3 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.436 | ok → V2_v3/ (1 файл.) |
| 44 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 7 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.515 | ok → V2_v7/ (1 файл.) |
| 45 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 2 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.594 | ok → V2_v2/ (1 файл.) |
| 46 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 1 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.673 | ok → V2_v1/ (1 файл.) |
| 47 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | gal: вид 8 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.752 | ok → V2_v8/ (1 файл.) |
| 48 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | jul: вид 6 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.831 | ok → V2_v6/ (1 файл.) |
| 49 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | jul: вид 7 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.910 | ok → V2_v7/ (1 файл.) |
| 50 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | jul: вид 5 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 3.989 | ok → V2_v5/ (1 файл.) |
| 51 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | bil: вид 9 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 4.068 | ok → V2_v9/ (1 файл.) |
| 52 | 12-11 04:03 | `fal-ai/flux-general/image-to-image` | bil: вид 8 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 4.147 | ok → V2_v8/ (1 файл.) |
| 53 | 12-11 04:04 | `fal-ai/flux-general/image-to-image` | gal: вид 9 по каркасу (глубина+контуры), сила 0.82 | 1 | 0.079 | 4.226 | ok → V2_v9/ (1 файл.) |
| 54 | 12-11 04:05 | `fal-ai/flux-general/image-to-image` | lib: вид 2 по каркасу (глубина+контуры), сила 0.9 | 1 | 0.079 | 4.305 | ok → V3_v2/ (1 файл.) |
| 55 | 12-11 04:05 | `fal-ai/flux-general/image-to-image` | bil: вид 2 по каркасу (глубина+контуры), сила 0.9 | 1 | 0.079 | 4.384 | ok → V3_v2/ (1 файл.) |
| 56 | 12-11 04:06 | `fal-ai/flux-pro/kontext` | lib: Kontext ретушь вида 4 | 1 | 0.040 | 4.424 | ok → xk_v4/ (1 файл.) |
| 57 | 12-11 04:06 | `fal-ai/flux-pro/kontext` | lib: Kontext ретушь вида 2 | 1 | 0.040 | 4.464 | ok → xk_v2/ (1 файл.) |
| 58 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 4 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 4.543 | ok → V4_v4/ (1 файл.) |
| 59 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | bil: вид 4 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 4.622 | ok → V4_v4/ (1 файл.) |
| 60 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | lib: вид 1 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 4.701 | ok → V4_v1/ (1 файл.) |
| 61 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | gal: вид 2 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 4.780 | ok → V4_v2/ (1 файл.) |
| 62 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | lib: вид 3 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 4.859 | ok → V4_v3/ (1 файл.) |
| 63 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 3 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 4.938 | ok → V4_v3/ (1 файл.) |
| 64 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 1 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.017 | ok → V4_v1/ (1 файл.) |
| 65 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 0 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.096 | ok → V4_v0/ (1 файл.) |
| 66 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | bil: вид 2 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.175 | ok → V4_v2/ (1 файл.) |
| 67 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | bil: вид 3 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.254 | ok → V4_v3/ (1 файл.) |
| 68 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 5 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.333 | ok → V4_v5/ (1 файл.) |
| 69 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | bil: вид 5 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.412 | ok → V4_v5/ (1 файл.) |
| 70 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | lib: вид 5 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.491 | ok → V4_v5/ (1 файл.) |
| 71 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | gal: вид 5 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.570 | ok → V4_v5/ (1 файл.) |
| 72 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | gal: вид 4 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.649 | ok → V4_v4/ (1 файл.) |
| 73 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | gal: вид 0 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.728 | ok → V4_v0/ (1 файл.) |
| 74 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 6 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.807 | ok → V4_v6/ (1 файл.) |
| 75 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | lib: вид 6 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.886 | ok → V4_v6/ (1 файл.) |
| 76 | 12-11 04:11 | `fal-ai/flux-general/image-to-image` | jul: вид 7 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 5.965 | ok → V4_v7/ (1 файл.) |
| 77 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | lib: вид 0 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.044 | ok → V4_v0/ (1 файл.) |
| 78 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | jul: вид 9 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.123 | ok → V4_v9/ (1 файл.) |
| 79 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | bil: вид 6 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.202 | ok → V4_v6/ (1 файл.) |
| 80 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | bil: вид 7 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.281 | ok → V4_v7/ (1 файл.) |
| 81 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | jul: вид 2 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.360 | ok → V4_v2/ (1 файл.) |
| 82 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | bil: вид 9 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.439 | ok → V4_v9/ (1 файл.) |
| 83 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | lib: вид 7 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.518 | ok → V4_v7/ (1 файл.) |
| 84 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | bil: вид 0 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.597 | ok → V4_v0/ (1 файл.) |
| 85 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | gal: вид 6 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.676 | ok → V4_v6/ (1 файл.) |
| 86 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | gal: вид 7 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.755 | ok → V4_v7/ (1 файл.) |
| 87 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | gal: вид 9 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.834 | ok → V4_v9/ (1 файл.) |
| 88 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | lib: вид 9 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.913 | ok → V4_v9/ (1 файл.) |
| 89 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | gal: вид 1 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 6.992 | ok → V4_v1/ (1 файл.) |
| 90 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | gal: вид 3 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 7.071 | ok → V4_v3/ (1 файл.) |
| 91 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | lib: вид 2 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 7.150 | ok → V4_v2/ (1 файл.) |
| 92 | 12-11 04:12 | `fal-ai/flux-general/image-to-image` | bil: вид 1 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 7.229 | ok → V4_v1/ (1 файл.) |
| 93 | 12-11 04:13 | `fal-ai/flux-general/image-to-image` | lib: вид 4 по каркасу (глубина+контуры), сила 0.8 | 1 | 0.079 | 7.308 | ok → V4_v4/ (1 файл.) |
| 94 | 12-11 04:15 | `fal-ai/flux-pro/v1/depth` | gal: вид 6, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.358 | ok → D1_v6/ (1 файл.) |
| 95 | 12-11 04:15 | `fal-ai/flux-pro/v1/depth` | lib: вид 2, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.408 | ok → D1_v2/ (1 файл.) |
| 96 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 5, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.458 | ошибка: HTTP Error 422: Unprocessable Entity |
| 97 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 4, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.508 | ok → D2_v4/ (1 файл.) |
| 98 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 7, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.558 | ошибка: HTTP Error 422: Unprocessable Entity |
| 99 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | jul: вид 1, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.608 | ok → D2_v1/ (1 файл.) |
| 100 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | jul: вид 0, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.658 | ok → D2_v0/ (1 файл.) |
| 101 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 3, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.708 | ok → D2_v3/ (1 файл.) |
| 102 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | jul: вид 2, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.758 | ok → D2_v2/ (1 файл.) |
| 103 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 1, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.808 | ok → D2_v1/ (1 файл.) |
| 104 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | jul: вид 4, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.858 | ok → D2_v4/ (1 файл.) |
| 105 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 6, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.908 | ok → D2_v6/ (1 файл.) |
| 106 | 12-11 04:16 | `fal-ai/flux-pro/v1/depth` | jul: вид 3, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 7.958 | ok → D2_v3/ (1 файл.) |
| 107 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | lib: вид 0, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.008 | ok → D2_v0/ (1 файл.) |
| 108 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | lib: вид 9, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.058 | ok → D2_v9/ (1 файл.) |
| 109 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | jul: вид 5, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.108 | ok → D2_v5/ (1 файл.) |
| 110 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | jul: вид 6, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.158 | ok → D2_v6/ (1 файл.) |
| 111 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | jul: вид 9, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.208 | ok → D2_v9/ (1 файл.) |
| 112 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | gal: вид 3, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.258 | ok → D2_v3/ (1 файл.) |
| 113 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | jul: вид 7, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.308 | ok → D2_v7/ (1 файл.) |
| 114 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | gal: вид 4, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.358 | ok → D2_v4/ (1 файл.) |
| 115 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | gal: вид 1, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.408 | ok → D2_v1/ (1 файл.) |
| 116 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | gal: вид 2, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.458 | ok → D2_v2/ (1 файл.) |
| 117 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | gal: вид 0, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.508 | ok → D2_v0/ (1 файл.) |
| 118 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | gal: вид 5, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.558 | ok → D2_v5/ (1 файл.) |
| 119 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | bil: вид 1, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.608 | ok → D2_v1/ (1 файл.) |
| 120 | 12-11 04:17 | `fal-ai/flux-pro/v1/depth` | bil: вид 0, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.658 | ok → D2_v0/ (1 файл.) |
| 121 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 2, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.708 | ok → D2_v2/ (1 файл.) |
| 122 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 3, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.758 | ok → D2_v3/ (1 файл.) |
| 123 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 4, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.808 | ok → D2_v4/ (1 файл.) |
| 124 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | gal: вид 7, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.858 | ok → D2_v7/ (1 файл.) |
| 125 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | gal: вид 9, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.908 | ok → D2_v9/ (1 файл.) |
| 126 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 5, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 8.958 | ok → D2_v5/ (1 файл.) |
| 127 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 6, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 9.008 | ok → D2_v6/ (1 файл.) |
| 128 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 7, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 9.058 | ok → D2_v7/ (1 файл.) |
| 129 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | bil: вид 9, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 9.108 | ok → D2_v9/ (1 файл.) |
| 130 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | lib: вид 5, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 9.158 | ошибка: HTTP Error 422: Unprocessable Entity |
| 131 | 12-11 04:18 | `fal-ai/flux-pro/v1/depth` | lib: вид 7, FLUX Depth pro по глубине каркаса | 1 | 0.050 | 9.208 | ошибка: HTTP Error 422: Unprocessable Entity |
| 132 | 12-11 04:20 | `fal-ai/flux-pro/kontext/multi` | заплатка libdoor_ajar HALL-1 | 1 | 0.040 | 9.248 | ok → door/ (1 файл.) |
| 133 | 12-11 04:20 | `fal-ai/flux-pro/kontext/multi` | заплатка safe_open STUDY-1 | 1 | 0.040 | 9.288 | ok → safe1/ (1 файл.) |
| 134 | 12-11 04:21 | `fal-ai/flux-pro/kontext/multi` | заплатка safe_open STUDY-2 | 1 | 0.040 | 9.328 | ok → safe2/ (1 файл.) |
| 135 | 12-11 04:21 | `fal-ai/flux-pro/kontext` | заплатка libdoor_ajar HALL-1 (одна картинка) | 1 | 0.040 | 9.368 | ok → doorb/ (1 файл.) |
| 136 | 12-11 04:21 | `fal-ai/flux-pro/kontext` | заплатка safe_open STUDY-1 (одна картинка) | 1 | 0.040 | 9.408 | ok → safe1b/ (1 файл.) |
| 137 | 12-11 04:21 | `fal-ai/flux-pro/kontext` | заплатка safe_open STUDY-2 (одна картинка) | 1 | 0.040 | 9.448 | ok → safe2b/ (1 файл.) |
| 138 | 12-11 04:21 | `fal-ai/flux-pro/kontext` | заплатка libdoor_ajar HALL-1 (уже щель) | 1 | 0.040 | 9.488 | ok → doorc/ (1 файл.) |
| 139 | 12-11 04:21 | `fal-ai/flux-pro/kontext` | заплатка safe_open STUDY-2: крышка шкатулки | 1 | 0.040 | 9.528 | ok → safe2c/ (1 файл.) |
| 140 | 12-11 04:21 | `fal-ai/flux-pro/kontext` | заплатка safe_open STUDY-1: крышка шкатулки | 1 | 0.040 | 9.568 | ok → safe1c/ (1 файл.) |
| 141 | 12-11 10:16 | `fal-ai/flux-pro/v1/depth` | lib: вид 2, поверхности (Depth pro) | 1 | 0.050 | 9.618 | ok → S_v2/ (1 файл.) |
| 142 | 12-11 10:18 | `fal-ai/flux-general/image-to-image` | lib: вид 2 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 9.697 | ok → H1_v2/ (1 файл.) |
| 143 | 12-11 10:18 | `fal-ai/flux-pro/v1/depth` | lib: вид 5, поверхности (Depth pro) | 1 | 0.050 | 9.747 | ошибка: HTTP Error 422: Unprocessable Entity |
| 144 | 12-11 10:19 | `fal-ai/flux-pro/v1/depth` | lib: вид 0, поверхности (Depth pro) | 1 | 0.050 | 9.797 | ok → S_v0/ (1 файл.) |
| 145 | 12-11 10:19 | `fal-ai/flux-pro/v1/depth` | lib: вид 7, поверхности (Depth pro) | 1 | 0.050 | 9.847 | ошибка: HTTP Error 422: Unprocessable Entity |
| 146 | 12-11 10:19 | `fal-ai/flux-pro/v1/depth` | lib: вид 4, поверхности (Depth pro) | 1 | 0.050 | 9.897 | ok → S_v4/ (1 файл.) |
| 147 | 12-11 10:19 | `fal-ai/flux-pro/v1/depth` | lib: вид 3, поверхности (Depth pro) | 1 | 0.050 | 9.947 | ok → S_v3/ (1 файл.) |
| 148 | 12-11 10:20 | `fal-ai/flux-pro/v1/depth` | lib: вид 1, поверхности (Depth pro) | 1 | 0.050 | 9.997 | ok → S_v1/ (1 файл.) |
| 149 | 12-11 10:20 | `fal-ai/flux-pro/v1/depth` | lib: вид 6, поверхности (Depth pro) | 1 | 0.050 | 10.047 | ok → S_v6/ (1 файл.) |
| 150 | 12-11 10:20 | `fal-ai/flux-pro/v1/depth` | lib: вид 9, поверхности (Depth pro) | 1 | 0.050 | 10.097 | ok → S_v9/ (1 файл.) |
| 151 | 12-11 10:20 | `fal-ai/flux-pro/v1/depth` | lib: проба вида 5 (поиск причины ошибки 422), вручную | 1 | 0.050 | 10.147 | ok (проба, не используется) |
| 152 | 12-11 10:20 | `fal-ai/flux-pro/v1/depth` | lib: вид 5, поверхности (Depth pro) | 1 | 0.050 | 10.197 | ошибка: HTTP Error 422: Unprocessable Entity |
| 153 | 12-11 10:20 | `fal-ai/flux-pro/v1/depth` | lib: вид 7, поверхности (Depth pro) | 1 | 0.050 | 10.247 | ошибка: HTTP Error 422: Unprocessable Entity |
| 154 | 12-11 10:21 | `fal-ai/flux-general/image-to-image` | lib: вид 2 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.326 | ok → H1_v2/ (1 файл.) |
| 155 | 12-11 10:21 | `fal-ai/flux-general/image-to-image` | lib: вид 0 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.405 | ok → H1_v0/ (1 файл.) |
| 156 | 12-11 10:21 | `fal-ai/flux-general/image-to-image` | lib: вид 1 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.484 | ok → H1_v1/ (1 файл.) |
| 157 | 12-11 10:21 | `fal-ai/flux-general/image-to-image` | lib: вид 3 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.563 | ok → H1_v3/ (1 файл.) |
| 158 | 12-11 10:21 | `fal-ai/flux-general/image-to-image` | lib: вид 4 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.642 | ok → H1_v4/ (1 файл.) |
| 159 | 12-11 10:22 | `fal-ai/flux-general/image-to-image` | lib: вид 5 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.721 | ok → H1_v5/ (1 файл.) |
| 160 | 12-11 10:22 | `fal-ai/flux-general/image-to-image` | lib: вид 7 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.800 | ok → H1_v7/ (1 файл.) |
| 161 | 12-11 10:22 | `fal-ai/flux-general/image-to-image` | lib: вид 9 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.879 | ok → H1_v9/ (1 файл.) |
| 162 | 12-11 10:22 | `fal-ai/flux-general/image-to-image` | lib: вид 6 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 10.958 | ok → H1_v6/ (1 файл.) |
| 163 | 12-11 10:24 | `fal-ai/flux-pro/v1/depth` | lib: вид 8, поверхности (Depth pro) | 1 | 0.050 | 11.008 | ok → S_v8/ (1 файл.) |
| 164 | 12-11 10:26 | `fal-ai/flux-general/inpainting` | lib: потолок над/под точкой (дорисовка шапки) | 1 | 0.079 | 11.087 | ok → P_up/ (1 файл.) |
| 165 | 12-11 10:27 | `fal-ai/flux-general/inpainting` | lib: пол над/под точкой (дорисовка шапки) | 1 | 0.079 | 11.166 | ok → P_down/ (1 файл.) |
| 166 | 12-11 10:28 | `fal-ai/flux-general/inpainting` | lib: потолок над/под точкой (дорисовка шапки) | 1 | 0.079 | 11.245 | ok → P_up/ (1 файл.) |
| 167 | 12-11 10:29 | `fal-ai/flux-general/inpainting` | lib: пол над/под точкой (дорисовка шапки) | 1 | 0.079 | 11.324 | ok → P_down/ (1 файл.) |
| 168 | 12-11 10:29 | `fal-ai/flux-general/image-to-image` | lib: потолок — шапка (img2img 0.45) | 1 | 0.079 | 11.403 | ok → Q_up/ (1 файл.) |
| 169 | 12-11 10:30 | `fal-ai/flux-general/image-to-image` | lib: пол — шапка (img2img 0.45) | 1 | 0.079 | 11.482 | ok → Q_down/ (1 файл.) |
| 170 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 2, поверхности (Depth pro) | 1 | 0.050 | 11.532 | ok → S_v2/ (1 файл.) |
| 171 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 4, поверхности (Depth pro) | 1 | 0.050 | 11.582 | ok → S_v4/ (1 файл.) |
| 172 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 0, поверхности (Depth pro) | 1 | 0.050 | 11.632 | ok → S_v0/ (1 файл.) |
| 173 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 1, поверхности (Depth pro) | 1 | 0.050 | 11.682 | ok → S_v1/ (1 файл.) |
| 174 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 3, поверхности (Depth pro) | 1 | 0.050 | 11.732 | ok → S_v3/ (1 файл.) |
| 175 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 5, поверхности (Depth pro) | 1 | 0.050 | 11.782 | ok → S_v5/ (1 файл.) |
| 176 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 6, поверхности (Depth pro) | 1 | 0.050 | 11.832 | ok → S_v6/ (1 файл.) |
| 177 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | gal: вид 7, поверхности (Depth pro) | 1 | 0.050 | 11.882 | ok → S_v7/ (1 файл.) |
| 178 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | jul: вид 1, поверхности (Depth pro) | 1 | 0.050 | 11.932 | ok → S_v1/ (1 файл.) |
| 179 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | jul: вид 4, поверхности (Depth pro) | 1 | 0.050 | 11.982 | ok → S_v4/ (1 файл.) |
| 180 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | jul: вид 2, поверхности (Depth pro) | 1 | 0.050 | 12.032 | ok → S_v2/ (1 файл.) |
| 181 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | jul: вид 0, поверхности (Depth pro) | 1 | 0.050 | 12.082 | ok → S_v0/ (1 файл.) |
| 182 | 12-11 10:38 | `fal-ai/flux-pro/v1/depth` | jul: вид 3, поверхности (Depth pro) | 1 | 0.050 | 12.132 | ok → S_v3/ (1 файл.) |
| 183 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | jul: вид 5, поверхности (Depth pro) | 1 | 0.050 | 12.182 | ok → S_v5/ (1 файл.) |
| 184 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | jul: вид 6, поверхности (Depth pro) | 1 | 0.050 | 12.232 | ok → S_v6/ (1 файл.) |
| 185 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | jul: вид 7, поверхности (Depth pro) | 1 | 0.050 | 12.282 | ok → S_v7/ (1 файл.) |
| 186 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 2, поверхности (Depth pro) | 1 | 0.050 | 12.332 | ok → S_v2/ (1 файл.) |
| 187 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 1, поверхности (Depth pro) | 1 | 0.050 | 12.382 | ok → S_v1/ (1 файл.) |
| 188 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 0, поверхности (Depth pro) | 1 | 0.050 | 12.432 | ok → S_v0/ (1 файл.) |
| 189 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 3, поверхности (Depth pro) | 1 | 0.050 | 12.482 | ok → S_v3/ (1 файл.) |
| 190 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 4, поверхности (Depth pro) | 1 | 0.050 | 12.532 | ok → S_v4/ (1 файл.) |
| 191 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 5, поверхности (Depth pro) | 1 | 0.050 | 12.582 | ok → S_v5/ (1 файл.) |
| 192 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 6, поверхности (Depth pro) | 1 | 0.050 | 12.632 | ok → S_v6/ (1 файл.) |
| 193 | 12-11 10:39 | `fal-ai/flux-pro/v1/depth` | bil: вид 7, поверхности (Depth pro) | 1 | 0.050 | 12.682 | ok → S_v7/ (1 файл.) |
| 194 | 12-11 10:44 | `fal-ai/flux-general/image-to-image` | gal: вид 0 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 12.761 | ok → H1_v0/ (1 файл.) |
| 195 | 12-11 10:45 | `fal-ai/flux-general/image-to-image` | gal: потолок — шапка (img2img 0.45) | 1 | 0.079 | 12.840 | ok → Q_up/ (1 файл.) |
| 196 | 12-11 10:46 | `fal-ai/flux-general/image-to-image` | gal: пол — шапка (img2img 0.45) | 1 | 0.079 | 12.919 | ok → Q_down/ (1 файл.) |
| 197 | 12-11 10:50 | `fal-ai/flux-general/image-to-image` | gal: потолок — шапка (img2img 0.45) | 1 | 0.079 | 12.998 | ok → Q_up/ (1 файл.) |
| 198 | 12-11 10:51 | `fal-ai/flux-general/image-to-image` | gal: пол — шапка (img2img 0.45) | 1 | 0.079 | 13.077 | ok → Q_down/ (1 файл.) |
| 199 | 12-11 10:51 | `fal-ai/flux-general/image-to-image` | gal: потолок — шапка (img2img 0.45) | 1 | 0.079 | 13.156 | ok → Q_up/ (1 файл.) |
| 200 | 12-11 10:52 | `fal-ai/flux-general/image-to-image` | gal: пол — шапка (img2img 0.45) | 1 | 0.079 | 13.235 | ok → Q_down/ (1 файл.) |
| 201 | 12-11 10:56 | `fal-ai/flux-general/image-to-image` | gal: потолок — шапка (img2img 0.45) | 1 | 0.079 | 13.314 | ok → Q_up/ (1 файл.) |
| 202 | 12-11 10:57 | `fal-ai/flux-general/inpainting` | gal: потолок — шапка (дорисовка по кольцу) | 1 | 0.079 | 13.393 | ok → I_up/ (1 файл.) |
| 203 | 12-11 10:57 | `fal-ai/flux-general/inpainting` | gal: потолок — шапка (дорисовка по кольцу) | 1 | 0.079 | 13.472 | ok → I_upb/ (1 файл.) |
| 204 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P5 (картина) | 1 | 0.025 | 13.497 | ok → P5/ (1 файл.) |
| 205 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P3 (картина) | 1 | 0.025 | 13.522 | ok → P3/ (1 файл.) |
| 206 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P1 (картина) | 1 | 0.025 | 13.547 | ok → P1/ (1 файл.) |
| 207 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P4 (картина) | 1 | 0.025 | 13.572 | ok → P4/ (1 файл.) |
| 208 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P2 (картина) | 1 | 0.025 | 13.597 | ok → P2/ (1 файл.) |
| 209 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P6 (картина) | 1 | 0.025 | 13.622 | ok → P6/ (1 файл.) |
| 210 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P7 (картина) | 1 | 0.025 | 13.647 | ok → P7/ (1 файл.) |
| 211 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет TARN (картина) | 1 | 0.025 | 13.672 | ok → TARN/ (1 файл.) |
| 212 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P8 (картина) | 1 | 0.025 | 13.697 | ok → P8/ (1 файл.) |
| 213 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P6 (картина) | 1 | 0.025 | 13.722 | ok → P6/ (1 файл.) |
| 214 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P2 (картина) | 1 | 0.025 | 13.747 | ok → P2/ (1 файл.) |
| 215 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P1 (картина) | 1 | 0.025 | 13.772 | ok → P1/ (1 файл.) |
| 216 | 12-11 10:59 | `fal-ai/flux/dev` | gal: портрет P5 (картина) | 1 | 0.025 | 13.797 | ok → P5/ (1 файл.) |
| 217 | 12-11 11:00 | `fal-ai/flux-pro/kontext` | gal: портрет P5 — бакенбарды (Kontext) | 1 | 0.040 | 13.837 | ok → P5k/ (1 файл.) |
| 218 | 12-11 11:00 | `fal-ai/flux-pro/kontext` | gal: портрет P5 — бакенбарды (Kontext 2) | 1 | 0.040 | 13.877 | ok → P5m/ (1 файл.) |
| 219 | 12-11 11:17 | `fal-ai/flux-general/image-to-image` | jul: вид 3 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 13.956 | ok → H1_v3/ (1 файл.) |
| 220 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 4 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.035 | ok → H1_v4/ (1 файл.) |
| 221 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 5 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.114 | ok → H1_v5/ (1 файл.) |
| 222 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 6 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.193 | ok → H1_v6/ (1 файл.) |
| 223 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 2 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.272 | ok → H1_v2/ (1 файл.) |
| 224 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 1 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.351 | ok → H1_v1/ (1 файл.) |
| 225 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 7 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.430 | ok → H1_v7/ (1 файл.) |
| 226 | 12-11 11:18 | `fal-ai/flux-general/image-to-image` | jul: вид 0 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.509 | ok → H1_v0/ (1 файл.) |
| 227 | 12-11 11:20 | `fal-ai/flux-pro/kontext` | jul: bed (Kontext по виду панорамы) | 1 | 0.040 | 14.549 | ok → K_bed/ (1 файл.) |
| 228 | 12-11 11:21 | `fal-ai/flux-pro/kontext` | jul: stand (Kontext по виду панорамы) | 1 | 0.040 | 14.589 | ok → K_stand/ (1 файл.) |
| 229 | 12-11 11:22 | `fal-ai/flux-pro/kontext` | jul: chair (Kontext по виду панорамы) | 1 | 0.040 | 14.629 | ok → K_chair/ (1 файл.) |
| 230 | 12-11 11:22 | `fal-ai/flux-pro/kontext` | jul: door (Kontext по виду панорамы) | 1 | 0.040 | 14.669 | ok → K_door/ (1 файл.) |
| 231 | 12-11 11:24 | `fal-ai/flux-pro/kontext` | jul: desk (Kontext по виду панорамы) | 1 | 0.040 | 14.709 | ok → K_desk/ (1 файл.) |
| 232 | 12-11 11:25 | `fal-ai/flux-general/image-to-image` | jul: пол — шапка (img2img 0.45) | 1 | 0.079 | 14.788 | ok → Q_down/ (1 файл.) |
| 233 | 12-11 11:33 | `fal-ai/flux-pro/kontext` | jul: bed (Kontext по виду панорамы) | 1 | 0.040 | 14.828 | ok → K_bed/ (1 файл.) |
| 234 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 2 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.907 | ok → H1_v2/ (1 файл.) |
| 235 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 0 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 14.986 | ok → H1_v0/ (1 файл.) |
| 236 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 5 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 15.065 | ok → H1_v5/ (1 файл.) |
| 237 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 3 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 15.144 | ok → H1_v3/ (1 файл.) |
| 238 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 6 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 15.223 | ok → H1_v6/ (1 файл.) |
| 239 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 7 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 15.302 | ok → H1_v7/ (1 файл.) |
| 240 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 4 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 15.381 | ok → H1_v4/ (1 файл.) |
| 241 | 12-11 11:36 | `fal-ai/flux-general/image-to-image` | bil: вид 1 по каркасу (глубина+контуры), сила 0.5 | 1 | 0.079 | 15.460 | ok → H1_v1/ (1 файл.) |
| 242 | 12-11 11:38 | `fal-ai/flux-general/image-to-image` | bil: пол — шапка (img2img 0.45) | 1 | 0.079 | 15.539 | ok → Q_down/ (1 файл.) |
| 243 | 12-11 11:40 | `fal-ai/flux-pro/kontext` | bil: swall (Kontext по виду панорамы) | 1 | 0.040 | 15.579 | ok → K_swall/ (1 файл.) |
| 244 | 12-11 11:40 | `fal-ai/flux-pro/kontext` | bil: shutters (Kontext по виду панорамы) | 1 | 0.040 | 15.619 | ok → K_shutters/ (1 файл.) |
| 245 | 12-11 11:42 | `fal-ai/flux-pro/kontext` | bil: board (Kontext по виду панорамы) | 1 | 0.040 | 15.659 | ok → K_board/ (1 файл.) |
| 246 | 12-11 11:43 | `fal-ai/flux-pro/kontext` | bil: c130 (Kontext по виду панорамы) | 1 | 0.040 | 15.699 | ok → K_c130/ (1 файл.) |
| 247 | 12-11 11:44 | `fal-ai/flux-pro/kontext` | bil: cm130 (Kontext по виду панорамы) | 1 | 0.040 | 15.739 | ok → K_cm130/ (1 файл.) |
| 248 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_case12: крупный план (Kontext по каркасу) | 1 | 0.040 | 15.779 | ok → cu_lib_case12/ (1 файл.) |
| 249 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_cab11_open: крупный план (Kontext по каркасу) | 1 | 0.040 | 15.819 | ok → cu_lib_cab11_open/ (1 файл.) |
| 250 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_cab11: крупный план (Kontext по каркасу) | 1 | 0.040 | 15.859 | ok → cu_lib_cab11/ (1 файл.) |
| 251 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_cases_n: крупный план (Kontext по каркасу) | 1 | 0.040 | 15.899 | ok → cu_lib_cases_n/ (1 файл.) |
| 252 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_cases_e: крупный план (Kontext по каркасу) | 1 | 0.040 | 15.939 | ok → cu_lib_cases_e/ (1 файл.) |
| 253 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_lectern: крупный план (Kontext по каркасу) | 1 | 0.040 | 15.979 | ok → cu_lib_lectern/ (1 файл.) |
| 254 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_cases_s: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.019 | ok → cu_lib_cases_s/ (1 файл.) |
| 255 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_lib_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.059 | ok → cu_lib_desk/ (1 файл.) |
| 256 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_box: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.099 | ok → cu_gal_box/ (1 файл.) |
| 257 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_cuckoo: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.139 | ok → cu_gal_cuckoo/ (1 файл.) |
| 258 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_docdoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.179 | ok → cu_gal_docdoor/ (1 файл.) |
| 259 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_hatch: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.219 | ok → cu_gal_hatch/ (1 файл.) |
| 260 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_idadoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.259 | ok → cu_gal_idadoor/ (1 файл.) |
| 261 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_nursdoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.299 | ok → cu_gal_nursdoor/ (1 файл.) |
| 262 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_tarn: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.339 | ok → cu_gal_tarn/ (1 файл.) |
| 263 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_jul_case: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.379 | ok → cu_jul_case/ (1 файл.) |
| 264 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_gal_wall: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.419 | ok → cu_gal_wall/ (1 файл.) |
| 265 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_jul_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.459 | ok → cu_jul_desk/ (1 файл.) |
| 266 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_jul_metal: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.499 | ok → cu_jul_metal/ (1 файл.) |
| 267 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_jul_stand: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.539 | ok → cu_jul_stand/ (1 файл.) |
| 268 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_bil_board: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.579 | ok → cu_bil_board/ (1 файл.) |
| 269 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_bil_rack: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.619 | ok → cu_bil_rack/ (1 файл.) |
| 270 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_study_safe_open: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.659 | ok → cu_study_safe_open/ (1 файл.) |
| 271 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_bil_table_s: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.699 | ok → cu_bil_table_s/ (1 файл.) |
| 272 | 12-11 11:49 | `fal-ai/flux-pro/kontext` | cu_bil_table: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.739 | ok → cu_bil_table/ (1 файл.) |
| 273 | 12-11 11:50 | `fal-ai/flux-pro/kontext` | cu_lib_case12: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.779 | ok → cu_lib_case12/ (1 файл.) |
| 274 | 12-11 11:50 | `fal-ai/flux-pro/kontext` | cu_lib_cab11_open: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.819 | ok → cu_lib_cab11_open/ (1 файл.) |
| 275 | 12-11 11:50 | `fal-ai/flux-pro/kontext` | cu_lib_cases_e: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.859 | ok → cu_lib_cases_e/ (1 файл.) |
| 276 | 12-11 11:50 | `fal-ai/flux-pro/kontext` | cu_lib_cab11: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.899 | ok → cu_lib_cab11/ (1 файл.) |
| 277 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_lib_cases_n: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.939 | ok → cu_lib_cases_n/ (1 файл.) |
| 278 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_lib_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 16.979 | ok → cu_lib_desk/ (1 файл.) |
| 279 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_lib_lectern: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.019 | ok → cu_lib_lectern/ (1 файл.) |
| 280 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_box: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.059 | ok → cu_gal_box/ (1 файл.) |
| 281 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_lib_cases_s: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.099 | ok → cu_lib_cases_s/ (1 файл.) |
| 282 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_cuckoo: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.139 | ok → cu_gal_cuckoo/ (1 файл.) |
| 283 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_hatch: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.179 | ok → cu_gal_hatch/ (1 файл.) |
| 284 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_docdoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.219 | ok → cu_gal_docdoor/ (1 файл.) |
| 285 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_idadoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.259 | ok → cu_gal_idadoor/ (1 файл.) |
| 286 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_nursdoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.299 | ok → cu_gal_nursdoor/ (1 файл.) |
| 287 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_tarn: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.339 | ok → cu_gal_tarn/ (1 файл.) |
| 288 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_gal_wall: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.379 | ok → cu_gal_wall/ (1 файл.) |
| 289 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_jul_case: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.419 | ok → cu_jul_case/ (1 файл.) |
| 290 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_jul_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.459 | ok → cu_jul_desk/ (1 файл.) |
| 291 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_jul_metal: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.499 | ok → cu_jul_metal/ (1 файл.) |
| 292 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_jul_stand: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.539 | ok → cu_jul_stand/ (1 файл.) |
| 293 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_bil_board: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.579 | ok → cu_bil_board/ (1 файл.) |
| 294 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_bil_rack: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.619 | ok → cu_bil_rack/ (1 файл.) |
| 295 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_bil_table_s: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.659 | ok → cu_bil_table_s/ (1 файл.) |
| 296 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_bil_table: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.699 | ok → cu_bil_table/ (1 файл.) |
| 297 | 12-11 11:51 | `fal-ai/flux-pro/kontext` | cu_study_safe_open: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.739 | ok → cu_study_safe_open/ (1 файл.) |
| 298 | 12-11 11:54 | `fal-ai/flux-pro/kontext` | cu_bil_rack: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.779 | ok → cu_bil_rack/ (1 файл.) |
| 299 | 12-11 11:54 | `fal-ai/flux-pro/kontext` | cu_bil_table: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.819 | ok → cu_bil_table/ (1 файл.) |
| 300 | 12-11 11:54 | `fal-ai/flux-pro/kontext` | cu_jul_case: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.859 | ok → cu_jul_case/ (1 файл.) |
| 301 | 12-11 11:55 | `fal-ai/flux-pro/kontext` | cu_jul_case: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.899 | ok → cu_jul_case/ (1 файл.) |
| 302 | 12-11 11:56 | `fal-ai/flux-pro/kontext` | cu_bil_rack: крупный план (Kontext по сборке) | 1 | 0.040 | 17.939 | ok → K_rack/ (1 файл.) |
| 303 | 12-11 11:59 | `fal-ai/flux-pro/kontext` | cu_gal_hatch: крупный план (Kontext по каркасу) | 1 | 0.040 | 17.979 | ok → cu_gal_hatch/ (1 файл.) |
| 304 | 12-11 11:59 | `fal-ai/flux-pro/kontext` | cu_gal_wall: крупный план (Kontext по каркасу) | 1 | 0.040 | 18.019 | ok → cu_gal_wall/ (1 файл.) |
| 305 | 12-11 11:59 | `fal-ai/flux-pro/kontext` | cu_gal_docdoor: крупный план (Kontext по каркасу) | 1 | 0.040 | 18.059 | ok → cu_gal_docdoor/ (1 файл.) |
| 306 | 12-11 12:04 | `fal-ai/flux-pro/kontext` | cu_gal_hatch: крупный план (Kontext по сборке) | 1 | 0.040 | 18.099 | ok → K_hatch/ (1 файл.) |
| 307 | 12-11 12:08 | `fal-ai/flux-pro/kontext` | lib: desklamp (Kontext по виду панорамы) | 1 | 0.040 | 18.139 | ok → K_desklamp/ (1 файл.) |
| 308 | 12-11 12:13 | `fal-ai/flux-pro/kontext` | safe_open STUDY-2: открытый сейф по росписи (Kontext) | 1 | 0.040 | 18.179 | ok → K1/ (1 файл.) |
| 309 | 12-11 12:52 | `fal-ai/flux/dev` | lib p3: текстура damask | 1 | 0.025 | 18.204 | ok → tx_damask/ (1 файл.) |
| 310 | 12-11 12:52 | `fal-ai/flux/dev` | lib p3: текстура boards | 1 | 0.025 | 18.229 | ok → tx_boards/ (1 файл.) |
| 311 | 12-11 12:52 | `fal-ai/flux/dev` | lib p3: текстура parquet | 1 | 0.025 | 18.254 | ok → tx_parquet/ (1 файл.) |
| 312 | 12-11 12:52 | `fal-ai/flux/dev` | lib p3: текстура rug | 1 | 0.038 | 18.292 | ok → tx_rug/ (1 файл.) |
| 313 | 12-11 12:58 | `fal-ai/esrgan` | lib p3: ESRGAN ковра x4 | 1 | 0.010 | 18.302 | ok → tx_rug4/ (1 файл.) |
| 314 | 12-11 12:59 | `fal-ai/flux-general/inpainting` | lib p3 свип сид 3311 сила 0.72 (1024) | 1 | 0.039 | 18.341 | ok → sw_3311_72/ (1 файл.) |
| 315 | 12-11 12:59 | `fal-ai/flux-general/inpainting` | lib p3 свип сид 3312 сила 0.6 (1024) | 1 | 0.039 | 18.380 | ok → sw_3312_60/ (1 файл.) |
| 316 | 12-11 13:00 | `fal-ai/flux-general/inpainting` | lib p3 свип сид 3311 сила 0.6 (1024) | 1 | 0.039 | 18.419 | ok → sw_3311_60/ (1 файл.) |
| 317 | 12-11 13:00 | `fal-ai/flux-general/inpainting` | lib p3 свип сид 3312 сила 0.72 (1024) | 1 | 0.039 | 18.458 | ok → sw_3312_72/ (1 файл.) |
| 318 | 12-11 13:01 | `fal-ai/flux-general/inpainting` | lib p3 финал сид 3312 сила 0.62 (2048) | 1 | 0.157 | 18.615 | ok → F1/ (1 файл.) |
| 319 | 12-11 13:02 | `fal-ai/esrgan` | lib p3: ESRGAN x2 финала | 1 | 0.010 | 18.625 | ok → F1x2/ (1 файл.) |
| 320 | 12-11 13:08 | `fal-ai/flux-pro/kontext` | lib p3: пюпитр — без растения, с толстой книгой (Kontext) | 1 | 0.040 | 18.665 | ok → KL/ (1 файл.) |
| 321 | 12-11 13:08 | `fal-ai/flux-pro/kontext` | lib p3: стол выдачи — лампа с зелёным абажуром, раскрытая книга, чистая рамка (Kontext) | 1 | 0.040 | 18.705 | ok → KD/ (1 файл.) |
| 322 | 12-11 13:15 | `fal-ai/flux-pro/kontext` | lib p3: подвесная лампа 1 — зелёный абажур (Kontext) | 1 | 0.040 | 18.745 | ok → KP0/ (1 файл.) |
| 323 | 12-11 13:15 | `fal-ai/flux-pro/kontext` | lib p3: подвесная лампа 2 — зелёный абажур (Kontext) | 1 | 0.040 | 18.785 | ok → KP1/ (1 файл.) |
| 324 | 12-11 13:43 | `fal-ai/flux/dev` | lib p3: текстура runner | 1 | 0.019 | 18.804 | ok → tx_runner/ (1 файл.) |
| 325 | 12-11 13:43 | `fal-ai/flux/dev` | lib p3: текстура stripes | 1 | 0.025 | 18.829 | ok → tx_stripes/ (1 файл.) |
| 326 | 12-11 13:43 | `fal-ai/flux/dev` | lib p3: текстура oakboards | 1 | 0.025 | 18.854 | ok → tx_oakboards/ (1 файл.) |
| 327 | 12-11 13:43 | `fal-ai/flux/dev` | lib p3: текстура flock | 1 | 0.025 | 18.879 | ok → tx_flock/ (1 файл.) |
| 328 | 12-11 13:43 | `fal-ai/flux/dev` | lib p3: текстура rugcalm | 1 | 0.038 | 18.917 | ok → tx_rugcalm/ (1 файл.) |
| 329 | 12-11 13:44 | `fal-ai/esrgan` | zone3 p3: ESRGAN x4 текстуры rugcalm | 1 | 0.010 | 18.927 | ok → tx_rugcalm4/ (1 файл.) |
| 330 | 12-11 13:44 | `fal-ai/esrgan` | zone3 p3: ESRGAN x4 текстуры runner | 1 | 0.010 | 18.937 | ok → tx_runner4/ (1 файл.) |
| 331 | 12-11 14:01 | `fal-ai/flux-general/inpainting` | gal p3 sweep 4102 0.6 | 1 | 0.039 | 18.976 | ok → sw_4102/ (1 файл.) |
| 332 | 12-11 14:02 | `fal-ai/flux-general/inpainting` | gal p3 sweep 4101 0.6 | 1 | 0.039 | 19.015 | ok → sw_4101/ (1 файл.) |
| 333 | 12-11 14:02 | `fal-ai/flux-general/inpainting` | gal p3 final 4101 0.62 (2048) | 1 | 0.157 | 19.172 | ok → F1/ (1 файл.) |
| 334 | 12-11 14:03 | `fal-ai/esrgan` | gal p3 ESRGAN x2 | 1 | 0.010 | 19.182 | ok → F1x2/ (1 файл.) |
| 335 | 12-11 18:22 | `fal-ai/flux-general/inpainting` | jul p3 sweep 4202 0.6 | 1 | 0.039 | 19.221 | ok → sw_4202/ (1 файл.) |
| 336 | 12-11 18:23 | `fal-ai/flux-general/inpainting` | jul p3 sweep 4201 0.6 | 1 | 0.039 | 19.260 | ok → sw_4201/ (1 файл.) |
| 337 | 12-11 18:23 | `fal-ai/flux-general/inpainting` | jul p3 sweep 4201 0.72 | 1 | 0.039 | 19.299 | ok → sw_4201_72/ (1 файл.) |
| 338 | 12-11 18:23 | `fal-ai/flux-general/inpainting` | jul p3 sweep 4201 0.80 | 1 | 0.039 | 19.338 | ok → sw_4201_80/ (1 файл.) |
| 339 | 12-11 18:23 | `fal-ai/flux-general/inpainting` | jul p3 final 4201 0.72 (2048) | 1 | 0.157 | 19.495 | ok → F1/ (1 файл.) |
| 340 | 12-11 18:24 | `fal-ai/esrgan` | jul p3 ESRGAN x2 | 1 | 0.010 | 19.505 | ok → F1x2/ (1 файл.) |
| 341 | 12-11 18:38 | `fal-ai/flux-general/inpainting` | bil p3 sweep 4302 0.66 | 1 | 0.039 | 19.544 | ok → sw_4302/ (1 файл.) |
| 342 | 12-11 18:38 | `fal-ai/flux-general/inpainting` | bil p3 sweep 4301 0.66 | 1 | 0.039 | 19.583 | ok → sw_4301/ (1 файл.) |
| 343 | 12-11 18:39 | `fal-ai/flux-general/inpainting` | bil p3 final 4301 0.66 (2048) | 1 | 0.157 | 19.740 | ok → F1/ (1 файл.) |
| 344 | 12-11 18:39 | `fal-ai/esrgan` | bil p3 ESRGAN x2 | 1 | 0.010 | 19.750 | ok → F1x2/ (1 файл.) |
| 345 | 12-11 19:47 | `fal-ai/flux/dev` | z3 p4: текстура julpaper | 1 | 0.025 | 19.775 | ok → tx_julpaper/ (1 файл.) |
| 346 | 12-11 19:47 | `fal-ai/flux/dev` | z3 p4: текстура julrug | 1 | 0.038 | 19.813 | ok → tx_julrug/ (1 файл.) |
| 347 | 12-11 19:47 | `fal-ai/flux/dev` | z3 p4: текстура galrunner | 1 | 0.025 | 19.838 | ok → tx_galrunner/ (1 файл.) |
| 348 | 12-11 19:47 | `fal-ai/flux/dev` | z3 p4: текстура bilrug | 1 | 0.038 | 19.876 | ok → tx_bilrug/ (1 файл.) |
| 349 | 12-11 20:16 | `fal-ai/flux-pro/kontext` | z3 p4 gal: вид 180 (Kontext) | 1 | 0.040 | 19.916 | ok → KV_180/ (1 файл.) |
| 350 | 12-11 20:16 | `fal-ai/flux-pro/kontext` | z3 p4 gal: вид 240 (Kontext) | 1 | 0.040 | 19.956 | ok → KV_240/ (1 файл.) |
| 351 | 12-11 20:16 | `fal-ai/flux-pro/kontext` | z3 p4 gal: вид 0 (Kontext) | 1 | 0.040 | 19.996 | ok → KV_0/ (1 файл.) |
| 352 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 gal: вид 60 (Kontext) | 1 | 0.040 | 20.036 | ok → KV_60/ (1 файл.) |
| 353 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 gal: вид 300 (Kontext) | 1 | 0.040 | 20.076 | ok → KV_300/ (1 файл.) |
| 354 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 gal: вид 120 (Kontext) | 1 | 0.040 | 20.116 | ok → KV_120/ (1 файл.) |
| 355 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 jul: вид 90 (Kontext) | 1 | 0.040 | 20.156 | ok → KV_90/ (1 файл.) |
| 356 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 jul: вид 270 (Kontext) | 1 | 0.040 | 20.196 | ok → KV_270/ (1 файл.) |
| 357 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 jul: вид 330 (Kontext) | 1 | 0.040 | 20.236 | ok → KV_330/ (1 файл.) |
| 358 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 jul: вид 30 (Kontext) | 1 | 0.040 | 20.276 | ok → KV_30/ (1 файл.) |
| 359 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 jul: вид 150 (Kontext) | 1 | 0.040 | 20.316 | ok → KV_150/ (1 файл.) |
| 360 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 jul: вид 210 (Kontext) | 1 | 0.040 | 20.356 | ok → KV_210/ (1 файл.) |
| 361 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 bil: вид 60 (Kontext) | 1 | 0.040 | 20.396 | ok → KV_60/ (1 файл.) |
| 362 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 bil: вид 240 (Kontext) | 1 | 0.040 | 20.436 | ok → KV_240/ (1 файл.) |
| 363 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 bil: вид 300 (Kontext) | 1 | 0.040 | 20.476 | ok → KV_300/ (1 файл.) |
| 364 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 bil: вид 180 (Kontext) | 1 | 0.040 | 20.516 | ok → KV_180/ (1 файл.) |
| 365 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 bil: вид 0 (Kontext) | 1 | 0.040 | 20.556 | ok → KV_0/ (1 файл.) |
| 366 | 12-11 20:17 | `fal-ai/flux-pro/kontext` | z3 p4 bil: вид 120 (Kontext) | 1 | 0.040 | 20.596 | ok → KV_120/ (1 файл.) |
| 367 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 jul: тест материалов 270 | 1 | 0.040 | 20.636 | ok → KT_270/ (1 файл.) |
| 368 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 bil: тест материалов 300 | 1 | 0.040 | 20.676 | ok → KT_300/ (1 файл.) |
| 369 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 gal: тест материалов 300 | 1 | 0.040 | 20.716 | ok → KT_300/ (1 файл.) |
| 370 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 gal: материалы 60 | 1 | 0.040 | 20.756 | ok → KM_60/ (1 файл.) |
| 371 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 gal: материалы 0 | 1 | 0.040 | 20.796 | ok → KM_0/ (1 файл.) |
| 372 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 gal: материалы 180 | 1 | 0.040 | 20.836 | ok → KM_180/ (1 файл.) |
| 373 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 gal: материалы 120 | 1 | 0.040 | 20.876 | ok → KM_120/ (1 файл.) |
| 374 | 12-11 20:18 | `fal-ai/flux-pro/kontext` | z3 p4 gal: материалы 240 | 1 | 0.040 | 20.916 | ok → KM_240/ (1 файл.) |
| 375 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 jul: материалы 150 | 1 | 0.040 | 20.956 | ok → KM_150/ (1 файл.) |
| 376 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 jul: материалы 330 | 1 | 0.040 | 20.996 | ok → KM_330/ (1 файл.) |
| 377 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 jul: материалы 90 | 1 | 0.040 | 21.036 | ok → KM_90/ (1 файл.) |
| 378 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 jul: материалы 30 | 1 | 0.040 | 21.076 | ok → KM_30/ (1 файл.) |
| 379 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 jul: материалы 210 | 1 | 0.040 | 21.116 | ok → KM_210/ (1 файл.) |
| 380 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 bil: материалы 0 | 1 | 0.040 | 21.156 | ok → KM_0/ (1 файл.) |
| 381 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 bil: материалы 60 | 1 | 0.040 | 21.196 | ok → KM_60/ (1 файл.) |
| 382 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 bil: материалы 120 | 1 | 0.040 | 21.236 | ok → KM_120/ (1 файл.) |
| 383 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 bil: материалы 240 | 1 | 0.040 | 21.276 | ok → KM_240/ (1 файл.) |
| 384 | 12-11 20:19 | `fal-ai/flux-pro/kontext` | z3 p4 bil: материалы 180 | 1 | 0.040 | 21.316 | ok → KM_180/ (1 файл.) |
| 385 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 jul: добавить 210 | 1 | 0.040 | 21.356 | ok → KA_210/ (1 файл.) |
| 386 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 gal: добавить 300 | 1 | 0.040 | 21.396 | ok → KA_300/ (1 файл.) |
| 387 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 gal: добавить 120 | 1 | 0.040 | 21.436 | ok → KA_120/ (1 файл.) |
| 388 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 jul: добавить 270 | 1 | 0.040 | 21.476 | ok → KA_270/ (1 файл.) |
| 389 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 bil: добавить 180 | 1 | 0.040 | 21.516 | ok → KA_180/ (1 файл.) |
| 390 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 bil: добавить 300 | 1 | 0.040 | 21.556 | ok → KA_300/ (1 файл.) |
| 391 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 bil: добавить 120 | 1 | 0.040 | 21.596 | ok → KA_120/ (1 файл.) |
| 392 | 12-11 20:20 | `fal-ai/flux-pro/kontext` | z3 p4 bil: добавить 60 | 1 | 0.040 | 21.636 | ok → KA_60/ (1 файл.) |
| 393 | 12-11 20:41 | `fal-ai/flux-pro/kontext` | z3 p4 bil: угол 150 материалы | 1 | 0.040 | 21.676 | ok → KM_150/ (1 файл.) |
| 394 | 12-11 20:41 | `fal-ai/flux-pro/kontext` | z3 p4 bil: угол 135 (60°) материалы | 1 | 0.040 | 21.716 | ok → KN_135/ (1 файл.) |
| 395 | 12-11 20:41 | `fal-ai/flux-pro/kontext` | z3 p4 bil: угол 135 без щели | 1 | 0.040 | 21.756 | ok → KO_135/ (1 файл.) |
| 396 | 12-11 21:39 | `fal-ai/flux-pro/kontext` | z2 kit: вид в столовую (проход) | 1 | 0.040 | 21.796 | ok → KD/ (1 файл.) |
| 397 | 12-11 21:39 | `fal-ai/flux-pro/kontext` | z2 kit: вид в столовую (весь проём) | 1 | 0.040 | 21.836 | ok → KD2/ (1 файл.) |
| 398 | 12-11 22:52 | `fal-ai/flux-pro/kontext` | z4 слой: дверь доктора открыта (галерея) | 1 | 0.040 | 21.876 | ok → KDOC/ (1 файл.) |
| 399 | 12-11 22:53 | `fal-ai/flux-pro/kontext` | gallery doctor's door ajar layer | 1 | 0.040 | 21.916 | ok → kdoc2/ (1 файл.) |
| 400 | 12-11 22:54 | `fal-ai/flux-pro/kontext` | gallery door ajar retry inward | 1 | 0.040 | 21.956 | ok → kdoc3/ (1 файл.) |
| 401 | 12-11 22:56 | `fal-ai/flux-pro/kontext` | dining table cleared after supper | 1 | 0.040 | 21.996 | ok → kdin/ (1 файл.) |
| 402 | 12-11 22:57 | `fal-ai/flux-pro/kontext` | dining table cleared close-up | 1 | 0.040 | 22.036 | ok → kcard/ (1 файл.) |
| 403 | 12-12 00:17 | `fal-ai/flux-pro/kontext` | billiard cue rack on panorama | 1 | 0.040 | 22.076 | ok → rack_k/ (1 файл.) |
| 404 | 12-12 00:18 | `fal-ai/flux-pro/kontext` | library carpet patch under lectern | 1 | 0.040 | 22.116 | ok → lect_k/ (1 файл.) |
| 405 | 12-12 00:18 | `fal-ai/flux-pro/kontext` | gallery portraits P1 pendulum P2 turban | 1 | 0.040 | 22.156 | ok → p12_k/ (1 файл.) |
| 406 | 12-12 00:19 | `fal-ai/flux-pro/kontext` | gallery portraits P1 pendulum P2 turban retry | 1 | 0.040 | 22.196 | ok → p12_k/ (1 файл.) |
| 407 | 12-12 00:20 | `fal-ai/flux-pro/kontext` | gallery sofa away from Julian door | 1 | 0.040 | 22.236 | ok → sofa_k/ (1 файл.) |
| 408 | 12-12 00:21 | `fal-ai/flux-pro/kontext` | gallery sofa removal background | 1 | 0.040 | 22.276 | ok → sofa_k/ (1 файл.) |
| 409 | 12-12 00:24 | `fal-ai/flux-pro/kontext` | julian metallophone on bench | 1 | 0.040 | 22.316 | ok → metal_k/ (1 файл.) |
| 410 | 12-12 00:24 | `fal-ai/flux-pro/kontext` | julian desk visible behind bed | 1 | 0.040 | 22.356 | ok → desk_k/ (1 файл.) |
| 411 | 12-12 00:24 | `fal-ai/flux-pro/kontext` | julian metallophone retry | 1 | 0.040 | 22.396 | ok → metal_k/ (1 файл.) |
| 412 | 12-12 00:27 | `fal-ai/flux-pro/kontext` | julian stand close-up background | 1 | 0.040 | 22.436 | ok → cust_k/ (1 файл.) |
| 413 | 12-12 00:28 | `fal-ai/flux-pro/kontext` | kitchen doorway shows dining room | 1 | 0.040 | 22.476 | ok → kdoor_k/ (1 файл.) |
| 414 | 12-12 00:34 | `fal-ai/flux-pro/kontext` | QA r1: gardengate ajar (VP-ALLEY-1) | 1 | 0.040 | 22.516 | ok → k1/ (1 файл.) |
| 415 | 12-12 00:34 | `fal-ai/flux-pro/kontext` | QA r1: gardengate ajar crop (VP-ALLEY-1) | 1 | 0.040 | 22.556 | ok → k2/ (1 файл.) |

## Итог прохода 1 (12-11)

- Что пробовал, по комнатам (все четыре, одинаково):
  1. Kontext по видам на каркасе — перекомпоновывает кадр: дописывает столы, окна, шкафы на пустом полу. Брак.
  2. Один кадр по всей развёртке (flux-general, глубина + контуры) — расстановка держится, но плоско и «каркасно»; скамья → диван, панели бильярдной → двери с ручками.
  3. По 9 видам каркаса (flux-general, глубина + контуры), на текстурированной заготовке (доски, панели, тон вечера) — расстановка верная, тон тёмный и тёплый, но выглядит как рендер, местами разводы на стенах, номера шкафов стёрты, лишние рамки на южной стене галереи.
  4. FLUX Depth pro по глубине каркаса — богато и «живо», но нарушает 5.7: лишние портреты по всей галерее и на полу, лишние окна, двери и столы. В библиотеке 2 вида сервис не принял (422).
- Ни один вариант не дотягивает до принятого дома зоны 2 и не соблюдает 5.7. В игру **не ставил**, черновики — `builds/zone3-paint-r1/*_drafts.jpg`.
- Крупные планы зоны 3 не начаты (порядок: сначала панорамы).
- Заплатки старых точек: часы 6:00 и 7:00 (холл и крупный план) — расчётом по росписи, без ИИ; открытый сейф (STUDY-1, STUDY-2) — Kontext по росписи + прозрачность каркаса. Стоят в `game/art_src/painted/patches/` и `game/assets/patches/`. Дверь библиотеки (`libdoor_ajar`) не поставлена: Kontext распахивает её слишком широко и меняет кадр, а полоса в щели должна браться с готовой росписи библиотеки.
- Тесты на общем дереве: run_tests — ALL TESTS PASSED (unit 207/0, smoke, smoke2, smoke3 OK).
- Траты: $9.57 из $12 (строки 1–140). Библиотека $2.80, галерея $2.11, комната Юлиана $2.11, бильярдная $2.19, заплатки $0.36. Строки с ошибкой 422 (4 шт., $0.20) в журнале посчитаны, хотя сервис, скорее всего, за них не брал.

## Итог прохода 2 (12-11)
- Метод: стены, пол и потолок — живой вариант (FLUX Depth по каркасу), предметы — точный вариант; таблички шкафов 1–12 с цифрами из каркаса; портреты P1–P8 и Тарн написаны отдельно по описаниям values и вставлены в рамы.
- Панорамы: библиотека, галерея, комната Юлиана, бильярдная — поставлены (`pan_*_n1_day.jpg`, копии в `game/art_src/painted/`). В библиотеке убрана «табличка с надписями» вместо настольной лампы: теперь зелёная лампа и пустая карточка в рамке.
- Крупные планы (25): Kontext по каркасу с полями 21:9 (кадр не уезжает), затем доводка: таблички с номерами на шкафах; портреты в галерее (стена P1–P8, у двери доктора P8, Тарн); подгонка кадра стены, двери доктора и люка по каркасу; стойка — 6 киев; стол — 6 шаров, без цифр на шарах; надписи на нотах стёрты; футляр закрыт. Все 25 планов были темнее принятых в зоне 2 (средняя яркость 11–35 против 30–60): подняты к 38 тем же для всех тоновым ходом, у ровных кадров — мягкий световой круг к центру (тест «не пустой экран»). Копии в `game/art_src/painted/cu/`.
- Заплатки: дверь библиотеки приоткрыта (`libdoor_ajar_at_VP-HALL-1`) — створка из росписи холла, в щели стена, панели и ковёр с росписи библиотеки; открытый сейф STUDY-2 — поднят и сужен под силуэт закрытого, старый сейф больше не торчит, пол без шва.
- Траты прохода 2 (строки 141–308): $8.61 из $16. Крупные планы $2.36, библиотека $1.95, галерея $1.60 (с портретами), комната Юлиана $1.35, бильярдная $1.31, сейф $0.04. Всего по журналу $18.18.

## Проход 3 — пилот: библиотека (VP-LIB-1), метод кабинета — итог

- **Богатый каркас** без правки общего `blockout_house.gd`: каждой точке панорамы — точка мира из прохода расстояний
  каркаса (`builds/zone3-paint-r3/scripts/richA.py`, `richB.py`). Стены: ореховые панели с филёнками до 1 м, поручень,
  тёмно-зелёный штоф (тон в тон), багетная рейка, карниз; между шкафами пейзажи в золочёных рамах (без портретов).
  Шкафы: корешки разной ширины, высоты и тона, золотые полосы, пустые бумажные ярлыки, полки без пустот; дверцы с
  филёнками. Обжитость лучами в проходы глубины (только декор, в простенках, касания не задеты): уголок для чтения
  (кресло, пуф, столик с книгами и чашкой, торшер), глобус, папоротник на подставке, стул у восточной стены.
- **Панорама одним кадром**: flux-general inpainting + ControlNet depth/canny по богатому каркасу. Свип 1024 (сиды
  3311/3312 × сила 0.60/0.72) → финал 2048, сид 3312, сила 0.62 → ESRGAN ×2.
- **Пол и потолок процедурно** (точно по плоскостям): персидский ковёр (текстура flux/dev, ×4 ESRGAN — чёткий и в надире),
  ёлочка из дуба вокруг, потолок — ореховые доски с балками; свет и тёплый тон — с росписи на низких частотах.
- **Точечные правки Kontext**: стол выдачи — латунная лампа с зелёным стеклом, раскрытая книга выдачи, чистая рамка
  правил (сукно сохранено); пюпитр — без растения, наклонная полка с толстой книгой; подвесные лампы — латунь и зелёное
  стекло (spec 5.1). Таблички шкафов 1–12 — из прохода 2 (цифры каркаса). Шов 0/360 сшит, розетки потолка убраны,
  общий свет поднят к кабинету (медиана 46 против 49 у кабинета).
- **Касания**: все 6 точек VP-LIB-1 на своих предметах (`builds/zone3-paint-r3/hotspots_lib.jpg`).
- **cu_zones**: `cu_lib_cases_n` plate_1…4 перенесены на нарисованные таблички (проверено наложением).
- **Каркасная заплатка двери библиотеки**: README приведён к канону каркаса (створка у правого косяка, если смотреть из холла).
- **Кукушка в галерее** (просьба директора): в пустом светлом поле — обычный старый циферблат, римские цифры, обе стрелки
  ровно на 12:00 (нейтральное время); гири, крюк и корпус не тронуты. Крупный план `cu_gal_cuckoo` и панорама галереи
  (только поле циферблата). Нарисовано процедурно (`dial.py`), без трат.
- Траты пилота: строки 309–323, **$0.606** из $4 (4 текстуры $0.112, 2 ESRGAN $0.02, свип $0.156, финал $0.157,
  4 Kontext $0.16). Итог журнала $18.785. Потолок `fal_z3.py` для пилота — 22.18.
- Листы: `builds/zone3-paint-r3/lib_vs_study.jpg` (кадры игрока 2340×1080 каждые 30°, рядом кабинет), `_p-30` (взгляд
  вниз), `lib_pass2_vs_pass3.jpg`, `cuckoo_before_after.jpg`; кадры — `frames/`; скрипты и текстуры там же.

## Проход 3 — галерея, комната Юлиана, бильярдная (тот же метод, лимит $4)

- Метод как у библиотеки, но общий скрипт на три комнаты (`room.py`): стены, пол и потолок находятся по каркасу
  (плоскости по нормалям) и рисуются процедурно — панели/обои, рейки, карниз; пол — дубовые доски; потолок — доски
  с балками; свет — свой свет каркаса. Дальше одна роспись всей панорамы (FLUX, 2048) → ESRGAN ×2 → сборка
  (`comp_room.py`): из росписи — мебель и предметы, пол и потолок — процедурные, подсвеченные по росписи; предметы
  загадок — с прежней панорамы по маскам каркаса.
- Замечания по библиотеке учтены во всех трёх: ковры спокойные (одноцветное поле, узкий бордюр, дорожка в галерее
  собрана из того же ковра без растяжения), край ковра не под ногами; низ стен — в тон дерева.
- **Галерея (VP-GAL-1).** Тёмные панели, бра между портретами, дорожка на досках. С прежней панорамы перенесены:
  8 портретов предков, портрет Тарна, кукушка (с циферблатом 12:00 — гири, крюк и корпус не тронуты), ящик на
  скамье, люк, 4 двери. Лишний портрет в раме, который дорисовал ИИ у кукушки, убран (стена).
- **Комната Юлиана (VP-JUL-1).** Тёмные полосатые обои над панелями, шкаф, окно со шторой, стол с лампой.
  Перенесены с прежней: пюпитр с нотами, футляр, металлофон, дверь, стул со смокингом и незаправленная кровать.
  Добавлены ковёр под столом и пять листов нотной бумаги на полу (только линейки, без нот и надписей).
- **Бильярдная (VP-BIL-1).** Окон нет. Стены и южная стена — процедурные целиком: ИИ рисовал на обоях круги, а на
  южной стене — двери с ручками; теперь южная стена — ровная сетка одинаковых панелей до потолка, без швов и ручек
  (5.4 / 5.7). Перенесены: стол с шарами, табло, табличка правил, стойка для киёв, дверь в столовую. **У стола
  нарисованы 6 луз** (4 угловые + 2 средние, как на `cu_bil_table`), бока стола — красное дерево вместо зелёного.
- Шов 0/360 — сведён во всех четырёх (библиотека тоже), `pano_qa --zone 3`: seam чисто.
- `pano_qa --zone 3`: в `decor_frames` зоны 3 добавлены 8 рам портретов галереи (`gal_ancestor_*`, мировые метры).
  Портрет Тарна не вписан: рама 1,4 × 1,8 м больше предела 1,6 м проверки. Осталось «на ровной стене»:
  библиотека 19, галерея 17, Юлиан 10, бильярдная 7 — это нарисованные рейки, карниз, балки, кромка ковра,
  листы нот (у Юлиана — по спеку «ноты повсюду»), не предметы.
- **Замечание для программиста:** в каркасе бильярдной в южной стене щель (курс ~140°, x ≈ −11,2, видно насквозь на
  10 м). На панораме закрыта панелью; в спеке её нет (скрытая дверь П34 — у x −14,0).
- Траты прохода (журнал, строки 331–344): $0.813; с текстурами (324–330) из лимита $4 потрачено $0.965.
  Итог журнала $19.750. Потолок `fal_z3.py` — 22.94.
- Резервные копии прежних панорам — в рабочей папке художника (`backup/pan_*_pass2.jpg`).
- Листы в `builds/zone3-paint-r3/`: `<комната>_vs_study.jpg` (кадры каждые 30°, рядом кабинет),
  `<комната>_vs_study_p-30.jpg` (взгляд вниз), `<комната>_pass2_vs_pass3.jpg` (было/стало), `hotspots_<комната>.jpg`;
  комнаты: lib, gal, jul, bil. Скрипты — `scripts/`.

## Проход 4 — галерея, комната Юлиана, бильярдная (метод кабинета r3 + кухни r11, лимит $4)
- Основа каждой комнаты пересобрана процедурно (`room4.py` → `comp_room.py`): у галереи кессонный потолок и узорная
  дорожка (красная с тёмно-синим бордюром); у Юлиана ковёр на весь пол и обои с настоящим дамасским узором (олива с
  золотом); у бильярдной ковёр на весь пол, щель в южной стене закрыта, тонкие вертикальные швы на южной стене убраны.
- Kontext по кадрам игрока (90°, по 6 на комнату): сначала только материалы (панели с филёнками и резьбой, патина,
  ткань, свет) — компоновка сохраняется; потом точечные добавления поверх. Длинные подсказки «перерисуй и добавь»
  перестраивали всю сцену — их отбросили.
  - Галерея: кресло у портрета Тарна, банкетка под окнами, диван у стены портретов (ниже рам).
  - Юлиан: книжный шкаф с нотами, высокий шкаф с книгами у окна, пейзаж в раме, лампа на столике.
  - Бильярдная: кожаный честерфилд у южной стены (без двери, П34 не тронута), два кожаных кресла, два пейзажа
    в рамах на западной стене.
- Обратная посадка (`kcomp4.py`): кадр подгоняется по краям (масштаб/сдвиг, при неудаче — без сдвига), тон
  берётся с основы на низкой частоте; добавленная мебель принадлежит своему кадру целиком (без двоения);
  в бильярдной — без локальной деформации и с жёсткими границами кадров (у близкой стены кадры не сходились).
  Потолок, пол дальше 1,4 м от стен и все предметы загадок в кадры не пишутся.
- Предметы загадок возвращены пиксель в пиксель с панорамы прохода 3 по маскам каркаса: портреты, Тарн, кукушка,
  ящик, люк, 4 двери; у Юлиана пюпитр, футляр, металлофон, дверь; в бильярдной стол с лузами, табло, правила,
  стойка, дверь. Шов 0/360 сведён.
- Угол бильярдной у уступа южной стены (курс ~140–150°) Kontext превращал в проём — там осталась процедурная
  панель основы (3 пробы по $0.04 отброшены).
- `pano_qa --zone 3`: швы годны, «один предмет с разных точек» годно. «На ровной стене» стало больше
  (LIB 19, GAL 45, JUL 27, BIL 73) — это добавленная по заданию мебель и картины, в каркасе её нет.
- Траты прохода 4 (журнал, строки 345–395): $2.006. Итог журнала $21.756. Потолок `fal_z3.py` — 23.75.
- Резервные копии панорам прохода 3 — в рабочей папке художника (`backup/pan_*_n1_day_pass3.jpg`).
- Листы в `builds/zone3-paint-r3/pass4/`: `<комната>_vs_study.jpg`, `<комната>_vs_study_p-30.jpg`,
  `<комната>_pass3_vs_pass4.jpg`, `hotspots_<комната>.jpg`; скрипты — `pass4/scripts/`.

## Доводка после прохода 4 (лимит $1)
- Бильярдная (`bilfix.py`, без ИИ): ковёр под ногами заменён спокойным — бордовое поле, узкий тёмно-зелёный
  бордюр с тонкой золотой линией, край в 0,5 м от стен (в нише у южной стены — до стены, края за спиной нет);
  свет — от лампы над столом, тень стола на ковре; у стен — тёмные доски. Мебель сохранена по контурам.
  Основание стола — красное дерево: фриз, валик, филёнки, угловые стойки, цоколь. Комната осветлена к проходу 3
  (предметы загадок не тронуты).
- `pano_qa.yaml` (decor_frames): добавлены рамы `bil_print_1`, `bil_print_2`, `jul_landscape`. Мебель (диваны,
  кресла, шкафы, банкетка, лампы) туда не вписать: проверка принимает только плоские рамы до 1,6 м.
- Кухня (VP-KIT-1, по замечанию Р6-1 zone2-sweep-r6): в проёме «В столовую» вместо жёлтой подсобки — столовая
  (розово-лиловые обои с узором, тёмные панели, тёмный дощатый пол), цвета взяты со столовой. Изменён только проём.
- Траты: строки 396–397, $0.08. Итог журнала $21.836.

## Слои-заплатки зоны 4 в стиле панорам (лимит $1.5)
- `docdoor_ajar_at_VP-GAL-1` (галерея): дверь доктора открыта внутрь (петли справа), полотно — та же кремовая
  филёнчатая дверь с панорамы, в тени; слева светлая щель в тёплую освещённую комнату, на пороге — пол, на полу
  перед дверью — слабый тёплый свет. Наличник и стена — пиксели панорамы; смягчено до плотности панорамы.
  Kontext (2 пробы) переносил дверной проём — отброшены, слой собран вручную (`docpaint.py`).
- `din_after_supper_at_VP-DIN-1` и `…_at_cu_din_cards` (столовая): стол убран — без тарелок, бокалов, приборов
  и дорожки; светлая камчатная скатерть; остались только карточки с именами (на крупном плане карточки — пиксели
  исходной картинки). Подсвечник на дальнем конце оставлен. Маска — только столешница, края стола и стулья —
  панорама. Чашку из каркаса не рисовал (предмет).
- `gardengate_ajar_at_VP-ALLEY-1` не перерисован: рамка слоя (по каркасу) закрывает только верхнюю половину
  нарисованной калитки — её низ на ~4° ниже рамки; закрытая калитка всё равно осталась бы видна.
- Найдено: игра кладёт слой «угловым» четырёхугольником (`PanoMath.sprite_frame`), а `render_patches` снимает
  слой перспективной камерой. Для широких слоёв это расходится: столовая — до 3,1° (в среднем 2°), дверь — 0,36°,
  калитка — 0,03°. Нужна правка программиста (класть слой по `cam`).
- Траты: строки 398–402, $0.20. Итог журнала $22.036. Листы и скрипты — `builds/zone4-blockout/painted-r1/`.

## Правки по QA r1 (`docs/qa/zone3-paint-r1.md`, лимит $3)
- К2, бильярдная, южная стена (~115–245°, место скрытой двери акта V): стена пересобрана в плоскости стены —
  8 одинаковых филёнок без швов и стыков, плинтус, нижние/верхние филёнки, поручень, фриз, карниз; свет — с прохода 3.
  Дверь не обозначена ничем. Честерфилд вырезан, опущен на линию пола, тёмная полоса снята; столик сохранён.
  Закрыты и щели каркаса (у ~142° был виден соседний зал). Убрана светлая линия на полу на стыке панорамы (180°).
- С9: пол под столиком восстановлен в плоскости пола (ножки, тени касания); у стола убраны «ступеньки» и ореолы,
  ближний борт — дерево, тень касания.
- С1: стойка киёв — доска красного дерева с киями и кольцом-барабаном вместо реечной дверцы и пуфа (Kontext).
- К3, библиотека: старый кусок ковра и латунный обрезок под пюпитром убраны, пунктирные швы на ковре стёрты.
- С5, галерея: у P2 — кремовый тюрбан, у P1 — маятник (стержень и латунный диск). Маска — только холсты.
- С6: диван справа от двери Юлиана укорочен (сжат к правому краю), проход к двери чист; банкетка — исходная.
  Расстановка предметов загадок не менялась.
- С8: кукушка — внутри футляра тёмное дерево, две латунные гири на цепях, третий крюк пуст, блик стекла
  (как на крупном плане).
- Н5: тёмные пятна на дорожке галереи сняты. Остальные Н — не делал (Н6 листы-ноты — дорого для пользы;
  Н11 пюпитр и Н12 манекены — не живопись).
- С2, комната Юлиана: металлофон нарисован вручную — тёмная скамья, лоток, 5 пластин (синяя, красная, белая,
  зелёная, жёлтая), как на крупном плане. Kontext давал 8 пластин или кнопки — отброшено.
- С7: изголовье кровати ниже, стол Юлиана виден, на столе третий лист.
- С3: крупный план пюпитра (`cu_jul_stand`) перерисован из комнаты Юлиана, пюпитр в рамке касания `stand`.
  Кружки и ♠ НЕ нарисованы: это слой значений `score_marks` (зависит от PZ-JUL-01) — рисует программа.
  С4 (дата/табличка Тарна) — тоже слой значений, не живопись.
- Зона 2, Р1: в проёме из кухни в столовую видны стол с белой скатертью, красные стулья, красный ковёр, латунная
  люстра (Kontext, маска — только проём).
- `gardengate_ajar_at_VP-ALLEY-1` (после правки программиста, рамка 7,1°×10,8°): калитка явно приоткрыта —
  створка на петлях у столба повернута внутрь сада, видна узкой, с наклонными рейками; в проёме — газон и мощение
  (отражены с соседнего участка панорамы), тень створки. Kontext (2 пробы) перерисовывал всю сцену — отброшены,
  слой собран вручную.
- Траты: строки 403–415, $0.52. Итог журнала $22.556. Потолок в `fal_z3.py` — 25.03.
  Листы «было/стало» — `builds/zone3-paint-qa-r1-fix/` (локально).

## Доработка r2 по замечаниям директора (лимит $1, потрачено $0)
- Калитка `gardengate_ajar_at_VP-ALLEY-1`: створка собрана из пикселей исходной нарисованной калитки — 9 прутьев
  и 3 перекладины вырезаны из картины (своя патина и толщина), перенесены туда, куда их ставит створка, открытая
  внутрь сада на 42° (петли у столба, дальний край ниже и ближе к горизонту); тень створки на мощении. Место, где
  стояла закрытая калитка, — газон и мощение из соседнего участка той же панорамы, без размытия. Без ИИ.
- Бильярдная, южная стена: все филёнки (фриз, верхние, нижние, кроме закрытой столиком) получили одинаковый
  симметричный молдинг с волокном вдоль профиля — кривые светлые кромки по краям стены ушли. Диван: левый
  подлокотник — зеркальный правому (был срезан), диван чуть меньше (0,93), между спинкой и поручнем зазор,
  ножки стоят на линии пола, под диваном тёмная щель, на ковре перед стеной контактная тень. Ковёр — тот же.
  Скрытая дверь ничем не обозначена. Запись в панораму — только там, где перед стеной нет каркаса.
- Листы: `builds/zone3-paint-qa-r1-fix/15…19_*.jpg`.

## Правки по финальной QA v14 (`docs/qa/release-v14-r1.md`; fal не тратился)
- С-3, слой `din_after_supper` (VP-DIN-1 и крупный план `cu_din_cards`): во главе стола, у места хозяина
  (по каркасу: чашка у торца стола, рядом с подсвечником), неубранная чашка с блюдцем и остатком чая. Пиксели
  чашки взяты из той же панорамы столовой (чашки с блюдцами в окне раздачи), приведены к плотности панорамы,
  тень на скатерти. Посуда остальных мест по-прежнему убрана, карточки не тронуты.
- С-6, STUDY-2: вытянутая «нога» подставки с пальмой и заплата пола под ней заменены продолжением половиц и
  бордюра ковра (в плоскости пола, сдвиг вдоль стены), тон подогнан по краю, у основания — тень.
- Н-6, бильярдная: размытый ореол у левого крыла кресла с подголовником (у столика) убран — обои и поручень
  обшивки продолжены, край кресла чёткий.
- Н-8 (штора у окна STUDY-2, ступенька пола у окна, обшивка в нише) — не сделано: проба переноса вдоль стены
  тащила за собой ножку кресла и подоконник; бесплатно аккуратно не вышло, оставлено.
- Листы: `builds/release-v14-paint-fix/` (локально).

## Замок двери часовни по решению 59 (зона 4, бесплатно)
Записано здесь, чтобы не править журнал художника 2 (zone4-paint-log.md).
- `cu_maze_chapel.jpg`: средняя квадратная пластина на средней перекладине двери заменена круглым латунным замком из трёх колец (бороздки между кольцами, центральная шайба, без знаков). Боковые ромбы оставлены как декор. Латунь — по тону циферблата `cu_maze_dial`.
- `pan_maze_c_dusk.jpg` (art_src + assets): тот же замок в масштабе панорамы (радиус ≈4 px) на средней перекладине двери, по центру створки.
- Знаки на кольцах — слой зоны 5, не нарисованы. Касания, метки и геометрия не тронуты.
- Листы: `builds/chapel-lock-fix/01_cu_full.jpg`, `02_cu_zoom.jpg`, `03_pano_maze_c_door.jpg`.
