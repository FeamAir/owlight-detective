# Зона 6 «День 2 после обеда: комната Иды, шкаф чертежей, признание» — тексты RU/EN

Статус: **v0.1 (12.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-06-spec.md` **v0.1** и решению директора 60 (`docs/00-brief.md`). Механика, ID узлов и значения берутся из spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID перечислены в разделе 13.
Опоры:
- библия **v6.9**: 4 — Ида, Вельд; 6.1; 6.2 (22:00–23:00); 6.7 — F3; 7.3; 7.4 — локация 15; 13.6; 13.11;
- `docs/story/dialogue-style.md`;
- `slice-05-texts.md` v0.3 — формат, словарь, раздел 13 (запрещённые слова).

---

## 0. Правила файла

- **Формат** — как `slice-05-texts.md` 0.
  - Реплики: `ID | Контекст | RU | EN | Заметка`.
  - Строки интерфейса и документы: `Ключ | Где | RU | EN | Заметка`.
  - Символа `|` в текстах нет.
- **Числа.**
  - Значения загадок в текст не вписаны: годы автоматов (кроме 1901), разницы лет, граница мехов, ящик, знаки колец, листы на окне. Это подстановки `{param}` из `values` (`PZ-IDA-01.*`).
  - Пиктограмма ящика в записях — `{drawer_icon}`: картинка сетки 6 × 4 (класс A), из `answer`.
  - Сюжетные числа одни в test и release: «1901», «тридцать лет», «с десяти до одиннадцати», «час дня».
  - **RU, множественное число.** «через {gap} лет» верно для 5–20, 25–30 и т. п. Values `gap_*` должны требовать формы «лет» (test: 5 и 11 — верно). Проверку значения добавить в data_build (раздел 13, п. 2) или завести плюрал в движке.
- **Голос Клары.**
  - Наблюдение плюс вопрос.
  - Самолюбование — не чаще одной реплики из пяти на локацию, всегда с поправкой: комната Иды — `REACT-IDA01-1`, мастерская — `REACT-WORK05-1`. В библиотеке нет ни одной.
  - Версии — «карандашом».
- **Чего Клара не говорит в зоне 6:**
  - «Феликс», «ходы», «смазка», «23:30», «Гримм»;
  - «соавтор» (соавторство — доказательство, а не слово; слово скажет финал);
  - где Тарн. Ида тоже не знает.
- **Фамилия Иды и родство** — раздел 14.
  - До доски `CASE-03` нигде нет «Ида» в одной строке с «Вельд», «дед», «бабушка», «внучка».
  - Доска, итог доски и всё после `EV-IDA-CONF` — белый список.
  - Фамилию впервые произносит сама Ида, `DLG-IDAC-005`.
- **Подсказки** (раздел 10.4) — только навигация.
  - **Л** — сразу.
  - **Н** — по таймеру.
  - **С** — подсказок нет; цели без адреса (`*.hard`).
- **Программисту (sync):** в `sync_lines_from_spec.py` нужен раздел `TEXTS6` — тело реплик от «## 1. Вход» до «## 11. Строки интерфейса». Говорящие — `КЛАРА`, `МАРТА`, `ИДА` (уже есть).

### 0.1. Ответы на вопросы ЛД (spec 14.1); канон — библия v6.9

| # | Вопрос | Ответ |
|---|---|---|
| 1 | Письма в обрывках | **Да, как предложено, с уточнением.** Письма Иде писала бабушка, вдова Вельда **Берта** (имя новое, библия 4; подпись «Б.» / "B." одна в RU и EN). Писала, когда Ида в 1924 году уехала из дома учиться. Ида перечитывала их семь лет, и бумага распалась по сгибам. Шкатулка для шитья — бабушкина, подарок к отъезду: часть кусков Ида держит в ней. Клочки-обманки — черновик Иды, её неотправленное письмо Тарну («Господин Т… / …должна сказать вам… / …кто я»), порванное ею самой. Карандаш, клетчатая бумага. Фамилии и имени Иды в черновике нет |
| 2 | Каталог и ночь Иды | **Да.** В библии (4, «Мастерская»): «опись не сведена, кольца заперты кодом станка». Опись — это каталог Иды. Свести её она не успела (бросила таблицу), а без кода колец ящик всё равно не открыть |
| 3 | Калька Иды | Набросок анкерного спуска Оскар чертил дома, за кухонным столом, в 1900–1901 годах. Лист остался в семье, только с его меткой: сову друга он ставил лишь на общих листах в мастерской. В 1921 году, четырнадцатилетней, Ида сняла с наброска кальку — бабушка позволила. Оригинал у бабушки, калька с Идой с тех пор. Ей **около десяти лет**: пожелтела, потёрта по сгибам. Это опора `CL-IDA-TRACING-OLD` на С. В текстах год не называется: Клара видит только «старая» |
| 4 | Названия | Раздел 0.2. **Птица → «Щегол» / "The Goldfinch".** Ключ `bird` и сюжет («автомат по листу 1901 года») не меняются. Причина — правило рода: в RU все пять автоматов теперь мужского рода, и ни «собран/собрана», ни «последним/последней» ничего не подсказывают. Записи `f.*` — раздел 7.1: одна логическая форма в RU и EN, числа из values |
| 5 | Бирка Тарна | `doc.ida.tag` (7.1): «Привратник. Опишите каждую. А. Т.» и записи уровня ниже |
| 6 | Выцветшее фото | **Без улик** в комнате (`DLG-IDAR-040`). После признания, если игрок видел фото, Ида называет его одной строкой (`DLG-IDAC-021`): «Это он. Другой карточки у нас нет». Это и есть «фото Оскара Вельда» библии 7.4: лица на нём не разобрать |
| 7 | `DOC-PATH-003` | Раздел 7.3. Без имени Вельда и без способа |
| 8 | Признание | Раздел 6. Знал ли Тарн — Ида **не уверена** («иногда казалось — знает»). По канону (библия 4) он знал; узнаёт это Клара в Тихой камере, не здесь. Ночь — с десяти до одиннадцати, с фонарём, шкаф не открылся, ушла до дождя; никого не видела. Где Тарн — не знает, боялась, что пропал из-за неё. Последняя строка — `DLG-IDAC-022`: «Я хотела одного: чтобы рядом с его совой снова стоял дедов маятник». Про деньги «до востребования» Ида **не знает** (это эпилог Марты) |
| 9 | Остальные обитатели | Новых строк не нужно: загадкам они не нужны, а в зоне 5 у доктора и Юлиана уже есть строки дня 2 (`CORD-003`, `JULB-020`). Вероника у себя, Феликс за своей дверью — без касаний. Экономия текста и озвучки |
| 10 | Доска | Раздел 5. Резервная ложная фишка на Н и С — `chip.ida` («Ида») в пропуске `mark_b_whose`. Её отсекает `DOC-PATH-004`: печатку Тарн хранил «у доски друга», а метка стоит на листе 1901 года |
| 11 | Белый список | **Согласна**, и его надо расширить: доска решена — это уже вывод. В белый список ещё идут `card.cl_case03`, `nb.clue.cl_case03.*`, `LOGIC-CASE-03`, `REACT-CASE03-*`. Список — раздел 14.3 |
| 12 | Устаревшие строки библии | **Исправлено в v6.9.** 4: лоток Ида относит сама после признания (зона 7, предмета нет). 6.1: ключ с якорем — зона 7. Таблица актов: сарай (17) — акт IV. 7.2 П06 — акт IV. 7.4 локация 15 — состав комнаты |
| 13 | Фрагмент к «Ночи 2» | **Не противоречит.** В библии (7.3) сказано только «кража фрагмента», сцена — «галерея, комната Иды». Предлагаю для зоны 7: после `ARCH-03` (сверка с патентом) Ида просит оставить лист у неё на ночь, «побыть с дедом». Клара соглашается, а ночью лист крадут из её комнаты, и подозрение снова падает на Иду. Записано в библии 7.3 как **предложение**, канон — после spec зоны 7 |

### 0.2. Словарь зоны 6 (дополнение к `slice-05-texts.md` 0.2)

| Ключ | RU | EN | Заметка |
|---|---|---|---|
| `gatekeeper` | Привратник | the Doorman | = автомат-привратник зоны 5 (EN "doorman", `DLG-WORK-070`) |
| `musician` | Музыкант | the Musician | |
| `bird` | Щегол | the Goldfinch | автомат по листу 1901 года; сюжет |
| `scribe` | Писарь | the Scribe | |
| `ropewalker` | Канатоходец | the Tightrope Walker | только С |
| `cam` | кулачковый вал | camshaft | |
| `pin_cylinder` | штифтовый валик | pinned cylinder | |
| `escapement` | анкерный спуск | anchor escapement | сюжет: механизм листа 1901 года |
| `comb` | гребёнка | steel comb | |
| `bellows` | мехи | bellows | только С |
| — | калька | tracing | лист на просвет |
| — | фрагмент чертежа | blueprint fragment | две кальки на зажиме |
| — | световой стол | light table | как в зоне 5 |
| — | опись, каталог | inventory, catalogue | каталог — работа Иды |
| — | Берта, «Б.» | Bertha, 'B.' | бабушка Иды; имя звучит только после признания, в письмах — «Б.» |

### 0.3. Голос Иды в признании (дополнение к `slice-05-texts.md` 0.3)

| Ритм | Слова | Эмоция | Чего не делает |
|---|---|---|---|
| короткие фразы, но уже без «простите» через раз; паузы | «господин Тарн», «дед», «бабушка» (после имени) | усталость, без слёз; облегчение, что можно сказать | не обвиняет Тарна вслух; не оправдывается длинно; не говорит, где Тарн; не знает о деньгах |

EN: та же сухая вежливость, без сокращений ("I did not", "I could not").

---

## 1. Вход (`EV-ZONE6-ENTER`, холл, часы стоят на часе дня)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-AFTN-001 | холл, Марта у лестницы с ведром и ключами · МАРТА (neutral) | «Ну вот и пообедали. Хоть кто-то в этом доме ест вовремя.» | "Well, that's lunch done. At least someone in this house eats on time." | `clock_13` |
| DLG-AFTN-002 | МАРТА (neutral) | «Барышня Ида после обеда спустилась в библиотеку. Книги описывает.» | "Miss Ida went down to the library after lunch. Cataloguing the books." | `fact.ida.library` |
| DLG-AFTN-003 | МАРТА (neutral) | «А я наверх — убирать у неё. Пойдёте со мной — отопру.» | "And I'm off upstairs to do her room. Come with me and I'll unlock it." | |
| DLG-AFTN-004 | КЛАРА (calm) | «Пойду. Ничего не трону без нужды.» | "I'll come. I won't touch anything I don't need to." | |
| DLG-AFTN-005 | МАРТА (neutral), уходит наверх | «Я у её двери подожду. Только не мешкайте — вода стынет.» | "I'll wait at her door. Don't dawdle, mind — the water's getting cold." | → `G-20`; спрайт снимается под затемнением |
| DLG-IDADOOR-Z6 | дверь Иды до П25 · КЛАРА (мысли, calm) | «Заперто. Ида внизу, а ключ — у Марты.» | "Locked. Ida's downstairs, and Martha has the key." | |
| DLG-P25-001 | дверь Иды, Марта отпирает · МАРТА (neutral) | «Сейчас… Вот. Только бумаги её не перекладывайте — барышня аккуратная.» | "Just a moment… There. Only don't shift her papers about — she's a tidy one." | `GT-P25` |
| DLG-P25-002 | КЛАРА (calm) | «Посмотрю и положу как было.» | "I'll look and put things back as they were." | |

### 1.1. Марта в комнате Иды (`IDAMARTHA`, все темы необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDAM6-001 | MARTHA.ida_room · КЛАРА (calm) | «Ида не будет против, что я здесь?» | "Won't Ida mind my being here?" | |
| DLG-IDAM6-002 | MARTHA.ida_room · МАРТА (neutral) | «Она сама просила прибрать, пока её нет. Я пыль вытру, а вы смотрите, раз надо.» | "She asked me to tidy while she's out. I'll do the dusting, and you look, if you must." | |
| DLG-IDAM6-003 | MARTHA.tray (после осмотра лотка) · КЛАРА (calm) | «Лоток с шестернями — откуда он у неё?» | "The tray of gears — how does she come to have it?" | |
| DLG-IDAM6-004 | MARTHA.tray · МАРТА (neutral) | «Хозяин дал, в начале месяца. Сам нёс по лестнице, мне не доверил. "Пусть опишет каждую шестерёнку".» | "The master gave it her, early this month. Carried it up the stairs himself, wouldn't trust me with it. 'Let her describe every gear.'" | `fact.martha.tray` |
| DLG-IDAM6-005 | MARTHA.ida_who · КЛАРА (calm) | «Кто она, Марта? Откуда?» | "Who is she, Martha? Where's she from?" | |
| DLG-IDAM6-006 | MARTHA.ida_who · МАРТА (thoughtful) | «Приехала в сентябре. Хозяин сам позвал, письмом. Фамилию говорили раз, при знакомстве, — не запомнила. Барышня Ида, и всё.» | "She came in September. The master invited her himself, by letter. Her surname was said once, when she arrived — I didn't keep it. Miss Ida, and that's that." | запрет фамилии соблюдён (библия 4) |
| DLG-IDAM6-010 | первый выход Клары из комнаты · МАРТА (neutral) | «Я потом закончу. Дверь не запираю — барышня просила проветрить.» | "I'll finish later. I'm not locking the door — she asked for the room to be aired." | Марта уходит; дверь открыта до конца зоны |

---

## 2. Комната Иды (VP-IDA-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDAR-001 | первый вход · thoughtful | «Комната человека, который работает. Бумага, карточки, всё по местам. Своего — почти ничего.» | "The room of someone who works. Paper, cards, everything in its place. Almost nothing of her own." | |
| DLG-IDAR-010 | стол, первый осмотр · thoughtful | «Каталог Тарна: по карточке на каждый автомат, и в каждой чего-то нет. Сводную таблицу Ида начала — и бросила.» | "Tarn's catalogue: a card for every automaton, and something missing from each. Ida started a summary table — and abandoned it." | |
| DLG-IDAR-011 | экран `IDA-01`, первое открытие · calm | «Год, механизм, ящик — у каждого автомата. И где-то среди них — 1901-й.» | "Year, mechanism, drawer — for every automaton. And somewhere among them, 1901." | 1901 — сюжет |
| DLG-IDAR-012 | после `IDA-01` · thoughtful | «Щегол, 1901 год. Ида сидела над этим месяц — и не свела. А свела бы — без кода колец ящик всё равно не открыть.» | "The Goldfinch, 1901. Ida sat over this for a month and never finished it. And if she had — without the ring code, the drawer still wouldn't open." | → `G-21`; `Q-CABINET` — пометка |
| DLG-IDAR-020 | кармашек обложки · thoughtful | «Обрывки старых писем. А с ними — клочки другой бумаги.» | "Scraps of old letters. And mixed in with them — bits of a different paper." | |
| DLG-IDAR-021 | шкатулка для шитья (Н, С) · thoughtful | «Старая шкатулка для шитья. Среди ниток — ещё обрывки той же бумаги.» | "An old sewing box. Among the threads — more scraps of the same paper." | на Л шкатулка — только осмотр: `DLG-IDAR-021-E` |
| DLG-IDAR-021-E | шкатулка, Л · calm | «Старая шкатулка для шитья. Нитки, напёрсток. Бережно хранят.» | "An old sewing box. Threads, a thimble. Kept with care." | |
| DLG-IDAR-022 | после `IDA-02` · thoughtful | «Маятник в квадрате — "дедова метка". И брошь отдала та, кто писала. "Моей девочке".» | "A pendulum in a square — 'your grandfather's mark'. And the brooch was given by the one who wrote. 'My dear girl.'" | без имени Иды (14.2) |
| DLG-IDAR-023 | то же, если есть `CL-WELD-BROOCH` · thoughtful | «Тот же знак, что у Вельда на снимке 1901 года.» | "The same sign Veld wears in the 1901 photograph." | без имени Иды |
| DLG-IDAR-030 | окно, первый осмотр · thoughtful | «Кальки на стекле. На одной — колёса, рычаги, а в углу — маятник в квадрате.» | "Tracings on the glass. On one — wheels, levers, and in the corner a pendulum in a square." | опора возврата с фрагментом |
| DLG-IDAR-031 | окно, с фрагментом · calm | «На просвет — как на столе в мастерской.» | "Against the light — just like on the workshop table." | |
| DLG-IDAR-032 | после `IDA-03` · thoughtful | «Калька старая — и снята не со шкафа. Шкаф запирал код, а станок выдал его только сегодня.» | "The tracing is old — and it wasn't taken from the cabinet. The cabinet was locked by a code the machine gave out only today." | → `CL-IDA-TRACING-OLD` |
| DLG-IDAR-032-B | следом · thoughtful | «Значит, был другой лист. И давно.» | "So there was another sheet. Long ago." | → `G-22` |
| DLG-IDAR-040 | фото на тумбочке · calm | «Выцветший снимок: человек у верстака. Лица не разобрать.» | "A faded photograph: a man at a workbench. The face can't be made out." | без улик |
| DLG-IDAR-041 | тетрадь на тумбочке, Л и Н · calm | «Рабочая тетрадь. Мелкий почерк, всё по делу — ни слова о себе.» | "A working notebook. Small handwriting, all business — not a word about herself." | |
| DLG-IDAR-041-H | то же, С · thoughtful | «Рабочая тетрадь. Ни слова о себе — зато со слов Тарна кое-что к таблице.» | "A working notebook. Not a word about herself — but a few things for the table, in Tarn's words." | записи С появляются в списке `IDA-01` |
| DLG-IDAR-050 | лоток на комоде · surprised | «Вот где шестерни привратника. Разложены по гнёздам и описаны. На бирке — рука Тарна.» | "So this is where the doorman's gears went. Laid out in their slots and described. The tag is in Tarn's hand." | → `CL-GEAR-TRAY`, закрывает `Q-AUTOMATON` |
| DLG-IDAR-051 | после бирки · thoughtful | «Не украла — ей дали. Но описывала она, кажется, не только шестерни.» | "She didn't steal them — she was given them. But it seems gears weren't all she was describing." | |

---

## 3. Библиотека: Ида до доски (`IDALIB`, все темы необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDAL-001 | вход, Ида за столом · ИДА (guarded) | «Госпожа Вест. Простите, я работаю.» | "Miss West. Excuse me, I'm working." | |
| DLG-IDAL-010 | IDAL.catalogue · КЛАРА (calm) | «Что вы описываете?» | "What are you cataloguing?" | |
| DLG-IDAL-011 | IDAL.catalogue · ИДА (neutral) | «Книги. Потом автоматы. Господин Тарн просил — по карточке на каждый.» | "The books. Then the automata. Mr Tarn asked for a card for each one." | |
| DLG-IDAL-020 | IDAL.brooch (после `Q-IDA-BROOCH`) · КЛАРА (calm) | «Ваша брошь. Утром вы её прикрыли.» | "Your brooch. This morning you covered it." | |
| DLG-IDAL-021 | IDAL.brooch · ИДА (guarded) | «Это просто брошь. Простите.» | "It's just a brooch. I'm sorry." | |
| DLG-IDAL-030 | IDAL.workshop (после `WORK-05`) · КЛАРА (calm) | «Вы бывали в мастерской?» | "Have you been in the workshop?" | |
| DLG-IDAL-031 | IDAL.workshop · ИДА (guarded) | «С господином Тарном. Днём.» | "With Mr Tarn. In the daytime." | правда, но не вся |
| DLG-IDAL-032 | IDAL.workshop · КЛАРА (мысли, thoughtful) | «Похоже на правду. Только не на всю.» | "It sounds true. Just not the whole truth." | |

---

## 4. Мастерская (VP-WORK-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-WORK-100 | шкаф, первый приход с `CL-CABINET-DRAWER` · calm | «Тот ящик, что отмечен на сетке. Ряды — сверху, места — слева, как стою.» | "The drawer marked on the grid. Rows from the top, places from the left, as I stand." | без чисел: ящик — values |
| DLG-WORK-110 | ящик открыт · surprised | «Ящик поддался. Две кальки — и перо.» | "The drawer gives. Two tracings — and a feather." | «Взять» F3 + `DOC-PATH-003` |
| DLG-WORK-111 | перо F3 взято · thoughtful | «Перо третье — шестерня. Теперь все по порядку.» | "The third feather — a gear. Now they're all in order." | эхо `DLG-CHAP-032` |
| DLG-WORK-112 | кальки на экране шкафа · thoughtful | «По отдельности — обрывки. Главное, видно, только на просвет.» | "Apart, they're just scraps. What matters shows only against the light, it seems." | эхо `DOC-PATH-002` |
| DLG-WORK-120 | этап 3 решён · surprised | «Сова и маятник — рядом, на одном листе.» | "The owl and the pendulum — side by side, on one sheet." | «Взять» → `IT-BLUEPRINT-FRAG` |

---

## 5. Доска «Кто такая Ида» (`PZ-CASE-03`) и после неё

Белый список проверки фамилии (раздел 14.3). Фишки меток многоразовые. Пропуски строятся так, чтобы фишка стояла в именительном падеже, а род глагола ничего не подсказывал: «Чья метка: …», без «ставил/ставила».

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.case03.title | заголовок доски | Кто такая Ида | Who is Ida? | |
| pz.case03.report.title | заголовок отчёта | Отчёт для «Атласа». Ида и лист 1901 года | Report for Atlas. Ida and the 1901 sheet | |
| pz.case03.p1.title | абзац 1 | Чертёж из шкафа | The drawing from the cabinet | |
| pz.case03.p2.title | абзац 2 (Н, С) | Калька Иды | Ida's tracing | |
| pz.case03.p3.title | абзац 3 | Брошь | The brooch | |
| pz.case03.p4.title | итог | Вывод | Conclusion | |
| pz.case03.s.mark_a | абз. 1 | На чертеже из шкафа две метки. Первая — {gap}. | The drawing from the cabinet bears two marks. The first is {gap}. | верно `chip.owl_circle` |
| pz.case03.s.mark_a_whose | абз. 1 | Чья метка: {gap}. | Whose mark: {gap}. | верно `chip.tarn` |
| pz.case03.s.mark_b | абз. 1 | Вторая — {gap}. | The second is {gap}. | верно `chip.pendulum_square` |
| pz.case03.s.mark_b_whose | абз. 1 | Чья метка: {gap}. | Whose mark: {gap}. | верно `chip.weld` |
| pz.case03.s.tracing_match | абз. 2 | Калька на окне Иды и чертёж из шкафа — {gap}. | The tracing on Ida's window and the drawing from the cabinet are {gap}. | верно `chip.same_design` |
| pz.case03.s.tracing_from | абз. 2, только С | Калька Иды {gap}. | Ida's tracing {gap}. | верно `chip.old_family_copy` |
| pz.case03.s.brooch_mark | абз. 3 | На броши Иды — {gap}. | On Ida's brooch — {gap}. | верно `chip.pendulum_square` |
| pz.case03.s.brooch_proof | абз. 3 | Чей это знак, показывает {gap}. | Whose sign it is, {gap} shows. | верно — любая имеющаяся из `brooch_proof_any_of` |
| pz.case03.s.ida_is | итог | Значит, Ида — {gap}. | So Ida is {gap}. | верно `chip.weld_granddaughter` |
| pz.case03.s.verdict_after | итог, после верного | Лист 1901 года чертили двое. Остальное пусть скажет она сама. | Two people drew the 1901 sheet. Let her tell the rest herself. | |
| pz.case03.chip.owl_circle | метка, верная | сова в круге | an owl in a circle | = `mark.owl_circle` строчной |
| pz.case03.chip.pendulum_square | метка, верная (2 пропуска) | маятник в квадрате | a pendulum in a square | |
| pz.case03.chip.gear | метка, ложная | шестерня в круге | a gear in a circle | такой метки нет ни на чём |
| pz.case03.chip.key | метка, ложная (Н, С) | ключ в квадрате | a key in a square | |
| pz.case03.chip.tarn | человек, верная | Аврелий Тарн | Aurelius Tarn | перстень на снимке 1901, пластина двери мастерской |
| pz.case03.chip.weld | человек, верная | Оскар Вельд | Oscar Veld | печатка «у доски друга» (`DOC-PATH-004`) |
| pz.case03.chip.veronica | человек, ложная | Вероника | Veronica | её знак — не метка мастера |
| pz.case03.chip.julian | человек, ложная (С) | Юлиан | Julian | |
| pz.case03.chip.ida | человек, ложная (Н, С; резерв ЛД) | Ида | Ida | метка стоит на листе 1901 года, печатку Тарн хранил у доски друга |
| pz.case03.chip.same_design | вывод, верная | один и тот же механизм | one and the same mechanism | `CL-SAME-DESIGN` |
| pz.case03.chip.other_design | вывод, ложная | разные механизмы | two different mechanisms | |
| pz.case03.chip.old_family_copy | вывод, верная (С) | старая: её сняли давно, с другого листа | is old: it was traced long ago, from another sheet | `CL-IDA-TRACING-OLD` |
| pz.case03.chip.traced_in_workshop | вывод, ложная (С) | снята в мастерской, с этого листа | was traced in the workshop, from this sheet | шкаф был заперт кодом, выданным только сегодня |
| pz.case03.chip.cl_grandma | улика, верная | письма из каталога | the letters from the catalogue | если есть `CL-GRANDMA` |
| pz.case03.chip.cl_weld_brooch | улика, верная | снимок 1901 года в часовне | the 1901 photograph in the chapel | если есть `CL-WELD-BROOCH` |
| pz.case03.chip.cl_gear_tray | улика, ложная | лоток шестерён | the tray of gears | Тарн дал сам; о другом |
| pz.case03.chip.cl_card_slot | улика, ложная (Н, С) | пустое гнездо перфокарты | the empty punched-card slot | о ночи, не о броши |
| pz.case03.chip.weld_granddaughter | вывод, верная | внучка Оскара Вельда | Oscar Veld's granddaughter | |
| pz.case03.chip.tarn_family | вывод, ложная | родня Тарна | one of Tarn's family | Марта в первый день назвала всю семью |
| pz.case03.chip.hired_stranger | вывод, ложная (Н, С) | чужая, нанятая для каталога | a stranger hired for the catalogue | у чужой не было бы калек и броши с меткой |

Род в RU: все три вывода итога — женского рода («внучка», «родня», «чужая»), подсказки нет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CASE03-001 | после доски · КЛАРА (мысли, thoughtful) | «Надо поговорить с ней. Она в библиотеке.» | "I need to talk to her. She's in the library." | → `G-23` |

---

## 6. Признание Иды (`EV-IDA-CONF`, библиотека, без выбора)

Белый список с `DLG-IDAC-005`. Строки `010–012` — канон библии 13.6, текст не менять.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDAC-001 | Клара кладёт на стол фрагмент · КЛАРА (calm) | «Лист из шкафа Тарна. 1901 год.» | "A sheet from Tarn's cabinet. 1901." | |
| DLG-IDAC-002 | Ида смотрит на две метки · ИДА (guarded) | «Сова и маятник… рядом.» | "The owl and the pendulum… together." | |
| DLG-IDAC-003 | КЛАРА (calm) | «Маятник в квадрате — на вашей броши. И на кальке у вас на окне.» | "A pendulum in a square — on your brooch. And on the tracing in your window." | |
| DLG-IDAC-004 | ИДА (sad) | «Не надо дальше. Я скажу сама.» | "Don't go on. I'll say it myself." | |
| DLG-IDAC-005 | ИДА (sad) | «Меня зовут Ида Вельд. Оскар Вельд — мой дед.» | "My name is Ida Veld. Oscar Veld was my grandfather." | **первое звучание фамилии**; → `fact.ida.weld`, `people.ida.full` |
| DLG-IDAC-006 | КЛАРА (calm) | «Тарн знал, кто вы?» | "Did Tarn know who you were?" | |
| DLG-IDAC-007 | ИДА (thoughtful) | «Не знаю. Он сам позвал меня — описывать коллекцию. Иногда казалось, что знает.» | "I don't know. He invited me himself — to catalogue the collection. Sometimes it seemed he knew." | канон: знал (библия 4); Ида не уверена |
| DLG-IDAC-008 | ИДА (neutral) | «Днём он пускал меня в мастерскую. Знаки двери набирал при мне, не прятался. Я запомнила.» | "In the daytime he let me into the workshop. He set the door signs in front of me, without hiding them. I remembered." | |
| DLG-IDAC-009 | ИДА (sad) | «В ту ночь я пришла туда одна, с фонарём. С десяти до одиннадцати.» | "That night I went there alone, with a lantern. From ten until eleven." | → хроника `fact.night.ida_workshop` |
| DLG-IDAC-009-B | ИДА (sad) | «Искала чертежи деда. Шкаф без кода не открылся. Я ушла до дождя.» | "I was looking for my grandfather's drawings. Without the code the cabinet wouldn't open. I left before the rain." | |
| DLG-IDAC-010 | ИДА (neutral), кладёт перфокарту | «Перфокарту я взяла в мастерской той ночью. Вот она.» | "I took the punched card from the workshop that night. Here it is." | библия 13.6; → `IT-PUNCH-CARD`, закрывает `CL-CARD-SLOT` |
| DLG-IDAC-011 | ИДА (neutral), достаёт из сумки рукоять | «И это. Рукоять от фонографа в салоне.» | "And this. The crank from the phonograph in the music room." | библия 13.6; → `IT-PHONO-CRANK` |
| DLG-IDAC-012 | ИДА (sad) | «На валиках он говорит о деде. Я не хотела, чтобы их слушал кто-то ещё.» | "On the cylinders he talks about my grandfather. I didn't want anyone else to hear them." | библия 13.6 |
| DLG-IDAC-013 | КЛАРА (calm) | «Зачем вам перфокарта?» | "Why the punched card?" | |
| DLG-IDAC-014 | ИДА (thoughtful) | «Она стояла отдельно от других. Я подумала — вдруг там о деде. Прочесть её я не смогла.» | "It stood apart from the others. I thought it might be about my grandfather. I couldn't read it." | |
| DLG-IDAC-015 | КЛАРА (calm) | «А шестерни привратника?» | "And the doorman's gears?" | |
| DLG-IDAC-016 | ИДА (neutral) | «Лоток он дал мне сам — описать каждую. Я отнесу его в мастерскую. Сегодня же.» | "He gave me the tray himself — to describe every one. I'll take it back to the workshop. Today." | решение 60 п. 4; предмета нет |
| DLG-IDAC-017 | КЛАРА (calm) | «Где Тарн?» | "Where is Tarn?" | |
| DLG-IDAC-018 | ИДА (sad) | «Не знаю. Правда. Утром, когда его не стало, я подумала: из-за меня.» | "I don't know. Truly. That morning, when he was gone, I thought: because of me." | |
| DLG-IDAC-019 | КЛАРА (calm) | «Почему вы молчали?» | "Why did you keep quiet?" | |
| DLG-IDAC-020 | ИДА (guarded) | «Кто бы поверил? Чужая девушка с фонарём в мастерской — в ту самую ночь.» | "Who would have believed me? A stranger with a lantern in the workshop — on that very night." | |
| DLG-IDAC-021 | только если звучала `DLG-IDAR-040` · ИДА (sad) | «Снимок у меня на тумбочке — это он. Другой карточки у нас нет.» | "The photograph on my bedside table — that's him. It's the only one we have." | ответ 14.1 п. 6 |
| DLG-IDAC-022 | ИДА (thoughtful) | «Я хотела одного: чтобы рядом с его совой снова стоял дедов маятник.» | "I wanted only one thing: for my grandfather's pendulum to stand beside his owl again." | последняя строка Иды |
| DLG-IDAC-023 | КЛАРА (calm) | «Две метки на одном листе — это уже не слова. Это доказательство.» | "Two marks on one sheet — that's no longer just words. That's proof." | |
| DLG-IDAC-024 | ИДА (sad) | «Для кого? Деда нет уже тридцать лет.» | "Proof for whom? My grandfather has been gone thirty years." | вера Иды; не «умер» — финальный ролик библии (пожилой мужчина с рейсфедером) остаётся открытым |
| DLG-IDAC-025 | КЛАРА (мысли, thoughtful) | «Перфокарта — от "Полночи". А "Полночь" — в кабинете.» | "The punched card is Midnight's. And Midnight is in the study." | → `Q-PUNCH-CARD` |
| DLG-END6-001 | после сцены · КЛАРА (мысли, thoughtful) | «Два мастера — один чертёж. Тарн молчал об этом тридцать лет. А теперь кто-то не даёт ему договорить.» | "Two masters — one drawing. Tarn kept quiet about it for thirty years. And now someone won't let him finish." | → «Конец зоны 6» |

---

## 7. Документы и надписи (класс B — текстом; класс C — [LOC-IMG])

### 7.1. Каталог, бирка, тетрадь (класс B; записи `IDA-01`)

Каждая запись — одна строка в списке экрана `IDA-01` и одна строка в своём документе. Где лежит — по `PZ-IDA-01.<lvl>.facts` (6.1 spec). Названия автоматов — из словаря 0.2, в EN с артиклем внутри предложения.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.ida.cards.title | `DOC-IDA-CARDS` | Карточки каталога | The catalogue cards | |
| doc.ida.tag.title | `DOC-IDA-TAG` | Бирка на лотке | The tag on the tray | |
| doc.ida.tag | бирка рукой Тарна (B), шапка; ниже — записи уровня | Привратник. Опишите каждую.\nА. Т. | The Doorman. Describe every one.\nA. T. | «каждую» — шестерню |
| doc.ida.notebook.title | `DOC-IDA-NOTEBOOK` | Рабочая тетрадь | The working notebook | без имени и фамилии на обложке |
| doc.ida.notebook | тетрадь Иды (B), все уровни; на С ниже — записи | Книги: шкаф 1–11 описаны.\nАвтоматы — со слов г-на Т., по одному в день.\nСпросить про шкаф в мастерской. | Books: cases 1–11 done.\nAutomata — from Mr T.'s words, one a day.\nAsk about the cabinet in the workshop. | «шкаф 1–11» — шкафы библиотеки (зона 3), не значение загадки |
| f.card_musician | карточка, стол (Л Н С) | Музыкант: штифтовый валик. Ящик — {drawer_icon}. | The Musician: pinned cylinder. Drawer — {drawer_icon}. | `{drawer_icon}` — сетка из `answer` |
| f.card_gatekeeper | бирка (Н, С) | Привратник: кулачковый вал. | The Doorman: camshaft. | |
| f.card_gatekeeper_full | карточка, стол (Л) | Привратник: кулачковый вал, {year}. Ящик — {drawer_icon}. | The Doorman: camshaft, {year}. Drawer — {drawer_icon}. | `{year}` — из `answer` |
| f.gatekeeper_last | карточка, стол (Н) | Привратника Тарн собрал последним из всех. | Tarn built the Doorman last of all. | |
| f.gatekeeper_bottom | бирка (Н; лишняя) | Лист Привратника — в нижнем ряду. | The Doorman's sheet is in the bottom row. | |
| f.scribe_above_escapement | карточка (Л, Н) / тетрадь (С) | Ящик Писаря — прямо над ящиком автомата с анкерным спуском. | The Scribe's drawer is directly above the drawer of the automaton with the anchor escapement. | |
| f.scribe_after_bird | карточка (Л, Н) / тетрадь (С) | Писаря Тарн собрал через {gap_scribe_bird} лет после Щегла. | Tarn built the Scribe {gap_scribe_bird} years after the Goldfinch. | RU «лет» — правило 0 |
| f.bird_escapement | карточка, стол (Л; лишняя) | У Щегла — анкерный спуск. | The Goldfinch has an anchor escapement. | |
| f.bellows_before | карточка, стол (С) | Мехи Тарн ставил только в автоматы, собранные до {bellows_before} года. | Tarn only put bellows in automata built before {bellows_before}. | |
| f.bottom_pair | бирка (С) | Листы Канатоходца и Привратника — в нижнем ряду. Канатоходец — левее. | The Tightrope Walker's and the Doorman's sheets are in the bottom row. The Tightrope Walker's is further left. | |
| f.gate_after_musician | тетрадь (С) | Привратника Тарн собрал через {gap_gate_musician} лет после Музыканта. | Tarn built the Doorman {gap_gate_musician} years after the Musician. | |

Проверка формы RU/EN: каждая запись в обоих языках — одна и та же формула 11.2 п. 3 (`over`, `after_years`, `before_year`, `same_row_left`, `last`). Все автоматы в RU мужского рода, так что род глагола ничего не выдаёт. «Собранные» в `f.bellows_before` — множественное число.

### 7.2. Письма (класс C, [LOC-IMG]; `IDA-02`)

Кремовая бумага в линейку, выцветшие чернила, один почерк. Разрезы — по сгибам, не по границам слов. Знак маятника в квадрате — рисунок в тексте письма 1, одинаковый в RU и EN. Имён Иды и Оскара, фамилии и годов нет.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.ida.letters.title | `CL-GRANDMA`, `SNAP-IDA-LETTERS` | Письма из каталога | Letters from the catalogue | 13.2: без «Ида» |
| doc.ida.letter1.title | `DOC-IDA-LETTER-1` | Письмо первое | The first letter | |
| doc.ida.letter1 | письмо 1 | Моя девочка!\nБрошь, что я тебе отдала, носи и не прячь. Это дедова метка — [рисунок: маятник в квадрате]. Он ставил её на каждом своём листе, рядом с совой своего друга.\nУчись хорошо. Пиши.\nТвоя Б. | My dear girl,\nThe brooch I gave you — wear it, and don't hide it. It is your grandfather's mark — [drawing: a pendulum in a square]. He put it on every sheet he drew, beside his friend's owl.\nStudy well. Write to me.\nYour B. | «дедова метка» — опора `LOGIC-IDA-02` |
| doc.ida.letter2.title | `DOC-IDA-LETTER-2` | Письмо второе | The second letter | |
| doc.ida.letter2 | письмо 2 | Моя девочка!\nТы спрашиваешь про А. Т. Он обещал не оставить нас. Два года помогал, потом — ни строчки.\nА патент так и остался на одно имя.\nНе держи зла. Держи лучше карандаш.\nТвоя Б. | My dear girl,\nYou ask about A. T. He promised not to abandon us. For two years he helped, then — not a line.\nAnd the patent stayed in one name only.\nDon't hold a grudge. Hold a pencil instead.\nYour B. | «два года» — сходится с библией 6.1 («помогает нерегулярно, потом перестаёт»). «Держи карандаш» — эхо карандаша за ухом у Иды |
| doc.ida.draft | клочки-обманки (Н 1, С 2): карандаш, клетчатая бумага; видны обрывки фраз | Господин Т…\n…должна сказать вам…\n…кто я | Mr T…\n…must tell you…\n…who I am | черновик Иды Тарну; без имени и фамилии; не прилипает ни к одной рамке |

### 7.3. Мастерская: записка при F3 (класс C)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.path003.title | `DOC-PATH-003` | Записка при третьем пере | The note with the third feather | |
| doc.path003 | записка Тарна в ящике, под кальками | Перо третье. Оно лежит с листом, с которого всё началось, — 1901 год.\nЭтот лист чертили двое. Тридцать лет я делал вид, что один.\nА. Т. | The third feather. It lies with the sheet where it all began — 1901.\nTwo people drew this sheet. For thirty years I pretended it was one.\nA. T. | «вы» не нужно — обращения нет; без имени Вельда и без способа (как `DOC-PATH-004`) |

---

## 8. Блокнот

### 8.1. Карточки, вопросы, факты

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_gear_tray | `CL-GEAR-TRAY` | Шестерни привратника — у Иды; Тарн дал их сам | The doorman's gears are with Ida; Tarn gave them to her himself | |
| card.cl_cabinet_drawer | `CL-CABINET-DRAWER` | Лист 1901 года — Щегол; ящик — по таблице | The 1901 sheet — the Goldfinch; the drawer — from the table | |
| card.cl_grandma | `CL-GRANDMA` | Письма из каталога: брошь — «дедова метка»; А. Т. обещал не оставить семью | Letters from the catalogue: the brooch is 'your grandfather's mark'; A. T. promised not to abandon the family | без «Ида» (14.2) |
| card.cl_same_design | `CL-SAME-DESIGN` | Калька Иды и фрагмент из шкафа — один механизм, маятник в квадрате на месте | Ida's tracing and the cabinet fragment — one mechanism, the pendulum in a square in its place | «Вельд» не пишу: до доски — только знак |
| card.cl_ida_tracing_old | `CL-IDA-TRACING-OLD` | Калька Иды старая — снята не со шкафа | Ida's tracing is old — not taken from the cabinet | |
| card.cl_case03 | `CL-CASE03` | Ида — внучка Оскара Вельда; лист 1901 года чертили двое | Ida is Oscar Veld's granddaughter; two people drew the 1901 sheet | белый список |
| q.punch_card | `Q-PUNCH-CARD` | Что прочтёт «Полночь» с перфокарты? | What will Midnight read from the punched card? | после признания |
| q.cabinet3 | `Q-CABINET`, после `IDA-01` | Ящик известен. Код — с бланка станка | I know the drawer. The code is on the machine's card | пометка к `q.cabinet2` |
| fact.ida.library | «Люди → Ида», `AFTN-002` | После обеда — в библиотеке, «описывает книги» | After lunch — in the library, 'cataloguing the books' | |
| fact.martha.tray | «Люди → Марта», `IDAM6-004` | Лоток Тарн сам отнёс Иде в начале месяца | Tarn carried the tray up to Ida himself, early this month | |
| fact.ida.weld | «Люди → Ида», после `IDAC-005` | Внучка Оскара Вельда. Сказала сама | Oscar Veld's granddaughter. She said so herself | белый список |
| people.ida.full | «Люди», имя | Ида Вельд | Ida Veld | белый список; до признания — «Ида» |
| fact.night.ida_workshop | факт (время в тексте), после `IDAC-009` | 22:00–23:00, мастерская — Ида, с фонарём | 22:00–23:00, the workshop — Ida, with a lantern | |
| chron.2200.ida | хроника ночи, после `IDAC-009` (время ставит блокнот) | Ида — в мастерской, с фонарём | Ida in the workshop, with a lantern | белый список; EN-10 |
| nb.margin.feather3 | `DOC-PATH-003` | Перо третье. Теперь их четыре, и по порядку. Сколько всего — знает только Тарн. | Feather three. Now I have four, and in order. How many in all — only Tarn knows. | ряд к `nb.margin.feather4` |
| nb.margin.letters | `IDA-02` | «Не держи зла. Держи лучше карандаш». Карандаш у неё за ухом. | 'Don't hold a grudge. Hold a pencil instead.' She keeps a pencil behind her ear. | без «бабушка» в строке с «Ида» — проверено: «Ида» нет |
| nb.casepage.zone6 | страница дела, после `EV-IDA-CONF` | 16 октября, час дня. Лист 1901 года: сова Тарна и маятник Вельда рядом. Ида Вельд — внучка мастера. Отдала перфокарту и рукоять фонографа. | 16 October, one o'clock. The 1901 sheet: Tarn's owl and Veld's pendulum side by side. Ida Veld is the craftsman's granddaughter. She has handed over the punched card and the phonograph crank. | белый список (после признания) |
| snap.ida_table | `SNAP-IDA-TABLE` | Сводная таблица Иды | Ida's summary table | |
| snap.ida_letters | `SNAP-IDA-LETTERS` | Письма из каталога | Letters from the catalogue | |
| snap.blueprint | `SNAP-BLUEPRINT` | Лист 1901 года: две метки | The 1901 sheet: two marks | |
| snap.ida_tracing | `SNAP-IDA-TRACING` | Калька Иды на фрагменте | Ida's tracing over the fragment | |

### 8.2. Поля карточек (`.where` / `.seen` / `.thought`)

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_gear_tray.where | Комната Иды, комод | Ida's room, the chest of drawers |
| nb.clue.cl_gear_tray.seen | Лоток с шестернями, бирка рукой Тарна: «Опишите каждую». | A tray of gears, a tag in Tarn's hand: 'Describe every one.' |
| nb.clue.cl_gear_tray.thought | Не украдены — даны. Тогда кто ходил в мастерскую ночью? | Not stolen — given. Then who was in the workshop at night? |
| nb.clue.cl_cabinet_drawer.where | Комната Иды, сводная таблица каталога | Ida's room, the catalogue's summary table |
| nb.clue.cl_cabinet_drawer.seen | Щегол собран по листу 1901 года; его ящик отмечен на сетке. | The Goldfinch was built from the 1901 sheet; its drawer is marked on the grid. |
| nb.clue.cl_cabinet_drawer.thought | Код есть, ящик есть. В мастерскую. | I have the code and the drawer. To the workshop. |
| nb.clue.cl_grandma.where | Комната Иды, обложка каталога и шкатулка для шитья | Ida's room, the catalogue cover and the sewing box |
| nb.clue.cl_grandma.seen | Два старых письма, подпись «Б.». Брошь — «дедова метка». А. Т. обещал помогать — и перестал. | Two old letters, signed 'B.' The brooch is 'your grandfather's mark'. A. T. promised to help — and stopped. |
| nb.clue.cl_grandma.thought | Метка рядом с «совой друга». Чья сова — я знаю. | A mark beside 'his friend's owl'. I know whose owl that is. |
| nb.clue.cl_same_design.where | Комната Иды, окно | Ida's room, the window |
| nb.clue.cl_same_design.seen | Калька на окне легла на фрагмент из шкафа — контур и маятник в квадрате совпали. Совы на кальке нет. | The tracing on the window lies over the cabinet fragment — the outline and the pendulum in a square match. There's no owl on the tracing. |
| nb.clue.cl_same_design.thought | Один механизм. Только у неё — одна метка, а в шкафу — две. | One mechanism. Only hers has one mark, and the cabinet's has two. |
| nb.clue.cl_ida_tracing_old.where | Комната Иды, окно | Ida's room, the window |
| nb.clue.cl_ida_tracing_old.seen | Бумага пожелтела, потёрта по сгибам. Шкаф открылся только сегодня. | The paper has yellowed and worn at the folds. The cabinet opened only today. |
| nb.clue.cl_ida_tracing_old.thought | Значит, был другой лист. У кого? | So there was another sheet. Who had it? |
| nb.clue.cl_case03.where | Доска «Кто такая Ида» | The board 'Who is Ida?' |
| nb.clue.cl_case03.seen | Две метки на листе 1901 года. Калька, брошь, знак — всё ведёт к Вельду. | Two marks on the 1901 sheet. The tracing, the brooch, the sign — all lead to Veld. |
| nb.clue.cl_case03.thought | Ида — его внучка. Пусть скажет сама. | Ida is his granddaughter. Let her say it herself. |

`.thought` у `cl_grandma`: Клара знает, чья сова, по двери мастерской (зона 5), — без имени Тарна в карточке, чтобы не дать ответ доски.

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g20 | `G-20` | Комната Иды | Ida's room |
| goal.g20.where | Л, Н | Комната Иды: наверху, из галереи. Марта отопрёт | Ida's room: upstairs, off the gallery. Martha will unlock it |
| goal.g20.hard | С | Что в комнате у Иды? | What's in Ida's room? |
| goal.g21 | `G-21` | Шкаф чертежей | The plan cabinet |
| goal.g21.where | Л, Н | Шкаф чертежей — в мастерской | The plan cabinet — in the workshop |
| goal.g21.hard | С | Что лежит в ящике 1901 года? | What lies in the 1901 drawer? |
| goal.s19 | `S-19` | Письма из каталога | Letters from the catalogue |
| goal.s19.where | Л, Н | Письма из каталога — на столе в комнате Иды | Letters from the catalogue — on the desk in Ida's room |
| goal.s19.hard | С | Чья метка на броши? | Whose mark is on the brooch? |
| goal.g22 | `G-22` | Кто такая Ида | Who is Ida? |
| goal.g22.where | Л, Н | Кто такая Ида — доска в блокноте | Who is Ida? — the board in my notebook |
| goal.g22.hard | С | Кто такая Ида? | Who is Ida? |
| goal.g23 | `G-23` | Разговор с Идой | A talk with Ida |
| goal.g23.where | Л, Н | Разговор с Идой — она в библиотеке | A talk with Ida — she's in the library |
| goal.g23.hard | С | Пусть скажет сама | Let her say it herself |

Строки целей проверены на 13.2: в целях до доски нет «Вельд», «дед», «бабушка», «внучка».

---

## 10. «Почему», ошибки, реакции, подсказки

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-IDA-01 | `IDA-01`, Н и С | «Годы — по разнице, спуск — у того, кто под Писарем. Лист 1901 года — в ящике Щегла.» | "The years from the gaps, the escapement for whoever sits below the Scribe. The 1901 sheet is in the Goldfinch's drawer." | |
| LOGIC-IDA-01-E | `IDA-01`, Л | «Писарь позже Щегла, и его ящик — над спуском. Значит, 1901 — Щегол.» | "The Scribe came after the Goldfinch, and his drawer sits above the escapement. So 1901 is the Goldfinch." | |
| LOGIC-IDA-02 | `IDA-02` | «Пишет женщина, чей муж ставил на листах маятник в квадрате. Брошь с этим знаком она отдала "своей девочке".» | "The writer is a woman whose husband put a pendulum in a square on his sheets. She gave the brooch with that sign to 'her dear girl'." | без имени Иды |
| LOGIC-WORK-05 | `WORK-05`, Н и С | «Ящик — по точке на сетке, кольца — по бланку станка, кальки — пока обе метки не станут целыми.» | "The drawer from the dot on the grid, the rings from the machine's card, the tracings until both marks are whole." | |
| LOGIC-WORK-05-E | `WORK-05`, Л | «Ящик — по сетке, кольца — по бланку. А кальки встали сами — метки сошлись.» | "The drawer from the grid, the rings from the card. And the tracings settled by themselves — the marks came together." | |
| LOGIC-IDA-03 | `IDA-03` | «Контур совпал до самой метки: чертёж из шкафа и калька на окне — один механизм.» | "The outline matches right down to the mark: the cabinet drawing and the tracing on the window are one mechanism." | |
| LOGIC-CASE-03 | `CASE-03` | «На листе — метки двоих. Калька Иды совпала с ним, а брошь — метка Вельда. Ида — его внучка.» | "The sheet bears two men's marks. Ida's tracing matches it, and the brooch is Veld's mark. Ida is his granddaughter." | белый список |

### 10.2. Реакции на ошибку (`FB-*`)

Л — реплики ниже. Н и С — поведение вещи, пауза 3 → 6 → 10 с или «уверенность» (C.2). Счётчика нет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-IDA01-E | Л, подсвечена строка | «Эта строка не сходится.» | "This row doesn't add up." | |
| FB-IDA01-N | Н | «Верных строк: {n}.» | "Correct rows: {n}." | − уверенность |
| FB-IDA01-H | С | «Неверно.» | "Wrong." | − уверенность |
| FB-WORK05-E | Л, неверное кольцо | «Это кольцо не щёлкнуло.» | "That ring didn't click." | проверка по кольцу |
| FB-WORK05-DRAWER | Л, код верный, ящик не тот | «Кольца сели, а ящик не тот.» | "The rings have seated, but it's the wrong drawer." | `wrong_drawer_named` |
| FB-WORK05-CODE | Л, кольца неверны | «Кольца не сели.» | "The rings haven't seated." | |
| FB-WORK05-N | Н, С, любая ошибка | «Не поддаётся.» | "It won't give." | + пауза; причину не называет |
| FB-WORK05-SHEETS-N | этап 3, Н и С | «Зажим соскользнул. Не сходится.» | "The clip slips off. It doesn't line up." | + пауза |
| FB-IDA03-N | `IDA-03`, Н и С | «Не сходится.» | "It doesn't match." | + пауза |
| FB-IDA03-N2 | вариант | «Колесо легло, а метка — нет.» | "The wheel lines up, but the mark doesn't." | только если совпало большое колесо `wheel_decoy` (С) |
| FB-CASE03-E | Л, неверный пропуск | «Сюда это не ложится.» | "That doesn't fit here." | |
| FB-CASE03-N | Н, С, абзац | «Не сходится. Перечитаю абзац.» | "It doesn't hold together. I'll reread the paragraph." | − уверенность |

`FB-IDA03-N2` называет то, что игрок и так видит (колесо совпало), а не способ. Если ЛД сочтёт это подсказкой — оставить только `-N`.

### 10.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`. Самолюбование — `REACT-IDA01-1` (комната Иды) и `REACT-WORK05-1` (мастерская), с поправкой.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-IDA01-1 | clean · smile | «Таблица сошлась. Отец-счетовод был бы доволен. Хотя он бы управился быстрее.» | "The table adds up. My father the bookkeeper would be pleased. Though he'd have done it faster." |
| REACT-IDA01-2 | story · thoughtful | «Месяц работы — и брошено на середине. Ида боялась ответа?» | "A month's work — dropped halfway. Was Ida afraid of the answer?" |
| REACT-IDA01-3 | after_errors · calm | «Годы, валики, ящики — я путала всё по очереди. Зато теперь не перепутаю.» | "Years, cylinders, drawers — I mixed up each in turn. At least I won't again." |
| REACT-IDA02-1 | clean · calm | «Последний клочок лёг на сгиб. Письма целы.» | "The last scrap settles into its fold. The letters are whole." |
| REACT-IDA02-2 | story · thoughtful | «"Не держи зла". Кто-то всё же держит?» | "'Don't hold a grudge.' Is someone holding one all the same?" |
| REACT-IDA02-3 | after_errors · calm | «Я крутила каждый клочок, как ключ. Бумага терпеливее меня.» | "I turned every scrap like a key. Paper is more patient than I am." |
| REACT-WORK05-1 | clean · smile | «Ящик, кольца, кальки — и всё с первого раза. Ну, почти с первого.» | "Drawer, rings, tracings — all at the first go. Well, nearly the first." |
| REACT-WORK05-2 | story · thoughtful | «Две метки на одном листе. Тарн знал, что я до него дойду?» | "Two marks on one sheet. Did Tarn know I'd get this far?" |
| REACT-WORK05-3 | after_errors · calm | «Я крутила кальки, как карту без компаса. Сначала метки, Клара.» | "I turned those tracings like a map without a compass. Marks first, Clara." |
| REACT-IDA03-1 | clean · surprised | «Лист лёг на лист — ни щели. Один механизм.» | "Sheet over sheet — not a gap. One mechanism." |
| REACT-IDA03-2 | story · thoughtful | «У неё та же калька — только старая. Откуда у Иды лист, которого никто не видел?» | "She has the same tracing — only old. Where did Ida get a sheet no one had seen?" |
| REACT-IDA03-3 | after_errors · calm | «Я прикладывала не к тому листу. Глаза быстрее головы.» | "I kept laying it on the wrong sheet. My eyes are quicker than my head." |
| REACT-CASE03-1 | clean · thoughtful | «Сошлось. Ида — внучка Вельда.» | "It holds. Ida is Veld's granddaughter." |
| REACT-CASE03-2 | story · thoughtful | «Внучка компаньона — в доме, где тридцать лет молчали о деде. Тарн это и задумал?» | "His partner's granddaughter — in a house that kept quiet about him for thirty years. Was this what Tarn intended?" |
| REACT-CASE03-3 | after_errors · calm | «Я долго не верила собственному отчёту. Теперь верю.» | "I took a long time to believe my own report. Now I do." |

`REACT-CASE03-*` — белый список (раздел 14.3).

### 10.4. Подсказки «Мысли» (только навигация)

Тексты одни для Л и Н; на С кнопки нет. Без значений, порядка и способа; без «здесь» и «рядом».

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-G20-A1 | `G-20` | «Марта поднялась наверх, к комнате Иды.» | "Martha has gone upstairs, to Ida's room." | |
| HINT-NAV-IDA01-A1 | `IDA-01`, область | «Каталог Иды — у неё на столе.» | "Ida's catalogue is on her desk." | |
| HINT-NAV-IDA01-P1 | точно | «Таблица брошена на середине. Записи — на карточках.» | "The table was dropped halfway. The entries are on the cards." | |
| HINT-NAV-IDA01-M-FACTS | Н (С — нет): прочитаны не все записи | «Не всё записано в каталоге. У Иды в комнате есть и другие записи.» | "Not everything is in the catalogue. There are other notes in Ida's room." | |
| HINT-NAV-IDA02-A1 | `S-19`, область | «В обложке каталога — старые письма.» | "There are old letters in the catalogue's cover." | |
| HINT-NAV-IDA02-P1 | точно | «Края рваные, бумага разная.» | "Torn edges, different papers." | |
| HINT-NAV-IDA02-M-SEWING | Н: шкатулка не осмотрена | «Кусков не хватает. У Иды есть старая шкатулка.» | "Pieces are missing. Ida has an old box." | |
| HINT-NAV-WORK05-A1 | `G-21`, область | «Шкаф чертежей — в мастерской.» | "The plan cabinet is in the workshop." | |
| HINT-NAV-WORK05-P1 | точно | «Ящик — по таблице Иды, кольца — по бланку станка.» | "The drawer from Ida's table, the rings from the machine's card." | называет оба источника (spec 13.1) |
| HINT-NAV-WORK05-M-DRAWER | нет `CL-CABINET-DRAWER` | «Сначала понять, какой ящик.» | "First work out which drawer." | |
| HINT-NAV-WORK05-S3-A1 | этап 3, область | «Световой стол в мастерской.» | "The light table in the workshop." | |
| HINT-NAV-WORK05-S3-P1 | этап 3, точно | «Две кальки, и обе метки разрезаны.» | "Two tracings, and both marks are cut in half." | |
| HINT-NAV-IDA03-A1 | `IDA-03`, область | «Калька на окне Иды.» | "The tracing in Ida's window." | |
| HINT-NAV-IDA03-P1 | точно | «Фрагмент — на просвет, к её листу.» | "The fragment — against the light, over her sheet." | |
| HINT-NAV-IDA03-M-FRAG | нет `IT-BLUEPRINT-FRAG` | «Нужен лист из шкафа.» | "I need the sheet from the cabinet." | |
| HINT-NAV-CASE03-A1 | `G-22` | «Доска — в блокноте.» | "The board is in my notebook." | |
| HINT-NAV-CASE03-M-BROOCH | нет ни `CL-GRANDMA`, ни `CL-WELD-BROOCH` | «Чей знак на броши? Об этом — письма в каталоге или доска в часовне.» | "Whose sign is on the brooch? The letters in the catalogue can tell, or the plaque in the chapel." | обе ветки Ф-III-1; без родства |
| HINT-NAV-G23-A1 | `G-23` | «Ида в библиотеке.» | "Ida is in the library." | |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.feather3 | сумка, слот «Совиный путь» | Латунное перо: третье | Brass feather: the third | как `item.feather2/4` |
| item.feather3.desc | осмотр | Третье латунное перо Совиного пути. На нём шестерня. Лежало в шкафу чертежей, под листом 1901 года. | The third brass feather of the Owl Path. A gear is cut into it. It lay in the plan cabinet, under the 1901 sheet. | |
| item.blueprint_frag | сумка | Фрагмент чертежа 1901 года | Fragment of the 1901 drawing | |
| item.blueprint_frag.desc | осмотр | Две кальки на латунном зажиме. Колёса анкерного спуска, а рядом — сова в круге и маятник в квадрате. | Two tracings in a brass clip. The wheels of an anchor escapement, and side by side — an owl in a circle and a pendulum in a square. | |
| item.punch_card | сумка | Перфокарта | Punched card | |
| item.punch_card.desc | осмотр | Плотная карта с рядами пробитых отверстий. Из стойки «Полночи» в мастерской. Отдала Ида. | A stiff card with rows of punched holes. From Midnight's rack in the workshop. Ida handed it over. | |
| item.phono_crank | сумка | Рукоять фонографа | Phonograph crank | |
| item.phono_crank.desc | осмотр | Латунная рукоять с деревянной ручкой. От фонографа в музыкальном салоне. Отдала Ида. | A brass crank with a wooden handle. From the phonograph in the music room. Ida handed it over. | |
| room.ida | подпись комнаты, карта | Комната Иды | Ida's room | |
| vp.VP-IDA-1 | точка | Комната Иды | Ida's room | |
| loc.ida | карта | Комната Иды | Ida's room | = `room.ida` |
| exit.to_ida | переход из галереи | В комнату Иды | Into Ida's room | |
| exit.to_gallery | переход | В галерею | Out to the gallery | если ключа ещё нет |
| end.zone.LOC-IDA | «Не осмотрено:» | комната Иды | Ida's room | |
| slice.06.title | заголовок зоны | После обеда: комната Иды | After lunch: Ida's room | |
| pz.title.PZ-IDA-01 | экран | Рабочий каталог | The working catalogue | |
| pz.title.PZ-IDA-02 | экран | Письма из каталога | Letters from the catalogue | spec 6.2: «Письма в каталоге»; беру формулировку карточки 8.2, одна на всё |
| pz.title.PZ-WORK-05 | экран | Шкаф чертежей | The plan cabinet | |
| pz.title.PZ-WORK-05-S3 | экран этапа 3 | Световой стол | The light table | |
| pz.title.PZ-IDA-03 | экран | Калька на окне | The tracing in the window | для игрока; ID и смысл spec («на фрагменте») те же |
| pz.title.PZ-CASE-03 | экран | Кто такая Ида | Who is Ida? | |
| cu.open.PZ-IDA-01 | кнопка крупного плана | Заполнить таблицу | Fill in the table | |
| cu.open.PZ-IDA-02 | то же | Сложить письма | Piece the letters together | |
| cu.open.PZ-WORK-05 | то же | К шкафу | To the cabinet | |
| cu.open.PZ-WORK-05-S3 | то же | К световому столу | To the light table | |
| cu.open.PZ-IDA-03 | то же | Приложить фрагмент | Lay the fragment over it | |
| pz.ida01.col.automaton | столбец | Автомат | Automaton | |
| pz.ida01.col.year | столбец | Год | Year | |
| pz.ida01.col.mech | столбец | Механизм | Mechanism | |
| pz.ida01.col.drawer | столбец | Ящик | Drawer | |
| pz.ida01.row.gatekeeper | подпись строки таблицы | Привратник | Doorman | без артикля: узкая колонка (QA зоны 6 r1 Б-2); полоски и записи — `auto.*` |
| pz.ida01.row.musician | то же | Музыкант | Musician | |
| pz.ida01.row.bird | то же | Щегол | Goldfinch | |
| pz.ida01.row.scribe | то же | Писарь | Scribe | |
| pz.ida01.row.ropewalker | то же | Канатоходец | Tightrope walker | |
| pz.ida01.facts | заголовок списка | Записи | Notes | |
| pz.ida01.facts_count | счётчик | Прочитано записей: {n} | Notes read: {n} | spec 13.1 |
| pz.ida01.fix | кнопка | Закрепить | Fix in place | как `GAL-01` |
| pz.work05.open | рычаг | Открыть | Open | |
| pz.work05.clip | кнопка | Скрепить | Clip together | Н, С |
| pz.ida03.check | кнопка | Сверить | Compare | Н, С |
| pz.common.rotate | кнопка | Повернуть | Rotate | |
| pz.common.flip | кнопка | Перевернуть | Flip over | |
| auto.gatekeeper | полоска / строка | Привратник | The Doorman | словарь 0.2 |
| auto.musician | то же | Музыкант | The Musician | |
| auto.bird | то же | Щегол | The Goldfinch | |
| auto.scribe | то же | Писарь | The Scribe | |
| auto.ropewalker | то же | Канатоходец | The Tightrope Walker | С; если не влезет — "Ropewalker" |
| mech.cam | полоска | кулачковый вал | camshaft | рядом пиктограмма (класс A) |
| mech.pin_cylinder | то же | штифтовый валик | pinned cylinder | |
| mech.escapement | то же | анкерный спуск | anchor escapement | |
| mech.comb | то же | гребёнка | steel comb | |
| mech.bellows | то же | мехи | bellows | |
| topic.martha.ida_room | тема | Комната Иды | Ida's room | |
| topic.martha.tray | тема | Лоток | The tray | |
| topic.martha.ida_who | тема | Кто она? | Who is she? | |
| topic.ida.catalogue | тема | Каталог | The catalogue | |
| topic.ida.brooch | тема | Брошь | The brooch | |
| topic.ida.workshop | тема | Мастерская | The workshop | |
| UI-END6-01 | заголовок | Конец зоны 6 | End of zone 6 | |
| UI-END6-02 | подзаголовок | День второй, вечер — следующая зона | Day two, evening — next zone | |
| UI-END6-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` — values `stats_total` |
| UI-END6-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |

---

## 12. Проверка честности и единственности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Единственность | Замечание |
|---|---|---|---|
| `IDA-01` Л | 5 записей на карточках стола | Писарь = Щегол + gap → Щегол 1901, Писарь 1906; Писарь над спуском → спуск у Щегла; из (2,5) и (3,5) над другим только (2,5) → ✓ 1 | |
| `IDA-01` Н | 4 записи на столе, 2 на бирке; лоток на комоде — активное касание | Привратник последний → 1924; разница 5 только у 1901/1906 → Щегол 1901, Писарь 1906, Музыкант 1913; спуск — не у Писаря → Щегол; под (2,5) есть (3,5), под (3,5) и (4,4) ящиков каталога нет → Писарь (2,5), Щегол (3,5) → ✓ 1. Лишняя — «нижний ряд» | проверила вручную на test; release — решатель data_build |
| `IDA-01` С | стол 2, бирка 2, тетрадь 3 | Привратник = Музыкант + 11 → только 1913→1924; Писарь = Щегол + 5 из остатка → 1901→1906; мехи до 1900 → у Канатоходца, 1898 (1930 лишний); нижний ряд, Канатоходец левее → (4,1), Привратник (4,4); Писарь прямо над Щеглом → (2,5)/(3,5), (3,2) лишний → ✓ 1, лишних записей нет | |
| `IDA-02` | обрывки в кармашке и шкатулке; края, бумага | у каждого куска одно место; обманки — клетчатая бумага, карандаш | ✓ (картинка — тестировщик) |
| `WORK-05` | `SNAP-IDA-TABLE` (ящик), бланк станка (код), метки на кальках | ящик — один по `answer_drawer`; код — один; кальки — обе метки целые только в `target` | ✓; на С ложное совпадение крестиков отсекается метками |
| `IDA-03` | калька на окне (`DLG-IDAR-030` называет метку), фрагмент | контур и метка совпадают только на `grandfather` в `target` | ✓ |
| `CASE-03` | сова в круге — пластина двери и перстень (зоны 2, 5); маятник в квадрате — печатка у доски друга (`DOC-PATH-004`), снимок (`CHAP-04`) или письма; брошь — `EV-IDA-MAZE`; калька — `IDA-03`; «старая» — `DLG-IDAR-032`; семья Тарна — Марта в первый день | каждый пропуск — одна верная фишка; `brooch_proof` — любая имеющаяся | ✓; почему не «дочь» — такой фишки нет: на ветке `CHAP-04` «дед» нигде не написан, вывод «внучка» опирается на отсев «родни Тарна» и «чужой». На ветке писем «дедова метка» даёт его прямо |

Сюжет:
- никто не называет Феликса, ходы, смазку, 23:30;
- Ида не знает, где Тарн, и не знает о деньгах «до востребования»;
- «соавтор» не звучит; «чертили двое» — да;
- Вельд нигде не назван «мёртвым» или «живым»: Ида говорит «деда нет тридцать лет», письма — «дедова метка». Финальный ролик остаётся открытым;
- ночь Иды совпадает с библией 6.2: 22:00–23:00, фонарь, знаки двери, перфокарта, шкаф не открылся, ушла до дождя (23:15).

---

## 13. Вопросы левел-дизайнеру (spec v0.1 не менял)

1. **Птица → Щегол** (0.1 п. 4). Ключ `bird` тот же. В spec 6.1, 9.2 (`DLG-IDAR-012`) и 10.1 «Птица» — рабочее имя; прошу заменить, чтобы не разошлось с текстами.
2. **Множественное число в RU.** «через {gap} лет» верно только для значений с формой «лет». Прошу в 11.2 п. 9 добавить проверку: `gap_*` ∈ {5…20, 25…30, …} — или движок плюрала (тогда перепишу записи).
3. **Название `IDA-02` для игрока.** В spec 3.1 — «Письма в каталоге», в 6.2 и 8.2 — «Письма из каталога». Беру одно: **«Письма из каталога» / "Letters from the catalogue"** (карточка, документ, экран, цель). Прошу выровнять 3.1.
4. **Белый список шире, чем в 11.2 п. 8**: доска уже вывод. Добавить `card.cl_case03`, `nb.clue.cl_case03.*`, `LOGIC-CASE-03`, `REACT-CASE03-*` (раздел 14.3).
5. **Резервная ложная фишка** `chip.ida` в `mark_b_whose` (Н, С): в 6.5 добавить её в столбец «Ложные» (Н 9 = Л 4 + 5, как и было).
6. **`FB-IDA03-N2`** (С, совпало только колесо `wheel_decoy`) — по желанию. Если это подсказка, оставить одну `FB-IDA03-N`.
7. **`DLG-IDAR-021-E`, `DLG-IDAR-041-H`, `DLG-IDAR-032-B`, `DLG-IDAC-009-B`** — новые ID-варианты (Л-шкатулка без обрывков, С-тетрадь с записями, разбивка длинных реплик).
8. **`DLG-IDAC-021`** — условная (если звучала `DLG-IDAR-040`). Прошу условие в 11.1 `events`.
9. **Новые ID и ключи**:
   - реплики `DLG-IDAM6-001…006`, `DLG-IDAL-001…032`;
   - строки `pz.ida01.col.*`, `pz.ida01.facts_count`, `auto.*`, `mech.*`, `doc.ida.draft`, `q.cabinet3`, `fact.martha.tray`, `nb.margin.letters`, `nb.margin.feather3`, `item.feather3`, `pz.title.PZ-WORK-05-S3`, `cu.open.PZ-WORK-05-S3`, `HINT-NAV-WORK05-S3-*`, `HINT-NAV-G20-A1`, `HINT-NAV-G23-A1`, `FB-IDA01-H`, `FB-WORK05-E`, `FB-CASE03-E`.
10. **Фрагмент к «Ночи 2»** (0.1 п. 13) — предложение передачи Иде после `ARCH-03` записано в библии 7.3 как предложение. Нужен ответ в spec зоны 7.
11. **`exit.to_gallery`** — проверить, нет ли уже такого ключа с зоны 3 (тогда мой не нужен).

---

## 14. Запрещённые слова — проверка сборки, зона 6 (расширение `slice-05-texts.md` 13)

### 14.1. Область

Правила `slice-05-texts.md` 13.1 и 13.2 применяются ко **всем строкам зон 1–6**, доступным до `EV-IDA-CONF`: реплики RU/EN, `ui/*.yaml`, документы (`DOC-IDA-*`, `DOC-PATH-003`), карточки и их поля, цели, «Люди», подсказки. Столбцы «Контекст» и «Заметка» не проверяются.

### 14.2. Что добавить к правилам

| # | Правило | RU | EN |
|---|---|---|---|
| 1 | 13.2 «А и Б в одной строке» — **без изменений**, но проверка по полю, не по карточке (как `slice-05-texts.md` 13.4) | — | — |
| 2 | Письма: ни имени Иды, ни фамилии | в `doc.ida.letter*`, `doc.ida.draft` запрещены `\bИд(а|ы|е|у|ой)\b`, `Вельд\w*`, `Оскар\w*` | `\bIda\b`, `Veld\w*`, `Oscar\w*` |
| 3 | Берта до признания | `Берт\w*` — только в строках после `EV-IDA-CONF` (сейчас нигде) | `Berth\w*` |
| 4 | Значения `gap_*` для RU | число должно требовать «лет»: `n % 100 ∈ 11–19` или `n % 10 ∈ {0, 5–9}` | — |

### 14.3. Белый список (исключения; фамилия и родство разрешены)

| Ключ / ID | Почему |
|---|---|
| `pz.case03.*` (все строки доски, включая фишки) | доска — это и есть вывод |
| `card.cl_case03`, `nb.clue.cl_case03.where/.seen/.thought` | итог доски |
| `LOGIC-CASE-03` | «почему» доски |
| `REACT-CASE03-1`, `-2`, `-3` | реакции после доски |
| `DLG-IDAC-001…025` (вся сцена; фамилия впервые — `-005`) | признание |
| `DLG-END6-001`, `UI-END6-*` | после признания |
| `fact.ida.weld`, `people.ida.full`, `fact.night.ida_workshop`, `nb.casepage.zone6` | открываются с `EV-IDA-CONF` |
| `item.punch_card.desc`, `item.phono_crank.desc` | выдаются в сцене (фамилии в них нет, на будущее) |

### 14.4. Что сейчас в текстах зоны 6 (проверено вручную)

- «Ида» рядом с «дед/бабушка/внучка/Вельд» вне белого списка: **нет**.
  - `DLG-IDAR-022` («дедова метка») — без имени Иды.
  - `card.cl_grandma` — без имени Иды.
  - `nb.clue.cl_grandma.*` — поля `.where` («Комната Иды…») и `.seen` («дедова метка») **разные**. При проверке по полю нарушения нет; при проверке по карточке целиком `.where` надо сменить на «Обложка каталога и шкатулка для шитья».
- `card.cl_same_design` — «Ида» без «Вельд» (знак назван, фамилия нет).
- `goal.*`, `HINT-*` — чисто.
- Фамилия «Вельд» вне белого списка: `DLG-IDAR-023` («у Вельда на снимке»), `LOGIC-IDA-*` — нет, `pz.case03.*` — белый список. В `DLG-IDAR-023` имени Иды нет.
