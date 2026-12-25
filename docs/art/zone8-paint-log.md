# Зона 8 — журнал росписи

План и оценка: `docs/art/zone8-paint-plan.md`. Запросы fal — только через прокси `queue.fal.run` (ключ подставляет прокси),
в промптах нет названий игры, компании и персонажей. Каждый запрос, и неудачный, — строка таблицы своего раздела;
цена — оценка до запроса (с запасом), в последнем столбце — `X-Fal-Billable-Units` из ответа.
Каждый художник пишет только в свой раздел.

## Художник 1: панорамы pan_sec_1_eve, pan_mus_1_eve и вечерние слои eve_* (лимит $10)

Блоки 1 и 4 плана. Логгер запросов — `game/art_src/painted/z8/fal_z8.py`: пишет строки только в этот раздел.

**Итог: $3,56 из $10** (89 запросов Kontext по $0,04; неудачные тоже в таблице).
**Правки по QA r1 (строки 90–91, отдельный лимит $3): $0,17** (2 запроса inpaint).
**Три крупных плана под слои значений (строки 92–94, лимит $1): $0,26** (3 запроса inpaint). Всего у художника 1: $3,99.

### Правки по QA r1 (`docs/qa/zone8-paint-r1.md`), 24.12
- **С-1, потолок кабинета** (`pan_sec_1_eve`): гладкий светлый клин без фактуры, его пунктирная кромка и розовое пятно у карниза заменены той же штукатуркой, что вокруг; свет взят с потолка снаружи клина и сшит по краю (`z8/ceil8.py`, без запросов).
- **С-2, вид из салона в гостиную** (`pan_mus_1_eve`): в проёме — расписанная гостиная из её же панорамы с вечерними шторами (`eve_liv_1`, слои вклеены `z8/f2p8.py`), с вечерним тоном движка (`z8/door8.py --eve`). Глубины Godot нет (очередь блокировки сняла прогон по таймауту), поэтому гостиная взята как коробка каркаса: стены и потолок — из её панорамы; пол — заново (строка 91), потому что из её точки на полу у двери стоит кресло.
- **С-3, витрина** (`pan_mus_1_eve`): полки пустые — стекло, полка и дно витрины без шкатулок и фигурок (строка 90); табличка у витрины осталась.
- **С-4, пианола**: пять молоточков — одинаковые светлые войлочные квадраты, без цвета и формы.
- **С-5, сейф** (`pan_sec_1_eve`): на дверце нет колец — ровная сталь; ручка и латунная пластина остались.
- **Н-1** ваза у витрины убрана (штора продолжена). **Н-2** бра на две свечи над пианолой убрано. **Н-5** `sec_safe_open`: дверца теперь на петлях справа и открывается вправо, как на крупном плане. **Н-4** `nursdoor_unlocked`: железный ключ в скважине крупнее и светлее, его видно с VP-GAL-1. **Н-3** (стекло на кухне) — не трогал, по решению директора.
- Крупные планы (`cu_mus_boxes`, `cu_mus_pianola`, `cu_sec_safe`) не мои и не тронуты: на них фигурки, цветные молоточки и пять колец остались.

**Чистые места для движка (программисту 4).** Доли кадра панорамы u = x/4096 (0 = левый край, по часовой), v = y/2048 (0 = верх); рисовать по values поверх.
- Витрина, `pan_mus_1_eve` (VP-MUS-1): верхняя полка — u 0,2231…0,3042, v 0,5059…0,5488 (стоят на стекле, его кромка ≈ v 0,546); нижняя — u 0,2197…0,3047, v 0,5547…0,6045 (дно ≈ v 0,601). Табличка — u 0,216…0,231, v 0,587…0,602, её не закрывать.
- Молоточки пианолы, там же: центры (u; v) — 0,6846; 0,5981 · 0,7029; 0,6030 · 0,7231; 0,6064 · 0,7449; 0,6084 · 0,7668; 0,6089 (слева направо), каждый ≈ 0,0045 × 0,011.
- Кольца сейфа, `pan_sec_1_eve` (VP-SEC-1): u 0,9497…0,9563, v 0,5386…0,5474 (на дверце, левее середины). В кадре слоя `sec_safe_open` (716×444) это доли x 0,380…0,536, y 0,342…0,514 — но в открытом состоянии дверца распахнута, кольца не нужны.

