# Карта звуков среза 01: что, где и когда звучит

Автор: звукорежиссёр. Дата: 2026-11-28. Для программиста. Файлы: `game/assets/audio/` (список и лицензии — `docs/audio/sound-registry.md`).
Рабочие данные уже лежат в `game/data/audio/sound_map.yaml` (их читает `AudioManager`, автозагрузка `Audio`). Этот документ — карта целиком: что уже подключено в YAML (**[есть]**) и что ещё нужно завести как событие (**[нужно]**). Готовый блок YAML для недостающего — в разделе 6.

Пути ниже указаны от `game/assets/audio/`, без расширения, как в `sound_map.yaml`.

## 1. Шины и громкость

| Шина | Что в ней | Ползунок | База |
|---|---|---|---|
| Ambience | лупы окружения и точечные звуки (вороны, свисток) | «Окружение» | 0 дБ |
| SFX | шаги, механизмы, двери, бумага, акценты | «Звуки» | 0 дБ |
| UI | интерфейс (идёт через SFX) | «Звуки» | −2 дБ |
| Music | пока пусто (фоновой музыки в срезе нет) | «Музыка» | 0 дБ |
| Voice | временная озвучка (в срез не подключена) | «Голос» | 0 дБ, приглушение окружения −6 дБ |

Файлы отнормированы по категориям (−30 LUFS на слой окружения, −24 шаги и UI, −21 механизмы, −20 акценты), поэтому `volume_db` в YAML — это сведение, а не исправление громкости файла. Окончательные значения подбираются на телефоне, в наушниках и через динамик.

## 2. Окружение по точкам обзора

Смена точки — кроссфейд 1,5 с. Общий слой (например, `amb_wind_lake_loop` на тропе и мостках) не перезапускается.

| Точка | Слои (луп, дБ) | Точечные звуки (раз в N с) | Шаги «сюда» | Статус |
|---|---|---|---|---|
| **VP-GATE-1** ворота | `amb_wind_light_loop` −2, `amb_leaves_loop` −5 | вороны `amb_crow_far_01…03` 18–45 с, −6; свисток `amb_train_whistle_far` 90–180 с, −10 | gravel | [есть] |
| **VP-GATE-2** сторожка внутри | `amb_gatehouse_room_loop` 0, `amb_gatehouse_recorders_loop` −4, `amb_wallclock_tick_loop` −3 **только `difficulty.hard`** | — | **tile** (порог и плитка) | [есть], но в YAML `surface: wood` → предлагаю `tile` |
| **VP-ALLEY-1** аллея, фонтан | `amb_wind_light_loop` −4, `amb_leaves_loop` −4, `amb_fountain_trickle_loop` −6, `amb_drip_barrel_loop` −8 | галки `amb_jackdaw_far_01…02` 20–50 с, −8 | gravel | [есть] |
| **VP-PATH-1** тропа | `amb_wind_lake_loop` −3, `amb_leaves_loop` −7, **+ `amb_water_pier_loop` −14** (озеро уже слышно) | вороны 20–50 с, −8 | grass | [есть], добавить воду |
| **VP-PIER-1** мостки | `amb_wind_lake_loop` −2, `amb_water_pier_loop` −2, `amb_drip_after_rain_loop` −10 | вороны 25–60 с, −10 | wood | [есть] |

Ходики только на сложном: в сцене они есть лишь там (`HS-GATE-WALLCLOCK`). Если бы ходики тикали на лёгком без видимых часов, игрок искал бы источник звука. На всех уровнях тикают самописцы: их видно, и они правда идут.

**Фонтан:** журчание основано на реплике «вода стоит вровень со сливом». Если сценарист скажет, что фонтан не течёт, слой `amb_fountain_trickle_loop` нужно убрать.

### Шаги при переходе

