# Зона 9 «Поздний вечер дня 2: детская, будуар, „Ночь 2“» — тексты RU/EN

Статус: **v0.1 (19.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-09-spec.md` **v0.1** и решению директора 74 (`docs/00-brief.md`; номер Феликса — решение 72, совпадения — 73). Механика, ID узлов и значения берутся из spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID и правки spec — раздел 13.
Опоры:
- библия **v7.0**: 4 — Вероника, доктор, Ида; 6.1–6.5 — утечки с 1927 года, сделка Вероники, «Ночь 2»; 7.2 — П28, П29; 7.3 — кража фрагмента без предчувствий; 7.4 — лок. 15, 19, 21; 7.5 — LL-1, LL-6; 9.1 — Волна;
- `docs/story/dialogue-style.md`;
- `slice-08-texts.md` v0.1.1 — формат, словарь, письма из сейфа; `slice-06-texts.md` — формат доски (`pz.case03.*`); `slice-04-texts.md` — голос доктора, записки в оранжерее; `slice-02-texts.md` 4.2 — голос Вероники.

---

## 0. Правила файла

- **Формат** — как `slice-08-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`; RU в «ёлочках», EN в "прямых"; внутри RU цитата в "прямых", внутри EN — в 'одинарных'. Документы и интерфейс: `Ключ | Где | RU | EN | Заметка`, без кавычек, перевод строки — `\n`. Символа `|` в текстах нет.
- **Числа.** Значения загадок — подстановки `{param}` из `values`, имена только `[a-z_]`: `{felix_reg_no}`, `{grimm_sum_a}`, `{grimm_sum_b}`, `{grimm_sum_c}`, `{veronica_sum}`, а в ответах на ошибку — `{row}`, `{n}`, `{m}`. Граммы, лепестки, позы, цвета — только картинкой (класс A), в текстах их нет. Сюжетные числа — словами или годом: «десять», «одиннадцать», «семнадцатое», «1927», «1930», «1931», «по одной в два года», «восьмой знак». Годы перечня и договора — сюжет, одни в test и release, как годы писем зоны 8 (13 п. 6).
- **Голос Клары.** Наблюдение плюс вопрос; самолюбование — не чаще одной реплики из пяти на локацию и с поправкой: детская — `REACT-NURS02-1`, будуар — `REACT-BOUD01-1`. Версии — «карандашом».
- **Чего никто не говорит в зоне 9:**
  - Феликс, «секретарь» рядом с номером или утечками; Феликс виновен;
  - ходы как чей-то путь, смазка, «23:30», «Хальд»;
  - предчувствие кражи: «заприте дверь», «мне страшно», «что-то случится» — ни у Иды, ни у Клары, ни у Марты;
  - имя матери Вероники (Элиза): в репликах — только «мама», «её мать» (библия 4: имя есть лишь на табличке-обманке зоны 3).

  «Гримм» — **только** в документах секретера (`doc.boud.contract*`, `doc.boud.list*`) и на странице `BOUD-03` (заголовок колонки не нужен — там «Поставщик»). В репликах, карточках и доске фирма не названа.
- **Феликс** не появляется. **Вероника** после признания уходит к себе и до утра не говорит.
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели на С без адреса (`*.hard`).
- **Ключи** не повторяют ключи зон 1–8: проверено по `slice-01…08-texts.md`. Знак Волны берётся из готового `sign.wave` (`strings.yaml`), заново не пишется.
- **Программисту (sync):** раздел `TEXTS9` — тело реплик от «## 1. Вход» до «## 11. Строки интерфейса», как в зонах 7–8. Говорящие — все уже есть в `SPEAKERS`: `КЛАРА`, `ИДА`, `ГОЛОС ЗА ДВЕРЬЮ`, `ВЕРОНИКА`, `ДОКТОР`, `МАРТА`.

### 0.1. Ответы на вопросы ЛД (spec 14.1)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | **Будуар — бывшая комната матери Вероники** | **Подходит.** Комнату матери ставят рядом с детской — отсюда смежная дверь и «паровозик к маме». Мать умерла в 1920 году (библия 4), Вероника была уже взрослой и забрала комнату себе вместе с маминым секретером — его делал Тарн. Говорит об этом сама Вероника, одной фразой (`DLG-VERCONF-003`). **Расхождение с библией:** имя Элизы в репликах не звучит (библия 4, v6.6). Решение: в текстах только «мама». Второе: в библии 7.4 лок. 19 будуар просто «за детской»; теперь он на втором этаже восточного крыла (решение 74.1) — поправлю лок. 19 в v7.1 |
| 2 | **Признание Вероники** | `DLG-VERCONF-001…012`: она продала **права на «Совиные часы» за границей** в июне 1931 года, по доверенности фабрики, чтобы закрыть долги; отец не знал, сказать хотела «после семнадцатого»; в 1927 году ничего не было — «впервые написала им год назад»; перечень прислали, чтобы сбить цену, она решила, что это блеф; про оранжерею — «вы, кажется, уже знаете». Феликса и номер не называет. **Расхождение с библией:** библия 4 — «продала **часть** патентов», spec 6.4 — «патентные права „Совиных часов“». Решение: продала **заграничные права** на патент «Совиные часы» — это и есть «часть», а патент на родине по-прежнему у Тарна. Так библия и spec сходятся, а завещание и признание авторства в финале не теряют смысла |
| 3 | **Перечень «Гримма»** — зачем он Веронике | Фирма приложила его к договору как давление: «многое нам уже известно» — у них и так есть копии главных узлов, значит, патент стоит дешевле. Вероника решила — блефуют (`DLG-VERCONF-010`). Строка «один поставщик, в порядке перечня, по одной в два года» есть на всех уровнях: на Л и Н — в перечне одной фразой (на Л ещё и «первая — 1927 года»), на С — разнесена по двум документам (6.4) |
| 4 | **Без предчувствий** | Ида даёт фонарь буднично и просит не выкручивать фитиль (`DLG-IDA9-004`). На двери — «Я ещё посижу. Спокойной ночи». Марта гасит лампы «как всегда». Мысль Клары перед сном — о двух утечках и о нотариусе (`DLG-NIGHT2-001`). В кадрах «Ночи 2» текста нет |
| 5 | **«Домик зеркален» = «открыт сзади»** | Согласна. В текстах — «домик стоит ко мне спиной» (`DLG-NURS-020/021`), слова «зеркальный» нет нигде. `puzzle-list` и библию 7.4 лок. 21 поправлю при следующей правке библии |
| 6 | **Где живут Вероника и Феликс** (не вопрос spec, сверка с решением 72) | Верхний этаж восточного крыла: на севере будуар, за дверью Вероники её спальня, южнее — комната Феликса; оба ходят по лестнице крыла из восточного коридора. В заметке 0.1 к зоне 8 я писала «ход с площадки главной лестницы». **Поправка:** вход с лестницы крыла. В игровых строках зоны 8 этого нет (Марта говорит только «в восточное крыло»), так что тексты зоны 8 менять не нужно. В «Ночь 2» путь к галерее — лестница крыла → коридор → холл → главная лестница, в кадр он не попадает |

### 0.2. Словарь зоны 9 (дополнение к `slice-08-texts.md` 0.2)

| RU | EN | Заметка |
|---|---|---|
| фонарь «летучая мышь» | the storm lantern | `IT-LANTERN`; в EN без «bat» |
| детская | the nursery | |
| роза знаков | the sign rose | на стене детской |
| кубики, ось, муфта | blocks, spindle, coupling | |
| сундук с игрушками, защёлка | toy chest, catch | |
| кукольный домик | the doll's house | |
| пустота в стене, лесенка, дверка | hollow in the wall, tiny ladder, little door | |
| шкафчик (обманка) | little cupboard | |
| железная дорога, рельс, стрелка, тоннель, депо | railway, rail, points, tunnel, engine shed | |
| паровозик | the little engine | |
| будуар | the boudoir | |
| секретер, инкрустация, лоток-коромысло, противовес | secretaire, inlay, balance tray, counterweight | |
| перьевая ручка, колпачок, клеймо | fountain pen, cap, stamp | |
| замок-календарь, колёсико | calendar lock, little wheel | |
| шкатулка с балериной | the ballerina box | |
| договор, перечень | the contract, the list | |
| поставщик | supplier | колонка `BOUD-03` |

---

## 1. Вход: галерея и фонарь (`EV-ZONE9-ENTER`, `EV-LANTERN`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z9-001 | VP-GAL-1, вход · КЛАРА (мысли, thoughtful) | «Десять. В детской темно — ни зги. А у Иды под дверью полоска света.» | "Ten o'clock. It's pitch dark in the nursery. But there's a strip of light under Ida's door." | → `G-35`; слой `ida_light_strip` |
| DLG-NURSDOOR-Z9-DARK | дверь детской без фонаря · КЛАРА (мысли, calm) | «Без света туда не пойду.» | "I'm not going in there without a light." | |
| DLG-IDA9-001 | стук в дверь Иды, она выходит на порог · ИДА (neutral) | «Госпожа Вест? Что-нибудь случилось?» | "Miss West? Has something happened?" | спрайт `ida_door_lantern` |
| DLG-IDA9-002 | КЛАРА (calm) | «Детская открыта, а там темно. Нет ли у вас лампы?» | "The nursery is open, but it's dark in there. Do you have a lamp?" | |
| DLG-IDA9-003 | ИДА (smile) | «Возьмите мой фонарь. Я всё равно сижу с листом деда под лампой.» | "Take my lantern. I'm sitting with my grandfather's sheet under the lamp anyway." | → `IT-LANTERN` |
| DLG-IDA9-004 | ИДА (neutral) | «Только фитиль сильно не выкручивайте — коптит.» | "Just don't turn the wick up too high — it smokes." | буднично; → `G-36` |
| DLG-IDADOOR-Z9 | дверь Иды после фонаря · ГОЛОС ЗА ДВЕРЬЮ (Ида, calm) | «Я ещё посижу. Спокойной ночи, госпожа Вест.» | "I'll sit a while longer. Good night, Miss West." | `ui.speaker.voice_door`; без предчувствия |
| DLG-NURSDOOR-Z9-LANTERN | дверь детской с фонарём, авто · КЛАРА (мысли, calm) | «Фонарь — на крюк под потолком. Вот теперь видно.» | "The lantern goes on the hook under the ceiling. Now I can see." | `GT-NURS`; фонарь остаётся в сумке |

---

## 2. Детская (VP-NURS-1) — КЛАРА (мысли)

### 2.1. Осмотр, роза знаков, башенка

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-NURS-001 | первый вход · thoughtful | «Детскую закрыли много лет назад. Чехлы на кроватке, пыль, засохший букетик.» | "The nursery was shut up years ago. Dust sheets on the cot, dust, a dried posy." | |
| DLG-NURS-002 | следом · calm | «Игрушки лежат, где их бросили. Лошадка, куклы — и автоматы Тарна.» | "The toys lie where they were dropped. A rocking horse, dolls — and Tarn's automata." | |
| DLG-NURS-003 | окна · calm | «Ставни закрыты изнутри. Свет сюда давно не пускали.» | "The shutters are closed from inside. No daylight has been let in here for a long time." | |
| DLG-NURS-004 | взгляд на розу знаков · thoughtful | «На стене — круг со знаками. Тарн рисовал его сам?» | "A circle of signs on the wall. Did Tarn paint it himself?" | ведёт к `HS-NURS-FRIEZE` |
| DLG-NURS-005 | роза знаков, `DOC-NURS-FRIEZE` · surprised | «Роза знаков — все восемь. Восьмой я вижу впервые: Волна, голубая, на северо-западе.» | "A sign rose — all eight. The eighth I've never seen before: the Wave, light blue, in the north-west." | → `CL-SIGNS-3`; страница «Знаки» заполняется |
| DLG-NURS-040 | башенка на полке (LL-1) · thoughtful | «Башенка из кубиков. Эти знаки — на донце моей совы. Тарн делал игрушки для разных детей?» | "A little tower of blocks. These signs are on the base of my owl. Did Tarn make toys for different children?" | без вывода о замке |

### 2.2. Рисунок и сундук (`NURS-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-NURS-010 | рисунок, `DOC-NURS-DRAWING` · smile | «Рисунок мелками: паровозик и вагончики, каждый своим цветом. Подпись — "В.".» | "A crayon drawing: a little engine and carriages, each its own colour. Signed 'V.'" | |
| DLG-NURS-012 | сундук, первое касание · calm | «Сундук с игрушками. На крышке — ось с кубиками, под ней защёлка.» | "A toy chest. A spindle of blocks on the lid, a catch underneath." | |
| DLG-NURS-011 | кубики, роза ещё не осмотрена · thoughtful | «На кубике знак, которого нет в моей таблице. Какого он цвета?» | "There's a sign on this block that isn't in my table. What colour is it?" | проверки нет до `CL-SIGNS-3` |
| DLG-NURS-013 | муфта, Н и С · calm | «Между этими двумя — латунная муфта. Повернёшь левый — едет и правый.» | "A brass coupling between these two. Turn the left one and the right one goes too." | правило видно в анимации |
| DLG-NURS-015 | после `NURS-01` · surprised | «Защёлка отошла. В сундуке поверх игрушек — латунное перо. Пятое.» | "The catch gives. On top of the toys in the chest — a brass feather. The fifth." | → F5, `CL-PATH-F5` |

### 2.3. Кукольный домик (`NURS-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-NURS-020 | домик, первое касание · thoughtful | «Кукольный домик — копия усадьбы. Стоит ко мне спиной: парадная дверь — у стены.» | "The doll's house is a copy of the manor. It stands with its back to me: the front door is against the wall." | правило — словами мира |
| DLG-NURS-022 | стенки сняты · surprised | «В толстых стенах — пустоты. А в них крошечные лесенки.» | "Hollows in the thick walls. And tiny ladders inside them." | |
| DLG-NURS-023 | дверка-шкафчик, Н и С · calm | «Дверка — а за ней сплошная стенка. Просто шкафчик.» | "A little door — and a solid back behind it. Just a cupboard." | обманка |
| DLG-NURS-024 | восточное крыло · calm | «Восточное крыло не снимается — приклеено.» | "The east wing won't come off — it's glued down." | без вывода |
| DLG-NURS-026 | пол поднят, погреб · thoughtful | «Под полом — погреб. У стены стеллаж с бутылками, на нём схема. Зарисую.» | "A cellar under the floor. A rack of bottles against the wall, with a diagram on it. I'll sketch it." | → `SNAP-DOLL-CELLAR` (`CEL-03`, акт V) |
| DLG-NURS-021 | Л, неверная метка стёрта · thoughtful | «Домик ко мне спиной. Где у него запад?» | "The house has its back to me. Which side is its west?" | сторона, не стена |
| DLG-NURS-025 | после `NURS-02` · surprised | «В стенах домика — ходы, с дверками в комнаты. А домик — копия этого дома.» | "Passages in the walls of the doll's house, with little doors into the rooms. And the doll's house is a copy of this house." | → `CL-DOLLHOUSE-MAP`, `SNAP-DOLL-PLAN`; чей путь — не звучит |

### 2.4. Дверь в будуар и поезд (`NURS-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-NURS-030 | дверь П29 · thoughtful | «Дверь в южной стене. Ручки нет, засов где-то в раме. У порога — игрушечный тоннель.» | "A door in the south wall. No handle, the bolt is somewhere in the frame. A toy tunnel at the threshold." | → `G-37` |
| DLG-NURS-032 | железная дорога · calm | «Железная дорога от депо до тоннеля. В рельсах пропуски, запасные — в коробке.» | "A railway from the engine shed to the tunnel. Gaps in the track, spare rails in a box." | |
| DLG-NURS-031 | после `NURS-03` · surprised | «Паровозик ушёл в тоннель — и за дверью щёлкнуло.» | "The little engine runs into the tunnel — and something clicks behind the door." | `GT-P29`; → `G-38` |

---

## 3. Будуар (VP-BOUD-1) — КЛАРА (мысли)

### 3.1. Вход

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BOUD-001 | первый вход · calm | «Темно. Нащупала выключатель — свет.» | "Dark. I find the switch — light." | панорама — уже со светом |
| DLG-BOUD-002 | следом · thoughtful | «Кремовые обои, бархатное кресло, папки фабрики на столике. Комната делового человека.» | "Cream wallpaper, a velvet armchair, factory folders on the side table. A businesswoman's room." | |
| DLG-BOUD-003 | бумага на секретере · surprised | «Кремовая бумага, водяной знак — сова над шестернёй. Как записка "В." в оранжерее.» | "Cream paper, a watermark — an owl above a gear. Like the note signed 'V.' in the orangery." | эхо зоны 4 |
| DLG-BOUD-030 | дверь Вероники · calm | «Заперто. Дальше — её комнаты.» | "Locked. Her own rooms are beyond." | |

### 3.2. Секретер (`BOUD-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BOUD-010 | этап 1, инкрустация · calm | «Над ящиками — инкрустация: лоза, и над каждым ящиком свой цветок.» | "An inlay above the drawers: a vine, with a flower above each drawer." | |
| DLG-BOUD-011 | этап 2, лоток и ручки · calm | «Лоток на оси, слева противовес. На колпачках ручек выбиты граммы.» | "A tray on a pivot, a counterweight on the left. The pen caps are stamped with grams." | |
| DLG-BOUD-011-H | этап 2, С, ручка без клейма · thoughtful | «А на этой клейма нет. Сколько она весит?» | "But this one has no stamp. How much does it weigh?" | вес — на ярлыке футляра (ящик этапа 1) |
| DLG-BOUD-014 | этап 3, замок · calm | «Под лотком — замок с двумя колёсиками: день и месяц.» | "Under the tray — a lock with two little wheels: day and month." | |
| DLG-BOUD-012 | этап 3, лоток, Л · thoughtful | «Визитка доктора и цветок из оранжереи. Его записку в оранжерее — от какого она числа?» | "The doctor's card and a flower from the orangery. His note in the orangery — what date was it?" | опора `-M-NOTE` |
| DLG-BOUD-012-N | этап 3, лоток, Н · thoughtful | «Цветок из оранжереи. И его визитка.» | "A flower from the orangery. And his card." | |
| DLG-BOUD-013-H | этап 3, лоток, С · calm | «Визитка и засушенный цветок.» | "A visiting card and a dried flower." | без вопроса |
| DLG-BOUD-015 | после этапа 3 · surprised | «Потайное отделение. Договор — и ещё какой-то перечень.» | "A hidden compartment. A contract — and some sort of list." | → `DOC-BOUD-GRIMM-V`, `-LIST`; сразу `EV-VER-CONF` |

### 3.3. Шкатулка с балериной (`BOUD-02`, бонус)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BOUD-020 | шкатулка · calm | «Шкатулка с балериной. На крышке изнутри — позы, по кругу от ключика.» | "A box with a ballerina. Inside the lid — poses, in a ring from the key." | |
| DLG-BOUD-021 | после `BOUD-02` · surprised | «Под дном — письмо. Почерк доктора.» | "A letter under the false bottom. The doctor's hand." | → `DOC-BOUD-DOCTOR` |
| DLG-BOUD-022 | следом · thoughtful | «Это уже не моё дело. Положу, как лежало.» | "This is no business of mine. I'll put it back as it was." | флаг эпилога |

---

## 4. Признание Вероники (`EV-VER-CONF`, будуар, без выбора)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-VERCONF-001 | дверь крыла открывается, спрайт `ver_boud` · ВЕРОНИКА (angry) | «Что вы делаете в моей комнате, госпожа Вест?» | "What are you doing in my room, Miss West?" | |
| DLG-VERCONF-002 | КЛАРА (calm) | «Читаю ваш договор. Июнь этого года.» | "Reading your contract. June of this year." | фирма не названа |
| DLG-VERCONF-003 | ВЕРОНИКА (sad) | «Это была мамина комната. И секретер мамин — отец делал его для неё.» | "This was my mother's room. And the secretaire was hers — Father made it for her." | 0.1 п. 1; имени нет |
| DLG-VERCONF-004 | ВЕРОНИКА (guarded) | «Да. Я продала им права на "Совиные часы" за границей. Фабрика в долгах — банк ждать не стал бы.» | "Yes. I sold them the rights to the Owl Clock abroad. The works are in debt — the bank wouldn't have waited." | 0.1 п. 2 |
| DLG-VERCONF-005 | КЛАРА (calm) | «Отец знал?» | "Did your father know?" | |
| DLG-VERCONF-006 | ВЕРОНИКА (upset) | «Нет. Я хотела сказать ему после семнадцатого. Когда всё будет подписано.» | "No. I meant to tell him after the seventeenth. Once everything was signed." | семнадцатое — день нотариуса |
| DLG-VERCONF-007 | КЛАРА (calm) | «А что было в двадцать седьмом году?» | "And what happened in 1927?" | |
| DLG-VERCONF-008 | ВЕРОНИКА (surprised) | «В двадцать седьмом? Ничего. Я впервые написала им год назад.» | "In 1927? Nothing. I first wrote to them a year ago." | о 1927-м не знает |
| DLG-VERCONF-009 | КЛАРА (calm) | «А перечень? В нём копии, которых вы не продавали.» | "And the list? It has copies you never sold." | |
| DLG-VERCONF-010 | ВЕРОНИКА (guarded) | «Его прислали с договором, чтобы я не торговалась: мол, у нас и так почти всё есть. Я решила — блефуют.» | "They sent it with the contract so I wouldn't haggle: as if to say, we have nearly everything already. I thought they were bluffing." | 0.1 п. 3 |
| DLG-VERCONF-011 | ВЕРОНИКА (neutral) | «В ту ночь я была в оранжерее, с Сайласом. Это вы, кажется, уже знаете.» | "That night I was in the orangery, with Silas. I believe you know that already." | помолвка не названа |
| DLG-VERCONF-012 | Вероника уходит к себе · ВЕРОНИКА (neutral) | «Доброй ночи, госпожа Вест. Остальное — завтра, при нотариусе.» | "Good night, Miss West. The rest — tomorrow, in front of the notary." | → `CL-VER-SALE`, `G-39`; автосохранение |
| DLG-BOUD-040 | после сцены · КЛАРА (мысли, thoughtful) | «Её сделка — этого года. А перечень начинается раньше. С какого года?» | "Her deal is from this year. But the list starts earlier. From which year?" | мост к `BOUD-03`, без ответа |
| DLG-BOUD-050 | после `BOUD-03` · КЛАРА (мысли, thoughtful) | «Вероника — не первая. Кто-то продавал копии с 1927 года — под номером.» | "Veronica wasn't the first. Someone has been selling copies since 1927 — under a number." | → `CL-TWO-LEAKS`, `Q-REG-NO`; имени нет |

---

## 5. Люди внизу

### 5.1. Вероника и доктор в гостиной (`VER9`, `CORD9`, необязательно)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-VER9-001 | Вероника, до признания, вступление · ВЕРОНИКА (guarded) | «Поздно для разговоров, госпожа Вест.» | "It's late for conversation, Miss West." | `veronica_liv` |
| DLG-VER9-010 | VER9.evening · КЛАРА (calm) | «Одну минуту — о фабрике.» | "Just a minute — about the works." | |
| DLG-VER9-011 | VER9.evening · ВЕРОНИКА (guarded) | «Фабрика — утром. Отец всегда говорил: дела при лампе не решают.» | "The works can wait till morning. Father always said: business isn't settled by lamplight." | ничего не открывает |
| DLG-CORD9-001 | доктор, до признания · ДОКТОР (smile) | «А, голубушка. Мы тут с Вероникой сидим у огня — не обращайте на нас внимания.» | "Ah, my dear. Veronica and I are sitting by the fire — pay us no attention." | «голубушка» — один раз |
| DLG-CORD9-002 | доктор, после признания, вступление · ДОКТОР (neutral) | «Вероника ушла к себе. Я ещё посижу.» | "Veronica has gone up. I'll sit a while yet." | |
| DLG-CORD9-010 | после признания, первое касание · ДОКТОР (thoughtful) | «Она вам сказала? Хорошо. Ей давно пора было кому-нибудь сказать.» | "She told you? Good. It was high time she told someone." | без подробностей |

### 5.2. Марта в холле (23:00, `EV-NIGHT2-CALL`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z9-002 | доска решена, часы бьют одиннадцать · КЛАРА (мысли, calm) | «Одиннадцать. Внизу кто-то ходит с лампой.» | "Eleven. Someone downstairs is walking about with a lamp." | → `G-41` |
| DLG-MARTHA-Z9-001 | холл, касание Марты · МАРТА (neutral) | «Гашу лампы внизу, госпожа Вест, как всегда в одиннадцать. Ступайте-ка спать — завтра нотариус.» | "I'm putting the lamps out downstairs, Miss West, same as always at eleven. Off to bed with you — the notary's coming tomorrow." | `martha_hall_lamp`; → «Ночь 2» |

---

## 6. Документы и надписи (класс B — текстом; класс C — [LOC-IMG])

### 6.1. Детская

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.nurs.frieze.title | `DOC-NURS-FRIEZE` | Роза знаков в детской | The sign rose in the nursery | знаки, числа, цвета — A; стороны — готовые ключи сторон страницы «Знаки» |
| doc.nurs.drawing.title | `DOC-NURS-DRAWING` | Рисунок мелками | The crayon drawing | цвета вагончиков — слой values |
| doc.nurs.drawing.sign | подпись на рисунке (C) | В. | V. | |
| doll.label.hall | табличка комнаты в домике, Л (C) | Холл | Hall | |
| doll.label.liv | то же | Гостиная | Drawing room | |
| doll.label.din | то же | Столовая | Dining room | |
| doll.label.kit | то же | Кухня | Kitchen | |
| doll.label.bil | то же | Бильярдная | Billiard room | |
| doll.label.lib | то же | Библиотека | Library | |
| doll.label.salon | то же | Салон | Music room | |
| doll.label.cons | то же | Оранжерея | Orangery | |
| doll.label.corr | то же | Коридор | Corridor | |
| doll.label.cellar | то же | Погреб | Cellar | |
| doll.label.pass | то же | Буфетная | Servery | |
| doll.label.pantry | то же | Кладовая | Pantry | |
| pz.nurs02.plan.title | лист «План» | План первого этажа | Ground-floor plan | карта Клары |
| pz.nurs02.plan.cellar | врезка | Погреб | Cellar | |

### 6.2. Будуар: визитка и письмо доктора

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.boud.card | визитка в лотке (C) | Д-р С. Корд | Dr S. Cord | как табличка саквояжа зоны 4 |
| doc.boud.card.back | оборот визитки, только Л (C), его рука | Помните оранжерею.\nС. | Remember the orangery.\nS. | ведёт к записке `CONS-02`; даты нет |
| doc.boud.doctor.title | `DOC-BOUD-DOCTOR` | Письмо под дном шкатулки | The letter under the box's false bottom | бонус |
| doc.boud.doctor | письмо (C) | Вероника,\nкогда всё это кончится — выходите за меня.\nЯ ждал долго. Подожду и ещё.\nС. | Veronica,\nwhen all this is over — marry me.\nI have waited a long time. I can wait a little longer.\nS. | строка эпилога; `fact.epilogue.engagement` |

### 6.3. Договор Вероники (`DOC-BOUD-GRIMM-V`, B)

Строки собираются по уровню. Обманка С — переговоры с 1930 года (переговоры, не сделка).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.boud.contract.title | просмотрщик | Договор из секретера | The contract from the secretaire | |
| doc.boud.contract | все уровни | Торговый дом «Гримм и сыновья»\nДоговор\nФирма покупает у г-жи В. Тарн, по доверенности фабрики «Совиные часы», права на патент «Совиные часы» за границей.\nСумма — {veronica_sum} крон.\nИюнь 1931 года.\nВ. Тарн · Г. и с. | Grimm & Sons, Trading House\nContract\nThe firm purchases from Miss V. Tarn, acting for the Owl Clock Works, the rights to the Owl Clock patent abroad.\nSum — {veronica_sum} crowns.\nJune 1931.\nV. Tarn · G. & S. | год — сюжет; «за границей» — 0.1 п. 2; EN "Miss" — она не замужем |
| doc.boud.contract.talks | строка, только С | Переговоры с вами ведутся с 1930 года. | Our negotiations with you have been under way since 1930. | обманка: 1930 не ответ |
| doc.boud.contract.supplier | строка, только С | Прежние копии получены нами от одного лица, к вам отношения не имеющего. | Earlier copies reached us from one person, who has no connection with you. | на С «один поставщик» — здесь |

### 6.4. Перечень «Гримма» (`DOC-BOUD-GRIMM-LIST`, B)

Строки: Л — A, B, D; Н и С — A, B, C, D. Правило поставщика — по уровню (0.1 п. 3).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.boud.list.title | просмотрщик | Перечень из секретера | The list from the secretaire | |
| doc.boud.list.head | шапка, все уровни | Торговый дом «Гримм и сыновья»\nГ-же В. Тарн, для сверки.\nЧертежи мастерской Тарна, уже приобретённые нашей фирмой: | Grimm & Sons, Trading House\nTo Miss V. Tarn, for reference.\nDrawings from the Tarn workshop already acquired by our firm: | |
| doc.boud.list.row_a | строка A | — анкерный спуск, копия — {grimm_sum_a} крон | — anchor escapement, copy — {grimm_sum_a} crowns | |
| doc.boud.list.row_b | строка B | — бой, копия — {grimm_sum_b} крон | — striking train, copy — {grimm_sum_b} crowns | |
| doc.boud.list.row_c | строка C, Н и С | — заводной механизм, копия — {grimm_sum_c} крон | — winding mechanism, copy — {grimm_sum_c} crowns | |
| doc.boud.list.row_d | строка D | — патент «Совиные часы», права за границей — {veronica_sum} крон | — Owl Clock patent, rights abroad — {veronica_sum} crowns | |
| doc.boud.list.rule_easy | правило, Л | Копии получены от одного поставщика, в порядке перечня: первая — в 1927 году, дальше по одной в два года. | The copies came from one supplier, in the order listed: the first in 1927, then one every two years. | Л: всё в одном документе |
| doc.boud.list.rule_normal | правило, Н | Копии получены от одного поставщика, в порядке перечня, по одной в два года. | The copies came from one supplier, in the order listed, one every two years. | |
| doc.boud.list.extra_normal | лишний факт, Н | Оплата копий — переводом, до востребования. | Copies were paid for by transfer, poste restante. | верно, но решению не нужен |
| doc.boud.list.rule_hard | правило, С | Каждая следующая копия пришла через два года после предыдущей. | Each copy arrived two years after the one before it. | «один поставщик» — в договоре (6.3) |
| doc.boud.list.close | конец, все уровни | Как видите, многое нам уже известно. Цену патента просим считать окончательной.\nГ. и с. | As you see, much is already known to us. Please regard the price for the patent as final.\nG. & S. | давление — 0.1 п. 3 |

---

## 7. Блокнот

### 7.1. Карточки, вопросы, факты, снимки

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_signs_3 | `CL-SIGNS-3` | Восьмой знак — Волна: голубой, северо-запад | The eighth sign — the Wave: light blue, north-west | |
| card.cl_path_f5 | `CL-PATH-F5` | Пятое перо — Волна. Из сундука в детской | The fifth feather — the Wave. From the toy chest in the nursery | |
| card.cl_dollhouse_map.easy | `CL-DOLLHOUSE-MAP`, Л | В стенах дома — ходы. Выход: бильярдная, южная стена | Passages in the walls. An exit: the billiard room, south wall | |
| card.cl_dollhouse_map.normal | то же, Н | В стенах дома — ходы. Выходы: бильярдная, у камина гостиной | Passages in the walls. Exits: the billiard room, by the drawing-room fireplace | |
| card.cl_dollhouse_map | то же, С | В стенах дома — ходы. Выходы: бильярдная, у камина гостиной, погреб | Passages in the walls. Exits: the billiard room, by the drawing-room fireplace, the cellar | |
| card.cl_ver_sale | `CL-VER-SALE` | Вероника продала права на «Совиные часы» за границей — в 1931 году | Veronica sold the Owl Clock rights abroad — in 1931 | без названия фирмы (13 п. 1) |
| card.cl_two_leaks | `CL-TWO-LEAKS` | Копии уходили с 1927 года от поставщика № {felix_reg_no}; Вероника продала только в 1931-м | Copies went out from 1927 by supplier No. {felix_reg_no}; Veronica sold only in 1931 | |
| card.cl_case04 | `CL-CASE04` | Кто-то, кто не уезжал из усадьбы, давно продаёт чертежи | Someone who never left the estate has long been selling the drawings | без имени |
| q.reg_no | `Q-REG-NO` | Чей номер {felix_reg_no}? | Whose number is {felix_reg_no}? | |
| fact.veronica.sale | «Люди → Вероника», `VERCONF-004` | Продала права на «Совиные часы» за границей; отец не знал | Sold the Owl Clock rights abroad; her father didn't know | |
| fact.veronica.first | «Люди → Вероника», `VERCONF-008` | О 1927 годе: «впервые написала им год назад» | On 1927: 'I first wrote to them a year ago' | |
| fact.veronica.room | «Люди → Вероника», `VERCONF-003` | Будуар — бывшая комната её матери | The boudoir was her mother's room | |
| fact.ida.lantern | «Люди → Ида», `IDA9-003` | Отдала мне свой фонарь; сидит с листом деда | Gave me her lantern; sitting up with her grandfather's sheet | |
| nb.margin.reg_number | после `BOUD-03` | Тот же номер, что в сейфе. Или на счёте. Кто ставит его на всех бумагах? | The same number as in the safe. Or on the invoice. Who puts it on every paper? | карандаш; `PASS-04` |
| snap.doll_plan | `SNAP-DOLL-PLAN` | План с ходами из кукольного домика | The plan with the doll's-house passages | |
| snap.doll_cellar | `SNAP-DOLL-CELLAR` | Погреб кукольного домика: стеллаж | The doll's-house cellar: the rack | |
| nb.casepage.zone9 | страница дела, после `EV-NIGHT2` | 16 октября, поздний вечер. В детской — восьмой знак и пятое перо; в стенах кукольного домика — ходы. Вероника продала права за границей в этом году, но копии уходили с 1927-го — от кого-то с номером. Марта погасила лампы в одиннадцать. | 16 October, late evening. In the nursery — the eighth sign and the fifth feather; passages in the walls of the doll's house. Veronica sold the rights abroad this year, but copies had been going out since 1927 — from someone with a number. Martha put the lamps out at eleven. | без предчувствия; о краже — утром (зона 10) |

### 7.2. Поля карточек (`.where` / `.seen` / `.thought`)

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_dollhouse_map.where | Детская, кукольный домик | The nursery, the doll's house |
| nb.clue.cl_dollhouse_map.seen | Пустоты в стенах с лесенками, дверки в комнаты. Домик стоит спиной. | Hollows in the walls with ladders, little doors into the rooms. The house stands with its back to me. |
| nb.clue.cl_dollhouse_map.thought | Домик — копия этого дома. Значит, и здесь в стенах ходы? | The doll's house copies this house. So are there passages in these walls too? |
| nb.clue.cl_ver_sale.where | Будуар, секретер; слова Вероники | The boudoir, the secretaire; Veronica's own words |
| nb.clue.cl_ver_sale.seen | Договор июня 1931 года. Вероника подтвердила: отец не знал. | A contract from June 1931. Veronica confirmed it: her father didn't know. |
| nb.clue.cl_ver_sale.thought | Это её сделка. Но не все копии из перечня. | This is her deal. But not every copy on the list. |
| nb.clue.cl_two_leaks.where | Перечень из секретера и бумаги с номером | The list from the secretaire, and the papers with the number |
| nb.clue.cl_two_leaks.seen | Копии шли через два года, с 1927-го, от одного поставщика. Патент — 1931 год, Вероника. | Copies came every two years from 1927, from one supplier. The patent — 1931, Veronica. |
| nb.clue.cl_two_leaks.thought | Утечек две. Первая — задолго до Вероники. | There are two leaks. The first began long before Veronica. |

---

## 8. Конец зоны: незакрытое и «Ночь 2»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z9-OPEN-A | доска решена, сундук не открыт, Л и Н · КЛАРА (мысли, thoughtful) | «Внизу ещё горит свет. А сундук в детской я так и не открыла.» | "The lights are still on downstairs. And I never got the toy chest open." | часы стоят на десяти |
| DLG-Z9-OPEN-B | домик не решён, Л и Н · КЛАРА (мысли, thoughtful) | «Внизу ещё горит свет. А кукольный домик я так и не разобрала.» | "The lights are still on downstairs. And I haven't worked out the doll's house." | |
| DLG-Z9-OPEN-H | любое незакрытое, С · КЛАРА (мысли, calm) | «В детской я ещё не всё поняла.» | "There's still something in the nursery I haven't understood." | spec 7.3 |
| DLG-CASE04-001 | после доски · КЛАРА (мысли, thoughtful) | «Кто-то в доме. Давно. И никуда он не уезжал.» | "Someone in the house. For a long time. And never went anywhere." | |
| DLG-NIGHT2-001 | «Ночь 2», чёрный экран · КЛАРА (мысли, calm) | «Две утечки — один номер. Утром нотариус. Спать, Клара.» | "Two leaks — one number. The notary in the morning. Bed, Clara." | без предчувствия; кадры 2–3 без текста |

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g35 | `G-35` | Свет для детской | A light for the nursery |
| goal.g35.where | Л, Н | У Иды в галерее горит свет | There's a light at Ida's door in the gallery |
| goal.g35.hard | С | Чем осветить детскую? | How can I light the nursery? |
| goal.g36 | `G-36` | Детская | The nursery |
| goal.g36.where | Л, Н | Детская — в галерее, фонарь у меня | The nursery — off the gallery; I have the lantern |
| goal.g36.hard | С | Что Тарн оставил в детской? | What did Tarn leave in the nursery? |
| goal.g37 | `G-37` | Смежная дверь детской | The nursery's connecting door |
| goal.g37.where | Л, Н | Дверь в южной стене детской, у порога тоннель | The door in the nursery's south wall, a tunnel at the threshold |
| goal.g37.hard | С | Как открыть дверь без ручки? | How can a door without a handle be opened? |
| goal.g38 | `G-38` | Будуар | The boudoir |
| goal.g38.where | Л, Н | Будуар — за смежной дверью детской | The boudoir — through the nursery's connecting door |
| goal.g38.hard | С | Что прячут за этой дверью? | What is kept behind that door? |
| goal.g39 | `G-39` | Две утечки | Two leaks |
| goal.g39.where | Л, Н | Перечень из секретера — в блокноте | The list from the secretaire is in my notebook |
| goal.g39.hard | С | С какого года уходили копии? | Since what year have the copies been going out? |
| goal.g40 | `G-40` | Доска | The board |
| goal.g40.where | Л, Н | Доска дела — в блокноте | The case board is in my notebook |
| goal.g40.hard | С | Что всё это значит вместе? | What does it all add up to? |
| goal.g41 | `G-41` | Спать | Bed |
| goal.g41.where | Л, Н | Марта гасит лампы в холле | Martha is putting the lamps out in the hall |
| goal.g41.hard | С | Внизу кто-то с лампой | Someone downstairs with a lamp |

---

## 10. Доска, сетка, «Почему», ошибки, реакции, подсказки

### 10.1. Сетка «Две утечки» (`BOUD-03`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.boud03.title | страница | Две утечки | Two leaks | |
| pz.boud03.col_year | колонка | Год | Year | |
| pz.boud03.col_supplier | колонка | Поставщик | Supplier | |
| pz.boud03.sup_reg | вариант поставщика | № {felix_reg_no} | No. {felix_reg_no} | |
| pz.boud03.sup_vt | вариант поставщика | В. Т. | V. T. | |
| pz.boud03.row_a | строка | Анкерный спуск, копия | Anchor escapement, copy | |
| pz.boud03.row_b | строка | Бой, копия | Striking train, copy | |
| pz.boud03.row_c | строка, Н и С | Заводной механизм, копия | Winding mechanism, copy | |
| pz.boud03.row_d | строка | Патент «Совиные часы», за границей | Owl Clock patent, abroad | |
| pz.boud03.check | кнопка | Сверить | Check | |

### 10.2. Доска «Утечки с 1927 года» (`CASE-04`, по образцу `pz.case03.*`)

Пропуск `{gap}` принимает фишку только своего типа. На Л абзаца 2 нет: его заменяет готовая строка `pz.case04.s.gate_easy` в итоге. Слов «Феликс», «секретарь» нет ни в отчёте, ни в фишках.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.case04.title | заголовок доски | Утечки с 1927 года | Leaks since 1927 | |
| pz.case04.report.title | заголовок отчёта | Отчёт для «Атласа». Кто продаёт чертежи | Report for Atlas. Who is selling the drawings | |
| pz.case04.p1.title | абзац 1 | Ночной звонок | The night call | |
| pz.case04.p2.title | абзац 2, Н и С | Ворота | The gate | |
| pz.case04.p3.title | абзац 3 | Утечки | The leaks | |
| pz.case04.p4.title | итог | Вывод | Conclusion | |
| pz.case04.s.meter | абз. 1 | Ночью служебной линией звонили: это видно по {gap}. | The works line was used that night: it shows in {gap}. | верно `chip.cl_phone_night` |
| pz.case04.s.telegram | абз. 1 | Телеграмму продиктовали с аппарата в этом доме: {gap}. | The telegram was dictated from a telephone in this house: {gap}. | верно `chip.cl_telegram_phone` |
| pz.case04.s.call_from | абз. 1 | Значит, звонили {gap}. | So the call was made {gap}. | верно `chip.from_inside` |
| pz.case04.s.gate | абз. 2 | Ворота той ночью открывали один раз, и уже после звонка: {gap}. | The gate was opened once that night, and only after the call: {gap}. | верно `chip.cl_gate_2310` |
| pz.case04.s.wicket | абз. 2, только С | Калиткой к воде не ходили: {gap}. | Nobody used the water gate: {gap}. | верно `chip.cl_watergate` |
| pz.case04.s.came | абз. 2 | Выходит, {gap}. | So {gap}. | верно `chip.nobody_came` |
| pz.case04.s.leak | абз. 3 | Чертежи продавали за спиной Тарна: {gap}. | The drawings were being sold behind Tarn's back: {gap}. | верно — любая имеющаяся из Ф-IV-1 |
| pz.case04.s.two | абз. 3 | Сделка Вероники — не первая: {gap}. | Veronica's deal was not the first: {gap}. | верно `chip.cl_two_leaks` |
| pz.case04.s.since | абз. 3 | Копии уходили {gap}. | Copies had been going out {gap}. | верно `chip.since_1927` |
| pz.case04.s.gate_easy | итог, только Л, готовый текст | До звонка ворота не открывали, а калиткой к воде не ходили давно. | Before the call the gate hadn't been opened, and the water gate hadn't been used in years. | улика 7 на Л |
| pz.case04.s.verdict | итог | Итог: {gap}. | Conclusion: {gap}. | верно `chip.insider_long` |
| pz.case04.s.verdict_after | итог, после верного | Звонил не чужой. И продавал не чужой. | It wasn't a stranger who made the call. Nor a stranger who sold the drawings. | |
| pz.case04.chip.cl_phone_night | улика, верная | счётчику служебного телефона | the works telephone meter | падеж под «видно по» |
| pz.case04.chip.cl_sediment | улика, ложная (Н, С) | осадку в чашке Тарна | the residue in Tarn's cup | |
| pz.case04.chip.cl_bell | улика, ложная (Н, С) | звонку из пустой гостиной | the bell from the empty drawing room | |
| pz.case04.chip.cl_telegram_phone | улика, верная | справочник, копия и номер на аппарате | the directory, the copy and the number on the telephone | `CL-TELEGRAM-PHONE` |
| pz.case04.chip.cl_telegram_copy | улика, ложная (С) | копирка из корзины | the carbon from the basket | источник, не вывод |
| pz.case04.chip.from_inside | вывод, верная | изнутри усадьбы | from inside the estate | |
| pz.case04.chip.from_town | вывод, ложная | из города | from town | |
| pz.case04.chip.cl_gate_2310 | улика, верная | лента самописца ворот | the gate recorder's tape | |
| pz.case04.chip.cl_coat_shed | улика, ложная (С) | пальто, ночевавшее в сарае | the coat that spent the night in the boathouse | |
| pz.case04.chip.cl_watergate | улика, верная (С) | ржавый засов и целая паутина | the rusted bolt and the unbroken web | |
| pz.case04.chip.cl_shallow | улика, ложная (С) | мелко у мостков | shallow water by the jetty | |
| pz.case04.chip.nobody_came | вывод, верная | до звонка снаружи никто не входил | nobody came in from outside before the call | 13 п. 4 |
| pz.case04.chip.stranger_gate | вывод, ложная | звонил кто-то, пришедший снаружи | someone who came in from outside made the call | |
| pz.case04.chip.cl_grimm_letters | улика, верная | письма до востребования с номером | the poste restante letters with the number | без «сейфа секретаря» |
| pz.case04.chip.cl_altered_invoice | улика, верная | переправленный счёт из архива | the altered invoice from the archive | |
| pz.case04.chip.cl_ver_sale | улика, ложная | сделка Вероники | Veronica's deal | вторая утечка, 1931 |
| pz.case04.chip.cl_two_leaks | улика, верная | сверка перечня: утечек две | checking the list: there are two leaks | |
| pz.case04.chip.cl_coauthor | улика, ложная (Н, С) | лист 1901 года чертили двое | two people drew the 1901 sheet | о патенте, не об утечках |
| pz.case04.chip.since_1927 | вывод, верная | с 1927 года | since 1927 | |
| pz.case04.chip.since_1931 | вывод, ложная | с 1931 года | since 1931 | |
| pz.case04.chip.insider_long | вывод, верная | кто-то, кто не уезжал из усадьбы, давно продаёт чертежи | someone who never left the estate has long been selling the drawings | |
| pz.case04.chip.veronica_all | вывод, ложная | всё продавала Вероника | Veronica sold everything | |
| pz.case04.chip.outsider_night | вывод, ложная | ночью приходил чужой | a stranger came in the night | |
| pz.case04.chip.julian_debts | вывод, ложная (С) | Юлиан — из-за долгов | Julian — because of his debts | ни одной карточки об утечках |

### 10.3. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-NURS-01 | `NURS-01` | «Вагончики по цвету, знаки по розе. Сверху у кубика — знак цвета своего вагончика.» | "The carriages by colour, the signs by the rose. On top of each block — the sign of its carriage's colour." | |
| LOGIC-NURS-02 | `NURS-02` | «Домик стоит ко мне спиной — запад справа. Дверки с лесенкой — ходы, без лесенки — шкафчики.» | "The house has its back to me — west is on the right. Little doors with ladders are passages; without, cupboards." | |
| LOGIC-NURS-03 | `NURS-03` | «У каждого пропуска своя форма. Стрелки — к тоннелю.» | "Each gap has its own shape. The points — towards the tunnel." | |
| LOGIC-BOUD-01 | `BOUD-01` | «От бутона к цветку. Лоток встанет ровно, когда граммов столько же. Дата — его записки.» | "From bud to bloom. The tray balances when the grams are equal. The date — his note's." | |
| LOGIC-BOUD-02 | `BOUD-02` | «Позы по кругу от ключика. Перечёркнутую — пропустить.» | "The poses in a ring from the key. Skip the crossed-out one." | |
| LOGIC-BOUD-03 | `BOUD-03` | «Патент — Вероники, 1931 год. Копии — одного поставщика с номером: первая в 1927-м, дальше через два года.» | "The patent is Veronica's, 1931. The copies came from one supplier with a number: the first in 1927, then every two years." | |
| LOGIC-CASE-04 | `CASE-04` | «Звонили отсюда. До звонка снаружи никто не входил. Копии продавали с 1927 года, Вероника — только в 1931-м.» | "The call was made from here. Nobody came in from outside before it. Copies were sold from 1927, Veronica only in 1931." | |

### 10.4. Реакции на ошибку (`FB-*`)

Л — реплики ниже. Н и С — поведение вещи, пауза 3 → 6 → 10 с или «уверенность». `FB-CONF-RESET` — прежний, из прошлых зон.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-NURS01-E | Л, кубик не щёлкнул | «Этот кубик не щёлкнул.» | "That block didn't click." | |
| FB-NURS01-N | Н, С, «Открыть» | «Защёлка не идёт.» | "The catch won't give." | + пауза |
| FB-NURS02-N | Н, С, «Нанести» | «На плане не сходится.» | "It doesn't fit the plan." | + пауза; Л — `DLG-NURS-021` |
| FB-NURS03-E | Л, поезд встал | «Паровозик встал — путь обрывается.» | "The engine stops — the track runs out." | место видно |
| FB-NURS03-N | Н, С | «Паровозик встал на полпути.» | "The engine stops halfway." | + пауза |
| FB-BOUD01-1 | этап 1, неверный ящик | «Ящики задвинулись разом.» | "The drawers all slide shut at once." | + пауза |
| FB-BOUD01-2E | этап 2, Л | «Лоток не встал. Стрелка показывает разницу.» | "The tray won't balance. The needle shows the difference." | |
| FB-BOUD01-2L | этап 2, Н, легче | «Ручки легче противовеса.» | "The pens are lighter than the counterweight." | + пауза |
| FB-BOUD01-2H | этап 2, Н, тяжелее | «Ручки тяжелее противовеса.» | "The pens are heavier than the counterweight." | + пауза |
| FB-BOUD01-2N | этап 2, С | «Лоток не встал.» | "The tray won't balance." | + пауза |
| FB-BOUD01-3E | этап 3, Л | «Это колёсико не щёлкнуло.» | "That wheel didn't click." | |
| FB-BOUD01-3N | этап 3, Н, С | «Замок не поддаётся.» | "The lock won't give." | + пауза |
| FB-BOUD02-E | Л, неверная поза | «Не та поза — музыка споткнулась.» | "Wrong pose — the music stumbles." | |
| FB-BOUD02-N | Н, С | «Музыка оборвалась.» | "The music breaks off." | + пауза |
| FB-BOUD03-E | Л, неверная строка | «Не сходится: {row}.» | "It doesn't match: {row}." | `{row}` — название строки |
| FB-BOUD03-N | Н | «Верных строк: {n} из {m}.» | "Correct rows: {n} of {m}." | |
| FB-BOUD03-H | С | «Неверно.» | "Wrong." | |
| FB-CASE04-E | Л, фишка отскочила | «Эта карточка о другом.» | "That card is about something else." | |

### 10.5. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-NURS01-1 | clean · smile | «Паровозик доехал, сундук открылся. Детская игра — а пятое перо настоящее.» | "The little train got there, the chest opened. A child's game — but the fifth feather is real." |
| REACT-NURS01-2 | story · thoughtful | «Сундук для дочери — и перо для меня. Когда Тарн его сюда положил?» | "A chest for his daughter — and a feather for me. When did Tarn put it here?" |
| REACT-NURS01-3 | after_errors · calm | «Синий и голубой. Я спорила с мелками — и проиграла.» | "Dark blue and light blue. I argued with the crayons — and lost." |
| REACT-NURS02-1 | clean · smile | «Ходы нашла с первого раза. Великий сыщик — пусть и по кукольному домику.» | "Found the passages first time. A great detective — if only of a doll's house." |
| REACT-NURS02-2 | story · thoughtful | «Ходы в стенах. Кто, кроме Тарна, о них знает?» | "Passages in the walls. Who else but Tarn knows about them?" |
| REACT-NURS02-3 | after_errors · calm | «Лево и право. Домик развернулся ко мне спиной — а я не сразу.» | "Left and right. The house turned its back on me — and I was slow to turn with it." |
| REACT-NURS03-1 | clean · calm | «Рельс к рельсу — и засов отошёл.» | "Rail to rail — and the bolt slid back." |
| REACT-NURS03-2 | story · thoughtful | «Паровозик открывал дверь из детской в соседнюю комнату. Чья она была?» | "The little engine opened the door from the nursery into the room next door. Whose room was it?" |
| REACT-NURS03-3 | after_errors · smile | «Паровозик терпеливее меня. Ни разу не обиделся.» | "The little engine is more patient than I am. Never once took offence." |
| REACT-BOUD01-1 | clean · smile | «Три замка подряд — и ни один не устоял. Отец сказал бы: аккуратно. Он бы и не хвалил громче.» | "Three locks in a row — and none held out. Father would have said: neat. He never praised any louder." |
| REACT-BOUD01-2 | story · thoughtful | «Ключ к тайнику — дата встречи с доктором. Что ещё она здесь хранит?» | "The key to the hiding place is the date she met the doctor. What else does she keep in here?" |
| REACT-BOUD01-3 | after_errors · calm | «Цветы, граммы, дата. Я торопилась на каждом шаге.» | "Flowers, grams, a date. I rushed every step." |
| REACT-BOUD02-1 | clean · calm | «Балерина дотанцевала. Музыка — до конца.» | "The ballerina danced it through. The music — to the end." |
| REACT-BOUD02-2 | story · thoughtful | «Письмо доктора спрятано под музыкой. От кого она его прячет — от отца?» | "The doctor's letter hidden under the music. Who is she hiding it from — her father?" |
| REACT-BOUD02-3 | after_errors · smile | «Танцевать я так и не научилась. Даже чужими руками.» | "I never did learn to dance. Not even with someone else's arms." |
| REACT-BOUD03-1 | clean · thoughtful | «Две утечки разошлись по годам. Сверила — как столбцы.» | "The two leaks separate by year. Checked — like columns of figures." |
| REACT-BOUD03-2 | story · thoughtful | «Номер вместо имени, с 1927 года. Чей?» | "A number instead of a name, since 1927. Whose?" |
| REACT-BOUD03-3 | after_errors · calm | «Тридцатый год меня сбил. Переговоры — ещё не сделка.» | "The year 1930 threw me. Talks aren't a deal." |
| REACT-CASE04-1 | clean · calm | «Звонок, ворота, копии — всё легло на свои места.» | "The call, the gate, the copies — everything fell into place." |
| REACT-CASE04-2 | story · thoughtful | «Кто-то здесь, в доме. Кто сидит с нами за ужином?» | "Someone here, in the house. Who sits at supper with us?" |
| REACT-CASE04-3 | after_errors · calm | «Я снова поверила удобной версии. Бумаги, Клара.» | "I believed the convenient version again. Papers, Clara." |

`REACT-BOUD03-3` возможна только на С (1930 — только там). `REACT-CASE04-2` — без местоимения, чтобы не сужать круг (решение 75).

### 10.6. Подсказки «Мысли» (только навигация)

Тексты одни для Л и Н; на С кнопки нет. Без значений, порядка и способа; без «здесь» и «рядом». Где формулировка spec 8.3 давала способ, она заменена (13 п. 2).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-Z9-A1 | `G-35` | «У Иды под дверью свет.» | "There's light under Ida's door." | |
| HINT-NAV-NURS01-A1 | `NURS-01` | «Сундук с кубиками в детской.» | "The chest with the blocks in the nursery." | |
| HINT-NAV-NURS01-P1 | точно | «Детский рисунок на стене.» | "The child's drawing on the wall." | |
| HINT-NAV-NURS01-M-FRIEZE | роза не осмотрена | «Роза знаков — на стене детской.» | "The sign rose — on the nursery wall." | |
| HINT-NAV-NURS02-A1 | `NURS-02` | «Кукольный домик на столе у восточной стены.» | "The doll's house on the table by the east wall." | |
| HINT-NAV-NURS02-P1 | точно | «Парадная дверь домика.» | "The doll's house front door." | вместо «откуда открывается» |
| HINT-NAV-NURS02-M-MAP | карта не под рукой | «Карта дома — в блокноте.» | "The house map is in my notebook." | |
| HINT-NAV-NURS03-A1 | `G-37` | «Дверь в южной стене детской — у порога тоннель.» | "The door in the nursery's south wall — a tunnel at the threshold." | |
| HINT-NAV-NURS03-P1 | точно | «Железная дорога и коробка с рельсами.» | "The railway and the box of rails." | |
| HINT-NAV-BOUD01-A1 | `G-38` | «Секретер в будуаре.» | "The secretaire in the boudoir." | |
| HINT-NAV-BOUD01-P1 | этап 1 | «Инкрустация над ящиками.» | "The inlay above the drawers." | |
| HINT-NAV-BOUD01-P2 | этап 2 | «Ручки на столике секретера.» | "The pens on the secretaire's writing surface." | |
| HINT-NAV-BOUD01-P3 | этап 3 | «Что лежит в лотке.» | "What lies in the tray." | |
| HINT-NAV-BOUD01-M-NOTE | этап 3 | «Записка из оранжереи — в блокноте.» | "The note from the orangery is in my notebook." | |
| HINT-NAV-BOUD02-A1 | бонус | «Шкатулка на туалетном столике.» | "The box on the dressing table." | |
| HINT-NAV-BOUD02-P1 | точно | «Рисунки на крышке.» | "The pictures inside the lid." | |
| HINT-NAV-BOUD03-A1 | `G-39` | «Перечень из секретера — в блокноте.» | "The list from the secretaire is in my notebook." | без «Гримма» |
| HINT-NAV-BOUD03-P1 | точно | «Письма или счёт с номером.» | "The letters or the invoice with the number." | |
| HINT-NAV-CASE04-A1 | `G-40` | «Доска дела — в блокноте.» | "The case board is in my notebook." | |
| HINT-NAV-G41-A1 | `G-41` | «Внизу, в холле, Марта с лампой.» | "Downstairs in the hall — Martha with a lamp." | |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.lantern | сумка | Фонарь «летучая мышь» | Storm lantern | |
| item.lantern.desc | осмотр | Жестяной фонарь со стеклом. Ида дала свой, чтобы посветить в детской. | A tin lantern with a glass chimney. Ida lent me hers to light the nursery. | |
| item.feather5 | слот «Совиный путь» | Латунное перо: пятое | Brass feather: the fifth | как `item.feather2/4` |
| item.feather5.desc | осмотр | Пятое латунное перо Совиного пути. На нём волна. Лежало в сундуке с игрушками в детской. | The fifth brass feather of the Owl Path. A wave is cut into it. It lay in the toy chest in the nursery. | |
| room.nursery | подпись, карта | Детская | Nursery | |
| room.boudoir | подпись, карта | Будуар | Boudoir | |
| vp.VP-NURS-1 | точка | Детская | Nursery | |
| vp.VP-BOUD-1 | точка | Будуар | Boudoir | |
| exit.to_nursery | переход | В детскую | Into the nursery | |
| exit.to_boudoir | переход | В будуар | Into the boudoir | |
| exit.to_nursery_from_boud | переход | В детскую | Back to the nursery | |
| end.zone.LOC-NURSERY | «Не осмотрено:» | детская | the nursery | |
| end.zone.LOC-BOUDOIR | то же | будуар | the boudoir | |
| slice.09.title | заголовок зоны | Поздний вечер: детская и будуар | Late evening: the nursery and the boudoir | без «Ночи 2» — не раскрывать |
| pz.title.PZ-NURS-01 | экран | Кубики | The blocks | |
| pz.title.PZ-NURS-02 | экран | Кукольный домик | The doll's house | |
| pz.title.PZ-NURS-03 | экран | Заводной поезд | The clockwork train | |
| pz.title.PZ-BOUD-01 | экран | Секретер | The secretaire | |
| pz.title.PZ-BOUD-02 | экран | Шкатулка с балериной | The ballerina box | |
| pz.title.PZ-BOUD-03 | экран | Две утечки | Two leaks | |
| pz.title.PZ-CASE-04 | экран | Утечки с 1927 года | Leaks since 1927 | |
| cu.open.PZ-NURS-01 | кнопка | Крутить кубики | Turn the blocks | |
| cu.open.PZ-NURS-02 | то же | Открыть домик | Open the doll's house | |
| cu.open.PZ-NURS-03 | то же | Заняться дорогой | See to the railway | |
| cu.open.PZ-BOUD-01 | то же | Открыть секретер | Open the secretaire | |
| cu.open.PZ-BOUD-02 | то же | Открыть шкатулку | Open the box | |
| pz.nurs01.open | кнопка | Открыть | Open | |
| pz.nurs02.lift | кнопка | Поднять пол | Lift the floor | |
| pz.nurs02.walls | кнопка | Снять стенки | Lift off the walls | EN вместо "Take the back off": стенок несколько, а «задняя сторона» подсказывает способ |
| pz.nurs02.mark | кнопка | Нанести | Mark it | |
| pz.nurs03.wind | кнопка | Завести | Wind | |
| pz.boud01.release | кнопка | Отпустить лоток | Release the tray | этап 2; EN короче "Let the tray go" |
| pz.boud01.lock | кнопка | Открыть | Open | этап 3 |
| colour.feather | цвет знака, страница «Знаки» | зелёный | green | по образцу `colour.owl…moon` (зона 2) |
| colour.pendulum | то же | красный | red | |
| colour.star | то же | фиолетовый | violet | |
| colour.wave | то же | голубой | light blue | не путать с `colour.moon` «синий» / "blue" |
| compass.S | сторона света | юг | south | по образцу `compass.N…SE` (зона 2) |
| compass.SW | то же | юго-запад | south-west | |
| compass.W | то же | запад | west | |
| compass.NW | то же | северо-запад | north-west | |
| pz.boud02.dance | кнопка | Танцевать | Dance | |
| pz.boud02.face.front | положение | К Кларе | Facing me | |
| pz.boud02.face.right | положение | Вправо | Right | |
| pz.boud02.face.back | положение | Спиной | Back turned | |
| pz.boud02.face.left | положение | Влево | Left | |
| pz.boud02.arms.down | положение | Руки вниз | Arms down | |
| pz.boud02.arms.side | положение | Руки в стороны | Arms out | |
| pz.boud02.arms.up | положение | Руки вверх | Arms up | |
| topic.ver9.evening | тема Вероники | О фабрике | About the works | |
| UI-END9-01 | заголовок | Конец зоны 9 | End of zone 9 | |
| UI-END9-02 | подзаголовок | День третий, утро — следующая зона | Day three, morning — next zone | |
| UI-END9-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` — `stats_total` |
| UI-END9-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END9-05 | бонусы остались | Остались необязательные загадки. Ложиться спать? | Some optional puzzles are left. Go to bed? | `confirm_if_unsolved` |
| UI-END9-06 | кнопка | Спать | Go to bed | |
| UI-END9-07 | кнопка | Остаться | Stay | |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Замечание |
|---|---|---|
| `NURS-01` | цвета вагончиков — рисунок; цвет Волны — роза на стене (`DLG-NURS-005`, до проверки — `DLG-NURS-011`); цвета 1–7 — страница «Знаки»; муфта видна | ✓ |
| `NURS-02` | «спиной» — парадная дверь у стены (`DLG-NURS-020`); Л — таблички `doll.label.*`; ход/шкафчик — лесенка (`DLG-NURS-022/023`) | ✓ |
| `NURS-03` | форма пропусков и рельсов — картинка | ✓ |
| `BOUD-01` | лепестки — инкрустация; граммы — колпачки, на С ярлык футляра (`DLG-BOUD-011-H`); дата — записка `CONS-02` в блокноте, визитка «С.» и цветок; на Л — «Помните оранжерею» | ✓ дата — сюжет (решение 74.3) |
| `BOUD-02` | позы на крышке, круг от ключика | ✓ |
| `BOUD-03` | D — договор; A — сумма письма 1927 года или недостача счёта 1927 года; B, C — суммы писем или правило «через два года, в порядке перечня»; «один поставщик» — на Л и Н в перечне, на С в договоре; 1930 на С — только переговоры | ✓ обе ветки Ф-IV-1 |
| `CASE-04` | улики 5, 6, 7, 9 в блокноте; `CL-TWO-LEAKS` | ✓ см. 13 п. 4 |

### 12.1. Сюжет

- Вероника не знает о 1927 годе, Феликса и номер не называет; Клара называет фирму только через документы.
- Ни одна строка не называет Феликса, «секретаря» при номере; «ходы» звучат только как ходы в домике и в стенах дома, без «чьи».
- Ида, Марта, Клара — без предчувствия; в кадрах «Ночи 2» текста нет.
- Имя матери Вероники не звучит.
- Помолвка не названа: «с Сайласом» и письмо «выходите за меня» — бонус, строка эпилога.

---

## 13. Предложения правок spec v0.1 (сценарист spec не менял)

1. **`CL-VER-SALE` (8.2, 6.4):** в spec текст «Вероника продала „Гримму“ патент в 1931 году». По 11.2 п. 9 «Гримм» можно только в документах, `BOUD-03` и `CASE-04`, а карточка звучит и в «Людях». Заменено: «Вероника продала права на „Совиные часы“ за границей — в 1931 году» (0.1 п. 2: заграничные права = «часть патентов» библии). Поправить и в 6.4, и в 6.6 («патент» → «права на патент за границей»), и в библии 4.
2. **8.3, подсказки:**
   - `NURS-02` P «Посмотреть, откуда домик открывается» — это почти способ; заменено на «Парадная дверь домика»;
   - `BOUD-03` A «Перечень „Гримма“» — без названия фирмы: «Перечень из секретера — в блокноте»;
   - конец «Марта в холле» на Л/Н выдаётся, когда Марта уже там (`EV-NIGHT2-CALL`), — так и написано.
3. **1.2 и 5.4, визитка доктора.** В зоне 4 визитки нет — есть латунная табличка на саквояже «Д-р С. Корд» (`DLG-DOCR-004`). Карточка в лотке — новая вещь, текст `doc.boud.card` совпадает с табличкой. В 1.2 строку «Визитка „Д-р С. Корд“ (гостевая доктора), зона 4» поправить на «табличка саквояжа». На Л оборот визитки: «Помните оранжерею. С.» вместо «его записка» (кто бы писал «его» на чужой визитке?).
4. **6.7, вывод `nobody_came`:** «после 17:30 снаружи никто не входил» спорит с самой лентой — в 23:10 ворота открывали, и игрок вправе спросить «а если вошли тогда?». Звонок был в {telegram_time}, **раньше** отметки. Предлагаю: «до звонка снаружи никто не входил», ложная — «звонил кто-то, пришедший снаружи»; фраза абзаца 2 — «ворота открывали один раз, и уже после звонка». Это требует, чтобы в values `telegram_time` < времени отметки ворот (тест 22:40 < 23:10; в релизе окно 22:36…22:49 — тоже раньше). Добавить проверку в data_build. На Л — готовая строка `pz.case04.s.gate_easy`.
5. **6.6, распределение фактов по уровням:** Н — «лишний факт» в перечне: «Оплата копий — переводом, до востребования» (верно, решению не нужен). С — «один поставщик» вынесен в договор («Прежние копии получены нами от одного лица, к вам отношения не имеющего»), правило «через два года» — в перечне, суммы — в письмах или счёте: три документа. В 10.1 записать.
6. **Годы в документах — сюжет, текстом:** 1927, 1929, 1930, 1931, «июнь 1931». Это не values: в 10.1 `years` — только варианты в сетке. Spec 6.6 «суммы и годы — values» поправить на «суммы — values».
7. **Дата договора — июнь 1931:** нужна, чтобы фраза Вероники «впервые написала им год назад» (осень 1930) и обманка С «переговоры с 1930 года» сходились. Месяц нигде не участвует в загадке. Звонок Вероники в зоне 2 («встречу переносим», `DLG-HALL-004`) — о второй встрече с фирмой, не противоречит.
8. **7.1, Марта:** в spec «Ступайте спать, барышня». «Барышня» у Марты — это Ида; Клару она зовёт «госпожа Вест». В тексте — «госпожа Вест».
9. **7.1, Феликс** «у себя в крыле» — да; уточнить по 0.1 п. 6: комната южнее спальни Вероники, вход с лестницы крыла из восточного коридора. Ту же правку — в библию 5 и 7.4 (лок. 19, 22).
10. **Подписи комнат домика на Л** (`doll.label.*`): spec говорит «13 комнат × 4 стены». Я написала 10 табличек для снимаемой части первого этажа и погреба (без кабинетов и башни — крыло приклеено). ЛД — сверить список с каркасом домика и добавить недостающие.
11. **`DLG-NURS-011`** spec даёт до осмотра розы. Формулировка «знак, которого нет в моей таблице» верна, только если страница «Знаки» ещё не дополнена — так и есть по 3.2. Если игрок сначала осмотрел розу, звучит не 011, а 012.
12. **Новые ID и ключи:** `DLG-NURSDOOR-Z9-LANTERN`, `DLG-NURS-012/013/022/023/025/026/032`, `DLG-BOUD-011-H/014/015/020…022/040`, `DLG-VER9-001/010/011`, `DLG-CORD9-001/002`, `DLG-Z9-002`, `FB-*` по 10.4, ключи `doll.label.*`, `doc.boud.*`, `doc.nurs.*`, `pz.boud02.face/arms.*`, `fact.veronica.*`, `fact.ida.lantern`, `nb.margin.reg_number`. Ключи сверены с `slice-01…08-texts.md` — совпадений нет; `sign.wave`, `FB-CONF-RESET`, `exit.to_gallery` — переиспользованы.
13. **Программисту (sync):** зона 9 в `LATER_ZONES` (`first: "## 1. Вход"`, `end: "## 11. Строки интерфейса"`).
14. **UI-END9-02** — «День третий, утро»: следующая зона — утро дня 3 (акт V). Конец акта IV игроку не объявляется (акты — для команды).

---

## 14. Запрещённые слова — проверка сборки, зона 9 (расширение `slice-08-texts.md` 14)

Регулярные выражения — Python `re`, `IGNORECASE | UNICODE`. Область — игровые строки зоны 9 (RU/EN).

| # | RU | EN | Что ловит | Исключения |
|---|---|---|---|---|
| 1 | `смаз\w*` · `масл\w*` | `grease\w*` · `oil\w*` · `lubric\w*` | смазка до акта V | нет |
| 2 | `Феликс\w*` · `секретар\w*` | `Felix` · `secretar\w*` | имя и должность при утечках | нет: «секретер» и "secretaire" под шаблон не попадают |
| 3 | `23[:.]30` | `23[:.]30` · `11[:.]30\s*p\.?m` | возвращение Феликса | нет |
| 4 | `Хальд\w*` | `Hald\b` | звонок акта V | нет |
| 5 | `Гримм\w*` | `Grimm\w*` | улика 9 | только `doc.boud.contract*`, `doc.boud.list*` |
| 6 | `запр\w+\s+двер\w*` · `страшн\w*` · `случит\w*` · `укра\w*` · `кража` | `lock\s+(your\s+)?door` · `afraid` · `something\s+will` · `stol\w*` · `theft` | предчувствие и кража в зоне 9 | нет |
| 7 | `Элиз\w*` | `Eliza` | имя матери Вероники | нет |

### 14.1. Ложные срабатывания

- «секретер» / "secretaire" — мебель, не должность; правило 2 их не ловит (в них нет «секретар» / "secretar").
- «Что-нибудь случилось?» (`DLG-IDA9-001`) — вопрос Иды о стуке, не предчувствие: правило 6 ловит `случит\w*` (будущее время), «случилось» не попадает.
- «ходы» в `DLG-NURS-025`, `card.cl_dollhouse_map*` — разрешены в зоне 9 (spec 6.2: `CL-DOLLHOUSE-MAP`); запрещены только как чей-то путь.

### 14.2. Что сейчас в текстах зоны 9 (проверено вручную)

- «Гримм» — только в `doc.boud.contract` и `doc.boud.list.head`/`.close`.
- «Феликс», «секретарь», «смазка», «23:30», «Хальд», «Элиза» — нет.
- Предчувствий нет: Ида — фитиль; Марта — «как всегда»; Клара — «Спать, Клара».
