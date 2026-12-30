# Зона 11 «День 3, после обеда: ходы, лента ворот, рассадка, звонок Хальд» — тексты RU/EN

Статус: **v0.1 (23.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-11-spec.md` **v0.1** и решению директора 80 (`docs/00-brief.md`; 79 — `{felix_back_time}`). Если ID здесь и в spec разойдутся, ID берётся из spec, текст — отсюда. Новые ID и правки spec — раздел 13.
Опоры:
- библия **v7.1**: 6.2 (хроника ночи 14-го, новая строка 19:40 и 19:45–19:46 — решение 80 п. 4), 6.4 (улики 7, 8, 10), 13.3 (звонок Хальд), 4 (Хальд — «Вест», голоса);
- `docs/story/dialogue-style.md`;
- `slice-10-texts.md` — формат, слоты `BIL-03`, `CL-FELIX-2330`; `slice-02-texts.md` — Марта об ужине (`DLG-KIT-040…044`), `fact.felix.left`, `snap.placecards`; `slice-04-texts.md` — голос доктора; `slice-06-texts.md` — голос Иды; `slice-03-texts.md` — голос Юлиана, `exit.to_billiard`.

---

## 0. Правила файла

- **Формат** — как `slice-10-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`; RU в «ёлочках», EN в "прямых"; цитата внутри RU — в "прямых", внутри EN — в 'одинарных'. Документы и интерфейс: `Ключ | Где | RU | EN | Заметка`, без кавычек. Символа `|` в текстах нет.
- **Числа.** Только подстановки `[a-z_]`: `{telegram_time}`, `{felix_back_time}`, `{gate_night}`, `{gate_evening}`, `{route_words}`, `{gap}` (слот), `{n}`, `{m}`. Код тайника, зеркала, развилки — картинка (класс A). Сюжетные времена ужина — словами, как Марта в зоне 2 (`DLG-KIT-042` «без четверти восемь»): «без двадцати восемь» (19:40), «без четверти восемь» (19:45). Это сюжет, одинаковый в test и release (spec 6.7: ответ `DIN-02` — сюжет).
- **Голос Клары.** Самолюбование — не чаще одной реплики из пяти на место: ходы — `REACT-PASS03-1`, дом — `REACT-DIN02-1`.
- **Чего никто не говорит в зоне 11:**
  - Клара **не называет Феликса виновным**. Можно только: «Феликс не уезжал», «пройти мог только Феликс», «знает, где Тарн» (библия 13.3). Нельзя: «он похитил», «он запер», «он кормит», «виноват»; местоимение «он» при ходах, тайнике, хлебе — нет (по образцу решения 75 и `DLG-STUDY-060`);
  - **«Тарн жив»** — не звучит ни прямо, ни «он там» (14.1 п. 5). Хлеб в тайнике — вопрос, а не вывод;
  - предчувствия: ни у Иды с фонарём, ни у Хальд («ничего не делайте» — служебный запрет, не страх);
  - «Гримм» — нет (номер звучит как «номер из писем»).
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели на С без адреса (`*.hard`).
- **Ключи** не повторяют ключи зон 1–10 (проверено по `slice-01…10-texts.md` и `game/data/ui/*.yaml`). Переиспользуются без копирования: `exit.to_billiard` (зона 3), `q.wire.closed` (зона 10), `snap.placecards` (зона 2), `fact.felix.left` (зона 2), `card.cl_felix_2330` (зона 10), `item.lantern` (зона 9).
- **Программисту (sync):** раздел `TEXTS11` — от «## 1. Вход» до «## 11. Строки интерфейса». **Новый говорящий:** `ХАЛЬД` → `HALD` (добавить в `SPEAKERS`); остальные есть.

### 0.1. Ответы на вопросы ЛД (spec 14.1)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | **Темы «Ужин четырнадцатого»** | `MARTHA11.supper`, `JUL11.supper`, `CORD11.supper`, `IDA11.supper` — раздел 5. Факты строго по 6.7 и библии 6.2 v7.1: без двадцати восемь Тарн ушёл в кабинет, Вероника — за ним, Юлиан — следом (в кабинете трое); без четверти восемь Феликс в холле надел пальто при Марте; через минуту Марта с подносом — через буфетную на кухню; доктор и Ида — за десертом, спиной к дверям буфетной и бильярдной, доктор рассказывал о Вене. Никто не говорит, что видел Феликса у бильярдной: этот вывод делает игрок. Вероника и Феликс показаний не дают (в городе) |
| 2 | **Слоты и выводы `GATE-04`, шаги `DIN-02`** | `pz.gate04.*` и `pz.din02.*` — раздел 6. Слоты `GATE-04` принимают фишку времени; слот 3 — карточку («…: {gap}»), как в `BIL-03`. Вывод B называет `{gate_night}`, D — `{gate_evening}`; в A имени нет до слова «Феликс не уезжал» — это и есть карточка `CL-FELIX-STAYED`. Шаги `DIN-02`: «Кто где сидел», «Без четверти восемь: за столом или вышел», «Кто мог незаметно дойти до двери бильярдной». Имена на экране — `pz.din02.name.*` |
| 3 | **`DLG-HALD5-*`** | Перенесены из библии 13.3, время — `{telegram_time}`. **Два расхождения с библией, предлагаю так:** (а) в библии звонок начинается с «Вест. Телеграф ответил», но Клара раньше Хальд не звонила (имя «Хальд» в зонах 8–10 запрещено). Добавлены четыре реплики перед 001: Клара просит проверить телеграмму и кондуктора, Хальд скептична («Опять ваш старик?»), «Ждите у аппарата» (`DLG-HALD5-000…000C`). (б) `HALD5-006` «Трое суток он там» — «он там» подсказывает, что Тарн жив и где-то заперт, это против запрета 14.1 п. 5; и с ночи 14-го до вечера 17-го не трое суток. Заменено: «Третьи сутки, как его нет. Рассвета я ждать не буду». Библию 13.3 поправлю в v7.2, если директор согласен |
| 4 | **Ида с фонарём** | `DLG-IDA11-001/002`: она забрала фонарь за обедом и долила керосину, «Марта сказала, вы опять вниз» — причина в мире (ключ погреба у Клары с утра). Ни вопросов, ни намёка на ходы, ни «будьте осторожны» |
| 5 | **Запреты** | Соблюдены (0, раздел 14). Правки spec, которые из них следуют: название `PZ-PASS-04` «Тайник Феликса» и цель `G-48` «Куда ходит Феликс» называют виновного раньше `DIN-02`; `DLG-PASS-040`, `LOGIC-PASS-04`, `DLG-Z11-END` в spec — с «он» — переписаны (13 п. 1–3) |
| 6 | **Хроника ужина 14-го в библии** (поручение директора) | Внесена в библию 6.2 (v7.1): новая строка 19:40, в 19:45 — Марта уходит в 19:46, Феликс проходит в бильярдную **после** неё, за спинами доктора и Иды. **Противоречий с репликами зон 1–10 нет.** Сверено: `DLG-KIT-041` «Вероника вспылила и ушла из-за стола. А господин Юлиан опять денег просил» — сходится (ушла вслед за отцом; просил за столом, продолжил в кабинете); `DLG-KIT-042` «без четверти восемь при мне пальто надел» — сходится (Марта в холле в 19:45); `DLG-JULT-021` «играл… лёг рано» — его ложь зоны 3, опровергнута раньше; `DLG-BILJ-009` — дверь бильярдной из столовой, как в 6.7. **Одна шероховатость, не противоречие:** зона 4, `DLG-SUPPER-002` — Марта: Ида «всегда так» ужинает у себя, когда пишет. В юбилейный ужин 14-го Ида была за столом (библия 6.2). Чтобы игрок не споткнулся, Ида в `IDA11-020` говорит «на юбилей господин Тарн просил всех к столу» |

### 0.2. Словарь зоны 11

| RU | EN | Заметка |
|---|---|---|
| ход, главный ход, узел | passage, the main passage, junction | |
| тайник, ниша, навесной замок | cache, niche, padlock | |
| лаз, глазок | crawlway, spyhole | |
| перископ, ниша, зеркало, окошко, решётка | periscope, niche, mirror, window, grille | |
| метка, развилка, тупик | mark, fork, dead end | |
| задвижка | the valve | `П36` |
| нижняя площадка башни | the tower's lower landing | |
| самописец ворот, лента, отметка | gate recorder, tape, mark | как зона 1 |
| рассадка, карточки рассадки | seating, place cards | как зона 2 |
| северный / южный ряд | the north / south side of the table | |

---

## 1. Вход (`EV-ZONE11-ENTER`, кухня)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDA11-001 | после экрана «После обеда», без кадра: голос и окно «получен предмет» · ИДА (neutral) | «Госпожа Вест, ваш фонарь. Я взяла его за обедом и долила керосину — доверху.» | "Miss West, your lantern. I took it at lunch and filled it with paraffin — right to the top." | → `IT-LANTERN` (полный) |
| DLG-IDA11-002 | ИДА (guarded) | «Марта сказала, вы опять вниз. Там ведь темно.» | "Martha said you're going down again. It's dark down there." | без вопросов о ходах |
| DLG-Z11-001 | следом · КЛАРА (мысли, calm) | «Теперь — вниз. Посмотрим, куда ведёт ход.» | "Down now. Let's see where the passage leads." | → `G-47` |

---

## 2. Ходы — КЛАРА (мысли)

### 2.1. Первые шаги

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-001 | первый вход в VP-PASS-1 · calm | «Темно, хоть глаз выколи. Фонарь берёт шага на три.» | "Pitch dark. The lantern reaches about three paces." | |
| DLG-PASS-002 | следом · thoughtful | «Сухо. И пахнет смазкой — той, чёрной.» | "Dry. And a smell of grease — the black kind." | |
| DLG-PASS-003 | следом · thoughtful | «Воск у лесенки. Крошки. Здесь ходят — и часто.» | "Wax by the ladder. Crumbs. Someone comes this way — and often." | |
| DLG-PASS-004 | первый вход в VP-PASS-2 · surprised | «Под кабинетом — ещё одна комната. Одна стена вся в окошках.» | "Under the study — another room. One wall is full of little windows." | |
| DLG-PASS-005 | главный ход, первый раз · calm | «Главный ход — под двором. Ровный, как по линейке.» | "The main passage runs under the courtyard. Straight as a ruler." | → `G-48` |

### 2.2. Дверь в бильярдную (П34)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-050 | ступени к П34 · thoughtful | «Ступени вверх. На щеколде — чёрный мазок.» | "Steps going up. A black smear on the latch." | |
| DLG-PASS-051 | П34 открыта · surprised | «Обшивка отошла — бильярдная. Вот и короткий путь в дом.» | "The panelling swings away — the billiard room. So that's the short way into the house." | `GT-P34` |
| DLG-JUL11-001 | Юлиан видит Клару в стене · ЮЛИАН (surprised) | «Вы… откуда?» | "You… where did you come from?" | один раз |
| DLG-JUL11-002 | КЛАРА (calm) | «Из стены. Вы тут ни при чём — пока.» | "Out of the wall. Nothing to do with you — for now." | |
| DLG-JUL11-003 | ЮЛИАН (smile) | «Из стены. В моей бильярдной. Что ж, ваш ход, госпожа Вест.» | "Out of the wall. In my billiard room. Well, your move, Miss West." | |

### 2.3. Тайник (`PASS-04`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-041 | ниша, первое касание · thoughtful | «Ниша на навесном замке. На табличке — две цифры, черта, две цифры.» | "A niche with a padlock. On the plate — two digits, a slash, two digits." | формат — картинка |
| DLG-PASS-042 | после `PASS-04` · surprised | «Лист деда Иды — в чёрной смазке. Хлеб. Бутыль воды.» | "Ida's grandfather's sheet — smeared with black grease. Bread. A bottle of water." | → `CL-FRAG-FOUND`, `CL-BREAD-CACHE` |
| DLG-PASS-040 | следом · thoughtful | «Хлеб и вода — запас на несколько дней. Для кого? Для того, кто не может выйти?» | "Bread and water — enough for several days. For whom? For someone who can't get out?" | вопрос, не вывод; без «он» (13 п. 2) |

### 2.4. Провод звонка (`PASS-01`, бонус)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-020 | скрутка найдена · thoughtful | «Провод звонка — и свежая скрутка вниз. Конец отогнут рывком.» | "The bell wire — and a fresh twist leading down. The end's bent back, as if yanked." | |
| DLG-PASS-021 | глазок найден · surprised | «Глазок. Гостиная как на ладони — и кресло доктора.» | "A spyhole. The drawing room laid out like a picture — and the doctor's chair." | |
| DLG-PASS-022 | обе точки · thoughtful | «Звонок из гостиной в ту ночь дёрнули отсюда. Марту позвали в пустую комнату.» | "The drawing-room bell that night was pulled from down here. Martha was called to an empty room." | → `CL-WIRE-TUG`; закрывает `Q-WIRE` (`q.wire.closed`), если открыт |

### 2.5. Перископ (`PASS-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-031 | ниши, первое касание · thoughtful | «В нишах — зеркала, у каждого блестит одна сторона. В конце ряда — решётка, за ней темно.» | "Mirrors in the niches, each shiny on one side only. At the end of the row — a grille, and darkness behind it." | одностороннее — факт |
| DLG-PASS-030 | после `PASS-03` · surprised | «Свет прошёл за решётку. Там развилка: задвижка — и метка ветки к башне.» | "The light gets past the grille. There's a fork: a valve — and a mark for the branch to the tower." | → `CL-HIDDEN-FORK` |

### 2.6. Метки на развилках (`PASS-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-010 | первая развилка · thoughtful | «На стене у развилки — метка. Стрелка, а рядом значок севера.» | "A mark on the wall by the fork. An arrow, with a north sign beside it." | значок без буквы, RU = EN (решение 82) |
| DLG-PASS-011 | следом · thoughtful | «Стрелки высечены по сторонам света. Не "направо", а "на восток".» | "The arrows are cut by the compass. Not 'right', but 'east'." | факт, не способ (spec 9) |
| DLG-PASS-012 | Л и Н, первая метка-символ · thoughtful | «Кружок. Две дуги. Где я уже видела такие значки?» | "A ring. Two arcs. Where have I seen signs like these before?" | на С не звучит |
| DLG-PASS-013 | после `PASS-02` · calm | «Маршрут записан. Развилка за развилкой.» | "The route is written down. Fork by fork." | → `CL-FORK-ROUTE` |

### 2.7. Путь к башне (`PASS-05`) и конец

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-PASS-060 | план, первое открытие · thoughtful | «План ходов. Развилки, тупики — и задвижка в самом низу.» | "A plan of the passages. Forks, dead ends — and a valve right at the bottom." | → `SNAP-PASS-PLAN` |
| DLG-P36-001 | у задвижки до звонка · КЛАРА (мысли, thoughtful) | «Дальше — к башне. Сначала пусть кто-то узнает, где я.» | "Further on — the tower. First, someone should know where I am." | библия 13.3; путь сохраняется |
| DLG-PASS-061 | задвижка пройдена · surprised | «Задвижка поднята паром. За ней — ещё одна развилка.» | "The valve has been lifted by steam. Beyond it — another fork." | |
| DLG-Z11-END | `cu_tower_landing` · КЛАРА (мысли, thoughtful) | «Нижняя площадка башни. Сюда ходили каждую ночь. А там, вдали, — дверь.» | "The tower's lower landing. Someone came here every night. And there, further on — a door." | без «он» (13 п. 3) → `UI-END11-01` |

---

## 3. Сторожка (`GATE-04`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-GATE11-001 | самописец, нет `CL-FELIX-2330` · thoughtful | «Сначала узнать, кто видел, как Феликс вернулся.» | "First I need to know who saw Felix come back." | ведёт к Юлиану без имени |
| DLG-GATE11-002 | самописец, есть `CL-FELIX-2330` · thoughtful | «Лента ворот — ещё раз. Теперь я знаю, что на ней искать.» | "The gate tape — once more. Now I know what to look for on it." | → экран |
| DLG-GATE11-010 | после `GATE-04` · surprised | «Ни ворота, ни калитка его не выпускали. Феликс не уезжал.» | "Neither the gate nor the water gate let him out. Felix never left." | → `CL-FELIX-STAYED` |

---

## 4. Столовая (`DIN-02`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-DIN11-001 | карточки, нет `CL-FELIX-STAYED` · thoughtful | «Феликс же уехал. Или нет?» | "Felix left, didn't he? Or not?" | spec 3.2 |
| DLG-DIN11-002 | карточки, есть `CL-FELIX-STAYED` · thoughtful | «Карточки с ужина четырнадцатого. Без четверти восемь — кто где был?» | "The place cards from the dinner on the fourteenth. At a quarter to eight — who was where?" | → экран; открывает темы `*.supper` |
| DLG-DIN11-010 | после `DIN-02` · surprised | «Без четверти восемь к двери бильярдной незаметно мог пройти только один человек — Феликс.» | "At a quarter to eight, only one person could have reached the billiard-room door unseen — Felix." | → `CL-DIN-1945` |

---

## 5. Люди: «Ужин четырнадцатого» (необязательные темы, источник `DIN-02`)

Открываются после `DLG-DIN11-002`. Клара задаёт вопрос один раз на человека.

### 5.1. Марта (`MARTHA11.supper`, кухня)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MARTHA11-001 | вступление зоны · МАРТА (neutral) | «Посуду домою — и к белью. А вы, гляжу, всё по подвалам, госпожа Вест.» | "I'll finish the dishes, then it's the washing. And you, I see, are still poking about the cellars, Miss West." | Марта у раковины |
| DLG-MARTHA11-010 | MARTHA11.supper · КЛАРА (calm) | «Марта, вечер четырнадцатого. Кто когда встал из-за стола?» | "Martha, the evening of the fourteenth. Who left the table, and when?" | |
| DLG-MARTHA11-011 | МАРТА (upset) | «Без двадцати восемь хозяин встал и ушёл к себе в кабинет. Вероника вспылила — и за ним.» | "At twenty to eight the master got up and went off to his study. Miss Veronica flared up — and went after him." | эхо `DLG-KIT-041` |
| DLG-MARTHA11-012 | МАРТА (guarded) | «Господин Юлиан — следом, опять за своим. Шумели они там втроём… не моё это дело.» | "Mr Julian went after them, after the same old thing. The three of them were raising their voices in there… not my business." | → `fact.martha.supper_study` |
| DLG-MARTHA11-013 | МАРТА (neutral) | «А без четверти восемь господин Ром в холле пальто надел, при мне.» | "And at a quarter to eight Mr Rom put his coat on in the hall, right in front of me." | = `DLG-KIT-042` |
| DLG-MARTHA11-014 | МАРТА (neutral) | «Я через минуту поднос подхватила — и через буфетную на кухню. А доктор с барышней Идой так и сидели за десертом.» | "A minute later I picked up the tray and went through the pantry to the kitchen. The doctor and Miss Ida stayed sitting over their pudding." | → `fact.martha.supper_tray`; EN "pantry" = буфетная (butler's pantry) |

### 5.2. Юлиан (`JUL11.supper`, бильярдная)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-JUL11-010 | вступление зоны (без П34) · ЮЛИАН (guarded) | «Госпожа Вест. Опять ко мне с картами на руках?» | "Miss West. Back again with a hand to play?" | |
| DLG-JUL11-020 | JUL11.supper · КЛАРА (calm) | «Юлиан, ужин четырнадцатого. Куда вы ушли из-за стола?» | "Julian, the dinner on the fourteenth. Where did you go when you left the table?" | |
| DLG-JUL11-021 | ЮЛИАН (smile) | «За дядей. Просить, в который раз. Вероника была уже там — разговор шёл громкий.» | "After my uncle. To ask, for the hundredth time. Veronica was already there — it was a loud conversation." | |
| DLG-JUL11-022 | ЮЛИАН (upset) | «Втроём и сидели в кабинете. Я ушёл ни с чем — ставка не сыграла.» | "The three of us, in the study. I left with nothing — the bet didn't come off." | → `fact.julian.supper` |
| DLG-JUL11-023 | ЮЛИАН (guarded) | «Что было в бильярдной? Понятия не имею. Меня там не было.» | "What was going on in the billiard room? No idea. I wasn't there." | |

### 5.3. Доктор (`CORD11.supper`, гостиная)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORD11-001 | вступление зоны · ДОКТОР (neutral) | «А, госпожа Вест. Вы что-то бледны, знаете ли. Подвалы — не лучшее место после обеда.» | "Ah, Miss West. You look rather pale, you know. Cellars are no place to be after lunch." | забота, не предчувствие |
| DLG-CORD11-010 | CORD11.supper · КЛАРА (calm) | «Доктор, ужин четырнадцатого. Вы оставались за столом?» | "Doctor, the dinner on the fourteenth. Did you stay at the table?" | |
| DLG-CORD11-011 | ДОКТОР (smile) | «Мы с барышней Идой остались за десертом. Я, знаете ли, рассказывал ей о Вене.» | "Miss Ida and I stayed for the pudding. I was telling her about Vienna, you know." | |
| DLG-CORD11-012 | ДОКТОР (thoughtful) | «Сидели спиной к буфетной и к бильярдной. Кто там ходил, помилуйте, — не видел.» | "We sat with our backs to the pantry and the billiard room. Who came and went there — I really couldn't say." | → `fact.cord.supper` |

### 5.4. Ида (`IDA11.supper`, библиотека)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDA11-010 | вступление зоны · ИДА (neutral) | «Госпожа Вест. Фонарь не коптит?» | "Miss West. Is the lantern smoking?" | буднично |
| DLG-IDA11-020 | IDA11.supper · КЛАРА (calm) | «Ида, ужин четырнадцатого. Вы ведь были за столом?» | "Ida, the dinner on the fourteenth. You were at the table, weren't you?" | |
| DLG-IDA11-021 | ИДА (guarded) | «Была. На юбилей господин Тарн просил всех к столу. Даже меня.» | "I was. For his birthday Mr Tarn asked everyone to the table. Even me." | снимает шероховатость с `DLG-SUPPER-002` (0.1 п. 6) |
| DLG-IDA11-022 | ИДА (neutral) | «Доктор рассказывал о Вене. Я смотрела на него — и на свечи.» | "The doctor was talking about Vienna. I was looking at him — and at the candles." | |
| DLG-IDA11-023 | ИДА (guarded) | «Кто выходил у меня за спиной, не видела. Только Марту слышала — с подносом.» | "I didn't see who went out behind me. I only heard Martha — with the tray." | → `fact.ida.supper` |

### 5.5. Юлиан — `BIL-03`, если не было в зоне 10

Реплики и слоты — `slice-10-texts.md` 4.1 и 6 (`DLG-JUL10-010…025`, `pz.bil03.*`). Новых строк нет; карточки и `fact.felix.back` — те же. Если П34 уже открыта, вступление — `DLG-JUL11-003`, иначе `DLG-JUL10-001`.

---

## 6. Звонок Хальд (`EV-HALD-CALL`, холл)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL11-001 | трубка до условия · КЛАРА (мысли, calm) | «Звонить пока не с чем.» | "Nothing to call about yet." | |
| DLG-HALD5-000 | звонок, Клара в трубку · КЛАРА (calm) | «Инспектор Хальд? Это Вест, из усадьбы Тарна. Проверьте телеграмму нотариусу от четырнадцатого — как её приняли.» | "Inspector Hald? This is West, at the Tarn house. Check the telegram to the notary on the fourteenth — how it was taken." | новая (0.1 п. 3) |
| DLG-HALD5-000B | ХАЛЬД (guarded) | «Опять ваш старик? Ладно. Что ещё?» | "Your old man again? All right. What else?" | скепсис, библия 4 |
| DLG-HALD5-000C | КЛАРА (calm) | «Кондуктор последнего автобуса из города. Вёз ли он в ту ночь секретаря Тарна.» | "The conductor on the last bus from town. Whether he had Tarn's secretary aboard that night." | |
| DLG-HALD5-000D | ХАЛЬД (neutral) | «Ждите у аппарата.» | "Hold the line." | пауза-затемнение |
| DLG-HALD5-001 | ХАЛЬД (neutral) | «Вест. Телеграф ответил.» | "West. The telegraph office has answered." | библия 13.3 |
| DLG-HALD5-002 | ХАЛЬД (neutral) | «"ТФ" — принято по телефону. В {telegram_time}, через коммутатор, с номера фабрики в усадьбе.» | "'PH' — taken by telephone. At {telegram_time}, through the exchange, from the works number at the house." | «ТФ»/"PH" — как `doc.lib.handbook` зоны 8 |
| DLG-HALD5-003 | ХАЛЬД (thoughtful) | «И кондуктор последнего автобуса вашего секретаря не помнит.» | "And the conductor on the last bus doesn't remember your secretary." | |
| DLG-HALD5-004 | КЛАРА (calm) | «Он не уезжал. И, кажется, знает, где Тарн.» | "He never left. And I think he knows where Tarn is." | библия; подозрение, не обвинение |
| DLG-HALD5-005 | ХАЛЬД (guarded) | «Выезжаю на рассвете. До тех пор ничего не делайте, Вест.» | "I'll set out at dawn. Until then, do nothing, West." | |
| DLG-HALD5-006 | КЛАРА (мысли, thoughtful) | «Третьи сутки, как его нет. Рассвета я ждать не буду.» | "Nearly three days he's been gone. I'm not waiting for dawn." | вместо «Трое суток он там» (0.1 п. 3) |
| DLG-HALD5-007 | КЛАРА (мысли, calm) | «Зато теперь кто-то знает, где меня искать.» | "But now someone knows where to look for me." | → `G-49` |

---

## 6А. Экраны загадок: слоты, выводы, подписи

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.pass03.plate | табличка Тарна в нише фонаря (подпись) | Свет — по окошкам. | Light goes by the windows. | |
| pz.pass02.route.left | слово маршрута | налево | left | для `{route_words}` |
| pz.pass02.route.straight | то же | прямо | straight on | |
| pz.pass02.route.right | то же | направо | right | |
| pz.pass02.route.join | разделитель | , | , | `{route_words}` = слова через разделитель |
| pz.gate04.title | экран | Лента ворот, ещё раз | The gate tape, once more | |
| pz.gate04.s1 | слот 1 | Если Феликс уехал вечерним автобусом, ворота открылись бы около {gap}. | If Felix left on the evening bus, the gate would have opened at about {gap}. | фишка времени |
| pz.gate04.s2 | слот 2 | А вернувшись последним — не раньше {gap}. | And coming back on the last one — no earlier than {gap}. | фишка времени |
| pz.gate04.s3 | слот 3 | Калиткой к воде в ту ночь не ходили: {gap}. | Nobody used the water gate that night: {gap}. | карточка |
| pz.gate04.concl.title | вывод | Значит: | So: | |
| pz.gate04.slot.s1 | кнопка ячейки 1 (QA r2 Н-4) | Вечерний автобус | The evening bus | перед «: {выбранное}»; не «Уехал вечерним» — ячейка о допущении, а не о факте |
| pz.gate04.slot.s2 | кнопка ячейки 2 | Последний автобус | The last bus | не «Вернулся последним» — то же |
| pz.gate04.slot.s3 | кнопка ячейки 3 | Калитка к воде | The water gate | RU = EN, как в слоте 3 |
| pz.gate04.slot.concl | кнопка вывода | Вывод | Conclusion | |
| pz.gate04.concl.A | вывод A, верный | Ворота его не выпускали и не впускали. Феликс не уезжал. | The gate neither let him out nor let him in. Felix never left. | |
| pz.gate04.concl.B | вывод B | Отметка в {gate_night} — это его возвращение. | The mark at {gate_night} is his return. | раньше последнего автобуса |
| pz.gate04.concl.C | вывод C | Уехал и вернулся через калитку к воде. | He left and came back by the water gate. | слот 3 |
| pz.gate04.concl.D | вывод D | Уехал раньше, с машиной в {gate_evening}. | He left earlier, with the car at {gate_evening}. | ужин в семь |
| pz.gate04.check | кнопка | Сверить | Check | |
| pz.din02.title | экран | Ужин четырнадцатого | The dinner on the fourteenth | без «19:45» в заголовке |
| pz.din02.step1 | шаг 1 | Кто где сидел | Who sat where | |
| pz.din02.step2 | шаг 2 | Без четверти восемь: за столом или вышел | At a quarter to eight: at the table, or gone | |
| pz.din02.step3 | шаг 3 | Кто мог незаметно дойти до двери бильярдной? | Who could have reached the billiard-room door unseen? | |
| pz.din02.at_table | отметка | за столом | at the table | |
| pz.din02.left | отметка | вышел | gone | EN без рода |
| pz.din02.door.hall | подпись на плане | в холл | to the hall | |
| pz.din02.door.pantry | подпись на плане | в буфетную | to the pantry | |
| pz.din02.door.billiard | подпись на плане | в бильярдную | to the billiard room | |
| pz.din02.name.tarn | имя на карточке | Тарн | Tarn | |
| pz.din02.name.veronica | то же | Вероника | Veronica | |
| pz.din02.name.julian | то же | Юлиан | Julian | |
| pz.din02.name.cord | то же | Доктор Корд | Dr Cord | |
| pz.din02.name.ida | то же | Ида | Ida | фамилия — только после зоны 6; здесь не нужна |
| pz.din02.name.felix | то же | Феликс | Felix | |
| pz.din02.check | кнопка | Сверить | Check | |

---

## 7. Блокнот

### 7.1. Карточки, факты, вопросы, снимки

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_frag_found | `CL-FRAG-FOUND` | Украденный лист деда Иды — в тайнике в ходе, в чёрной смазке | Ida's stolen grandfather's sheet — in a cache in the passage, smeared with black grease | |
| card.cl_bread_cache | `CL-BREAD-CACHE` | В тайнике хлеб и вода — запас на несколько дней | Bread and water in the cache — enough for several days | без вывода |
| card.cl_wire_tug | `CL-WIRE-TUG` | Звонок «Гостиная» в ту ночь дёрнули из хода | The 'Drawing room' bell that night was pulled from the passage | бонус; без чисел |
| card.cl_hidden_fork | `CL-HIDDEN-FORK` | За решёткой — развилка у задвижки; к башне — ветка с меткой | Beyond the grille — a fork by the valve; a marked branch leads to the tower | метку рисует код |
| card.cl_fork_route | `CL-FORK-ROUTE` | Маршрут по меткам: {route_words} | The route by the marks: {route_words} | |
| card.cl_felix_stayed | `CL-FELIX-STAYED` | Феликс не уезжал: ни ворота, ни калитка его не выпускали | Felix never left: neither the gate nor the water gate let him out | LL-5 |
| card.cl_din_1945 | `CL-DIN-1945` | Без четверти восемь к двери хода в бильярдной незаметно мог пройти только Феликс | At a quarter to eight, only Felix could have reached the passage door in the billiard room unseen | LL-6 |
| fact.martha.supper_study | «Люди → Марта», `MARTHA11-012` | Без двадцати восемь хозяин ушёл в кабинет, Вероника и Юлиан — за ним | At twenty to eight the master went to his study, Veronica and Julian after him | |
| fact.martha.supper_tray | «Люди → Марта», `MARTHA11-014` | Через минуту после Феликса в холле ушла с подносом на кухню; доктор и Ида остались за столом | A minute after seeing Felix in the hall she took the tray to the kitchen; the doctor and Ida stayed at the table | |
| fact.julian.supper | «Люди → Юлиан», `JUL11-022` | За ужином ушёл в кабинет за дядей; там были трое — дядя, Вероника и он | Left dinner for his uncle's study; three were there — his uncle, Veronica and himself | |
| fact.cord.supper | «Люди → доктор», `CORD11-012` | Остался за десертом с Идой, спиной к буфетной и бильярдной | Stayed for pudding with Ida, his back to the pantry and the billiard room | |
| fact.ida.supper | «Люди → Ида», `IDA11-023` | Сидела с доктором, спиной к дверям; слышала только Марту с подносом | Sat with the doctor, her back to the doors; heard only Martha with the tray | |
| fact.hald.call | «Люди → Хальд», после звонка | «ТФ» в {telegram_time}; кондуктор секретаря не помнит; выезжает на рассвете | 'PH' at {telegram_time}; the conductor doesn't remember the secretary; setting out at dawn | |
| q.passage.closed | `Q-PASSAGE` закрыт, после `PASS-05` | Ход ведёт к нижней площадке башни | The passage leads to the tower's lower landing | |
| q.grease.closed | `Q-GREASE` закрыт, после `PASS-04` | Та же чёрная смазка — на листе из тайника и на щеколдах ходов | The same black grease — on the sheet in the cache and on the passage latches | |
| snap.pass_plan | `SNAP-PASS-PLAN` | План ходов | The passage plan | |
| snap.pass_periscope | `SNAP-PASS-PERISCOPE` | Ниши с зеркалами | The mirror niches | |
| nb.margin.cache | после `PASS-04` | Тот же номер — на замке. Хлеб и вода. Для кого? | The same number — on the padlock. Bread and water. For whom? | карандаш; без «он» |
| nb.margin.supper | после `DIN-02` | Кто видел дверь — ушли. Кто остался — сидел спиной. | Those who could see the door had left. Those who stayed sat with their backs to it. | |
| nb.casepage.zone11 | страница дела, после `EV-ZONE11-END` | 17 октября, после обеда. Ходы ведут из погреба, кабинета и бильярдной к башне. В тайнике — лист деда Иды, хлеб и вода. Лента ворот: Феликс не уезжал. Без четверти восемь к двери хода мог пройти только он. Я позвонила Хальд — она выезжает на рассвете. Я у нижней площадки башни. | 17 October, after lunch. The passages run from the cellar, the study and the billiard room to the tower. In the cache — Ida's grandfather's sheet, bread and water. The gate tape: Felix never left. At a quarter to eight only he could have reached the passage door. I called Hald — she sets out at dawn. I'm at the tower's lower landing. | «только он» — повтор `CL-DIN-1945`, не обвинение |

### 7.2. Поля карточек

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_felix_stayed.where | Сторожка: лента ворот и расписание автобуса | The lodge: the gate tape and the bus timetable |
| nb.clue.cl_felix_stayed.seen | Около вечернего автобуса и после последнего отметок нет. Калиткой не ходили. | No marks near the evening bus or after the last one. The water gate wasn't used. |
| nb.clue.cl_felix_stayed.thought | «Еду в город» — а ворота молчат. Где он был весь вечер? | 'Off to town' — and the gate says nothing. Where was he all evening? |
| nb.clue.cl_din_1945.where | Столовая: рассадка и рассказы об ужине | The dining room: the seating and accounts of the dinner |
| nb.clue.cl_din_1945.seen | Северный ряд ушёл в кабинет. Южный сидел спиной к дверям. Феликс — в холле, один. | The north side went to the study. The south side sat with their backs to the doors. Felix — in the hall, alone. |
| nb.clue.cl_din_1945.thought | Дверь хода — в бильярдной. Дорога туда была свободна только одному. | The passage door is in the billiard room. Only one person had a clear way there. |
| nb.clue.cl_frag_found.where | Ход под кладовой, ниша на замке | The passage under the pantry, the padlocked niche |
| nb.clue.cl_frag_found.seen | Лист деда Иды в чёрной смазке; рядом хлеб и вода. | Ida's grandfather's sheet, smeared with black grease; bread and water beside it. |
| nb.clue.cl_frag_found.thought | Замок открылся номером из писем. Чей это тайник — ясно по номеру. | The lock opened to the number from the letters. Whose cache it is — the number says. |

---

## 8. Конец зоны

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z11-OPEN-A | вход в лабиринт, нет `CL-HIDDEN-FORK`, Л и Н · КЛАРА (мысли, thoughtful) | «Сначала — окошки в стене. Что за той решёткой?» | "First — the little windows in the wall. What's behind that grille?" | |
| DLG-Z11-OPEN-B | нет маршрута, Л и Н · КЛАРА (мысли, thoughtful) | «Без маршрута в лабиринт не пойду. Метки на развилках — или чужие стрелки на планах.» | "I'm not going into the maze without a route. The marks at the forks — or someone's arrows on a plan." | обе ветки Ф-V-2 |
| DLG-Z11-OPEN-H | любое незакрытое, С · КЛАРА (мысли, calm) | «Не сейчас.» | "Not now." | |

`UI-END11-*` — раздел 11.

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g47 | `G-47` | Ходы | The passages |
| goal.g47.where | Л, Н | Вход в ходы — в погребе или в кабинете | The way in — in the cellar or in the study |
| goal.g47.hard | С | Куда ведёт ход? | Where does the passage lead? |
| goal.g48 | `G-48` | Кто здесь ходит | Who comes this way |
| goal.g48.where | Л, Н | Ходы, сторожка, столовая | The passages, the lodge, the dining room |
| goal.g48.hard | С | Кто ходит здесь по ночам? | Who walks here at night? |
| goal.g49 | `G-49` | К башне | To the tower |
| goal.g49.where | Л, Н | Вход в лабиринт — в восточном узле ходов | The way into the maze — at the east junction of the passages |
| goal.g49.hard | С | Куда ведут развилки? | Where do the forks lead? |

`G-48` в spec — «Куда ходит Феликс»: имя в цели называет виновного раньше `GATE-04` и `DIN-02`. Заменено (13 п. 1).

---

## 10. Логика, ошибки, реакции, подсказки

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли), после решения

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-PASS-04 | `PASS-04` | «Тот же номер, что в письмах и на счёте. Даже на замке.» | "The same number as in the letters and on the invoice. Even on the lock." | без «он» |
| LOGIC-PASS-01 | `PASS-01` | «Марту позвали в гостиную, а дёрнули снизу. Пока её не было — чайник.» | "Martha was called to the drawing room, but the bell was pulled from below. While she was gone — the teapot." | |
| LOGIC-PASS-03 | `PASS-03` | «Серебро смотрит туда, где сходятся вход и выход.» | "The silver faces where the way in and the way out meet." | |
| LOGIC-PASS-02 | `PASS-02` | «Стрелка знает, где север. Право и лево знаю только я.» | "The arrow knows where north is. Only I know left from right." | |
| LOGIC-GATE-04 | `GATE-04` | «Прибор отмечает каждое открытие. Уехал бы — было бы ещё две отметки.» | "The recorder marks every opening. Had he gone, there'd be two more marks." | |
| LOGIC-DIN-02 | `DIN-02` | «Кто видел дверь — ушли. Кто остался — сидел спиной. А "уехавший" был в холле.» | "Those who could see the door had left. Those who stayed had their backs to it. And the one who 'left' was in the hall." | |
| LOGIC-PASS-05 | `PASS-05` | «Маршрут до задвижки, а за ней — ветка из-за решётки.» | "The route as far as the valve, and after it — the branch from behind the grille." | |

### 10.2. Ошибки (`FB-*`)

Л — реплики ниже. Н и С — проверка целиком, пауза 3 → 6 → 10 с; текст не говорит, где ошибка (решения 76, 80 п. 3).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-PASS04-E | Л, цифра не та | «Это колёсико не щёлкнуло.» | "That wheel didn't click." | |
| FB-PASS04-N | Н, С, «Открыть» | «Замок не поддаётся.» | "The padlock won't give." | + пауза |
| FB-PASS03-E | Л, живой луч ушёл в стену | «Свет ушёл в стену.» | "The light runs into the wall." | место видно — это Л |
| FB-PASS03-N | Н, С, «Зажечь фонарь» | «За решёткой темно.» | "It's still dark behind the grille." | без места ошибки (решение 80 п. 3) + пауза |
| FB-PASS02-E | Л, не тот поворот | «Этот поворот уводит в сторону.» | "That turn leads off the way." | |
| FB-PASS02-N | Н, С, «Записать маршрут» | «Маршрут не сходится с метками.» | "The route doesn't match the marks." | + пауза |
| FB-GATE04-E | Л, фишка не к слоту | «Это сюда не подходит.» | "That doesn't fit here." | |
| FB-GATE04-N | Н, С, «Сверить» | «Лента и расписание спорят со мной.» | "The tape and the timetable won't agree with me." | + пауза |
| FB-DIN02-E | Л, шаг не сходится | «Не сходится с тем, что рассказали.» | "That doesn't match what they told me." | |
| FB-DIN02-N | Н, С, «Сверить» | «Ужин так не сходится.» | "The dinner doesn't add up that way." | + пауза |
| FB-PASS05-E | Л, тупик | «Тупик. На этой развилке — другой поворот.» | "A dead end. This fork needs a different turn." | |
| FB-PASS05-N | Н, С, «Идти» | «Тупик. Назад, ко входу.» | "A dead end. Back to the entrance." | путь стирается + пауза |

### 10.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`. `PASS-01` — исследование без ошибок, `-3` у него о долгих поисках.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-PASS04-1 | clean · calm | «Номер я помнила наизусть. Замок — тоже.» | "I knew the number by heart. So, it seems, did the lock." |
| REACT-PASS04-2 | story · thoughtful | «Лист Иды пролежал здесь всего одну ночь. А хлеб носят третью.» | "Ida's sheet has been here only one night. The bread has been coming for three." |
| REACT-PASS04-3 | after_errors · calm | «Две цифры, черта, две цифры. Ответ был в блокноте с самого начала.» | "Two digits, a slash, two digits. The answer was in my notebook all along." |
| REACT-PASS01-1 | clean · calm | «Скрутка и глазок — и звонок из пустой комнаты объяснился.» | "The twist and the spyhole — and the bell from the empty room makes sense." |
| REACT-PASS01-2 | story · thoughtful | «Отсюда видно кресло доктора. Кто ещё сидел у этого глазка?» | "You can see the doctor's chair from here. Who else has sat at this spyhole?" |
| REACT-PASS01-3 | after_errors · calm | «Я долго светила не туда. Провод сам вёл к лазу.» | "I shone the lantern in the wrong place for ages. The wire led to the crawlway all by itself." |
| REACT-PASS03-1 | clean · smile | «Свет с первого раза — за решётку. Тарн бы одобрил. Наверное.» | "The light past the grille first time. Tarn would have approved. Probably." |
| REACT-PASS03-2 | story · thoughtful | «Тарн спрятал развилку так, что её видно только светом. От кого?» | "Tarn hid the fork so that only light could find it. From whom?" |
| REACT-PASS03-3 | after_errors · calm | «Я крутила зеркала тыльной стороной. Серебро, Клара, — серебро.» | "I kept turning the mirrors back to front. The silver, Clara — the silver." |
| REACT-PASS02-1 | clean · calm | «Развилка за развилкой — и ни разу не спутала лево с востоком.» | "Fork after fork — and not once did I mix up left and east." |
| REACT-PASS02-2 | story · thoughtful | «Метки строителя ведут к башне. Кто ещё знал, как их читать?» | "The builder's marks lead to the tower. Who else knew how to read them?" |
| REACT-PASS02-3 | after_errors · calm | «Повтор — это повторить поворот, а не стрелку. Запомню.» | "Repeat means repeat the turn, not the arrow. I'll remember that." |
| REACT-GATE04-1 | clean · calm | «Лента не врёт. Она просто молчит — там, где должна была говорить.» | "The tape doesn't lie. It just stays silent — where it ought to speak." |
| REACT-GATE04-2 | story · thoughtful | «Про автобус мне рассказали у фонтана. В первый же час.» | "I was told about the bus by the fountain. In the very first hour." |
| REACT-GATE04-3 | after_errors · calm | «Я верила отметке, а надо было верить расписанию.» | "I trusted the mark when I should have trusted the timetable." |
| REACT-DIN02-1 | clean · smile | «Шесть стульев, три двери, одна дорога. Чисто. Отец сказал бы — даже слишком.» | "Six chairs, three doors, one way through. Neat. Father would have said — too neat." |
| REACT-DIN02-2 | story · thoughtful | «Прошли у них за спиной, пока доктор рассказывал о Вене.» | "Someone walked right behind them while the doctor was talking about Vienna." |
| REACT-DIN02-3 | after_errors · calm | «Близко к двери — не значит видеть дверь. Спиной не видно.» | "Close to the door isn't the same as seeing it. You can't see with your back." |
| REACT-PASS05-1 | clean · calm | «Ни одного тупика. Ходы ведут к башне.» | "Not one dead end. The passages lead to the tower." |
| REACT-PASS05-2 | story · thoughtful | «Здесь ходили каждую ночь, с хлебом и свечой. До самой башни.» | "Someone came this way every night, with bread and a candle. All the way to the tower." |
| REACT-PASS05-3 | after_errors · calm | «Я сворачивала по памяти, а не по маршруту. Хватит, Клара.» | "I turned from memory, not from the route. Enough, Clara." |

`REACT-GATE04-2` и `REACT-DIN02-2` — без местоимения (решение 81).

### 10.4. Подсказки «Мысли» (только навигация)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-Z11-A1 | вход, `G-47` | «Вход в ходы — внизу: погреб или кабинет.» | "The way into the passages is below: the cellar or the study." | |
| HINT-NAV-PASS04-A1 | `PASS-04` | «Ниша на замке в западном узле.» | "The padlocked niche in the west junction." | |
| HINT-NAV-PASS04-P1 | точно | «Табличка на замке.» | "The plate on the padlock." | |
| HINT-NAV-PASS04-M-REG | есть письма `SEC-02` | «Номер из писем — в блокноте.» | "The number from the letters is in my notebook." | |
| HINT-NAV-PASS04-M-INV | писем нет, есть снимок счёта `ARCH-04` (Ф-IV-1) | «Номер со штампа на счёте — в "Снимках".» | "The number from the stamp on the invoice is in 'Snapshots'." | QA full-run r1 С-4 (решение 99) |
| HINT-NAV-PASS01-A1 | `PASS-01` | «Провод у лаза в западном узле.» | "The wire by the crawlway in the west junction." | |
| HINT-NAV-PASS03-A1 | `PASS-03` | «Окошки в стене восточного узла.» | "The little windows in the wall of the east junction." | |
| HINT-NAV-PASS03-P1 | точно | «Табличка у ниши фонаря.» | "The plate by the lantern niche." | |
| HINT-NAV-PASS02-A1 | `PASS-02` | «Метка у первой развилки.» | "The mark by the first fork." | |
| HINT-NAV-PASS02-P1 | точно | «Окошки часов в холле.» | "The clock windows in the hall." | вместо «Легенда часов холла» — без слова «легенда» |
| HINT-NAV-PASS02-M-DIAL | | «Окошки часов — в "Снимках".» | "The clock windows are in 'Snapshots'." | |
| HINT-NAV-BIL03-A1-Z11 | `BIL-03` в зоне 11 | «Юлиан в бильярдной.» | "Julian in the billiard room." | ID с суффиксом: `HINT-NAV-BIL03-A1` уже в зоне 10 |
| HINT-NAV-GATE04-A1 | `GATE-04` | «Самописец в сторожке.» | "The recorder in the lodge." | |
| HINT-NAV-GATE04-P1 | точно | «Расписание автобуса.» | "The bus timetable." | |
| HINT-NAV-GATE04-M-TAPE | | «Лента ворот — в "Снимках".» | "The gate tape is in 'Snapshots'." | |
| HINT-NAV-DIN02-A1 | `DIN-02` | «Карточки рассадки в столовой.» | "The place cards in the dining room." | |
| HINT-NAV-DIN02-P1 | точно | «Об ужине можно спросить в доме.» | "I can ask about the dinner in the house." | |
| HINT-NAV-DIN02-M-SEATING | | «Снимок рассадки — в блокноте.» | "The seating snapshot is in my notebook." | |
| HINT-NAV-HALD-A1 | звонок | «Телефон в холле.» | "The telephone in the hall." | |
| HINT-NAV-PASS05-A1 | `PASS-05`, `G-49` | «Вход в лабиринт в восточном узле.» | "The way into the maze in the east junction." | |
| HINT-NAV-PASS05-P1 | точно | «Маршрут — в блокноте.» | "The route is in my notebook." | |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| room.passages | подпись, карта | Ходы | Passages | |
| map.sheet.basement.passages | подпись на листе «Подвал» | Ходы | Passages | |
| vp.VP-PASS-1 | точка | Ход: западный узел | Passage: west junction | |
| vp.VP-PASS-2 | точка | Ход: восточный узел | Passage: east junction | |
| exit.to_passage | переход | В ход | Into the passage | |
| exit.to_cellar_up | переход | Наверх, в погреб | Up to the cellar | |
| exit.to_study_up | переход | Наверх, в кабинет | Up to the study | |
| exit.passage_east | переход | По главному ходу — на восток | Along the main passage — east | |
| exit.passage_west | переход | По главному ходу — на запад | Along the main passage — west | |
| end.zone.LOC-PASSAGES | «Не осмотрено:» | ходы | the passages | |
| slice.11.title | заголовок зоны | После обеда: ходы | After lunch: the passages | |
| pz.title.PZ-PASS-04 | экран | Тайник | The cache | не «Тайник Феликса» (13 п. 1) |
| pz.title.PZ-PASS-01 | экран | Провод звонка | The bell wire | |
| pz.title.PZ-PASS-03 | экран | Перископ | The periscope | |
| pz.title.PZ-PASS-02 | экран | Метки на развилках | Marks at the forks | |
| pz.title.PZ-GATE-04 | экран | Лента ворот, ещё раз | The gate tape, once more | |
| pz.title.PZ-DIN-02 | экран | Ужин четырнадцатого | The dinner on the fourteenth | spec: «Кто мог выйти в 19:45» — число в заголовке (13 п. 4) |
| pz.title.PZ-PASS-05 | экран | Путь к башне | The way to the tower | |
| cu.open.PZ-PASS-04 | кнопка | Заняться замком | See to the padlock | |
| cu.open.PZ-PASS-01 | то же | Посветить на провод | Shine a light on the wire | |
| cu.open.PZ-PASS-03 | то же | Заглянуть в ниши | Look into the niches | |
| cu.open.PZ-PASS-02 | то же | Читать метки | Read the marks | |
| cu.open.PZ-GATE-04 | то же | Сверить ленту | Check the tape | |
| cu.open.PZ-DIN-02 | то же | Разобрать рассадку | Work out the seating | |
| cu.open.PZ-PASS-05 | то же | Открыть план ходов | Open the passage plan | |
| opened.gt-p36 | карточка решения PASS-05, «Открылось:» | нижняя площадка башни | the tower's lower landing | QA full-run r1 С-1: у GT-P36 нет `opens`, имени по месту нет; словарь 0.2 |
| pz.pass04.open | кнопка | Открыть | Open | |
| pz.pass03.light | кнопка, Н и С | Зажечь фонарь | Light the lantern | |
| pz.pass02.record | кнопка | Записать маршрут | Write down the route | |
| pz.pass05.go | кнопка | Идти | Go | |
| pz.pass05.next | кнопка, после звонка | Дальше | On | |
| pz.p34.latch | касание | Отодвинуть щеколду | Slide the latch | |
| topic.martha11.supper | тема Марты | Ужин четырнадцатого | The dinner on the fourteenth | |
| topic.jul11.supper | тема Юлиана | Ужин четырнадцатого | The dinner on the fourteenth | |
| topic.cord11.supper | тема доктора | Ужин четырнадцатого | The dinner on the fourteenth | |
| topic.ida11.supper | тема Иды | Ужин четырнадцатого | The dinner on the fourteenth | |
| topic.jul11.night | тема Юлиана, если `BIL-03` не было | О той ночи | About that night | как `topic.jul10.night` |
| people.hald | «Люди», имя | Инспектор Хальд | Inspector Hald | первое появление в блокноте |
| call.frame.hald | подпись рамки звонка | Хальд, полиция | Hald, police | портрет в рамке |
| UI-END11-01 | заголовок | Конец зоны 11 | End of zone 11 | |
| UI-END11-02 | подзаголовок | Башня — следующая зона | The tower — next zone | |
| UI-END11-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | |
| UI-END11-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END11-05 | необязательное осталось | В ходах осталось кое-что необязательное. Идти дальше? | Something optional is still left in the passages. Go on? | |
| UI-END11-06 | кнопка | Дальше | Go on | |
| UI-END11-07 | кнопка | Остаться | Stay | |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает нужное | Замечание |
|---|---|---|
| `PASS-04` | формат «две цифры / две цифры» на табличке (`DLG-PASS-041`); номер — штамп `ARCH-04`, письма `SEC-02` | ✓ |
| `PASS-01` | провод звонка (зоны 2, 10), скрутка и глазок на экране | ✓ исследование |
| `PASS-03` | табличка «Свет — по окошкам»; одностороннее зеркало названо (`DLG-PASS-031`) | ✓ на Н ошибка без места (80 п. 3) |
| `PASS-02` | значок севера на первой метке (`DLG-PASS-010`), `DLG-PASS-011` (стрелки по сторонам света), легенда часов холла (`CL-HALL-DIAL`, зона 2), план с курсом | ✓ |
| `GATE-04` | лента, расписание, `CL-WATERGATE`, `CL-FELIX-2330`; ужин в семь — Марта (зоны 2–3) | ✓ |
| `DIN-02` | `SNAP-DIN-SEATING`; рядность и двери — план экрана; кто куда ушёл — `MARTHA11`, `JUL11`; кто сидел спиной — `CORD11`, `IDA11`; Феликс в холле — `fact.felix.left`; дверь хода — `CL-DOLLHOUSE-MAP` | ✓ каждый факт — от свидетеля, вывод — игрока |
| `PASS-05` | маршрут (`CL-FORK-ROUTE` или стрелки `CL-FELIX-PLAN`), `CL-HIDDEN-FORK`, крошки, пар | ✓ |

### 12.1. Сюжет и знание

- Марта не видела, куда пошёл Феликс после пальто: она ушла через минуту (библия 6.2 v7.1).
- Доктор и Ида честно не видели — сидели спиной; Юлиан был в кабинете и о бильярдной не знает.
- Хальд скептична до ответа телеграфа; её «ничего не делайте» — не предчувствие.
- «Тарн жив» нигде не сказано; хлеб и вода — вопрос (`DLG-PASS-040`).

---

## 13. Предложения правок spec v0.1 (сценарист spec не менял)

1. **Имя виновного в интерфейсе до доказательства.** `PZ-PASS-04` «Тайник Феликса» (6, 6.1) → «Тайник»; `G-48` «Куда ходит Феликс» (2.2, 9, 11.1) → «Кто здесь ходит». Цель открывается при входе в ходы, а «не уезжал» доказывает только `GATE-04`.
2. **`DLG-PASS-040`** «Он кормит кого-то…» и **`LOGIC-PASS-04`** «Он метит своим номером всё» — с «он», против запрета 14.1 п. 5 и 9. Переписаны без местоимения; хлеб — вопрос.
3. **`DLG-Z11-END`** «Здесь он ходил каждую ночь» → «Сюда ходили каждую ночь» (как `DLG-STUDY-060`).
4. **Время в заголовке `DIN-02`** «Кто мог выйти в 19:45» — число в строке интерфейса; заголовок — «Ужин четырнадцатого», время — словами в шаге 2 и карточке («без четверти восемь», как `DLG-KIT-042`). Если директор захочет цифрами — нужна подстановка из values (например `{din_time}`), но ответ `DIN-02` — сюжет, одинаков в наборах, так что словами честнее.
5. **Звонок Хальд (6.8):** добавить `DLG-HALD5-000…000D` (Клара сама просит проверить телеграф и кондуктора — иначе «Телеграф ответил» без запроса); `HALD5-006` — новый текст (0.1 п. 3). В библии 13.3 — то же, в v7.2. Новый говорящий `ХАЛЬД` в `SPEAKERS`; в «Людях» — `people.hald`.
6. **`GATE-04` слот 3** — «Калиткой к воде в ту ночь не ходили: {gap}.»; вывод D держится на «ужин в семь» — это сюжет из зон 2–3 (`DLG-KIT-240`), его в values нет, и не нужно.
7. **`DLG-PASS-010`** — сделано по решению 82: на метке значок севера без буквы, реплика «а рядом значок севера», RU = EN.
8. **`DLG-IDA11-001`** — Ида «забрала фонарь за обедом»: в 2.1 spec она отдаёт фонарь, а в зоне 10 он у Клары. По spec v0.4 кадра нет: голос Иды и окно «получен предмет»; по смыслу она фонарь возвращает, а не отдаёт свой — текст уже такой.
9. **Подсказка `PASS-02` P** «Легенда часов холла» → «Окошки часов в холле» (слово «легенда» — термин блокнота, а не мира).
10. **`HINT-NAV-BIL03-A1`** уже есть в зоне 10 — для зоны 11 тот же текст, отдельный ID не нужен, если движок берёт подсказку по загадке, а не по зоне. Я завела `HINT-NAV-BIL03-A1-Z11` на случай, если ID должны быть уникальны по файлу; программисту — выбрать.
11. **`pz.pass02.route.join`** — разделитель «, » (запятая и пробел); sync обрезает пробелы по краям ячейки, поэтому пробел после запятой движку добавить самому.
12. **Программисту (sync):** зона 11 в `LATER_ZONES` (`first: "## 1. Вход"`, `end: "## 11. Строки интерфейса"`).

---

## 14. Запрещённые слова — проверка сборки, зона 11

| # | RU | EN | Что ловит | Исключения |
|---|---|---|---|---|
| 1 | `жив\b` · `живой` · `жив[ао]?\s` | `alive` · `still\s+living` | «Тарн жив» | нет |
| 2 | `похит\w*` · `запер\w*\s+Тарна` · `виноват\w*` · `преступник\w*` | `kidnap\w*` · `locked\s+Tarn` · `guilty` · `culprit` | обвинение до акта VI | нет |
| 3 | `Гримм\w*` | `Grimm\w*` | лишнее | нет |
| 4 | `будьте\s+осторожн\w*` · `случит\w*` | `be\s+careful` · `something\s+will` | предчувствие | нет |
| 5 | `Элиз\w*` | `Eliza` | имя матери Вероники | нет |

Ручная проверка: «Феликс» — в слотах и выводах `GATE-04`, `DLG-GATE11-*`, `DLG-DIN11-*`, `CL-FELIX-STAYED`, `CL-DIN-1945`, `pz.din02.name.felix`, странице дела; везде «не уезжал» / «мог пройти», не «виноват». «он» о Феликсе — `HALD5-004` (библия), `nb.clue.cl_felix_stayed.thought`.
