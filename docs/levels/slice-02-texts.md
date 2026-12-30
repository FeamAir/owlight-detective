# Зона 2 «Дом, первый этаж, акт I» — тексты RU/EN

Статус: **v2.1, утв. сценаристом 06.12.2026** — живая речь по `docs/story/dialogue-style.md`, «живой дом», исправления честности (решения директора `docs/round-tables/2026-12-06-zone2-production.md` п. 9–12; предложение `2026-12-06-zone2-production/writer.md`). Что изменилось — 0.0. v2.0 утв. 30.11.2026 (основание — решения директора `docs/round-tables/2026-11-30-zone2-rework.md`, предложение `2026-11-30-zone2-rework/writer.md`, дерево и механика — `level-designer.md`). Механика, ID узлов и значения — `docs/levels/slice-02-spec.md` (левел-дизайн, v2.0 пишется параллельно). Если ID здесь и в spec разойдутся, ID берётся из spec, текст — отсюда (раздел 13 — что согласовать).
Опоры: библия v6.4 (3, 4, 6.1–6.8, 7.2–7.5, 9.1, 13.1–13.8), `slice-01-spec.md` v1.4 + раздел 15 (вычитка), `test-set-01.md`.
v1.0 → v2.0: дерево загадок (бриф 28), реплики «на случай другого порядка» убраны, доска `CASE-01` — версии домашних и отчёт с фишками, блокнот — дневник дела, жизнь дома, стук в дверь Феликса, источники в мире, словарь. Полный список — 0.1.

## 0. Правила файла

- **Формат строк для `sync_lines_from_spec.py`.** Таблицы реплик: `ID | Контекст | RU | EN | Заметка`. ID — только префиксы `DLG-`, `FB-`, `LOGIC-`, `HINT-`, `REACT-` (иначе скрипт строку не увидит). RU — в «ёлочках», EN — в "прямых кавычках"; внутри RU цитата — "прямые", внутри EN — 'одинарные'. Символа `|` в текстах нет. Говорящий и эмоция — в столбце «Контекст» (скрипт ставит по умолчанию `CLARA` / `thought`; программист правит `speaker_id`, `emotion`, `style` по контексту).
- **Строки интерфейса и документы** (`ui/strings.yaml` → `strings_zone2.yaml`, без аудио) — таблицы `Ключ | Где | RU | EN | Заметка`, тексты без кавычек; перевод строки в документах — `\n`.
- **Голос Клары** (библия 3, 13.8): мысли от первого лица, в женском роде; самолюбование — не чаще одной реплики из пяти в локации, всегда с поправкой; в акте I Клара не говорит «подстава», «усыпили», «подлили», «нарочно» и не исключает, что Тарн сделал всё сам.
- **Правило знания (v2.0, writer.md 6.1).** Клара говорит только о том, что игрок видел, слышал или прочёл к этой секунде; догадка — со словами «наверняка», «может быть», «надо думать». Описание вещи — только сама вещь; связи — на доске, в «Почему», в мыслях на полях. Каждая реплика понятна без предыдущей. Строк «на случай другого порядка» нет: реплика зависит от **состояния** (что лежит в сумке, что открыто), а не от того, в каком порядке игрок шёл.
- **EN** — британская орфография, "Miss West", слуги о Тарне — "the master". Имена: Clara West, Aurelius Tarn, Martha, Veronica, Felix Rom, Julian, Dr Cord, Ida; сова — Midnight.
- **Схема ID.** Как в v1.0; новые: `DLG-HOOK-*` — жизнь дома (4.7), `DLG-BARREL-001` — кадка (2.6), `FB-CONF-*` — сброс «уверенности» (обе зоны), `nb.*` — блокнот-дневник (6.1–6.5), `pz.case01.ver.*`, `pz.case01.p*`, `pz.case01.chip.*` — доска (8.1).
- **Пометки:** [ТЕСТ] — тестовое значение (в релизе — из `values`); {param} — подстановка движка; [LOC-IMG] — текст на картинке; LEGACY — строка остаётся в данных, пока программист не переключит граф и экраны, затем удаляется (10.9).

### 0.0. Что изменилось в v2.1 (06.12)

| Что | Строки | Суть |
|---|---|---|
| Живая речь (голоса — `dialogue-style.md` 3) | вход 1; разговоры 4.1–4.5 (Марта, Вероника, Феликс, Юлиан, вопросы Клары); реакции дома 4.7 | факты карточек «Люди» и фразы версий доски — те же, отдельной фразой; ID прежние |
| Осмотр — внутренняя речь вместо перечня | 2.1–2.8, двери 3 | факт описания остаётся отдельной фразой |
| Честность (Д1–Д4, Д6 из `writer.md`) | `pz.case01.s.teapot_who` «Кто подходил к чайнику, пока Марты не было» (Д1); `FB-CASE01-T6`; Юлиан опровергается постелью + дневником (Д2, spec v2.1-B — тексты версии прежние, в щели виден на всех уровнях, `DLG-BILJ-009`); Вероника опровергается запиской нотариуса или дневником (Д3) — `card.cl_diary_last`, `nb.clue.cl_diary_last.*` дополнены «ждал нотариуса и гостью»; Д4 — прежние страницы книги на всех уровнях (spec v2.1-E), «каждую неделю» в `DLG-KIT-130`, `LOGIC-KIT-02`, `card.cl_envelopes`, `REACT-KIT02-2`, `q.envelopes` верно на всех уровнях; суммы — `{mark_sum}`, `{envelope}`, `{post_fee}` из values; `DLG-END2-010` — Вероника у лестницы (Д6) | 13.4 |
| Знание (Д7, Д8, Д10) | `DLG-STUDY-024`, `HINT-NAV-STUDY01-A2`, `nb.clue.cl_sediment.thought` (без «доктора»); `DLG-HOOK-004` (по звуку, «лет пять», помнит); `DLG-KIT-004`; `REACT-LIV02-2` | |
| Числа головоломок — не в репликах | `LOGIC-KIT-02`, `FB-KIT02-E1`, `REACT-KIT02-2`, `chron.2100`, карточки `CL-ENVELOPES` | значения — только в документах и на экране (values) |
| Словарь | «узор рамки» у изразцов (`LOGIC-LIV-01`, `FB-LIV01-E1`), «защёлка» у «Полночи» (`DLG-STUDY-023`), "strike" в EN часов, «ткань» вместо «бархата» (`DLG-DIN-104`), «рамка изразцов» вместо «панно», «точки на стенках» (`FB-LIV02-E1`) | 0.2 |
| Новое: «живой дом» | `DLG-HOOK-012…021`, `DLG-LIFE-001…013` (осмотр), `DLG-LIFE-020…027` (фон), `DLG-BILJ-009` | 4.7, 4.8 |

### 0.1. Что изменилось в v2.0

| Что | Строки | Суть |
|---|---|---|
| Удалены (в LEGACY, 10.9) | `DLG-STUDY-031`, `DLG-CASE-010`, `DLG-KIT-110`, `DLG-ALLEY-003B`, `DLG-KIT-032`, `LOGIC-CASE-01-B`, `DLG-STUDY-003-E`, `DLG-STUDY-003`, `HINT-NAV-KIT02-M`, `LOGIC-STUDY-01`, `REACT-STUDY01-1…3`, `FB-CASE01-E1…E4`, `FB-CASE01-N1`, `N2`, `DLG-LIV-012` | порядок по дереву; `STUDY-01` — действие; доска новая |
| Удалены ключи | `goal.s05.where_nocup`, `q.barrel.line2`, `pz.case01.slot.*`, `pz.case01.concl.*`, `pz.case01.claim`, `pz.case01.pool` (в LEGACY-таблице 11.2) | новая доска; `DIN-01` ждёт чашку |
| Переписаны по порядку и знанию | `HALL-010` (в сцену входа), `STUDY-002`, `STUDY-006`, `LIV-004`, `LIV-005`, `LIV-005-H`, `LIV-011`, `DIN-104`, `STUDY-020-E`, `HINT-NAV-STUDY01-M`, `-STUDY03-M`, `-STUDY02-P2`, `-HALL01-A2`, `-HALL01-P2`, `-LIV02-M`, `LOGIC-HALL-01`, `goal.g05`, `goal.g06` | writer.md 1.3 |
| Словарь (0.2) | `LIV-003`, `LIV-013B` (флажок падает), `STUDY-004`, `DIN-101`, `DIN-102`, `STUDY-005`, `KIT-012`, `KIT-104`, `CORR-010/B/C`, `FELIX-001/002/005`, `LOGIC-KIT-01`, `LOGIC-KIT-02`, `LOGIC-LIV-02*`, `LOGIC-HALL-01-S1`, `FB-KIT02-E1`, `FB-KIT02-N1`, `FB-LIV02-E2`, `FB-DIN01-N2`, `FB-HALL01-E1`, `FB-HALL01-E3`, `REACT-KIT02-2`, `HINT-NAV-CASE01-R/P2`, `card.cl_bell_wire`, `card.cl_envelopes`, `card.cl_hall_dial`, `doc.postal`, `vp.VP-STUDY-2`, `exit.to_alcove`, `frame.workshop` | одно имя — одна вещь |
| Новое | жизнь дома (4.7), стук и «Голос за дверью» (4.3), версии домашних (4.1–4.4), источники в мире (5.7–5.9), карточки улик, вопросы дела, хроника ночи, мысли на полях, страница дела (6.1–6.5), отчёт и фишки (8.1), сумка (11.1), паспорт часов, альбом | writer.md 2–5 |

### 0.2. Словарь (одно имя — везде; зона 1 выверена тем же словарём, `slice-01-spec.md` 15)

| Вещь | RU | EN | Не писать |
|---|---|---|---|
| прибор ворот / его лента | самописец ворот / лента ворот | gate recorder / gate tape | просто «лента» |
| прибор погоды / его лента | самописец погоды / лента погоды | weather recorder / weather tape | «метеограф», «погодный самописец» |
| журнал Тарна в сторожке | журнал погоды | weather log | «метеожурнал» |
| перо прибора | перо самописца | recorder pen | просто «перо» |
| перо пути | латунное перо; в сумке — «Совиный путь» | brass feather | просто «перо» рядом с самописцами |
| лист на столе Тарна | промокашка | blotter | «бювар» в репликах (в заметках для художника можно) |
| спальное место в кабинете | ниша (с кроватью) | alcove | «альков» в RU |
| узор по краю чашки | кайма (первый раз: «узор по краю — кайма») | border | «ободок», «каёмка» |
| кнопки на дне шкатулки | цветки на дне | flowers on the base | «розетки» |
| стопор в кольцах буфета | стопор | catch | «штифт» |
| то, что держит «Полночь» на промокашке | защёлка | latch | «стопор» (v2.1) |
| стопор боя часов | стопор боя | strike stop | "catch", "chime" (v2.1) |
| узор по краю рамки изразцов | узор рамки | frame pattern | «кайма» — только у чашек (v2.1) |
| деталь часов | якорь | anchor | «анкер» |
| отметка для груза | метка | mark | «риска» |
| диск маятника | груз маятника | pendulum bob | «груз» без «маятника» в первой строке экрана |
| ключ часов | ключ завода | winding key | «заводной ключ» |
| провод вниз | лишний провод | spare wire | «скрутка», «ответвление» |
| рисунок в книге Марты | метка (маятник в квадрате) | mark | «знак» |
| знаки мастерской | знаки | signs | — |
| бумаги с ценами | цены лавки; цены почты | shop prices; postal rates | «прейскурант», «почтовые сборы» в репликах |
| комната Феликса | кабинет секретаря | the secretary's office | «кабинет Феликса» в мыслях Клары |
| доска в блокноте | доска дела | case board | «карточки» в репликах — «улики» |

---

## 1. Вход в дом (`EV-ZONE2-ENTER`)

После `PORCH-040/041` и тапа по парадной с ключом: затемнение, VP-HALL-1 лицом к напольным часам, Марта с чемоданом справа. Звук: тиканье из всех комнат, большие часы молчат. Порядок показа: 001, 002, 003, **`DLG-HALL-010` (2.1, обязательно — игрок видит, что у часов нет груза и ключа)**, 004, 005, 006, 007, 008.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-001 | VP-HALL-1 · МАРТА (neutral) | «Ну вот он, дом. Чемодан ваш пусть у лестницы постоит — никуда не денется.» | "Well, here's the house. Leave your case by the stairs — it'll come to no harm there." | чемодан стоит у лестницы до П21 |
| DLG-HALL-002 | КЛАРА (мысли, thoughtful) | «Тикает из каждой комнаты. Молчат только самые большие часы.» | "Ticking from every room. Only the biggest clock is silent." | |
| DLG-HALL-003 | МАРТА (upset) | «Это хозяин их остановил, на прошлой неделе. "Пусть, — говорит, — отдохнут". А мне без них дом как без сердца.» | "The master stopped it himself, last week. 'Let it rest,' says he. Without it the house feels like it's lost its heart." | библия 6.1; затем `HALL-010` |
| DLG-HALL-004 | ВЕРОНИКА у телефона (guarded), субтитр без портрета | «…Нет. Встречу переносим. И не по телефону, прошу вас.» | "…No. The meeting is postponed. And not over the telephone, please." | ложный след (Гримм, акт IV), имени нет |
| DLG-HALL-005 | КЛАРА (мысли, calm) | «Великий сыщик входит в дом. Ну, пока что — в прихожую.» | "The great detective enters the house. Well — the hall, for now." | единственное самолюбование холла, с поправкой |
| DLG-HALL-006 | переход: Марта ведёт в VP-CORR-1, лицом к двери кабинета · МАРТА (upset) | «Вот она, его дверь. Открывайте уж вы сами… Я не смогу.» | "That's his door. You open it yourself… I can't." | |
| DLG-HALL-007 | КЛАРА (calm) | «Спасибо, Марта. Я осторожно, обещаю.» | "Thank you, Martha. I'll be careful, I promise." | имя — из `INTRO-019` (вступление у фонтана, звучит всегда) |
| DLG-HALL-008 | МАРТА (neutral), уходит на кухню вне поля зрения | «Я на кухне буду, если что. И звонок мой гляньте, не забудьте, — сердце ж не на месте.» | "I'll be in the kitchen if you need me. And do look at my bell — it's got me all of a flutter." | повтор крючка `PORCH-041` |

Затем первое касание двери кабинета → `DLG-CORR-003` → `EV-STUDY-OPEN` (дверь секретаря открывается, Феликс выходит в коридор и виден целиком) → `DLG-FELIX-001…004` (4.3) → вход в кабинет.

---

## 2. Осмотр по точкам обзора

Все — КЛАРА (мысли), при первом осмотре; повтор — долгим нажатием. Новых фактов нет: только то, что видно. Где реплика зависит от состояния, условие — в «Контексте». Подбираемая вещь: крупный план → реплика → «Взять» (`ui.take`) → в сумку, плашка `hud.added_bag`; в мире её больше нет, у пустого места — своя строка (`…B`).

### 2.1. VP-HALL-1 «Холл»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-010 | сцена входа, обязательно, после `HALL-003`; потом — тап по часам после `STUDY-02`, если нет ни груза, ни ключа | «Большие часы молчат. Маятник висит без груза. А в циферблате пусто — ключа завода нет.» | "The big clock is silent. The pendulum hangs without its bob. And the dial's empty — no winding key." | О1: опора для `LIV-02`, `DIN-01` («груз маятника», «ключ завода») |
| DLG-HALL-019 | тап по часам до `STUDY-02`, одна реплика на все состояния | «Часы стоят. Маятник так и висит без груза.» | "The clock's stopped. The pendulum still hangs without its bob." | ЛД 1.2 п. 1; верна, даже если груз уже в сумке |
| DLG-HALL-010B | часы после `STUDY-02`; груз есть, ключа нет | «Груз у меня. Теперь бы ещё ключ завода.» | "I have the bob. Now for the winding key." | состояние, не порядок |
| DLG-HALL-010C | часы после `STUDY-02`; ключ есть, груза нет | «Ключ завода есть. А маятнику нужен груз.» | "I have the winding key. The pendulum still needs its bob." | |
| DLG-HALL-010D | часы после `HALL-01` | «Идут. Ровно, как пульс. Дом будто выдохнул.» | "Going. Steady as a pulse. As if the house has breathed out." | |
| DLG-HALL-020 | `HALL-01`, после боя: из основания выезжает лоток | «Из основания выехал лоток. Ключ, карточка с прорезями, латунное перо — и записка.» | "A tray slides out of the base. A key, a punched card, a brass feather — and a note." | три «Взять» + записка → `DOC-PATH-001` (ЛД 3.1) |
| DLG-HALL-011 | картина «Сова над озером» (LL-2, автоснимок) | «"Сова над озером". Звёзды, луна — а сова смотрит в сторону, будто знает что-то своё. Вполне в духе Тарна.» | "'Owl over the Lake'. Stars, a moon — and an owl looking aside, as if she knows something. Very like Tarn." | |
| DLG-HALL-012 | расписание автобуса у телефона (автоснимок, крупный план — документ 5.6) | «Расписание автобуса: в город и обратно, остановка у ворот. Последний — поздно вечером.» | "A bus timetable: to town and back, stopping at the gate. The last one runs late in the evening." | время — только на документе |
| DLG-HALL-011-AUTO | `HALL-01` решена, картину не осматривали — снимок приходит сам (решение 99) | «И картина в холле — "Сова над озером". Пусть будет в блокноте, на всякий случай.» | "And the painting in the hall — 'Owl over the Lake'. Into my notebook with it, just in case." | решение 99: источник LL-2 (`OBS-02…04`, зона 13) |
| DLG-HALL-012-AUTO | `HALL-01` решена, расписание не осматривали — снимок приходит сам (решение 99) | «Расписание автобуса у телефона — тоже в блокнот. Мало ли.» | "The bus timetable by the telephone — into the notebook too. You never know." | решение 99: источник `GATE-04` (зона 11); времени в реплике нет |
| DLG-HALL-013 | телефон общей линии | «Телефон. Инспектору я позвоню, когда будет что сказать. Пока — нечего.» | "The telephone. I'll ring the inspector when I have something to tell her. Not yet." | |
| DLG-HALL-016 | вешалка | «Чужие пальто, зонты. А светлого пальто Тарна здесь нет.» | "Other people's coats, umbrellas. But no pale coat of Tarn's." | |
| DLG-HALL-017 | зеркало | «Зеркало. Берет опять съехал набок. Вот так — и за дело.» | "A mirror. My beret's slipped again. There — and back to work." | |
| DLG-HALL-018 | чемодан у лестницы | «Мой чемодан. Подождёт, пока не станет ясно, где мне сегодня ночевать.» | "My case. It can wait until I know where I'm sleeping tonight." | |

### 2.2. VP-CORR-1 «Восточный коридор»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORR-002 | окно на башню | «В окне — башня. Циферблат тёмный, стрелок отсюда не разглядеть.» | "The tower, through the window. The clock face is dark; I can't make out the hands from here." | |
| DLG-CORR-003 | дверь кабинета, первое касание с ключом (→ `EV-STUDY-OPEN`) | «Ключ с биркой "Кабинет". Ну-ка, тот ли?» | "The key tagged 'Study'. Now — is it the right one?" | ключ исчезает после применения |

Дверь кабинета секретаря — 3 и 4.3.

### 2.3. VP-LIV-1 «Гостиная: камин»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-001 | первый вход в гостиную | «Гостиная. Камин в рамке из изразцов — а в рамке пустые гнёзда.» | "The drawing room. A fireplace framed in tiles — with empty sockets in the frame." | |
| DLG-LIV-002 | корзина для дров с изразцами | «В корзине для дров — изразцы, завёрнутые в газету от седьмого октября. Не выпали: их сняли. И бережно.» | "Tiles in the log basket, wrapped in a newspaper from the seventh of October. They didn't fall out: someone took them down. And gently." | |
| DLG-LIV-003 | рамка после `LIV-01` | «Знаки снова на своих местах. Таблицу знаков я переписала в блокнот — вкладка "Знаки".» | "The signs are back in place. I've copied the sign table into my notebook, under 'Signs'." | словарь |
| DLG-LIV-004 | шкатулка на каминной полке | «Тяжёлая шкатулка. Крышка открыта, внутри пусто — а наклонишь, что-то катится. Под дном.» | "A heavy box. Lid open, nothing inside — yet tilt it and something rolls. Under the base." | было противоречие «пустая — перекатывается»; вопрос `Q-BOX` |
| DLG-LIV-017 | `LIV-02`, этап 2, страницы «Знаки» нет | «Знаки под колёсиками. Что они значат — пока не знаю.» | "Signs under the wheels. What they mean — I don't know yet." | ID назначен сценаристом (spec 5.4 v2 «знаки… пока не знаю») |
| DLG-LIV-009 | `LIV-02`, этап 3, снимка нет; Л и Н | «Дно с цветками. Как же Тарн открывал её сам? Должно же было что-то остаться.» | "A base with flowers. How did Tarn open it himself? Something must be left to show." | вместо строки ЛД 3.4 «Есть же семейный альбом» |
| DLG-LIV-009-H | то же, С | «Как он её открывал?» | "How did he open it?" | |
| DLG-LIV-005 | `LIV-02`, этап 3, первый показ со снимком; Л и Н | «Это дно я видела — на снимке, где Тарн держит шкатулку. Его пальцы держали секрет.» | "I've seen this base — in the photo where Tarn holds the box. His fingers held the secret." | ЗВ 10; заменяет строку ЛД 3.4 |
| DLG-LIV-005-H | то же, С | «Дно с цветками. Где-то я его уже видела.» | "A base with flowers on it. I've seen it somewhere." | |
| DLG-LIV-016 | этап 3, вторая неверная пара, Л и Н | «Пальцы на снимке. Как он держал шкатулку?» | "The fingers in the photo. How was he holding the box?" | ID — по spec 5.4 v2; о снимке, без ответа |
| DLG-LIV-018 | `LIV-02` решена: дно уходит вбок | «Под дном — потайное отделение. В нём латунный диск с крючком. Груз маятника!» | "Under the base, a hidden space. In it, a brass disc with a hook. The pendulum bob!" | → «Взять»; «груз маятника» знает с входа (О1) |
| DLG-LIV-006 | шкатулка после `LIV-02` | «Пустая шкатулка. Теперь — по-настоящему.» | "An empty box. Truly empty, now." | |
| DLG-LIV-007 | зеркальце на полке, крупный план | «Карманное зеркальце. Лёгкое — пусть едет со мной.» | "A pocket mirror. Light enough — it can come along with me." | → «Взять»; назначение не названо |
| DLG-LIV-007B | пустое место на полке | «Здесь лежало зеркальце. Оно у меня.» | "The mirror was here. I have it now." | ЗВ 11 |
| DLG-LIV-008 | кочерга, крупный план | «Кочерга. Тяжёлая. Возьму — мало ли что в этом доме.» | "A poker. Heavy. I'll take it — you never know, in this house." | в зоне не нужна |
| DLG-LIV-008B | пустое место у камина | «Кочерга у меня.» | "I have the poker." | |

### 2.4. VP-LIV-2 «Гостиная: у окна»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-014 | VP-LIV-1, первое касание столика или рамки у окна (v2.1: VP-LIV-2 слита с VP-LIV-1) | «У окна — столик с альбомом, а на стене снимок мастерской в рамке.» | "By the window, a side table with an album — and a framed photo of a workshop on the wall." | рамка видна всегда раньше альбома |
| DLG-LIV-010 | фотоальбом, первый осмотр (крупный план, 6 листов, 5.9) | «Семейный альбом. Свадьба, фабрика, пикник у озера… Чужая жизнь, лист за листом.» | "The family album. A wedding, the factory, a picnic by the lake… Someone else's life, page by page." | |
| DLG-LIV-011 | снимок со шкатулкой (в «Снимки», можно вращать) | «Тарн, ещё без седины, у этого камина. Девочка у него на коленях, в руках — шкатулка, дном к объективу.» | "Tarn, not yet grey, by this very fireplace. A little girl on his knee, a box in his hands, base to the camera." | без «та самая»; подпись в альбоме — `album.cap.box` |
| DLG-LIV-011-H | С: второй снимок со шкатулкой | «Ещё один снимок со шкатулкой.» | "Another photo with a box." | не говорит «другая» |
| DLG-LIV-015 | альбом, лист «Мастерская» | «Та же мастерская, что в рамке. Сравню потом.» | "The same workshop as in the frame. I'll compare them later." | приглашение к бонусу `LIV-03`; заменяет `LIV-012` |
| DLG-LIV-013 | шнур звонка до `KIT-01` | «Шнур звонка. Дёргаю — тишина. Ни звука.» | "The bell pull. I tug it — nothing. Not a sound." | |
| DLG-LIV-013B | шнур после `KIT-01` | «Шнур снова работает. На кухне, наверное, упал флажок.» | "The bell pull works again. Down in the kitchen a flag must have dropped." | **v2.0: флажок падает** (как `KIT-003`, `KIT-101`) |

Отличия `LIV-03` (касание на любом из двух снимков; состав — spec 5.5 v2: Л 040–044, Н + 045–047, С + 048–051 = 5 / 8 / 12). Логические отличия — следы ретуши на копии.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-040 | главное отличие, все уровни | «На оригинале у верстака второй мастер. На копии — пустое место.» | "In the original there's a second craftsman at the bench. In the copy — an empty space." | решает задачу |
| DLG-LIV-041 | вывеска над дверью, все уровни | «Над дверью другая вывеска.» | "A different sign over the door." | |
| DLG-LIV-042 | часы на стене, все уровни | «Часы на стене показывают другое время.» | "The wall clock shows a different time." | стрелки не читаются как данные |
| DLG-LIV-043 | цифры на ящике, все уровни | «Цифры на ящике не те.» | "The figures on the crate don't match." | v2.0-сверка: на Л тоже (spec 5.5 v2) |
| DLG-LIV-044 | кошка на подоконнике, все уровни | «На подоконнике кошка. На копии её нет.» | "A cat on the windowsill. Not on the copy." | то же |
| DLG-LIV-045 | тень мастера на полу, Н и С (логическое) | «На полу у верстака тень человека. А самого человека на копии нет.» | "A man's shadow on the floor by the bench. Yet on the copy there's no man." | |
| DLG-LIV-046 | две кружки, Н и С (логическое) | «На верстаке две кружки. А мастер на копии один.» | "Two mugs on the bench. Yet on the copy there's only one craftsman." | |
| DLG-LIV-047 | отражение в окне, Н и С (логическое) | «На копии в стекле окна отражается человек. А в самой мастерской его нет.» | "On the copy a man is reflected in the window glass. Yet he isn't in the workshop." | |
| DLG-LIV-048 | два фартука, С (логическое) | «На крюке два фартука, а мастер один.» | "Two aprons on the hook, and only one craftsman." | |
| DLG-LIV-049 | шов половиц, С (логическое) | «Половицы за верстаком не сходятся. Шов, как от ножниц ретушёра.» | "The floorboards behind the bench don't line up. A seam, as if from a retoucher's scissors." | |
| DLG-LIV-050 | тень лампы, С | «Тень от лампы легла не туда.» | "The lamp's shadow falls the wrong way." | |
| DLG-LIV-051 | ручка тисков, С | «У тисков на копии нет ручки.» | "On the copy the vice has no handle." | |