### Крупные планы под слои значений (коммит P4 782d316), 25.12
По указанию директора художник 1 правит три крупных плана художника 2: кольца, молоточки и шкатулки теперь рисует движок по values (`ValueLayers8`).
- **cu_sec_safe**: пять латунных колец убраны, полоса дверцы — ровная сталь (по столбцам — переход от стали сверху к стали снизу плюс зерно дверцы выше; `z8/safe_cu8.py`, без запросов). Ручка (штырёк справа) и пластина не тронуты.
- **cu_mus_pianola**: пять цветных квадратов заменены пятью одинаковыми светлыми войлочными брусками без цвета и формы, на тех же местах (`ValueLayers8.HAMMERS`); старое дерево под ними переписано по строкам (`z8/pianola_cu8.py`, без запросов).
- **cu_mus_boxes**: все шесть шкатулок с фигурками убраны, полки пустые; стекло, стойки и табличка внизу слева остались. Ручная заливка шторой и полкой из промежутков (`z8/boxes_cu8.py`, маска `z8/boxes_cu8_mask.png`), затем мягкий inpaint 0,6 (строка 94). Строки 92–93 — неудачные пробы (контур маски проступил коробками), не использованы. Один лишний предмет справа на верхней полке, добавленный inpaint, стёрт вручную.
- **Места шкатулок на крупном плане** (доли кадра 1600×720: x, y центра шкатулки, радиус в долях высоты; низ шкатулки движка — на y + 0,55 r): верхняя полка — 0,275 / 0,425 / 0,575 / 0,725 при y 0,360, r 0,115; нижняя — 0,310 / 0,500 / 0,690 при y 0,717, r 0,111. Записаны в `game/art_src/value_points_zone8.gd` (`CU_CASE`) и, так как art_src не входит в сборку, теми же числами в `ValueLayers8.CASE`.

### QA r2, Н-r2-1 (`docs/qa/zone8-9-paint-r2.md`), 25.12
- **cu_mus_boxes**: тёмная ваза с прутьями слева от витрины убрана (на панораме её нет с правки Н-1): штора и рама витрины там вертикальные, столбцы дописаны сверху вниз (`z8/vase_cu8.py`, без запросов). Тёплое овальное пятно на шторе за верхней полкой (x ≈ 0,50, y ≈ 0,29) читалось как блик или подсказка — убрано. Полки и места шкатулок не менялись.

### Как сделано
**Блок 1 — две новые вечерние панорамы** (`pan_sec_1_eve`, `pan_mus_1_eve`; вся цепочка — `z8/chain8.sh`):
- Kontext по 13 видам каркаса с промптом «меняй только материалы, ничего не добавляй». Вариант «перерисуй как фото» выдумывал комнаты, поэтому от него отказались.
- Сборка с низкими частотами каркаса (`kview8.py`). Выдуманное — бра и открытое окно — вырезано прямоугольниками.
- Ровный свет стен, потолка и пола: `lowfix8.py`.
- Предметы — каждый в своём контуре каркаса (`objfix8.py`).
- Места значений вычищены до ровной поверхности (`plain8.py`): лист календаря, ежедневник, пластины сейфа и телефона, метка коробки.
- В кабинете: расписание по линейке (`sched8.py`); ворс ковра, доски и штукатурка в мировых координатах (`texture8.py`).
- В салоне:
  - ковёр, паркет и потолок по лучу на плоскость (`proc8.py`);
  - внутренность раструба (`horn8.py`);
  - ящичек пианолы в контуре (`drawer8.py`).
- Проверка панорам зоны 8 (`pano_qa.py --zone 8`) — ГОДНО. Принятые места:
  - витрина: фигурки за стеклом;
  - кронштейн пианолы;
  - ящичек пианолы: сдвиг 3° к клавишам.

