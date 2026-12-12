# Зона 5 «Утро дня 2: мастерская, солнечные часы, часовня» — тексты RU/EN

Статус: **v0.3 (12.12.2026), сценарист, черновик.** v0.3 — по сборке программиста: строки пера 4 (`item.feather4`, `.desc`, `nb.margin.feather4`, `DLG-CHAP-032`), метки мастеров `mark.*`, кочерга `DLG-LIV-110`; ответы — 0.4. v0.2 — по spec **v0.3**: строка чтения тени убрана; `DLG-MAZE-112`, `-114`, `LOGIC-MAZE-03`, `LOGIC-CHAP-01` — под три кольца; замок часовни — `DLG-MAZE-114`, сова у черты — `DLG-MAZE-113`; EN `WORK0-001` "discs"; документы `DOC-MAZE-GUARDS`, `DOC-CHAP-ALTAR`, `DOC-WORK-OWL`; раздел 13 — запрещённые слова для проверки сборки. v0.1 написана по `docs/levels/slice-05-spec.md` **v0.1** и решению директора 59 (`docs/00-brief.md`). Механика, ID узлов и значения берутся из spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID перечислены в разделе 12.
Опоры:
- библия **v6.8**: 4 — Ида, Вельд; 5 — утро дня 2; 6.1; 6.2; 6.7 — F4; 7.2 — П09, П10, П25; 7.4 — локации 14, 16, 18; 9.1; 10; 13.1; 13.6; 13.10;
- `docs/story/dialogue-style.md`;
- `slice-04-texts.md` v1.2 — формат и словарь.

## 0. Правила файла

- **Формат** — как `slice-04-texts.md` 0.
  - Реплики: `ID | Контекст | RU | EN | Заметка`.
  - Строки интерфейса и документы: `Ключ | Где | RU | EN | Заметка`.
  - Символа `|` в текстах нет.
- **Числа.** Значения загадок в текст не вписаны: знаки колёс, полоска, знаки постаментов и плит, сторона тени, направление чтения. Это подстановки `{param}` из `values`; названия знаков — ключи `sign.*`. Сюжетные числа пишутся словами или годом, как в зонах 1–4: «девять», «полдень», «двенадцать», «седьмое октября», годы доски «1864–1902», «Мастерская, 1901». Эти годы одни в test и release (библия 4, Вельд).
- **Голос Клары.**
  - Наблюдение плюс вопрос.
  - Самолюбование — не чаще одной реплики из пяти на локацию, всегда с поправкой.
  - Версии — «карандашом».
- **Чего Клара не говорит в зоне 5:**
  - «Феликс», «ходы», «смазка», «23:30»;
  - «соавтор», «внучка», «Вельд» рядом с Идой;
  - что Ида — «В.» или что брошь «принадлежала» Вельду. Связь «Ида — Вельд» — доска `CASE-03` зоны 6.
- **Фамилия Иды** нигде в зоне не звучит и не пишется (библия v6.8, 4).
- **Правило знания.**
  - Клара не называет стержень «гномоном».
  - Не знает, что статуи открывают колонну, до `MAZE-02`.
  - Не знает, что печатка — Вельда, до `CHAP-04` или до доски зоны 6. После `CHAP-03` — «печатка с маятником в квадрате».
- **Подсказки** (12.4) — только навигация.
  - **Л** — сразу.
  - **Н** — по таймеру.
  - **С** — подсказок нет; цели без адреса (`*.hard`).
- **Программисту (sync):**
  - в `sync_lines_from_spec.py` нужен раздел `TEXTS5` — тело реплик от «## 1. Утро» до «## 10. Строки интерфейса»;
  - нужен говорящий `"ИДА": "IDA"` (если его ещё нет).

### 0.1. Ответы на вопросы ЛД (spec 14.1) — коротко; канон — библия v6.8

| # | Вопрос | Решение |
|---|---|---|
| 1 | Утро дня 2 | Марта за завтраком:<br>• Вероника снова звонила в полицию — ждать до завтрашнего утра;<br>• Ида у себя;<br>• обед **в полдень** (не «в час»: конец зоны — бой двенадцати).<br>Где остальные:<br>• Вероника у себя, не появляется;<br>• доктор в гостиной;<br>• Юлиан в бильярдной;<br>• Феликс за запертой дверью.<br>Доктору и Юлиану — по одной новой реплике приветствия (`CORD-003`, `JULB-020`), остальное прежнее |
| 2 | Ида у часовни | Сцену беру.<br>• О доске Ида **не знает**: внутри не была. Тарн сказал ей у запертой двери: «Здесь я храню память об одном друге».<br>• По лабиринту ходит по своей схеме из каталога: Тарн водил её в сентябре («сад — тоже коллекция»).<br>• Сегодня пришла сама, с астрами из сада: Тарна нет, цветы больше никто не принесёт |
| 3 | Ида ночью в мастерской | Тарн днём пускал её в мастерскую «для каталога» и набирал знаки двери при ней. Код давний, не менялся.<br>Ночью 14–15, с 22 до 23, Ида пришла одна, с фонарём. Чертежей не нашла: нет описи, кольца шкафа заперты, а «главное — на просвет». Взяла перфокарту и ушла до дождя |
| 4 | Лоток шестерён | Да, у Иды. Но не тайно: Тарн сам дал ей лоток в начале октября — описать шестерни. `CL-GEARS-TAKEN` («унесли недавно») верна, это не улика против неё |
| 5 | Некролог | **Есть.** `DOC-CLIP-004` (зона 2, папка Тарна): «рейсфедер он носил в нагрудном кармане даже в праздник». В spec ID документа — `DOC-STUDY-OBIT`, надо `DOC-CLIP-004`.<br>Для «сложного» нужен вид рейсфедера в мире: он лежит у чертежа привода в мастерской (`DLG-WORK-080`) |
| 6 | Бонус колонны | Жестянка с детским рисунком: четыре стража вокруг часов, подпись детской рукой «В.» и приписка Тарна «Первой прошла стражей. Без подсказок» |
| 7 | Записки | Тексты — 6.1 и 6.4. В `DOC-PATH-004` имени Вельда нет: «печатка друга… у его доски» |
| 8 | Доска | «Оскар Вельд / 1864–1902 / Мастер. Друг. / Его руки — в каждых моих часах. / А. Т.» — без слова «соавтор» |
| 9 | Колокол | Годится. Язык Тарн снял в 1902 году, колокол «давно не звонит» (Марта). С колоколами башни (LL-3) не связан |
| 10 | Обед и П25 | Обед в полдень. Последняя реплика Марты: после обеда идёт убирать у барышни Иды, Клара может пойти с ней. П25 — «день 2, после обеда» (библия поправлена) |
| 11 | LL-1 в мастерской | Беру как необязательный осмотр ящика верстака. Эскиз совы — **силуэт без донца и знаков**, на полях строка Тарна. Не рано: акт III разрешён библией (7.5). Реплика Клары без вывода о донце |

### 0.2. Словарь зоны 5 (дополнение к `slice-04-texts.md` 0.2)

| Вещь | RU | EN | Не писать |
|---|---|---|---|
| флигель | мастерская (пристройка у восточного крыла) | the workshop | «флигель» в репликах — только Марта |
| станок | станок-шифратор, лента, полоска, колёса, бланк, «Пробить» | the cipher machine, the tape, the strip, wheels, the card, 'Punch' | «машина» |
| гномон | стержень солнечных часов; запасной стержень | the sundial's rod; the spare rod | «гномон» в репликах |
| пробки | латунные пробки, отверстия кольца, полуденная черта | brass plugs, the holes in the ring, the noon line | — |
| статуи | стражи, постаменты, медальоны, стопоры | guardians, plinths, medallions, stop pins | «статуи-стражи» в репликах — только «стражи» или «статуи» |
| метки мастеров | Сова в круге (перстень Тарна), маятник в квадрате | the owl in a circle, a pendulum in a square | «герб», «вензель» |
| печатка | печатка (из ниши) | the seal | «перстень» (перстень — у Тарна) |
| брошь Иды | брошь | the brooch | — |
| рейсфедер | рейсфедер (EN как в некрологе зоны 2) | drawing pen | «перо» (перо — Совиный путь) |
| часовня | витраж, зеркало, лимбы, блик, плиты, свинцовая линия, ниша | stained glass, mirror, dials, glint, slabs, the lead line, niche | — |

### 0.3. Голос нового говорящего (дополнение к `dialogue-style.md` 3)

| Кто | Ритм | Слова | Эмоция | Чего не делает |
|---|---|---|---|---|
| **Ида** | короткие фразы, паузы-многоточия, часто «простите» | «господин Тарн», «простите», «мне нужно работать» | настороженность, под ней горе | не называет деда, Вельда, фамилию; не спорит; не объясняет |

EN: Ида — сухо-вежливая ("I'm sorry", "Mr Tarn", "I must get back to work"), без сокращений.

### 0.4. Ответы программисту по сборке зоны 5 (v0.3)

1. **Перо 4 и перо 3.**
   - Строки F4 — `item.feather4`, `.desc` (раздел 10), пометка `nb.margin.feather4` (7.1), реплика `DLG-CHAP-032` (4.2). Заглушки `strings_zone5_stub.yaml` заменить ими.
   - Отдельного предмета для F3 в зоне 5 быть не должно — так верно. В зоне 4 пера не было. F3 «Шестерня» лежит в шкафу чертежей мастерской (`WORK-05`), а шкаф открывается в зоне 6/7 по каталогу Иды. `IT-FEATHER-3` заводится там. Значит, F4 приходит раньше F3. Это не ошибка, Клара это замечает (`DLG-CHAP-032`, `nb.margin.feather4`).
   - Проверить в данных: слот «Совиный путь» показывает пропуск на месте третьего пера (F1, F2, —, F4), а не сдвигает F4 на третье место. Если `IT-OWLPATH` считает перья числом `{n}`, после зоны 5 будет «3», хотя четвёртое уже есть. Текст «Латунных перьев: {n}» при этом верен.