### 2.5. VP-DIN-1 «Столовая»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-DIN-100 | первый вход | «Столовая. В буфете ряд чашек — и в ряду одно пустое место.» | "The dining room. A row of cups in the dresser — and one gap in the row." | |
| DLG-DIN-101 | замок нижней дверцы буфета | «Нижняя дверца буфета заперта на три кольца с узорами. Узоры — как на чашках.» | "The dresser's lower door is locked with three patterned rings. The patterns are like the ones on the cups." | |
| DLG-DIN-102 | ряд чашек | «Пять чашек, у каждой свой узор по краю — кайма. А одно блюдце пустое.» | "Five cups, each with its own pattern round the rim — a border. And one saucer is empty." | словарь: «кайма» вводится здесь; v-правка (QA zone2-sweep-r5): не «шестое» — пустое место не крайнее в ряду |
| DLG-DIN-103 | карточки рассадки (LL-6, автоснимок) | «Карточки рассадки со вчерашнего ужина. Так и стоят — никто не убрал.» | "Place cards from last night's dinner. Still standing — nobody's cleared them away." | |
| DLG-DIN-103-AUTO | `DIN-01` решена, карточки рассадки не осматривали — снимок приходит сам (решение 99) | «Карточки рассадки так и стоят на столе. Запишу, кто где сидел, — пока не убрали.» | "The place cards are still on the table. I'll note who sat where — before they're cleared away." | решение 99: источник LL-6 (`DIN-02`, зона 11) |
| DLG-DIN-105 | замок, если `CL-STUDY-CUP` ещё нет (`Q-CUP`) | «Чей узор ждёт этот замок? Чьей чашки здесь нет?» | "Whose pattern does this lock want? Whose cup is missing?" | |
| DLG-DIN-104 | `DIN-01` решена, «Потянуть» → отделение выдвигается | «За дверцей — отделение, обитое тканью. На ткани ключ с квадратной головкой — такие вставляют в циферблат.» | "Behind the door, a cloth-lined compartment. On the cloth, a key with a square head — the kind that fits a clock face." | ЗВ 3: ключ виден, потом «Взять»; v2.1: «бархат» → «ткань» (ЗВ 19) |
| DLG-DIN-107 | С, после «Взять» ключа | «Под ключом — сложенный лист с рисунком часов. Паспорт?» | "Under the key, a folded sheet with a drawing of a clock. A manual?" | → документ 5.8 |
| DLG-DIN-106 | буфет потом | «Отделение пустое. Ключ завода — в сумке.» | "The compartment's empty. The winding key is in my bag." | |

### 2.6. VP-KIT-1 «Кухня»

При первом входе Марта сама начинает `DLG-KIT-001…004` (4.1).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-101 | щит звонков до `KIT-01` | «Щит звонков. Флажок "Гостиная" опущен — один из всех.» | "The bell board. The 'Drawing room' flag is down — the only one." | |
| DLG-KIT-101B | щит после `KIT-01` | «Все флажки подняты. Щит снова в порядке.» | "All the flags are up. The board's in order again." | |
| DLG-KIT-102 | оборот щита, первое открытие | «На обороте — доска с латунными перемычками. Рукой Тарна: "звонки — по меди".» | "On the back, a board of brass links. In Tarn's hand: 'bells — follow the copper'." | |
| DLG-KIT-103 | хозяйственная книга | «Хозяйственная книга. Марта записывает всё — до кроны и до минуты. Отец бы её зауважал.» | "The household book. Martha writes everything down — to the crown and to the minute. My father would have respected that." | |
| DLG-KIT-104 | цены лавки и почты у двери (крупный план — документ) | «Цены лавки и почты. Висят на гвозде у двери.» | "The shop's prices and the postal rates. On a nail by the door." | словарь; ЗВ 7 |
| DLG-KIT-105 | кошелёк Марты | «Кошелёк Марты — деньги на покупки для дома. Купюры, монеты, квитанции.» | "Martha's purse — the money for the household shopping. Notes, coins, receipts." | v3 (владелец, зам. 9): было «кошелёк на хозяйство» — непонятно |
| DLG-KIT-130 | `KIT-02` решена, после плашки «Добавлено в блокнот» · КЛАРА (мысли, thoughtful) | «Каждую неделю, с сентября, — ценное письмо до востребования. А вместо имени — метка. Чья?» | "Every week since September — an insured letter, poste restante. And a mark instead of a name. Whose?" | v3 (зам. 12): что дал бонус — словами наблюдения, вопрос без ответа; суммы нет; v2.1 Д4: прежние страницы книги теперь и на Л (spec v2.1-E) — «каждую неделю» видно на всех уровнях |
| DLG-KIT-106 | чайник | «Хозяйский чайник — так и стоит со вчерашнего вечера, немытый. На дне тёмный осадок. Пахнет горько.» | "The master's teapot — still standing here from last night, unwashed. Dark sediment at the bottom. It smells bitter." | Ф-I-1 |
| DLG-KIT-107 | полка специй | «Полка специй. Одна баночка пустая — и чистая.» | "A spice shelf. One jar is empty — and clean." | |
| DLG-KIT-108 | баночка, крупный план | «Пустая баночка из-под специй, чистая. Возьму.» | "An empty spice jar, clean. I'll take it." | → «Взять» |
| DLG-KIT-107B | пустое место на полке | «На полке пустое место — баночка у меня.» | "There's a gap on the shelf — I have the jar." | ЗВ 5 |
| DLG-KIT-109 | С: баночка с остатками перца | «С перцем? Проба испортится — нужна чистая.» | "With pepper in it? That would spoil the sample — I need a clean one." | |
| DLG-BARREL-001 | второй из двух фактов получен (кадка `seen.alley_barrel` или страница книги) — где бы ни был игрок; → `CL-BARREL` | «Кадку у фонтана Марта вылила в восемь вечера. А утром она была полна через край.» | "Martha emptied the barrel by the fountain at eight in the evening. By morning it was brimming over." | одна строка при любом порядке; вывода «лило» нет — его делает игрок в отчёте |

### 2.7. VP-STUDY-1 «Кабинет: стол»

Подписи предметов стола при первом осмотре — `desk.label.*` (11.1, ЗВ 18).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-001 | первый вход в кабинет | «Кабинет Тарна. Пустое кресло, чашка на столе… Будто вышел на минуту и сейчас вернётся.» | "Tarn's study. An empty chair, a cup on the desk… As if he'd stepped out for a minute and will be right back." | |
| DLG-STUDY-002 | «Полночь» до `STUDY-02` | «"Полночь". Латунная сова, веки опущены. Стоит прямо на промокашке — и не сдвинуть.» | "Midnight. A brass owl, eyelids lowered. She's standing right on the blotter — and won't budge." | причина в мире для `STUDY-03` ← `STUDY-02` (решение директора) |
| DLG-STUDY-017-E | ящик стола, эскиз, Л | «Сложенный лист: сова по частям, с номерами и приписками карандашом. Механизм. Чей?» | "A folded sheet: an owl in parts, with numbers and pencil notes. A mechanism. Whose?" | → `SNAP-MIDNIGHT-SKETCH`; связь с «Полночью» делает игрок |
| DLG-STUDY-017 | то же, Н | «Сложенный лист: сова по частям, с номерами и приписками. Часть номеров закрыл след от чашки. Механизм. Чей?» | "A folded sheet: an owl in parts, with numbers and notes. A cup stain hides some of the numbers. A mechanism. Whose?" | |
| DLG-STUDY-017-H | то же, С | «Рисунок совы.» | "A drawing of an owl." | |
| DLG-STUDY-019 | ящик, Н и С: прочие листы | «Счета за латунь и письмо поставщику. Дела мастерской.» | "Bills for brass and a letter to a supplier. Workshop business." | обманки ЛД 2 |
| DLG-STUDY-021-H | ящик, С: эскиз привратника | «Ещё рисунок: человечек в ливрее, с ключом в руке. Тоже механизм.» | "Another drawing: a little man in livery, a key in his hand. Another mechanism." | задел акта III |
| DLG-STUDY-004 | «Полночь» после `STUDY-02` | «Глаза горят янтарём. Записку она мне отдала.» | "Her eyes glow amber. She's given me the note." | словарь: было «Своё сказала» |
| DLG-STUDY-018 | записка `DOC-PATH-000`, «Перевернуть», Л и Н | «На обороте — три рисунка, пронумерованы. Как вернуть голос?» | "Three numbered drawings on the back. How to give it back its voice?" | документ 5.7; Л и Н |
| DLG-STUDY-018-H | то же, С (рисунков четыре, число не названо) | «На обороте — рисунки, пронумерованы. Как вернуть голос?» | "Numbered drawings on the back. How to give it back its voice?" | |
| DLG-STUDY-023 | после `STUDY-02`, сова отпускает стопор | «"Полночь" отпустила защёлку. Под ней — промокашка, вся в отпечатках.» | "Midnight has let go of her latch. Beneath her, a blotter covered in imprints." | открывает `STUDY-03` |
| DLG-STUDY-005 | чашка Тарна (→ `CL-STUDY-CUP`) | «Чашка Тарна. По краю узор: листья, совиные глаза, зубцы. На дне — горький осадок.» | "Tarn's cup. A border round the rim: leaves, owl eyes, gear teeth. Bitter sediment at the bottom." | |
| DLG-STUDY-020-E | чашка или чайник без баночки, Л | «Это надо сохранить. Нужна чистая баночка — на кухне наверняка найдётся.» | "I should keep this. I need a clean jar — the kitchen's bound to have one." | v2.0: Клара могла не быть на кухне |
| DLG-STUDY-020-N | то же, Н | «Это надо сохранить. Нужна чистая баночка.» | "I should keep this. I need a clean jar." | на С реплики нет |
| DLG-STUDY-024 | `STUDY-01` — действие «Собрать осадок со дна» выполнено | «Горький осадок теперь в баночке. Что это — пусть потом скажет тот, кто в этом смыслит.» | "The bitter sediment's in the jar now. What it is — someone who knows can tell me later." | вместо `LOGIC-STUDY-01` и `REACT-STUDY01-*` (действие, не загадка); v2.1 Д7: без «доктора» — о нём Клара могла не слышать |
| DLG-STUDY-022 | вторая ёмкость после пробы | «Проба уже есть.» | "I already have a sample." | |
| DLG-STUDY-006 | промокашка до `STUDY-02` (край из-под совы) | «Из-под совы виден край промокашки. Буквы задом наперёд.» | "The edge of a blotter shows beneath the owl. The letters run backwards." | |
| DLG-STUDY-006B | промокашка после `STUDY-02` | «Промокашка. Отпечатки букв — задом наперёд.» | "The blotter. The letters are printed backwards." | затем `DLG-GLASS-001`, если не звучала у журнала погоды |
| DLG-STUDY-040 | `STUDY-03`: главный отпечаток прочитан целиком (5.4), «Дальше» | «Это рука Тарна. Нотариус — семнадцатого. И завещание — в конце пути, который он проложил для меня.» | "That's Tarn's hand. The notary — on the seventeenth. And the will — at the end of the path he laid for me." | ЗВ 14: сначала текст, потом блокнот |
| DLG-STUDY-007 | эскиз изразцов (→ `CL-SIGNS-1`) | «Эскиз изразцов камина. Знаки, точки, цвета — и стороны света.» | "A sketch of the fireplace tiles. Signs, dots, colours — and the points of the compass." | |
| DLG-STUDY-008 | папка с вырезками, первый осмотр | «Папка с вырезками. Пожар на складе, подлог на сорок тысяч… Это мои дела.» | "A folder of cuttings. A warehouse fire, a forty-thousand fraud… These are my cases." | |
| DLG-STUDY-008-AUTO | `STUDY-03` решена, папку с вырезками не открывали — вырезки приходят в «Документы» сами (решение 99) | «На столе ещё папка с вырезками. Перепишу их в блокнот — на всякий случай.» | "There's a folder of cuttings on the desk too. I'll copy them into my notebook — just in case." | решение 99: `DOC-CLIP-001` — источник `MECH-04` (зона 12) |
| DLG-CLIP-001 | после `DOC-CLIP-001` | «Это же я.» | "That's me." | утв. (библия 13.4) |
| DLG-CLIP-002 | сразу после `CLIP-001` | «Двадцать шесть лет в одной папке с моими делами.» | "Twenty-six years, in one folder with my cases." | |
| DLG-CLIP-003 | сразу после `CLIP-002` | «Мог бы и написать. Хоть строчку за двадцать шесть лет.» | "He could have written. One line in twenty-six years." | |
| DLG-CLIP-004 | после `DOC-CLIP-004` (некролог) | «Некролог тысяча девятьсот второго года. Зачем Тарн хранит его рядом с моими делами?» | "An obituary from nineteen-oh-two. Why does Tarn keep it with my cases?" | |
| DLG-STUDY-009 | фотография Тарна на столе | «Тарн на снимке: белая грива, насмешливый взгляд. Таким я его и запомнила — на ярмарке.» | "Tarn in the photograph: white mane, amused eyes. Just as I remember him — from the fair." | |
| DLG-STUDY-012 | дневник, раскрыт на последней странице | «Последняя запись — вчерашняя. К концу почерк расползается.» | "The last entry is yesterday's. Towards the end the writing sprawls." | затем `DOC-DIARY-1014` → `CL-DIARY-LAST` |
| DLG-STUDY-013 | после `DOC-DIARY-1014` | «"Девочка с ярмарки" — это обо мне. А последняя строка обрывается на полуслове.» | "'The girl from the fair' — that's me. And the last line breaks off mid-word." | |

### 2.8. Кабинет: ниша (v2.1: VP-STUDY-2 слита с VP-STUDY-1, зоны касания те же)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-010 | ниша с кроватью (→ `CL-BED`) | «Постель не тронута. У изголовья два пустых крючка.» | "The bed hasn't been slept in. Two empty hooks by the headboard." | |
| DLG-STUDY-014 | сейф | «Сейф. Кода я не знаю. Пока не знаю.» | "A safe. I don't know the code. Not yet." | |
| DLG-STUDY-015 | книжный шкаф | «Книжный шкаф во всю стену. Часы, механика, звёзды — и ни одного романа. Жаль.» | "A bookcase the length of the wall. Clocks, mechanics, stars — and not a single novel. Pity." | |
| DLG-STUDY-016 | стеклянная дверь террасы, изнутри (П19) | «Стеклянная дверь на террасу. Изнутри открывается — короткий путь на аллею.» | "The glass door to the terrace. It opens from inside — a short cut to the drive." | |
| DLG-ALLEY-012D | VP-ALLEY-1, терраса снаружи после П19 | «Терраса кабинета. Дверь я открыла изнутри — так короче.» | "The study terrace. I opened the door from inside — it's quicker this way." | |

---

## 3. Запертые двери и границы зоны (3 фразы по кругу)

Первое касание — основная (a), дальше b, c, b, c… Все — КЛАРА (мысли), кроме `DLG-BILJ-005`. Двери кабинета секретаря — со стуком (4.3).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-015 | библиотека (П20) без ключа, a | «Библиотека. Заперто, скважина под старинный ключ.» | "The library. Locked — an old-fashioned keyhole." | |
| DLG-HALL-015B | b | «В скважину видны корешки книг. И только.» | "Through the keyhole: the spines of books. Nothing more." | |
| DLG-HALL-015C | c | «Ключ от библиотеки где-то в доме. Тарн бы не запер её навсегда.» | "The library key is somewhere in the house. Tarn wouldn't lock it up for good." | |
| DLG-END2-010 | библиотека с ключом до П21 (`early_lines.library_before_p21`) · ВЕРОНИКА (guarded), от лестницы — видит Клару у двери | «Не сейчас, госпожа Вест. В библиотеку отец без себя никого не пускает. Сперва скажите мне, что с ним.» | "Not now, Miss West. Father lets no one into the library without him. First tell me what has happened to him." | v2.1 Д6 (spec v2.1-E): причина в мире, а не отказ Клары. **Программисту после sync:** `speaker_id: VERONICA`, `style: speech`, `emotion: guarded` (ID прежний, sync служебные поля не меняет). Вероника в холле до П21 на всех уровнях |
| DLG-HALL-014 | лестница (П21) до события, Вероника рядом, a | «Наверху гости. Без слова Вероники — неловко.» | "Guests upstairs. Not without Veronica's word." | |
| DLG-HALL-014B | b | «Вероника стоит у лестницы, как часовой. Без спроса я не поднимусь.» | "Veronica stands by the stairs like a sentry. I won't go up without asking." | |
| DLG-HALL-014C | c | «Лестница никуда не денется. Гости наверху — тоже.» | "The stairs aren't going anywhere. Nor are the guests." | |
| DLG-END2-011 | лестница после П21, `HALL-01` ещё нет (`early_lines.stairs_before_clock`) | «Наверх теперь можно. Но часы в холле молчат — сначала они.» | "I can go up now. But the hall clock is silent — that comes first." | ID — spec B.3 (было `HALL-014D`); `STUDY-02` уже есть по дереву |
| DLG-BILJ-005 | бильярдная (П16), дверь приоткрыта, a · ЮЛИАН (smile), голос из-за двери | «Не сейчас, прошу. Я как раз проигрываю сам себе — и, кажется, выигрываю.» | "Not now, please. I'm busy losing to myself — and winning, I think." | граница зоны; на С — тема у двери (4.4) |
| DLG-BILJ-005B | b | «Тасует колоду одной рукой и делает вид, что меня нет. Не буду мешать — пока.» | "Shuffling a deck one-handed and pretending I'm not here. I won't interrupt — for now." | |
| DLG-BILJ-005C | c | «Бильярдная подождёт. И Юлиан, похоже, тоже.» | "The billiard room can wait. So, it seems, can Julian." | |
| DLG-LIV-030 | музыкальный салон (П17), граница, a | «Музыкальный салон. Музыку, пожалуй, оставлю на потом.» | "The music room. The music, I think, can wait." | |
| DLG-LIV-030B | b | «Ноты подождут. Дело — нет.» | "The notes can wait. The case can't." | |
| DLG-LIV-030C | c | «Пианола и шкатулки молчат. Пусть пока молчат.» | "The pianola and the music boxes are silent. Let them be, for now." | |
| DLG-LIV-031 | оранжерея (П11), a | «Стеклянная дверь в оранжерею разбухла от сырости. Не открыть.» | "The glass door to the orangery has swollen with the damp. It won't open." | |
| DLG-LIV-031B | b | «Силой тут не взять: стекло лопнет раньше, чем дверь.» | "Force won't do it: the glass would go before the door." | |
| DLG-LIV-031C | c | «За стеклом зелень и лейки. Войду, когда придумаю как.» | "Greenery and watering cans behind the glass. I'll get in once I work out how." | |
| DLG-STUDY-011 | смежная дверь к секретарю (П26), a | «Дверь к секретарю. Заперто. Скважина плоская, странная.» | "The door through to the secretary's. Locked. A flat, odd keyhole." | |
| DLG-STUDY-011B | b | «Ключа под такую скважину я не видела. Скорее пластина, чем ключ.» | "I've never seen a key for a slot like that. More a plate than a key." | |
| DLG-STUDY-011C | c | «С той стороны — кабинет секретаря. С этой — тишина.» | "The secretary's office lies beyond. On this side — silence." | словарь |
| DLG-KIT-120 | погреб (П24) до `KIT-01`, a | «Дверь в погреб. Заперто. Ключ, надо думать, у Марты на поясе.» | "The cellar door. Locked. The key's on Martha's belt, I'd imagine." | |
| DLG-KIT-120B | b | «Из-под двери тянет холодом и сыростью.» | "Cold, damp air seeps from under the door." | |
| DLG-KIT-120C | c | «Погреб подождёт. Вино мне сейчас ни к чему.» | "The cellar can wait. I've no need of wine just now." | |
| DLG-KIT-120D | погреб после `KIT-01`, заменяет a | «Лишний провод уходит туда, вниз. А погреб заперт. Запомню.» | "The spare wire runs down there. And the cellar's locked. I'll remember that." | |
| DLG-KIT-121 | кладовая, a | «Кладовая на замке. Марта своё хозяйство бережёт — и правильно.» | "The pantry's locked. Martha guards her stores — and quite right too." | |
| DLG-KIT-121B | b | «Пахнет яблоками и мылом. И только.» | "A smell of apples and soap. Nothing more." | |
| DLG-KIT-121C | c | «В кладовую — только вместе с Мартой.» | "The pantry — only with Martha." | |

Конец зоны: когда пройдены обе ветки (ключ библиотеки и разрешение Вероники), касание библиотеки или лестницы → экран `UI-END2-*` (11).

---

## 4. Разговоры

Экран тем — как в зоне 1. Невыбранные темы ворот и крыльца переезжают к Марте на кухню. Подписи тем — 4.6. Новая тема у каждого из домашних — «Что вы думаете?»: так версии доски сначала звучат в мире (8.1).

### 4.1. Марта — кухня (VP-KIT-1, с первого входа до конца зоны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-001 | вступление, первый вход · МАРТА (upset) | «Без десяти девять это было. Я хозяину чай заваривала — и тут звонок: гостиная.» | "Ten to nine, it was. I was brewing the master's tea — and then the bell went: drawing room." | v2.1 (библия 13.7 — смысл тот же): 20:50, звонок «Гостиная» |
| DLG-KIT-002 | вступление · МАРТА (upset) | «Я туда — а там ни души. Вернулась, налила чай да отнесла хозяину в кабинет.» | "Off I went — not a soul. Came back, poured the tea and took it to the master in the study." | факты `fact.martha.bell`, `fact.tea_at_21` — отдельными фразами |
| DLG-KIT-003 | вступление · МАРТА (upset) | «С того вечера флажок так и висит. А дёрнешь шнур в гостиной — тишина, хоть плачь.» | "That flag's been down ever since. And pull the cord in there — not a sound, I could weep." | |
| DLG-KIT-004 | вступление · КЛАРА (мысли, thoughtful) | «Звонили из пустой комнаты. Кто же звонил, если там никого не было?» | "A bell from an empty room. Who rang it, if nobody was there?" | v2.1 Д10: было «Или не из комнаты?» — подсказывало ответ `KIT-01`; цель `S-04` |
| DLG-KIT-010 | MARTHA.book (сразу) · МАРТА (neutral) | «Хозяин даёт мне на неделю, а я записываю — до кроны. Проверяйте, раз уж вы из страховой, мне скрывать нечего.» | "The master gives me the week's money, and I write down every crown. Check it, since you're from the insurers — I've nothing to hide." | `KIT-02` открывается после `KIT-01` |
| DLG-KIT-014 | первый осмотр книги Марты (`DLG-KIT-103`), Марта на кухне, один раз · МАРТА (neutral) | «Каждую неделю хозяин даёт мне на дом — на хлеб, свечи, почту. Сколько дал, сколько ушло — всё тут.» | "Every week the master gives me money for the house — bread, candles, the post. What he gave, what went — it's all in here." | v3 (зам. 9); сумма — только на странице (values) |
| DLG-KIT-011 | MARTHA.book · МАРТА (neutral) | «На почту я хожу, я. А что в письмах — то не моё дело, я и не спрашиваю.» | "I'm the one who goes to the post. What's in the letters is none of my business — I don't ask." | библия 6.1 |
| DLG-KIT-012 | `KIT-02`: игрок назвал получателя по имени · КЛАРА (мысли, calm) | «Может быть. Но в бумагах имени нет — только метка.» | "Maybe. But the papers give no name — only a mark." | словарь (метка) |
| DLG-KIT-020 | MARTHA.meter (страница книги получена) · МАРТА (neutral) | «Это служебный телефон, что у господина Рома в кабинете. Хозяин велел каждый вечер счётчик списывать — вот я и списываю.» | "That's the works telephone, in Mr Rom's office. The master had me copy down the meter every evening — so I do." | |
| DLG-KIT-021 | MARTHA.meter · КЛАРА (мысли, thoughtful) | «Тарн сверяет всё. Привычка, которая мне по душе.» | "Tarn checks everything. A habit after my own heart." | |
| DLG-KIT-030 | MARTHA.barrel (после `KIT-01`) · МАРТА (neutral) | «Кадку-то я в восемь вылила. Хозяин за ужином сказал: к ночи польёт. А полная — она приямок у погреба заливает.» | "I emptied the barrel at eight. The master said at dinner it'd rain by night. And when it's full it floods the cellar steps." | библия 6.2 (20:00) |
| DLG-KIT-031 | MARTHA.barrel · МАРТА (neutral) | «Так и в книге записано. Я ж всё записываю.» | "It's in the book, right enough. I write everything down." | |
| DLG-KIT-040 | MARTHA.dinner (сразу) · МАРТА (neutral) | «За ужином хозяин сказал: исправлю старую несправедливость. И что нотариус приедет семнадцатого.» | "At dinner the master said: I'll put an old wrong right. And that the notary comes on the seventeenth." | `fact.tarn.dinner` |
| DLG-KIT-041 | MARTHA.dinner · МАРТА (guarded) | «Вероника вспылила и ушла из-за стола. А господин Юлиан опять денег просил… Не моё это дело.» | "Veronica flared up and left the table. And Mr Julian asked for money again… Not that it's my business." | |
| DLG-KIT-042 | MARTHA.dinner · МАРТА (neutral) | «А господин Ром без четверти восемь при мне пальто надел.» | "And at a quarter to eight Mr Rom put his coat on, right in front of me." | |
| DLG-KIT-043 | MARTHA.dinner · МАРТА (neutral) | «"В город, — говорит, — телеграмму нотариусу. Вернусь последним автобусом".» | "'Into town,' says he, 'a telegram for the notary. I'll be back on the last bus.'" | LL-5, та же версия, что у фонтана |
| DLG-KIT-044 | MARTHA.dinner · КЛАРА (мысли, calm) | «Без четверти восемь — 19:45. Время — это факт. Запишу чернилами.» | "A quarter to eight — 19:45. A time is a fact. That goes down in ink." | |
| DLG-KIT-045 | MARTHA.theory (после `PIER-01`, spec H.1) · КЛАРА (calm) | «Марта, а вы сами что думаете — что с ним случилось?» | "Martha, what do you think happened to him?" | версия А доски (Н, С); тема есть на всех уровнях |
| DLG-KIT-046 | MARTHA.theory · МАРТА (upset) | «Пошёл к озеру ночью, в самый дождь, и пальто там бросил… Утонул, бедный. Господи, и сказать-то страшно.» | "Went down to the lake at night, in the pouring rain, and left his coat there… Drowned, poor soul. Lord, it's dreadful even to say it." | фразы а, б, в доски — дословно; Марта видела пальто с дороги, о дожде знает (`KIT-030`) |
| DLG-KIT-050 | MARTHA.things (после П18) · КЛАРА (calm) | «Марта, где Тарн держит своё пальто?» | "Martha, where does Tarn keep his coat?" | |
| DLG-KIT-051 | MARTHA.things · МАРТА (neutral) | «В кабинете, в нише у кровати, на крючках. В прихожей он своё отродясь не вешал.» | "In the study, in the alcove by his bed, on the hooks. He's never once hung his things in the hall." | `fact.tarn.coat`; словарь |
| DLG-KIT-060 | MARTHA.teapot (чайник осмотрен) · МАРТА (guarded) | «Хозяйский чайник я не трогала. Утром не до того было — сами знаете.» | "I haven't touched the master's teapot. There was no time this morning — you know how it was." | |
| DLG-KIT-070 | MARTHA.seating (карточки осмотрены) · КЛАРА (calm) | «Карточки на столе в столовой — со вчерашнего ужина?» | "The place cards in the dining room — from last night?" | |
| DLG-KIT-071 | MARTHA.seating · МАРТА (neutral) | «С ужина, да. Хозяин их сам ставит и сам убирает. Я их и пальцем не трогаю.» | "From dinner, yes. The master sets them out and clears them himself. I never lay a finger on them." | `fact.tarn.seating` |
| DLG-KIT-080 | MARTHA.where (сразу) · МАРТА (neutral) | «Доктор с барышней Идой у себя наверху. Вероника велела их не тревожить.» | "The doctor and Miss Ida are in their rooms upstairs. Veronica said they're not to be disturbed." | |
| DLG-KIT-081 | MARTHA.where · МАРТА (neutral) | «Господин Юлиан в бильярдной — где ж ещё. А господин Ром у себя, при бумагах.» | "Mr Julian's in the billiard room — where else. And Mr Rom's in his office, with his papers." | |
| DLG-DIN-001 | MARTHA.cups (столовая осмотрена) · МАРТА (neutral) | «У каждого в семье своя чашка, со своим узором. Хозяин и мне подарил — сорок лет ведь служу.» | "Everyone in the family has their own cup, with its own pattern. The master gave me one too — forty years I've served here." | v2.1 (библия 13.7 — смысл тот же) |
| DLG-DIN-002 | MARTHA.cups · МАРТА (neutral) | «А свою он всегда к себе в кабинет носит.» | "And his own he always takes to the study." | обязательное знание; копии в мире — пустое место в буфете и чашка на столе Тарна |
| DLG-KIT-090 | прощание · МАРТА (neutral) | «Я тут, при плите. Спрашивайте, если что, — я никуда не денусь.» | "I'll be here at the stove. Just ask — I'm not going anywhere." | |

