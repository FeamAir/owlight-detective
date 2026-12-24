# Зона 8 — журнал росписи

План и оценка: `docs/art/zone8-paint-plan.md`. Запросы fal — только через прокси `queue.fal.run` (ключ подставляет прокси),
в промптах нет названий игры, компании и персонажей. Каждый запрос, и неудачный, — строка таблицы своего раздела;
цена — оценка до запроса (с запасом), в последнем столбце — `X-Fal-Billable-Units` из ответа.
Каждый художник пишет только в свой раздел.

## Художник 1: панорамы pan_sec_1_eve, pan_mus_1_eve и вечерние слои eve_* (лимит $10)

(раздел художника 1)

## Художник 2: крупные планы, иконки, слои состояний (лимит $8)

### Траты

<!-- second artist fal rows -->
| # | Время (UTC) | Модель | Что | Шт. | $ | Итого $ | Итог |
|---|---|---|---|---|---|---|---|
| 1 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | cu_sec_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.040 | ok → cu_sec_desk_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 2 | 12-24 02:10 | `fal-ai/flux-general/image-to-image` | cu_sec_desk: flux i2i по Kontext | 1 | 0.086 | 0.126 | ok → cu_sec_desk_i1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 3 | 12-24 02:11 | `fal-ai/flux-general/image-to-image` | cu_sec_desk: flux i2i 0.8 по Kontext | 1 | 0.086 | 0.212 | ok → cu_sec_desk_i2/ (1 файл.) [X-Fal-Billable-Units=2] |
| 4 | 12-24 02:11 | `fal-ai/flux-general/image-to-image` | cu_sec_desk: flux i2i 0.7 по Kontext | 1 | 0.086 | 0.298 | ok → cu_sec_desk_i3/ (1 файл.) [X-Fal-Billable-Units=2] |
| 5 | 12-24 02:11 | `fal-ai/flux-pro/kontext` | cu_sec_desk: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.338 | ok → cu_sec_desk_k2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 6 | 12-24 02:12 | `fal-ai/flux-general/image-to-image` | cu_sec_desk: flux i2i 0.62 по Kontext k2 | 1 | 0.086 | 0.424 | ok → cu_sec_desk_i4/ (1 файл.) [X-Fal-Billable-Units=2] |
| 7 | 12-24 02:12 | `fal-ai/flux-pro/kontext/multi` | cu_sec_desk: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.464 | ok → cu_sec_desk_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 8 | 12-24 02:13 | `fal-ai/flux-general/inpainting` | cu_sec_desk: inpaint ежедневник, лишние камни | 1 | 0.086 | 0.550 | ok → cu_sec_desk_p1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 9 | 12-24 02:16 | `fal-ai/flux-pro/kontext/multi` | cu_midnight_reading: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.590 | ok → cu_midnight_reading_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 10 | 12-24 02:17 | `fal-ai/flux-pro/kontext/multi` | cu_midnight_reading: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.630 | ok → cu_midnight_reading_m2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 11 | 12-24 02:17 | `fal-ai/flux-pro/kontext/multi` | cu_sec_safe: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.670 | ok → cu_sec_safe_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 12 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_sec_carbon: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.710 | ok → cu_sec_carbon_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 13 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_sec_phone: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.750 | ok → cu_sec_phone_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 14 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_sec_schedule: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.790 | ok → cu_sec_schedule_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 15 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_mus_boxes: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.830 | ok → cu_mus_boxes_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 16 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_mus_phono: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.870 | ok → cu_mus_phono_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 17 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_mus_box_bottom: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.910 | ok → cu_mus_box_bottom_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 18 | 12-24 02:18 | `fal-ai/flux-pro/kontext/multi` | cu_mus_pianola: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.950 | ok → cu_mus_pianola_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 19 | 12-24 02:19 | `fal-ai/flux-pro/kontext` | cu_mus_boxes: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.990 | ok → cu_mus_boxes_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 20 | 12-24 02:19 | `fal-ai/flux-pro/kontext` | cu_mus_box_bottom: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.030 | ok → cu_mus_box_bottom_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 21 | 12-24 02:19 | `fal-ai/flux-pro/kontext` | cu_mus_phono: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.070 | ok → cu_mus_phono_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 22 | 12-24 02:21 | `fal-ai/flux-general/image-to-image` | cu_mus_phono: flux i2i 0.6 по Kontext | 1 | 0.086 | 1.156 | ok → cu_mus_phono_i1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 23 | 12-24 02:21 | `fal-ai/flux-general/image-to-image` | cu_mus_boxes: flux i2i 0.55 по Kontext | 1 | 0.086 | 1.242 | ok → cu_mus_boxes_i1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 24 | 12-24 02:22 | `fal-ai/flux-general/inpainting` | фигурка/деталь dancer (inpaint кусочка 768) | 1 | 0.050 | 1.292 | ok → fig_dancer/ (1 файл.) [X-Fal-Billable-Units=1] |
| 25 | 12-24 02:23 | `fal-ai/flux-general/inpainting` | фигурка/деталь owl (inpaint кусочка 768) | 1 | 0.050 | 1.342 | ok → fig_owl/ (1 файл.) [X-Fal-Billable-Units=1] |
| 26 | 12-24 02:23 | `fal-ai/flux-general/inpainting` | фигурка/деталь carousel (inpaint кусочка 768) | 1 | 0.050 | 1.392 | ok → fig_carousel/ (1 файл.) [X-Fal-Billable-Units=1] |
| 27 | 12-24 02:23 | `fal-ai/flux-general/inpainting` | фигурка/деталь bird (inpaint кусочка 768) | 1 | 0.050 | 1.442 | ok → fig_bird/ (1 файл.) [X-Fal-Billable-Units=1] |
| 28 | 12-24 02:27 | `fal-ai/flux-general/inpainting` | фигурка/деталь carbon_cal (inpaint кусочка 768) | 1 | 0.050 | 1.492 | ok → fig_carbon_cal/ (1 файл.) [X-Fal-Billable-Units=1] |
| 29 | 12-24 02:32 | `fal-ai/flux-pro/kontext` | иконка item_key_plate: рендер → фото (Kontext) | 1 | 0.040 | 1.532 | ok → icon_item_key_plate_3/ (1 файл.) [X-Fal-Billable-Units=1] |
| 30 | 12-24 02:32 | `fal-ai/flux-pro/kontext` | иконка item_nursery_key: рендер → фото (Kontext) | 1 | 0.040 | 1.572 | ok → icon_item_nursery_key_3/ (1 файл.) [X-Fal-Billable-Units=1] |
| 31 | 12-24 02:32 | `fal-ai/birefnet/v2` | иконка item_key_plate: вырезка фона (BiRefNet) | 1 | 0.002 | 1.574 | ok → matte/ (1 файл.) |
| 32 | 12-24 02:32 | `fal-ai/birefnet/v2` | иконка item_nursery_key: вырезка фона (BiRefNet) | 1 | 0.002 | 1.576 | ok → matte/ (1 файл.) |