2. **Метки мастеров.** 18 ключей `mark.*` (раздел 10, после печатки): все 9 знаков из `sign.*` × круг/квадрат, программист берёт нужные 8 по values. Строки готовые, без шаблона.
3. **Цель «Чьей чашки нет в буфете?» (`S-05`, `Q-CUP`, зона 2).**
   - Утром зоны 5 она висеть не должна. Новое событие не нужно. В данных уже стоит закрытие `S-05` по `solved.PZ-DIN-01`, а `Q-CUP` закрывается по `has_clue.CL-STUDY-CUP`.
   - `PZ-DIN-01` обязательна: даёт ключ завода, без которого нет `HALL-01`, а в зоне 5 — `WORK-02`. Значит, в обычной игре к утру зоны 5 цель закрыта ещё в зоне 2.
   - Если она висит, скорее всего, отладочный вход «Зона 5 (утро, после «Ночи 1»)» выдаёт `IT-CLOCK-KEY`, но не ставит `solved.PZ-DIN-01`. Тогда чинить стартовое состояние отладочного входа: отметить решёнными все обязательные головоломки зон 1–4. Условие цели трогать не надо.
   - Если цель висит и в сквозной игре — это ошибка данных, сюжетного ответа тут нет.
4. **Кочерга (`HS-POKER-AGAIN`).**
   - `DLG-LIV-008` не годится: «Возьму — мало ли что в этом доме» — первая встреча с кочергой. Своя реплика — `DLG-LIV-110` (1.3).
   - Место — у двери оранжереи, не у камина: в зоне 4 Клара оставила её там после `CONS-01`, туда же ведёт подсказка `WORK-06`. У камина её быть не может, подставка пуста (`DLG-LIV-008B`).
   - Лучше своя маленькая точка на самой кочерге (VP-LIV-1, у низа двери, слой зоны 4), а не первое касание двери. Иначе игрок, который шёл в оранжерею, сначала получит кочергу и лишь потом пройдёт. Если отдельной точки не будет, текущая схема годится, но с `DLG-LIV-110`.

---

## 1. Утро (`EV-ZONE5-ENTER`)

Статичный кадр `scene_morning2`, затем кухня, Марта у плиты. Диалог без выбора.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MORN-001 | кадр `scene_morning2` · КЛАРА (мысли, thoughtful) | «Утро. Спала урывками. В три часа ночи в этом доме не спала не я одна.» | "Morning. I slept in snatches. At three last night I wasn't the only one awake in this house." | эхо «Ночи 1», без вывода |
| DLG-MORN-010 | кухня, часы холла бьют девять · МАРТА (neutral) | «Доброе утро. Садитесь, ешьте, пока горячее.» | "Morning. Sit down and eat while it's hot." | `clock_09` |
| DLG-MORN-011 | МАРТА (upset) | «Барышня Вероника опять звонила в полицию. Велят ждать до завтрашнего утра.» | "Miss Veronica rang the police again. They say wait till tomorrow morning." | 48 часов с утра 15-го (библия 6.2, 5) |
| DLG-MORN-012 | КЛАРА (calm) | «Ждать. Будто у господина Тарна есть время ждать.» | "Wait. As if Mr Tarn had time to wait." | |
| DLG-MORN-013 | МАРТА (neutral) | «Барышня Ида с утра у себя, пишет. Остальные — кто где, как всегда.» | "Miss Ida's been in her room since first thing, writing. The rest are wherever they always are." | `fact.morning.ida` |
| DLG-MORN-014 | МАРТА (neutral) | «Обед в полдень. Уж не опаздывайте — хозяин этого не любит.» | "Lunch is at noon. Don't be late, now — the master can't abide it." | `fact.morning.lunch`; «не любит» — настоящее время |
| DLG-MORN-015 | КЛАРА (мысли, calm) | «Светло. Тарн звал меня в мастерскую при дневном свете. Пора.» | "Daylight. Tarn asked me to see his workshop by daylight. Time to go." | → `G-16`, `G-17` |

### 1.1. Кухня — темы Марты (`KITMARTHA`, все необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-300 | MARTHA.workshop · КЛАРА (calm) | «Марта, вы бывали в мастерской?» | "Martha, have you ever been in the workshop?" | |
| DLG-KIT-301 | MARTHA.workshop · МАРТА (neutral) | «Я? Да кто ж меня пустит. У хозяина там свой замок, со знаками. Ключа нет и не было.» | "Me? Who'd let me in? The master has his own lock out there, with signs. There's no key, never was." | |
| DLG-KIT-302 | MARTHA.workshop · МАРТА (neutral) | «Электричества во флигеле нет. Днём он там и сидел, пока свет есть.» | "There's no electric in the workshop. He'd sit out there in the daytime, while the light lasted." | `fact.martha.workshop` |
| DLG-KIT-310 | MARTHA.chapel (после `Q-CHAPEL`) · КЛАРА (calm) | «А часовня в саду — чья она?» | "And the chapel in the garden — whose is it?" | |
| DLG-KIT-311 | MARTHA.chapel · МАРТА (thoughtful) | «Хозяин поставил, давно. Ходит туда один, цветы носит. Кому — не спрашивала.» | "The master built it, long ago. He goes there alone, takes flowers. Who for — I never asked." | |
| DLG-KIT-312 | MARTHA.chapel · МАРТА (neutral) | «И колокол там давно не звонит. Не моё это дело.» | "And the bell there hasn't rung in years. Not my business." | новый ID; к `CHAP-050` |
| DLG-KIT-320 | MARTHA.lunch · МАРТА (neutral) | «Обед в полдень, госпожа Вест. Я позову.» | "Lunch is at noon, Miss West. I'll call you." | `G-19` подсвечивается только после условий конца |

### 1.2. Доктор и Юлиан — приветствие дня 2 (необязательно)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORD-003 | гостиная, вступление в зоне 5 · ДОКТОР (thoughtful) | «Доброе утро, госпожа Вест. Об Аврелии ничего? Так-так… Я, знаете ли, тоже почти не спал.» | "Good morning, Miss West. No news of Aurelius? Well, well… I hardly slept myself, you know." | новый ID; заменяет `CORD-002` в зоне 5; «почти не спал» — без связи с «Ночью 1» |
| DLG-JULB-020 | бильярдная, вступление в зоне 5 · ЮЛИАН (smile) | «Утро, госпожа Вест. Я всё ещё не играю. Даже сам с собой.» | "Morning, Miss West. Still not playing. Not even against myself." | новый ID |

### 1.3. Гостиная — кочерга у двери оранжереи (`HS-POKER-AGAIN`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-110 | VP-LIV-1, кочерга у двери оранжереи (слой зоны 4), взять снова · КЛАРА (мысли, calm) | «Кочерга так и стоит у двери оранжереи, где я её оставила. Заберу. Ещё пригодится.» | "The poker's still leaning by the orangery door, where I left it. I'll take it. It may come in handy again." | v0.3, новый ID; вместо `DLG-LIV-008` («Возьму — мало ли что…» — это первая встреча, в зоне 5 не годится); звучит один раз, вместе с выдачей `IT-POKER` |

---

## 2. Двор и мастерская

### 2.1. Двор (VP-WORK-0) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-WORK0-001 | первый приход · thoughtful | «Мастерская прижалась к крылу, низкая, под одним скатом. На двери — латунная пластина с дисками.» | "The workshop huddles against the wing, low, under a single slope of roof. On the door, a brass plate with discs." | v0.2: "discs", не "dials" (не путать с циферблатами `WORK-03`) |
| DLG-WORK0-002 | крупный план двери · calm | «Четыре диска, на каждом знаки. Над ними — сова в круге.» | "Four discs, signs on each. Above them, an owl in a circle." | новый ID; метка Тарна — без толкования |
| DLG-WORK0-003 | диски без `CL-WORKSHOP-SIGNS` · thoughtful | «Знаки… Где-то я уже видела их столбиком. В библиотеке?» | "Signs… I've seen them somewhere, stacked in a column. In the library?" | |
| DLG-WORK0-010 | окно секретаря · calm | «Окно кабинета секретаря. Штора задёрнута — Феликс любит тишину.» | "The secretary's study window. The curtain's drawn — Felix likes his quiet." | единственное имя Феликса в зоне: принадлежность комнаты, без вывода (spec 9.2) |

### 2.2. Мастерская (VP-WORK-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-WORK-001 | первый вход · surprised | «Стружка, масло, свет столбом из крыши. Вот где он работал. И правда — только днём.» | "Shavings, oil, light pouring down through the roof. So this is where he worked. Daytime only, true enough." | эхо `DOC-PATH-002` |
| DLG-WORK-002 | первый вход, a · smile | «Птица без перьев, музыкант без головы. Тарн, вы не любили заканчивать.» | "A bird without feathers, a musician without a head. Mr Tarn, you didn't like finishing things." | новый ID; к Тарну мысленно «вы» |
| DLG-WORK-010 | вал станка без `WORK-02` (Л, Н) · thoughtful | «Рукояти нет. Хвостовик вала квадратный — как у ключа от часов.» | "No crank handle. The shaft ends in a square stub — like the one on a clock key." | на С реплики нет |
| DLG-WORK-011 | на станине, до чтения записки · calm | «На станине записка. Почерк Тарна.» | "A note on the frame. Tarn's hand." | новый ID; → `DOC-WORK-NOTE` |
| DLG-WORK-020 | станок пошёл (после `WORK-02`) · surprised | «Пошёл! Лента бежит, а на полоске — циферблаты с одной стрелкой. Шифр Тарна.» | "It's running! The tape moves, and the strip fills with clock faces, each with a single hand. Tarn's cipher." | |
| DLG-WORK-021 | после `WORK-03` · thoughtful | «Код для шкафа есть. Осталось понять, какой ящик.» | "I have the cabinet code. Now which drawer?" | |
| DLG-WORK-030 | тиски без `WORK-06` (Л, Н) · thoughtful | «Ключ в тисках, а воротка нет. Не потерян — снят. Подошёл бы длинный железный прут.» | "A key in the vice, and no tommy bar. Not lost — taken off. A long iron rod would do." | **смысл изменён** (раздел 12 п. 2): вороток Тарн снял сам (библия 6.1) |
| DLG-WORK-032 | после `WORK-06` · thoughtful | «Ключ с длинной бородкой, на бирке — котёл. Тиски держали его, как замок.» | "A key with a long bit, a boiler on its tag. The vice held it like a lock." | **смысл изменён**: не «подпиливал и бросил» |
| DLG-WORK-040 | запасной стержень на верстаке · thoughtful | «Латунный треугольник с квадратной пяткой. Похоже на стержень солнечных часов.» | "A brass triangle with a square heel. Looks like a sundial's rod." | |
| DLG-WORK-041 | стержень после `MAZE-02` · calm | «Запасной уже не нужен.» | "No need for the spare now." | |
| DLG-WORK-045 | стойка перфокарт · thoughtful | «Стойка перфокарт. Одно гнездо пустое, пыль вокруг стёрта. Карту взяли недавно.» | "A rack of punched cards. One slot is empty, the dust around it wiped. The card was taken recently." | → `CL-CARD-SLOT` |
| DLG-WORK-050 | шкаф чертежей · thoughtful | «Ящиков — десятки, и ни одного ярлыка. Без описи не угадать.» | "Dozens of drawers and not a single label. Without an inventory, there's no guessing." | → `Q-CABINET`; без числа ящиков |
| DLG-WORK-051 | кольца шкафа · calm | «Сначала — какой ящик.» | "First — which drawer." | |
| DLG-WORK-060 | световой стол · calm | «Стол на просвет, для чертежей. Класть пока нечего.» | "A light table, for drawings. Nothing to put on it yet." | |
| DLG-WORK-070 | автомат · surprised | «Привратник в ливрее, рука протянута, будто за письмом.» | "A doorman in livery, hand held out as if for a letter." | |
| DLG-WORK-071 | автомат, дверца · thoughtful | «На груди дверца, а привод пуст. Ни одной шестерни.» | "A little door in his chest, and the drive is empty. Not one gear." | |
| DLG-WORK-072 | полка рядом · thoughtful | «На полке в пыли — чистый квадрат. Лоток унесли недавно. Кто?» | "A clean square in the dust on the shelf. A tray was taken recently. By whom?" | → `CL-GEARS-TAKEN`, `Q-AUTOMATON` |
| DLG-WORK-080 | чертёж привода · calm | «Чертёж передачи, шестерни с числами. Рядом рейсфедер: две стальные щёчки и винтик — тушью чертить.» | "A drawing of the gearing, wheels with numbers. Beside it, a drawing pen: two steel blades and a little screw — for ink." | опора «вид рейсфедера» для `CHAP-04` С (раздел 12 п. 3); → `SNAP-WORK-DRIVE` |
| DLG-WORK-090 | ящик верстака, эскиз совы (если ЛД оставит, 0.1 п. 11) · surprised | «Эскиз заводной совы. Это же моя сова!» | "A sketch of a clockwork owl. That's my owl!" | новый ID; LL-1, эхо |
| DLG-WORK-091 | то же, после строки на полях · thoughtful | «"Я дал тебе ключ задолго до этого дня". Какой ключ? Он дал мне сову.» | "'I gave you the key long before this day.' What key? He gave me an owl." | новый ID; вопрос, без вывода о донце |