**Блок 4 — вечерние слои `eve_*`** (10 панорам, 15 картинок):
- Kontext по одному виду окна (`kwin8.py run`): «задёрни шторы, остальное не трогай».
- В слой идёт только то, что изменилось внутри прямоугольника вокруг окна (`kwin8.py layer`). Поэтому сова, стул, лампа и рамка `HS-LIV-FRAME` остаются из росписи.
- Камера слоя — тот же вид, обрезка задаётся `cam.rect`.
- Не вышло у Kontext, сделано иначе:
  - окно Жюля: Kontext повторно делал «ночное стекло», поэтому штора нарисована по стеклу (`kwin8.py cloth`);
  - солнечное пятно на полу гостиной снято (`kwin8.py unsun`, второй кадр `eve_liv_1`).
- Рисовать шторы по стеклу каркаса (`eve8.py`) не годится: окна росписи шире и ниже каркасных. Это проверено на кабинете и на комнате Жюля.
- Ореолы ламп не рисовал: тон движка сохраняет лампы сам.
- Показ: вход зоны 8 — до утра зоны 10, вся зона 9 тоже вечер (spec 9 4.4). Проверки: `zone8_data.evening_faults` и `test_zone8_solvers.py Evening`.
- Предпросмотр с тоном движка — `z8/eveprev.py`, листы «было / стало» — `builds/zone8-paint/` (локально).

Остаётся:
- на кухне под опущенными рулонами видна узкая полоса стекла за горшками;
- реплика `DLG-CORR-002` («В окне — башня…») в зонах 8–9 спорит с задёрнутой шторой — решать ЛД.

### Траты

