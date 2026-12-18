# Роспись зоны 6 — журнал (второй художник)

Комната Иды `pan_ida_1_day` (зеркало гостевой комнаты доктора, стиль расписанной `pan_doc_n1_day`, свет после полудня),
её крупные планы `cu_ida_*`, `cu_work_cabinet`, `cu_work_lighttable`, кадр `scene_ida_conf`, заплатки зоны 6.
Лимит — $8. Все запросы fal — через прокси (`game/art_src/painted/z6/fal_z6.py`), в подсказках нет названий и имён.

## Траты

| # | Время (UTC) | Модель | Что | Шт. | $ | Итого $ | Итог |
|---|---|---|---|---|---|---|---|
| 1 | 12-17 11:57 | `fal-ai/flux-general/inpainting` | scene_ida_conf: крупный план по каркасу (контуры) | 1 | 0.086 | 0.086 | ok → scene_ida_conf_601/ (1 файл.) |
| 2 | 12-17 12:00 | `fal-ai/flux-general/inpainting` | cu_work_cabinet: крупный план по каркасу (контуры) | 1 | 0.086 | 0.172 | ok → cu_work_cabinet_611/ (1 файл.) |
| 3 | 12-17 12:00 | `fal-ai/flux-pro/kontext` | cu_work_cabinet: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.212 | ok → cu_work_cabinet_k1/ (1 файл.) |
| 4 | 12-17 12:01 | `fal-ai/flux-pro/kontext` | cu_work_cabinet: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.252 | ok → cu_work_cabinet_k2/ (1 файл.) |
| 5 | 12-17 12:03 | `fal-ai/flux-general/inpainting` | cu_work_lighttable: крупный план по каркасу (контуры) | 1 | 0.086 | 0.338 | ok → cu_work_lighttable_621/ (1 файл.) |
| 6 | 12-17 12:04 | `fal-ai/flux-pro/kontext` | cu_work_lighttable: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.378 | ok → cu_work_lighttable_k1/ (1 файл.) |
| 7 | 12-17 12:04 | `fal-ai/flux-general/inpainting` | cu_work_lighttable: крупный план по каркасу (контуры) | 1 | 0.086 | 0.464 | ok → cu_work_lighttable_622s1/ (1 файл.) |
| 8 | 12-17 12:36 | `fal-ai/flux-general/inpainting` | pan_ida_1_day: одна картина по каркасу (rich) | 1 | 0.157 | 0.621 | ok → ida_eqp1/ (1 файл.) |
| 9 | 12-17 12:37 | `fal-ai/flux-general/inpainting` | pan_ida_1_day: одна картина по каркасу (rich) | 1 | 0.157 | 0.778 | ok → ida_eqp2/ (1 файл.) |
| 10 | 12-17 12:37 | `fal-ai/esrgan` | pan_ida_1_day ESRGAN x2 | 1 | 0.010 | 0.788 | ok → ida_eqp1x2/ (1 файл.) |
| 11 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 225_m5_90 | 1 | 0.040 | 0.828 | ok → K_225_m5_90/ (1 файл.) |
| 12 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 90_m5_90 | 1 | 0.040 | 0.868 | ok → K_90_m5_90/ (1 файл.) |
| 13 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 0_m5_90 | 1 | 0.040 | 0.908 | ok → K_0_m5_90/ (1 файл.) |
| 14 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 180_m5_90 | 1 | 0.040 | 0.948 | ok → K_180_m5_90/ (1 файл.) |
| 15 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 135_m5_90 | 1 | 0.040 | 0.988 | ok → K_135_m5_90/ (1 файл.) |
| 16 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 45_m5_90 | 1 | 0.040 | 1.028 | ok → K_45_m5_90/ (1 файл.) |
| 17 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 315_m5_90 | 1 | 0.040 | 1.068 | ok → K_315_m5_90/ (1 файл.) |
| 18 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 0_50_90 | 1 | 0.040 | 1.108 | ok → K_0_50_90/ (1 файл.) |
| 19 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 270_m5_90 | 1 | 0.040 | 1.148 | ok → K_270_m5_90/ (1 файл.) |
| 20 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 90_50_90 | 1 | 0.040 | 1.188 | ok → K_90_50_90/ (1 файл.) |
| 21 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 180_50_90 | 1 | 0.040 | 1.228 | ok → K_180_50_90/ (1 файл.) |
| 22 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 270_50_90 | 1 | 0.040 | 1.268 | ok → K_270_50_90/ (1 файл.) |
| 23 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 180_m55_90 | 1 | 0.040 | 1.308 | ok → K_180_m55_90/ (1 файл.) |
| 24 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 90_m55_90 | 1 | 0.040 | 1.348 | ok → K_90_m55_90/ (1 файл.) |
| 25 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 270_m55_90 | 1 | 0.040 | 1.388 | ok → K_270_m55_90/ (1 файл.) |
| 26 | 12-17 12:38 | `fal-ai/flux-pro/kontext` | pan_ida_1_day Kontext материалы вид 0_m55_90 | 1 | 0.040 | 1.428 | ok → K_0_m55_90/ (1 файл.) |
| 27 | 12-17 12:43 | `fal-ai/flux-general/inpainting` | pan_ida_1_day: мебель Иды по каркасу в отражённой комнате доктора (маска) | 1 | 0.157 | 1.585 | ok → ida_eqp3/ (1 файл.) |
| 28 | 12-17 12:45 | `fal-ai/flux-general/inpainting` | pan_ida_1_day: пустая комната (мебель доктора убрана) | 1 | 0.000 | 1.585 | ошибка 403: баланс fal исчерпан (не списано) |
| 29 | 12-17 23:48 | `fal-ai/esrgan` | cu_maze_stat (день): кусок pan_maze_c_day ESRGAN x4 | 1 | 0.010 | 1.595 | ok → stat_x4/ (1 файл.) |
| 30 | 12-17 23:48 | `fal-ai/esrgan` | cu_maze_chap (день): кусок pan_maze_c_day ESRGAN x4 | 1 | 0.010 | 1.605 | ok → chap_x4/ (1 файл.) |
| 31 | 12-17 23:48 | `fal-ai/esrgan` | cu_maze_dial (день): кусок pan_maze_c_day ESRGAN x4 | 1 | 0.010 | 1.615 | ok → dial_x4/ (1 файл.) |
| 32 | 12-17 23:50 | `fal-ai/flux-pro/kontext` | cu_maze_dial_day: Kontext «чистое фото» по проекции панорамы | 1 | 0.040 | 1.655 | ok → dial_a/ (1 файл.) [X-Fal-Billable-Units=1] |
| 33 | 12-17 23:50 | `fal-ai/flux-pro/kontext` | cu_maze_statues_day: Kontext «чистое фото» по проекции панорамы | 1 | 0.040 | 1.695 | ok → stat_a/ (1 файл.) [X-Fal-Billable-Units=1] |
| 34 | 12-17 23:50 | `fal-ai/flux-pro/kontext` | cu_maze_chapel_day: Kontext «чистое фото» по проекции панорамы | 1 | 0.040 | 1.735 | ok → chap_a/ (1 файл.) [X-Fal-Billable-Units=1] |
| 35 | 12-17 23:52 | `fal-ai/flux-general/image-to-image` | cu_maze_dial_day: img2img по проекции панорамы (контуры) | 1 | 0.086 | 1.821 | ok → dial_b/ (1 файл.) [X-Fal-Billable-Units=2] |
| 36 | 12-17 23:53 | `fal-ai/flux-general/image-to-image` | cu_maze_statues_day: img2img по проекции панорамы (контуры) | 1 | 0.086 | 1.907 | ok → stat_b/ (1 файл.) [X-Fal-Billable-Units=2] |
| 37 | 12-17 23:53 | `fal-ai/flux-general/image-to-image` | cu_maze_chapel_day: img2img по проекции панорамы (контуры) | 1 | 0.086 | 1.993 | ok → chap_b/ (1 файл.) [X-Fal-Billable-Units=2] |
| 38 | 12-17 23:54 | `fal-ai/flux-pro/kontext` | cu_maze_chapel_day: Kontext «чистое фото» по img2img (кадр сохранить) | 1 | 0.040 | 2.033 | ok → chap_c/ (1 файл.) [X-Fal-Billable-Units=1] |
| 39 | 12-17 23:54 | `fal-ai/flux-pro/kontext` | cu_maze_chapel_day: Kontext «чистое фото» по проекции (кадр сохранить) | 1 | 0.040 | 2.073 | ok → chap_d/ (1 файл.) [X-Fal-Billable-Units=1] |
| 40 | 12-17 23:57 | `fal-ai/flux-general/inpainting` | cu_maze_dial_day: дорисовка вокруг точного циферблата (маска) | 1 | 0.086 | 2.159 | ok → dial_d/ (1 файл.) [X-Fal-Billable-Units=2] |
| 41 | 12-17 23:57 | `fal-ai/flux-general/inpainting` | cu_maze_dial_day: дорисовка вокруг точного циферблата (маска) | 1 | 0.086 | 2.245 | ok → dial_c/ (1 файл.) [X-Fal-Billable-Units=2] |
| 42 | 12-18 00:11 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид A (кровать, тумбочка, старые места окна и кровати) | 1 | 0.130 | 2.375 | ok → ida_A_3/ (1 файл.) [X-Fal-Billable-Units=2] |
| 43 | 12-18 00:15 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид A: старые места кровати и тумбочки доктора, вещи на тумбочке | 1 | 0.130 | 2.505 | ok → ida_A_5/ (1 файл.) [X-Fal-Billable-Units=2] |
| 44 | 12-18 00:17 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид A: старые места кровати и тумбочки доктора, вещи на тумбочке (повтор) | 1 | 0.130 | 2.635 | ok → ida_A_6/ (1 файл.) [X-Fal-Billable-Units=2] |
| 45 | 12-18 00:18 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид B: стол (картотека, тетрадь, чашка), комод (лоток с шестернями, карточки), фонарь | 1 | 0.130 | 2.765 | ok → ida_B_7/ (1 файл.) [X-Fal-Billable-Units=2] |
| 46 | 12-18 00:21 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид A: остатки старой кровати, вещи на тумбочке (база с перенесённой кроватью) | 1 | 0.130 | 2.895 | ok → ida_A_8/ (1 файл.) [X-Fal-Billable-Units=2] |
| 47 | 12-18 00:24 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид B: вещи на столе и комоде, фонарь, чистый пол у стола | 1 | 0.130 | 3.025 | ok → ida_B_9/ (1 файл.) [X-Fal-Billable-Units=2] |
| 48 | 12-18 00:25 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид D: убран столик доктора у южной стены | 1 | 0.130 | 3.155 | ok → ida_D_12/ (1 файл.) [X-Fal-Billable-Units=1] |
| 49 | 12-18 00:25 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид C: шкатулка для шитья на кресле, кофта и сумка на вешалке | 1 | 0.130 | 3.285 | ok → ida_C_11/ (1 файл.) [X-Fal-Billable-Units=2] |
| 50 | 12-18 00:25 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид C2: вешалка (кофта, сумка с инструментами) | 1 | 0.130 | 3.415 | ok → ida_C2_14/ (1 файл.) [X-Fal-Billable-Units=1] |
| 51 | 12-18 00:25 | `fal-ai/flux-general/inpainting` | pan_ida_1_day вид D: убран столик доктора у южной стены (повтор) | 1 | 0.130 | 3.545 | ok → ida_D_13/ (1 файл.) [X-Fal-Billable-Units=1] |
| 52 | 12-18 00:26 | `fal-ai/flux-general/inpainting` | pan_ida_1_day: кровать — плед, чистка (img2img по перенесённой кровати) | 1 | 0.130 | 3.675 | ok → ida_BED_15/ (1 файл.) [X-Fal-Billable-Units=2] |
| 53 | 12-18 00:27 | `fal-ai/flux-pro/kontext` | pan_ida_1_day: кровать (Kontext правка по виду) | 1 | 0.040 | 3.715 | ok → bed_kx1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 54 | 12-18 00:36 | `fal-ai/flux-general/inpainting` | cu_ida_bedside: крупный план по каркасу (контуры) | 1 | 0.086 | 3.801 | ok → cu_ida_bedside_61/ (1 файл.) [X-Fal-Billable-Units=2] |
| 55 | 12-18 00:36 | `fal-ai/flux-general/inpainting` | cu_ida_table: крупный план по каркасу (контуры) | 1 | 0.086 | 3.887 | ok → cu_ida_table_61/ (1 файл.) [X-Fal-Billable-Units=2] |
| 56 | 12-18 00:36 | `fal-ai/flux-general/inpainting` | cu_ida_chest: крупный план по каркасу (контуры) | 1 | 0.086 | 3.973 | ok → cu_ida_chest_61/ (1 файл.) [X-Fal-Billable-Units=2] |
| 57 | 12-18 00:36 | `fal-ai/flux-general/inpainting` | cu_ida_window: крупный план по каркасу (контуры) | 1 | 0.086 | 4.059 | ok → cu_ida_window_61/ (1 файл.) [X-Fal-Billable-Units=2] |
| 58 | 12-18 00:36 | `fal-ai/flux-general/inpainting` | cu_ida_sewing: крупный план по каркасу (контуры) | 1 | 0.086 | 4.145 | ok → cu_ida_sewing_61/ (1 файл.) [X-Fal-Billable-Units=2] |
| 59 | 12-18 00:36 | `fal-ai/flux-general/inpainting` | cu_ida_desk: крупный план по каркасу (контуры) | 1 | 0.086 | 4.231 | ok → cu_ida_desk_61/ (1 файл.) [X-Fal-Billable-Units=2] |
| 60 | 12-18 00:38 | `fal-ai/flux-pro/kontext` | cu_ida_table: крупный план (Kontext по каркасу) | 1 | 0.040 | 4.271 | ok → cu_ida_table_k1/ (1 файл.) [X-Fal-Billable-Units=1] |