---

## 3. Сад: стражи и солнечные часы — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-GARD-020 | VP-GARD-1 днём, первый приход · calm | «Днём лабиринт другой — видно каждую ветку. И не страшно.» | "By day the maze is different — you can see every branch. And it isn't frightening." | |
| DLG-MAZE-100 | первое касание статуй · surprised | «У постаментов латунные стопоры! Вчера в сумерках я их не заметила. Вынула.» | "Brass stop pins at the plinths! I missed them in last night's dusk. Out they come." | слой `maze_stoppers_out` |
| DLG-MAZE-102 | экран стражей, первый раз · thoughtful | «Четыре стража, на медальоне у каждого знак. И надпись у основания колонны.» | "Four guardians, a sign on each one's medallion. And words at the foot of the column." | новый ID; → `doc.maze.guards` (12 п. 4) |
| DLG-MAZE-101 | после `MAZE-02` · surprised | «Щелчок — и в колонне часов открылась дверца. Там стержень!» | "A click — and a little door opens in the sundial's column. The rod is inside!" | |
| DLG-MAZE-103 | после `MAZE-02`, если запасной уже взят · smile | «Стержень, а рядом жестянка. Тарн и здесь оставил что-то сверх нужного.» | "The rod, and a tin beside it. Even here Tarn left something extra." | новый ID; → `DOC-MAZE-BONUS` |
| DLG-MAZE-110 | часы без стержня · thoughtful | «Гнездо пустое. Без стержня нет тени.» | "The socket's empty. No rod, no shadow." | |
| DLG-MAZE-111 | стержень вставлен · surprised | «Встал как влитой. Под ободом щёлкнуло — выдвинулся ящичек с латунными пробками.» | "It fits like a glove. Something clicks under the rim — a little drawer of brass plugs slides out." | |
| DLG-MAZE-113 | Л, сова у полуденной черты · calm | «У полуденной черты выгравирована маленькая сова.» | "A tiny owl is engraved by the noon line." | новый ID; `.easy.owl_mark_at_noon` |
| DLG-MAZE-112 | после «Закрепить», крышка ушла (этап 3) · surprised | «Кольцо заперлось, крышка ушла под обод — под ней ещё два кольца знаков. Тень легла поперёк всех трёх.» | "The ring locks, and the cover slides away under the rim — two more rings of signs beneath. The shadow lies across all three." | v0.2 (spec v0.3 9.3) |
| DLG-MAZE-114 | после `CL-CHAPEL-CODE` или первый взгляд на замок часовни · thoughtful | «Под тенью — по знаку в каждом кольце. А на двери часовни три кольца, как на часах.» | "Under the shadow, one sign in each ring. And the chapel door has three rings, just like the dial." | v0.2: замок часовни — копия циферблата; «три» — сюжет (колец 3 на всех уровнях) |

---

## 4. Часовня

### 4.1. Дверь и первый вход — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CHAP-001 | первый вход · thoughtful | «Тихо и прохладно. У доски на стене — цветы. Ещё свежие.» | "Quiet and cool. Flowers by the plaque on the wall. Still fresh." | без «кто-то ходит»: цветы Тарна от 14-го (библия 7.4 л. 18) |
| DLG-CHAP-010 | витраж · surprised | «Та же сова, что на картине в холле. И те же звёзды.» | "The same owl as in the painting in the hall. And the same stars." | эхо LL-2 |
| DLG-CHAP-011 | алтарь, зеркало · thoughtful | «На алтаре зеркало на двух осях. А из окошка как раз падает солнце.» | "A mirror on two pivots on the altar. And the sun is falling right through the little window." | новый ID |
| DLG-CHAP-012 | надпись на ступени алтаря · calm | «На ступени алтаря вырезано: "Куда смотрит сова — туда и иди".» | "Carved on the altar step: 'Where the owl looks — that is your way.'" | новый ID; источник правила `CHAP-03` (12 п. 5); текст — `doc.chap.altar` |
| DLG-CHAP-020 | пятно на глазу совы · surprised | «От глаза совы вспыхнула тонкая линия. Как взгляд.» | "A fine line flares from the owl's eye. Like a gaze." | |
| DLG-CHAP-021 | первый блик на плите · surprised | «Звезда бросила цветной блик — прямо на плиту со знаком.» | "The star throws a coloured glint — right onto a slab with a sign." | |
| DLG-CHAP-022 | блик звезды не на линии (Л, Н, первый раз) · thoughtful | «И эта бликует. Но на линии её нет.» | "This one glints too. But it isn't on the line." | новый ID; без вывода «обманка» |
| DLG-CHAP-030 | плиты без `CL-SLAB-ORDER` · thoughtful | «Плиты со знаками. Но в каком порядке?» | "Slabs with signs. But in what order?" | |
| DLG-CHAP-050 | колокол · thoughtful | «Колокол без языка. Им давно никто не звонит.» | "A bell with no clapper. No one has rung it for a long time." | без «чтобы не звонили зря»: причина — в библии, не у Клары |

### 4.2. Ниша и доска — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CHAP-031 | после `CHAP-03`, ниша открылась · surprised | «Плита под алтарём ушла в сторону. Перо… и печатка!» | "The slab under the altar slides aside. A feather… and a seal!" | новый ID; «Взять» |
| DLG-CHAP-060 | после «Взять» · thoughtful | «Маятник в квадрате. Где-то я его уже видела…» | "A pendulum in a square. I've seen it somewhere before…" | если `KIT-02` не решена |
| DLG-CHAP-060-K | то же, `KIT-02` решена · thoughtful | «Маятник в квадрате. В книге Марты — вместо имени.» | "A pendulum in a square. In Martha's book — instead of a name." | |
| DLG-CHAP-032 | после «Взять», после `CHAP-060`/`-K`, перо легло в «Совиный путь» · thoughtful | «Перо четвёртое — со звездой. А третьего у меня нет. Пропустила? Или до него я ещё не дошла.» | "The fourth feather — with a star. But I don't have the third. Did I miss it? Or have I just not reached it yet?" | v0.3, новый ID; без места F3 (шкаф чертежей `WORK-05` — зона 6/7); звучит всегда, т. к. F3 в зоне 5 не взять |
| DLG-CHAP-040 | доска · thoughtful | «Оскар Вельд. Тарн поставил ему доску — и сам написал слова.» | "Oscar Veld. Tarn put up a plaque to him — and wrote the words himself." | |
| DLG-CHAP-041 | доска, после чтения · thoughtful | «"Его руки — в каждых моих часах". Это не простая благодарность.» | "'His hands are in every clock of mine.' That's more than simple gratitude." | новый ID; без «соавтор» |
| DLG-CHAP-042 | доска, некролог не читан · thoughtful | «Оскар Вельд… О нём я где-то читала. В папке Тарна?» | "Oscar Veld… I've read about him somewhere. In Tarn's folder?" | |
| DLG-CHAP-043 | фото на доске · calm | «Под стеклом снимок: "Мастерская, 1901". Мастера у верстака.» | "A photograph under glass: 'The Workshop, 1901'. Craftsmen at the bench." | новый ID; на «нормальном» Клара могла видеть оригинал в альбоме (`LIV-03`) |
| DLG-CHAP-044 | после `CHAP-04` · surprised | «У Вельда на лацкане — маятник в квадрате. Тот же знак, что на печатке.» | "On Veld's lapel — a pendulum in a square. The same sign as on the seal." | новый ID; `CL-WELD-BROOCH`; брошь Иды не названа |

---

## 5. Ида в лабиринте и обед