Переезжают с крыльца без изменений: `DLG-PORCH-030…032`.

### 4.2. Вероника — холл, у лестницы и телефона (с входа до П21)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-VER-001 | вступление · ВЕРОНИКА (guarded) | «Госпожа Вест. Я у телефона — жду звонков. Вряд ли приятных.» | "Miss West. I'm by the telephone, waiting for calls. Hardly pleasant ones." | |
| DLG-VER-010 | VERONICA.police · ВЕРОНИКА (neutral) | «В восемь я звонила инспектору. Ответ, полагаю, вам уже передали: ждать двое суток.» | "At eight I rang the inspector. I expect you've heard the answer: wait two days." | `fact.veronica.police`; «полагаю» — Клара могла не слышать `INTRO-007` |
| DLG-VER-011 | VERONICA.police · КЛАРА (calm) | «А вы сами — верите в прогулку?» | "And you — do you believe in the stroll?" | |
| DLG-VER-012 | VERONICA.police · ВЕРОНИКА (guarded) | «Я верю в то, что можно доказать, госпожа Вест.» | "I believe in what can be proved, Miss West." | |
| DLG-VER-013 | VERONICA.police · КЛАРА (мысли, thoughtful) | «Доказательства. Что ж, значит, разговор у нас ещё будет.» | "Proof. Well then — we'll be talking again." | |
| DLG-VER-014 | VERONICA.theory (сразу) · КЛАРА (calm) | «Что, по-вашему, случилось с отцом?» | "What do you think happened to your father?" | версия Б доски (все уровни) |
| DLG-VER-015 | VERONICA.theory · ВЕРОНИКА (guarded) | «Отец уехал, только и всего. Давно собирался — от нас всех. Ещё за ужином сказал: исправлю старую несправедливость.» | "Father has gone away, that's all. He'd been meaning to for a long time — away from all of us. He said so at dinner: I'll put an old wrong right." | без «23:10» (поправка 1); о пальто Вероника не знает; фраза б опровергается `CL-NOTARY-NOTE` или `CL-DIARY-LAST` (spec v2.1-E Д3) |
| DLG-VER-020 | VERONICA.upstairs (или касание лестницы при ней) · КЛАРА (calm) | «Можно подняться наверх?» | "May I go upstairs?" | |
| DLG-VER-021 | VERONICA.upstairs · ВЕРОНИКА (guarded) | «Наверху гости. Пока отец, как уверяет полиция, "просто гуляет", тревожить их я не позволю.» | "There are guests upstairs. While Father is, as the police assure us, 'just out walking', I won't have them disturbed." | |
| DLG-VER-030 | VERONICA.meeting (после `HALL-004`) · КЛАРА (calm) | «Вы говорили по телефону о какой-то встрече?» | "You mentioned some meeting on the telephone?" | |
| DLG-VER-031 | VERONICA.meeting · ВЕРОНИКА (guarded) | «Дела фабрики. Они не ждут — даже сегодня. Особенно сегодня.» | "Factory business. It doesn't wait — not even today. Least of all today." | |
| DLG-VER-032 | VERONICA.meeting · ВЕРОНИКА (guarded) | «А страховой это, уж простите, не касается.» | "And that, forgive me, is no concern of the insurers." | |
| DLG-VER-040 | VERONICA.prints (после `ALLEY-01`) · ВЕРОНИКА (neutral) | «Утром я выходила к крыльцу — искала отца. К озеру не спускалась.» | "This morning I went out front, looking for Father. I didn't go down to the lake." | |
| DLG-VER-090 | прощание · ВЕРОНИКА (neutral) | «Я здесь, у телефона. Если понадоблюсь.» | "I'll be here by the telephone. Should you need me." | |

### 4.3. Феликс — дверь кабинета секретаря (VP-CORR-1)

Тап по двери → стук (`UI-KNOCK`, звук и субтитр) → ответ. Пока дверь закрыта, подпись говорящего — `ui.speaker.voice_door` «Голос за дверью»; под дверью полоска света и тень (дизайн). Когда дверь приоткрывается на ладонь, подпись — «Феликс», портрет в проёме: пол-лица и платок. На каждом `FELIX-005` — анимация: протирает пальцы платком. Феликс в кабинет Тарна при Кларе не входит.

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORR-010 | дверь секретаря до `EV-STUDY-OPEN`, a · КЛАРА (мысли, calm), после стука | «Дверь рядом с кабинетом Тарна. Стучу — не открывают. За дверью шуршат бумаги.» | "The door beside Tarn's study. I knock — no answer. Papers rustle inside." | ЗВ 1 |
| DLG-CORR-010B | b | «Шуршание на миг стихло. И снова.» | "The rustling stops for a moment. Then starts again." | |
| DLG-CORR-010C | c | «Кто-то работает. Сначала — кабинет Тарна.» | "Someone's working. Tarn's study first." | было «Ключи — всё к нему» (непонятно без контекста) |
| DLG-FELIX-001 | `EV-STUDY-OPEN`, один раз; дверь секретаря открывается, Феликс выходит в коридор · ФЕЛИКС (smile) | «Открыли? Надо же. Хозяин, представьте, и мне не сказал нового кода от ящика с ключами.» | "You got it open? Well, well. The master, if you please, didn't give even me the new code to the key box." | словарь |
| DLG-FELIX-002 | то же · КЛАРА (calm) | «Ящик в сторожке ждал гостя с поезда. Меня.» | "The box in the gatehouse was waiting for the guest off the train. Me." | |
| DLG-FELIX-003 | то же · ФЕЛИКС (smile) | «Тогда примите мои поздравления, госпожа Вест. Не смею мешать.» | "Then my congratulations, Miss West. I shan't be in your way." | уходит к себе |
| DLG-FELIX-004 | то же · КЛАРА (мысли, thoughtful) | «Улыбается вежливо. А глаза тем временем считают.» | "A polite smile. And all the while the eyes are doing sums." | |
| DLG-CORR-020 | тап по двери после `EV-STUDY-OPEN`, первая реплика после стука · КЛАРА (calm) | «Господин Ром?» | "Mr Rom?" | **программисту (QA С2):** говорит Клара — подпись `speaker.CLARA`, портрет Клары. Подпись `ui.speaker.voice_door` — только у реплик `speaker_id: FELIX`, пока дверь закрыта (`DLG-FELIX-005` до приоткрытия); после — «Феликс» |
| DLG-FELIX-005 | вступление: сначала голос за дверью, затем дверь приоткрывается · ФЕЛИКС (smile) | «Госпожа Вест? Простите великодушно, не приглашаю: бумаги разложены по всему столу.» | "Miss West? Do forgive me for not asking you in: there are papers all over the desk." | |
| DLG-FELIX-010 | FELIX.telegram · КЛАРА (calm) | «Что было в телеграмме нотариусу?» | "What was in the telegram to the notary?" | |
| DLG-FELIX-011 | FELIX.telegram · ФЕЛИКС (smile) | «Подтверждение, только и всего: семнадцатое, как условились.» | "A confirmation, nothing more: the seventeenth, as agreed." | |
| DLG-FELIX-012 | FELIX.telegram · ФЕЛИКС (smile) | «Сдал на телеграфе сам. Квитанция где-то здесь, среди бумаг, — если вам угодно.» | "I handed it in at the telegraph office myself. The receipt is here somewhere, among the papers — if you wish." | ложь |
| DLG-FELIX-020 | FELIX.lake (после `PIER-01`) · КЛАРА (calm) | «Тарн часто ходил к озеру?» | "Did Tarn often go down to the lake?" | |
| DLG-FELIX-021 | FELIX.lake · ФЕЛИКС (guarded) | «Каждое утро, с удочкой. Туман, скользкие доски… В его годы, боюсь, это неосторожно.» | "Every morning, with his rod. Mist, slippery boards… In his years, I fear, it's hardly wise." | |
| DLG-FELIX-022 | FELIX.lake · ФЕЛИКС (guarded) | «Простите. Не хочу об этом думать — а не думать, увы, не выходит.» | "Forgive me. I'd rather not think about it — though, alas, I can't help it." | оговорки о пальто нет |
| DLG-FELIX-023 | FELIX.theory (сразу) · КЛАРА (calm) | «А вы что думаете, господин Ром?» | "And what do you think, Mr Rom?" | версия Г доски (все уровни) |
| DLG-FELIX-024 | FELIX.theory · ФЕЛИКС (smile) | «Пошёл гулять, как всегда. Он, знаете ли, каждый день ходит к озеру. А к мосткам с тех пор никто не ходил — в такую-то сырость.» | "Went for a walk, as ever. He goes down to the lake every day, you see. And nobody's been down to the pier since — not in this damp." | без «до дождя» (поправка 2) и без пальто (дом о нём не знает, решение 3) |
| DLG-FELIX-030 | FELIX.shed (после `Q-SHED`) · КЛАРА (calm) | «Ключ от лодочного сарая у вас?» | "Do you have the boathouse key?" | |
| DLG-FELIX-031 | FELIX.shed · ФЕЛИКС (smile) | «Увы, нет. Хозяин держит его в мастерской — при себе, так сказать.» | "Alas, no. The master keeps it in the workshop — close to hand, as it were." | |
| DLG-FELIX-040 | FELIX.prints (после `ALLEY-01`) · ФЕЛИКС (smile) | «К мосткам? В такую сырость? Помилуйте, я человек кабинетный.» | "Down to the pier? In this damp? Good heavens, I'm an indoor man." | ложь (акт V) |
| DLG-FELIX-050 | FELIX.office · КЛАРА (calm) | «Можно взглянуть на ваш кабинет?» | "May I look at your office?" | |
| DLG-FELIX-051 | FELIX.office · ФЕЛИКС (smile) | «Бумаги фабрики, госпожа Вест. Без позволения хозяина — увы, никак.» | "Factory papers, Miss West. Without the master's leave — alas, I couldn't." | |
| DLG-FELIX-060 | FELIX.bus · КЛАРА (calm) | «Каким автобусом вы вернулись?» | "Which bus did you come back on?" | |
| DLG-FELIX-061 | FELIX.bus · ФЕЛИКС (smile) | «Последним, из города. Он останавливается прямо у ворот — очень удобно.» | "The last one, from town. It stops right at the gate — most convenient." | |
| DLG-FELIX-062 | FELIX.bus · ФЕЛИКС (smile) | «Расписание висит в холле, у телефона. Сверьте, если угодно, — я не обижусь.» | "The timetable hangs in the hall, by the telephone. Do check, if you like — I shan't be offended." | |
| DLG-FELIX-090 | прощание · ФЕЛИКС (smile), дверь закрывается, щёлкает замок | «Бумаги ждут, госпожа Вест. К вашим услугам — в другой раз.» | "The papers are waiting, Miss West. At your service — another time." | |

Переезжает с фонтана без изменений: `DLG-FOUNT-030`. Ни одна тема Феликса ничего не открывает (тема `FELIX.theory` даёт версию на доску).

### 4.4. Юлиан — дверь бильярдной

**v2.1 (решение директора 10):** Юлиан **виден в щели приоткрытой двери на всех уровнях** (≥ 3 м, spec v2.1-B.4): у стола, тасует колоду одной рукой. Голос — новый. На Л и Н — граница `DLG-BILJ-005` (3) и первая мысль `DLG-BILJ-009`. **На С** после первого касания у двери есть тема `JULIAN.theory`.

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BILJ-009 | первый взгляд в щель бильярдной (VP-DIN-1), все уровни, один раз · КЛАРА (мысли, thoughtful) | «В щель видно бильярдный стол. Молодой человек тасует колоду одной рукой — ловко, будто от скуки.» | "Through the gap, a billiard table. A young man shuffling a deck one-handed — deftly, as if out of boredom." | v2.1; Клара не называет его по имени: тема `MARTHA.guests` необязательна |

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BILJ-008 | JULIAN.theory, С, звучит первой · КЛАРА (calm) | «Юлиан, что, по-вашему, случилось с дядей?» | "Julian, what do you think happened to your uncle?" | v2.0-сверка: было `BILJ-006` |
| DLG-BILJ-006 | JULIAN.theory, С, после `BILJ-008` · ЮЛИАН (smile), голос из-за двери | «Дядя выпил свой чай и лёг пораньше, у себя в нише. А утром ушёл сам — он же встаёт затемно. Всё просто.» | "Uncle drank his tea and turned in early, in his alcove. Then went out on his own in the morning — he's up before dawn. Simple." | версия Ю; фраза б опровергается `CL-BED` или `INF-ASLEEP-AT-DESK` (spec v2.1-E Д2); ID — spec 5.11 v2, values `versions_def.JULIAN.line` (было `BILJ-007`); прикрытие визита в 00:30 |
| DLG-BILJ-031 | JULIAN.night, акт V · ЮЛИАН (smile) | «Около половины двенадцатого заглянул Феликс. Мокрый: "Только что с автобуса".» | "About half past eleven Felix looked in. Soaked. 'Just off the bus.'" | в данных зоны 2 не звучит |

### 4.5. П21 — Вероника пускает наверх (тема «Это не прогулка», после `CASE-01`)

Порядок показа: 001, 002, 006, 007, 003, 008, 009, 004, 005. `STUDY-02` к этому моменту всегда решена (дерево).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-P21-001 | ВЕРОНИКА (neutral) | «Вы хотели меня видеть, госпожа Вест?» | "You wanted to see me, Miss West?" | утв. |
| DLG-P21-002 | КЛАРА (calm) | «Пальто вашего отца сухое. А ночью шёл дождь.» | "Your father's coat is dry. And it rained in the night." | абзац 1 отчёта |
| DLG-P21-006 | ВЕРОНИКА (surprised) | «Его пальто? Где?» | "His coat? Where?" | |
| DLG-P21-007 | КЛАРА (calm) | «На мостках. Я просила Марту молчать, пока не осмотрю.» | "On the pier. I asked Martha to say nothing until I'd looked." | |
| DLG-P21-003 | КЛАРА (calm) | «На дне его чашки горький осадок. И он ждал нотариуса.» | "There's a bitter residue at the bottom of his cup. And he was expecting the notary." | абзац 3 |
| DLG-P21-008 | КЛАРА (calm) | «А мне он оставил записку в "Полночи". Путь по дому — для меня.» | "And he left me a note inside Midnight. A path through the house — for me." | |
| DLG-P21-009 | ВЕРОНИКА (guarded) | «Его почерк. Значит, он и правда звал вас сюда… а не нас.» | "His handwriting. So he really did call you here… and not us." | |
| DLG-P21-004 | ВЕРОНИКА (upset) | «Значит… не прогулка.» | "Then… it wasn't a stroll." | |
| DLG-P21-005 | ВЕРОНИКА (neutral) | «Комнаты гостей наверху. Смотрите, что нужно. Если спросят — скажете, что я разрешила.» | "The guest rooms are upstairs. Look wherever you need. If anyone asks — I allowed it." | |

### 4.6. Подписи тем (`ui/strings.yaml`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| topic.martha.book | MARTHA.book | Книга | The book | |
| topic.martha.meter | MARTHA.meter | Счётчик | The meter | |
| topic.martha.barrel | MARTHA.barrel | Кадка | The barrel | |
| topic.martha.dinner | MARTHA.dinner | Вчерашний ужин | Last night's dinner | |
| topic.martha.things | MARTHA.things | Вещи хозяина | The master's things | |
| topic.martha.teapot | MARTHA.teapot | Чайник | The teapot | |
| topic.martha.seating | MARTHA.seating | Рассадка | The place cards | |
| topic.martha.where | MARTHA.where | Где все? | Where is everyone? | |
| topic.martha.cups | MARTHA.cups | Чашки | The cups | |
| topic.martha.theory | MARTHA.theory | Что с хозяином? | What happened to him? | v2.0 |
| topic.veronica.police | VERONICA.police | Полиция | The police | |
| topic.veronica.upstairs | VERONICA.upstairs | Наверх | Upstairs | |
| topic.veronica.meeting | VERONICA.meeting | Встреча | The meeting | |
| topic.veronica.prints | VERONICA.prints | Следы у тропы | Prints on the path | |
| topic.veronica.theory | VERONICA.theory | Что вы думаете? | What do you think? | v2.0 |
| topic.veronica.notstroll | П21 | Это не прогулка | This was no stroll | |
| topic.veronica.bye | прощание | Не буду мешать | I'll leave you be | |
| topic.felix.telegram | FELIX.telegram | Телеграмма | The telegram | |
| topic.felix.lake | FELIX.lake | Озеро | The lake | |
| topic.felix.shed | FELIX.shed | Сарай | The boathouse | |
| topic.felix.prints | FELIX.prints | Следы у тропы | Prints on the path | |
| topic.felix.office | FELIX.office | Ваш кабинет | Your office | |
| topic.felix.bus | FELIX.bus | Автобус | The bus | |
| topic.felix.theory | FELIX.theory | Что вы думаете? | What do you think? | v2.0 |
| topic.felix.bye | прощание | Благодарю | Thank you | |
| topic.julian.theory | JULIAN.theory, С | Что с дядей? | About your uncle | v2.0 |
| topic.julian.bye | прощание, С | Не буду мешать | I'll leave you be | v2.0 |

### 4.7. Дом живёт: одноразовые реакции на находки Клары

Персонаж говорит первым, когда Клара в следующий раз входит в его точку после события; 1–2 реплики, без спойлеров. Никто не говорит о том, чего не мог видеть или слышать. Одиннадцатая реакция — звук машинки за дверью Феликса (`sfx.felix.typewriter_stop`, 11.1).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HOOK-001 | баночка взята, следующий вход на кухню · МАРТА (neutral) | «Баночку мою взяли? Берите, берите. Только скажите потом, что там такое.» | "Took my jar, did you? Go on, take it. Just tell me after what it's for." | Марта видит пустое место на полке |
| DLG-HOOK-002 | `KIT-01`, следующий вход на кухню · МАРТА (surprised) | «Звенит!.. Сорок лет щит ни разу не ломался — ни разу. А тут на тебе.» | "It's ringing!.. Forty years that board never once broke — not once. And now this." | |
| DLG-HOOK-003 | `LIV-01`, следующее касание Вероники (вместо вступления) · ВЕРОНИКА (guarded) | «Это вы стучали у камина? Отец не любит, когда трогают его вещи.» | "Was that you knocking about at the fireplace? Father doesn't like his things touched." | камин из холла не виден (`slice-02-layout-actual.md`: камин на южной стене гостиной, вход из холла под углом); Вероника у телефона в соседней комнате **слышала** стук изразцов |
| DLG-HOOK-004 | `LIV-02`, следующее касание Вероники (вместо вступления, как `HOOK-003`) · ВЕРОНИКА (upset) | «Это шкатулка щёлкнула? Отец когда-то показывал мне её секрет. Мне было лет пять.» | "Was that the box clicking? Father showed me its secret once. I was about five." | v2.1 Д8: опора — звук (щелчок дна слышен из холла, как стук изразцов), а не груз: что груз лежал в шкатулке, Вероника не знает. Возраст — библия 7.4; секрет она **помнит** (запас акта IV). **ЛД/программисту:** триггер `HOOK-004` в `slice_02.yaml` — `on: talk, npc: VERONICA, when: solved.PZ-LIV-02` |
| DLG-HOOK-005 | `HALL-01`, сразу после боя, в холле · МАРТА (surprised), входит из кухни | «Пошли! Хозяин бы…» | "Going again! The master would…" | обрыв, как в дневнике |
| DLG-HOOK-006 | то же · ВЕРОНИКА (upset) | «На секунду я подумала — это он.» | "For a second I thought it was him." | |
| DLG-HOOK-007 | то же · ФЕЛИКС (smile), дверь секретаря приоткрыта, виден в проёме | «Часы? Удивительно. Хозяин, сколько я помню, никому не позволял их трогать.» | "The clock? Remarkable. As long as I can remember, the master never let anyone touch it." | протирает пальцы платком |
| DLG-HOOK-009 | третий вход на кухню · МАРТА (neutral) | «Обед я всё одно сварю. Вернётся хозяин — а есть нечего? Не бывать такому.» | "I'll cook lunch all the same. The master comes back and nothing to eat? Not while I'm here." | |
| DLG-HOOK-010 | проход холла после `CASE-01`, до П21 · ВЕРОНИКА (guarded), по телефону, субтитр без портрета | «…Нет, не нашли. Да. Я позвоню.» | "…No, not found. Yes. I'll ring." | |
| DLG-HOOK-011 | касание двери бильярдной после `HALL-01` · ЮЛИАН (smile), голос из-за двери | «Часы пошли? Значит, кто-то в доме ещё играет по правилам дяди.» | "The clock's going? So someone in this house still plays by uncle's rules." | вместо `BILJ-005` один раз |
| DLG-HOOK-012 | П18 открыт, следующий вход на кухню · МАРТА (guarded) | «Открыли кабинет?.. Я туда с утра так и не входила. Там всё… как было?» | "You've opened the study?.. I haven't been in since this morning. Is everything… as it was?" | v2.1; Марта утром смотрела только через стекло (`GATEM-021`) |
| DLG-HOOK-013 | кочерга взята, следующий вход на кухню · МАРТА (surprised) | «С кочергой? Господь с вами, от кого ж тут обороняться?» | "With a poker? Heavens, who is there to fend off in this house?" | v2.1; Марта видит кочергу в руке |
| DLG-HOOK-014 | проба взята (`STUDY-01`), следующий вход на кухню · МАРТА (upset) | «Это вы осадок в мою баночку собрали? Ох… Не нравится мне это, ох не нравится.» | "You've put that sediment in my jar? Oh… I don't like it. I don't like it one bit." | v2.1; без вывода |
| DLG-HOOK-015 | `KIT-02` решена, следующий вход на кухню · МАРТА (guarded) | «Кассу мою пересчитали? Сошлось ведь, до кроны. А что в письмах — не моё дело, я уж говорила.» | "Counted my money, did you? It balances, to the crown. And the letters are none of my business — I said so." | v2.1; конверты не объясняет (эпилог) |
| DLG-HOOK-016 | `STUDY-02`, следующий стук в дверь секретаря, до приоткрытия · ФЕЛИКС (smile) | «Я слышал, как зажужжала "Полночь". Хозяин, представьте, при мне её ни разу не заводил.» | "I heard Midnight whirring. The master, if you please, never once wound her in my presence." | v2.1; смежная дверь — звук слышен; вместо `FELIX-005` один раз |
| DLG-HOOK-017 | `DIN-01`, следующее касание Вероники (вместо вступления) · ВЕРОНИКА (guarded) | «Это буфет щёлкнул? Я девочкой всё гадала, что отец прячет за той дверцей.» | "Was that the dresser? As a girl I always wondered what Father kept behind that door." | v2.1; опора — звук, как `HOOK-003` |
| DLG-HOOK-018 | `HALL-01`, касание двери бильярдной после `HOOK-011` · ЮЛИАН (smile) | «Дядя в детстве заставлял меня их заводить. Каждое воскресенье. Я эти часы ненавидел.» | "Uncle made me wind that clock when I was a boy. Every Sunday. I hated it." | v2.1; детство Юлиана в доме — библия 4 (код сейфа «с детства»), сейф не назван |
| DLG-HOOK-019 | пятый вход на кухню · МАРТА (upset) | «Хозяин всегда говорил… говорит. Говорит, конечно. Ох, что это я опять.» | "The master always said… says. Says, of course. Oh, there I go again." | v2.1; оговорка, как `INTRO-012`; не факт |
| DLG-HOOK-020 | после `CASE-01`, второй проход холла до П21 · ВЕРОНИКА (guarded), по телефону, субтитр без портрета | «…Нет, пока ничего. Да. Я сама вам позвоню.» | "…No, nothing yet. Yes. I'll ring you myself." | v2.1; после `HOOK-010` |
| DLG-HOOK-021 | касание двери кабинета секретаря после `HALL-01`, если `HOOK-007` не было видно · КЛАРА (мысли, thoughtful) | «Машинка за дверью смолкла. Меня слушают.» | "The typewriter behind the door has stopped. Someone's listening." | v2.1; звук `sfx.felix.typewriter_stop` |

### 4.8. Дом живёт: осмотр вещей и фон (v2.1)