| # | Время (UTC) | Модель | Что | Шт. | $ | Итого $ | Итог |
|---|---|---|---|---|---|---|---|
| 1 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 180_0_90 | 1 | 0.040 | 0.040 | ok → K_180_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 2 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 225_0_90 | 1 | 0.040 | 0.080 | ok → K_225_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 3 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 135_0_90 | 1 | 0.040 | 0.120 | ok → K_135_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 4 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 90_0_90 | 1 | 0.040 | 0.160 | ok → K_90_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 5 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 0_0_90 | 1 | 0.040 | 0.200 | ok → K_0_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 6 | 12-24 02:08 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 45_0_90 | 1 | 0.040 | 0.240 | ok → K_45_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 7 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 315_0_90 | 1 | 0.040 | 0.280 | ok → K_315_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 8 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 270_0_90 | 1 | 0.040 | 0.320 | ok → K_270_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 9 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 0_m50_90 | 1 | 0.040 | 0.360 | ok → K_0_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 10 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 90_m50_90 | 1 | 0.040 | 0.400 | ok → K_90_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 11 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 180_m50_90 | 1 | 0.040 | 0.440 | ok → K_180_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 12 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 270_m50_90 | 1 | 0.040 | 0.480 | ok → K_270_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 13 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 0_89_110 | 1 | 0.040 | 0.520 | ok → K_0_89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 14 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext материалы вид 0_m89_110 | 1 | 0.040 | 0.560 | ok → K_0_m89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 15 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы (проба) вид 270_0_90 | 1 | 0.040 | 0.600 | ok → K_270_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 16 | 12-24 02:09 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы (проба) вид 135_0_90 | 1 | 0.040 | 0.640 | ok → K_135_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 17 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 135_0_90 | 1 | 0.040 | 0.680 | ok → K_135_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 18 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 225_0_90 | 1 | 0.040 | 0.720 | ok → K_225_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 19 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 45_0_90 | 1 | 0.040 | 0.760 | ok → K_45_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 20 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 90_0_90 | 1 | 0.040 | 0.800 | ok → K_90_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 21 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 180_0_90 | 1 | 0.040 | 0.840 | ok → K_180_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 22 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 0_0_90 | 1 | 0.040 | 0.880 | ok → K_0_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 23 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 270_0_90 | 1 | 0.040 | 0.920 | ok → K_270_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 24 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 315_0_90 | 1 | 0.040 | 0.960 | ok → K_315_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 25 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 90_m50_90 | 1 | 0.040 | 1.000 | ok → K_90_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 26 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 180_m50_90 | 1 | 0.040 | 1.040 | ok → K_180_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 27 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 270_m50_90 | 1 | 0.040 | 1.080 | ok → K_270_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 28 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 0_m50_90 | 1 | 0.040 | 1.120 | ok → K_0_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 29 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 0_89_110 | 1 | 0.040 | 1.160 | ok → K_0_89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 30 | 12-24 02:10 | `fal-ai/flux-pro/kontext` | SEC-1 Kontext только материалы вид 0_m89_110 | 1 | 0.040 | 1.200 | ok → K_0_m89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 31 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 45_0_90 | 1 | 0.040 | 1.240 | ok → K_45_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 32 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 0_0_90 | 1 | 0.040 | 1.280 | ok → K_0_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 33 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 135_0_90 | 1 | 0.040 | 1.320 | ok → K_135_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 34 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 90_0_90 | 1 | 0.040 | 1.360 | ok → K_90_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 35 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 225_0_90 | 1 | 0.040 | 1.400 | ok → K_225_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 36 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 180_0_90 | 1 | 0.040 | 1.440 | ok → K_180_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 37 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 270_0_90 | 1 | 0.040 | 1.480 | ok → K_270_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 38 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 180_m50_90 | 1 | 0.040 | 1.520 | ok → K_180_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 39 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 270_m50_90 | 1 | 0.040 | 1.560 | ok → K_270_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 40 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 0_m50_90 | 1 | 0.040 | 1.600 | ok → K_0_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 41 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 90_m50_90 | 1 | 0.040 | 1.640 | ok → K_90_m50_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 42 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 315_0_90 | 1 | 0.040 | 1.680 | ok → K_315_0_90/ (1 файл.) [X-Fal-Billable-Units=1] |
| 43 | 12-24 02:13 | `fal-ai/flux-pro/kontext` | MUS-1 Kontext только материалы вид 0_m89_110 | 1 | 0.040 | 1.720 | ok → K_0_m89_110/ (1 файл.) [X-Fal-Billable-Units=1] |
| 44 | 12-24 02:41 | `fal-ai/flux-pro/kontext` | eve_corr_1 проба: шторы задёрнуты (Kontext) | 1 | 0.040 | 1.760 | ok → evt/ (1 файл.) [X-Fal-Billable-Units=1] |
| 45 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_curtain (Kontext по каркасу) | 1 | 0.040 | 1.800 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 46 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_led (Kontext по каркасу) | 1 | 0.040 | 1.840 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 47 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_basket (Kontext по каркасу) | 1 | 0.040 | 1.880 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 48 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_desk (Kontext по каркасу) | 1 | 0.040 | 1.920 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 49 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_cab (Kontext по каркасу) | 1 | 0.040 | 1.960 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 50 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_phone (Kontext по каркасу) | 1 | 0.040 | 2.000 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 51 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_sched (Kontext по каркасу) | 1 | 0.040 | 2.040 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 52 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_safe (Kontext по каркасу) | 1 | 0.040 | 2.080 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 53 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_corr (Kontext по каркасу) | 1 | 0.040 | 2.120 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 54 | 12-24 03:11 | `fal-ai/flux-pro/kontext` | предмет s_study (Kontext по каркасу) | 1 | 0.040 | 2.160 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 55 | 12-24 03:13 | `fal-ai/flux-pro/kontext` | предмет s_chair (Kontext по каркасу) | 1 | 0.040 | 2.200 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 56 | 12-24 03:13 | `fal-ai/flux-pro/kontext` | предмет s_coat (Kontext по каркасу) | 1 | 0.040 | 2.240 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 57 | 12-24 03:22 | `fal-ai/flux-pro/kontext` | предмет m_case (Kontext по каркасу) | 1 | 0.040 | 2.280 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 58 | 12-24 03:22 | `fal-ai/flux-pro/kontext` | предмет m_pianola (Kontext по каркасу) | 1 | 0.040 | 2.320 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 59 | 12-24 03:22 | `fal-ai/flux-pro/kontext` | предмет m_phono (Kontext по каркасу) | 1 | 0.040 | 2.360 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 60 | 12-24 03:22 | `fal-ai/flux-pro/kontext` | предмет m_door (Kontext по каркасу) | 1 | 0.040 | 2.400 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 61 | 12-24 03:23 | `fal-ai/flux-pro/kontext` | предмет m_sconce (Kontext по каркасу) | 1 | 0.040 | 2.440 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 62 | 12-24 03:23 | `fal-ai/flux-pro/kontext` | предмет m_lamp1 (Kontext по каркасу) | 1 | 0.040 | 2.480 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 63 | 12-24 03:23 | `fal-ai/flux-pro/kontext` | предмет m_stand (Kontext по каркасу) | 1 | 0.040 | 2.520 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 64 | 12-24 03:23 | `fal-ai/flux-pro/kontext` | предмет m_lamp2 (Kontext по каркасу) | 1 | 0.040 | 2.560 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 65 | 12-24 04:06 | `fal-ai/flux-pro/kontext` | шторы k_st1 (Kontext, один вид окна) | 1 | 0.040 | 2.600 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 66 | 12-24 04:07 | `fal-ai/flux-pro/kontext` | шторы k_din (Kontext, один вид окна) | 1 | 0.040 | 2.640 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 67 | 12-24 04:07 | `fal-ai/flux-pro/kontext` | шторы k_hall_a (Kontext, один вид окна) | 1 | 0.040 | 2.680 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 68 | 12-24 04:08 | `fal-ai/flux-pro/kontext` | шторы k_hall_b (Kontext, один вид окна) | 1 | 0.040 | 2.720 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 69 | 12-24 04:08 | `fal-ai/flux-pro/kontext` | шторы k_hall_c (Kontext, один вид окна) | 1 | 0.040 | 2.760 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 70 | 12-24 04:08 | `fal-ai/flux-pro/kontext` | шторы k_corr (Kontext, один вид окна) | 1 | 0.040 | 2.800 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 71 | 12-24 04:08 | `fal-ai/flux-pro/kontext` | шторы k_st1b (Kontext, один вид окна) | 1 | 0.040 | 2.840 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 72 | 12-24 04:08 | `fal-ai/flux-pro/kontext` | шторы k_st2 (Kontext, один вид окна) | 1 | 0.040 | 2.880 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 73 | 12-24 04:08 | `fal-ai/flux-pro/kontext` | шторы k_liv (Kontext, один вид окна) | 1 | 0.040 | 2.920 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 74 | 12-24 04:09 | `fal-ai/flux-pro/kontext` | шторы k_lib_a (Kontext, один вид окна) | 1 | 0.040 | 2.960 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 75 | 12-24 04:09 | `fal-ai/flux-pro/kontext` | шторы k_lib_b (Kontext, один вид окна) | 1 | 0.040 | 3.000 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 76 | 12-24 04:09 | `fal-ai/flux-pro/kontext` | шторы k_gal (Kontext, один вид окна) | 1 | 0.040 | 3.040 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 77 | 12-24 04:09 | `fal-ai/flux-pro/kontext` | шторы k_kit (Kontext, один вид окна) | 1 | 0.040 | 3.080 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 78 | 12-24 04:09 | `fal-ai/flux-pro/kontext` | шторы k_jul (Kontext, один вид окна) | 1 | 0.040 | 3.120 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 79 | 12-24 04:10 | `fal-ai/flux-pro/kontext` | шторы k_din2 (Kontext, один вид окна) | 1 | 0.040 | 3.160 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 80 | 12-24 04:10 | `fal-ai/flux-pro/kontext` | шторы k_st22 (Kontext, один вид окна) | 1 | 0.040 | 3.200 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 81 | 12-24 04:10 | `fal-ai/flux-pro/kontext` | шторы k_jul2 (Kontext, один вид окна) | 1 | 0.040 | 3.240 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 82 | 12-24 04:10 | `fal-ai/flux-pro/kontext` | шторы k_gal2 (Kontext, один вид окна) | 1 | 0.040 | 3.280 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 83 | 12-24 04:11 | `fal-ai/flux-pro/kontext` | шторы k_kit2 (Kontext, один вид окна) | 1 | 0.040 | 3.320 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 84 | 12-24 04:11 | `fal-ai/flux-pro/kontext` | шторы k_st23 (Kontext, один вид окна) | 1 | 0.040 | 3.360 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 85 | 12-24 04:11 | `fal-ai/flux-pro/kontext` | шторы k_gal3 (Kontext, один вид окна) | 1 | 0.040 | 3.400 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 86 | 12-24 04:12 | `fal-ai/flux-pro/kontext` | шторы k_jul3 (Kontext, один вид окна) | 1 | 0.040 | 3.440 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 87 | 12-24 04:12 | `fal-ai/flux-pro/kontext` | шторы k_kit3 (Kontext, один вид окна) | 1 | 0.040 | 3.480 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 88 | 12-24 04:14 | `fal-ai/flux-pro/kontext` | шторы k_st24 (Kontext, один вид окна) | 1 | 0.040 | 3.520 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 89 | 12-24 04:19 | `fal-ai/flux-pro/kontext` | шторы k_jul4 (Kontext, один вид окна) | 1 | 0.040 | 3.560 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 90 | 12-24 19:02 | `fal-ai/flux-general/inpainting` | pan_mus_1_eve: витрина пустая (С-3, inpaint) | 1 | 0.086 | 3.646 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 91 | 12-24 20:06 | `fal-ai/flux-general/inpainting` | pan_mus_1_eve: пол гостиной в проёме двери (С-2, inpaint) | 1 | 0.086 | 3.732 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 92 | 12-25 03:52 | `fal-ai/flux-general/inpainting` | cu_mus_boxes: пустые полки витрины (шкатулки — движком) | 1 | 0.086 | 3.818 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 93 | 12-25 03:53 | `fal-ai/flux-general/inpainting` | cu_mus_boxes: пустые полки витрины, без контура (повтор) | 1 | 0.086 | 3.904 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |
| 94 | 12-25 03:53 | `fal-ai/flux-general/inpainting` | cu_mus_boxes: пустые полки — сглаживание ручной заливки | 1 | 0.086 | 3.990 | ok → K/ (1 файл.) [X-Fal-Billable-Units=1] |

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
| 33 | 12-24 02:35 | `fal-ai/flux-general/inpainting` | salon_door_open VP-LIV-1: inpaint проёма | 1 | 0.086 | 1.662 | ok → salon_p1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 34 | 12-24 02:43 | `fal-ai/flux-general/inpainting` | слой/деталь ring_cu (inpaint кусочка 768) | 1 | 0.050 | 1.712 | ok → fig_ring_cu/ (1 файл.) [X-Fal-Billable-Units=1] |
| 35 | 12-24 02:43 | `fal-ai/flux-general/inpainting` | слой/деталь base_cu (inpaint кусочка 768) | 1 | 0.050 | 1.762 | ok → fig_base_cu/ (1 файл.) [X-Fal-Billable-Units=1] |
| 36 | 12-24 02:52 | `fal-ai/flux-general/inpainting` | слой/деталь cyl1901 (inpaint кусочка 768) | 1 | 0.050 | 1.812 | ok → fig_cyl1901/ (1 файл.) [X-Fal-Billable-Units=1] |
| 37 | 12-24 02:54 | `fal-ai/flux-pro/kontext` | safeopen: крупный план (Kontext по каркасу) | 1 | 0.040 | 1.852 | ok → safeopen_k1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 38 | 12-24 02:56 | `fal-ai/flux-general/inpainting` | слой/деталь safe_open (inpaint кусочка 768) | 1 | 0.050 | 1.902 | ok → fig_safe_open/ (1 файл.) [X-Fal-Billable-Units=1] |
| 39 | 12-24 03:45 | `fal-ai/flux-pro/kontext/multi` | owlbot: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 1.942 | ok → owlbot_k1/ (1 файл.) [X-Fal-Billable-Units=1] |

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