### 5.1. Сцена `EV-IDA-MAZE` (без выбора; после `CHAP-03`, выход из часовни)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDAM-001 | Клара выходит в центр · КЛАРА (мысли, surprised) | «У прохода кто-то стоит. С цветами.» | "Someone's standing by the gap in the hedge. With flowers." | |
| DLG-IDAM-002 | ИДА (surprised) | «Ох… Простите. Я не знала, что часовня открыта.» | "Oh… I'm sorry. I didn't know the chapel was open." | знала, что обычно заперта |
| DLG-IDAM-003 | КЛАРА (calm) | «Клара Вест, из страховой. А вы, должно быть, Ида?» | "Clara West, from the insurers. And you must be Ida?" | имя — от Марты (зоны 2–4) |
| DLG-IDAM-004 | ИДА (guarded) | «Да. Господин Тарн всегда носил сюда цветы. Теперь… некому.» | "Yes. Mr Tarn always brought flowers here. Now there's… no one to." | `fact.ida.flowers` |
| DLG-IDAM-005 | Клара держит печатку; в рамке — брошь Иды крупно · КЛАРА (calm) | «Вы знаете этот знак?» | "Do you know this sign?" | |
| DLG-IDAM-006 | ИДА (guarded), прикрывает брошь ладонью | «Это… просто брошь.» | "It's… just a brooch." | `fact.ida.brooch` |
| DLG-IDAM-007 | ИДА (neutral), кладёт астры на постамент и уходит | «Простите. Мне нужно работать.» | "Excuse me. I must get back to work." | спрайт снимается под затемнением |
| DLG-IDAM-008 | КЛАРА (мысли, thoughtful) | «Маятник в квадрате. На печатке — и у неё на груди.» | "A pendulum in a square. On the seal — and on her breast." | → `Q-IDA-BROOCH`, `G-18` |
| DLG-IDADOOR-Z5 | дверь гостевой после сцены · ГОЛОС ЗА ДВЕРЬЮ (Ида, guarded) | «Не сейчас, пожалуйста.» | "Not now, please." | `ui.speaker.voice_door` |

### 5.2. Обед (`EV-ZONE5-END`, холл, часы бьют двенадцать)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LUNCH-001 | часы бьют двенадцать · МАРТА (neutral) | «Полдень, госпожа Вест. Обед на столе — хоть вы поешьте по-людски.» | "Noon, Miss West. Lunch is on the table — at least you'll eat properly." | `clock_12` |
| DLG-LUNCH-002 | МАРТА (neutral) | «А после обеда пойду убирать у барышни Иды. Хотите — пойдёмте со мной.» | "And after lunch I'm going to do Miss Ida's room. Come along, if you like." | стык с зоной 6, П25 |
| DLG-LUNCH-003 | КЛАРА (мысли, thoughtful) | «Ида и маятник в квадрате. После обеда — к ней.» | "Ida and the pendulum in a square. After lunch — her room." | → «Конец зоны 5» |

---

## 6. Документы и надписи (класс B — текстом; класс C — [LOC-IMG])

### 6.1. Мастерская

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.work.note.title | `DOC-WORK-NOTE` | Записка на станке | The note on the machine | |
| doc.work.note | записка Тарна, 7 октября | Ленту я заправил.\nСтанок говорит моим шифром — вы его уже знаете.\nЧто он скажет, пробейте на бланке: это для шкафа.\nА. Т. | I have loaded the tape.\nThe machine speaks my cipher — you already know it.\nWhatever it says, punch it on the card: it is for the cabinet.\nA. T. | «вы»; способа нет (библия 13.10) |
| doc.work.strip.title | `DOC-WORK-STRIP` / `SNAP-WORK-STRIP` | Полоска со станка | The strip from the machine | рисунок без слов, values `PZ-WORK-03.<lvl>.strip` |
| doc.work.drive.title | `SNAP-WORK-DRIVE` | Чертёж привода автомата | Drawing of the automaton's drive | числа шестерён — слой зоны 6 |
| doc.work.owl.title | `DOC-WORK-OWL`, эскиз в ящике верстака `HS-WORK-DRAWER` (необязательно) | Эскиз заводной совы | Sketch of a clockwork owl | рисунок: силуэт, **без донца и знаков**; слов на эскизе, кроме строки на полях, нет |
| doc.work.owl.margin | поля эскиза, рукой Тарна | Я дал тебе ключ задолго до этого дня. | I gave you the key long before this day. | LL-1, «ты» (библия 3, 7.5) |

### 6.2. Сад

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.maze.guards.title | `DOC-MAZE-GUARDS` | Надпись у колонны стражей | The words by the guardians' column | |
| doc.maze.guards | надпись у основания колонны часов (C, слой `maze_guards_text`), видна на экране стражей | Каждый страж — лицом к своей стороне. | Each guardian faces his own side. | spec v0.3: принято; правило `MAZE-02` |
| doc.maze.engraving.title | `DOC-MAZE-ENGRAVING` | Надпись на ободе солнечных часов | The words on the sundial's rim | |
| doc.maze.engraving.noon | гравировка (C), все уровни | Где сова смотрит на север — там полдень. | Where the owl looks north — there is noon. | spec 6.6 |
| doc.maze.bonus.title | `DOC-MAZE-BONUS`, жестянка в колонне | Детский рисунок из колонны | A child's drawing from the column | |
| doc.maze.bonus | рисунок [LOC-IMG]: четыре стража вокруг часов; детская подпись, приписка карандашом | В.\n—\nПервой прошла стражей. Без подсказок. | V.\n—\nThe first to get past the guardians. Without any hints. | детство Вероники; года нет (библия 13.10) |

### 6.3. Часовня

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.chap.altar.title | `DOC-CHAP-ALTAR` | Надпись на ступени алтаря | The words on the altar step | |
| doc.chap.altar | надпись на ступени алтаря (C, слой `chap_step_text`; видна на экранах `CHAP-02` и `CHAP-03`) | Куда смотрит сова — туда и иди. | Where the owl looks — that is your way. | spec v0.3: принято; правило `CHAP-03` |
| doc.chap.glass.title | `SNAP-CHAP-GLASS` | Витраж часовни | The chapel window | пометки «звезда → плита» — движок |
| doc.chap.board.title | `DOC-CHAP-BOARD` | Памятная доска в часовне | The memorial plaque in the chapel | |
| doc.chap.board | доска [LOC-IMG] | Оскар Вельд\n1864–1902\nМастер. Друг.\nЕго руки — в каждых моих часах.\nА. Т. | Oscar Veld\n1864–1902\nCraftsman. Friend.\nHis hands are in every clock of mine.\nA. T. | годы — сюжет, совпадают с некрологом |
| doc.chap.photo | подпись фото под стеклом [LOC-IMG] | Мастерская, 1901 | The Workshop, 1901 | как в альбоме (`LIV-03`) |
| doc.path004.title | `DOC-PATH-004` | Записка при четвёртом пере | The note with the fourth feather | |
| doc.path004 | записка Тарна | Перо четвёртое.\nРядом с ним — печатка друга: я хранил её здесь, у его доски.\nНаверху наши метки должны встать рядом.\nА. Т. | Feather four.\nBeside it lies my friend's seal: I kept it here, by his plaque.\nUp above, our marks must stand side by side.\nA. T. | без имени Вельда (0.1 п. 7) |

---

## 7. Блокнот

### 7.1. Карточки, вопросы, факты

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_cabinet_cipher | `CL-CABINET-CIPHER` | Станок дал знаки для колец шкафа | The machine gave the signs for the cabinet rings | знаки — values |
| card.cl_gears_taken | `CL-GEARS-TAKEN` | Шестерни автомата вынули, лоток унесли | The automaton's gears are gone, tray and all | |
| card.cl_card_slot | `CL-CARD-SLOT` | Из стойки «Полночи» недавно взяли перфокарту | A punched card was recently taken from Midnight's rack | |
| card.cl_chapel_code | `CL-CHAPEL-CODE` | Код часовни — три знака по тени | The chapel code — three signs from the shadow | знаки — values |
| card.cl_slab_order | `CL-SLAB-ORDER` | Звёзды витража бросают свет на плиты | The window's stars cast light onto the slabs | |
| card.cl_weld_brooch | `CL-WELD-BROOCH` | На фото 1901 у Вельда — маятник в квадрате | In the 1901 photo, Veld wears a pendulum in a square | |
| q.cabinet | `Q-CABINET` | Какой ящик шкафа чертежей? | Which drawer of the plan cabinet? | после `WORK-03` — `q.cabinet2` |
| q.cabinet2 | то же | Код есть. Какой ящик? | I have the code. Which drawer? | |
| q.automaton | `Q-AUTOMATON` | Кто вынул шестерни автомата? | Who took the automaton's gears? | |
| q.ida_brooch | `Q-IDA-BROOCH` | Брошь Иды — тот же знак, что на печатке? | Ida's brooch — the same sign as on the seal? | карандаш |
| fact.martha.workshop | «Люди → Марта», `KIT-302` | В мастерскую хозяин никого не пускал | The master let no one into the workshop | |
| fact.morning.ida | «Люди → Ида», `MORN-013` | С утра у себя, «пишет» | In her room since morning, 'writing' | |
| fact.ida.met | «Люди → Ида», `IDAM-003` | Впервые лицом к лицу — у часовни | First met face to face — by the chapel | портрет становится полным |
| fact.ida.flowers | `IDAM-004` | Говорит: Тарн всегда носил в часовню цветы | Says Tarn always brought flowers to the chapel | |
| fact.ida.brooch | `IDAM-006` | Брошь — маятник в квадрате. «Просто брошь» | Brooch — a pendulum in a square. 'Just a brooch' | карандаш |
| fact.veronica.guards | «Люди → Вероника», бонус колонны | В детстве первой прошла стражей лабиринта | As a child, the first to get past the maze guardians | «В.» уже известна по доске `CASE-02` |
| nb.margin.workshop | `WORK-01` | Тарн звал меня сюда при дневном свете. Теперь понятно почему. | Tarn asked me here by daylight. Now I see why. | |
| nb.margin.feather4 | `DOC-PATH-004` | Перо четвёртое — раньше третьего. Тарн считает шаги по-своему. | Feather four — before feather three. Tarn counts the steps his own way. | v0.3; ряд к `nb.margin.feather` (з. 2) и `nb.margin.feather2` (з. 3) |
| nb.margin.seal | `CHAP-03` | Печатка и перо лежали вместе. «Наши метки» — чьи «наши»? | The seal and the feather lay together. 'Our marks' — whose? | |
| nb.casepage.zone5 | страница дела, после `EV-ZONE5-END` | 16 октября, полдень. Мастерская открыта, часовня тоже. Четвёртое перо и печатка с маятником в квадрате. Тот же знак — на броши Иды. | 16 October, noon. The workshop is open, and the chapel too. The fourth feather, and a seal with a pendulum in a square. The same sign is on Ida's brooch. | |
| snap.work_strip | `SNAP-WORK-STRIP` | Полоска со станка | The strip from the machine | |
| snap.work_drive | `SNAP-WORK-DRIVE` | Чертёж привода | The drive drawing | |
| snap.maze_pedestals | `SNAP-MAZE-PEDESTALS` | Знаки на постаментах | The signs on the plinths | |
| snap.chap_glass | `SNAP-CHAP-GLASS` | Витраж с бликами | The window and its glints | |
| snap.maze_dial | `SNAP-MAZE-DIAL` | Солнечные часы: три кольца и тень | The sundial: three rings and the shadow | v0.2 |

