# Зона 8 «Вечер дня 2: „Полночь“, кабинет секретаря, музыкальный салон» — тексты RU/EN

Статус: **v0.1.1 (18.12.2026) — по вопросам программиста:** `goal.g32.hard` без названия комнаты; время записи счётчика — `{meter_time}` (`card.cl_phone_night`, `pz.sec03.row4`, `nb.clue.cl_phone_night.seen`); `nb.margin.letters` → `nb.margin.safe_letters` (ключ занят зоной 6). **v0.1 (18.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-08-spec.md` **v0.1** и решению директора 71 (`docs/00-brief.md`). Механика, ID узлов и значения берутся из spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID и предложения правок spec — раздел 13.
Опоры:
- библия **v7.0**: 4 — Феликс, Вероника, Тарн (портрет, год рождения Вероники), Ида; 6.2 — 21:00 счётчик, 22:35–22:40 телеграмма «ТФ»; 6.4 — улики 5, 6, 9; 7.2 — П17, П26, П27, П28; 7.4 — локации 8, 20, 22; 7.5 — LL-3, LL-4; 9.2, 9.3; 13.12;
- `docs/story/dialogue-style.md`;
- `slice-07-texts.md` v0.2.1 — формат, словарь; `slice-02-texts.md` 4.3 — голос Феликса; `slice-04-texts.md` 0.3 — голос доктора; `slice-03-texts.md` — справочник телеграфа (`DLG-LIB-008`), дверь детской.

---

## 0. Правила файла

- **Формат** — как `slice-07-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`; RU в «ёлочках», EN в "прямых"; внутри RU цитата в "прямых", внутри EN — в 'одинарных'. Документы и интерфейс: `Ключ | Где | RU | EN | Заметка`, без кавычек, перевод строки — `\n`. Символа `|` в текстах нет.
- **Числа.** Значения загадок в текст не вписаны — подстановки `{param}` из `values`:
  - время телеграммы, номер абонента, показание счётчика, часы окна телеграфа;
  - день и время обманки на копирке (`{decoy_day}`, `{decoy_time}`);
  - регистрационный номер Феликса и суммы писем;
  - метка скорости валика;
  - порядок шкатулок (`{song_order}` — собирается из ключей `box.*`, раздел 6.6).

  Имена подстановок — только строчные латинские буквы и `_`, **без цифр**: так их видит `sync_lines_from_spec.py` (`PARAM_RE`). Сюжетные числа — словами или годом: «восемь», «десять», «в одиннадцать», «семнадцатое», «14 окт.», «1901», «1927».
- **Голос Клары.** Наблюдение плюс вопрос; самолюбование — не чаще одной реплики из пяти на локацию и с поправкой: кабинет Тарна — `REACT-STUDY05-1`, кабинет секретаря — нет, салон — `REACT-MUS01-1`. Версии — «карандашом».
- **Чего никто не говорит в зоне 8:**
  - Феликс виновен, «лжёт», «украл», «продаёт»;
  - «ходы», «смазка», «масло», «23:30», «Хальд», «Ночь 2», кража;
  - знак «Волна»;
  - Тарн на валике 1893 года — ни слова о детской как месте ключа и о 1931 годе.

  «Гримм» — **только** в письмах `doc.sec.grimm.*` и в карточке `card.cl_grimm_letters`. Клара вслух фирму не называет (`DLG-SEC-045`).
- **Феликс и Вероника** в зоне не появляются: Вероника — после реплики за ужином, Феликс — после ужина (0.1 п. 1).
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели на С без адреса (`*.hard`).
- **Программисту (sync):** раздел `TEXTS8` — тело реплик от «## 1. Вход» до «## 11. Строки интерфейса», как в зоне 7. Говорящие: `КЛАРА`, `МАРТА`, `ВЕРОНИКА`, `ЮЛИАН`, `ФЕЛИКС`, `ДОКТОР`, `ТАРН`, `ГОЛОС ЗА ДВЕРЬЮ` — все уже есть в `SPEAKERS`.

### 0.1. Ответы на вопросы ЛД (spec 14.1)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | **Где ночует Феликс** | **У себя наверху, в восточном крыле** — его комната над кабинетами, ход к ней — с площадки лестницы, вне вида с VP-GAL-1 (как спальня Вероники: «у себя наверху», двери в кадре нет). За ужином он сам говорит, что заберёт бумаги «к себе наверх, там тише» (`DLG-SUPPER3-006`), Марта подтверждает (`DLG-KIT-Z8-011`). Отсюда и тёмная полоска под дверью кабинета в коридоре (`DLG-CORR-Z8-001`): бумаги унесены, лампа внизу не горела. Кабинеты пусты; в зоне 8 Феликс не появляется. Для зоны 9 это удобно: в «Ночь 2» ему по пути — площадка лестницы и галерея. **ЛД:** подтвердить, что двери его комнаты в кадре GAL-1 нет и делать её не нужно |
| 2 | **Телеграмма и обманки** | Текст A — подтверждение приезда нотариуса семнадцатого, подпись «Ром, секретарь», без «Гримма» (6.2). Пометка на поле — «ТФ {telegram_time} аб. {line_no}» / "PH {telegram_time} sub. {line_no}". Обманка B — служебная телеграмма о поставке угля, отметка «ЛЧ» / "CT". Обманка C (С) — записка о счёте за бумагу, без чисел. Ни в одном тексте нет чисел 1–31, кроме дат шапки (13, п. 3) |
| 3 | **Письма «Гримма»** | Три письма (1927, 1929, 1931 — сюжетные годы), «до востребования», **без имени получателя**, на каждом «Рег. № {felix_reg_no}», суммы — `{grimm_sum_a/b/c}` (6.3). Клара — вопрос «Чей это номер?» (`DLG-SEC-045`), вывода и слова «Гримм» нет |
| 4 | **Голос Тарна** | 1901 — Тарн в сорок, ночь в мастерской, «мы с О.», первые часы с совой; тепло и смешно, без фамилии и «патента» (`DLG-TARN-1901-*`). 1893 — молодой, громкий, только что отец; шкатулки, порядок, ящичек (`DLG-TARN-1893-*`). **Год вслух не называет** (он — values: 1893 / 1892), детскую не называет. Порядок — одной строкой-шаблоном `{song_order}`. **Песенку на валике не играет**: иначе пропуски `MUS-03` снимаются на слух |
| 4а | **Приметы шкатулок (С)** — RU и EN | Раздел 6.6. Проверка единственности — 12.1: каждая примета однозначна в обоих языках; домик и барабанщик ни под одну не подходят |
| 5 | **Сокращения справочника в EN** | ТФ → **PH** (by telephone), ЛЧ → **CT** (at the counter), СР → **UR**, УВ → **AD**, ОП → **RP**, НЧ → **NT**; обманки С: ТГ → **PT** (in transit), ЛП → **LT** (by letter). Похожесть пар сохранена: ТФ/ТГ ↔ PH/PT, ЛЧ/ЛП ↔ CT/LT |
| 6 | Табличка, памятка, конец зоны, люк | `doc.mus.plate`, `doc.sec.diary.memo`, `DLG-END8-*`, `DLG-GAL-Z8-HATCH` — ниже. Конец зоны — без предчувствия: темно, нужна лампа, часы бьют десять |

### 0.2. Словарь зоны 8 (дополнение к `slice-07-texts.md` 0.2)

| RU | EN | Заметка |
|---|---|---|
| кабинет секретаря | the secretary's office | как зона 2 |
| смежная дверь | the connecting door | |
| ключ-пластина | the key plate | `IT-KEY-PLATE` |
| кольцо-циферблат («Полночь») | the dial ring | |
| вставка, зубцы, рамка, гнездо | insert, teeth, frame, socket | |
| копирка | carbon paper / the carbon | |
| служебная линия, служебный телефон | the works line, the works telephone | как `DLG-KIT-020` |
| счётчик | the meter | |
| номер абонента | subscriber number | |
| справочник телеграфа | the telegraph directory | как `DLG-LIB-008` |
| отметка о приёме | the receipt mark | |
| окно телеграфа | the telegraph counter | |
| ежедневник (Феликса) | appointment book | не "diary" — дневник Тарна |
| расписание | the schedule | |
| сейф, кольца | the safe, dials | |
| до востребования | poste restante | |
| музыкальный салон | the music room | как зона 2 |
| фонограф, рупор, валик, рукоять | phonograph, horn, cylinder, crank | |
| регулятор скорости | speed regulator | |
| шкаф-барабан, селектор, «Подать» | the drum cabinet, selector rings, Load | |
| пианола, ролик, пробивки | pianola, roll, perforations | |
| шкатулка, донце, ключик завода | music box, base, winding key | |
| витрина | display cabinet | |
| ящичек (пианолы) | the little drawer | |
| детская | the nursery | как зона 3 |
| господин Ром | Mr Rom | |

---

## 1. Вход: ужин дня 2 (`EV-ZONE8-ENTER`)

Статичный кадр `scene_supper` (зона 4), диалог без выбора. За столом Вероника, Юлиан, доктор, Феликс, Клара; хозяйское место пусто; Иды нет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SUPPER3-001 | кадр стола · ДОКТОР (thoughtful) | «Итак, завтра нотариус. Семнадцатое — как Аврелий и назначил.» | "So, the notary tomorrow. The seventeenth — just as Aurelius arranged." | нотариус 17-го (библия 6.2) |
| DLG-SUPPER3-002 | ВЕРОНИКА (guarded) | «Нотариус едет к отцу. Отца нет. Пусть сам решает, о чём с нами говорить.» | "The notary is coming to see Father. Father isn't here. He can decide for himself what to say to us." | |
| DLG-SUPPER3-003 | ЮЛИАН (smile), криво | «Завтра всё и узнаем. Кому дом, кому долги.» | "Tomorrow we'll know everything. Who gets the house, who gets the debts." | |
| DLG-SUPPER3-004 | ВЕРОНИКА (angry) | «Юлиан.» | "Julian." | трещина на миг |
| DLG-SUPPER3-005 | Вероника встаёт · ВЕРОНИКА (neutral) | «Простите. Доброй ночи, госпожа Вест.» | "Excuse me. Good night, Miss West." | уходит первой; дальше не появляется |
| DLG-SUPPER3-006 | ФЕЛИКС (smile), вытирает пальцы платком | «Позвольте и мне откланяться. Бумаги к утру — я заберу их к себе наверх, там тише.» | "Allow me to take my leave as well. Papers for the morning — I'll take them up to my room, it's quieter there." | 0.1 п. 1; дальше не появляется |
| DLG-SUPPER3-007 | ДОКТОР (smile) | «А я посижу у огня. В мои годы, знаете ли, камин — лучшее общество.» | "And I shall sit by the fire. At my age, you know, a fireplace is the best company." | → гостиная |
| DLG-SUPPER3-008 | КЛАРА (мысли, thoughtful) | «Завтра семнадцатое. Тарн ждал этого дня — а его место за столом пустое.» | "Tomorrow is the seventeenth. Tarn was waiting for this day — and his place at the table is empty." | без предчувствия |
| DLG-Z8-001 | VP-DIN-1, часы холла бьют восемь · КЛАРА (мысли, calm) | «Восемь. Кабинет Тарна теперь пуст. "Полночь" ждёт свою карту.» | "Eight o'clock. Tarn's study is empty now. Midnight is waiting for her card." | → `G-29`; мост от `DLG-SUPPER2-003` |
| DLG-Z8-002 | следом · КЛАРА (мысли, calm) | «А рукоять от фонографа так и лежит у меня в сумке.» | "And the phonograph crank is still in my bag." | → `G-30` |

---

## 2. Кабинет Тарна: «Полночь» (VP-STUDY-1/2) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-Z8-001 | первый вход в зоне 8 · calm | «Кабинет пуст. Бумаг для нотариуса на столе уже нет.» | "The study is empty. The papers for the notary are gone from the desk." | Феликс унёс их наверх |
| DLG-STUDY-Z8-002 | «Полночь», до карты · calm | «"Полночь". В спине — узкая щель, как раз под карту.» | "Midnight. A narrow slot in her back, just right for the card." | `CL-CARD-SLOT` |
| DLG-STUDY-Z8-003 | карта ушла в щель · surprised | «Застрекотало. Из-за спины поднимается латунное кольцо — как циферблат.» | "A whirring. A brass ring rises up behind her — like a clock face." | |
| DLG-STUDY-Z8-004 | первая поза · thoughtful | «Крылья раскрылись. Концы крыльев — две стрелки по кольцу.» | "The wings spread. The wing tips are two hands on the ring." | |
| DLG-STUDY-Z8-005 | карта дочитана, крышка в основании открылась · thoughtful | «В основании откинулась крышка. На ней гравировка: сова подняла правое крыло — и вставка зубцами вверх.» | "A lid has dropped open in the base. Engraved on it: the owl with her right wing raised — and an insert with its teeth pointing up." | опора на С (spec 8.3); правило на предмете |
| DLG-STUDY-Z8-006 | лоток со вставками · calm | «Рамка с гнёздами и лоток квадратных вставок. На каждой — знак, зубцы с одной стороны.» | "A frame with sockets, and a tray of square inserts. Each has a sign, with teeth along one side." | |
| DLG-STUDY-Z8-007 | после первого полного прочтения · calm | «Зарисую позы в блокнот. Сова повторит, если попрошу.» | "I'll sketch the poses in my notebook. She'll repeat them if I ask." | → `SNAP-MIDNIGHT-POSES` |
| DLG-STUDY-Z8-010 | после `STUDY-05`, «Взять» · thoughtful | «Пластина тёплая от механизма. Плоская — как скважина смежной двери.» | "The plate is warm from the mechanism. Flat — like the keyhole of the connecting door." | → `IT-KEY-PLATE`, `G-31` |
| DLG-STUDY-Z8-020 | П26, пластина в скважину · surprised | «Вошла до упора. Щелчок — и дверь к секретарю подалась.» | "It slides all the way in. A click — and the door to the secretary's office gives." | `GT-P26`; пластина остаётся в замке |
| DLG-STUDY-Z8-TERRACE | стеклянная дверь террасы · calm | «Снаружи закрыты ставни. На ночь дом заперт — до утра только комнаты.» | "The shutters are closed outside. The house is locked up for the night — only the rooms until morning." | `night_closed` |
| DLG-HALL-Z8-DOOR | парадная изнутри · calm | «Парадная заперта на ночь. Ключ у Марты.» | "The front door is locked for the night. Martha has the key." | `night_closed` |
| DLG-CORR-002-EVE | окно на башню, вечер · calm | «Штора задёрнута. В щели — только темнота, башни не видно.» | "The curtain's drawn. Through the gap there's only darkness — no sign of the tower." | показывать вместо DLG-CORR-002 при EV-ZONE8-ENTER и не EV-ZONE10-ENTER |
| DLG-CORR-Z8-001 | дверь кабинета секретаря из коридора · calm | «Под дверью темно. Ни шороха — господин Ром ушёл наверх.» | "Dark under the door. Not a rustle — Mr Rom has gone upstairs." | слой `felix_light` выкл.; П27 |

---

## 3. Кабинет секретаря (VP-SEC-1) — КЛАРА (мысли)

### 3.1. Вход и осмотр

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SEC-001 | первый вход · thoughtful | «Кабинет секретаря. Ни пылинки. Пахнет карболкой и чернилами.» | "The secretary's office. Not a speck of dust. A smell of carbolic and ink." | |
| DLG-SEC-002 | следом · calm | «Лампа холодная — сегодня здесь не сидели. Зажгу.» | "The lamp is cold — nobody has sat here today. I'll light it." | 13 п. 7: панорама — уже с лампой |
| DLG-SEC-003 | стеллаж у картотеки · calm | «Счётные книги по годам. На корешках — одни годы.» | "Account books, year by year. Nothing on the spines but the years." | |
| DLG-SEC-004 | стул · calm | «Нарукавники на спинке стула, платок сложен уголком. Порядок — до последней скрепки.» | "Sleeve guards on the back of the chair, a handkerchief folded into a corner. Order down to the last paper clip." | |
| DLG-SEC-060 | дверь в коридор (П27) · calm | «Заперто на ключ. Ключ — у господина Рома.» | "Locked. Mr Rom has the key." | вход только через смежную |

### 3.2. Стол: календарь, ежедневник, расписание (`SEC-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SEC-010 | календарь, `DOC-SEC-CALENDAR` · calm | «Настольный календарь, октябрь. На некоторых днях — отметки чернилами.» | "A desk calendar, October. Some of the days have ink marks." | все уровни |
| DLG-SEC-010B | то же, Н и С, следом · thoughtful | «Чернила двух цветов. Фиолетовые — как на его расписании.» | "Ink of two colours. The violet is the same as on his schedule." | на Л чёрных отметок нет |
| DLG-SEC-011 | ежедневник, `DOC-SEC-DIARY` · calm | «Ежедневник господина Рома. На обороте обложки — памятка.» | "Mr Rom's appointment book. A memo inside the cover." | → `doc.sec.diary.memo` |
| DLG-SEC-012 | расписание на стене, `DOC-SEC-SCHEDULE` · thoughtful | «Его неделя, фиолетовыми чернилами. И начинается она не с понедельника.» | "His week, in violet ink. And it doesn't begin on a Monday." | наблюдение мира |

### 3.3. Корзина и копирка (`SEC-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SEC-020 | корзина · calm | «В корзине — лист копирки. Мятый, но целый.» | "A sheet of carbon paper in the basket. Crumpled, but whole." | → экран `SEC-01` |
| DLG-SEC-021 | экран, первое открытие, Л и Н · thoughtful | «Вдавленный след читают боковым светом.» | "Indented writing is read by light from the side." | на С нет |
| DLG-SEC-022 | текст A прочитан · surprised | «Телеграмма нотариусу. Четырнадцатое октября.» | "A telegram to the notary. The fourteenth of October." | |
| DLG-SEC-023 | текст B прочитан · calm | «Тоже телеграмма — старая, про уголь.» | "Another telegram — an old one, about coal." | обманка |
| DLG-SEC-024 | пометка A прочитана · thoughtful | «На поле — отметка о приёме: "ТФ", время и номер. Что значит "ТФ"?» | "In the margin, a receipt mark: 'PH', a time and a number. What does 'PH' mean?" | → `CL-TELEGRAM-COPY`; сокращение — по языку |
| DLG-SEC-024-H | С: A прочитан, пометки нет · thoughtful | «Подпись есть. А где отметка о приёме?» | "There's a signature. But where is the receipt mark?" | spec 6.2 |
| DLG-SEC-025 | С: текст C прочитан · calm | «Записка о счёте за бумагу. К телеграмме не относится?» | "A note about a bill for paper. Nothing to do with the telegram?" | обманка |

### 3.4. Телефон и вывод (`SEC-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SEC-030 | телефон, касание · calm | «Служебный телефон фабрики. Абонент {line_no}, счётчик — {meter_now}.» | "The works telephone. Subscriber {line_no}, the meter reads {meter_now}." | LL-4; без экрана до всех источников |
| DLG-SEC-031 | телефон, источников ещё нет · thoughtful | «Номер и счётчик. С чем бы их сверить?» | "A number and a meter. What can I check them against?" | |
| DLG-SEC-050 | после `SEC-03` · surprised | «"ТФ" — по телефону. Номер на копии — этого аппарата. Телеграмму продиктовали отсюда.» | "'PH' — by telephone. The number on the copy is this telephone's. The telegram was dictated from here." | → `CL-TELEGRAM-PHONE` |
| DLG-SEC-051 | следом · thoughtful | «В {telegram_time}. Окно телеграфа в городе к тому часу уже закрыто.» | "At {telegram_time}. By then the telegraph counter in town was already shut." | → `CL-PHONE-NIGHT`, `Q-SEC-CALL` |
| DLG-SEC-052 | следом · thoughtful | «А господин Ром говорил: "сдал на телеграфе сам". Не сходится.» | "And Mr Rom said: 'I handed it in at the telegraph office myself.' It doesn't add up." | без «лжёт» (spec 6.4) |

### 3.5. Сейф (`SEC-02`, Ф-IV-1)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SEC-040 | сейф, Ф-IV-1 открыта · thoughtful | «Сейф секретаря. На кольцах — дни месяца, на пластине ни имени.» | "The secretary's safe. Days of the month on the dials, no name on the plate." | |
| DLG-SEC-040-B | то же, `ARCH-04` решена · thoughtful | «Счета в архиве переправлены. Интересно, что секретарь держит под замком.» | "The accounts in the archive were altered. I wonder what the secretary keeps under lock." | бонус |
| DLG-SEC-041 | после `SEC-02` · surprised | «Ригель пошёл. Внутри — папка писем.» | "The bolt slides. Inside — a folder of letters." | |
| DLG-SEC-045 | письма прочитаны · thoughtful | «Письма до востребования, все от одной фирмы. Имени получателя нет — только номер. Чей это номер?» | "Poste restante letters, all from one firm. No recipient's name — only a number. Whose number is it?" | → `CL-GRIMM-LETTERS`; «Гримм» не звучит |

### 3.6. Библиотека: справочник

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIB-Z8-HANDBOOK | пюпитр после `SEC-01` · smile | «Справочник телеграфа. Теперь он совсем не скучный.» | "The telegraph directory. Not dull at all now." | эхо `DLG-LIB-008`; → `DOC-LIB-HANDBOOK` |

---

## 4. Музыкальный салон (VP-MUS-1) — КЛАРА (мысли)

### 4.1. Вход и фонограф (`MUS-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-Z8-SALON | гостиная, двустворчатая дверь салона · calm | «Салон. Рукоять у меня — пора послушать.» | "The music room. I have the crank — time to listen." | П17 больше не граница |
| DLG-MUS-001 | первый вход · thoughtful | «Ни окна — только звук. Стены обиты тканью.» | "Not a single window — only sound. The walls are hung with fabric." | spec 4.1 |
| DLG-MUS-002 | следом · calm | «Пыль только на пианоле. На неё давно не садились.» | "Dust only on the pianola. Nobody has sat at it for a long time." | |
| DLG-MUS-003 | витрина, взгляд · calm | «Шкатулки в витрине. Молчат.» | "Music boxes in the display cabinet. Silent." | |
| DLG-MUS-004 | фонограф, взгляд · calm | «Фонограф с рупором — на шкафу. В шкафу за стеклом — барабан с валиками.» | "A phonograph with a horn, on a cabinet. Behind the glass, a drum of cylinders." | |
| DLG-MUS-010 | фонограф, первое касание · calm | «Рукояти нет. Та, что у меня, — отсюда.» | "No crank. The one I have is from here." | `item_gate` |
| DLG-MUS-011 | коробка валика · calm | «Коробка от валика. На ней — метка скорости.» | "The cylinder's box. It has a speed mark." | |
| DLG-MUS-012 | регулятор · calm | «Сбоку — регулятор скорости, с делениями.» | "On the side — a speed regulator, with graduations." | |
| DLG-MUS-015 | ярлык валика, Л · calm | «На торце валика — четыре циферблата. 1901.» | "Four little dials on the end of the cylinder. 1901." | формат «ярлык = год» |
| DLG-MUS-016 | после прослушивания, Н и С · thoughtful | «Тысяча девятьсот первый — как на ярлыке. Валики подписаны годом записи?» | "Nineteen hundred and one — as on the label. Are the cylinders marked with the year they were made?" | вопрос, без вывода |

### 4.2. Валик 1901 года — ТАРН (субтитры, значок фонографа)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-TARN-1901-001 | после `MUS-01` · ТАРН (валик, calm) | «Пишу на воск, для памяти. Тысяча девятьсот первый. Мастерская, ночь.» | "Recording on wax, to remember. Nineteen hundred and one. The workshop, night." | год — сюжет, одинаков в test и release |
| DLG-TARN-1901-002 | ТАРН (валик, smile) | «Сегодня сова впервые подняла крылья сама. Мы с О. смеялись, как мальчишки.» | "Today the owl raised her wings by herself for the first time. O. and I laughed like boys." | «О.» — без фамилии |
| DLG-TARN-1901-003 | ТАРН (валик, thoughtful) | «Он говорит: часы с совой переживут нас обоих. Тогда пусть хоть они помнят, чьи руки их делали.» | "He says the owl clock will outlive us both. Then let it at least remember whose hands made it." | тепло, не улика; без «патента», «соавтора» |
| DLG-TARN-1901-004 | ТАРН (валик, smile) | «Довольно. Воск дорогой, а О. ждёт с чаем.» | "Enough. Wax is dear, and O. is waiting with the tea." | |
| DLG-MUS-017 | после валика · thoughtful | «"Мы с О." — так тепло. А потом тридцать лет молчания.» | "'O. and I' — so warmly. And then thirty years of silence." | → `CL-TARN-1901` |

### 4.3. Селектор и табличка (`MUS-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MUS-020 | селектор, после `MUS-01` · thoughtful | «Четыре кольца — как четыре циферблата на ярлыке. Барабан подаёт валик по году?» | "Four rings — like the four dials on the label. Does the drum bring a cylinder by its year?" | |
| DLG-MUS-020B | селектор, до `MUS-01` · calm | «Кольца крутятся, а рычаг не идёт. Сначала — чтобы фонограф заиграл.» | "The rings turn, but the lever won't move. First — get the phonograph playing." | «Подать» неактивна |
| DLG-MUS-021 | табличка, `DOC-MUS-PLATE` · thoughtful | «"Записал в год, когда она родилась". Какой это год?» | "'I recorded it in the year she was born.' Which year was that?" | |
| DLG-MUS-022 | то же, нет `SNAP-GAL-TARN` · thoughtful | «В год её рождения… Где-то я уже видела эту дату.» | "The year she was born… I've seen that date somewhere." | опора `-M-PORTRAIT` |

### 4.4. Валик года рождения В. — ТАРН (субтитры)

Порядок шкатулок — шаблон `{song_order}` (6.6): на Л и Н — названия фигурок, на С — приметы. **Песенка на валике не звучит** (0.1 п. 4).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-TARN-1893-001 | после `MUS-02` · ТАРН (валик, smile) | «Говорит Аврелий Тарн. В этом году у меня родилась дочь. Кричит громче всех моих часов.» | "Aurelius Tarn speaking. This year a daughter was born to me. She's louder than all my clocks." | голос молодой; год вслух не звучит |
| DLG-TARN-1893-002 | ТАРН (валик, smile) | «Я сделал ей шкатулки. Каждая знает одну фразу, а вместе они — песенка.» | "I've made her music boxes. Each one knows one phrase, and together they make a song." | |
| DLG-TARN-1893-003 | ТАРН (валик, calm) | «Играть их по очереди: {song_order}.» | "Play them in turn: {song_order}." | → `CL-SONG-ORDER`; шаблон 6.6 |
| DLG-TARN-1893-004 | ТАРН (валик, thoughtful) | «Песенку я записал и на пианолу. Кто доиграет её до конца — тому ящичек отдаст подарок.» | "I've put the song on the pianola too. Whoever plays it through to the end — the little drawer will give them a present." | без «детской» и «ключа» |
| DLG-TARN-1893-005 | ТАРН (валик, smile) | «Ей сейчас не до шкатулок — спит. Ничего, валик подождёт, пока она подрастёт.» | "She's not interested in music boxes just now — she's asleep. Never mind, the cylinder will wait till she grows up." | |
| DLG-TARN-1893-006 | ТАРН (валик, calm) | «Спи, В. Остальное расскажут шкатулки.» | "Sleep, V. The music boxes will tell you the rest." | |
| DLG-MUS-023 | после валика · thoughtful | «Молодой голос. Песенку он не сыграл — только сказал, в каком порядке.» | "A young voice. He didn't play the song — he only said in what order." | → `SNAP-MUS-1893` |

### 4.5. Витрина и пианола (`MUS-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MUS-030 | шкатулка-домик заведена · surprised | «Домик с часами играет мелодию часов холла. Те же ноты, что у меня в блокноте.» | "The little house with the clock plays the hall clock's tune. The same notes I have in my notebook." | LL-3 → `CL-BOX-CLOCK` |
| DLG-MUS-030B | то же, после `MUS-02`, Л и Н · thoughtful | «Домик Тарн в песенке не назвал. Часы холла — другая песня.» | "Tarn didn't name the little house in the song. The hall clock is a different tune." | spec 13.1; на С нет |
| DLG-MUS-031 | шкатулка, первое касание · calm | «Немая, пока не заведёшь. Ключик завода — на донце.» | "Silent until you wind it. The winding key is on the base." | |
| DLG-MUS-032 | донце перевёрнуто · calm | «На донце — цветные молоточки. Фраза, которую она играет.» | "Coloured hammers on the base. The phrase it plays." | |
| DLG-MUS-040 | пианола · thoughtful | «В ролике вырезаны куски. Песенку не доиграть.» | "Pieces have been cut out of the roll. The song can't be played through." | до `MUS-02` — она же |
| DLG-MUS-041 | ящичек под клавиатурой · calm | «Под клавиатурой — ящичек. Скважины нет.» | "A little drawer under the keyboard. No keyhole." | |
| DLG-MUS-042 | после `MUS-03` · surprised | «Ящичек выдвинулся. На бархате — ключ, на бирке рукой Тарна: "Детская".» | "The little drawer slides out. On the velvet, a key, and on its tag in Tarn's hand: 'Nursery'." | → `IT-NURSERY-KEY`, `G-34` |

---

## 5. Люди

### 5.1. Доктор в гостиной (`CORD8`, необязательно)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORD8-001 | вступление · ДОКТОР (smile) | «А, госпожа Вест. Сижу у огня, как обещал. Наверху мне сегодня не сидится.» | "Ah, Miss West. Sitting by the fire, as promised. I can't settle upstairs tonight." | |
| DLG-CORD8-010 | CORD8.salon · КЛАРА (calm) | «Доктор, кто бывал в музыкальном салоне?» | "Doctor, who used the music room?" | |
| DLG-CORD8-011 | CORD8.salon · ДОКТОР (thoughtful) | «Аврелий, по вечерам. Слушал свои валики — сидит, бывало, молчит, а рупор говорит за него.» | "Aurelius, in the evenings. Listened to his cylinders — he'd sit there silent and let the horn do the talking." | |
| DLG-CORD8-012 | CORD8.salon · ДОКТОР (smile) | «А шкатулки он делал для маленькой Вероники. Она, знаете ли, заводила их сама — едва ходить научилась.» | "And the music boxes he made for little Veronica. She wound them herself, you know — almost before she could walk." | подтверждает табличку, не заменяет |
| DLG-CORD8-020 | вход в гостиную после `MUS-02` · ДОКТОР (sad) | «Это ведь голос Аврелия был, из салона? Молодой… Давно я его не слышал таким молодым.» | "That was Aurelius's voice, from the music room? So young… I haven't heard him so young in a long while." | без вывода |
| DLG-CORD8-090 | прощание · ДОКТОР (smile) | «Доброй ночи, голубушка. Я ещё посижу.» | "Good night, my dear. I'll sit a while longer." | «голубушка» — один раз |

### 5.2. Марта на кухне (`MARTHA`, новые темы, необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-Z8-001 | MARTHA.night · КЛАРА (calm) | «Марта, дом на ночь уже заперт?» | "Martha, is the house locked up for the night?" | |
| DLG-KIT-Z8-002 | MARTHA.night · МАРТА (neutral) | «Парадную я заперла, как каждый вечер, — ключ при мне. И ставни у хозяина закрыла.» | "I've locked the front door, same as every evening — the key's on me. And I've shut the master's shutters." | `fact.martha.night` |
| DLG-KIT-Z8-003 | MARTHA.night · МАРТА (neutral) | «В одиннадцать погашу лампы внизу. Вы уж до того управьтесь, госпожа Вест.» | "At eleven I put the lamps out downstairs. Do finish up before then, Miss West." | библия 6.2 |
| DLG-KIT-Z8-010 | MARTHA.felix · КЛАРА (calm) | «А господин Ром?» | "And Mr Rom?" | |
| DLG-KIT-Z8-011 | MARTHA.felix · МАРТА (neutral) | «Сразу после ужина к себе наверх ушёл, в восточное крыло. Бумаги, говорит, к утру.» | "Went straight up to his room after supper, in the east wing. Papers for the morning, he says." | 0.1 п. 1; `fact.felix.upstairs` |

### 5.3. Ида за дверью, галерея

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDADOOR-Z8 | дверь Иды · ГОЛОС ЗА ДВЕРЬЮ (Ида, calm) | «Я ещё посижу с дедом, госпожа Вест. Спокойной ночи.» | "I'll sit with my grandfather a little longer, Miss West. Good night." | лист под лампой; `ui.speaker.voice_door` |
| DLG-GAL-Z8-HATCH | люк в мансарду · calm | «Наверху темно, электричества там нет. Со свечой в бумажный архив — нет уж. До утра.» | "It's dark up there, and there's no electric light. A candle in a paper archive — certainly not. It can wait till morning." | `night_closed` |

---

## 6. Документы и надписи (класс B — текстом; класс C — [LOC-IMG])

### 6.1. Копирка (`DOC-SEC-CARBON`, C, движок рисует рельеф)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.sec.carbon.title | `DOC-SEC-CARBON` | Копирка из корзины | The carbon from the basket | |
| doc.sec.carbon.a | текст A, телеграмма | 14 окт.\nНОТАРИУСУ ГОРОДСКОЙ КОНТОРЫ\nПРИЕЗД СЕМНАДЦАТОГО ПОДТВЕРЖДАЕТСЯ ТЧК ЖДЁМ ТЧК\nРОМ СЕКРЕТАРЬ | 14 Oct.\nTO THE NOTARY, TOWN OFFICE\nARRIVAL SEVENTEENTH CONFIRMED STOP EXPECTED STOP\nROM SECRETARY | дата — сюжет; «Гримма» нет |
| doc.sec.carbon.a_note | пометка о приёме у текста A | ТФ {telegram_time} аб. {line_no} | PH {telegram_time} sub. {line_no} | на С — поперёк поля |
| doc.sec.carbon.b | текст B, обманка | {decoy_day} окт.\nУГОЛЬНЫЙ СКЛАД СТАНЦИИ\nПРОШУ ПОСТАВКУ УГЛЯ ДО ХОЛОДОВ ТЧК\nРОМ СЕКРЕТАРЬ | {decoy_day} Oct.\nCOAL YARD, STATION\nPLEASE DELIVER COAL BEFORE THE COLD STOP\nROM SECRETARY | `decoy_day` — 13 п. 3 |
| doc.sec.carbon.b_note | пометка у текста B | ЛЧ {decoy_time} | CT {decoy_time} | отметка — «лично в окне» |
| doc.sec.carbon.c | текст C, только С | Счёт за бумагу и чернила — оплатить из кассы конторы.\nФ. Р. | Bill for paper and ink — to be paid from the office cash.\nF. R. | без чисел |

### 6.2. Справочник телеграфа (`DOC-LIB-HANDBOOK`, B)

Строки отметок по уровням: Л — `phone`, `counter`, `urgent`; Н — шесть основных; С — шесть + `transit`, `letter`.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.lib.handbook.title | просмотрщик | Справочник телеграфа | The telegraph directory | |
| doc.lib.handbook.marks | страница 1, заголовок | Служебные отметки | Service marks | |
| doc.lib.handbook.mark.phone | строка | ТФ — принято по телефону | PH — taken by telephone | все уровни |
| doc.lib.handbook.mark.counter | строка | ЛЧ — подано лично в окне | CT — handed in at the counter | все уровни |
| doc.lib.handbook.mark.urgent | строка | СР — срочная | UR — urgent | все уровни |
| doc.lib.handbook.mark.advice | строка, Н и С | УВ — с уведомлением о вручении | AD — with advice of delivery | |
| doc.lib.handbook.mark.reply | строка, Н и С | ОП — ответ оплачен | RP — reply paid | |
| doc.lib.handbook.mark.night | строка, Н и С | НЧ — по ночному тарифу | NT — at the night rate | |
| doc.lib.handbook.mark.transit | строка, только С | ТГ — транзитная | PT — passing in transit | похожа на ТФ / PH |
| doc.lib.handbook.mark.letter | строка, только С | ЛП — по письму | LT — sent on by letter | похожа на ЛЧ / CT |
| doc.lib.handbook.hours | страница 2, заголовок | Приём телеграмм | Accepting telegrams | |
| doc.lib.handbook.hours.window | строка | В окне городского телеграфа — с {window_open} до {window_close}. | At the town telegraph counter — from {window_open} to {window_close}. | |
| doc.lib.handbook.hours.phone | строка | По телефону — круглосуточно, только с абонентских номеров. | By telephone — day and night, from subscriber numbers only. | |
| doc.lib.handbook.hours.sub | строка | Номер абонента записывается рядом с отметкой. | The subscriber's number is written beside the mark. | опора фразы 3 `SEC-03` |

### 6.3. Стол секретаря: календарь, ежедневник, расписание, телефон (C)

Дни недели — сокращения по языку; сетка календаря с понедельника в обоих языках. Строки расписания идут в порядке `PZ-SEC-02.<lvl>.schedule`.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.sec.calendar.title | шапка календаря | Октябрь 1931 | October 1931 | числа и точки — слой values |
| wd.mon | шапка календаря, строка расписания | Пн | Mon | |
| wd.tue | то же | Вт | Tue | |
| wd.wed | то же | Ср | Wed | |
| wd.thu | то же | Чт | Thu | |
| wd.fri | то же | Пт | Fri | |
| wd.sat | то же | Сб | Sat | |
| wd.sun | то же | Вс | Sun | только шапка календаря |
| doc.sec.schedule.title | расписание в рамке | Неделя. Ф. Р. | The week. F. R. | фиолетовые чернила |
| doc.sec.schedule.mon | строка | Пн — почта фабрики | Mon — works post | |
| doc.sec.schedule.tue | строка | Вт — счета поставщиков | Tue — suppliers' invoices | |
| doc.sec.schedule.wed | строка | Ср — ведомости жалованья | Wed — wage sheets | не «город»: 14-е — среда |
| doc.sec.schedule.thu | строка | Чт — переписка хозяина | Thu — the master's letters | |
| doc.sec.schedule.fri | строка | Пт — касса конторы | Fri — office cash | |
| doc.sec.schedule.sat | строка | Сб — сверка книг | Sat — checking the ledgers | |
| doc.sec.diary.title | ежедневник, обложка | Ежедневник. Ф. Р. | Appointment book. F. R. | |
| doc.sec.diary.memo | оборот обложки | Сейф — мои точки, по порядку расписания. | Safe — my dots, in the order of the schedule. | «точки», не «отметки»: кружки на С — встречи |
| plate.sec.phone | эмалевая табличка аппарата | Служебная линия фабрики\nАбонент № {line_no} | Works line\nSubscriber No. {line_no} | счётчик под ней — цифры (A) |

### 6.4. Письма из сейфа (`DOC-SEC-GRIMM-1…3`, B)

«Гримм» в зоне 8 — только здесь и в `card.cl_grimm_letters`. Получатель не назван.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.sec.grimm.title | папка в сейфе | Письма из сейфа | Letters from the safe | |
| doc.sec.grimm.1 | письмо 1 | Торговый дом «Гримм и сыновья»\nМарт 1927 года.\nДо востребования. Рег. № {felix_reg_no}\nКопии получены, листы в порядке. Переведено {grimm_sum_a} крон.\nНомер на пакетах ставьте и впредь.\nГ. и с. | Grimm & Sons, Trading House\nMarch 1927.\nPoste restante. Reg. No. {felix_reg_no}\nCopies received, sheets in order. {grimm_sum_a} crowns transferred.\nPlease keep putting the number on every packet.\nG. & S. | годы — сюжет (библия 4: с 1927) |
| doc.sec.grimm.2 | письмо 2 | Торговый дом «Гримм и сыновья»\nСентябрь 1929 года.\nДо востребования. Рег. № {felix_reg_no}\nЛисты механизма с совой получены. Переведено {grimm_sum_b} крон.\nПрисылайте и дальше — тем же путём.\nГ. и с. | Grimm & Sons, Trading House\nSeptember 1929.\nPoste restante. Reg. No. {felix_reg_no}\nSheets of the owl mechanism received. {grimm_sum_b} crowns transferred.\nKeep sending by the same route.\nG. & S. | |
| doc.sec.grimm.3 | письмо 3 | Торговый дом «Гримм и сыновья»\nАвгуст 1931 года.\nДо востребования. Рег. № {felix_reg_no}\nКопии последних листов получены. Переведено {grimm_sum_c} крон.\nОб остальном — как условились.\nГ. и с. | Grimm & Sons, Trading House\nAugust 1931.\nPoste restante. Reg. No. {felix_reg_no}\nCopies of the latest sheets received. {grimm_sum_c} crowns transferred.\nAs for the rest — as agreed.\nG. & S. | дней месяца в письмах нет (spec 5.5) |

### 6.5. Салон: табличка, коробка валика, фигурки шкатулок

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.mus.plate.title | `DOC-MUS-PLATE` | Табличка у шкатулок | The plate by the music boxes | |
| doc.mus.plate | латунная табличка (C) | Шкатулки для В.\nКак их играть, я записал в год, когда она родилась.\nА. Т. | Music boxes for V.\nHow to play them, I recorded in the year she was born.\nA. T. | spec 6.6 |
| mus.box_mark | метка на коробке валика, Л | {box_mark_rpm} | {box_mark_rpm} | без единиц |
| mus.box_mark.unit | то же, Н и С | {box_mark_rpm} об/мин | {box_mark_rpm} rpm | |
| mus.scale.rps | подпись шкалы регулятора, С | об/с | rps | |
| mus.scale.rpm | подпись шкалы регулятора, Н | об/мин | rpm | |

### 6.6. Порядок шкатулок: шаблон `{song_order}`

Программист собирает `{song_order}` из `PZ-MUS-03.<lvl>.order`: на Л и Н — ключи `box.name.*`, на С (`named_by: trait`) — `box.trait.*`, через разделитель `song.join`. Домик и барабанщик в порядке не встречаются и примет не имеют.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| song.join | разделитель | , потом | , then | sync обрезает пробелы ячейки: код ставит пробел после разделителя сам |
| box.name.bird | Л, Н | птица | the bird | |
| box.name.mill | Л, Н | мельница | the windmill | |
| box.name.boat | Л, Н | кораблик | the little boat | |
| box.name.carousel | Л, Н | карусель | the carousel | |
| box.name.owl | Н | сова | the owl | |
| box.trait.mill | С | что мелет муку | the one that grinds flour | только мельница |
| box.trait.owl | С | что видит в темноте | the one that sees in the dark | только сова |
| box.trait.bird | С | что летит | the one in flight | птица — в полёте, сова сидит (13.2 п. 6 spec) |
| box.trait.carousel | С | где лошадки скачут по кругу | the one with horses going round | только карусель |
| box.trait.boat | С | что плывёт по воде | the one that floats on water | только кораблик |
| box.name.drummer | подпись фигурки (осмотр), С | барабанщик | the drummer | в порядке нет |
| box.name.house | подпись фигурки (осмотр) | домик с часами | the little house with a clock | LL-3, в порядке нет |

Итог на тестовых значениях (сверка длины):
- Л: «Играть их по очереди: птица, потом мельница, потом кораблик, потом карусель.»
- С: «Играть их по очереди: что мелет муку, потом что видит в темноте, потом что летит, потом где лошадки скачут по кругу, потом что плывёт по воде.» — ~135 знаков, на грани 2.0 `dialogue-style`; допустимо как исключение (одна строка-список).

---

## 7. Блокнот

### 7.1. Карточки, вопросы, факты, снимки

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_telegram_copy | `CL-TELEGRAM-COPY` | Копия телеграммы нотариусу, 14 окт.: «ТФ», {telegram_time}, аб. {line_no} | Copy of the telegram to the notary, 14 Oct.: 'PH', {telegram_time}, sub. {line_no} | |
| card.cl_phone_night | `CL-PHONE-NIGHT` (улика 5) | После {meter_time} 14-го служебной линией звонили один раз | After {meter_time} on the 14th, the works line was used once | `{meter_time}` — время записи счётчика в книге Марты (13 п. 9) |
| card.cl_telegram_phone | `CL-TELEGRAM-PHONE` (улика 6) | Телеграмму продиктовали по телефону отсюда, в {telegram_time} | The telegram was dictated by telephone from here, at {telegram_time} | |
| card.cl_grimm_letters | `CL-GRIMM-LETTERS` (улика 9) | Письма «Гримма» с 1927 года: деньги за копии чертежей, рег. № {felix_reg_no} | Letters from Grimm since 1927: money for copies of drawings, Reg. No. {felix_reg_no} | единственное место «Гримма» вне писем |
| card.cl_tarn_1901 | `CL-TARN-1901` | Валик 1901 года: Тарн и «О.» — первые часы с совой | The 1901 cylinder: Tarn and 'O.' — the first owl clock | |
| card.cl_song_order | `CL-SONG-ORDER` | Песенка для В.: {song_order} | The song for V.: {song_order} | шаблон 6.6 |
| card.cl_box_clock | `CL-BOX-CLOCK` | В салоне шкатулка-домик играет мелодию часов холла | In the music room, the little house box plays the hall clock's tune | LL-3 |
| q.sec_call | `Q-SEC-CALL` | Кто звонил отсюда в {telegram_time}? | Who telephoned from here at {telegram_time}? | вопрос, без имени |
| q.punch_card.closed | `Q-PUNCH-CARD` закрыт | «Полночь» прочитала карту и отдала пластину | Midnight read the card and gave up a plate | |
| fact.felix.upstairs | «Люди → Феликс», `KIT-Z8-011` | После ужина ушёл к себе наверх, в восточное крыло: «бумаги к утру» | After supper went up to his room in the east wing: 'papers for the morning' | |
| fact.martha.night | «Люди → Марта», `KIT-Z8-002` | На ночь запирает парадную, ключ у неё; лампы гасит в одиннадцать | Locks the front door at night and keeps the key; puts the lamps out at eleven | |
| nb.margin.telegram | после `SEC-03` | «Сдал на телеграфе сам». А окно было закрыто. | 'Handed it in myself.' Yet the counter was shut. | карандаш |
| nb.margin.safe_letters | после `SEC-02` | Номер вместо имени. Где я его ещё увижу? | A number instead of a name. Where else will I see it? | вопрос (`PASS-04`, акт V); v0.1.1: был `nb.margin.letters` — ключ занят зоной 6 (письма Берты) |
| snap.midnight_poses | `SNAP-MIDNIGHT-POSES` | Позы «Полночи» | Midnight's poses | |
| snap.mus_1893 | `SNAP-MUS-1893` | Валик года рождения В. | The cylinder from V.'s birth year | без числа |
| nb.casepage.zone8 | страница дела, после `EV-ZONE8-END` | 16 октября, вечер. «Полночь» отдала пластину к двери секретаря. Телеграмму нотариусу продиктовали по телефону из его кабинета. Ключ от детской — из пианолы, но в детской темно. | 16 October, evening. Midnight gave up the plate for the secretary's door. The telegram to the notary was dictated by telephone from his office. The nursery key came from the pianola, but the nursery is dark. | |
| nb.casepage.zone8.safe | строка, если решён `SEC-02` | В сейфе — письма до востребования с номером вместо имени. | In the safe — poste restante letters with a number instead of a name. | |

### 7.2. Поля карточек (`.where` / `.seen` / `.thought`)

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_phone_night.where | Кабинет секретаря, телефон; кухня, книга Марты | The secretary's office, the telephone; the kitchen, Martha's book |
| nb.clue.cl_phone_night.seen | В {meter_time} счётчик стоял на одном числе, сейчас — на следующем. | At {meter_time} the meter stood at one number; now it shows the next. |
| nb.clue.cl_phone_night.thought | Ночью кто-то звонил со служебной линии. Один раз. | Someone used the works line that night. Once. |
| nb.clue.cl_telegram_phone.where | Кабинет секретаря и справочник в библиотеке | The secretary's office and the directory in the library |
| nb.clue.cl_telegram_phone.seen | «ТФ» — по телефону. Номер на копии — номер этого аппарата. Окно телеграфа закрыто раньше. | 'PH' — by telephone. The number on the copy is this telephone's. The counter had shut earlier. |
| nb.clue.cl_telegram_phone.thought | В город телеграмму не возили. Её продиктовали отсюда. | Nobody took the telegram to town. It was dictated from here. |
| nb.clue.cl_grimm_letters.where | Кабинет секретаря, сейф | The secretary's office, the safe |
| nb.clue.cl_grimm_letters.seen | Три письма до востребования, с 1927 года. Имени нет, на каждом один номер. | Three poste restante letters, since 1927. No name; the same number on each. |
| nb.clue.cl_grimm_letters.thought | Кто-то годами продаёт копии чертежей. Чей номер? | Someone has been selling copies of drawings for years. Whose number? |

---

## 8. Конец зоны: дверь детской

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-NURSDOOR-Z8-A | ключ повернулся, «Полночь» не прочитана, Л и Н · thoughtful | «Отперто, но там темно. А внизу ещё ждёт "Полночь" с перфокартой.» | "Unlocked, but it's dark in there. And downstairs, Midnight is still waiting with the punch card." | |
| DLG-NURSDOOR-Z8-B | `SEC-03` не решена, Л и Н · thoughtful | «Отперто, но там темно. А кабинет секретаря я ещё не разобрала.» | "Unlocked, but it's dark in there. And I haven't finished with the secretary's office." | без «телеграммы»: копирка могла быть не найдена |
| DLG-NURSDOOR-Z8-C | Ф-IV-1 не закрыта, Л и Н · thoughtful | «Отперто, но там темно. А сейф секретаря всё ещё заперт.» | "Unlocked, but it's dark in there. And the secretary's safe is still locked." | |
| DLG-NURSDOOR-Z8-H | любое незакрытое, С · calm | «Темно. А внизу у меня ещё не всё.» | "Dark. And there's still something left for me downstairs." | spec 7.3 |
| DLG-END8-001 | всё закрыто, дверь приоткрылась · thoughtful | «Ключ повернулся. За дверью — темнота и запах пыли.» | "The key turns. Beyond the door — darkness and the smell of dust." | |
| DLG-END8-002 | следом · calm | «Выключателя нет. Без лампы туда не пойду.» | "No light switch. I won't go in without a lamp." | задел зоны 9 (фонарь Иды) |
| DLG-END8-003 | часы холла бьют десять · calm | «Десять. Длинный день. Детская подождёт, пока я найду лампу.» | "Ten o'clock. A long day. The nursery can wait until I find a lamp." | без предчувствия → `UI-END8-*` |

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g29 | `G-29` | «Полночь» и перфокарта | Midnight and the punch card |
| goal.g29.where | Л, Н | «Полночь» — в кабинете Тарна; кабинет пуст | Midnight — in Tarn's study; the study is empty |
| goal.g29.hard | С | Что прочтёт «Полночь»? | What will Midnight read? |
| goal.g30 | `G-30` | Фонограф в салоне | The phonograph in the music room |
| goal.g30.where | Л, Н | Музыкальный салон — за гостиной; рукоять у меня | The music room — through the drawing room; I have the crank |
| goal.g30.hard | С | Что на валике? | What is on the cylinder? |
| goal.g31 | `G-31` | Смежная дверь | The connecting door |
| goal.g31.where | Л, Н | Смежная дверь — в кабинете Тарна, пластина у меня | The connecting door — in Tarn's study; I have the plate |
| goal.g31.hard | С | Куда подходит пластина? | Where does the plate fit? |
| goal.g32 | `G-32` | Кабинет секретаря | The secretary's office |
| goal.g32.where | Л, Н | Кабинет секретаря — за смежной дверью | The secretary's office — through the connecting door |
| goal.g32.hard | С | Как на самом деле ушла телеграмма нотариусу? | How was the telegram to the notary really sent? |
| goal.g32.safe | подпункт, Л и Н, если Ф-IV-1 открыта | Сейф секретаря | The secretary's safe |
| goal.g33 | `G-33` | Песенка для В. | The song for V. |
| goal.g33.where | Л, Н | Пианола и шкатулки — в салоне | The pianola and the music boxes — in the music room |
| goal.g33.hard | С | Как доиграть песенку? | How can the song be played to the end? |
| goal.g34 | `G-34` | Детская | The nursery |
| goal.g34.where | Л, Н | Детская — в галерее, ключ у меня | The nursery — off the gallery; I have the key |
| goal.g34.hard | С | Что за дверью детской? | What is behind the nursery door? |

`goal.g32.hard` (v0.1.1): без названия комнаты — цель называет вопрос, а не место. О телеграмме игрок знает с зоны 1 (слова Феликса).

---

## 10. «Почему», ошибки, реакции, подсказки

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-STUDY-05 | `STUDY-05` | «Левое крыло — что: число и знак. Правое — куда смотрят зубцы. "Повтор" — тот же знак ещё раз.» | "The left wing says what: a number, a sign. The right says which way the teeth point. 'Repeat' — the same sign again." | |
| LOGIC-SEC-01 | `SEC-01` | «Вдавленный след виден, когда свет идёт низко и сбоку к штрихам.» | "Indented writing shows when the light comes low and from the side of the strokes." | |
| LOGIC-SEC-02 | `SEC-02` | «Его точки — его чернилами. Порядок — его неделя, а не календарная.» | "His dots — in his ink. The order — his week, not the calendar's." | |
| LOGIC-SEC-03 | `SEC-03` | «"ТФ" — по телефону. Номер на копии — этого аппарата. Счётчик сдвинулся один раз. Окно в городе было закрыто.» | "'PH' — by telephone. The number on the copy is this telephone's. The meter moved once. The counter in town was shut." | |
| LOGIC-MUS-01 | `MUS-01`, Л и Н | «Скорость — как на коробке валика.» | "The speed — as marked on the cylinder's box." | |
| LOGIC-MUS-01-H | `MUS-01`, С | «{box_mark_rpm} оборотов в минуту — это {answer_rps} в секунду.» | "{box_mark_rpm} turns a minute is {answer_rps} a second." | `answer_rps` = `PZ-MUS-01.hard.answer` |
| LOGIC-MUS-02 | `MUS-02` | «Валики подписаны годом. Шкатулки записаны в год рождения В., а год — на портрете Тарна.» | "The cylinders are labelled by year. The music boxes were recorded in V.'s birth year, and the year is on Tarn's portrait." | |
| LOGIC-MUS-03 | `MUS-03` | «Песенка — шкатулки в порядке Тарна. Вырезанное — с их донец. Часы холла — другая песня.» | "The song is the boxes in Tarn's order. The missing pieces come from their bases. The hall clock is another tune." | |

### 10.2. Реакции на ошибку (`FB-*`)

Л — реплики ниже. Н и С — поведение вещи, пауза 3 → 6 → 10 с или «уверенность». `SEC-01` ошибок не имеет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-STUDY05-E | Л, вставка в гнезде не щёлкнула | «Эта вставка не щёлкнула.» | "That insert didn't click." | |
| FB-STUDY05-N | Н, С, «Проверить» неверно | «Крылья сложились. Защёлка не идёт.» | "The wings fold. The catch won't close." | + пауза |
| FB-SEC02-E | Л, кольцо не щёлкнуло | «Это кольцо не щёлкнуло.» | "That dial didn't click." | |
| FB-SEC02-N | Н, С | «Ригель не идёт.» | "The bolt won't move." | + пауза |
| FB-SEC03-E | Л, фишка отскочила | «Документ говорит другое.» | "The papers say otherwise." | |
| FB-SEC03-N | Н, С, лист целиком неверно | «Что-то не сходится с бумагами.» | "Something doesn't match the papers." | − уверенность |
| FB-MUS01-E | Л, стрелка на регуляторе | «Голос не тот. Стрелка показывает, в какую сторону.» | "The voice is wrong. The needle shows which way." | |
| FB-MUS01-N | Н, С | «Голос плывёт и обрывается.» | "The voice wavers and breaks off." | + пауза |
| FB-MUS02-E | Л, кольцо не на месте | «Это кольцо не на месте.» | "That ring is in the wrong place." | |
| FB-MUS02-N | Н, С, нет такого года | «Барабан сделал круг — захват пустой.» | "The drum goes round once — the holder comes back empty." | + пауза |
| FB-MUS03-E | Л, не та фраза в пропуске | «Не та фраза — ролик её стёр.» | "Wrong phrase — the roll has wiped it." | |
| FB-MUS03-N | Н, С, ролик сбился | «Ролик сбился в конце.» | "The roll stumbles at the end." | + пауза |
| FB-P26-N | смежная дверь, не тот предмет | «Скважина плоская. Тут нужна пластина.» | "The keyhole is flat. It needs a plate." | + 3 с |
| FB-P28-N | дверь детской, не тот предмет | «Не подходит. Нужен свой ключ.» | "It doesn't fit. It needs its own key." | + 3 с |

### 10.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`. У `SEC-01` ошибок нет — `-3` не пишется.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-STUDY05-1 | clean · smile | «Сова дочитала, рамка щёлкнула. Почти как в книгах — только там сыщикам не помогают совы.» | "The owl finished reading, the frame clicked. Almost like in books — only there, owls don't help detectives." |
| REACT-STUDY05-2 | story · thoughtful | «Пластина к двери секретаря — у Тарна в сове. Для кого он её берёг?» | "A plate for the secretary's door — kept inside Tarn's owl. Who was he keeping it for?" |
| REACT-STUDY05-3 | after_errors · calm | «Левое — что, правое — куда. А я путала, где у совы лево.» | "Left says what, right says where. And I kept muddling which side is the owl's left." |
| REACT-SEC01-1 | clean · calm | «Свет сбоку — и бумага заговорила.» | "Light from the side — and the paper spoke." |
| REACT-SEC01-2 | story · thoughtful | «Бланк сожгли, а копирку бросили в корзину. Торопились — или не подумали?» | "The form was burned, but the carbon went in the basket. In a hurry — or didn't think?" |
| REACT-SEC02-1 | clean · calm | «Щёлкнуло с первого раза. Педантов читать легко — они не отступают от правил.» | "It clicked first time. Sticklers are easy to read — they never break their own rules." |
| REACT-SEC02-2 | story · thoughtful | «Письма под замком, а имени на них нет. Для кого этот номер?» | "Letters under lock and key, and no name on them. Who is that number for?" |
| REACT-SEC02-3 | after_errors · calm | «Я верила календарю, а надо было — чернилам.» | "I trusted the calendar when I should have trusted the ink." |
| REACT-SEC03-1 | clean · calm | «Отметка, номер, счётчик, часы окна. Сошлось — как столбцы у отца.» | "The mark, the number, the meter, the counter hours. It balances — like Father's columns." |
| REACT-SEC03-2 | story · thoughtful | «Телеграмму продиктовали отсюда в {telegram_time}. Кто сидел в этой комнате?» | "The telegram was dictated from here at {telegram_time}. Who was sitting in this room?" |
| REACT-SEC03-3 | after_errors · calm | «Я слишком верила словам. Бумаги, Клара. Бумаги.» | "I trusted words too much. Papers, Clara. Papers." |
| REACT-MUS01-1 | clean · smile | «Голос Тарна — живой, без хрипа. Скорость с первой попытки. Ну, почти с первой.» | "Tarn's voice — alive, not a crackle. The right speed first time. Well, nearly first." |
| REACT-MUS01-2 | story · thoughtful | «"Мы с О." Он говорил о нём тепло. Почему же потом молчал тридцать лет?» | "'O. and I.' He spoke of him warmly. So why thirty years of silence afterwards?" |
| REACT-MUS01-3 | after_errors · calm | «То писк, то бас. А метка на коробке была с самого начала.» | "Now a squeak, now a growl. And the mark on the box was there all along." |
| REACT-MUS02-1 | clean · calm | «Барабан повернулся и подал нужный валик.» | "The drum turned and brought the right cylinder." |
| REACT-MUS02-2 | story · thoughtful | «Тарн молодой и смешливый. Помнит ли его таким Вероника?» | "Tarn, young and full of laughter. Does Veronica remember him like that?" |
| REACT-MUS02-3 | after_errors · calm | «Год я знала. Спотыкалась на кольцах.» | "I knew the year. It was the rings I stumbled over." |
| REACT-MUS03-1 | clean · smile | «Песенка доиграна, ящичек выехал. Я, оказывается, играю на пианоле. Одним пальцем.» | "The song is played through, the drawer slides out. It turns out I play the pianola. With one finger." |
| REACT-MUS03-2 | story · thoughtful | «Подарок для В. — ключ от детской. Когда Тарн его сюда положил?» | "A present for V. — the nursery key. When did Tarn put it here?" |
| REACT-MUS03-3 | after_errors · calm | «Шкатулки пели верно. Сбивалась я.» | "The music boxes sang true. I was the one who stumbled." |

Самолюбование: кабинет Тарна — `REACT-STUDY05-1`; салон — `REACT-MUS01-1` (`MUS03-1` — шутка над собой, не похвала); кабинет секретаря — нет. Отец — `REACT-SEC03-1`, один раз в зоне.

### 10.4. Подсказки «Мысли» (только навигация)

Тексты одни для Л и Н; на С кнопки нет. Без значений, порядка и способа; без «здесь» и «рядом». Где формулировка spec 8.3 давала способ, она заменена (13 п. 1).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-STUDY05-A1 | `G-29` | «Кабинет Тарна пуст. "Полночь" и перфокарта.» | "Tarn's study is empty. Midnight and the punch card." | |
| HINT-NAV-STUDY05-P1 | точно | «Крышка в основании совы — на ней гравировка.» | "The lid in the owl's base — there's an engraving on it." | источник, не правило |
| HINT-NAV-STUDY05-M-SIGNS | нет страницы под рукой | «Таблица знаков — в блокноте.» | "The table of signs is in my notebook." | |
| HINT-NAV-P26-A1 | `G-31` | «Пластина — к смежной двери в кабинете Тарна.» | "The plate — for the connecting door in Tarn's study." | |
| HINT-NAV-SEC01-A1 | `G-32`, копирка не найдена | «Корзина у стола секретаря.» | "The basket by the secretary's desk." | |
| HINT-NAV-SEC01-P1 | точно | «Копирка — на стол, под лампу.» | "The carbon — onto the desk, under the lamp." | было «пониже и сбоку» (13 п. 1) |
| HINT-NAV-SEC03-A1 | `G-32`, есть копия | «Отметка на копии. Справочник телеграфа — в библиотеке.» | "The mark on the copy. The telegraph directory is in the library." | |
| HINT-NAV-SEC03-P1 | точно | «Счётчик на аппарате и книга Марты.» | "The meter on the telephone, and Martha's book." | |
| HINT-NAV-SEC03-M-LEDGER | нет страницы под рукой | «Страница из книги Марты — в блокноте.» | "The page from Martha's book is in my notebook." | |
| HINT-NAV-SEC02-A1 | подпункт `G-32`, Ф-IV-1 открыта | «Сейф секретаря.» | "The secretary's safe." | |
| HINT-NAV-SEC02-P1 | точно | «Календарь, ежедневник и расписание на стене.» | "The calendar, the appointment book and the schedule on the wall." | |
| HINT-NAV-MUS01-A1 | `G-30` | «Салон. Фонограф без рукояти.» | "The music room. The phonograph without its crank." | |
| HINT-NAV-MUS01-P1 | точно | «Коробка от валика на шкафу.» | "The cylinder's box on the cabinet." | |
| HINT-NAV-MUS02-A1 | после `MUS-01` | «Шкаф с валиками под фонографом.» | "The cylinder cabinet under the phonograph." | было «подписаны годом» (13 п. 1) |
| HINT-NAV-MUS02-P1 | точно | «Табличка у шкатулок.» | "The plate by the music boxes." | |
| HINT-NAV-MUS02-M-PORTRAIT | нет `SNAP-GAL-TARN` | «Портрет Тарна в галерее.» | "Tarn's portrait in the gallery." | |
| HINT-NAV-MUS03-A1 | `G-33` | «Пианола в салоне.» | "The pianola in the music room." | |
| HINT-NAV-MUS03-P1 | точно | «Донца шкатулок в витрине.» | "The bases of the music boxes in the cabinet." | |
| HINT-NAV-G34-A1 | `G-34` | «Ключ — к детской в галерее.» | "The key — for the nursery off the gallery." | |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.key_plate | сумка | Ключ-пластина | Key plate | |
| item.key_plate.desc | осмотр | Плоская латунная пластина из квадратных вставок. Отдала «Полночь». | A flat brass plate made of square inserts. Midnight gave it up. | |
| item.nursery_key | сумка | Ключ от детской | Nursery key | |
| item.nursery_key.desc | осмотр | Старый ключ с биркой «Детская», рукой Тарна. Из ящичка пианолы. | An old key with a tag reading 'Nursery' in Tarn's hand. From the pianola's little drawer. | |
| room.secretary | подпись, карта | Кабинет секретаря | Secretary's office | |
| room.salon | подпись, карта | Музыкальный салон | Music room | |
| vp.VP-SEC-1 | точка | Кабинет секретаря | Secretary's office | |
| vp.VP-MUS-1 | точка | Музыкальный салон | Music room | |
| exit.to_secretary | переход | В кабинет секретаря | Into the secretary's office | |
| exit.to_study_from_sec | переход | В кабинет Тарна | Into Tarn's study | |
| exit.to_salon | переход | В салон | Into the music room | |
| end.zone.LOC-SEC | «Не осмотрено:» | кабинет секретаря | the secretary's office | |
| end.zone.LOC-SALON | то же | музыкальный салон | the music room | |
| slice.08.title | заголовок зоны | Вечер: «Полночь», кабинет секретаря, салон | Evening: Midnight, the secretary's office, the music room | |
| pz.title.PZ-STUDY-05 | экран | «Полночь» читает карту | Midnight reads the card | |
| pz.title.PZ-SEC-01 | экран | Копирка | The carbon | |
| pz.title.PZ-SEC-02 | экран | Сейф секретаря | The secretary's safe | без «Гримма» |
| pz.title.PZ-SEC-03 | экран | Телеграмма нотариусу | The telegram to the notary | время — не в заголовке |
| pz.title.PZ-MUS-01 | экран | Фонограф без рукояти | The phonograph without a crank | |
| pz.title.PZ-MUS-02 | экран | Валик года рождения | The birth-year cylinder | |
| pz.title.PZ-MUS-03 | экран | Пианола и шкатулки | The pianola and the music boxes | |
| cu.open.PZ-STUDY-05 | кнопка | Вставить карту | Insert the card | |
| cu.open.PZ-SEC-01 | то же | Под лампу | Under the lamp | |
| cu.open.PZ-SEC-02 | то же | Крутить кольца | Turn the dials | |
| cu.open.PZ-SEC-03 | то же | Свести бумаги | Put the papers together | |
| cu.open.PZ-MUS-01 | то же | Поставить рукоять | Fit the crank | |
| cu.open.PZ-MUS-02 | то же | Набрать год | Set the year | |
| cu.open.PZ-MUS-03 | то же | Сесть за пианолу | Sit at the pianola | |
| pz.study05.repeat | кнопка | Повторить | Repeat | сова читает снова |
| pz.study05.check | кнопка | Проверить | Check | |
| pz.study05.take | кнопка | Взять | Take | |
| pz.sec01.lamp_around | управление | Лампа по кругу | Lamp around | |
| pz.sec01.lamp_height | управление | Высота лампы | Lamp height | |
| pz.sec01.high | положение | Высоко | High | |
| pz.sec01.mid | положение | Средне | Middle | |
| pz.sec01.low | положение | Низко | Low | |
| pz.sec02.open | кнопка | Открыть | Open | |
| pz.sec03.row1 | фраза 1 | Отметка «ТФ» значит: … | The mark 'PH' means: … | |
| pz.sec03.row2 | фраза 2 | Принята в … | Received at … | фишки — время из values |
| pz.sec03.row3 | фраза 3 | С аппарата: … | From the telephone: … | |
| pz.sec03.row4 | фраза 4, Н и С | После {meter_time} 14-го со служебной линии звонили: … | After {meter_time} on the 14th, the works line was used: … | |
| pz.sec03.row5 | фраза 5, С | Окно телеграфа в городе закрыто с … | The town telegraph counter is shut from … | фишки — время из values |
| pz.sec03.rowv | вывод | Значит: … | So: … | |
| chip.sec03.phone | фишка фразы 1 | принято по телефону | taken by telephone | верная |
| chip.sec03.counter | то же | подано лично в окне | handed in at the counter | Л, Н, С |
| chip.sec03.urgent | то же | срочная | urgent | Л, Н, С |
| chip.sec03.advice | то же | с уведомлением о вручении | with advice of delivery | Н, С |
| chip.sec03.reply | то же | ответ оплачен | reply paid | Н, С |
| chip.sec03.night | то же | по ночному тарифу | at the night rate | Н, С |
| chip.sec03.transit | то же | транзитная | passing in transit | С |
| chip.sec03.letter | то же | по письму | sent on by letter | С |
| chip.sec03.works_line | фишка фразы 3 | служебная линия, кабинет секретаря | the works line, the secretary's office | верная |
| chip.sec03.hall_phone | то же | общий телефон в холле | the shared telephone in the hall | Л, Н, С |
| chip.sec03.town_phone | то же | телефон в городе | a telephone in town | Н, С |
| chip.sec03.never | фишка фразы 4 | ни разу | not once | |
| chip.sec03.once | то же | один раз | once | верная |
| chip.sec03.twice | то же | два раза | twice | |
| chip.sec03.v_counter | фишка вывода | сдали в городе лично | handed in in person in town | |
| chip.sec03.v_town | то же | продиктовали из города по телефону | dictated by telephone from town | |
| chip.sec03.v_here | то же | продиктовали отсюда, с этого аппарата | dictated from here, on this telephone | верная |
| pz.mus01.wind | кнопка | Завести | Wind | |
| pz.mus02.load | рычаг | Подать | Load | |
| pz.mus03.play | кнопка | Играть | Play | |
| pz.mus03.reset | кнопка | Сбросить | Reset | |
| pz.mus03.take | кнопка | Взять | Take | |
| pz.boxes.turn | крупный план витрины | Перевернуть | Turn over | |
| pz.boxes.wind | то же | Завести | Wind | |
| topic.cord8.salon | тема доктора | Салон | The music room | |
| topic.martha.night | тема Марты | Ночь | The night | |
| topic.martha.felix | тема Марты | Господин Ром | Mr Rom | |
| UI-END8-01 | заголовок | Конец зоны 8 | End of zone 8 | |
| UI-END8-02 | подзаголовок | Тот же вечер — следующая зона | The same evening — next zone | зона 9 продолжает вечер |
| UI-END8-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` — `stats_total` |
| UI-END8-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END8-05 | бонусы остались | Остались необязательные загадки. Закончить вечер здесь? | Some optional puzzles are left. End the evening here? | `confirm_if_unsolved` |
| UI-END8-06 | кнопка | Закончить | End it here | |
| UI-END8-07 | кнопка | Остаться | Stay | |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Замечание |
|---|---|---|
| `STUDY-05` | позы — на самой сове (повтор бесплатно, снимок); легенда — часы холла; знаки 1–7 — блокнот; «куда зубцами» — гравировка на крышке (`DLG-STUDY-Z8-005`) | ✓ знак 8 не нужен |
| `SEC-01` | физика света на экране; Л и Н — `DLG-SEC-021`; С — `DLG-SEC-024-H` «где отметка?» | ✓ ответа нет — исследование |
| `SEC-02` | «мои точки, по порядку расписания» — памятка; фиолетовые чернила — расписание и ежедневник; дни недели — шапка календаря | ✓ кружки на С — не «точки» (памятка) |
| `SEC-03` | значение «ТФ» и номер рядом с отметкой — справочник; номер — табличка аппарата; 0412 — книга Марты; часы окна — справочник | ✓ одна фишка на фразу (spec 6.4) |
| `MUS-01` | метка на коробке; на С — перевод «в минуту → в секунду» | ✓ |
| `MUS-02` | табличка «записал в год, когда она родилась»; год — дата холста и табличка портрета (зона 3); формат «ярлык = год» — валик 1901 (`DLG-MUS-015/016`) | ✓ год вслух нигде не звучит |
| `MUS-03` | порядок — `DLG-TARN-1893-003`; фразы — донца; домик и барабанщик Тарном не названы | ✓ см. 12.1 |

### 12.1. Приметы шкатулок на С — единственность (RU и EN)

Фигурки на С: птица (в полёте), мельница, кораблик, сова (сидит), карусель (с лошадками), барабанщик, домик с часами.

| Примета RU | Примета EN | Подходит | Не подходит, почему |
|---|---|---|---|
| что мелет муку | the one that grinds flour | мельница | у остальных нет жерновов |
| что видит в темноте | the one that sees in the dark | сова | домик «не спит» ночью (часы), но глаз у него нет — поэтому «видит», а не «не спит» (spec 6.7 предлагал «не спит ночью» — двусмысленно с домиком) |
| что летит | the one in flight | птица | сова на фигурке сидит; к тому же «видит в темноте» уже забрала сову — сопоставление одно в любом прочтении |
| где лошадки скачут по кругу | the one with horses going round | карусель | spec предлагал «что кружит» — у мельницы тоже кружат крылья; заменено |
| что плывёт по воде | the one that floats on water | кораблик | spec «что плывёт»; в EN "sails" — двусмысленно с крыльями мельницы (sails), поэтому "floats on water" |

Барабанщик и домик не подходят ни под одну примету в обоих языках. Каждая примета — ровно одна фигурка; при любом порядке чтения сопоставление пять → пять единственное.

### 12.2. Сюжет

- никто не называет Феликса виновным; «лжёт» нет; «сдал сам» — «не сходится» (`DLG-SEC-052`);
- «ходы», «смазка», «23:30», «Хальд», кража — нет;
- «Гримм» — только письма и `card.cl_grimm_letters`;
- Тарн на валике 1893 года не говорит о детской как месте ключа и о 1931 годе; песенку не играет;
- ужин и конец зоны — без предчувствия.

---

## 13. Предложения правок spec v0.1 (сценарист spec не менял)

1. **8.3, подсказки, которые дают способ.** `SEC-01` P «Лампа — пониже и сбоку» — это способ решения, а не навигация (на Л и Н способ и так даёт `DLG-SEC-021`). Заменено на «Копирка — на стол, под лампу». `MUS-02` A «подписаны годом» — правило загадки; заменено на «Шкаф с валиками под фонографом».
2. **6.7, приметы С.** «что не спит ночью» → «что видит в темноте» (домик с часами тоже «не спит»); «что кружит» → «где лошадки скачут по кругу» (крылья мельницы тоже кружат); «что летает днём» → «что летит» (поза фигурки); «что плывёт» → «что плывёт по воде» (EN "sails" = крылья мельницы). Таблица 12.1. В 13.2 п. 6 добавить: **сова сидит со сложенными крыльями, птица — в полёте с раскрытыми, у карусели — лошадки**.
3. **10.1, `decoy_b` и числа в кабинете (5.5).**
   - Разбить `decoy_b` на `{day, time}` (подстановки `{decoy_day}`, `{decoy_time}`); отметка — текстом по языку (ЛЧ / CT), в релизе тоже «лично в окне».
   - Тестовый день обманки 2 совпадает с фиолетовой точкой Л (2). Предлагаю день, которого нет ни в одних `felix_dots`, например 8.
   - Точка Л 14 совпадает с датой телеграммы на копирке (14 окт., сюжет). Ответа это не ломает, но выглядит как подсказка. Предлагаю на Л 14 → 21 (тоже среда), ответ 2 · 5 · 21.
   - В 5.5 записать исключение: даты шапок на копирке (14 окт., `{decoy_day}`) — не декор.
4. **Регистрационный номер `felix_reg_no` = «Р-17/27».** Буква «Р» кириллическая: в EN-сборке её надо писать латинской R либо оставить в номере только цифры. Номер — ответ `PASS-04`, поэтому формат стоит решить сейчас. Вторая мелочь: 17 и 27 есть и в календаре (17 — чёрная точка Тарна). Письма видны только после `SEC-02`, так что это не ломает, но лучше без дней месяца.
5. **Новые значения:** `PZ-SEC-02.all.grimm_sums: {a, b, c}`. Предлагаю тест: **a = 600** (это `sum_altered − sum_true` счёта `ARCH-04`, 1840 − 1240: библия 6.4, «суммы совпадают с недостачами»), b = 450, c = 800. Годы писем 1927 / 1929 / 1931 — сюжет, один в test и release. В релизе счёт 1928 года: совпадение суммы — только если ЛД захочет; Клара его не проговаривает.
6. **Имена подстановок без цифр:** `PARAM_RE` в sync видит только `[a-z_]`. Поэтому `grimm_sum_a/b/c`, `decoy_day`, `decoy_time`, `answer_rps`, `song_order` (а не `sum_1`, `box_1`).
7. **Кабинет секретаря тёмный до входа.** Spec 4.2 даёт горящую лампу, а 4.4 — тёмную щель под дверью из коридора. Свести так: лампу зажигает Клара (`DLG-SEC-002`), панорама SEC-1 — уже после этого. Бра у картотеки — тоже от выключателя.
8. **`{song_order}` — шаблон в голосе Тарна.** При озвучке строку `DLG-TARN-1893-003` записывают отдельно для test и release и для трёх уровней (Л, Н, С). Иначе её надо собирать из озвученных кусков `box.*`. Решить звукорежиссёру. Пока — субтитры.
9. **`CL-PHONE-NIGHT`, его поле `.seen` и фраза 4 `SEC-03`: время записи счётчика — `{meter_time}`** (v0.1.1, по вопросу программиста). Нужен ключ values, например `DOC-MARTHA-LEDGER.meter_time` (тест 21:00). В зоне 2 это время пока стоит в тексте (`code.meter`, `chron.2100`); если ключ появится, их стоит перевести на него же.
10. **П27 и библия.** Библия 7.2 говорит «изнутри можно выйти», spec — выхода нет (`DLG-SEC-060`: «заперто на ключ»). Тексты — по spec; библию поправлю в v7.1 (замок под ключ с обеих сторон).
11. **7.1, Феликс:** «ушёл к себе **наверх, в восточное крыло**» (0.1 п. 1). Его комната — вне вида с GAL-1, двери в кадре нет. Добавить в 7.1 и в библию 5.
12. **9, новые ID:**
    - `DLG-Z8-002`, `DLG-STUDY-Z8-006/007/020`, `DLG-CORR-Z8-001`, `DLG-SEC-010B`, `-025`, `-031`, `-041`;
    - `DLG-LIV-Z8-SALON`, `DLG-MUS-017`, `-020B`, `-023`, `-030B`;
    - `DLG-CORD8-001/010/011/012/090`, `DLG-KIT-Z8-001…011`;
    - `FB-P26-N`, `FB-P28-N`, `LOGIC-MUS-01-H`;
    - ключи `wd.*`, `box.*`, `song.join`, `chip.sec03.*`, `doc.sec.*`, `doc.lib.handbook.*`, `plate.sec.phone`, `mus.*`.
13. **Программисту (sync):** добавить зону 8 в `LATER_ZONES` (`first: "## 1. Вход"`, `end: "## 11. Строки интерфейса"`), как зону 7. Проверить конфликт `goal.*`, `wd.*` с прежними зонами.
14. **`DLG-MUS-010`** spec даёт «до условия» (рукояти нет). В зоне 8 рукоять у Клары всегда (зона 6), поэтому строка звучит один раз при первом касании и сразу ведёт к `item_gate`.

---

## 14. Запрещённые слова — проверка сборки, зона 8 (расширение `slice-07-texts.md` 14)

Регулярные выражения — Python `re`, `IGNORECASE | UNICODE`. Область — игровые строки зоны 8 (RU/EN), включая документы, карточки, подсказки, реакции.

| # | RU | EN | Что ловит | Исключения |
|---|---|---|---|---|
| 1 | `смаз\w*` · `масл\w*` | `grease\w*` · `oil\w*` · `lubric\w*` | смазка до акта V | нет |
| 2 | `потайн\w*\s+ход\w*` · `ход\w*\s+в\s+стен\w*` | `secret\s+passage\w*` · `passage\w*\s+in\s+the\s+wall\w*` | ходы | нет |
| 3 | `23[:.]30` | `23[:.]30` · `11[:.]30\s*p\.?m` | возвращение Феликса | нет |
| 4 | `Феликс\w*\|Ром\w*` в одной строке с `виноват\w*\|украл\w*\|сжёг\|сжег\|подделал\w*\|лж[её]т\|продаёт\|продает` | `Felix\|Rom` с `guilty\|stole\|burn(ed\|t)\|forged\|lie[sd]?\|lying\|sells?` | обвинение | нет |
| 5 | `Гримм\w*` | `Grimm\w*` | улика 9 | только ключи `doc.sec.grimm.*` и `card.cl_grimm_letters` |
| 6 | `Хальд\w*` | `Hald\b` | звонок акта V | нет |
| 7 | `Волн\w*` (знак) | `\bWave\b` (знак) | знак 8 до детской | нет |
| 8 | в `DLG-TARN-1893-*`: `детск\w*` · `ключ\w*` · `1931` | `nurser\w*` · `\bkey\w*` · `1931` | валик о месте ключа | нет |

### 14.1. Ложные срабатывания

- «Ром» — фамилия: «господин Ром» в `DLG-CORR-Z8-001`, `DLG-SEC-011/052/060`, `DLG-KIT-Z8-010` — без пары из правила 4.
- «ключ» вне валика 1893 года — допустим («ключ-пластина», «ключ от детской», «ключик завода»).
- «Ром секретарь» на копирке — подпись, не обвинение.
- EN "lie" в смысле «лежать» в текстах зоны 8 нет.

### 14.2. Что сейчас в текстах зоны 8 (проверено вручную)

- «Гримм» — только `doc.sec.grimm.1/2/3` и `card.cl_grimm_letters`; `DLG-SEC-045` говорит «одной фирмы».
- «смазка», «ходы», «23:30», «Хальд», «Волна» — нет.
- Валик 1893 года: «ящичек отдаст подарок» — без «ключа» и «детской».