### Слои состояний (блок 5) — 24.12

Слои лежат в `game/art_src/painted/patches/` (копия байт в байт — `game/assets/patches/`), поэтому render_patches их
не перерисовывает. Где рамка каркаса не покрывала нужное место, я правил только запись этого слоя в
`game/data/world/patch_layers.yaml` (cam, yaw/pitch, размеры, px). Это `terrace_shutters` ×2 и `midnight_ring_up`
(VP-STUDY-1 и крупный план).

| Слой | Где | Как сделан |
|---|---|---|
| salon_door_open | VP-LIV-1 | flux inpaint проёма: створка приоткрыта, за ней салон в тёмно-красном, лампа с бахромой; кресло и пол не тронуты |
| secdoor_open | VP-STUDY-1, VP-STUDY-2 | вручную: щель тёплого света у замка, засветка косяка, клин света на полу; створка, скважина и пластина на месте (secret_plate_in_door совпадает); сова на STUDY-2 не задета |
| terrace_shutters | VP-STUDY-1, VP-STUDY-2 | вручную: за стёклами закрытые деревянные жалюзи-ставни, тусклые, с отблеском на стекле; рама, переплёт и ручки остались; рамка расширена на всю дверь |
| midnight_ring_up | VP-STUDY-1, VP-STUDY-2, cu_midnight_reading | вручную: латунное кольцо с 12 рисками поднято за спиной совы, отсек в основании открыт, из щели торчит перфокарта; крупнее и контрастнее, чем в каркасе (QA М-6). Две пробы fal для крупного плана (строки 34–35) отброшены: модель дорисовала вторую сову и миниатюру |
| nursdoor_unlocked | VP-GAL-1, cu_gal_nursdoor | вручную: дверь приоткрыта у замка (тёмная щель в неосвещённую детскую, тень на полу), в скважине железный ключ с кольцом, как на иконке item_nursery_key |