Вещи «просто жизни» (spec v2.1-D, ЛД 2.1–2.6): касание даёт одну мысль Клары, без «?» и без записи в блокнот. Фон — реплики персонажа без окна диалога, строкой внизу, не чаще раза в 3–4 минуты, пока Клара в его комнате; ни одна не содержит фактов загадок. Что можно и нельзя ставить — spec v2.1-D.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIFE-001 | VP-HALL-1, записная книжка Вероники у телефона (страница без цифр) · КЛАРА (мысли, thoughtful) | «Записная книжка у телефона, вся в закладках. Здесь ведут дела, а не болтают.» | "A notebook by the telephone, bristling with bookmarks. Business gets done here, not small talk." | без слов на странице (spec v2.1-D) |
| DLG-LIFE-002 | VP-HALL-1, шаги и скрип двери наверху · КЛАРА (мысли, calm) | «Наверху скрипнула дверь. Гости не спят.» | "A door creaked upstairs. The guests aren't sleeping." | звук, раз за зону |
| DLG-LIFE-003 | VP-HALL-1, ваза с поздними астрами · КЛАРА (мысли, calm) | «Поздние астры. Лепестки уже осыпаются на столик — их никто не сметает.» | "Late asters. The petals are already dropping on the table — and nobody sweeps them up." | |
| DLG-LIFE-004 | VP-LIV-1, открытки к 70-летию на каминной полке или столике · КЛАРА (мысли, thoughtful) | «Поздравления к семидесяти годам. Вчера здесь был праздник. А сегодня — тишина.» | "Cards for a seventieth birthday. Yesterday there was a party here. Today — silence." | библия 1; без имён и дат |
| DLG-LIFE-005 | VP-LIV-1, бирки с номерами на часах коллекции · КЛАРА (мысли, calm) | «На каждых часах — бирка с номером. Кто-то составляет опись коллекции.» | "A numbered tag on every clock. Someone's cataloguing the collection." | бирки без инициалов (spec v2.1-D) |
| DLG-LIFE-006 | VP-LIV-1, корзина с вязанием Марты · КЛАРА (мысли, calm) | «Вязание на подлокотнике. Спицы брошены посреди ряда.» | "Knitting on the arm of the sofa. The needles dropped mid-row." | |
| DLG-LIFE-007 | VP-LIV-1, кресло с пледом и раскрытой книгой · КЛАРА (мысли, calm) | «Книга раскрыта корешком вверх. Кто-то читал — и так и не дочитал.» | "A book left open, spine up. Someone was reading — and never finished." | |
| DLG-LIFE-008 | VP-DIN-1, ленточка от подарка на стуле · КЛАРА (мысли, thoughtful) | «На стуле — ленточка от подарка. Праздник оборвался на полуслове.» | "A ribbon from a present on a chair. The party broke off mid-sentence." | |
| DLG-LIFE-009 | VP-KIT-1, кастрюля на плите · КЛАРА (мысли, calm) | «На плите что-то булькает, пахнет луком. Марта стряпает, как будто всё как всегда.» | "Something bubbling on the stove, a smell of onions. Martha's cooking as if nothing had happened." | |
| DLG-LIFE-010 | VP-KIT-1, кошка на табурете (ЛД 2.5) · КЛАРА (мысли, calm) | «Кошка. Ей одной в этом доме сегодня всё равно.» | "A cat. The only one in this house who doesn't care today." | |
| DLG-LIFE-011 | VP-STUDY-1, плед, сложенный на подлокотнике кресла · КЛАРА (мысли, calm) | «Плед аккуратно сложен на подлокотнике. Хозяин любит порядок.» | "A rug, neatly folded on the arm of the chair. A man who likes things in order." | плед не смят (spec v2.1-D) |
| DLG-LIFE-012 | VP-STUDY-1, табличка Тарна на полке шкафа (не на шкафу-двери) · КЛАРА (мысли, smile) | «Табличка рукой Тарна: "Брать — можно. Возвращать — обязательно". Узнаю его.» | "A label in Tarn's hand: 'Borrowing allowed. Returning compulsory.' That's him all over." | надпись — класс B (просмотрщик); не на шкафу-двери П32 |
| DLG-LIFE-013 | VP-STUDY-1, домашние туфли у кровати в нише · КЛАРА (мысли, calm) | «Домашние туфли — ровно у кровати, носок к носку.» | "House slippers by the bed, toe to toe." | вывода «не ложился» нет — он делается на доске |
| DLG-LIFE-020 | фон VP-KIT-1 · МАРТА (neutral) | «Соли бы не пересыпать… Вот, опять задумалась.» | "Mustn't oversalt it… There, I'm woolgathering again." | |
| DLG-LIFE-021 | фон VP-KIT-1 · МАРТА (upset) | «Тесто подходит, а на душе — камень.» | "The dough's rising, and my heart's like a stone." | |
| DLG-LIFE-022 | фон VP-KIT-1 · МАРТА (upset) | «Куда ж вы ушли, хозяин… Куда?» | "Where have you gone, master… where?" | |
| DLG-LIFE-023 | фон VP-HALL-1 · ВЕРОНИКА (guarded), по телефону | «…Смену не отменять. Да. Приеду сама, когда смогу.» | "…The shift goes ahead. Yes. I'll come myself when I can." | дела фабрики, без «Гримма» и сумм |
| DLG-LIFE-024 | фон VP-HALL-1 · ВЕРОНИКА (guarded), по телефону | «…Нет, отца нет. Когда будет — не знаю. Всего доброго.» | "…No, Father isn't here. I don't know when he will be. Good day." | |
| DLG-LIFE-025 | фон VP-HALL-1 · ВЕРОНИКА (neutral), по телефону | «…Заказ отправить в срок. Да, как обычно.» | "…Ship the order on time. Yes, as usual." | |
| DLG-LIFE-026 | фон VP-DIN-1, из бильярдной · ЮЛИАН (smile) | «Шестой — в угол… Ну конечно. Мимо.» | "Six in the corner… Of course. Missed." | |
| DLG-LIFE-027 | фон VP-DIN-1, из бильярдной · ЮЛИАН (smile) | «Ещё партию, Юлиан? Ещё партию.» | "Another frame, Julian? Another frame." | имя звучит из его уст — Клара узнаёт его так |

**ЛД/программисту (v2.1):** реплики 4.7 `HOOK-012…021` и 4.8 — новые; триггеры и «Опора» (`line_support.yaml`) по столбцу «Контекст», таблица условий — 13.4. Пока их нет в `slice_02.yaml`, они лежат в данных без вызова (сборку это не ломает).

---

## 5. Документы и надписи (класс B — текстовым слоем; C — локализованная картинка)

Каждый документ открывается в просмотрщике (≥ 18 sp), читается без таймера; «Дальше» (`btn.next`) — когда игрок готов, потом плашка `hud.added_notebook` (ЗВ 14).

### 5.1. Папка с вырезками (кабинет, `DOC-CLIP-*`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.clips.title | заголовок | Папка с вырезками | Folder of cuttings | |
| doc.clip001 | `DOC-CLIP-001`, заметка о ярмарке | Осенняя ярмарка. Девочка восьми лет, потерявшаяся днём, найдена в {found_at} у павильона механических игрушек. Нашедший её господин назваться не пожелал. | Autumn fair. An eight-year-old girl, lost during the day, was found at {found_at} by the mechanical toy pavilion. The gentleman who found her declined to give his name. | время — `{found_at}` из values `DOC-CLIP-001.found_at` (test '17:20', release '16:50', решение 85) |
| doc.clip002 | `DOC-CLIP-002` | Страховой следователь доказала поджог\nОпись «сгоревшего» товара владелец склада составил за неделю до пожара. Проверку провела К. Вест, общество «Атлас». | Insurance investigator proves arson\nThe warehouse owner drew up his list of 'burnt' stock a week before the fire. The inquiry was led by Miss C. West of Atlas Assurance. | |
| doc.clip003 | `DOC-CLIP-003`, со снимком Клары | Подлог на 40 000 раскрыт по одной квитанции\nВ деле о пропаже груза следователь «Атласа» К. Вест заметила квитанцию, выписанную в воскресенье. | Fraud of 40,000 exposed by a single receipt\nIn a case of missing cargo, Atlas investigator C. West spotted a receipt made out on a Sunday. | |
| doc.clip004 | `DOC-CLIP-004`, некролог | 1902. После долгой болезни, на юге, скончался Оскар Вельд, мастер-механик. Знавшие его вспоминают: рейсфедер он носил в нагрудном кармане даже в праздник. | 1902. After a long illness, in the south, Oscar Veld, master mechanic, has died. Those who knew him recall that he kept a drawing pen in his breast pocket even on holidays. | |

### 5.2. Дневник Тарна, последняя страница (`DOC-DIARY-1014`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.diary.title | заголовок | Дневник Тарна | Tarn's diary | |
| doc.diary1014 | последняя запись; почерк к концу расползается | 14 октября, 21:30.\nСемьдесят. За ужином сказал то, что должен был сказать тридцать лет назад. Вероника не простит сразу. Юлиан простит, если дать денег, — не дам.\nСемнадцатого приедет нотариус. Завтра — девочка с ярмарки. Только бы дали дождаться.\nЧай нынче горчит. Глаза слипаются, а ведь ещё н | 14 October, 21:30.\nSeventy. At dinner I said what I should have said thirty years ago. Veronica won't forgive me at once. Julian will, if I give him money — I shan't.\nThe notary comes on the seventeenth. Tomorrow — the girl from the fair. If only they let me wait that long.\nThe tea is bitter tonight. My eyes keep closing, and I still have to w | обрыв нарочно; → `CL-DIARY-LAST` |

### 5.3. Книга Марты — страница 8–14 октября (`KIT-01` сохраняет её в «Документы»; она же документ 1 `KIT-02`)