### 7.2. Поля карточек (`.where` / `.seen` / `.thought`)

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_card_slot.where | Мастерская, стойка перфокарт «Полночи» | The workshop, Midnight's card rack |
| nb.clue.cl_card_slot.seen | Одно гнездо пустое, пыль вокруг стёрта. | One slot empty, the dust around it wiped. |
| nb.clue.cl_card_slot.thought | Кто ходил в мастерскую, куда «никого не пускали»? | Who came into a workshop where 'no one was let in'? |
| nb.clue.cl_gears_taken.where | Мастерская, автомат-привратник | The workshop, the doorman automaton |
| nb.clue.cl_gears_taken.seen | Привод пуст; на полке в пыли чистый квадрат от лотка. | The drive is empty; a clean square in the dust where a tray stood. |
| nb.clue.cl_gears_taken.thought | Унесли недавно. Зачем кому-то шестерни? | Taken recently. Why would anyone want gears? |
| nb.clue.cl_weld_brooch.where | Часовня, памятная доска и снимок 1901 года | The chapel, the plaque and the 1901 photograph |
| nb.clue.cl_weld_brooch.seen | Тарн — с перстнем, Вельд — с рейсфедером в кармане. На лацкане у Вельда — маятник в квадрате. | Tarn with his signet ring, Veld with a drawing pen in his pocket. On Veld's lapel — a pendulum in a square. |
| nb.clue.cl_weld_brooch.thought | Тот же знак — на печатке из ниши. И на той броши у часовни? | The same sign as on the seal from the niche. And on the brooch I saw by the chapel? |

`.thought` у `cl_weld_brooch` — вторая фраза только после `EV-IDA-MAZE` (иначе Клара брошь ещё не видела).

---

## 8. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g16 | `G-16` | Мастерская Тарна — при дневном свете | Tarn's workshop — by daylight |
| goal.g16.where | Л, Н | Мастерская Тарна: за садовой калиткой, у восточного крыла | Tarn's workshop: through the garden gate, by the east wing |
| goal.g16.hard | С | Что Тарн хотел показать мне днём? | What did Tarn want to show me by daylight? |
| goal.s17 | `S-17` | Станок с лентой | The machine with the tape |
| goal.s17.where | Л, Н | Станок с лентой — в мастерской | The machine with the tape — in the workshop |
| goal.s17.hard | С | Что скажет станок Тарна? | What will Tarn's machine say? |
| goal.s18 | `S-18` | Тиски без воротка | A vice with no bar |
| goal.s18.where | Л, Н | Тиски без воротка — нужен длинный железный прут | A vice with no bar — I need a long iron rod |
| goal.s18.hard | С | Как достать ключ из тисков? | How to get the key out of the vice? |
| goal.g17 | `G-17` | Солнечные часы и часовня | The sundial and the chapel |
| goal.g17.where | Л, Н | Солнечные часы и часовня — в центре лабиринта | The sundial and the chapel — at the centre of the maze |
| goal.g17.hard | С | Что Тарн прячет в часовне? | What is Tarn hiding in the chapel? |
| goal.g18 | `G-18` | Назад к дому | Back to the house |
| goal.g18.where | Л, Н | Назад к дому: через сад на аллею | Back to the house: through the garden to the drive |
| goal.g18.hard | С | Ида и маятник в квадрате | Ida and the pendulum in a square |
| goal.g19 | `G-19` | Обед | Lunch |
| goal.g19.where | Л, Н | Обед: Марта в холле | Lunch: Martha's in the hall |
| goal.g19.hard | С | Полдень | Noon |

---

## 9. «Почему», ошибки, реакции, подсказки

### 9.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-WORK-01 | `WORK-01` | «Четыре знака, что стояли под Совой: сверху вниз — слева направо.» | "The four signs that stood under the Owl: top to bottom becomes left to right." | |
| LOGIC-WORK-02 | `WORK-02` | «Хвостовик квадратный — и у ключа от часов квадратный.» | "A square stub — and the clock key has a square socket." | |
| LOGIC-WORK-03 | `WORK-03` | «Стрелка — число, число — знак. Две дуги — "ещё раз", черта — "конец".» | "The hand is a number, the number is a sign. Two arcs mean 'again', a bar means 'end'." | |
| LOGIC-WORK-06 | `WORK-06` | «Воротка нет — значит, нужен прут. Кочерга как раз железная и длинная.» | "No bar — so a rod is needed. The poker is iron, and long." | |
| LOGIC-MAZE-02 | `MAZE-02`, Н и С | «Каждый страж — к своей стороне. Под плитами они сцеплены: начинать с того, кто тянет всех.» | "Each guardian to his own side. Under the flags they're linked: start with the one who pulls the others." | без «с севера» — способ (0) |
| LOGIC-MAZE-02-E | `MAZE-02`, Л (без сцепления) | «Каждый страж смотрит туда, куда велит его знак.» | "Each guardian faces where his sign tells him to." | |
| LOGIC-MAZE-03 | `MAZE-03`, Н и С | «Сова — на север, к полуденной черте, остальные — по своим сторонам. Тень легла на три кольца — три знака.» | "The owl goes north, to the noon line, the others to their own sides. The shadow falls across three rings — three signs." | v0.2: по кольцам |
| LOGIC-MAZE-03-E | `MAZE-03`, Л (4 пробки) | «Четыре пробки — на свои стороны, сова — у полуденной черты. Под тенью — по знаку в каждом кольце.» | "Four plugs to their sides, the owl by the noon line. Under the shadow — one sign in each ring." | v0.2 |
| LOGIC-CHAP-01 | `CHAP-01` | «Замок — те же три кольца. Знаки из-под тени — каждый на своё кольцо.» | "The lock has the same three rings. Each sign from under the shadow goes on its own ring." | v0.2 (spec v0.3 6.7) |
| LOGIC-CHAP-02 | `CHAP-02` | «Куда смотрит сова — туда и путь. Каждая звезда на нём светит на свою плиту.» | "Where the owl looks, there runs the path. Each star along it lights its own slab." | |
| LOGIC-CHAP-03 | `CHAP-03` | «По линии от глаза совы — звезда за звездой, плита за плитой.» | "Along the line from the owl's eye — star after star, slab after slab." | |
| LOGIC-CHAP-04 | `CHAP-04` | «Тарн — с перстнем, Вельд — с рейсфедером. А на лацкане у Вельда — его знак.» | "Tarn has the ring, Veld has the drawing pen. And on Veld's lapel — his sign." | |

### 9.2. Реакции на ошибку (`FB-*`)

Л — реплики ниже. Н и С — поведение вещи, пауза 3 → 6 → 10 с или «уверенность» (C.2). Счётчика нет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-WORK01-N | `WORK-01`, все уровни | «Дверь не поддаётся.» | "The door won't give." | + пауза |
| FB-WORK01-E | Л, после неверного диска | «Этот диск не щёлкнул.» | "That disc didn't click." | |
| FB-WORK02-N | `WORK-02`, не тот предмет | «Не садится на вал.» | "It won't fit the shaft." | + 3 с |
| FB-WORK02-N2 | вариант | «Не то. Нужно что-то с квадратным гнездом.» | "Not that. It needs something with a square socket." | Л, Н |
| FB-WORK03-N | `WORK-03`, «Пробить» неверно | «Рычаг не идёт. Станок заклинило.» | "The lever won't go. The machine has jammed." | + пауза |
| FB-WORK03-E | Л, неверное колесо | «Это колесо не щёлкнуло.» | "That wheel didn't click." | |
| FB-WORK06-N | `WORK-06`, не тот предмет | «Не лезет в отверстие винта.» | "It won't go into the screw's hole." | + 3 с |
| FB-WORK06-N2 | вариант | «Коротко. Тут нужен рычаг подлиннее.» | "Too short. This needs a longer lever." | Л, Н |
| FB-MAZE03-N1 | `MAZE-03`, «Закрепить» неверно | «Пробки выскочили.» | "The plugs pop out." | + пауза |
| FB-MAZE03-E | Л, неверная пробка | «Эта пробка сюда не садится.» | "This plug won't seat here." | |
| FB-CHAP01-N | `CHAP-01` | «Дверь часовни не открылась.» | "The chapel door stays shut." | + пауза |
| FB-CHAP01-E | Л, неверный диск | «Этот диск не щёлкнул.» | "That disc didn't click." | |
| FB-CHAP03-N | `CHAP-03` Н, С | «Плиты с глухим стуком встали на место.» | "The slabs thud back into place." | + пауза |
| FB-CHAP03-E | Л, неверная плита | «Плита не осталась внизу.» | "The slab didn't stay down." | |
| FB-CHAP04-N | `CHAP-04` Н, С | «Не сходится. Сверю ещё раз — снимок и некролог.» | "That doesn't fit. I'll compare again — the photo and the obituary." | − уверенность |
| FB-CHAP04-E1 | Л: не та фигура как Тарн | «У этого нет перстня.» | "This one has no ring." | |
| FB-CHAP04-E2 | Л: не та фигура как Вельд | «В кармане у этого не рейсфедер.» | "That's not a drawing pen in his pocket." | |
| FB-CHAP04-E3 | Л: не тот знак | «На лацкане другой знак.» | "There's a different sign on the lapel." | |