Итого потрачено $1.585 из $8. После строки 27 общий баланс fal кончился (ответ прокси: «Exhausted balance»), работа
по комнате Иды остановлена.

## Что сделано (17.12)

- `scene_ida_conf` — фон взят из расписанной библиотеки `pan_lib_n1_day`: камера кадра стоит в точке VP-LIB-1, вид
  повёрнут без искажений. Лампы погашены (темнее), свет из окна и тень Иды перенесены из каркаса (переосвещение по
  яркости каркаса). Ида за столиком — каркас, как спрайт `ida_lib@VP-LIB-1` (люди потом для всей игры).
  Проба столика у окна по старому каркасу (стр. 1) не пошла в кадр: в a6598f6 Иду посадили за стол.
- `cu_work_cabinet` — по панораме `pan_work_n1_day` художника 1: панорама разнесена по геометрии каркаса в камеру
  крупного плана, затем Kontext «чистое фото» (стр. 3), автомат — из второго прохода (стр. 4, лишний профиль убран).
  Шкаф 6 × 4, все 24 ручки одинаковые синие (одна ручка вклеена во все ящики), надписей нет. Рамка колец справа у
  шкафа на панораме не нарисована — на крупном плане её тоже нет (кольца рисует экран загадки).
- `cu_work_lighttable` — flux по контурам каркаса (стр. 7): матовое стекло в дубовой раме, два латунных зажима, доски.
  Стекло на месте каркасного — заплатка `lighttable_sheets` ложится как была (проверено наложением).

