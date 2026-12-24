# Зона 10 — журнал росписи (художник 2)

План: `docs/art/zone10-paint-plan.md`. Лимит fal — $6 (координатор, 24.12). Все запросы через прокси `queue.fal.run`,
в журнал пишет `game/art_src/painted/z10/fal_z10.py` (отказывает, если итог перейдёт лимит).

## Художник 2: панорамы, крупные планы, слои, иконки (лимит $6)

### Траты

<!-- second artist fal rows -->
| # | Время (UTC) | Модель | Что | Шт. | $ | Итого $ | Итог |
|---|---|---|---|---|---|---|---|
| 1 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 135_0_90 | 1 | 0.040 | 0.040 | ok → K_135_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 2 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 45_0_90 | 1 | 0.040 | 0.080 | ok → K_45_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 3 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 225_0_90 | 1 | 0.040 | 0.120 | ok → K_225_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 4 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 90_0_90 | 1 | 0.040 | 0.160 | ok → K_90_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 5 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 180_0_90 | 1 | 0.040 | 0.200 | ok → K_180_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 6 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 0_0_90 | 1 | 0.040 | 0.240 | ok → K_0_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 7 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 90_m50_90 | 1 | 0.040 | 0.280 | ok → K_90_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 8 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 270_0_90 | 1 | 0.040 | 0.320 | ok → K_270_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 9 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 315_0_90 | 1 | 0.040 | 0.360 | ok → K_315_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 10 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 180_m50_90 | 1 | 0.040 | 0.400 | ok → K_180_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 11 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 0_m50_90 | 1 | 0.040 | 0.440 | ok → K_0_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 12 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 270_m50_90 | 1 | 0.040 | 0.480 | ok → K_270_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 13 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 0_m89_110 | 1 | 0.040 | 0.520 | ok → K_0_m89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 14 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 0_50_90 | 1 | 0.040 | 0.560 | ok → K_0_50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 15 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 270_50_90 | 1 | 0.040 | 0.600 | ok → K_270_50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 16 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 90_50_90 | 1 | 0.040 | 0.640 | ok → K_90_50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 17 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 180_50_90 | 1 | 0.040 | 0.680 | ok → K_180_50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 18 | 12-24 09:30 | `fal-ai/flux-pro/kontext` | pan_cel_1 вид 0_89_110 | 1 | 0.040 | 0.720 | ok → K_0_89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 19 | 12-24 09:31 | `fal-ai/flux-pro/kontext` | pan_cel_1: широкий вид 0_m5_110 | 1 | 0.040 | 0.760 | ok → K_0_m5_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 20 | 12-24 09:31 | `fal-ai/flux-pro/kontext` | pan_cel_1: широкий вид 90_m5_110 | 1 | 0.040 | 0.800 | ok → K_90_m5_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 21 | 12-24 09:32 | `fal-ai/flux-pro/kontext` | cu_cel_gauges: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.840 | ok → cu_cel_gauges_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 22 | 12-24 09:32 | `fal-ai/flux-pro/kontext` | cu_boil_panel: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.880 | ok → cu_boil_panel_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 23 | 12-24 09:32 | `fal-ai/flux-pro/kontext` | cu_cel_racks: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.920 | ok → cu_cel_racks_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 24 | 12-24 09:33 | `fal-ai/flux-pro/kontext` | cu_cel_rack: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.960 | ok → cu_cel_rack_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 25 | 12-24 09:33 | `fal-ai/flux-pro/kontext` | cu_cel_floor: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.000 | ok → cu_cel_floor_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 26 | 12-24 09:33 | `fal-ai/flux-pro/kontext` | cu_boil_pipes: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.040 | ok → cu_boil_pipes_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 27 | 12-24 09:34 | `fal-ai/flux-pro/kontext` | cu_boil_scheme: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.080 | ok → cu_boil_scheme_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 28 | 12-24 09:34 | `fal-ai/flux-pro/kontext` | cu_boil_firebox: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.120 | ok → cu_boil_firebox_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 29 | 12-24 09:34 | `fal-ai/flux-pro/kontext` | cu_pass_threshold_w: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.160 | ok → cu_pass_threshold_w_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 30 | 12-24 09:34 | `fal-ai/flux-pro/kontext` | cu_pass_threshold_e: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.200 | ok → cu_pass_threshold_e_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 31 | 12-24 09:35 | `fal-ai/flux-pro/kontext` | cu_kit_laundry: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.240 | ok → cu_kit_laundry_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 32 | 12-24 09:35 | `fal-ai/flux-pro/kontext` | cu_kit_pantry: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.280 | ok → cu_kit_pantry_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 33 | 12-24 09:36 | `fal-ai/flux-pro/kontext` | cu_study_bookcase: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.320 | ok → cu_study_bookcase_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 34 | 12-24 09:36 | `fal-ai/flux-pro/kontext` | cu_study_bookcase_open: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.360 | ok → cu_study_bookcase_open_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 35 | 12-24 09:39 | `fal-ai/flux-pro/kontext` | иконка item_feather2: рендер → фото (Kontext) | 1 | 0.040 | 1.400 | ok → icon_item_feather2_5/ (1 файл.) [X-Fal-Billable-Units=1] |
| 36 | 12-24 09:39 | `fal-ai/birefnet/v2` | иконка item_feather2: вырезка фона (BiRefNet) | 1 | 0.002 | 1.402 | ok → matte/ (1 файл.) |
| 37 | 12-24 09:39 | `fal-ai/flux-pro/kontext` | иконка item_owlpath: рендер → фото (Kontext) | 1 | 0.040 | 1.442 | ok → icon_item_owlpath_5/ (1 файл.) [X-Fal-Billable-Units=1] |
| 38 | 12-24 09:40 | `fal-ai/birefnet/v2` | иконка item_owlpath: вырезка фона (BiRefNet) | 1 | 0.002 | 1.444 | ok → matte/ (1 файл.) |
| 39 | 12-24 09:42 | `fal-ai/flux-pro/kontext` | cu_cel_floor: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.484 | ok → cu_cel_floor_m2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 40 | 12-24 09:42 | `fal-ai/flux-pro/kontext` | cu_boil_pipes: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.524 | ok → cu_boil_pipes_m2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 41 | 12-24 09:43 | `fal-ai/flux-pro/kontext` | cu_boil_firebox: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.564 | ok → cu_boil_firebox_m2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 42 | 12-24 09:43 | `fal-ai/flux-pro/kontext` | cu_study_bookcase_open: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.604 | ok → cu_study_bookcase_open_m2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 43 | 12-24 09:49 | `fal-ai/flux-pro/kontext` | иконка item_cellar_key: рендер → фото (Kontext) | 1 | 0.040 | 1.644 | ok → icon_item_cellar_key_10401/ (1 файл.) [X-Fal-Billable-Units=1] |
| 44 | 12-24 09:49 | `fal-ai/birefnet/v2` | иконка item_cellar_key: вырезка фона (BiRefNet) | 1 | 0.002 | 1.646 | ok → matte/ (1 файл.) |
| 45 | 12-24 09:49 | `fal-ai/flux-pro/kontext` | иконка item_flour: рендер → фото (Kontext) | 1 | 0.040 | 1.686 | ok → icon_item_flour_10402/ (1 файл.) [X-Fal-Billable-Units=1] |
| 46 | 12-24 09:49 | `fal-ai/birefnet/v2` | иконка item_flour: вырезка фона (BiRefNet) | 1 | 0.002 | 1.688 | ok → matte/ (1 файл.) |