### 9.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`. Самолюбование — `REACT-WORK03-1` (мастерская) и `REACT-MAZE03-1` (сад), с поправкой.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-WORK01-1 | clean · calm | «Щелчок — и дверь подалась. Пахнуло маслом.» | "A click — and the door gives. A smell of oil." |
| REACT-WORK01-2 | story · thoughtful | «Знаки из библиотеки открыли мастерскую. Кто ещё знал их?» | "The signs from the library opened the workshop. Who else knew them?" |
| REACT-WORK01-3 | after_errors · calm | «Четыре диска, и я крутила каждый трижды. Терпение, Клара.» | "Four discs, and I turned each one three times. Patience, Clara." |
| REACT-WORK02-1 | clean · surprised | «Ключ от часов сел как родной.» | "The clock key fits as if it belonged there." |
| REACT-WORK02-2 | story · thoughtful | «Один ключ — и часы, и станок. Тарн всё делал под одну руку?» | "One key for the clock and the machine. Did Tarn make everything for one hand?" |
| REACT-WORK02-3 | after_errors · smile | «Я перепробовала полсумки. Ключ был в ней с самого начала.» | "I tried half my bag. The key was in it all along." |
| REACT-WORK03-1 | clean · smile | «Шифр Тарна читаю, как газету. Ну, почти как газету.» | "I read Tarn's cipher like a newspaper. Well, almost like a newspaper." |
| REACT-WORK03-2 | story · thoughtful | «Код есть, ящика нет. Кто в этом доме знает опись мастерской?» | "A code, but no drawer. Who in this house knows the workshop's inventory?" |
| REACT-WORK03-3 | after_errors · calm | «Станок терпеливее меня. Пришлось у него поучиться.» | "The machine is more patient than I am. I had to learn from it." |
| REACT-WORK06-1 | clean · calm | «Кочерга провернула винт. Ключ у меня.» | "The poker turns the screw. The key is mine." |
| REACT-WORK06-2 | story · thoughtful | «Ключ от котельной. Зачем Тарн прятал его так старательно?» | "A boiler-room key. Why did Tarn hide it so carefully?" |
| REACT-WORK06-3 | after_errors · smile | «Сходила за кочергой. Великие сыщики тоже ходят пешком.» | "I fetched the poker. Great detectives walk too." |
| REACT-MAZE02-1 | clean · surprised | «Последний страж повернулся — и колонна щёлкнула.» | "The last guardian turns — and the column clicks." |
| REACT-MAZE02-2 | story · thoughtful | «Стражи стерегли стержень. Тарн не хотел, чтобы часы шли без спроса?» | "The guardians kept the rod. Didn't Tarn want the sundial telling time without leave?" |
| REACT-MAZE02-3 | after_errors · calm | «Один страж тянет другого, а я гоняла всех четверых. Терпение, Клара.» | "One guardian drags the next, and I chased all four. Patience, Clara." |
| REACT-MAZE03-1 | clean · smile | «Тень, сова и север — и вот код. Солнце работает на меня. Сегодня, по крайней мере.» | "Shadow, owl and north — and there's the code. The sun works for me. Today, at least." |
| REACT-MAZE03-2 | story · thoughtful | «Часы скажут код только утром, при солнце. Тарн ждал меня именно днём?» | "The dial gives its code only by morning sun. Did Tarn expect me in daylight on purpose?" |
| REACT-MAZE03-3 | after_errors · calm | «Пробки выскакивали, я вставляла. Упрямство — тоже метод.» | "The plugs popped out, I put them back. Stubbornness is a method too." |
| REACT-CHAP01-1 | clean · calm | «Три знака — и дверь часовни открыта.» | "Three signs — and the chapel door is open." |
| REACT-CHAP01-2 | story · thoughtful | «Часовня на замке Тарна. Что он хранит за ней?» | "A chapel under Tarn's own lock. What is he keeping inside?" |
| REACT-CHAP01-3 | after_errors · smile | «Кольцо к кольцу, Клара. Сначала смотреть, потом крутить.» | "Ring to ring, Clara. Look first, turn after." |
| REACT-CHAP02-1 | clean · surprised | «Свет пошёл по взгляду совы, от звезды к звезде.» | "The light ran along the owl's gaze, from star to star." |
| REACT-CHAP02-2 | story · thoughtful | «Те же звёзды, что на картине в холле. Зачем Тарн повторил их здесь?» | "The same stars as in the hall painting. Why did Tarn repeat them here?" |
| REACT-CHAP02-3 | after_errors · calm | «Я гоняла зайчика по всему витражу. Зато видела каждую звезду.» | "I chased that spot of light all over the window. At least I saw every star." |
| REACT-CHAP03-1 | clean · surprised | «Последняя плита — и под алтарём открылась ниша.» | "The last slab — and a niche opens under the altar." |
| REACT-CHAP03-2 | story · thoughtful | «Перо и чужая печатка. Чья она?» | "A feather and someone else's seal. Whose?" |
| REACT-CHAP03-3 | after_errors · calm | «Плиты не прощают спешки. Как и этот дом.» | "The slabs don't forgive haste. Nor does this house." |
| REACT-CHAP04-1 | clean · thoughtful | «Перстень, рейсфедер, знак на лацкане. Сошлось.» | "The ring, the drawing pen, the sign on the lapel. It fits." |
| REACT-CHAP04-2 | story · thoughtful | «Знак Вельда. Почему он на печатке у Тарна?» | "Veld's sign. Why does Tarn keep it on a seal?" |
| REACT-CHAP04-3 | after_errors · calm | «Я сверяла лица, а надо было — карманы.» | "I was comparing faces, when I should have compared pockets." |

### 9.4. Подсказки «Мысли» (только навигация)

Тексты одни для Л и Н; на С кнопки нет. Без значений, порядка и способа; без «здесь» и «рядом».

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-WORK01-A1 | `G-16`, область | «Мастерская — за садовой калиткой, у восточного крыла.» | "The workshop is through the garden gate, by the east wing." | |
| HINT-NAV-WORK01-P1 | точно | «Знаки её двери я нашла в библиотеке — те, что под Совой.» | "I found the signs for its door in the library — the ones under the Owl." | |
| HINT-NAV-WORK02-A1 | `S-17`, область | «Станок в мастерской стоит без рукояти.» | "The machine in the workshop has no crank." | |
| HINT-NAV-WORK02-P1 | точно | «Что у меня в сумке с квадратным гнездом?» | "What in my bag has a square socket?" | |
| HINT-NAV-WORK02-M-KEY | нет `IT-CLOCK-KEY` | «Ключ, которым я заводила часы в холле.» | "The key I wound the hall clock with." | |
| HINT-NAV-WORK03-A1 | `S-17`, область | «Лента в станке напечатала полоску.» | "The machine has printed a strip from the tape." | |
| HINT-NAV-WORK03-P1 | точно 1 | «Это шифр Тарна. Его легенда — на часах в холле.» | "It's Tarn's cipher. The key to it is on the hall clock." | |
| HINT-NAV-WORK03-P2 | точно 2 | «Колёса станка — со знаками. Записка Тарна на станине.» | "The machine's wheels carry signs. Tarn's note is on the frame." | |
| HINT-NAV-WORK03-M-SIGNS | нет знаков 5–7 | «Знаки и их числа — в блокноте, на странице "Знаки".» | "The signs and their numbers — in my notebook, on the 'Signs' page." | |
| HINT-NAV-WORK06-A1 | `S-18`, область | «Тиски в мастерской держат ключ.» | "The vice in the workshop is holding a key." | |
| HINT-NAV-WORK06-P1 | точно | «Воротка нет. Нужен длинный железный прут.» | "No bar. I need a long iron rod." | |
| HINT-NAV-WORK06-M-POKER | нет `IT-POKER` | «Кочерга осталась у двери оранжереи.» | "The poker was left by the orangery door." | |
| HINT-NAV-GNOMON-A1 | Ф-III-2, область | «У солнечных часов нет стержня.» | "The sundial has no rod." | |
| HINT-NAV-GNOMON-P-STATUES | ближе центр | «Стражи вокруг часов что-то стерегут.» | "The guardians round the sundial are keeping something." | выбор при выдаче |
| HINT-NAV-GNOMON-P-BENCH | ближе мастерская | «На верстаке в мастерской лежало что-то латунное.» | "There was something brass on the workshop bench." | |
| HINT-NAV-MAZE02-P1 | `MAZE-02`, точно | «У основания колонны надпись про стражей.» | "There are words about the guardians at the foot of the column." | `DOC-MAZE-GUARDS` |
| HINT-NAV-MAZE03-A1 | `MAZE-03`, область | «Солнечные часы в центре лабиринта.» | "The sundial at the centre of the maze." | |
| HINT-NAV-MAZE03-P1 | точно 1 | «На ободе надпись про сову и север.» | "The words on the rim are about the owl and the north." | |
| HINT-NAV-MAZE03-P2 | точно 2 | «Когда пробки встанут, у часов откроется ещё кое-что.» | "Once the plugs are in place, the sundial will show something more." | v0.2: без строки чтения; не называет кольца и тень (способ) |
| HINT-NAV-CHAP01-P2 | `CHAP-01`, точно 2 | «Замок часовни похож на солнечные часы. Снимок часов — в блокноте.» | "The chapel lock looks like the sundial. My photo of the dial is in the notebook." | новый ID; `SNAP-MAZE-DIAL` |
| HINT-NAV-MAZE03-M-SIDES | нет сторон 5–7 | «У каждого знака своя сторона света — в блокноте.» | "Each sign has its own point of the compass — in my notebook." | |
| HINT-NAV-CHAP01-A1 | `CHAP-01`, область | «Дверь часовни — со знаками.» | "The chapel door has signs on it." | |
| HINT-NAV-CHAP01-P1 | точно | «Код — с солнечных часов.» | "The code comes from the sundial." | |
| HINT-NAV-CHAP02-A1 | `CHAP-02`, область | «Зеркало на алтаре часовни.» | "The mirror on the chapel altar." | |
| HINT-NAV-CHAP02-P1 | точно | «Солнце из окошка. Куда смотрит сова на витраже?» | "Sun from the little window. Where does the owl on the glass look?" | |
| HINT-NAV-CHAP03-A1 | `CHAP-03`, область | «Плиты перед алтарём.» | "The slabs before the altar." | |
| HINT-NAV-CHAP03-P1 | точно | «Порядок — по линии на витраже.» | "The order follows the line on the window." | |
| HINT-NAV-CHAP04-A1 | `CHAP-04`, область | «Доска на стене часовни.» | "The plaque on the chapel wall." | |
| HINT-NAV-CHAP04-P1 | точно | «О Вельде писали в некрологе — он в папке Тарна.» | "Veld's obituary is in Tarn's folder." | |
| HINT-NAV-END5-M-WORK | нет `WORK-03` или `WORK-06` | «В мастерской ещё не всё сделано.» | "There's still work left in the workshop." | |
| HINT-NAV-END5-M-HOUSE | `G-19` | «Пора в дом — Марта звала к обеду.» | "Time to go in — Martha called me to lunch." | |