## Что не сделано (нужен баланс fal)

- `pan_ida_1_day` и её крупные планы `cu_ida_*`, заплатки `idadoor_open`, `ida_table_filled`.
  Найден способ: комната Иды — точное зеркало комнаты доктора (x → −x, тот же глаз), поэтому основа панорамы —
  отражённая `pan_doc_n1_day` с перекрашенными обоями (`scratchpad z6/mirbase.py`): стены, панели, пол, ковёр, дверь,
  умывальник, люстра совпадают с каркасом Иды. Осталось: убрать мебель доктора (пустая комната), написать мебель Иды
  и окно — крупные планы по каркасу, затем их пиксели обратно в панораму по геометрии (тогда крупные планы и
  панорама совпадают). Пробы одной картиной (стр. 8, 9, 27) и Kontext по видам (стр. 11–26) не годятся: мебель
  современная, вешалка стала манекеном, окно — витражом.

## Раунд 2 (18.12): комната Иды, дневные крупные планы лабиринта (лимит $8)

Траты: строки 29–60 журнала, **$2.686** по журналу (итог журнала $4.271). Отказов и повторов из-за сбоев не было;
каждый вызов в журнале, включая отброшенные пробы (стр. 52 — кровать flux, отброшена). Баланс fal отсюда не
проверить: api.fal.ai и rest.alpha.fal.ai закрыты прокси (403). Поэтому `fal_z6.py` теперь пишет в журнал заголовок
ответа `X-Fal-Billable-Units`: Kontext — 1 единица, flux-general 1600×720 / 1152² — 2 единицы, 1024² — 1. Цены в
журнале взяты с запасом (flux-general вид $0.130, крупный план $0.086, Kontext $0.040, ESRGAN $0.010).