## Работа

### Иконки перьев F1–F6 и item_feather6_hard (24.12; задача B9 из slice-13-spec 14.3 / 18.3)

Знаки на лицевой стороне:

| Иконка | Перо | Знак |
|---|---|---|
| item_owlpath | F1 | Ключ |
| item_feather2 | F2 | Перо |
| item_feather3 | F3 | Шестерня |
| item_feather4 | F4 | Звезда |
| item_feather5 | F5 | Волна |
| item_feather6 | F6 | Луна |

Знаки взяты из библии (slice-13, «Части»). Форма — та же, что у движка (`SignDraw`, `sign_draw.gd`). Сами знаки не менялись, только линии толще, чтобы читались в инвентаре.

Как сделано (`z10/feathers10.py`):
1. Одно фото Kontext латунного пера (строки 35–36) идёт на F2–F6, отдельное фото бронзового — на F1 (строки 37–38).
2. В середине пера — гладкая круглая бляха, знак на ней вырезан глубоко: почти чёрное дно, светлая нижняя кромка.
3. Финиш — `icon_finish.finish` без обводки, потом `render_icons.sh --stamp`.

**`item_feather6_hard.png`** (новый файл, рядом с `item_feather6.png`) — то же перо F6, луна замазана графитово-чёрной блестящей смазкой (slice-10 5.4). Подключает программист 3, при отсутствии — обычное F6.