---

## 10. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.valve_key | сумка | Ключ от котельной | Boiler-room key | |
| item.valve_key.desc | осмотр | Стальной ключ с длинной бородкой. На бирке — котёл. Из тисков в мастерской. | A steel key with a long bit. A boiler on its tag. From the workshop vice. | |
| item.gnomon | сумка | Стержень солнечных часов | Sundial rod | |
| item.gnomon.desc | осмотр | Латунный треугольник с квадратной пяткой. Из колонны солнечных часов. | A brass triangle with a square heel. From the sundial's column. | |
| item.gnomon_spare | сумка | Запасной стержень | Spare sundial rod | |
| item.gnomon_spare.desc | осмотр | Латунный треугольник с квадратной пяткой. С верстака мастерской. | A brass triangle with a square heel. From the workshop bench. | |
| item.weld_seal | сумка | Печатка | Seal | имя Вельда не в названии |
| item.weld_seal.desc | осмотр | Латунная печатка, знак — маятник в квадрате. Из ниши под алтарём. | A brass seal, its sign a pendulum in a square. From the niche under the altar. | |
| item.feather4 | сумка, слот «Совиный путь» | Латунное перо: четвёртое | Brass feather: the fourth | v0.3; = заглушка `strings_zone5_stub.yaml`, как `item.feather2` |
| item.feather4.desc | осмотр | Четвёртое латунное перо Совиного пути. На нём звезда. Лежало в нише под алтарём часовни, рядом с печаткой. | The fourth brass feather of the Owl Path. A star is cut into it. It lay in the niche under the chapel altar, beside a seal. | v0.3; знак пера — звезда (spec, `CHAP-03` «Даёт»: F4 «Звезда») |

**Метки мастеров (v0.3).** Метка — личный знак мастера, всегда «знак + рамка» (библия 9.1). Канон: Тарн — «Сова в круге», Вельд — «Маятник в квадрате». Подписи для экранов (табличка вариантов `CHAP-04` шаг 3, крупные планы, сумка). Ключ — `mark.<знак>_<рамка>`, знак — как в `sign.*`. Готовыми строками, а не шаблоном «{sign} в круге»: в других языках знак склоняется или меняет порядок. На Л в табличке 4 варианта, на Н и С — 16 (8 знаков × 2 рамки): какие 8 знаков — по values `mark_options`, ответ всегда `pendulum_square`. Имена мастеров в подписях не звучат: табличка не должна подсказывать.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| mark.owl_circle | метка Тарна | Сова в круге | Owl in a circle | дверь мастерской, перстень на фото |
| mark.pendulum_square | метка Вельда | Маятник в квадрате | Pendulum in a square | ответ `CHAP-04`; печатка, брошь, книга Марты |
| mark.owl_square | вариант | Сова в квадрате | Owl in a square | |
| mark.pendulum_circle | вариант | Маятник в круге | Pendulum in a circle | |
| mark.key_circle | вариант | Ключ в круге | Key in a circle | |
| mark.key_square | вариант | Ключ в квадрате | Key in a square | |
| mark.gear_circle | вариант | Шестерня в круге | Gear in a circle | |
| mark.gear_square | вариант | Шестерня в квадрате | Gear in a square | |
| mark.moon_circle | вариант | Луна в круге | Moon in a circle | |
| mark.moon_square | вариант | Луна в квадрате | Moon in a square | |
| mark.feather_circle | вариант | Перо в круге | Feather in a circle | |
| mark.feather_square | вариант | Перо в квадрате | Feather in a square | |
| mark.star_circle | вариант | Звезда в круге | Star in a circle | |
| mark.star_square | вариант | Звезда в квадрате | Star in a square | |
| mark.wave_circle | вариант | Волна в круге | Wave in a circle | |
| mark.wave_square | вариант | Волна в квадрате | Wave in a square | |
| mark.lantern_circle | вариант | Фонарь в круге | Lantern in a circle | |
| mark.lantern_square | вариант | Фонарь в квадрате | Lantern in a square | |
| mark.title | заголовок таблички `CHAP-04` | Метка | Mark | короче, чем `pz.chap04.step3`; по желанию |