- `cu_work_cabinet` — сверен с обновлённой `pan_work_n1_day` (0327e6d): панорама изменилась только выше 36° (стена
  и потолок), в кадре шкафа разница в среднем 0,4 уровня — крупный план не менялся.
- Дневные крупные планы лабиринта `cu_maze_dial_day`, `cu_maze_statues_day`, `cu_maze_chapel_day` (стр. 29–41):
  вид из новой дневной панорамы (ESRGAN ×4 по кусочку), затем Kontext / flux по контурам. Точки слоёв не двигались:
  медальон статуи (Hough: 755,5; 638,5, r 28), замок часовни (≈ 801; 423), отверстия циферблата на кольце (ошибка
  подгонки 6,8 px). Листы: `docs/art/zone6/maze_day_cu_before_after.jpg`.
- `pan_ida_1_day` (стр. 42–53): основа — отражённая комната доктора (`mirbase.py`), окно перенесено по стене
  (`emptyroom.py`), кровать и тумбочка сдвинуты в 3D на места каркаса (`movebed.py`), дыры заполнены клоном обоев и
  досок пола (`fillholes.py`, `floorfix.py`); вещи Иды — flux по видам из глаза с глубиной и слабыми контурами
  (`idapaint.py`, `idagen.py`: вид A — тумбочка, B — стол, комод, фонарь, C/C2 — шкатулка и вешалка, D — убран
  столик доктора), плед на кровати — Kontext. `pano_qa --zone 6` — ГОДНО (5 принятых мест: люстра ×2, подушка,
  молдинги панелей ×2).