`Audio.footsteps(from, to)` — [есть]: 4 шага с интервалом 0,27–0,30 с и разбросом высоты ±4–5 %, последний на 3 дБ тише, под ними тихий `ui_move_tick`.
Поверхность — по точке, **куда** идём. Исключения задаются полем `surface` у перехода в `world/viewpoints.yaml`:

| Переход | Поверхность | Почему |
|---|---|---|
| VP-GATE-1 → VP-GATE-2 | `tile` | порог и каменный пол сторожки |
| VP-GATE-2 → VP-GATE-1 | `tile` (2 шага) → дальше `gravel` | выход через порог. Достаточно `tile`, если два типа за переход делать не хотим |
| VP-ALLEY-1 → VP-PATH-1 | `grass` | Клара идёт по траве, не по следам (`DLG-ALLEY-011`). **Гравий здесь будет ошибкой:** игрок решит, что героиня топчет улику |
| VP-PATH-1 → VP-PIER-1 | `grass`, последние 1–2 шага `wood` | сходит на мостки. Проще — `wood` |
| VP-PIER-1 → VP-PATH-1 | `grass` | — |
| Быстрый переход по карте | без шагов, только `ui_page_turn` | не идём, а «перелистываем» |

## 3. Экраны без панорамы

| Экран / кадр | Слои | Одиночные звуки | Статус |
|---|---|---|---|
| Главное меню | `amb_wind_light_loop` −8 | кнопки `ui_tap` | [есть] |
| Выбор сложности | как меню | выбор карточки `paper_rustle_01`, «Начать дело» `ui_page_turn` | [нужно] событие `paper` |
| Пролог П-1 «Контора, дождь» (письмо) | `amb_rain_window_loop` −4 | открыть письмо `paper_rustle_02` | [нужно] слой по кадру, см. ниже |
| П-2 «Донце совы» | `amb_rain_window_loop` −8 | сова в сумку `ui_item_pickup` (событие `item_new` уже идёт от `given IT-OWL`) | слой [нужно] |
| П-3 «Станция, туман» | `amb_station_fog_loop` −4 | `amb_train_whistle_far` при появлении кадра | [есть] как общий `intro` → нужно по кадрам |
| П-4 «В машине», П-5 «Дорога вдоль озера» | `amb_car_interior_loop` −6 | на П-5 после реплики о пальто (`028`) — `sting_discovery` −6 (первый намёк, что что-то не так) | [нужно] |
| П-6 «Ворота» и диалог с портретами | `amb_wind_light_loop` −6, `amb_leaves_loop` −10 (как VP-GATE-1, тише) | — | сейчас `intro_player` вызывает `set_viewpoint(VP-GATE-1)` — подходит |
| Экран конца среза | `amb_wind_light_loop` −10 | `sting_slice_end` на входе | [есть] |

Предложение: `set_screen("intro:П-1")` и т. д., в YAML — `screens: { "intro:П-1": …, "intro:П-3": … }`. Если кадр не найден, использовать общий `intro`.

## 4. Интерфейс и блокнот

| Действие | Событие | Файл | Статус |
|---|---|---|---|
| Тап по кнопке, объекту, переключателю | `ui_tap` | `ui/ui_tap` | [есть] |
| «Назад», закрыть крупный план или документ | `ui_back` | `ui/ui_back` | [есть] в YAML; вызов из экранов — проверить |
| Открыть / закрыть блокнот | `notebook_open/close` | `ui/ui_notebook_open/close` | [есть] |
| Вкладка блокнота, открыть или закрыть карту | `page_turn` / `map_open/close` | `ui/ui_page_turn` | вкладки [нужно] |
| Открыть / закрыть сумку | `bag_open/close` | `ui/ui_bag_open/close` | [есть] |
| Предмет получен | `item_new` | `ui/ui_item_pickup` | [есть] |
| Улика, документ, снимок, код, вопрос | `clue_new` (кулдаун 0,4 с: несколько записей → один звук) | `ui/ui_clue_new` | [есть] |
| Новая цель (`G-…`, `S-…`) | `goal_new` | `ui/ui_goal_new` | [есть] в YAML; вызов — проверить, что `given G-…` его посылает (сейчас `GT-` → без звука, `G-` попадает в `clue_new`) |
| Нажата «Мысли», ждём (нормальный) | `hint_wait` | `ui/ui_hint_wait` | [есть] |
| «Мысль готова» | `thought_ready` | `ui/ui_thought_ready` | [есть] (по `hint_ready`) |
| Открыть документ или письмо | `paper` | `sfx/paper_rustle_01…03` | [нужно] |