Скрипты: `game/art_src/painted/z8b/` (secdoor.py, shutters.py, ring.py, ringpano.py, nurs.py, figm8.py, pv2.py, pview.py,
cmp.py, mklayer.py). Пути в них заданы относительно рабочей папки художника.

### Слои на новых местах (блок 6), крупные планы — 24.12

| Слой | Крупный план | Как сделан |
|---|---|---|
| carbon_on_desk | cu_sec_desk | вручную: смятая копирка (сине-чёрная, со складками и блеском от лампы) лежит на стопке бумаги у лампы, угол свисает; пресс-папье на месте |
| sec_safe_open | cu_sec_safe | Kontext (строка 37): дверца открыта на нас, внутри пусто, на полке одна папка; картинку перспективой подогнал под фасад сейфа основы, верх правой стенки взят из основы. Проба inpaint (строка 38) отброшена: модель вставила второй сейф |
| phono_crank | cu_mus_phono | вручную: латунная рукоять с деревянной ручкой в гнезде на правом боку ящика фонографа; рамка подогнана |
| cyl_1893_on | cu_mus_phono | вручную: на валу чёрный валик вместо коричневого, барабан за стеклом повёрнут на шаг (торцы коробок стоят по-другому); рамка подогнана (вал и окошко) |
| pianola_drawer_open | cu_mus_pianola | вручную: ящичек выдвинут на нас, внутри пустой тёмно-красный бархат с вмятиной |

