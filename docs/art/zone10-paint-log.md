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