### Крупные планы (блок 2) — 24.12

Способ: Kontext multi «каркас + образец» (образец — уже расписанный кадр: для кабинета секретаря — свой готовый `cu_sec_desk`,
для «Полночи» — `cu_study_midnight` зоны 2, для телефона — `cu_hall_phone`) или Kontext по каркасу и проход flux image-to-image
(сила 0.55–0.62, контуры каркаса 0.6); дальше руками (`art_src/painted/z8b`): лишнее убрано, надписи моделей сняты, места значений
чистые. Вечер: тон темнее дня, тёплый (средняя яркость 31–46 из 255, у стола под лампой выше).
- **cu_sec_desk** — стол секретаря: перекидной календарь на подставке (пустая сетка 6×7 и полоса шапки, без чисел), раскрытый
  ежедневник (чистые линованные страницы, лента), стопка под пресс-папье, лампа с зелёным стеклом, стакан чая, шторы задёрнуты.
- **cu_sec_carbon** — сукно под лампой сверху, **без копирки**; календаря в кадре нет (иначе второй календарь без точек), на
  странице ежедневника только линейки.
- **cu_sec_schedule** — расписание в рамке: 7 пустых строк, без текста.
- **cu_sec_phone** — настенный телефон: два звонка, трубка, табличка пустая, окошко счётчика тёмное (цифры — слой).
- **cu_sec_safe** — сейф на тумбе: **5** колец (модель дала 6, одно снято, ряд выровнен над пластиной), пустая пластина.
- **cu_midnight_reading** — «Полночь» на три четверти сзади, кольцо опущено, ставни за стеклянной дверью.
- **cu_mus_phono** — шкаф-барабан с окошком (торцы трёх коробок), 4 кольца селектора (подписи модели сняты), рычаг сбоку,
  фонограф с рупором сверху, коробка валика.
- **cu_mus_pianola** — окно ролика (пустое), 5 цветных молоточков (красный исправлен руками), клавиатура, ящичек без скважины.
- **cu_mus_boxes** — витрина, 6 шкатулок: верх — танцовщица на одной ноге, мельница с решётчатыми крыльями крестом, кораблик с
  парусом; низ — карусель с лошадками, птица в полёте с раскрытыми крыльями, сова сидит со сложенными крыльями (4 фигурки
  перерисованы точечным inpaint, фон под ними — чистая ткань). Табличка пустая.
- **cu_mus_box_bottom** — шкатулка с совой на крышке крупно (как в каркасе).

Отброшено: flux 0.8 по столу (сдвинул предметы), inpaint ежедневника (придумал доску с символами), Kontext multi для фонографа,
витрины и шкатулки (сменил кадр), inpaint календаря на копирке (вставил бирюзовую ткань — снято руками).

### Иконки (блок 3) — 24.12

Способ зоны 1: рендер иконки на сером → Kontext «рендер → студийное фото» → BiRefNet (вырезка) → `art_src/painted/items/`,
`icon_finish.py` (тень, без обводки), `render_icons.sh --stamp`. Скрипт — `z8b/icon8.py`.
- **item_key_plate** — плоская латунная пластина с язычком и квадратными зубцами (та же, что войдёт в скважину смежной двери).
- **item_nursery_key** — старый кованый железный ключ: кольцо, тонкий стержень, плоская бородка с вырезом.