Основа `cu_mus_phono`: на валу не было валика (spec 313: «на валу — валик с ярлыком на торце»). Я дорисовал коричневый
валик под рычагом мембраны, ярлык на торце пустой. Проба inpaint (строка 36) отброшена: модель стёрла рычаг.
Панорамные части блока 6 (VP-SEC-1, VP-MUS-1) — после панорам художника 1.

### Рамки слоёв, исправленные вручную в patch_layers.yaml

render_patches.sh оставляет записи расписанных слоёв как есть, поэтому эти правки сохранятся.

| Слой | Где | Было → стало |
|---|---|---|
| terrace_shutters | VP-STUDY-1 | cam yaw 138.64 / pitch −5.81, tx 0.1638, ty 0.2668, rect [0, 0.0628, 0.35, 1], px 308×1343 → cam yaw 134.3 / pitch −5.2, tx 0.1334, ty 0.2089, rect [0, 0, 1, 1], px 480×752 (вся дверь) |
| terrace_shutters | VP-STUDY-2 | cam yaw 141.7 / pitch −4.76, tx 0.1558, ty 0.2010, rect [0.2639, 0.0064, 0.5763, 1], px 264×1083 → cam yaw 142.75 / pitch −4.5, tx 0.0998, ty 0.1763, rect [0, 0, 1, 1], px 400×707 |
| midnight_ring_up | VP-STUDY-1 | cam yaw 347.36 / pitch −11.62, tx 0.0964, ty 0.1323, px 442×676 → cam yaw 347.6 / pitch −9.0, tx 0.105, ty 0.16, rect [0, 0, 1, 1], px 442×674 (кольцо над головой) |
| midnight_ring_up | cu_midnight_reading | rect [0.3725, 0.0667, 0.2888, 0.9333], px 462×672 → rect [0.4, 0.1389, 0.3875, 0.8611], px 620×620 |
| cyl_1893_on | cu_mus_phono | rect [0.4363, 0.0944, 0.09, 0.1042], px 144×75 → rect [0.4313, 0.2361, 0.1688, 0.4583], px 270×330 (вал и окошко барабана) |
| phono_crank | cu_mus_phono | rect [0.5663, 0.3125, 0.0519, 0.0444], px 83×32 → rect [0.5687, 0.2889, 0.0375, 0.0778], px 60×56 |