- Шесть крупных планов `cu_ida_*` (стр. 54–60): панорама разнесена в камеру крупного плана (`fsplat.py`), в дырах —
  каркас, затем flux по контурам каркаса (`cupaint6.py`, сила 0,85). Все зоны касания на своих предметах (проверено
  наложением `cu_zones.yaml`); на окне листы Иды ложатся на нижние стёкла. На столе (`cu_ida_table`) Kontext убрал
  выдуманные надписи, сетку сводной таблицы дорисовал скрипт (пустая, 10 строк × 4 столбца). На `cu_ida_desk` та же
  пустая сетка вместо «рукописи» в тетради.
- Заплатки (`idatable_patch.py`, `idatable_pano.py`, `idadoor.py`, без fal):
  - `ida_table_filled_at_cu_ida_desk` — в клетках сетки бледные полоски; рамка слоя та же.
  - `ida_table_filled_at_VP-IDA-1` — на панораме на месте тетради была зелёная книга; рамка слоя (по каркасу) выше
    нарисованной столешницы, поэтому тетрадь положена на книгу у лампы (лист с линейками), полоски — в слое.
  - `idadoor_open_at_VP-GAL-1` — полотно двери галереи (пиксели панорамы первого художника) развёрнуто внутрь, как в
    каркасе: щель слева и сверху, в ней — комната Иды (вид с её панорамы, тёплый свет). Панорама галереи не тронута.
- `protected.txt`: строки `pan_ida_1_day` и шести `cu_ida_*` сняты.
- Листы: `docs/art/zone6/ida_pano_before_after.jpg`, `ida_cu_before_after.jpg`, `ida_patches.jpg`.

Слабые места: на панораме над старым местом окна и кровати обои чуть пятнистые; фото на тумбочке на панораме —
лицо женщины (на крупном плане — мужчина за верстаком, как в тексте); низ вешалки — тёмное пальто доктора; люстра
ярче, чем «слабый абажур» из текста. Тетрадь на панораме мала (≈2°) и стоит на книге, а не на столешнице.