## 5. Головоломки

Общее правило: на неверный ответ в замках звучит **механика** (`mech_code_wrong`, `mech_clock_latch_wrong`), а не музыкальный акцент. Игрок слышит, что замок не поддался, а не что его наказали. `sting_fail_soft` оставляем для головоломок без механизма (`GATE-02`, `ALLEY-01`). Сейчас в YAML `puzzle_wrong` → `sting_fail_soft` для всех: предлагаю переопределять по головоломке (раздел 6).

| Головоломка | Действие игрока | Событие | Файл |
|---|---|---|---|
| **GATE-01** кодовый замок (VP-GATE-1) | барабан сдвинулся на цифру | `lock_drum` | `sfx/mech_drum_click_01…03`, ±3 % высоты, кулдаун 0,04 с |
| | ручка: неверный код | `PZ-GATE-01` wrong | `sfx/mech_code_wrong` |
| | ручка: верный код | `PZ-GATE-01` solved | `sfx/mech_code_right`, через 0,35 с `sfx/door_gatehouse_open`, затем `sting_solve_*` (−4 дБ) |
| **GATE-03** ящик с часовым замком (VP-GATE-2) | стрелка встала на деление (перетаскивание, «−/+») | `clock_step` | `sfx/mech_clock_tick_01/02` попеременно, кулдаун 0,03 с |
| | проверка: неверное время | `PZ-GATE-03` wrong | `sfx/mech_clock_latch_wrong` |
| | верное время | `PZ-GATE-03` solved | `sfx/mech_clock_latch_open`, через 0,6 с `sfx/item_keys_jingle` (ключ взят) → `sfx/sting_key_found` **вместо** `sting_solve_*` |
| **PIER-01** поиск на мостках | найдена цель | `search_found` | `sfx/search_found` |
| | похожий предмет (не то) | `ui_tap` −4 дБ | без звука неудачи: это осмотр, а не ошибка |
| | все найдены | solved | `sting_solve_*`; затем на выводе «пальто сухое» — `sfx/sting_discovery` |
| **ALLEY-01** следы на гравии | отметить цепочку следов | `track_mark` | `sfx/gravel_touch` |
| | переключить «к озеру / к аллее» | `ui_tap` | — |
| | «Готово»: неверно / верно | wrong / solved | `sting_fail_soft` / `sting_solve_*` |
| **GATE-02** сравнение (лента самописца) | прокрутка ленты | `tape_scroll` (не чаще 1 раза в 0,5 с) | `sfx/paper_tape_scroll` |
| | отметить фрагмент пером | `pen_mark` | `sfx/pen_mark` |
| | вкладка документа (журнал, лента ворот) | `paper` | `sfx/paper_rustle_*` |
| | «Готово»: неверно / верно | wrong / solved | `sting_fail_soft` / `sting_solve_*` |
| Конец среза | тап по парадной двери с ключом, «Войти» | `slice_end` | `sfx/door_front_open`, затем `sting_slice_end` на экране конца |

Вибрация (если будет): короткая на `lock_drum` и `clock_step`, двойная на wrong, длинная на открытие. Каждая — пара к звуку и картинке.

## 6. Недостающие события — готовый блок для `sound_map.yaml`

Добавить в `events:`. Посылать из экранов головоломок через `Audio.play("<событие>")`. Если файл переименуют или уберут, игра молча пропустит звук.