### Сова на донце шкатулки — 24.12

На `cu_mus_box_bottom` сова теперь та же фигура, что в витрине `cu_mus_boxes`: чешуйчатая грудь, круглые глаза
с ободками, короткие ушки, круглый пенёк-подставка. Сделано Kontext multi (строка 39, основа + сова из витрины),
сову вырезал и вставил на место старой в масштабе основы, крышку под старыми лапами восстановил по рядам
(`z8b/owlswap.py`).

### Слои блока 6 на панорамах (по pan_sec_1_eve и pan_mus_1_eve художника 1) — 24.12

Все шесть сделаны вручную, fal не тратился. Скрипты лежат в `z8b/` (safe_pano.py, drawer_pano.py), остальные — короткие вызовы carbon.py и crank.py.

| Слой | Точка | Что |
|---|---|---|
| carbon_on_desk | VP-SEC-1 | копирка лежит на стопке бумаги справа от пресс-папье. **Рамка расширена**: cam yaw 4.74 / pitch −15.48, tx 0.0786, ty 0.032, rect [0, 0, 1, 1], px 400×163 (было tx 0.0982, ty 0.0288, rect [0.178, 0.449, 0.796, 0.905], px 332×72 — верх стопки в рамку не попадал) |
| sec_safe_open | VP-SEC-1 | дверца распахнута влево на петлях, видна её внутренняя сторона с засовом; внутри темно, на полке серая папка (как на cu_sec_safe) |
| secret_plate_in_door | VP-SEC-1 | латунная пластина с вырезом торчит из скважины под ручкой |
| phono_crank | VP-MUS-1 | латунная рукоять с деревянной ручкой на правом боку ящика фонографа |
| cyl_1893_on | VP-MUS-1 | на валу чёрный восковой валик вместо коричневого, с бликом сверху |
| pianola_drawer_open | VP-MUS-1 | ящичек выдвинут, внутри пустой тёмно-красный бархат |

Карточки HS-MUS-PIANOLA, HS-SEC-CORRDOOR и HS-SEC-PHONE заново нарезаны `cut_cards.py --stale`, их панорамы перерисованы.