Не сделано по B9: обороты с циферблатной меткой (`back_mark`, слои test и release) и осмотр F1. Для них сначала нужен ответ из 18.3: что движок показывает по «Перевернуть».

### Крупные планы зоны 10 (14 штук)

Метод: Kontext по каркасу (кадр дополнен до 21:9, `cuk10.py`) → подгонка к каркасу `fitparts.py` (гомография + куски) → где ответ сдвинул вещи, правка руками или процедурная роспись по контурам каркаса.

| Крупный план | Как сделан |
|---|---|
| cu_cel_racks | ответ Kontext; лампа перенесена на место каркаса (`racks.py`); R1/R2/R3 одинаковые |
| cu_cel_rack, cu_boil_scheme, cu_pass_threshold_w/e, cu_kit_laundry, cu_kit_pantry, cu_study_bookcase | ответ Kontext, подогнан к каркасу |
| cu_cel_floor | вторая попытка, подогнана; дорожка в пыли и полоса — как в каркасе |
| cu_cel_gauges | ответ Kontext; циферблаты очищены (`blankdial.py`): цифры и стрелки рисует движок |
| cu_boil_panel | ответ Kontext; доска приведена к матовой латуни, ободья колёс сглажены (`panel.py`); зубцы и числа рисует экран |
| cu_boil_pipes | сетка 5 × 5 точно по каркасу: пластины и гнёзда из ответа, рама железная, кирпич процедурный (`pipes.py`, `brick.py`); Kontext дважды терял ряд гнёзд |
| cu_boil_firebox | процедурно по контурам каркаса (`firebox.py`): кирпич, цоколь, чугунный барабан с заклёпками, дверца топки, полоса огня; Kontext дважды двигал камеру |
| cu_study_bookcase_open | процедурно по контурам каркаса (`bookopen.py`): дубовая обшивка, ковёр, ёлочка паркета, проход с известью и досками, задняя стенка шкафа; Kontext дважды менял вид |

Листы до/после: `builds/zone10-paint/cu_before_after_1.jpg`, `_2.jpg` (локально).

### Иконки item_cellar_key, item_flour

`icon10.py`: Kontext по рендеру → BiRefNet → `icon_finish` без обводки. Ключ — кованое железо; мука — горсть на мятой бумаге.

### Панорамы pan_cel_1, pan_boil_1

Kontext перестраивал комнаты (строки 1–20), поэтому панорамы расписаны **в мировых координатах без fal**: `pano_paint.py` + `room_cel.py` / `room_boil.py` + материалы `wtex.py`. Каждый пиксель берёт свет каркаса (яркость к медиане своей поверхности) и материал в своей 3D-точке (карта геометрии `geo10.py`): кирпич, плиты, доски не «плывут» между видами. Объекты загадок (манометры, щит, распределитель, схема, трубка, сетка паропроводов, топка) остаются в рисунке каркаса с тоном — как на крупных планах; числа и зубцы рисует движок.