```yaml
  # --- головоломки и предметы (звукорежиссёр, 28.11)
  lock_drum:        { files: [sfx/mech_drum_click_01, sfx/mech_drum_click_02, sfx/mech_drum_click_03], bus: SFX, pitch_var: 0.03, cooldown_s: 0.04 }
  lock_wrong:       { files: [sfx/mech_code_wrong], bus: SFX, cooldown_s: 0.3 }
  lock_open:        { files: [sfx/mech_code_right], bus: SFX }
  door_gatehouse:   { files: [sfx/door_gatehouse_open], bus: SFX, volume_db: -2 }
  door_front:       { files: [sfx/door_front_open], bus: SFX, volume_db: -2 }
  clock_step:       { files: [sfx/mech_clock_tick_01, sfx/mech_clock_tick_02], bus: SFX, pitch_var: 0.02, cooldown_s: 0.03 }
  clock_wrong:      { files: [sfx/mech_clock_latch_wrong], bus: SFX, cooldown_s: 0.3 }
  clock_open:       { files: [sfx/mech_clock_latch_open], bus: SFX }
  key_taken:        { files: [sfx/item_keys_jingle], bus: SFX }
  key_found:        { files: [sfx/sting_key_found], bus: SFX }
  discovery:        { files: [sfx/sting_discovery], bus: SFX, volume_db: -3 }
  search_found:     { files: [sfx/search_found], bus: SFX, cooldown_s: 0.2 }
  track_mark:       { files: [sfx/gravel_touch], bus: SFX, pitch_var: 0.06, cooldown_s: 0.1 }
  tape_scroll:      { files: [sfx/paper_tape_scroll], bus: SFX, volume_db: -4, cooldown_s: 0.5 }
  pen_mark:         { files: [sfx/pen_mark], bus: SFX, pitch_var: 0.05 }
  paper:            { files: [sfx/paper_rustle_01, sfx/paper_rustle_02, sfx/paper_rustle_03], bus: SFX, cooldown_s: 0.3 }
  page_turn:        { files: [ui/ui_page_turn], bus: UI, pitch_var: 0.05, cooldown_s: 0.15 }

# Неверный ответ и решение по головоломкам (переопределяют puzzle_wrong / puzzle_solved):
puzzle_sounds:
  PZ-GATE-01: { wrong: lock_wrong,  solved: [lock_open, door_gatehouse, puzzle_solved], delays_s: [0, 0.35, 1.2] }
  PZ-GATE-03: { wrong: clock_wrong, solved: [clock_open, key_taken, key_found],       delays_s: [0, 0.6, 1.0] }
  PZ-PIER-01: { solved: [puzzle_solved, discovery], delays_s: [0, 2.5] }
  # PZ-ALLEY-01, PZ-GATE-02 — общие puzzle_wrong / puzzle_solved
```

Блок `puzzle_sounds` — новый ключ. Его нужно поддержать в `SoundMap`/`AudioManager`: при `attempt_wrong` или `solved` смотреть сначала сюда. Если делать это не хочется, хватит вызвать нужные события из экранов головоломок напрямую.

Для VP-PATH-1 добавить слой: `- { file: amb/amb_water_pier_loop, volume_db: -14 }`. Для VP-GATE-2 заменить `surface: wood` на `surface: tile`.

## 7. Временная озвучка

Механизм уже есть: `voice.auto_path: "voice/{lang}/{id}"`. Файл `game/assets/audio/voice/ru/DLG-INTRO-004.ogg` подхватится без правки реплик. Пробы лежат вне игры (`assets/audio/drafts/tts/`) и в сборку **не подключены**, пока нет решения (`docs/audio/audio-options.md`, раздел 7). При подключении: голос «мыслей» Клары (стиль `thought`) можно сделать чуть ближе и суше обычной речи — фильтр на шине Voice по полю `style`.