**Прочие строки интерфейса зоны 5.**

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| loc.work | карта | Мастерская | Workshop | = `room.workshop` |
| loc.chap | карта | Часовня | Chapel | = `room.chapel` |
| room.workshop | подпись комнаты | Мастерская | Workshop | |
| room.chapel | подпись комнаты | Часовня | Chapel | |
| vp.VP-WORK-0 | точка | Двор мастерской | Workshop yard | |
| vp.VP-WORK-1 | точка | Мастерская | Workshop | |
| vp.VP-CHAP-1 | точка | Часовня | Chapel | |
| exit.to_workshop | переход | В мастерскую | Into the workshop | |
| exit.to_yard | переход | Во двор | Out to the yard | |
| exit.to_chapel | переход | В часовню | Into the chapel | |
| exit.to_maze_centre | переход | В лабиринт | Into the maze | из часовни |
| end.zone.LOC-WORK | «Не осмотрено:» | мастерская | the workshop | |
| end.zone.LOC-CHAP | то же | часовня | the chapel | |
| slice.05.title | заголовок зоны | Утро второго дня: мастерская и часовня | The second morning: the workshop and the chapel | |
| pz.title.PZ-WORK-01 | экран | Дверь мастерской | The workshop door | |
| pz.title.PZ-WORK-02 | экран | Станок без рукояти | The machine without a crank | |
| pz.title.PZ-WORK-03 | экран | Станок-шифратор | The cipher machine | |
| pz.title.PZ-WORK-06 | экран | Тиски | The vice | |
| pz.title.PZ-MAZE-02 | экран | Стражи | The guardians | |
| pz.title.PZ-MAZE-03 | экран | Солнечные часы | The sundial | |
| pz.title.PZ-CHAP-01 | экран | Дверь часовни | The chapel door | |
| pz.title.PZ-CHAP-02 | экран | Витраж | The stained glass | |
| pz.title.PZ-CHAP-03 | экран | Плиты пола | The floor slabs | |
| pz.title.PZ-CHAP-04 | экран | Памятная доска | The memorial plaque | |
| cu.open.PZ-WORK-01 | кнопка крупного плана | Крутить диски | Turn the discs | |
| cu.open.PZ-WORK-03 | то же | Заняться станком | Work the machine | |
| cu.open.PZ-WORK-06 | то же | Заняться тисками | Work on the vice | |
| cu.open.PZ-MAZE-02 | то же | Повернуть стражей | Turn the guardians | |
| cu.open.PZ-MAZE-03 | то же | Заняться часами | Work on the sundial | |
| cu.open.PZ-CHAP-01 | то же | Крутить кольца | Turn the rings | v0.2: замок — три кольца |
| cu.open.PZ-CHAP-02 | то же | Повернуть зеркало | Turn the mirror | |
| cu.open.PZ-CHAP-03 | то же | К плитам | To the slabs | |
| cu.open.PZ-CHAP-04 | то же | Сверить снимок | Compare the photograph | |
| cu.review.PZ-MAZE-03 | кнопка крупного плана после решения | Рассмотреть циферблат | Look at the dial | QA r1 М-3: открытый циферблат крупно (программист) |
| cu.review.PZ-CHAP-02 | то же | Рассмотреть витраж | Look at the window | QA r1 Б-1: пометки «звезда → плита» крупно (программист) |
| pz.work01.open | кнопка | Открыть | Open | |
| pz.work03.punch | рычаг | Пробить | Punch | |
| pz.maze03.fix | кнопка | Закрепить | Fix in place | |
| pz.chap02.left_right | лимб | Влево — вправо | Left — right | |
| pz.chap02.up_down | лимб | Вверх — вниз | Up — down | |
| pz.chap04.step1 | шаг пачки | Где Тарн? | Which is Tarn? | |
| pz.chap04.step2 | шаг пачки | Где Вельд? | Which is Veld? | |
| pz.chap04.step3 | шаг пачки | Знак на лацкане Вельда: | The sign on Veld's lapel: | |
| pz.chap04.compare | кнопка | Сравнить | Compare | как `DOC-01` зоны 4 |
| topic.martha.workshop | тема | Мастерская | The workshop | |
| topic.martha.chapel | тема | Часовня | The chapel | |
| topic.martha.lunch | тема | Обед | Lunch | |
| UI-END5-01 | заголовок | Конец зоны 5 | End of zone 5 | |
| UI-END5-02 | подзаголовок | День второй, после обеда — следующая зона | Day two, after lunch — next zone | |
| UI-END5-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` — values `stats_total` |
| UI-END5-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END5-05 | бонусы остались | Остались необязательные загадки. Идти обедать? | Some optional puzzles are left. Go to lunch? | |
| UI-END5-06 | кнопка | Обедать | Go to lunch | |
| UI-END5-07 | кнопка | Остаться | Stay | |

---

## 11. Проверка честности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Замечание |
|---|---|---|
| `WORK-01` | `CL-WORKSHOP-SIGNS`, `DOC-PATH-002` | ✓ |
| `WORK-02` | вид хвостовика; ключ завода в сумке; `DLG-WORK-010` на Л и Н | ✓ |
| `WORK-03` | записка на станке (шифр Тарна), легенда циферблата холла, страница «Знаки» (числа 1–7) | ✓; на С без цифр — по толстым штрихам у 3, 6, 9, 12 |
| `WORK-06` | пустое отверстие винта; кочерга — у двери оранжереи (зона 4) | ✓ |
| `MAZE-02` | знаки медальонов, стороны знаков (страница «Знаки»), север — часовня | ✓ надпись `DOC-MAZE-GUARDS` (spec v0.3) |
| `MAZE-03` | гравировка «сова — север», полуденная черта к часовне, стороны знаков, тень | ✓ spec v0.3: под тенью по одному знаку в каждом из трёх колец, замок — копия трёх колец; кандидат один без надписи (решение 59 выполнено) |
| `CHAP-01` | `CL-CHAPEL-CODE` | ✓ |
| `CHAP-02` | витраж, линия, блики | ✓ исследование |
| `CHAP-03` | снимок с пометками; линия от глаза | ✓ надпись `DOC-CHAP-ALTAR` (spec v0.3) |
| `CHAP-04` | некролог `DOC-CLIP-004` (рейсфедер), перстень Тарна (портреты), вид рейсфедера (`DLG-WORK-080`) | ✓, если рейсфедер на фото и у чертежа рисуются одинаково; карандаши С — круглые, без щёчек |

Сюжет:
- никто не называет Феликса виновным, ходы, смазку, 23:30;
- Ида не называет деда;
- фамилия Иды не звучит;
- «соавтор» не звучит;
- Вельд нигде не «жив» — годы доски равны некрологу (библия 10).

---

## 12. Вопросы левел-дизайнеру (spec v0.1 не менял)

1. **(Снят в spec v0.3: кольца дают код без надписи; ключи `doc.maze.engraving.read.*` удалены.)** ~~Чтение тени.~~ Было: предлагаю дописать на обод вторую строку словами: «Первый знак — под тенью. Дальше — по часовой стрелке, по точкам». В release — «против часовой», по `rule.dir`. Число знаков дают точки пиктограммы. Так кандидат один на всех уровнях, а уровни различаются только подсказками (сова у черты на Л). Пиктограмма остаётся. Ключи — `doc.maze.engraving.read.cw/ccw`.
2. **Тиски.** «Вороток потерян» и «подпиливал бородку и бросил» спорят с актом V: недопиленный ключ должен открыть котельную (П31). Взамен: вороток Тарн снял сам — тиски держат ключ, как замок (библия v6.8, 6.1). Поменяла смысл `DLG-WORK-030` и `-032`.
3. **Рейсфедер на «сложном».** Некролог (`DOC-CLIP-004`; в spec ID ошибочно `DOC-STUDY-OBIT`) называет рейсфедер, но не описывает его. Предлагаю дать вид рейсфедера в мире: он лежит у чертежа привода в мастерской (`DLG-WORK-080`: «две стальные щёчки и винтик»). Карандаши на фото С должны быть круглые, без щёчек. Если игрок идёт в часовню раньше мастерской, бонус `CHAP-04` на С можно решить и позже. Тупика нет: доска не закрывается.
4. **Правило `MAZE-02`** в мире не написано. Предлагаю надпись у основания колонны (класс C): «Каждый страж — лицом к своей стороне» (`doc.maze.guards`). Добавить в 5.7 как разрешённую надпись. Подсказка `HINT-NAV-MAZE02-P1` — после этого.
5. **Правило `CHAP-03`.** Порядок «вдоль линии» держится на догадке. Предлагаю надпись на ступени алтаря «Куда смотрит сова — туда и иди» (`doc.chap.altar`, `DLG-CHAP-012`). Тот же смысл, что `LOGIC-CHAP-02`.
6. **Обед в полдень, а не «в час»** (2.1, 7.2 `MARTHA.lunch`). Конец зоны — бой двенадцати. Полдень рифмуется с часами («где сова смотрит на север — там полдень»).
7. **ID некролога:** `DOC-STUDY-OBIT` → `DOC-CLIP-004` (3.2, 6.10).
8. **`DLG-CHAP-001`:** без «сюда кто-то ходит». Цветы принёс Тарн 14-го, иначе игрок ищет посетителя, который не нужен. Ида пришла с астрами только сегодня и внутрь не входила.
9. **`DLG-CHAP-050`:** «колокол без языка — Тарн снял, чтобы не звонили зря» — это знание, которого у Клары нет. Оставила наблюдение «давно не звонит». Причина (1902 год) — в библии и у Марты (`KIT-312`) без объяснения.
10. **Новые ID:**
    - реплики: `DLG-KIT-312`, `DLG-CORD-003`, `DLG-JULB-020`, `DLG-WORK0-002`, `DLG-WORK-002`, `DLG-WORK-011`, `DLG-WORK-090/091` (эскиз совы, опц.), `DLG-MAZE-102/103/113/114`, `DLG-CHAP-011/012/022/031/041/043/044`;
    - логика: `LOGIC-MAZE-02-E`, `LOGIC-MAZE-03-E`;
    - реакции на ошибку: все `FB-*-E`;
    - подсказки: `HINT-NAV-GNOMON-*`, `HINT-NAV-MAZE02-P1`, `HINT-NAV-CHAP01-P2` (v0.2);
    - строки: `doc.maze.guards.title`, `doc.chap.altar.title`, `snap.maze_dial` (v0.2);
    - v0.3: `DLG-CHAP-032`, `DLG-LIV-110`, `nb.margin.feather4`, `item.feather4`, `item.feather4.desc`, `mark.*` (18 + `mark.title`).
14. **Точка кочерги (v0.3).** Предлагаю отдельную точку `HS-POKER-AGAIN` на кочерге у двери оранжереи (VP-LIV-1), а не первое касание двери (см. 0.4, п. 4).
11. **Эскиз совы (LL-1).** В 5.2 нет точки «ящик верстака». Если она будет, эскиз — силуэт без донца и без знаков (правило 5.7: знаки в мастерской только на перечисленных вещах).
12. **Ида и знаки.** Ида знает код двери мастерской (видела днём). Это канон для зоны 6: признание может это подтвердить. В зоне 5 об этом ни слова.
13. **Встреча с Идой.** Спрайт стоит у прохода к калитке (между В и Ю). Тогда реплика «у прохода» верна. Если стоит у прохода к часовне — `DLG-IDAM-001` годится и так.

---

## 13. Запрещённые слова — для проверки сборки (data_build)

**Зачем.** До признания Иды (зона 6, после доски `CASE-03`; ID сцены даст ЛД) её фамилия и родство с Вельдом не должны появиться ни в одной строке игры. Иначе связь «Ида — Вельд» (развилка Ф-III-1) решается без загадок (библия v6.8, 4). Имя **Оскара** Вельда при этом законно: некролог, доска, `CL-WELD-BROOCH`, `LOGIC-CHAP-04` и другие строки о нём.

**Область проверки.** Текстовые поля RU и EN (`text_ru`, `text_en`, строки `ui/*.yaml`, документы) всех строк, доступных до зоны 6 включительно, кроме строк признания Иды и всего, что после него. Столбцы «Контекст» и «Заметка» в spec и текстах — не игровые, не проверяются.

### 13.1. Запрещено в любой строке (зоны 1–5)

Регистр не важен, регулярные выражения — Python `re`, флаг `IGNORECASE | UNICODE`.

| # | RU | EN | Что ловит |
|---|---|---|---|
| 1 | `Ид[аыеуо]й?\s+Вельд` | `Ida\s+Veld` | имя + фамилия: «Ида Вельд», «Иды Вельд», «Иде Вельд», «Иду Вельд», «Идой Вельд» |
| 2 | `(барышн\w*|госпож\w*|фрейлейн)\s+Вельд` | `(Miss|Mrs|Ms|Madam|Fräulein)\.?\s+Veld` | обращение по фамилии |
| 3 | `Ид[аыеуо]й?\s+В\.` · `\bИ\.\s?В\.` | `Ida\s+V\.` · `\bI\.\s?V\.` | инициал фамилии («Ида В.», «И. В.»). Не путать с «В.» Вероники — правило 1 требует имени Иды рядом, правило 3b — двух инициалов подряд |
| 4 | `внук\w*` · `внуч\w*` · `дед\w*` (в строках об Иде) | `grandchild\w*` · `granddaughter\w*` · `grandfather\w*` · `grandpa\w*` (в строках об Иде) | родство. «Дед», «grandfather» запрещены, если в той же строке есть имя Иды (правило 13.2). «Внучка» и "granddaughter" запрещены везде |
| 5 | `Вельд\w*` рядом с «каталог\w*» | `Veld\w*` рядом с `catalogu?e\w*` | «каталог Вельда» и подобное — каталог ведёт Ида |
| 6 | `Ида\s+Оскаровна` и любые отчества на `-овна` рядом с «Ида» | — | отчество от «Оскар» |

### 13.2. Запрещено в одной строке вместе (зоны 1–5)

Строка нарушает правило, если в ней одновременно есть **A** и **B**.

| A (Ида) | B (Вельд, родство) |
|---|---|
| RU `\bИд(а|ы|е|у|ой)\b` | RU `Вельд\w*`, `дед\w*`, `бабушк\w*`, `внуч\w*` |
| EN `\bIda('s)?\b` | EN `Veld\w*`, `grandfather\w*`, `grandmother\w*`, `granddaughter\w*`, `grandpa\w*`, `grandma\w*` |

**Исключения (белый список ID):** пока пусто. «Письма бабушки» в зоне 6 (`IDA-02`) — после П25, вне области 13.1, но в той же строке с «Ида» нельзя и там до признания (заголовок документа — «Письма в каталоге» / "Letters in the catalogue"; в spec зоны 6 учесть).

### 13.3. Ложные срабатывания, которые надо пропускать

- `Ид[ау]` внутри других слов: «Иду» как глагол («Иду. День вышел длиннее…», `DLG-HALL-201`; «Иду. Посмотрим…», `DLG-SUP-012`). Правило 13.2 для RU ищет `\bИд(а|ы|е|у|ой)\b` — **«Иду»-глагол попадёт**. Поэтому для формы «Иду» проверять только вместе с B; в строках выше B нет, нарушения нет.
- «Вельд» без Иды — законно (Оскар Вельд).
- «В.» — Вероника (зона 4), «С. К.», «А. Т.» — не трогать.

### 13.4. Что сейчас в текстах (проверено сценаристом вручную)

- Зоны 1–5: «Ида Вельд» / "Ida Veld" встречается только в столбцах «Заметка» (`slice-04-texts.md`, `pz.case02.chip.ida`, раздел 15) и в библии — в игру не идёт.
- Игровые строки с «Вельд»: `doc.clip004` (зона 2), `DLG-CHAP-040/042/044`, `doc.chap.board`, `card.cl_weld_brooch`, `nb.clue.cl_weld_brooch.*`, `LOGIC-CHAP-04`, `REACT-CHAP04-2`, `HINT-NAV-CHAP04-P1`, `pz.chap04.step2/3`. Ни в одной нет имени Иды.
- `nb.clue.cl_weld_brooch.thought` («…И на броши Иды?») — **есть «Иды» без «Вельд»**, но в той же карточке `.seen` называет Вельда. Это разные поля, проверка по полю — нарушения нет. Если проверка будет по карточке целиком, переписать вторую фразу `.thought` на «И на той броши у часовни?» / "And on the brooch I saw by the chapel?".