[знак] — картинка «маятник в квадрате» (в текстах реплик — «метка»), не текст. Числа — [ТЕСТ] из values.
**v2.1 (решение директора 9):** страницы книги, цены и квитанции ниже — **образец раскладки на тестовом профиле**. В release все суммы и цены другие (`release.yaml PZ-KIT-02`: неделя 240, письмо 62, цены лавки выше). Поэтому в игре эти документы собираются из values (`rows`, `prices`, `price_note`, `post_fees`, `receipts`, `back_pages`, `envelope`, `totals_written`), а строки здесь задают только порядок, слова и формат строки «Статья, кол-во — сумма». Уже параметризованы: `doc.ledger.prev` (`{mark_sum}`), `doc.receipt.post` (`{envelope}`, `{post_fee}`). Задание программисту — 13.4.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.ledger.title | заголовок | Книга Марты | Martha's book | |
| doc.ledger.easy | Л | 8 окт. Получено от хозяина на неделю — 200\nХлеб, 2 буханки — 6\nЧай, 1 пачка — 12\nПочта, письмо [знак] — {mark_sum}\nЯйца, 2 десятка — 12\nСвечи, 1 пачка — 8\nИтого — 90. Остаток — 110\n14 окт. {barrel_time} — кадку у фонтана вылила\n14 окт. {meter_time} — счётчик служ. телефона (каб. Ф. Р.): {ledger_meter} | 8 Oct. Received from the master for the week — 200\nBread, 2 loaves — 6\nTea, 1 packet — 12\nPost, letter [mark] — {mark_sum}\nEggs, 2 × ten — 12\nCandles, 1 packet — 8\nTotal — 90. Left — 110\n14 Oct. {barrel_time} — emptied the barrel by the fountain\n14 Oct. {meter_time} — works telephone meter (F. R.'s office): {ledger_meter} | |
| doc.ledger.normal | Н | 8 окт. Получено от хозяина на неделю — 200\n8 окт. Хлеб, 2 буханки — 6\n8 окт. Молоко, 3 л — 6\n9 окт. Чай, 1 пачка — 12\n9 окт. Почта, письмо [знак] — {mark_sum}\n10 окт. Керосин, 2 л — 12\n11 окт. Яйца, 2 десятка — 12\n12 окт. Хлеб, 3 буханки — 9\n12 окт. Мыло, 2 куска — 8\n13 окт. Сахар, 2 кулька — 14\n14 окт. Масло, 2 пачки — 18\n14 окт. Свечи, 1 пачка — 8\n14 окт. {barrel_time} — кадку у фонтана вылила\n14 окт. {meter_time} — счётчик служ. телефона (каб. Ф. Р.): {ledger_meter} | 8 Oct. Received from the master for the week — 200\n8 Oct. Bread, 2 loaves — 6\n8 Oct. Milk, 3 l — 6\n9 Oct. Tea, 1 packet — 12\n9 Oct. Post, letter [mark] — {mark_sum}\n10 Oct. Paraffin, 2 l — 12\n11 Oct. Eggs, 2 × ten — 12\n12 Oct. Bread, 3 loaves — 9\n12 Oct. Soap, 2 bars — 8\n13 Oct. Sugar, 2 bags — 14\n14 Oct. Butter, 2 packs — 18\n14 Oct. Candles, 1 packet — 8\n14 Oct. {barrel_time} — emptied the barrel by the fountain\n14 Oct. {meter_time} — works telephone meter (F. R.'s office): {ledger_meter} | |
| doc.ledger.hard | С: Н + две почтовые строки | как Н; после «10 окт. Керосин» — «11 окт. Почта, открытка — 1»; после «13 окт. Сахар» — «13 окт. Почта, бандероль — 5» | as normal; after "10 Oct. Paraffin" — "11 Oct. Post, postcard — 1"; after "13 Oct. Sugar" — "13 Oct. Post, parcel — 5" | собрать строкой программно |
| doc.ledger.prev | прежние страницы (v2.1: все уровни, spec v2.1-E Д4) | 11 сент. Почта, письмо [знак] — {mark_sum}\n18 сент. Почта, письмо [знак] — {mark_sum}\n25 сент. Почта, письмо [знак] — {mark_sum}\n2 окт. Почта, письмо [знак] — {mark_sum} | 11 Sept. Post, letter [mark] — {mark_sum}\n18 Sept. Post, letter [mark] — {mark_sum}\n25 Sept. Post, letter [mark] — {mark_sum}\n2 Oct. Post, letter [mark] — {mark_sum} | v2.1: сумма из values — `{mark_sum}` = `PZ-KIT-02.all.envelope` + `post_fees.letter` (test 52, release 62). **Программисту:** `document_view.gd` подставляет параметры книги и в `extra_by_level` (13.4) |
| doc.pricelist.title | заголовок листа | Лавка. Цены | Shop prices | v2.0, ЗВ 7 |
| doc.pricelist | цены лавки (Н, С) | Хлеб, буханка — 3\nМолоко, литр — 2\nЯйца, десяток — 6\nМасло, пачка — 9\nКеросин, литр — 5\nСахар, кулёк — 7\nЧай, пачка — 12\nМыло, кусок — 4\nСвечи, пачка — 8\nС 10 октября керосин — 6 | Bread, per loaf — 3\nMilk, per litre — 2\nEggs, per ten — 6\nButter, per pack — 9\nParaffin, per litre — 5\nSugar, per bag — 7\nTea, per packet — 12\nSoap, per bar — 4\nCandles, per packet — 8\nFrom 10 October, paraffin — 6 | последняя строка — карандашом |
| doc.postal.title | заголовок листа | Почта. Цены | Post office rates | v2.0 |
| doc.postal | цены почты | Письмо — 2. Открытка — 1. Бандероль — 5. Заказное письмо — 3. | Letter — 2. Postcard — 1. Parcel — 5. Registered letter — 3. | v2.0: «Почтовые сборы.» ушло в заголовок; на Л — на одном листке с ценами лавки |
| doc.receipt.shop | кошелёк: квитанция лавки | Лавка, 12 окт.: хлеб 3 — 9, мыло 2 — 8, итого 17 | Shop, 12 Oct.: bread 3 — 9, soap 2 — 8, total 17 | |
| doc.receipt.post | кошелёк: квитанция почты | Квитанция № 318. Ценное письмо. Объявленная ценность — {envelope}. Сбор — {post_fee}. Адресат: до востребования | Receipt No. 318. Insured letter. Declared value — {envelope}. Fee — {post_fee}. Addressee: poste restante | v2.1: values `PZ-KIT-02.all.post_318.declared` / `.fee` (test 50 / 2, release 60 / 2) |
| doc.receipt.note | кошелёк: записка Тарна | Марта, на неделю. А. Т. | Martha, for the week. A. T. | |
| doc.receipt.old | С: старая квитанция | Лавка, 3 окт.: керосин 2 л — 10 | Shop, 3 Oct.: paraffin 2 l — 10 | |
| doc.purse | подпись кошелька | Кошелёк Марты | Martha's purse | v3 (зам. 9) |
| pz.kit02.weekly | `KIT-02`, строка над кошельком | Выдано на неделю: {n} кр. | Given for the week: {n} cr. | v3 (зам. 9); `{n}` — values (сумма недели) |

### 5.4. Промокашка Тарна — письмо нотариусу (`STUDY-03`)

Логика одинакова на RU и EN. Под зеркальцем буквы читаются, обманки на Н и С тоже. Когда главный отпечаток прочитан целиком, под бювар выезжает лист с текстом, переписанным Кларой (ЛД 3.5); игрок читает → «Записать в блокнот» (`pz.study03.write`) → `DLG-STUDY-040` → карточка решения.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.notary.title | заголовок | Промокашка: письмо нотариусу | Blotter: letter to the notary | |
| doc.notary.main | нужный отпечаток, все уровни | Господин нотариус, приезжайте семнадцатого, как условились. Завещание ждёт в конце Совиного пути. А. Т. | Dear Sir, please come on the seventeenth, as agreed. The will awaits at the end of the Owl Path. A. T. | → `CL-NOTARY-NOTE` |
| doc.notary.decoy1 | Н, С: поверх, бледнее | В лавку: масло для часов, щёточки, фитили. | For the shop: clock oil, small brushes, wicks. | |
| doc.notary.decoy2 | С: третий отпечаток, старше | В общество «Атлас». Прошу прислать для проверки госпожу К. Вест. | To Atlas Assurance. Please send Miss C. West for the inspection. | |

### 5.5. Записки Совиного пути (библия 13.1)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.path000.title | заголовок | Записка из клюва «Полночи» | The note from Midnight's beak | |
| doc.path000 | `DOC-PATH-000`, лицевая сторона | Клара,\nесли «Полночь» отдала вам это, вы уже в доме. Хорошо.\nСовиный путь начинается с часов.\nТе, что в холле, я остановил седьмого октября.\nВерните им голос.\nИ не спешите: этот дом не любит спешки.\nА. Т. | Clara,\nif Midnight has given you this, you are already in the house. Good.\nThe Owl Path begins with the clock.\nI stopped the one in the hall on the seventh of October.\nGive it back its voice.\nAnd don't hurry: this house dislikes haste.\nA. T. | утв.; оборот — 5.7 |
| doc.path001.title | заголовок | Записка при пере | The note with the feather | |
| doc.path001 | `DOC-PATH-001`, `HALL-01` | Перо первое. Остальные пять — дальше по дому.\nНаверху они станут крыльями. А. Т. | Feather one. The other five are further on, through the house.\nUp above, they will become wings. A. T. | |

### 5.6. Надписи в мире (класс A — накладывает движок)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| bus.title | расписание в холле (крупный план — документ с иконкой автобуса) | Автобус «Совиный Холм — Город». Ежедневно | Bus: Owl Hill — Town. Daily | ЗВ 2 |
| bus.col.out | колонка | От ворот усадьбы в город | From the estate gate to town | |
| bus.col.in | колонка | Из города к воротам усадьбы | From town to the estate gate | |
| bus.stop | подпись | Остановка у ворот | Stop at the gate | |
| bell.front | окошко щита | Парадная | Front door | |
| bell.drawing | окошко щита | Гостиная | Drawing room | |
| bell.dining | окошко щита | Столовая | Dining room | |
| bell.study | окошко щита | Кабинет | Study | |
| bell.library | окошко щита | Библиотека | Library | |
| bell.billiard | окошко щита | Бильярдная | Billiard room | |
| bell.music | окошко щита | Салон | Music room | |
| bell.upstairs | окошко щита | Верх | Upstairs | |
| pz.kit01.note | карандаш Тарна над доской | звонки — по меди | bells — follow the copper | |
| paper.masthead | газета с изразцами | Вечерний курьер · 7 октября | The Evening Courier · 7 October | |
| sketch.cap.ears | эскиз «Полночи», рисунок (а) | глаза — только при поднятых ушках | eyes only with the ear tufts up | |
| sketch.cap.tail | рисунок (б) | хвост — только при раскрытых крыльях | tail only with the wings open | |
| sketch.margin | поля, карандаш | Проснулась — огляделась — расправила крылья | Woke — looked round — spread her wings | |
| sketch.cap.claws | С, рисунок (в) | когти — последними перед клювом, иначе уронит | claws last before the beak, or she'll drop it | |
| sketch.cap.crossed | С, зачёркнуто | хвост — сразу после завода | tail — straight after winding | ложное правило |
| sketch.cap.wind | ① | завести до упора | wind fully | |
| sketch.cap.beak | ⑥ / ⑦ | нажать — отдаст | press — she'll give it up | |
| sketch.gatekeeper | С, обманка в ящике: подпись | привратник: ключ — в правой руке | gatekeeper: key in the right hand | задел акта III |
| tag.library | бирка ключа из часов | Библиотека | Library | |
| frame.workshop | подпись рамки и листа альбома `LIV-03` | Мастерская, 1901 | The Workshop, 1901 | v2.0: год — по ЛД 2 (на обоих снимках) |

Тестовые значения расписания (без изменений, [ТЕСТ]): от ворот в город — 07:20, 13:10, 19:50; из города к воротам — 12:05, 18:45, 23:25.

### 5.7. Оборот записки «Полночи» — этап «Голос» `HALL-01` (кнопка «Перевернуть», `doc.flip`)

Рисунки пронумерованы; подпись — рядом с рисунком. На С подписи есть (QA pass 3 Б2: без них порядок не выводился), но говорят о **деталях** (молоточек, маятник), а не о номерах отверстий: какое отверстие — ход, какое — бой, даёт паспорт часов (5.8). Направление рычажка — параметр `{stop_free_dir}`. Порядок — по ЛД 3.6.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.path000.back.title | заголовок оборота | Записка «Полночи»: оборот | Midnight's note: the back | |
| doc.path000.back.1 | Л, Н: ① ключ в двух отверстиях циферблата | завести оба | wind both | |
| doc.path000.back.2 | Л, Н: ② рука у маятника | качнуть | give it a push | |
| doc.path000.back.3 | Л, Н: ③ стрелка с совой на 12 | на двенадцать | to twelve | |
| doc.path000.back.hard | С: полный текст оборота (просмотрщик, QA pass 3 Б2) | ① Завести бой — молоточек.\n② Завести ход — маятник.\n③ Рычажок за циферблатом — отпустить: {stop_free_dir}.\n④ Стрелку с совой — на двенадцать. | ① Wind the strike — the hammer.\n② Wind the going train — the pendulum.\n③ The lever behind the dial — release it: {stop_free_dir}.\n④ The owl hand — to twelve. | `{stop_free_dir}` = слово из `dir.<values strike_stop.free>` (test: right → «вправо», release: left → «влево»); | порядок — по номерам; **какое отверстие — бой, какое — ход, здесь не сказано**: это даёт паспорт часов (5.8). Так на С порядок выводится из двух источников |
| doc.path000.back.h1 | С: подпись у рисунка ① (ключ, рядом молоточек у колокола) | завести бой | wind the strike | художнику: молоточек и колокол — крупно |
| doc.path000.back.h2 | С: подпись у рисунка ② (ключ, рядом маятник) | завести ход | wind the going train | |
| doc.path000.back.h3 | С: подпись у рисунка ③ (рука на рычажке за циферблатом, стрелка по `strike_stop.free`) | отпустить стопор боя: {stop_free_dir} | release the strike stop: {stop_free_dir} | |
| dir.left | слово направления для `{stop_free_dir}` | влево | to the left | |
| dir.right | то же | вправо | to the right | |
| spring.short | слово длины для `{spring_len}` | короткая | short | |
| spring.long | то же | длинная | long | |
| doc.path000.back.h4 | С: подпись у рисунка ④ (минутная стрелка с совой на 12) | на двенадцать | to twelve | |

### 5.8. Паспорт часов (только С; отделение буфета под ключом завода, `DOC-CLOCK-PASSPORT`)

Все значения — параметры из values `PZ-HALL-01.passport` (в release отверстия и пружина другие): `{bob_mark_from_bottom}`, `{anchor_span_teeth}`, `{spring_len}` (слово из `spring.short` / `spring.long`), `{going_hole}`, `{strike_hole}`. Число стоит после двоеточия или после «цифры» — без падежа, RU и EN одинаково.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.clock_passport | полный текст документа (просмотрщик и «Документы»; `notebook.yaml text: doc.clock_passport`, QA pass 3 Б1) | Совиные часы. Напольные. Паспорт. 1901\nГруз маятника — метка снизу: {bob_mark_from_bottom}.\nЯкорь — зубьев под ним: {anchor_span_teeth}.\nПружина подвеса — {spring_len} (см. линейку на корпусе).\nЗавод: у цифры {going_hole} — ход, у цифры {strike_hole} — бой.\nБой держит стопор за циферблатом. | Owl Clocks. Longcase. Manual. 1901\nPendulum bob — mark from the bottom: {bob_mark_from_bottom}.\nAnchor — teeth it spans: {anchor_span_teeth}.\nSuspension spring — {spring_len} (see the rule on the case).\nWinding: by the {going_hole} — going train; by the {strike_hole} — strike.\nThe strike is held by a stop behind the dial. | все значения — values `PZ-HALL-01.passport` (test: 2, 3, short, ход 4 / бой 8; release: 4, 5, long, ход 8 / бой 4); `{spring_len}` = `spring.<passport.spring>`; числа — после двоеточия или после «цифры», без падежа |
| doc.clock_passport.title | заголовок | Совиные часы. Напольные. Паспорт. 1901 | Owl Clocks. Longcase. Manual. 1901 | рисунок корпуса, клеймо фабрики |
| doc.clock_passport.holes | строка 4, рисунок циферблата с двумя отверстиями | Завод: у {going_hole} — ход, у {strike_hole} — бой | Winding: by the {going_hole} — going train, by the {strike_hole} — strike | values `passport.dial` |
| doc.clock_passport.bob | строка 1, рисунок маятника | Груз — метка снизу: {bob_mark_from_bottom} | Bob — mark from the bottom: {bob_mark_from_bottom} | |
| doc.clock_passport.anchor | строка 2, рисунок якоря | Якорь — зубьев под ним: {anchor_span_teeth} | Anchor — teeth it spans: {anchor_span_teeth} | |
| doc.clock_passport.spring | строка 3, рисунок пружины 1:1 | Пружина подвеса — {spring_len} (см. линейку) | Suspension spring — {spring_len} (see the rule) | `{spring_len}` = `spring.<passport.spring>`; линейка на корпусе |

### 5.9. Семейный альбом (VP-LIV-2, отдельный предмет, 6 листов)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| album.title | обложка | Семейный альбом | Family album | |
| album.cap.wedding | лист 1 | Свадьба | The wedding | |
| album.cap.factory | лист 2 | Фабрика, первый цех | The factory, first shop floor | |
| album.cap.picnic | лист 3 | Пикник у озера | Picnic by the lake | |
| album.cap.workshop | лист 4 (оригинал `LIV-03`) | Мастерская, 1901 | The Workshop, 1901 | |
| album.cap.box | лист 5, снимок со шкатулкой | В. и шкатулка | V. and the box | рукой Тарна; года нет (библия 7.4) |
| album.cap.garden | лист 6 | Сад, весна | The garden, spring | |

---

## 6. Блокнот: улики, вопросы, хроника, страница дела (`ui/strings.yaml`)

Правило карточек: заголовок — факт, а не вывод; до 8 слов.

### 6.0. Карточки (заголовки улик), вопросы, факты, коды

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_study_cup | `CL-STUDY-CUP`, осмотр чашки | Чашка Тарна: листья, совиные глаза, зубцы. Горький осадок | Tarn's cup: leaves, owl eyes, gear teeth. Bitter residue | библия 6.8 |
| card.cl_sediment | `CL-SEDIMENT`, `STUDY-01` | Горький осадок в чашке Тарна | Bitter residue in Tarn's cup | |
| card.cl_bell | `CL-BELL`, `KIT-01` | Звонок из пустой гостиной в 20:50 | Bell from the empty drawing room at 20:50 | |
| card.cl_bell_wire | `CL-BELL-WIRE`, `KIT-01` | От провода «Гостиной» — лишний провод вниз | A spare wire runs down off the drawing-room line | словарь |
| card.cl_owlpath_1 | `CL-OWLPATH-1`, `STUDY-02` | Совиный путь начинается с часов | The Owl Path begins with the clock | |
| card.cl_notary_note | `CL-NOTARY-NOTE`, `STUDY-03` | Тарн ждал нотариуса {notary_day}-го | Tarn expected the notary on {notary_day} October | |
| card.cl_signs_1 | `CL-SIGNS-1`, `LIV-01` или эскиз | Знаки изразцов: число, цвет, сторона | Tile signs: number, colour, direction | |
| card.cl_envelopes | `CL-ENVELOPES`, `KIT-02` | С сентября каждую неделю — деньги ценным письмом. Вместо имени — метка | Since September, money every week by insured post. A mark, not a name | v2.1: без суммы (в release другая — values `PZ-KIT-02.all.envelope`); сумма видна на квитанции |
| card.cl_weld_cut | `CL-WELD-CUT`, `LIV-03` | С копии снимка убрали второго мастера | The copy of the photo lost its second craftsman | |
| card.cl_hall_dial | `CL-HALL-DIAL`, `HALL-01` | На циферблате открылись окошки: 0, повтор, конец | Windows opened on the dial: 0, repeat, end | словарь |
| card.cl_barrel | `CL-BARREL`, `DLG-BARREL-001` | Кадку вылили в {barrel_time}, к утру полна | Barrel emptied at {barrel_time}, full by morning | |
| card.cl_hall_clock | пул С (не к делу) | Часы холла стоят с 7 октября | The hall clock stopped on 7 October | |
| card.cl_family_cups | пул С (не к делу) | У каждого в семье своя чашка | Each of the family has their own cup | |
| card.cl_diary_last | `CL-DIARY-LAST`, дневник | 21:30, дневник: ждал нотариуса и гостью. Строка оборвалась | 21:30, the diary: expecting the notary and a guest. The line breaks off | v2.1 Д3 (spec v2.1-E): опровергает и версию Вероники «давно собирался уехать»; версия Юлиана (С) — с `CL-BED` |
| card.cl_bed | `CL-BED`, `STUDY-010` | Постель в нише не тронута | The alcove bed hasn't been slept in | v2.0 |
| card.inf_asleep_at_desk | `INF-ASLEEP-AT-DESK`, вывод (С): `CL-DIARY-LAST` + `CL-BED` | Он заснул за столом и в постель не ложился | He fell asleep at the desk and never went to bed | карточка вида «вывод»; было `pz.case01.mid.julian` |
| q.cup | `Q-CUP`, `DIN-105` | Чьей чашки нет в буфете? | Whose cup is missing from the dresser? | |
| q.box | `Q-BOX`, `LIV-004` | Что перекатывается в шкатулке? | What's rolling about in the box? | |
| q.wire | `Q-WIRE`, после `KIT-01` | Куда уходит лишний провод? | Where does the spare wire go? | |
| q.coat_dry | «Вопросы дела», после `PIER-01` | Почему пальто сухое? | Why is the coat dry? | закрывается абзацем 1 отчёта |
| q.tea | после `STUDY-005` или `KIT-106` | Откуда горечь в чае? | Why was the tea bitter? | акт II |
| q.bell_who | после `KIT-004` | Кто звонил Марте в 20:50? | Who rang for Martha at 20:50? | акт V |
| q.prints.note | `Q-PRINTS`, когда спрошены Марта, Вероника, Феликс | Никто не признаётся. | Nobody owns up. | |
| fact.felix.left | «Люди → Феликс», `KIT-044` | В 19:45 надел пальто: в город, телеграмма нотариусу, назад последним автобусом (Марта) | At 19:45 put on his coat: to town, telegram to the notary, back on the last bus (Martha) | |
| fact.martha.bell | «Люди → Марта», `KIT-001/002` | В 20:50 ушла на звонок из гостиной — там никого | At 20:50 went to answer a bell from the drawing room — nobody there | |
| fact.tea_at_21 | «Люди → Марта», `KIT-002` | В {meter_time} Марта отнесла чай в кабинет | At {meter_time} Martha took the tea to the study | ID — values `versions_def.JULIAN.true_trap` (было `fact.martha.tea`) |
| fact.tarn.dinner | «Люди → Тарн», `KIT-040` | За ужином: «исправлю старую несправедливость», нотариус 17-го | At dinner: 'I'll put an old wrong right', notary on the 17th | |
| fact.tarn.coat | «Люди → Тарн», `KIT-051` | Пальто держит в нише кабинета | Keeps his coat in the study alcove | словарь |
| fact.tarn.seating | «Люди → Тарн», `KIT-071` | Карточки рассадки ставит и убирает сам | Sets out and clears the place cards himself | |
| fact.veronica.police | «Люди → Вероника», `VER-010` | В 8:00 звонила в полицию: ждать двое суток | Rang the police at 8:00: wait two days | |
| code.meter | «Коды и числа», страница книги | Счётчик служ. телефона, 14 окт., {meter_time} | Works telephone meter, 14 Oct., {meter_time} | |
| code.melody | «Коды и числа», `HALL-01` | Бой часов холла | The hall clock's chime | |

### 6.1. Карточка улики — поля и подписи (дневник дела)

«Что доказывает» и «Связи» появляются только после вывода игрока (доска, загадка). «Мысль Клары» опирается только на эту находку — верна при любом порядке.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.card.where | подпись поля | Где найдено | Where found | |
| nb.card.seen | подпись поля | Что видно | What I saw | |
| nb.card.thought | подпись поля | Мысль Клары | Clara's thought | карандаш |
| nb.card.proves | подпись поля | Что доказывает | What it proves | чернила, после вывода |
| nb.card.links | подпись поля | Связи | Links | |
| nb.card.status | подпись поля | Статус | Status | |
| nb.status.fact | статус | факт | fact | |
| nb.status.proves | статус | доказано | proven | |
| nb.status.used | статус | пригодилось: {where} | used: {where} | |
| nb.status.offcase | статус, ставит игрок | не к делу | not relevant | |
| nb.link.refuted | подпись нитки | опровергла версию: {who} | refuted the theory of: {who} | `{who}` — `speaker.*` |
| nb.link.report | подпись нитки | абзац отчёта: {n} | report paragraph: {n} | |
| nb.new | точка на новой записи | новое | new | |
| nb.tab.case_questions | вкладка | Вопросы дела | Case questions | |
| nb.timeline | вкладка (spec 5.11 v2) | Хроника ночи | The night, hour by hour | было `nb.tab.chronicle` |
| nb.tab.casepage | вкладка | Страница дела | Case page | |
| nb.time.morning15 | время находки | утро 15 окт. | morning, 15 Oct. | |

Поля по уликам акта I (зона 1 — тоже здесь: блокнот общий; ключи новые, в `strings.yaml` их нет):

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.clue.cl_coat_dry.where | `CL-COAT-DRY` | Мостки, конец настила | The pier, the far end | |
| nb.clue.cl_coat_dry.seen | | Пальто сложено. Сукно сверху сухое, ворс торчит. Изнанка сырая — там, где лежала на досках. | The coat is folded. The cloth on top is dry, the nap standing up. The underside is damp, where it lay on the boards. | |
| nb.clue.cl_coat_dry.thought | | Если бы оно лежало тут всю ночь… | If it had lain here all night… | |
| nb.clue.cl_coat_dry.proves | | Вещи положили на мостки уже после дождя. | The things were put on the pier after the rain. | |
| nb.clue.cl_hat.where | `CL-HAT` | Мостки, на пальто | The pier, on the coat | |
| nb.clue.cl_hat.seen | | Фетровая шляпа. Сухая целиком, фетр мягкий. | A felt hat. Dry all over, the felt still soft. | |
| nb.clue.cl_hat.thought | | Шляпа — и та не намокла. | Even the hat never got wet. | |
| nb.clue.cl_hat.proves | | Вещи положили на мостки уже после дождя. | The things were put on the pier after the rain. | |
| nb.clue.cl_prints.where | `CL-PRINTS` | Развилка, гравий у тропы к озеру | The fork, the gravel by the lake path | |
| nb.clue.cl_prints.seen | | Края острые, воды в отпечатках нет. Шаги к мосткам и обратно. | Sharp edges, no water in the prints. Steps down to the pier and back. | |
| nb.clue.cl_prints.thought | | Кто это был — и почему молчит? | Who was it — and why say nothing? | |
| nb.clue.cl_prints.proves | | После дождя кто-то сходил к мосткам и вернулся. | After the rain, someone went down to the pier and came back. | |
| nb.clue.cl_rain.where | `CL-RAIN` | Сторожка, лента погоды | The gatehouse, the weather tape | |
| nb.clue.cl_rain.seen | | Перо самописца поднялось ночью и опустилось к утру: дождь с {rain_start} до {rain_end}. | The recorder pen rose in the night and fell towards morning: rain from {rain_start} to {rain_end}. | |
| nb.clue.cl_rain.thought | | В журнале погоды этой ночи нет. Только на ленте. | The weather log hasn't got this night. Only the tape has. | |
| nb.clue.cl_rain.proves | | Ночью шёл сильный дождь — и кончился в {rain_end}. | It rained hard in the night — and stopped at {rain_end}. | |
| nb.clue.cl_gate_2310.where | `CL-GATE-2310` | Сторожка, лента ворот | The gatehouse, the gate tape | |
| nb.clue.cl_gate_2310.seen | | Отметка: 14 окт., {gate_night}. Ворота открывали. | A mark: 14 Oct., {gate_night}. The gate was opened. | |
| nb.clue.cl_gate_2310.thought | | Ушёл? Записываю карандашом. | Did he leave? Pencil, for now. | |
| nb.clue.cl_gate_2310.proves | | — | — | в акте I не доказывает; акт IV–V |
| nb.clue.cl_study_cup.where | `CL-STUDY-CUP` | Кабинет Тарна, стол | Tarn's study, the desk | |
| nb.clue.cl_study_cup.seen | | Кайма: листья, совиные глаза, зубцы. На дне — холодный чай с тёмным осадком. Пахнет горько. | Border: leaves, owl eyes, gear teeth. At the bottom, cold tea with dark sediment. A bitter smell. | |
| nb.clue.cl_study_cup.thought | | Чай горчит сам по себе? Или в нём что-то было? | Is tea bitter by itself? Or was something in it? | |
| nb.clue.cl_study_cup.proves | | Узор этой чашки открыл буфет: недостающая чашка — его. | This cup's pattern opened the dresser: the missing cup is his. | после `DIN-01` |
| nb.clue.cl_sediment.where | `CL-SEDIMENT` | Кабинет Тарна, чашка | Tarn's study, the cup | |
| nb.clue.cl_sediment.where_pot | то же, ветка чайника | Кухня, хозяйский чайник | The kitchen, the master's teapot | |
| nb.clue.cl_sediment.seen | | Тёмный горький осадок — теперь в баночке Марты, в сумке. | Dark bitter sediment — now in Martha's jar, in my bag. | |
| nb.clue.cl_sediment.thought | | Что это — скажет тот, кто разбирается. Сама я только нюхаю. | Someone who knows can say what it is. All I can do is sniff. | v2.1 Д7: без «доктора» |
| nb.clue.cl_sediment.proves | | В тот вечер в чае Тарна было что-то горькое. | That evening there was something bitter in Tarn's tea. | абзац 3 |
| nb.clue.cl_bell.where | `CL-BELL` | Кухня, щит звонков; со слов Марты — 20:50, 14 окт. | The kitchen, the bell board; Martha's account — 20:50, 14 Oct. | |
| nb.clue.cl_bell.seen | | Контакт «Гостиной» сорван рывком. Марта ушла на звонок — в гостиной никого. | The drawing-room contact was torn loose. Martha went to answer — nobody in the drawing room. | |
| nb.clue.cl_bell.thought | | Звонок без звонившего. Сколько минут чайник стоял один? | A bell with no one ringing. How many minutes did the teapot stand alone? | |
| nb.clue.cl_bell.proves | | Пока заваривался чай, Марту позвали в пустую гостиную. | While the tea brewed, Martha was called to the empty drawing room. | абзац 3 |
| nb.clue.cl_bell_wire.where | `CL-BELL-WIRE` | Кухня, оборот щита звонков | The kitchen, the back of the bell board | |
| nb.clue.cl_bell_wire.seen | | От провода «Гостиной» уходит лишний провод — вниз, к погребу. | A spare wire runs off the drawing-room line — down, towards the cellar. | |
| nb.clue.cl_bell_wire.thought | | Значит, дёргали не из гостиной. | So it wasn't pulled from the drawing room. | |
| nb.clue.cl_bell_wire.proves | | — | — | акт V |
| nb.clue.cl_notary_note.where | `CL-NOTARY-NOTE` | Кабинет Тарна, промокашка под «Полночью» | Tarn's study, the blotter under Midnight | |
| nb.clue.cl_notary_note.seen | | «Приезжайте семнадцатого, как условились. Завещание ждёт в конце Совиного пути. А. Т.» | 'Please come on the seventeenth, as agreed. The will awaits at the end of the Owl Path. A. T.' | |
| nb.clue.cl_notary_note.thought | | Он спрятал это письмо под совой. От кого? | He hid this letter under the owl. From whom? | |
| nb.clue.cl_notary_note.proves | | Тарн ждал нотариуса и не собирался исчезать. | Tarn was expecting the notary and had no plan to vanish. | |
| nb.clue.cl_barrel.where | `CL-BARREL` | Кадка у фонтана и книга Марты, кухня | The barrel by the fountain and Martha's book, the kitchen | две миниатюры |
| nb.clue.cl_barrel.seen | | Книга: «14 окт. {barrel_time} — кадку у фонтана вылила». Утром кадка полна через край. | The book: '14 Oct. {barrel_time} — emptied the barrel by the fountain.' In the morning the barrel is brimming over. | |
| nb.clue.cl_barrel.thought | | Пустая в восемь вечера, полная утром. Что было между? | Empty at eight in the evening, full by morning. What happened in between? | |
| nb.clue.cl_barrel.proves | | Ночью шёл сильный дождь. | It rained hard in the night. | абзац 1, ветка кадки |
| nb.clue.cl_owlpath_1.where | `CL-OWLPATH-1` | Кабинет Тарна, клюв «Полночи» | Tarn's study, Midnight's beak | |
| nb.clue.cl_owlpath_1.seen | | Записка Тарна: путь начинается с часов в холле. На обороте — рисунки. | Tarn's note: the path begins with the hall clock. Drawings on the back. | |
| nb.clue.cl_owlpath_1.thought | | Седьмое октября. Он готовил этот путь заранее — для меня. | The seventh of October. He prepared this path in advance — for me. | |
| nb.clue.cl_owlpath_1.proves | | Часы холла снова бьют: путь начался. | The hall clock strikes again: the path has begun. | после `HALL-01` |
| nb.clue.cl_signs_1.where | `CL-SIGNS-1` | Гостиная, камин (или: кабинет, эскиз изразцов) | The drawing room, the fireplace (or: the study, the tile sketch) | |
| nb.clue.cl_signs_1.seen | | Четыре знака: у каждого число, цвет и сторона света. | Four signs: each with a number, a colour and a compass point. | |
| nb.clue.cl_signs_1.thought | | Тарн придумал свой язык. Для кого? | Tarn invented a language. For whom? | |
| nb.clue.cl_signs_1.proves | | Знаки открыли колёсики шкатулки. | The signs opened the wheels of the box. | после `LIV-02` |
| nb.clue.cl_diary_last.where | `CL-DIARY-LAST` | Кабинет Тарна, дневник | Tarn's study, the diary | |
| nb.clue.cl_diary_last.seen | | 14 октября, 21:30. «Семнадцатого приедет нотариус. Завтра — девочка с ярмарки. Только бы дали дождаться». А последняя строка — «Чай нынче горчит. Глаза слипаются, а ведь ещё н…» | 14 October, 21:30. 'The notary comes on the seventeenth. Tomorrow — the girl from the fair. If only they let me wait that long.' And the last line: 'The tea is bitter tonight. My eyes keep closing, and I still have to w…' | v2.1 Д3: дословно из `doc.diary1014` |
| nb.clue.cl_diary_last.thought | | Строка обрывается на полуслове. Почему? | The line breaks off mid-word. Why? | |
| nb.clue.cl_diary_last.proves | | Он ждал нотариуса и гостью и уезжать не собирался. Строка оборвалась: он заснул за столом. | He was expecting the notary and a guest, and had no plan to leave. The line breaks off: he fell asleep at the desk. | v2.1: после вывода игрока (доска); вторая фраза — С, с `CL-BED` |
| nb.clue.cl_bed.where | `CL-BED` | Кабинет Тарна, ниша | Tarn's study, the alcove | |
| nb.clue.cl_bed.seen | | Постель не тронута. У изголовья два пустых крючка. | The bed hasn't been slept in. Two empty hooks by the headboard. | |
| nb.clue.cl_bed.thought | | Где он провёл эту ночь? | Where did he spend that night? | |
| nb.clue.cl_bed.proves | | Он заснул за столом и в постель не ложился. | He fell asleep at the desk and never went to bed. | С |
| nb.clue.cl_envelopes.where | `CL-ENVELOPES` | Кухня, книга Марты и кошелёк | The kitchen, Martha's book and purse | |
| nb.clue.cl_envelopes.seen | | Каждую неделю письмо записано дороже, чем берёт почта. Разница ушла внутри ценного письма, до востребования. | Every week the letter is entered at more than the post charges. The difference went inside an insured letter, poste restante. | v2.1: без сумм (суммы — в документах из values) |
| nb.clue.cl_envelopes.thought | | Кому Тарн платит так тихо? | Who is Tarn paying so quietly? | |
| nb.clue.cl_envelopes.proves | | — | — | акт III |
| nb.clue.cl_weld_cut.where | `CL-WELD-CUT` | Гостиная, альбом и рамка | The drawing room, the album and the frame | |
| nb.clue.cl_weld_cut.seen | | На оригинале у верстака двое. На копии — один, и следы ретуши. | In the original, two at the bench. In the copy, one — and traces of retouching. | |
| nb.clue.cl_weld_cut.thought | | Кого убрали — и кто об этом попросил? | Who was removed — and who asked for it? | |
| nb.clue.cl_weld_cut.proves | | — | — | акт III |
| nb.clue.cl_hall_dial.where | `CL-HALL-DIAL` | Холл, циферблат часов | The hall, the clock dial | |
| nb.clue.cl_hall_dial.seen | | У 10, 11 и 12 открылись окошки: 0, повтор, конец. | Windows opened at 10, 11 and 12: 0, repeat, end. | |
| nb.clue.cl_hall_dial.thought | | Циферблат — как азбука. Для чего? | The dial is like an alphabet. For what? | |
| nb.clue.cl_hall_dial.proves | | — | — | акт II |

### 6.2. Вопросы дела — см. `q.*` выше (вкладка `nb.tab.case_questions`; закрывает их сам игрок)

### 6.3. Хроника ночи (19:00 → 10:00; событие встаёт на шкалу, только когда найдено; пустые промежутки видны)

Тестировщику: проверить, что хроника не решает `GATE-04` раньше акта V (решение директора).
**Что встаёт на шкалу (QA pass 3, Н6):** только улики и факты блокнота (`CL-*`, `fact.*`, строки книги и дневника), а не показания приборов целиком. Поэтому 23:10 есть (это улика `CL-GATE-2310`), а отметок ленты ворот 17:30 (машина доктора, до начала шкалы) и 15 окт. 08:55 (Марта на станцию) на шкале **нет** — они остаются на снимке ленты ворот. Ряд «все отметки ворот за ночь» рядом с «19:45 Феликс — в город» и был бы готовой подсказкой к `GATE-04`; в акте I игрок сравнивает ленту сам, в акте V.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| chron.title | заголовок | Хроника ночи: 14–15 октября | The night of 14–15 October | |
| chron.1900 | 19:00, `KIT-040` | Ужин. Тарн: «исправлю старую несправедливость» | Dinner. Tarn: 'I'll put an old wrong right' | |
| chron.1945 | 19:45, `KIT-042` | Феликс надел пальто: в город (Марта) | Felix put on his coat: off to town (Martha) | |
| chron.2000 | 20:00, книга | Марта вылила кадку | Martha emptied the barrel | |
| chron.2050 | 20:50, `KIT-01` | Звонок из пустой гостиной | Bell from the empty drawing room | |
| chron.2100 | 21:00, книга и Марта | Марта отнесла чай в кабинет и записала счётчик | Martha took the tea to the study and noted the meter | v2.1: число — в «Кодах» (`CODE-METER` из values) |
| chron.2130 | 21:30, дневник | Последняя запись в дневнике обрывается | The last diary entry breaks off | |
| chron.gate | `{gate_night}`, зона 1 | Ворота открывали | The gate was opened | |
| chron.rain | `{rain_start}`–`{rain_end}`, `CL-RAIN` | Дождь | Rain | |
| chron.rain_barrel | ночь, `CL-BARREL` (без времени) | Ночью: дождь | In the night: rain | |
| chron.morning | утро, зона 1 | Пальто и шляпа на мостках, сухие сверху | Coat and hat on the pier, dry on top | |
| chron.gap | пустой промежуток | ? | ? | |

### 6.4. Мысли на полях (карандаш, один раз, текстом; не `REACT-*`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.margin.diary | дочитан дневник | Последнее, что он написал: «Только бы дали дождаться». Кто мог не дать? | The last thing he wrote: 'If only they let me wait that long.' Who might not? | |
| nb.margin.clips | папка вырезок | Двадцать шесть лет он читал обо мне. А я о нём — ни строчки. | Twenty-six years he read about me. And I never read a line about him. | |
| nb.margin.note | записка «Полночи» | Седьмое октября: остановил часы и написал мне. Он готовился заранее. | The seventh of October: he stopped the clock and wrote to me. He was preparing in advance. | |
| nb.margin.newspaper | газета на изразцах, если записка уже прочитана (иначе мысли нет) | Седьмое октября — и тут. | The seventh of October — here too. | состояние, не вариант |
| nb.margin.wire | `KIT-01` | Провод уходит вниз. Значит, дёргали не из гостиной. | The wire runs down. So it wasn't pulled from the drawing room. | |
| nb.margin.feather | `HALL-01` | Перо первое. Тарн считает за меня шаги. | Feather one. Tarn is counting my steps for me. | |

### 6.5. Страница дела (чернила; одна-две фразы после каждой ступени)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.casepage.p18 | после П18 | 15 октября, утро. Кабинет Тарна был заперт, постель не тронута, на столе — чашка с горьким осадком. | 15 October, morning. Tarn's study was locked, the bed not slept in, a cup with bitter sediment on the desk. | |
| nb.casepage.study02 | после `STUDY-02` | «Полночь» отдала мне записку: седьмого октября Тарн проложил по дому путь — для меня. | Midnight gave me a note: on the seventh of October Tarn laid a path through the house — for me. | |
| nb.casepage.kit01 | после `KIT-01` | В 20:50 Марту позвали в пустую гостиную. Звонок дёрнули снизу. | At 20:50 Martha was called to the empty drawing room. The bell was pulled from below. | |
| nb.casepage.hall01 | после `HALL-01` | Часы в холле снова бьют. Путь ведёт в библиотеку и наверх. | The hall clock strikes again. The path leads to the library and upstairs. | |
| nb.casepage.case01 | после `CASE-01` | Глава 1 — заверенный отчёт (8.1). | Chapter 1 — the certified report (8.1). | служебная, ссылка на `nb.chapter1.*` |

---

## 7. Цели блокнота

`text` — базовый; `text_when` — «с адресом» на Л и Н; `text_hard` — на С. ID — по spec.

| Ключ | Цель / когда | RU | EN | Заметка |
|---|---|---|---|---|
| goal.g03.where_house | `G-03`, `text_when` после входа в дом | Открыть кабинет Тарна: восточный коридор | Open Tarn's study: the east corridor | |
| goal.g04 | `G-04`, после П18; закрывает `STUDY-02` | Что Тарн оставил в кабинете? | What did Tarn leave in his study? | |
| goal.g04.where | Л, Н | Что Тарн оставил в кабинете? «Полночь» на столе | What did Tarn leave in his study? Midnight on the desk | |
| goal.g04.hard | С | Что Тарн оставил для меня? | What did Tarn leave for me? | |
| goal.g05 | `G-05`, после `STUDY-02` (всегда) | Совиный путь начинается с часов | The Owl Path begins with the clock | v2.0: условие «если HALL-01 не решена» снято |
| goal.g05.where | Л, Н | Совиный путь начинается с часов: напольные часы в холле | The Owl Path begins with the clock: the grandfather clock in the hall | |
| goal.g06 | `G-06`, после `CASE-01` | Показать Веронике, что это не прогулка | Show Veronica this was no stroll | v2.0: `STUDY-02` уже есть по дереву |
| goal.g06.where | Л, Н | Показать Веронике, что это не прогулка: она в холле, у лестницы | Show Veronica this was no stroll: she's in the hall, by the stairs | |
| goal.g07 | `G-07`, после `HALL-01` | Открыть библиотеку | Open the library | |
| goal.g07.where | Л, Н | Открыть библиотеку: дверь в холле | Open the library: the door in the hall | |
| goal.s04 | `S-04`, после `KIT-004`; закрывает `KIT-01` | Почему молчит гостиная? | Why is the drawing room silent? | |
| goal.s04.where | Л, Н | Почему молчит гостиная? Щит звонков на кухне | Why is the drawing room silent? The bell board in the kitchen | |
| goal.s04.hard | С | Кто звонил из пустой комнаты? | Who rang from an empty room? | |
| goal.s05 | `S-05`, после `DIN-100`; закрывает `DIN-01` | Чьей чашки нет в буфете? | Whose cup is missing from the dresser? | |
| goal.s05.where | Л, Н | Чьей чашки нет в буфете? Буфет в столовой | Whose cup is missing from the dresser? The dresser in the dining room | v2.0: одна строка; путь к чашке — `HINT-NAV-DIN01-M` |
| goal.s05.hard | С | Чей узор ждёт замок из колец? | Whose pattern does the ring lock want? | |
| goal.s06 | `S-06`, после `LIV-004`; закрывает `LIV-02` | Что перекатывается в шкатулке? | What's rolling about in the box? | |
| goal.s06.where | Л, Н | Что в шкатулке? Она на камине в гостиной | What's in the box? It's on the drawing-room mantelpiece | |
| goal.s07 | `S-07`, после `STUDY-005` или `KIT-106`; закрывает `STUDY-01` | Взять пробу горького осадка | Take a sample of the bitter residue | |
| goal.s07.where | Л, Н | Взять пробу осадка: нужна чистая баночка | Take a sample of the residue: I need a clean jar | |
| goal.s08 | `S-08`, когда собраны 3 улики доски; закрывает `CASE-01` | Ушёл ли Тарн сам? | Did Tarn leave on his own? | |
| goal.s08.where | Л, Н | Ушёл ли Тарн сам? Доска дела в блокноте | Did Tarn leave on his own? The case board in my notebook | |

---

## 8. Головоломки: доска `CASE-01`, «Почему», реакции на ошибку

### 8.1. Доска `CASE-01` «Ушёл ли Тарн сам?» (ЛД 4 + поправки сценариста)

Этап 1 «Версии дома»: портреты с цитатой; игрок жмёт фразу → улику из всего блокнота → «Возразить». Версия попадает на доску, только когда игрок услышал её в разговоре (4.1–4.4). Этап 2 «Отчёт Клары»: пропуски заполняются фишками своего типа (только найденное); проверка — по абзацу на Л и Н, целиком на С. Цена ошибки — «уверенность» (Н 5, С 3; на нуле — сброс этапа, найденное не теряется). Уровни: версии Л — Б, Г; Н — А, Б, Г; С — А, Б, Г, Ю.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.case01.title | заголовок доски | Ушёл ли Тарн сам? | Did Tarn leave on his own? | |
| pz.case01.versions | этап 1 | Версии дома | What the house thinks | |
| pz.case01.report | этап 2 | Отчёт Клары | Clara's report | |
| pz.case01.object | кнопка этапа 1 | Возразить | Object | |
| pz.case01.certify | кнопка абзаца (Л, Н) | Заверить | Certify | |
| pz.case01.check | кнопка отчёта (С) | Проверить отчёт | Check the report | |
| pz.case01.stamp | печать на абзаце | Заверено | Certified | |
| pz.case01.refuted | метка на версии | Опровергнуто | Refuted | |
| pz.case01.not_asked | пустой портрет: версия ещё не услышана (spec H.1) | Ещё не спрашивала | Not asked yet | мысль `HINT-NAV-CASE01-M-VER` ведёт к человеку |
| pz.case01.ver.martha.title | версия А (Н, С) | Марта | Martha | |
| pz.case01.ver.martha.a | фраза | Пошёл к озеру ночью | Went down to the lake at night | нечем опровергнуть |
| pz.case01.ver.martha.b | фраза, **неверная** | в самый дождь — и пальто там бросил | in the pouring rain — and left his coat there | ← `CL-COAT-DRY` / `CL-HAT` |
| pz.case01.ver.martha.c | фраза | Утонул, бедный | Drowned, poor soul | нечем |
| pz.case01.ver.veronica.title | версия Б (все) | Вероника | Veronica | |
| pz.case01.ver.veronica.a | фраза | Отец уехал | Father has gone away | нечем |
| pz.case01.ver.veronica.b | фраза, **неверная** | Он давно собирался уехать | He'd been meaning to leave for a long time | ← `CL-NOTARY-NOTE` |
| pz.case01.ver.veronica.c | фраза, правда-ловушка | За ужином сказал: исправлю старую несправедливость | At dinner he said: I'll put an old wrong right | подтверждает `fact.tarn.dinner` |
| pz.case01.ver.felix.title | версия Г (все) | Феликс | Felix | |
| pz.case01.ver.felix.a | фраза | Пошёл гулять, как всегда | Went for a walk, as ever | нечем |
| pz.case01.ver.felix.b | фраза, не опровергается | Он каждый день ходит к озеру | He goes down to the lake every day | **не** «Пальто — его, светлое»: о пальто дом не знает (`GATEM-051`, `P21-006`), оговорки Феликса нет (решение 3). values `true_trap: { b: fact.coat_is_tarns }` → убрать |
| pz.case01.ver.felix.c | фраза, **неверная** | К мосткам с тех пор никто не ходил | Nobody's been down to the pier since | ← `CL-PRINTS` |
| pz.case01.ver.julian.title | версия Ю (С) | Юлиан | Julian | |
| pz.case01.ver.julian.a | фраза, правда-ловушка | Выпил свой чай | Drank his tea | `fact.tea_at_21` |
| pz.case01.ver.julian.b | фраза, **неверная** | и лёг пораньше, у себя в нише | and turned in early, in his alcove | ← `INF-ASLEEP-AT-DESK` |
| pz.case01.ver.julian.c | фраза | А утром ушёл сам | Then went out on his own in the morning | нечем |
| pz.case01.mid.title | шаг 1 (С, Юлиан) | Свести две улики | Put two clues together | |
| pz.case01.report.title | заголовок отчёта | Отчёт для «Атласа». Ночь на 15 октября | Report for Atlas. The night before 15 October | |
| pz.case01.p1.title | абзац 1 | Пальто и дождь | The coat and the rain | |
| pz.case01.p2.title | абзац 2 (Н, С) | Следы | The prints | |
| pz.case01.p3.title | абзац 3 | Чай и нотариус | The tea and the notary | название — spec 5.11 v2 |
| pz.case01.s.rain_tape | абзац 1, фраза `rain`, ветка ленты (Н, С) | Дождь кончился: {gap}. | The rain stopped: {gap}. | values `blanks.p1.rain.tape` |
| pz.case01.s.rain_barrel | абзац 1, фраза `rain`, ветка кадки (Н, С) | Ночью лило: {gap}. | It poured in the night: {gap}. | `blanks.p1.rain.barrel`; ветка, не порядок |
| pz.case01.s.dry | абзац 1, фраза `dry` | Вещи на мостках сверху сухие: {gap}. | The things on the pier are dry on top: {gap}. | |
| pz.case01.s.when | абзац 1, фраза `when` | Значит, их положили: {gap}. | So they were put there: {gap}. | |
| pz.case01.s.path | абзац 2, фраза `path` | После дождя к мосткам: {gap}. | After the rain, to the pier: {gap}. | |
| pz.case01.s.returned | абзац 2, фраза `returned` | Тот, кто ходил: {gap}. | Whoever went: {gap}. | |
| pz.case01.s.bell_place | абзац 3, `bell_place` (Н, С) | В 20:50 Марту позвали: {gap}. | At 20:50 Martha was called to: {gap}. | |
| pz.case01.s.tea | абзац 3, `tea` | В чае Тарна: {gap}. | In Tarn's tea: {gap}. | |
| pz.case01.s.letter_lead | абзац 3, связка перед `letter_to` (без пропуска) | Письмо Тарна с промокашки. | Tarn's letter on the blotter. | |
| pz.case01.s.letter_to | абзац 3, `letter_to` | Кому: {gap}. | To: {gap}. | поправка 5: о письме, а не «кого ждал» |
| pz.case01.s.letter_date | абзац 3, `letter_date` | Приехать: {gap}. | Come on: {gap}. | |
| pz.case01.s.teapot_who | абзац 3, `teapot_who` (С) | Кто подходил к чайнику, пока Марты не было: {gap}. | Who went near the teapot while Martha was out: {gap}. | верно — «неизвестно»; v2.1 Д1: Марта сама заваривала и наливала, поэтому «пока Марты не было» (опора — `CL-BELL`) |
| pz.case01.s.verdict | итог, `verdict` | Обычная прогулка: {gap}. | An ordinary stroll: {gap}. | поправка 4 |
| pz.case01.s.verdict_after | итог, после верного «нет» | Это не прогулка. | This was no stroll. | |
| pz.case01.chip.after_rain | фишка `when`, верная | после дождя | after the rain | ID фишек = values `chips` |
| pz.case01.chip.before_rain | фишка `when` | до дождя | before the rain | |
| pz.case01.chip.during_rain | фишка `when` | во время дождя | during the rain | |
| pz.case01.chip.came_back | фишка `choice_tracks`, верная | вернулся | came back | |
| pz.case01.chip.did_not_come_back | фишка `choice_tracks` | не вернулся | didn't come back | |
| pz.case01.chip.drawing_room | фишка `place`, верная | гостиная | the drawing room | |
| pz.case01.chip.kitchen | фишка `place` | кухня | the kitchen | |
| pz.case01.chip.study | фишка `place` | кабинет | the study | |
| pz.case01.chip.dining_room | фишка `place` (С) | столовая | the dining room | |
| pz.case01.chip.notary | фишка `person`, верная | нотариус | the notary | |
| pz.case01.chip.veronica | фишка `person` | Вероника | Veronica | |
| pz.case01.chip.clara_west | фишка `person` (Н, С), правда-ловушка | Клара Вест | Clara West | её имя — во втором отпечатке, письмо «Атласу» |
| pz.case01.chip.doctor | фишка `person` (С) | доктор | the doctor | |
| pz.case01.chip.unknown | фишка `person_teapot` (С), верная | неизвестно | unknown | не больше доказанного |
| pz.case01.chip.martha | фишка `person_teapot` (С) | Марта | Martha | |
| pz.case01.chip.felix | фишка `person_teapot` (С) | Феликс | Felix | в ряду со всеми |
| pz.case01.chip.julian | фишка `person_teapot` (С) | Юлиан | Julian | |
| pz.case01.chip.tarn | фишка `person_teapot` (С) | Тарн | Tarn | |
| pz.case01.chip.oct17 | фишка `date`, верная | 17 октября | 17 October | |
| pz.case01.chip.oct15 | фишка `date` | 15 октября | 15 October | |
| pz.case01.chip.oct7 | фишка `date` | 7 октября | 7 October | |
| pz.case01.chip.no | фишка `choice_verdict`, верная | нет | no | |
| pz.case01.chip.yes | фишка `choice_verdict` | да | yes | |

Фишки `time` («02:00», «23:15», «23:10», «20:00», «21:30») — сами значения из values `chips.time`, отдельных строк не нужно.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.chapter1.title | страница блокнота после итога | Глава 1. Ночь на 15 октября | Chapter 1. The night before 15 October | пропуски переписаны словами, чернилами |
| nb.chapter1.sign | подпись внизу | К. Вест, 15 октября | C. West, 15 October | |
| pz.confidence | шкала, все экраны-выводы обеих зон (Н, С) | Уверенность | Confidence | решение директора 3 |

LEGACY-ключи старой доски — 11.2.

### 8.2. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-KIT-01 | `KIT-01` | «Звонок цел — контакт сорвали рывком. А от провода "Гостиной" уходит лишний провод — вниз, к погребу.» | "The bell's fine — the contact was yanked loose. And a spare wire runs off the drawing-room line — down, towards the cellar." | словарь |
| LOGIC-KIT-02 | `KIT-02` | «Письмо записано дороже, чем берёт почта. Квитанция объясняет разницу: деньги лежали в самом письме. Каждую неделю — тому, чья это метка.» | "The letter is entered at more than the post charges. The receipt explains the difference: the money went inside the letter. Every week — to whoever owns that mark." | v2.1: без сумм (решение директора 9) — одна запись для test и release |
| LOGIC-LIV-01 | `LIV-01` | «Узор рамки сошёлся — каждый изразец на своём месте. В середине роза ветров: где изразец стоит, та и его сторона.» | "The frame pattern runs true — every tile in its place. A compass rose at the centre: where a tile sits is its direction." | |
| LOGIC-LIV-02-S1 | `LIV-02`, этап 1, Н | «Стенки сдвигаются по точкам: сначала та, где одна точка, потом две — и до четырёх. Каждая — куда показывает её стрелка.» | "The walls slide in dot order: first the one with one dot, then two — up to four. Each the way its arrow points." | ЛД 3.4: порядок и направление |
| LOGIC-LIV-02-S1-E | то же, Л | «Стенки сдвигаются по точкам: сначала та, где одна точка, потом две — и до трёх.» | "The walls slide in dot order: first the one with one dot, then two — up to three." | |
| LOGIC-LIV-02-S1-H | то же, С | «Стенки сдвигаются по точкам: от одной до пяти. Каждая — куда показывает её стрелка.» | "The walls slide in dot order: from one to five. Each the way its arrow points." | |
| LOGIC-LIV-02-S2 | этап 2 | «Каждая стрелка смотрит на стенку. Под стенкой — знак, у знака в таблице — число.» | "Each arrow points at a wall. Under the wall is a sign; the table gives the sign's number." | |
| LOGIC-LIV-02-S3 | этап 3, Н | «На снимке шкатулка перевёрнута — клеймо с другой стороны. Значит, и пальцы Тарна нужно перенести на другую сторону.» | "In the photo the box is the other way up — the stamp's on the other side. So Tarn's fingers move to the other side too." | |
| LOGIC-LIV-02-S3-E | этап 3, Л | «На снимке Тарн держит шкатулку так же, как я. И палец там же.» | "In the photo Tarn holds the box just as I do. And his finger's in the same place." | |
| LOGIC-LIV-02-S3-H | этап 3, С | «На снимке шкатулка повёрнута на четверть оборота. Повернула и пальцы.» | "In the photo the box is turned a quarter round. So I turned his fingers too." | |
| LOGIC-LIV-02 | карточка решения | «Точки — порядок стенок, знаки — цифры, снимок Тарна — какие цветки на дне нажать.» | "Dots for the order of the walls, signs for the digits, Tarn's photo for which flowers to press." | словарь |
| LOGIC-LIV-03 | `LIV-03` | «Снимок тот же, но у верстака на копии пусто. Человека убрали при ретуши.» | "The same photo, but on the copy the bench is empty. The man was retouched out." | |
| LOGIC-DIN-01 | `DIN-01` | «Пустое место в буфете — чашка Тарна. Листья, совиные глаза, зубцы — как на той, что в кабинете.» | "The empty place in the dresser is Tarn's cup. Leaves, owl eyes, gear teeth — like the one in his study." | |
| LOGIC-STUDY-02 | `STUDY-02`, Н | «Ушки, потом глаза, потом крылья, и только тогда хвост — как на эскизе. Сова сначала просыпается, потом расправляется.» | "Ears, then eyes, then wings, and only then the tail — just like the sketch. An owl wakes first, then spreads out." | |
| LOGIC-STUDY-02-E | Л | «Завод, ушки, глаза, клюв — по номерам на эскизе.» | "Wind, ears, eyes, beak — by the numbers on the sketch." | |
| LOGIC-STUDY-02-H | С | «Ушки, глаза, крылья, хвост — и когти перед самым клювом, чтобы не уронила.» | "Ears, eyes, wings, tail — and the claws just before the beak, so she doesn't drop it." | |
| LOGIC-STUDY-03 | `STUDY-03` | «В зеркале буквы встали на место: письмо нотариусу. Семнадцатого — и завещание в конце Совиного пути.» | "In the mirror the letters fall into place: a letter to the notary. The seventeenth — and the will at the end of the Owl Path." | |
| LOGIC-HALL-01-S0-H | `HALL-01`, С, этап «Подвес» | «Пружина, груз, вилка — по паспорту часов: и длина, и метка сошлись.» | "Spring, bob, crutch — by the clock's manual: both the length and the mark agree." | без чисел |
| LOGIC-HALL-01-S1 | этап «Механизм» (Л, Н) | «Груз — на метку, колесо с пятью спицами, якорь зубцами вниз — как на схеме.» | "Bob on its mark, the five-spoke wheel, anchor teeth down — as in the diagram." | словарь |
| LOGIC-HALL-01-S1-H | С, этап «Ход» | «Колесо с пятью спицами, якорь — на нужное число зубьев, зубцами вниз. Схема и паспорт сошлись.» | "The five-spoke wheel, the anchor spanning the right number of teeth, teeth down. The diagram and the manual agree." | |
| LOGIC-HALL-01-S2 | этап «Голос» (Л, Н) | «Один завод — для хода, второй — для боя. Стрелка на двенадцать, и они заговорили.» | "One winding for the going, one for the strike. Hand to twelve — and it speaks." | |
| LOGIC-HALL-01-S2-H | этап «Голос», С | «Сначала завод боя, потом хода, стопор боя отпущен, стрелка с совой на двенадцать — как на обороте записки.» | "First the strike winding, then the going train, the strike stop released, the owl hand to twelve — as on the back of the note." | |
| LOGIC-HALL-01 | карточка решения | «Схема на дверце, груз из шкатулки, ключ из буфета, рисунки с записки — и часы снова говорят.» | "The diagram on the door, the bob from the box, the key from the dresser, the drawings from the note — and the clock speaks again." | |
| LOGIC-CASE-01 | `CASE-01` (обе ветки дождя) | «Ночью лило, а пальто и шляпа сверху сухие — их положили после дождя. Тарн ждал нотариуса, а чай горчил. Нет, это не прогулка.» | "It poured in the night, yet the coat and hat are dry on top — laid there after the rain. Tarn was expecting the notary, and the tea was bitter. No — this was no stroll." | одна строка; `{rain_end_words}` не нужен |

### 8.3. Реакции на ошибку (`FB-*`) — КЛАРА (мысли)

Счётчика «N из M» на Н и С нет ни в одной загадке (решение директора). Л — реплики ниже; Н и С — поведение вещи и «уверенность».

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-GEN-01 | общая: порядок сбился, Н | «Сбилось.» | "Out of step." | |
| FB-GEN-02 | общая: не та вещь / не тот вариант, Н | «Не то.» | "Not that." | |
| FB-CONF-RESET | «уверенность» на нуле, все экраны-выводы обеих зон (`PIER-01`, `ALLEY-01`, `GATE-02`, `KIT-02`, `CASE-01`), Н и С | «Стоп. Я запуталась. Начну сначала — по записям, не наугад.» | "Stop. I've tangled myself up. I'll start again — from my notes, not by guesswork." | |
| FB-CONF-RESET-2 | второй и дальше сброс на том же экране | «Ещё раз. Медленно.» | "Once more. Slowly." | |
| FB-KIT01-N1 | `KIT-01`, «Проверка» при разомкнутой цепи, Н | «Тихо. Где-то разрыв.» | "Silent. There's a break somewhere." | |
| FB-KIT01-E1 | `KIT-01`, закреплённая перемычка, все уровни | «Эта на винте, не сдвинуть.» | "This one's screwed down. It won't turn." | |
| FB-KIT02-E1 | `KIT-02`, Л: строка верна, введена сумма строки целиком | «Строка та. Но почта берёт за письмо куда меньше. Куда делось остальное?» | "Right line. But the post charges far less for a letter. Where did the rest go?" | словарь |
| FB-KIT02-E2 | Л: «Марта взяла себе» | «Касса сходится до кроны. И есть квитанция почты.» | "The till balances to the crown. And there's a post-office receipt." | |
| FB-KIT02-E3 | Л: ошибка счёта самого игрока | «Итог у Марты верный. Пересчитаю.» | "Martha's total is right. I'll add it up again." | |
| FB-KIT02-N1 | Н: строка керосина | «Цены лавки я прочла до конца?» | "Did I read the shop prices to the end?" | словарь |
| FB-KIT02-N2 | Н и С: неверная сумма кассы (без цены — ошибка счёта, spec 5.2 v2) | «Пересчитаю.» | "I'll count again." | |
| FB-LIV01-E1 | `LIV-01`, Л: изразец не в своё гнездо | «Узор рамки не сходится. Этому изразцу — в другое гнездо.» | "The frame pattern doesn't line up. This tile belongs in another socket." | |
| FB-LIV01-H1 | С: осколок от другой печи | «Не встаёт. Глазурь чужая — от другой печи.» | "It won't sit. The glaze is wrong — from another stove." | |
| FB-LIV02-E1 | `LIV-02`, Л: этап 1 по убыванию | «Сбилось на первом шаге. Точки на стенках говорят, с какой начинать.» | "Wrong from the first step. The dots on the walls say which one comes first." | |
| FB-LIV02-E2 | Л: этап 2, знаки в порядке сдвига | «Числа верные, но не по порядку. Посмотрю, куда указывает стрелка над каждым колёсиком.» | "Right numbers, wrong order. I'll look where the arrow above each wheel points." | словарь |
| FB-LIV02-E3 | Л: этап 2, точки со стрелок | «Точки — для стенок. Для колёсиков — знаки.» | "The dots are for the walls. The wheels want the signs." | |
| FB-LIV02-N1 | Н: этап 2 | «Над колёсиками стрелки. Куда они смотрят?» | "There are arrows above the wheels. Where do they point?" | |
| FB-LIV02-N2 | Н: этап 3 без поворота | «Не то. Клеймо на снимке не там, где у меня.» | "Not that. The stamp in the photo isn't where it is on mine." | |
| FB-LIV02-L1 | этап 3, неверная пара: дно запирается, Л | «Щёлк — дно заперлось. Перевернуть, повернуть — и заново.» | "Click — the base has locked. Turn it over, turn it round — and again." | ЛД 3.4 |
| FB-LIV02-N3 | то же, Н и С | «Заперлось.» | "Locked." | |
| FB-LIV03-E1 | `LIV-03`, промах | «Тут они одинаковые.» | "They're the same here." | |
| FB-DIN01-E1 | `DIN-01`, Л: кайма чашки с полки | «Это чья-то чашка с полки. А чьей там нет?» | "That's one of the cups on the shelf. Whose is missing?" | |
| FB-DIN01-N1 | Н: не тот узор | «Не открывается. Не тот узор.» | "It won't open. Wrong pattern." | |
| FB-DIN01-N2 | Н: среднее сбито стопором | «Внешнее и внутреннее на месте… а среднее сдвинул стопор.» | "Outer and inner are right… but the catch has pushed the middle one." | словарь |
| FB-STUDY02-E1 | `STUDY-02`, Л | «Сбилось на шаге {step}. На эскизе он другой.» | "It went wrong at step {step}. The sketch shows something else." | на Н и С проверка — на клюве (ЛД 3.8), реплика `FB-GEN-01` |
| FB-HALL01-E1 | `HALL-01`, Л: якорь зубцами вверх | «Колёса не цепляются: якорь стоит зубцами вверх.» | "The wheels won't catch: the anchor's teeth are pointing up." | словарь |
| FB-HALL01-E2 | Л: груз не на метке | «Маятник качается, но сбивается: груз не там.» | "The pendulum swings, then falters: the bob's in the wrong place." | |
| FB-HALL01-E3 | Л: заведено одно отверстие | «Часы идут, но не бьют. Второй завод — для боя — пустой.» | "The clock's going but won't strike. The second winding — for the strike — is empty." | словарь |
| FB-HALL01-E4 | Л: на 12 часовая стрелка | «Не та стрелка. На рисунке — с совой.» | "Wrong hand. The drawing shows the one with the owl." | рисунок — оборот записки |
| FB-HALL01-N1 | Н и С: механизм | «Не идёт.» | "It won't go." | |
| FB-HALL01-N2 | Н и С: груз не там | «Тикает и останавливается.» | "It ticks, then stops." | |
| FB-HALL01-N3 | Н и С: одно отверстие | «Идут, но молчат.» | "Going, but silent." | |
| FB-HALL01-N4 | Н и С: не та стрелка | «Не бьют.» | "It won't strike." | |
| FB-HALL01-N5 | С: стопор боя не отпущен | «Заведено — и тишина.» | "Wound — and silence." | поведение механизма |
| FB-CASE01-T1 | доска, Л: улика против правдивой фразы | «С этим не поспоришь — так и было.» | "No arguing with that — it's true." | |
| FB-CASE01-T2 | Л: улика верная, но фраза не та | «Улика годится. Только спорит она с другой фразой.» | "The clue's good. It just argues with a different line." | |
| FB-CASE01-T3 | Л: улика не о том, версия Марты | «Марта говорит о дожде и о пальто. Что я записала о них?» | "Martha's talking about the rain and the coat. What did I note about those?" | |
| FB-CASE01-T4 | Л: то же, Вероника | «Вероника говорит о его планах. Что Тарн собирался делать дальше?» | "Veronica's talking about his plans. What was Tarn meaning to do next?" | |
| FB-CASE01-T5 | Л: то же, Феликс | «Феликс говорит о тропе к мосткам. Что я там видела?» | "Felix is talking about the path to the pier. What did I see there?" | |
| FB-CASE01-T6 | С: Юлиан, против фразы б — один дневник `CL-DIARY-LAST` (первая ошибка); `CL-BED` одна принимается (v2.1 Д2) | «Одного этого мало. Что ещё я знаю о том вечере в кабинете?» | "That alone isn't enough. What else do I know about that evening in the study?" | дальше `FB-CASE01-N` |
| FB-CASE01-P1 | Л: неверен абзац 1 | «В абзаце о пальто что-то не так. Перечитаю, что видела на мостках.» | "Something's wrong in the part about the coat. I'll reread what I saw on the pier." | |
| FB-CASE01-P3 | Л: неверен абзац 3 | «В абзаце о чае и письме что-то не так.» | "Something's wrong in the part about the tea and the letter." | |
| FB-CASE01-N | Н, С: любая ошибка | «Не сходится.» | "That doesn't hold." | |
| FB-CASE01-R | Н, С: абзац или отчёт не сошёлся | «Отчёт не сходится. Перечитаю записи.» | "The report doesn't hold together. I'll reread my notes." | |

---

## 9. Реакции после решения (`REACT-*`, 30)

Номер = тег: 1 `clean`, 2 `story`, 3 `after_errors`. `STUDY-01` — действие, реакций нет (`DLG-STUDY-024`).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| REACT-KIT01-1 | clean · surprised | «Звенит! Марта, ваш звонок снова в строю.» | "It rings! Martha, your bell's back in service." | |
| REACT-KIT01-2 | story · thoughtful | «Пока Марта ходила на пустой звонок, чайник стоял один. Мне это не нравится.» | "While Martha answered an empty bell, the teapot stood alone. I don't like that." | |
| REACT-KIT01-3 | after_errors · calm | «Провода победили меня дважды. На третий раз — я их.» | "The wires beat me twice. The third time, I beat them." | |
| REACT-KIT02-1 | clean · surprised | «Одна статья не сходится — и я её нашла. Лучшая минута в моей работе.» | "One entry doesn't add up — and I found it. The best minute in my line of work." | |
| REACT-KIT02-2 | story · thoughtful | «Деньги в письме каждую неделю — и вместо имени метка. Кому Тарн платит так тихо?» | "Money in a letter every week — and a mark instead of a name. Who is Tarn paying so quietly?" | словарь |
| REACT-KIT02-3 | after_errors · calm | «Дочь счетовода — и запуталась в кухонной книге. Хорошо, что Марта не видела.» | "An accountant's daughter, tangled in a kitchen ledger. Good thing Martha didn't see." | |
| REACT-LIV01-1 | clean · calm | «Рамка изразцов снова целая. Эти знаки я уже видела — на воротах.» | "The tile frame is whole again. I've seen these signs before — on the gateposts." | |
| REACT-LIV01-2 | story · thoughtful | «Знак, число, цвет, сторона. Тарн придумал свой язык. Для кого?» | "Sign, number, colour, direction. Tarn invented a language. For whom?" | |
| REACT-LIV01-3 | after_errors · calm | «Изразцы на месте. Не с первого раза — зато все.» | "The tiles are in. Not first time — but every one." | |
| REACT-LIV02-1 | clean · surprised | «Груз маятника — в шкатулке для безделушек. Тарн, вы неисправимы.» | "A pendulum bob in a trinket box. Tarn, you're incorrigible." | |
| REACT-LIV02-2 | story · thoughtful | «"В. и шкатулка" — девочка на снимке. Вероника? Знает ли она, что было в шкатулке теперь?» | "'V. and the box' — the girl in the photo. Veronica? Does she know what the box was holding now?" | v2.1 Д10: «В.» — догадка вопросом; ответ — `HOOK-004` |
| REACT-LIV02-3 | after_errors · calm | «Три замка в одной шкатулке. Попыток я насчитала больше.» | "Three locks in one box. I counted more attempts than that." | |
| REACT-LIV03-1 | clean · calm | «Хорошая ретушь. Но не безупречная.» | "Good retouching. But not flawless." | |
| REACT-LIV03-2 | story · thoughtful | «Кого убрали со снимка мастерской? И кто об этом попросил?» | "Who was taken out of the workshop photo? And who asked for it?" | |
| REACT-LIV03-3 | after_errors · calm | «Искать различия — почти как ловить подлоги. Почти.» | "Spotting differences is almost like catching fraud. Almost." | |
| REACT-DIN01-1 | clean · calm | «Кайма сошлась — и замок сдался.» | "The border lined up — and the lock gave in." | |
| REACT-DIN01-2 | story · thoughtful | «Ключ лежал среди семейных чашек. Тарн доверил его своим.» | "The key lay among the family cups. Tarn trusted it to his own." | |
| REACT-DIN01-3 | after_errors · calm | «Узор я помнила. Кольца — нет. Теперь договорились.» | "I remembered the pattern. The rings didn't. We've come to terms." | |
| REACT-STUDY02-1 | clean · surprised | «Она моргнула. Кажется, я тоже.» | "She blinked. I think I did too." | |
| REACT-STUDY02-2 | story · thoughtful | «Путь для меня он проложил ещё неделю назад. От кого такие предосторожности?» | "He laid this path for me a week ago. Who were all these precautions against?" | |
| REACT-STUDY02-3 | after_errors · calm | «Сова проснулась не сразу. В этом мы похожи.» | "The owl took a while to wake. We have that in common." | |
| REACT-STUDY03-1 | clean · calm | «Зеркальце из гостиной — и письмо читается. Мелочь, а приятно.» | "The little mirror from the drawing room — and the letter reads. A small thing, but pleasing." | |
| REACT-STUDY03-2 | story · thoughtful | «Завещание — в конце Совиного пути. Кто ещё в доме знает про этот путь?» | "The will waits at the end of the Owl Path. Who else in this house knows about it?" | |
| REACT-STUDY03-3 | after_errors · calm | «Читать задом наперёд я умею. Как выяснилось, не с первого раза.» | "I can read backwards. Not first time, as it turns out." | |
| REACT-HALL01-1 | clean · surprised | «Дом снова тикает в полный голос. А мелодию я уже не забуду.» | "The house is ticking at full voice again. And I won't forget that tune." | |
| REACT-HALL01-2 | story · thoughtful | «Перо первое. Значит, где-то есть последнее. Куда вы меня ведёте?» | "Feather one. So somewhere there's a last. Where are you leading me?" | |
| REACT-HALL01-3 | after_errors · calm | «Часовщик управился бы за минуту. Я — за несколько. Зато бьют.» | "A clockmaker would have managed in a minute. I took several. But it strikes." | |
| REACT-CASE01-1 | clean · calm | «Улик больше, чем версий. Вот теперь это дело.» | "More clues than theories. Now this is a case." | |
| REACT-CASE01-2 | story · thoughtful | «Не прогулка. Тогда где он провёл эту ночь — и где он сейчас?» | "Not a stroll. Then where did he spend the night — and where is he now?" | |
| REACT-CASE01-3 | after_errors · calm | «Версии я перекладывала не раз. Хорошо, что карандашом.» | "I moved those theories around more than once. Good thing it was in pencil." | словарь: «карточки» → «версии» |

---

## 10. Подсказки «Мысли» (только навигация; Л — сразу, Н — по таймеру)

Правила — библия 8. Ступени `-M` («не хватает») говорят, **где** искать, догадкой («наверняка», «может быть»), если игрок там ещё не был.

| ID | Контекст (узел, ступень) | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-P18-A1 | П18 (дверь кабинета), область 1 | «Ключ от кабинета у меня. Марта показала дверь.» | "I have the study key. Martha showed me the door." | |
| HINT-NAV-P18-A2 | П18, область 2 | «Кабинет в восточном крыле. Ключ — в сумке.» | "The study's in the east wing. The key's in my bag." | |
| HINT-NAV-P18-P1 | П18, точно 1 | «Дверь кабинета в восточном коридоре. Ключ подойдёт.» | "The study door, in the east corridor. The key will fit." | |
| HINT-NAV-P18-P2 | П18, точно 2 | «Восточный коридор, дверь Тарна. Пора открыть.» | "The east corridor, Tarn's door. Time to open it." | |
| HINT-NAV-KIT01-A1 | `KIT-01`, область 1 | «Марта просила взглянуть на звонок. Она на кухне.» | "Martha asked me to look at the bell. She's in the kitchen." | |
| HINT-NAV-KIT01-A2 | область 2 | «Марта говорила о звонке. Кухня должна это помнить.» | "Martha spoke of a bell. The kitchen should remember it." | |
| HINT-NAV-KIT01-P1 | точно 1 | «Щит звонков на кухне. Почему молчит "Гостиная"?» | "The bell board in the kitchen. Why is the drawing room silent?" | |
| HINT-NAV-KIT01-P2 | точно 2 | «Щит звонков открывается, как дверца. Что у него на обороте?» | "The bell board opens like a door. What's on the back?" | |
| HINT-NAV-KIT01-R | готовность | «Всё нужное у меня перед глазами. Ещё раз — по меди.» | "Everything I need is in front of me. Once more — follow the copper." | |
| HINT-NAV-KIT02-A1 | `KIT-02` (бонус), область 1 | «Не обязательно, но… у Марты на кухне всё записано.» | "Not essential, but… Martha writes everything down in the kitchen." | |
| HINT-NAV-KIT02-A2 | область 2 | «Касса Марты. Дочь счетовода не может пройти мимо.» | "Martha's accounts. An accountant's daughter can't walk past." | |
| HINT-NAV-KIT02-P1 | точно 1 | «Книга расходов Марты. Сходится ли касса?» | "Martha's account book. Does the till balance?" | |
| HINT-NAV-KIT02-P2 | точно 2 | «Книга, кошелёк и цены на стене. Сверю.» | "The book, the purse and the prices on the wall. I'll check them against each other." | |
| HINT-NAV-KIT02-R | готовность | «Все бумаги для сверки — на кухне.» | "All the papers for the check are in the kitchen." | |
| HINT-NAV-LIV01-A1 | `LIV-01`, область 1 | «В гостиной у камина что-то не так.» | "Something's not right at the drawing-room fireplace." | |
| HINT-NAV-LIV01-A2 | область 2 | «Камин в гостиной. В рамке пустые гнёзда.» | "The fireplace in the drawing room. Empty sockets in the frame." | |
| HINT-NAV-LIV01-P1 | точно 1 | «Изразцы в корзине у камина. Где их место?» | "Tiles in the basket by the fireplace. Where do they belong?" | |
| HINT-NAV-LIV01-P2 | точно 2 | «Изразцы сняли с камина. Вернуть бы их на место.» | "Someone took the tiles off the fireplace. They should go back." | |
| HINT-NAV-LIV01-R | готовность | «Всё для камина — в гостиной.» | "Everything for the fireplace is in the drawing room." | |
| HINT-NAV-LIV02-A1 | `LIV-02`, область 1 | «В гостиной что-то тяжёлое лежит не на своём месте.» | "Something heavy in the drawing room isn't where it belongs." | |
| HINT-NAV-LIV02-A2 | область 2 | «В гостиной есть вещь с секретом. У Тарна других не бывает.» | "There's something with a secret in the drawing room. Tarn makes nothing else." | |
| HINT-NAV-LIV02-P1 | точно 1 | «Шкатулка на камине. В ней что-то перекатывается.» | "The box on the mantelpiece. Something's rolling inside." | |
| HINT-NAV-LIV02-P2 | точно 2 | «Шкатулка на камине. Тарн не делал простых коробок.» | "The box on the mantelpiece. Tarn never made a plain box." | |
| HINT-NAV-LIV02-R | готовность | «Всё нужное для шкатулки — в гостиной.» | "All I need for the box is in the drawing room." | |
| HINT-NAV-LIV02-M | не хватает знаков | «Знаков на шкатулке я пока не понимаю. Наверняка они встречаются в доме ещё где-то.» | "I can't read the signs on the box yet. They're bound to turn up somewhere else in the house." | v2.0: было «Где Тарн их объяснял?» |
| HINT-NAV-LIV02-M-PHOTO | не хватает снимка | «Как открывается дно, я не знаю. Может, Тарна когда-то снимали с этой шкатулкой?» | "I don't know how the base opens. Perhaps Tarn was photographed with this box once?" | v2.0 |
| HINT-NAV-LIV03-A1 | `LIV-03` (бонус), область 1 | «Не обязательно, но… в гостиной два одинаковых снимка. Почти.» | "Not essential, but… there are two identical photos in the drawing room. Almost." | |
| HINT-NAV-LIV03-A2 | область 2 | «Снимок мастерской в рамке. Где-то я видела такой же.» | "The framed workshop photo. I've seen one just like it." | |
| HINT-NAV-LIV03-P1 | точно 1 | «Альбом и рамка в гостиной. Что изменилось на копии?» | "The album and the frame in the drawing room. What changed on the copy?" | |
| HINT-NAV-LIV03-P2 | точно 2 | «Оригинал в альбоме, копия в рамке. Сравню.» | "The original in the album, the copy in the frame. I'll compare." | |
| HINT-NAV-LIV03-R | готовность | «Оба снимка — в гостиной.» | "Both photos are in the drawing room." | |
| HINT-NAV-DIN01-A1 | `DIN-01`, область 1 | «В столовой что-то заперто.» | "Something's locked in the dining room." | |
| HINT-NAV-DIN01-A2 | область 2 | «Буфет в столовой. В ряду чашек пусто одно место.» | "The dresser in the dining room. One place in the row of cups is empty." | |
| HINT-NAV-DIN01-P1 | точно 1 | «Буфет в столовой. Чей узор ждёт этот замок?» | "The dresser in the dining room. Whose pattern does the lock want?" | |
| HINT-NAV-DIN01-P2 | точно 2 | «Замок из колец на буфете. Узоры — как каймы чашек.» | "The ring lock on the dresser. The patterns are like cup borders." | |
| HINT-NAV-DIN01-R | готовность | «Для этого замка у меня всё есть.» | "I have everything for this lock." | |
| HINT-NAV-DIN01-M | не хватает (нет `CL-STUDY-CUP`) | «Мне не хватает одной чашки. Где Тарн пил свой чай?» | "One cup's missing. Where did Tarn drink his tea?" | |
| HINT-NAV-STUDY01-A1 | `STUDY-01`, область 1 | «Чашка Тарна пахла горько. Это надо сохранить.» | "Tarn's cup smelt bitter. That should be kept." | |
| HINT-NAV-STUDY01-A2 | область 2 | «Горький осадок. Сохранить бы его — пусть потом посмотрит знающий человек.» | "A bitter residue. I should keep it — for someone who knows to look at later." | |
| HINT-NAV-STUDY01-P1 | точно 1 | «Осадок в чашке Тарна. Нужна чистая баночка.» | "The residue in Tarn's cup. I need a clean jar." | |
| HINT-NAV-STUDY01-P2 | точно 2 | «Осадок есть и в чашке, и в чайнике на кухне. Хватит одной пробы.» | "There's residue in the cup and in the kitchen teapot. One sample will do." | |
| HINT-NAV-STUDY01-R | готовность | «Баночка у меня. Осталось взять пробу.» | "I have the jar. Now to take the sample." | |
| HINT-NAV-STUDY01-M | не хватает (нет `IT-JAR`) | «Нужна чистая баночка. На кухне у Марты такая наверняка есть.» | "I need a clean jar. Martha's kitchen is bound to have one." | v2.0 |
| HINT-NAV-STUDY02-A1 | `STUDY-02`, область 1 | «Кабинет Тарна. Он ничего не делал без секрета.» | "Tarn's study. He never made anything without a secret." | |
| HINT-NAV-STUDY02-A2 | область 2 | «"Полночь" на столе Тарна. Она молчит.» | "Midnight on Tarn's desk. She's silent." | |
| HINT-NAV-STUDY02-P1 | точно 1 | «"Полночь" на столе. Надо понять, как её разбудить.» | "Midnight on the desk. I need to work out how to wake her." | |
| HINT-NAV-STUDY02-P2 | точно 2 | «Как будить "Полночь", Тарн наверняка зарисовал. У него в столе есть ящик.» | "Tarn must have drawn how to wake Midnight. His desk has a drawer." | v2.0 |
| HINT-NAV-STUDY02-R | готовность | «Всё нужное — на столе Тарна. Подумаю ещё.» | "Everything I need is on Tarn's desk. Let me think again." | |
| HINT-NAV-STUDY02-M | не хватает эскиза | «Как будить "Полночь" — не знаю. Тарн наверняка где-то это зарисовал.» | "I don't know how to wake Midnight. Tarn must have drawn it somewhere." | v2.0 |
| HINT-NAV-STUDY03-A1 | `STUDY-03`, область 1 | «Последнее, что писал Тарн, могло остаться в кабинете.» | "The last thing Tarn wrote may still be in the study." | |
| HINT-NAV-STUDY03-A2 | область 2 | «Стол Тарна. Бумага помнит больше, чем кажется.» | "Tarn's desk. Paper remembers more than you'd think." | |
| HINT-NAV-STUDY03-P1 | точно 1 | «Промокашка на столе. Буквы на ней задом наперёд.» | "The blotter on the desk. The letters on it run backwards." | словарь |
| HINT-NAV-STUDY03-P2 | точно 2 | «Зеркальные буквы на промокашке. Чем бы их перевернуть?» | "Mirror writing on the blotter. What would turn it round?" | |
| HINT-NAV-STUDY03-R | готовность | «Зеркальце у меня. Осталось приложить.» | "I have the mirror. I just need to use it." | |
| HINT-NAV-STUDY03-M | не хватает (нет `IT-HAND-MIRROR`) | «Нужно маленькое зеркало. В доме такое найдётся — у камина, у окна?» | "I need a small mirror. There'll be one in the house — by a fireplace, a window?" | v2.0 |
| HINT-NAV-STUDY03-M-OWL | промокашка под совой (нет `STUDY-02`) | «Промокашка под "Полночью". Пока сова спит, её не сдвинуть.» | "The blotter's under Midnight. While the owl sleeps, she won't budge." | v2.0 |
| HINT-NAV-HALL01-A1 | `HALL-01`, область 1 | «"Совиный путь начинается с часов". Часы в холле стоят.» | "'The Owl Path begins with the clock.' The hall clock has stopped." | |
| HINT-NAV-HALL01-A2 | область 2 | «Большие часы в холле молчат. Их можно пустить.» | "The big clock in the hall is silent. It could be got going." | v2.0: без условия |
| HINT-NAV-HALL01-P1 | точно 1 | «Напольные часы в холле. Надо заставить их пойти.» | "The hall clock. I need to get it going." | |
| HINT-NAV-HALL01-P2 | точно 2 | «Схема на дверце часов. Тарн нарисовал, как всё собрать.» | "The diagram on the clock door. Tarn drew how it all goes together." | схема механизма — на дверце (ЛД 2) |
| HINT-NAV-HALL01-P3 | точно, этап «Голос» | «Как вернуть часам голос, Тарн нарисовал на обороте записки.» | "Tarn drew how to give the clock back its voice on the back of his note." | v2.0 |
| HINT-NAV-HALL01-R | готовность | «Для часов у меня, похоже, всё есть.» | "I seem to have everything for the clock." | |
| HINT-NAV-HALL01-M | не хватает обоих | «Часам чего-то не хватает. В доме это где-то спрятано.» | "The clock's missing something. It's hidden somewhere in the house." | |
| HINT-NAV-HALL01-M-LIV | не хватает груза | «Часам ещё чего-то не хватает. Загляну в гостиную.» | "The clock still needs something. I'll look in the drawing room." | |
| HINT-NAV-HALL01-M-DIN | не хватает ключа | «Часам ещё чего-то не хватает. Загляну в столовую.» | "The clock still needs something. I'll look in the dining room." | |
| HINT-NAV-HALL01-M-NOTE | нет `STUDY-02` | «Часы подождут. Что Тарн оставил мне в кабинете?» | "The clock can wait. What did Tarn leave me in the study?" | v2.0 |
| HINT-NAV-CASE01-A1 | `CASE-01`, область 1 | «Пора сложить, что я знаю о той ночи.» | "Time to put together what I know about that night." | |
| HINT-NAV-CASE01-A2 | область 2 | «Улик всё больше. Пора разложить их по порядку.» | "The clues keep coming. Time to put them in order." | |
| HINT-NAV-CASE01-P1 | точно 1 | «Доска дела в блокноте. Ушёл ли Тарн сам?» | "The case board in my notebook. Did Tarn leave on his own?" | |
| HINT-NAV-CASE01-P2 | точно 2 | «Доска "Ушёл ли Тарн сам?" ждёт улик.» | "The 'Did Tarn leave on his own?' board is waiting for clues." | словарь |
| HINT-NAV-CASE01-R | готовность | «Улик для доски дела у меня достаточно.» | "I've got enough clues for the case board." | словарь |
| HINT-NAV-CASE01-M | не хватает фактов | «Для доски мне не хватает фактов. Я осмотрела не всё у ворот, у озера и в кабинете.» | "I'm missing facts for the board. I haven't checked everything at the gate, the lake and the study." | |
| HINT-NAV-CASE01-M-RAIN | Л, Н: нет ни `CL-RAIN`, ни `CL-BARREL` | «Ночью шёл дождь — но чем это доказать? Лента в сторожке. Или кадка у фонтана.» | "It rained in the night — but how do I prove it? The tape in the gatehouse. Or the barrel by the fountain." | |
| HINT-NAV-CASE01-M-VER | версии ещё не услышаны | «Что думают в доме? Я спросила ещё не всех.» | "What does the house think? I haven't asked everyone yet." | v2.0 |
| HINT-NAV-P21-A1 | `G-06`, область 1 | «Вероника верит в то, что можно доказать. Теперь мне есть что показать.» | "Veronica believes in what can be proved. Now I have something to show her." | |
| HINT-NAV-P21-A2 | область 2 | «Вероника в холле, у лестницы. Пора поговорить.» | "Veronica's in the hall, by the stairs. Time we talked." | |
| HINT-NAV-P21-P1 | точно 1 | «Вероника у лестницы. Покажу ей, что это не прогулка.» | "Veronica by the stairs. I'll show her this was no stroll." | |
| HINT-NAV-P21-P2 | точно 2 | «Холл, лестница, Вероника. Доказательства — при мне.» | "The hall, the stairs, Veronica. I have the proof with me." | |
| HINT-NAV-END2-A1 | конец зоны: обе ветки пройдены | «Ключ от библиотеки у меня, и Вероника пустила наверх. Дом ждёт дальше.» | "I have the library key, and Veronica has let me go upstairs. The house is waiting." | v2.0: конец — после обеих веток |
| HINT-NAV-END2-P1 | конец зоны, точно | «Библиотека и лестница — обе в холле.» | "The library and the stairs — both in the hall." | |
| HINT-NAV-END2-A2 | ключ есть, П21 нет | «Библиотека подождёт. Сначала — та ночь и Вероника.» | "The library can wait. First, that night — and Veronica." | v2.0 |

### 10.9. LEGACY — остаются в данных до переключения графа и экранов, затем удаляются (решение директора: строки «на случай другого порядка» убрать)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-031 | LEGACY: часы раньше «Полночи» — такого порядка больше нет | «"Верните им голос". Часы уже бьют. Выходит, Совиный путь я начала, не зная о нём.» | "'Give it back its voice.' The clock already strikes. So I'd started the Owl Path without knowing it." | ЗВ 13 |
| DLG-CASE-010 | LEGACY: доска раньше «Полночи» — такого порядка больше нет | «Веронике я покажу всё разом — когда узнаю, что Тарн оставил мне в кабинете.» | "I'll show Veronica everything at once — when I know what Tarn left me in the study." | |
| DLG-KIT-110 | LEGACY → `DLG-BARREL-001` | «"Кадку у фонтана вылила" — в восемь вечера. А утром она была полна через край.» | "'Emptied the barrel by the fountain' — at eight in the evening. And by morning it was brimming over." | |
| DLG-ALLEY-003B | LEGACY → `DLG-BARREL-001` | «Марта вылила её в восемь вечера. А теперь — через край.» | "Martha emptied it at eight last night. And now it's overflowing." | ID зоны 1 |
| DLG-KIT-032 | LEGACY: вывод за игрока | «Вечером пустая, утром через край. Ночью лило, и сильно.» | "Empty in the evening, brimming by morning. It poured in the night." | |
| DLG-STUDY-003-E | LEGACY: эскиза под стеклом нет | «Эскиз "Полночи" под стеклом. Части пронумерованы.» | "A sketch of Midnight under the glass. The parts are numbered." | → `STUDY-017-E` |
| DLG-STUDY-003 | LEGACY: то же | «Эскиз "Полночи" под стеклом. Часть номеров закрыло кольцо от чашки.» | "A sketch of Midnight under the glass. A cup ring has covered some of the numbers." | → `STUDY-017` |
| DLG-LIV-012 | LEGACY → `LIV-014`, `LIV-015` | «"Мастерская". Тот же снимок, что в альбоме? Почти.» | "'The Workshop'. The same photo as in the album? Almost." | опережала, если альбом не открыт |
| HINT-NAV-KIT02-M | LEGACY: `KIT-02` больше не ждёт доску | «Касса подождёт. Сначала разберусь с той ночью.» | "The accounts can wait. That night comes first." | |
| LOGIC-STUDY-01 | LEGACY: `STUDY-01` — действие | «Осадок горчит — и теперь он в баночке. В доме есть врач: пусть скажет, что это.» | "The residue is bitter — and now it's in a jar. There's a doctor in the house: let him say what it is." | → `DLG-STUDY-024` |
| REACT-STUDY01-1 | LEGACY · clean · calm | «Баночка для специй — лучшая улика утра. Марта простит.» | "A spice jar — the best evidence of the morning. Martha will forgive me." | |
| REACT-STUDY01-2 | LEGACY · story · thoughtful | «Горько. Он пил это вчера вечером. А что было потом?» | "Bitter. He drank this last night. And what happened after?" | |
| REACT-STUDY01-3 | LEGACY · after_errors · calm | «Аккуратность — не мой конёк. Но проба цела.» | "Neatness isn't my strong point. But the sample's intact." | |
| LOGIC-CASE-01-B | LEGACY → `LOGIC-CASE-01` | «Ночью лило — кадка к утру полна. А пальто и шляпа сверху сухие: их положили после дождя. Следы свежие, чай горький, нотариус ждал. Нет, это не прогулка.» | "It poured in the night — the barrel was full by morning. Yet the coat and hat are dry on top: they were laid after the rain. Fresh tracks, bitter tea, a notary expected. No — this was no stroll." | |
| FB-CASE01-E1 | LEGACY: старая доска | «Ворота открывали в 23:10. А этот довод — о другом.» | "The gate opened at 23:10. This point is about something else." | |
| FB-CASE01-E2 | LEGACY | «Карточки легли верно, а вывод — нет. Пальто под дождём не мокло. Как же он ушёл в дождь?» | "The cards are in the right places; the conclusion isn't. The coat was never rained on. So how did he go out in the rain?" | |
| FB-CASE01-E3 | LEGACY | «Карточки легли верно, а вывод — нет. Человек, который ждёт нотариуса, не уезжает в ночь.» | "The cards are in the right places; the conclusion isn't. A man expecting his notary doesn't leave in the night." | |
| FB-CASE01-E4 | LEGACY | «Карточки легли верно, а вывод — нет. С вечера под дождём пальто промокло бы насквозь.» | "The cards are in the right places; the conclusion isn't. Out in the rain since evening, that coat would be soaked." | |
| FB-CASE01-N1 | LEGACY | «Слоты верны. Вывод с ними не сходится.» | "The slots are right. The conclusion doesn't fit them." | |
| FB-CASE01-N2 | LEGACY | «Звонок говорит, что Марту увели. Что в чае была горечь, говорит только осадок.» | "The bell says Martha was drawn away. Only the residue says the tea was bitter." | |

---

## 11. Строки интерфейса новых экранов (`ui/strings.yaml`, без аудио)

### 11.1. Экраны, сумка, снимки, точки

Описание предмета в сумке — «что · откуда · зачем, если Клара уже знает»; после применения — строка `nb.status.used`.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.source | лоток «Рядом» | Рядом: {source} | Beside it: {source} | |
| pz.tray.missing | пустая ячейка лотка «?» (Л, Н; spec C.4) | Чего-то не хватает | Something's missing | было `pz.source.missing` |
| pz.tray.wrong | приложен не тот источник (Н) | Не то — это про другое. | Not that — it's about something else. | spec C.4 |
| pz.reset.done | плашка после «Сбросить», 4 с (spec C.5) | Этап сброшен | Stage reset | рядом — `pz.restore` |
| ui.next | кнопка просмотрщика текста (spec C.3) | Дальше | Next | зона 1 — `btn.next` «Дальше ›»; программисту: одна кнопка на обе зоны |
| ui.added_bag | плашка (spec C.1) | Добавлено в сумку: {item} | Added to bag: {item} | зона 1 — `hud.added_bag` «В сумке: {what}»; предлагаю везде `ui.added_bag` |
| ui.added_notebook | плашка (spec C.3) | Добавлено в блокнот: {item} | Added to notebook: {item} | зона 1 — `hud.added_notebook` (тот же текст, `{what}`) |
| ui.take_all | награда из 3+ предметов (spec C.1) | Взять всё | Take all | |
| ui.leave | карточка подбираемой вещи (spec C.1) | Оставить | Leave it | |
| pz.attach | лоток `DIN-01`, `LIV-02` (Н) | Приложить из блокнота | Attach from notebook | |
| pz.stage | многоэтапные | Этап {n} из {m} | Stage {n} of {m} | |
| pz.restore | после «Сброса», 4 с | Вернуть | Undo | designer.md |
| ui.take | награда, подбираемая вещь | Взять | Take | |
| doc.flip | документ с оборотом | Перевернуть | Turn over | |
| UI-KNOCK | субтитр стука | [Тук-тук.] | [Knock knock.] | 4.3; ID — spec v2.0-G (было `sfx.knock`) |
| sfx.felix.typewriter_stop | субтитр, Клара выходит в коридор после `STUDY-03` | [Машинка за дверью смолкла.] | [The typewriter behind the door falls silent.] | 11-я реакция дома |
| ui.speaker.voice_door | подпись говорящего за закрытой дверью | Голос за дверью | Voice behind the door | ID — spec v2.0-G (было `speaker.door_voice`) |
| speaker.JULIAN | подпись | Юлиан | Julian | |
| desk.label.cup | подпись предмета стола, первый осмотр (ЗВ 18) | Чашка | Cup | |
| desk.label.diary | то же | Дневник | Diary | |
| desk.label.clips | то же | Папка с вырезками | Folder of cuttings | |
| desk.label.midnight | то же | «Полночь» | Midnight | |
| desk.label.blotter | то же | Промокашка | Blotter | |
| desk.label.tiles | то же | Эскиз изразцов | Tile sketch | |
| desk.label.photo | то же | Снимок | Photograph | |
| desk.label.drawer | то же | Ящик стола | Desk drawer | |
| pz.kit01.title | `KIT-01` | Щит звонков: оборот | Bell board: back | |
| pz.kit01.check | кнопка | Проверка | Test | |
| UI-TUT-12 | первый экран `KIT-01` | Коснитесь перемычки, чтобы повернуть | Tap a link to turn it | |
| pz.kit02.question | `KIT-02` (ЛД 3.3) | Куда делись деньги Марты? | Where did Martha's money go? | |
| pz.kit02.step.till | шаг 1 «Касса», цель | Сначала: не взяла ли Марта себе? | First: did Martha keep some for herself? | ЗВ 4; ID = values `steps` (было `step1`) |
| pz.kit02.step.line | шаг 2 «Цены», цель | Какая запись дороже, чем стоит? | Which entry costs more than it should? | было `step2` |
| pz.kit02.step.explain | шаг 3 «Куда», цель | Куда ушла разница? | Where did the difference go? | было `step3`; без числа (у ЛД «Куда ушли 50?» — сумма [ТЕСТ] в тексте не нужна) |
| pz.kit02.sum | шаг 1, поле (Н, С) | В кошельке: | In the purse: | |
| pz.kit02.check_till | шаг 1, Л: кнопка | Сходится? | Does it balance? | spec 5.2 v2 |
| pz.kit02.diff | шаг 3, Н и С: поле перед вводом (spec v2.0.1) | Разница: | Difference: | после поля — «крон» / "crowns": `pz.kit02.crowns` |
| pz.kit02.crowns | единица после поля | крон | crowns | |
| pz.kit02.ok | итог шага | Сходится | It balances | галочка |
| pz.kit02.bad | итог шага | Не сходится | It doesn't balance | крестик |
| pz.liv01.title | `LIV-01` | Рамка изразцов | The tile frame | |
| UI-TUT-13 | первый экран `LIV-01` | Перетащите изразец в гнездо | Drag a tile into a socket | |
| UI-TUT-14 | `LIV-01`, С | Коснитесь изразца, чтобы повернуть | Tap a tile to turn it | |
| pz.liv02.title | `LIV-02` | Шкатулка | The box | |
| pz.liv02.flip | кнопка | Перевернуть | Turn over | |
| UI-TUT-15 | этап 1 `LIV-02` | Сдвиньте стенку пальцем | Slide a wall with your finger | |
| UI-TUT-21 | этап 3 `LIV-02` | Нажмите два цветка разом — как на снимке | Press two flowers at once — as in the photo | v2.0 |
| snaps.rotate | «Снимки», кнопка | Повернуть снимок | Rotate photo | |
| pz.liv03.question | `LIV-03` | Что ретушёр убрал с копии? | What did the retoucher remove from the copy? | |
| pz.liv03.counter | счётчик (допустим: это поиск) | Найдено: {n} из {m} | Found: {n} of {m} | |
| pz.liv03.slow | пауза после 3 промахов за 10 с | Не торопиться | Easy does it | |
| pz.liv03.original | подпись | Оригинал | Original | |
| pz.liv03.copy | подпись | Копия | Copy | |
| pz.din01.title | `DIN-01` | Замок буфета | The dresser lock | |
| pz.din01.pull | защёлка (ЛД 3.8) | Потянуть | Pull | |
| UI-TUT-16 | первый экран `DIN-01` | Проведите по кольцу, чтобы повернуть | Swipe along a ring to turn it | |
| pz.study01.action | `STUDY-01`, подпись действия | Собрать осадок со дна | Collect the sediment from the bottom | ЗВ 6: действие, не загадка |
| UI-TUT-17 | первое применение вещи | Выберите вещь в сумке и коснитесь, к чему её приложить | Pick an item in the bag, then tap what to use it on | |
| pz.study02.title | `STUDY-02` | «Полночь» | Midnight | |
| pz.study03.write | `STUDY-03`, под листом | Записать в блокнот | Write it down | ЗВ 14 |
| UI-TUT-18 | `STUDY-03` | Ведите зеркальцем по промокашке | Slide the mirror over the blotter | |
| pz.hall01.title | `HALL-01` | Часы холла | The hall clock | |
| pz.hall01.stage1 | этап «Механизм» (Л, Н) | Механизм | Movement | |
| pz.hall01.stage_hang | этап «Подвес» (С) | Подвес | Suspension | v2.0 |
| pz.hall01.stage_train | этап «Ход» (С) | Ход | Going train | v2.0 |
| pz.hall01.stage2 | этап «Голос» | Голос | Voice | v2.0: было «Завод и бой»; слово из записки |
| pz.hall01.tray | лоток деталей | Детали | Parts | |
| pz.hall01.start | рычаг | Пустить | Start | |
| UI-TUT-19 | `HALL-01` | Перетащите деталь на место | Drag a part into place | |
| UI-TUT-20 | `HALL-01` | Коснитесь детали, чтобы перевернуть | Tap a part to turn it over | якорь |
| item.jar | сумка | Пустая баночка | Empty jar | |
| item.jar.desc | | Пустая баночка из-под специй, чистая. С полки на кухне Марты. | An empty spice jar, clean. From the shelf in Martha's kitchen. | |
| item.sediment_jar | | Проба осадка | Residue sample | |
| item.sediment_jar.desc | | Горький осадок из чашки Тарна. Покажу доктору. | Bitter sediment from Tarn's cup. For the doctor. | |
| item.sediment_jar.desc_pot | | Горький осадок из хозяйского чайника. Покажу доктору. | Bitter sediment from the master's teapot. For the doctor. | |
| item.hand_mirror | | Карманное зеркальце | Pocket mirror | после `STUDY-03` остаётся на столе у промокашки (ЛД 1.2) |
| item.hand_mirror.desc | | Карманное зеркальце с каминной полки в гостиной. | A pocket mirror from the drawing-room mantelpiece. | |
| item.poker | | Кочерга | Poker | |
| item.poker.desc | | Кочерга из гостиной. Тяжёлая — взяла на всякий случай. | The drawing-room poker. Heavy — taken just in case. | |
| item.pendulum_bob | | Груз маятника | Pendulum bob | |
| item.pendulum_bob.desc | | Груз маятника: латунный диск с крюком. Был спрятан под дном шкатулки. | The pendulum bob: a brass disc with a hook. Hidden under the base of the box. | |
| item.clock_key | | Ключ завода | Winding key | |
| item.clock_key.desc | | Ключ завода, квадратная головка. Лежал под замком в буфете. | The winding key, square head. It was locked in the dresser. | |
| item.lib_key | | Ключ от библиотеки | Library key | |
| item.lib_key.desc | | Ключ с биркой «Библиотека». Выпал из часов в холле. | A key tagged 'Library'. It fell out of the hall clock. | |
| item.clock_card | | Карточка с прорезями | Punched card | |
| item.clock_card.desc | | Карточка с прорезями из часов. На обороте — ряд маленьких циферблатов. | A punched card from the clock. A row of tiny clock faces on the back. | |
| item.owlpath | | Совиный путь | The Owl Path | мешочек латунных перьев |
| item.owlpath.desc | | Латунных перьев: {n}. | Brass feathers: {n}. | словарь |
| doc.path.meta | страница блокнота | Метазагадка | The meta-puzzle | |
| snap.painting | «Снимки» | Картина «Сова над озером» | 'Owl over the Lake' painting | |
| snap.bus | | Расписание автобуса | Bus timetable | |
| snap.placecards | | Карточки рассадки | Place cards | |
| snap.box_photo | | Снимок: Тарн со шкатулкой | Photo: Tarn with the box | |
| snap.midnight_sketch | | Эскиз «Полночи» (ящик стола) | Sketch of Midnight (desk drawer) | откуда — в подписи |
| snap.tiles_sketch | | Эскиз изразцов | Sketch of the tiles | |
| snap.cup | | Чашка Тарна | Tarn's cup | |
| snap.workshop_1901 | `SNAP-LIV-WORKSHOP-1901` (spec D) | Снимок: «Мастерская, 1901» (альбом) | Photo: 'The Workshop, 1901' (album) | |
| snap.workshop_copy | `SNAP-LIV-WORKSHOP-COPY` (spec D) | Снимок: «Мастерская», копия (рамка) | Photo: 'The Workshop', copy (frame) | |
| vp.VP-HALL-1 | название точки / карта | Холл | The hall | |
| vp.VP-CORR-1 | | Восточный коридор | East corridor | |
| vp.VP-LIV-1 | | Гостиная: камин | Drawing room: fireplace | |
| vp.VP-LIV-2 | | Гостиная: у окна | Drawing room: window | |
| vp.VP-DIN-1 | | Столовая | Dining room | |
| vp.VP-KIT-1 | | Кухня | Kitchen | |
| vp.VP-STUDY-1 | | Кабинет: стол | Study: desk | |
| vp.VP-STUDY-2 | | Кабинет: ниша | Study: alcove | словарь |
| exit.to_hall | метка перехода | В холл | To the hall | |
| exit.to_corr | | В восточный коридор | To the east corridor | |
| exit.to_living | | В гостиную | To the drawing room | |
| exit.to_window | | К окну | To the window | |
| exit.to_fireplace | | К камину | To the fireplace | |
| exit.to_dining | | В столовую | To the dining room | |
| exit.to_kitchen | | На кухню | To the kitchen | |
| exit.to_study | | В кабинет | To the study | |
| exit.to_alcove | | К нише | To the alcove | словарь |
| exit.to_desk | | К столу | To the desk | |
| exit.to_terrace | | На террасу | To the terrace | |
| exit.to_house | с аллеи через террасу | В кабинет через террасу | Into the study by the terrace | |
| map.floor1 | заголовок плана | Первый этаж | Ground floor | |
| UI-END2-01 | экран конца зоны, заголовок | Конец зоны 2 | End of zone 2 | |
| UI-END2-02 | подзаголовок | Библиотека и второй этаж — следующая зона | The library and the upper floor — next zone | |
| UI-END2-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | |
| UI-END2-04 | статистика | Улик акта I: {n} | Act I clues: {n} | |
| UI-END2-05 | карточка, если остались бонусы | Остались необязательные загадки. Идти дальше? | Some optional puzzles are left. Go on? | v2.0: обязательное к концу зоны пройдено всегда |
| UI-END2-06 | список (Л, Н) | Не осмотрено: | Not yet examined: | |
| UI-END2-07 | кнопка | Продолжить | Continue | |
| UI-END2-08 | кнопка | Остаться | Stay | |

### 11.2. LEGACY-ключи (остаются, пока экраны не переключены)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.reset | общая кнопка (уже в `strings.yaml`) | Сброс | Reset | |
| pz.case01.claim | LEGACY: старая доска | доказывает, что… | proves that… | |
| pz.case01.slot.c1 | LEGACY | …ночью шёл сильный дождь | …it rained heavily in the night | |
| pz.case01.slot.c2 | LEGACY | …вещи Тарна положили на мостки уже после дождя | …Tarn's things were put on the pier after the rain | |
| pz.case01.slot.c3 | LEGACY | …после дождя кто-то сходил к мосткам и вернулся | …after the rain, someone went down to the pier and came back | |
| pz.case01.slot.c4 | LEGACY | …в чае Тарна было что-то горькое | …there was something bitter in Tarn's tea | |
| pz.case01.slot.c5 | LEGACY | …Тарн не собирался исчезать до встречи с нотариусом | …Tarn had no plan to vanish before seeing the notary | |
| pz.case01.slot.c6 | LEGACY | …пока заваривался чай, Марту позвали в пустую комнату | …while the tea was brewing, Martha was called to an empty room | |
| pz.case01.concl.A | LEGACY | Тарн ушёл к озеру ночью, в дождь, и утонул. | Tarn went down to the lake in the night, in the rain, and drowned. | |
| pz.case01.concl.B | LEGACY | Тарн уехал из усадьбы в 23:10, когда открывали ворота. | Tarn left the estate at 23:10, when the gate was opened. | |
| pz.case01.concl.C | LEGACY | Это не прогулка: вещи принесли на мостки после дождя, а Тарн ждал нотариуса и пил горький чай. | This was no stroll: his things were brought to the pier after the rain, and Tarn was expecting the notary and drank bitter tea. | |
| pz.case01.concl.D | LEGACY | Тарн ушёл гулять вечером, до дождя, и пальто лежит там с тех пор. | Tarn went for a walk in the evening, before the rain, and the coat has lain there ever since. | |
| pz.case01.done | LEGACY | Готово | Done | |
| pz.case01.pool | LEGACY | Улики | Clues | словарь |
| pz.case01.conclusion | LEGACY | Вывод | Conclusion | |
| pz.kit02.claim.line | LEGACY: старый `KIT-02` | …эта строка расходится с ценами | …this entry doesn't match the prices | |
| pz.kit02.claim.explain | LEGACY | …а это объясняет, куда ушла разница | …and this explains where the difference went | |
| pz.kit02.claim.till | LEGACY | …и касса сходится до кроны | …and the till balances to the crown | |
| goal.s05.where_nocup | LEGACY | Чьей чашки нет в буфете? Спросить Марту о чашках | Whose cup is missing from the dresser? Ask Martha about the cups | |
| q.barrel.line2 | LEGACY | Марта вылила её в 20:00. | Martha emptied it at 20:00. | |
| pz.hall01.stage2_old | LEGACY: старая подпись этапа | Завод и бой | Winding and striking | |

### 11.3. Зона 1, `ALLEY-01` на Н и С (`slice-01-spec` 16.4; строки общие, sync кладёт их в `strings_zone2.yaml`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.alley01.task.print | строка задания, Н и С (отметка по отпечатку) | Отметьте каждый свежий отпечаток человека и куда он ведёт | Mark every fresh human footprint and which way it leads | на Л — прежний `pz.alley01.task` |
| pz.alley01.explain.question | шаг «вывод», Н и С | Что это значит? | What does this mean? | |
| pz.alley01.explain.went_and_back | вывод, **верный** | Кто-то сходил к мосткам после дождя и вернулся. | Someone went down to the pier after the rain and came back. | = `LOGIC-ALLEY-01`, `CL-PRINTS` |
| pz.alley01.explain.two_went | вывод | К мосткам после дождя спустились двое. | Two people went down to the pier after the rain. | ловушка: две цепочки — один шаг, туда и обратно |
| pz.alley01.explain.came_from_pier | вывод | Кто-то поднялся с мостков, а вниз не спускался. | Someone came up from the pier without ever going down. | ловушка: есть и цепочка к озеру |
| pz.alley01.explain.old_tracks | вывод | Следы старые — их оставили до дождя. | The tracks are old — left before the rain. | ловушка: края острые, воды нет |

### 11.4. Строки движка по замечаниям владельца v3 (заглушки программиста Б из `strings_zone2_engine.yaml`, ID те же)

**Программисту:** после sync удалить эти 8 ключей из `strings_zone2_engine.yaml` — `data_build` не допускает двух определений одного ключа.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.tray.check_first | `DIN-01`: «Потянуть» без приложенного снимка (без траты уверенности) | Сначала сверюсь со снимком чашки. | First I'll check against the photo of the cup. | Клара говорит, что сделает, а не ответ |
| pz.tray.missing.PZ-DIN-01 | `DIN-01`, пустой лоток, Л и Н | Нужен снимок чашки — приложите из блокнота | You need the photo of the cup — attach it from the notebook | зам. 17; на С лотка нет. Чашку игрок к этому времени видел (`DIN-01` ← `CL-STUDY-CUP`) |
| q.envelopes | «Вопросы дела», после `KIT-02` | Кому Тарн каждую неделю посылает ценное письмо? | Who does Tarn send an insured letter to every week? | зам. 12; суммы в вопросе нет — она в карточке |
| money.unit | валюта после суммы (зам. 11) | кр. | cr. | в речи — словом: «крон» / "crowns" |
| nb.tab.people | закладка блокнота | Люди | People | |
| nb.tab.materials | закладка: документы, снимки, коды (зам. 15) | Материалы | Materials | |
| nb.suspect | отметка в «Людях», ставит игрок | Подозреваю | I suspect | игра не оценивает (видение, п. 5) |
| pz.alley01.sample | `ALLEY-01`, подпись обучающего образца (зам. 1) | Образец: так идёт один человек | Sample: one person walking | |

---

## 12. Счёт и проверка

### 12.1. Счёт (v2.1, 06.12)

- Строк-реплик в таблицах (`DLG/FB/LOGIC/HINT/REACT`): **460**, из них **20** LEGACY → живых **≈440**. Из них новых в v2.1: **32** («живой дом»: `HOOK-012…021`, `LIFE-001…013`, `LIFE-020…027`, `BILJ-009`); переписаны по `dialogue-style.md` ≈**180** (вход, осмотр 2.1–2.8, двери, разговоры 4.1–4.5, реакции 4.7, логика и ошибки 8, реакции 9).
- Знаки — **оценка** (средняя реплика ≈65 знаков RU, ≈70 EN): ≈**29 000 RU** и ≈**31 000 EN**. Записки Тарна не озвучиваются (решение 10), документы и интерфейс — тоже. Точный счёт — `sync_lines_from_spec.py --dry-run` (сценарист запустить не смог — нет командной строки).
- Числа: ни в одной реплике нет сумм, показаний счётчика и тестовых значений — их можно озвучивать одной записью для test и release.

### 12.1-old. Счёт (v2.0)

- Реплики (`DLG/FB/LOGIC/HINT/REACT`) в разделах 1–10: около **390**, из них ~**90** новых или переписанных и **20** LEGACY (10.9). Точный счёт — `sync_lines_from_spec.py --dry-run` (сценарист в этой сессии запустить не смог — нет командной строки; прошу программиста).
- Строки интерфейса и документы: около **480** ключей, из них новых ~**250** (карточки улик 6.1 — 115, доска 8.1 — 70, хроника, страница дела, поля, альбом, паспорт, оборот, сумка, экраны) и **22** LEGACY (11.2).
- Реакции после решения: 30 (`STUDY-01` — действие).

### 12.2. Проверка

- **Порядок (бриф 28).** «Полночь» → промокашка (`STUDY-002` стопор, `STUDY-023`), «Полночь» → часы (`HALL-019` до записки, `G-05` всегда); доска ← промокашка, звонок, проба; П21 ← доска. Строки «на случай другого порядка» — только LEGACY. Состояния (`HALL-010B/C`, `LIV-009/005`, `STUDY-006/006B`, `nb.margin.newspaper`) зависят от того, что есть, и ни одна не говорит неверного.
- **Знание.** Каждая новая реплика опирается на увиденное: «груз маятника» и «ключ завода» — сцена входа (`HALL-010`); «такой вставляют в циферблат» (`DIN-104`) — то же; Марта о пальто и дожде — видела с дороги, вылила кадку; Вероника и Феликс о пальто не говорят (дом не знает, `GATEM-051`); Юлиан знает, где спит дядя. Подсказки `-M` — догадкой.
- **Голос Клары (13.8).** «Подлили», «усыпили», «подстава», «нарочно» — нет; итог доски — «обычная прогулка: нет», не «ушёл не сам»; фишка «неизвестно» у чайника. Самолюбование — без новых (новые реплики Клары нейтральны).
- **Единственность доски** (для ЛД): в каждой версии одна опровержимая фраза; правды-ловушки (Б-в, Г-б, Ю-а) подтверждаемы; абзац 3 — о письме (ответ один); итог — один.
- **Локализация.** Фишки — в именительном после двоеточия; паспорт часов — число после двоеточия; игры слов нет; «В. и шкатулка» / "V. and the box" — инициал одинаков.
- **Словарь** (0.2) — проверен по всем таблицам файла и по зоне 1 (`slice-01-spec.md` 15).

---

## 13. Левел-дизайнеру: что согласовать в spec v2.0

Сверено со spec v2.0 (v2.0-G, H.1, values `test.yaml`) 30.11. Каждый ID текста, на который ссылается spec, есть в этом файле. Где мы назвали одно и то же по-разному, оставлен **ID spec**, кроме пунктов «оставлен ID сценариста» — их прошу внести в spec/values.

### 13.1. Сверка ID (было в texts v2.0 → стало)

| Было | Стало | Где | Почему |
|---|---|---|---|
| `DLG-HALL-015D` | `DLG-END2-010` | 3 | ID spec B.3, `early_lines.library_before_p21`; текст сценариста (черновик ЛД не объяснял, при чём Вероника к библиотеке) |
| `DLG-HALL-014D` | `DLG-END2-011` | 3 | ID spec, `stairs_before_clock` |
| `DLG-LIV-017` «Пальцы на снимке…» | `DLG-LIV-016` | 2.3 | ID spec 5.4 v2 |
| `DLG-LIV-016` «Знаки под колёсиками…» | `DLG-LIV-017` | 2.3 | spec: «ID назначит сценарист» |
| `DLG-LIV-042-H`, `-045` (лампа, резерв), `-046…053` | `DLG-LIV-041…051` по составу spec 5.5 v2: Л 040–044, Н + 045 тень мастера, 046 две кружки, 047 отражение; С + 048 фартуки, 049 шов половиц, 050 тень лампы, 051 ручка тисков | 2.4 | ровно 12; «стёкла окна», «третья кружка», «часы вперёд» (С) — сняты, в составе spec их нет |
| `DLG-BILJ-006` (вопрос Клары), `-007` (версия) | `DLG-BILJ-008` (вопрос, звучит первым), `DLG-BILJ-006` (версия) | 4.4 | values `versions_def.JULIAN.line: DLG-BILJ-006` |
| `pz.source.missing` | `pz.tray.missing` | 11.1 | spec C.4 |
| `sfx.knock` | `UI-KNOCK` | 11.1 | spec v2.0-G |
| `speaker.door_voice` | `ui.speaker.voice_door` | 11.1 | spec v2.0-G |
| `pz.kit02.step1/2/3` | `pz.kit02.step.till/line/explain` | 11.1 | values `steps` |
| `pz.case01.not_heard` | `pz.case01.not_asked` «Ещё не спрашивала» | 8.1 | spec H.1 |
| `pz.case01.mid.julian` | `card.inf_asleep_at_desk` | 6.0 | узел `INF-ASLEEP-AT-DESK` |
| `doc.passport.*`, `{bob_mark}`, `{anchor_teeth}` | `doc.clock_passport.*`, `{bob_mark_from_bottom}`, `{anchor_span_teeth}` | 5.8 | values `PZ-HALL-01.passport` |
| `fact.martha.tea` | `fact.tea_at_21` | 6.0 | values `true_trap` |
| `nb.tab.chronicle` | `nb.timeline` | 6.1 | spec 5.11 v2 |
| `pz.case01.p1.tape/.barrel/.easy`, `p2`, `p3/.easy/.hard`, `final` (абзацы целиком) | `pz.case01.s.<фраза>`: `rain_tape`, `rain_barrel`, `dry`, `when`, `path`, `returned`, `bell_place`, `tea`, `letter_lead`, `letter_to`, `letter_date`, `teapot_who`, `verdict`, `verdict_after`; пропуск — `{gap}` | 8.1 | values `report.*_sentences` и `blanks` — по фразам; абзац собирает экран по уровню |
| `pz.case01.chip.after/before/during/not_back/drawing/dining/clara/d17/d15/d7`, время `chip.rain_end/…` | `chip.after_rain/before_rain/during_rain/did_not_come_back/drawing_room/dining_room/clara_west/oct17/oct15/oct7`; время — само значение из values | 8.1 | ID фишек = values `chips` |
| `pz.case01.p3.title` «Чай и письмо» | «Чай и нотариус» | 8.1 | название spec |
| `hud.added_bag`, `hud.added_notebook`, `btn.next` (зона 1) | + `ui.added_bag`, `ui.added_notebook`, `ui.next` (новые, `{item}`) | 11.1 | spec C.1, C.3; **программисту:** оставить одну пару ключей на обе зоны |
| — | новые: `ui.take_all`, `ui.leave`, `pz.tray.wrong`, `pz.reset.done`, `pz.kit02.check_till`, `FB-KIT02-N2`, `snap.workshop_1901`, `snap.workshop_copy` | 11.1, 8.3 | строки, которые spec называет словами, без ID |

**Оставлен ID сценариста** (прошу ЛД поправить spec/values):
- `DLG-STUDY-006` — край промокашки под совой (= `locked_line` spec) и **`DLG-STUDY-006B`** — промокашка после `STUDY-02`. В spec — «`-006` (два состояния)»; в данных два ID проще.
- `DLG-STUDY-017` — три уровня: `-017-E` (Л), `-017` (Н), `-017-H` (С).
- **Версия Феликса, фраза б:** «Он каждый день ходит к озеру», а не «Пальто — его, светлое» (spec 5.11 v2, values `true_trap: { b: fact.coat_is_tarns }`). О пальто дом не знает (`GATEM-051`, Вероника удивлена в `P21-006`), оговорки Феликса о пальто нет (решение 3). Прошу в values убрать `true_trap` у Феликса: фраза б просто не опровергается.

### 13.2. Ответы на вопросы ЛД

1. **Единственность моих поправок** — проверено по values `versions_def` и `blanks`:
   - Вероника: опровержима только б (← `CL-NOTARY-NOTE`); а «уехал» — ни одной улике прямо не противоречит; в — правда (`fact.tarn.dinner`). Без «23:10» в цитате не остаётся фразы, зависящей от необязательного осмотра.
   - Феликс: опровержима только в (← `CL-PRINTS`); а «пошёл гулять, как всегда» не опровергается (сухое пальто говорит, **когда положили вещи**, а не гулял ли Тарн); б — не опровергается. Две неверных фраз нет.
   - Юлиан: б не опровергается одной уликой — `CL-DIARY-LAST` даёт только «в 21:30 писал», `CL-BED` — только «постель не тронута»; вместе → `INF-ASLEEP-AT-DESK`. а — правда (`fact.tea_at_21`), в — не опровергается.
   - Абзац 3 «Кому: [человек]»: верна одна фишка — нотариус. «Клара Вест» не подходит: её имя во втором отпечатке, но то письмо адресовано «Атласу». «Вероника», «доктор» ни в одном письме не адресаты. «Приехать: [дата]» — только 17 октября (15-е — день приезда Клары, но письмо нотариусу говорит «семнадцатого»; 7-е — дата записки «Полночи»).
   - Итог «Обычная прогулка: [нет/да]» — один ответ; «да» противоречит заверенным абзацам 1–3.
   - `teapot_who` (С): «неизвестно» — единственное, что доказано в акте I; любое имя — больше доказанного.
2. **Числа паспорта** (values `passport`: `bob_mark_from_bottom: 2`, `anchor_span_teeth: 3`, `spring: short`) — в текст идут параметрами после двоеточия, без падежа; совпадают с `door_smudged: [bob_target, anchor_span]` (что затёрто на дверце, то даёт паспорт). Числа 2 и 3 не код и не время, с запрещёнными значениями (09:40, 17:20, 5:20, 3:50) не пересекаются. Пружина — словом «короткая» (= `spring: short`).
3. **Камин из холла не виден** (`slice-02-layout-actual.md`): камин — на южной стене гостиной (северо-запад дома), вход из холла — под углом 321°; в VP-HALL-1 зоны камина нет. Поэтому `DLG-HOOK-003` переписана: Вероника у телефона **слышала** стук изразцов («Это вы стучали у камина?») и говорит это при следующем касании, вместо вступления. Опора — звук, а не взгляд.

### 13.3. Прочее

- **Тема Юлиана** — только на С (Л и Н — прежняя граница `BILJ-005`); тема Марты — после `PIER-01` (spec H.1).
- **Хроника 19:00–10:00** — тестировщик проверяет, что она не решает `GATE-04`.
- **LEGACY 10.9 и 11.2** — удалить из данных вместе с переключением графа и экранов. Реплики, переименованные в 13.1 (`HALL-014D/015D`, `BILJ-007`, `LIV-042-H/052/053`), в данных ни на что не завязаны: sync покажет их как «no longer in the texts» — удалить.
- **Конец зоны** — после обеих веток; `DLG-END2-010/011`, `HINT-NAV-END2-A2` — для «одна ветка пройдена».
- **Программисту, после sync:** `DLG-BILJ-006` уже есть в `lines_zone2.yaml` с говорящим `CLARA` (раньше это был вопрос Клары); sync сохраняет служебные поля — вручную поставить `speaker_id: JULIAN`, `style: speech`, `emotion: smile`. Остальные переименованные строки — Клара, правки не нужны.

### 13.4. v2.1 (06.12): что нужно от ЛД и программиста

**Программисту (служебные поля после sync — sync их не меняет у существующих ID):**
1. `DLG-END2-010` — теперь говорит Вероника: `speaker_id: VERONICA`, `style: speech`, `emotion: guarded` (spec v2.1 Д6).
2. Документы книги Марты: `document_view.gd` подставляет только `clock_params`. Нужны параметры `{mark_sum}` (= `PZ-KIT-02.all.envelope` + `post_fees.letter`), `{envelope}`, `{post_fee}` — в тексте документа **и** в `extra_by_level` (сейчас там `Game.t()` без параметров). Иначе игрок увидит `{mark_sum}` буквально.
3. Страницы книги, цены и квитанция лавки (5.3) записаны числами тестового профиля — в release суммы другие. Собрать из values (`rows`, `prices`, `receipts`, `totals_written`), из текста брать только слова и формат строки. Пока это не сделано, release покажет тестовые числа, и `KIT-02` на release не сойдётся.

**ЛД (триггеры и опоры — в `slice_02.yaml` / `line_support.yaml`):**
4. `DLG-HOOK-004` — Вероника по звуку шкатулки: `on: talk, npc: VERONICA, when: solved.PZ-LIV-02`; опора прежняя.
5. Новые строки без триггеров — пока лежат в данных без дела (сборку не ломают): `DLG-HOOK-012…021`, `DLG-LIFE-001…013`, `DLG-LIFE-020…027`, `DLG-BILJ-009`. Условие показа и опора — в столбце «Контекст» каждой строки (4.7, 4.8, 4.4); опоры прошу внести в `line_support.yaml`.
6. **«Живой дом» в `2026-12-06-zone2-production/level-designer.md` 2.x (на него ссылается spec v2.1-D) — три предмета спорят с делом; прошу внести в список «нельзя»:**
   - холл: шляпная коробка Вероники у лестницы, «собиралась уехать» — её версия о том, что уехал **отец**; коробка даёт ложный след без опровержения. Убрать или без намёка на отъезд;
   - столовая: у места Тарна «салфетка не развёрнута» — Тарн ужинал (`fact.tarn.dinner`, `DLG-KIT-044`, дневник «За ужином сказал…»). Нетронутая салфетка — улика против правды. Нужна использованная; и стол утром 15-го не «накрыт к ужину», а убран или с остатками;
   - холл: «крючок Тарна на вешалке пуст» — ставит вопрос «где его пальто» раньше `GATEM`/`KIT-051` и без ответа в этой точке. Крючок без метки владельца или занят чужой вещью.