- Погреб: беленый кирпич стен и свода, побелка местами отошла, сырость понизу и пятна на южной стене, каменные плиты (дорожка в пыли и полоса у стеллажей — из света каркаса), три одинаковых дубовых стеллажа с тёмно-зелёными бутылками, дубовая лестница, дверь в котельную из досок с железными полосами, бочки; свет двух лампочек спадает к углам.
- Котельная: закопчённый красный кирпич, западная стена у ступеней — серая известь, потолок из закопчённых досок с балками, плиты с угольной пылью, кирпичный цоколь под чёрным чугунным котлом, оранжевый отсвет топки, лампа с абажуром.
- Проверка: обзор со всех сторон, потолок и пол (12 видов); `seam_check` — стык 0/360 чистый. `pano_qa.py --zone 10` не запускается: зоны 10 нет в `game/data/qa/pano_qa.yaml` (не мой файл).
- Листы: `builds/zone10-paint/pan_cel_1_before.jpg`, `_after.jpg`, `pan_boil_1_before.jpg`, `_after.jpg`.

### Блок 3 — слои зоны 10 (22 кадра, 12 слоёв), без fal

`layfix.py` «досветить или дорисовать»: по набору `render_patches.sh --kit` сравниваются два состояния каркаса. Где меняется только свет — расписанный кадр досвечивается отношением каркаса (B/A, размыто). Где меняется форма (новая вещь, проём, повёрнутый стеллаж) — каркас нового состояния в тоне расписанной комнаты (цвет по неизменным пикселям) с зерном дерева/железа; бледные бутылки каркаса — тёмно-зелёные.

- `bookcase_open` на VP-STUDY-1/2: расписанный шкаф переносится в новый поворот перспективным преобразованием по углам корпуса (`bookwarp.py`), книги остаются расписанными. На крупном плане `cu_study_bookcase_open` уже открытое состояние — слой равен рисунку.
- `pantry_morning` (cu_kit_pantry): после решения 90 на базовый крупный план дорисованы два круглых хлеба на нижней полке (`bread10.py`: форма и свет — из каркаса, корка процедурно, в тусклом свете кладовой, правый за косяком); это зоны 2–9. Слой зоны 10 — та же полка пустая, несколько крошек (спека 10, шаг 4). Лист: `builds/zone10-paint/pantry_bread_vs_morning.jpg`.
- `pantry_open` — оставлен слой раунда 12 зоны 2 (9613826).
- `clock_09`: стрелки на девять, старые стрелки убраны.
- Доработаны после решения 90:
  - `boilerdoor_open` (`boildoor10.py`): откосы, стены и свод прохода — известковая штукатурка с пятнами побелки погреба (отношение «рисунок/каркас» с восточной стены и свода, умноженное на свет открытого состояния), пол прохода — тон плит; кирпич котельной за проходом с зерном; плиты погреба перед дверью — расписанные, досвеченные отсветом.
  - `cellar_door_open` (`celdoor10.py`): открытая створка — сама расписанная дверь, повёрнутая по углам створки, в тени; за ней тёмная площадка (спека 10 v0.5 4.1: ступеней из кухни не видно) — старая побелка и стёртые дубовые доски в отсвете кухни, темнее под перемычкой и в дальнем углу.
  - Лист: `builds/zone10-paint/layers_j_refined.jpg`.
- Листы: `builds/zone10-paint/layers_*.jpg` (локально).

### pano_qa зоны 10
Запись `zone10` в `game/data/qa/pano_qa.yaml` (18 объектов, касание, плоскость). Итог ГОДНО: шов ΔL 1.4 / 1.0, все объекты и зоны касания проходят; принятых отклонений нет.

### Оборот пера
`featherback10.py` → `item_feather_back.png`: оборот пера с гравированным пустым циферблатом (кольцо, 12 рисок, ось, без стрелки). Стрелку по `back_mark` рисует движок: центр (154, 88), радиус кольца 26 px в иконке 256. Движку пока нечем: «Перевернуть» есть только у документов (`read_view.gd`), `item_inspect.gd` показывает одну картинку, `back_mark` нет в values.

### Шкаф кабинета
`bookopen.py` перекрашен по цветам pan_study_n1_day (штукатурка, панели, дуб, паркет, ковёр), `booktone.py` — закрытый шкаф теплее под комнату. Лист: `builds/zone10-paint/study_bookcase_vs_room.jpg`.
