# Зона 10 «Утро дня 3: погреб, котельная, вход в ходы» — тексты RU/EN

Статус: **v0.1 (19.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-10-spec.md` **v0.2** (в v0.2: лишние колёса в лотке `BOIL-01`, сторона носика у крючков `STUDY-06`) и решению директора 78 (`docs/00-brief.md`). Если ID здесь и в spec разойдутся, ID берётся из spec, текст — отсюда. Новые ID и правки spec — раздел 13.
Опоры:
- библия **v7.0**: 4 — Юлиан, Ида, доктор; 6.1–6.2 — Феликс, погреб, котельная, «Строительные планы»; 6.4 — улики 4, 8, 10; 6.7 — перо F6; 7.3 — акт V; 7.4 — лок. 24, 25;
- `docs/story/dialogue-style.md`;
- `slice-09-texts.md` — формат; `slice-08-texts.md` — телеграмма нотариусу (`doc.sec.carbon.a`); `slice-03-texts.md` — голос Юлиана, его признание (`JCONF`), Феликс о планах; `slice-02-texts.md` — `DLG-BILJ-031`, `fact.felix.back`, `q.wire`.

---

## 0. Правила файла

- **Формат** — как `slice-09-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`; RU в «ёлочках», EN в "прямых"; цитата внутри RU — в "прямых", внутри EN — в 'одинарных'. Документы и интерфейс: `Ключ | Где | RU | EN | Заметка`, без кавычек, перевод строки — `\n`. Символа `|` в текстах нет.
- **Числа.** Значения загадок — подстановки из `values`, имена только `[a-z_]`: `{limit}`, `{route_valve}`, `{route_tower}`, `{gate_evening}`, `{felix_back_time}` (новая, 13 п. 3), в ответах на ошибку — `{n}`, `{m}`. Давления, зубья, перемычки, номера на шкалах рисует движок (класс A), в текстах их нет. Сюжетные числа — словами: «третью ночь», «в половине первого» (как `DLG-JCONF-003` зоны 3), «двадцать лет» (слова из зоны 7), дата «17 окт.» в шапке списка — сюжет.
- **Утро, день.** Без вечерних слов: лампы, «спать», «темно в доме» не звучат. Темнота — только за стеллажом и за шкафом.
- **Голос Клары.** Наблюдение плюс вопрос; самолюбование — не чаще одной реплики из пяти на локацию, с поправкой: погреб — `REACT-CEL04-1`, котельная — `REACT-BOIL01-1`, кабинет — нет.
- **Чего никто не говорит в зоне 10:**
  - Клара не называет виновного: ни «Феликс», ни «Ром», ни «он» при ходах, смазке, планах, хлебе (`DLG-STUDY-060` — без местоимения, по образцу решения 75). Имя Феликса звучит только у Марты и Юлиана как факт («уехали», «заглянул мокрый»);
  - «Хальд», «инспектор», «полиция» — зона 11;
  - предчувствия: «что-то случится», «будьте осторожны», «не ходите туда» — ни у Марты, ни у Иды. Темнота у порога — настроение, не предупреждение;
  - «Гримм», номер поставщика — в зоне 10 не нужны.
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели на С без адреса (`*.hard`).
- **Ключи** не повторяют ключи зон 1–9 (проверено по `slice-01…09-texts.md` и `game/data/ui/*.yaml`). Переиспользуются без копирования: `q.wire` (зона 2), `item.valve_key` (зона 5), `item.lantern` (зона 9), `sign.moon`, `colour.moon`.
- **Программисту (sync):** раздел `TEXTS10` — тело реплик от «## 1. Вход» до «## 11. Строки интерфейса». Говорящие — все в `SPEAKERS`: `КЛАРА`, `МАРТА`, `ЮЛИАН`, `ИДА`, `ДОКТОР`.

### 0.1. Ответы на вопросы ЛД (spec 14.1)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | **17-е, нотариус: чем кончится** | **Утро (зона 10).** Нотариус с утра телефонировал в дом: без хозяина он в усадьбу не поедет. Вероника и Феликс поехали к нему в город сами — Вероника по делам фабрики, Феликс «с бумагами хозяина». Марта говорит это одной репликой (`DLG-MARTHA-Z10-003`), без выводов. Так держится телеграмма зоны 8 «приезд семнадцатого подтверждается»: приезд был назначен и отменён из-за исчезновения. **Итог (предлагаю для акта VI, звучит за ужином, не в зоне 10):** нотариус **ничего не вскрыл и не огласил**. Он сказал одно: 7 октября Тарн письмом известил его, что составил **новое завещание** и передаст его сам 17-го. Пока Тарна нет и новое завещание не предъявлено, у нотариуса лежит **прежнее**, запечатанное, и он его не трогает. Следствия: (а) Вероника впервые слышит о новом завещании — трещина в её сухости («Отец мне не сказал»), это ведёт к примирению в финале; (б) Феликс и так ищет новое завещание (библия, день 2), но теперь знает: найдут — вскроют при нотариусе. Это мотив акта VI — опередить Клару на Совином пути; (в) в зоне 10 ни срока, ни угрозы — без предчувствий. Чисел и дат в итоге нет. **С библией не спорит**: завещание с признанием находят в конце Совиного пути (логлайн, промокашка `STUDY-03`). Решение — за директором |
| 2 | **Список для прачки** (улика 8) | `doc.kitchen.laundry` — листок Марты, строка «Рубашка Ф.Р. — манжета: чёрная смазка». Марта говорит о нём **без имени** и без выводов: «манжета вся в чёрном, ума не приложу, чем отстирывать» (`DLG-MARTHA-Z10-005`). Инициалы игрок видит на листке сам. Клара — только вопрос `Q-GREASE`, без «он» |
| 3 | **Показания Юлиана** (`BIL-03`) | `DLG-JUL10-*`. Юлиан молчит («Ваш ход»), пока Клара не приложит две карточки. Слоты написаны так, чтобы принять **любую** карточку в именительном падеже (на С — выбор из всего найденного): «…Доказательство: {gap}.» Дальше его вывод: «Звонили изнутри… значит, дело не в моих долгах» — и рассказ: в {felix_back_time} Феликс мокрый, «только что с автобуса»; в половине первого щель у книжного шкафа и запах смазки «как от машин» (графитовую он не назовёт — не механик). `DLG-BILJ-031` зоны 2 (не звучала) заменяется на `DLG-JUL10-023` (13 п. 4) |
| 4 | **`DLG-STUDY-060`** без местоимения | «Вот куда уходили по ночам.» / "So this is the way someone went at night." Безличное «уходили» не называет ни пола, ни числа |
| 5 | **Таблички Тарна** | Сами таблички — значки и числа (класс A), одинаковы в RU и EN. Слова правила — **подпись** под табличкой на экране (`pz.cel04.plate`, `pz.boil01.plate`, `pz.boil02.plate`), «как Клара читает». Если ЛД оставит таблички без слов, подписи уходят в `LOGIC-*`, правило всё равно видно по картинке |
| 6 | **v0.2: `STUDY-06`** — `FB-STUDY06-N` и `LOGIC-STUDY-06` | `FB-STUDY06-N` «Не поддаётся.» — общая, не говорит, гнездо не то или носик (проверка целиком, решение 76). `LOGIC-STUDY-06` (Н, С) — о стороне мазка: где стоит крючок и куда смотрит зацеп; звучит **после** решения. На Л — `LOGIC-STUDY-06-E` без стороны. Носик игрок замечает сам: при открытии экрана на Н/С — `DLG-STUDY-Z10-003` «у каждого — носик-зацеп», без слова «мазок». Навигационная P «Цвет смазки у крючков» из spec 8.3 и 13.1 — способ; заменена (13 п. 2) |
| 7 | **v0.2: `BOIL-01`** — лишние колёса | На Н/С при открытии щита — `DLG-BOIL-012` «колёс в лотке больше, чем гнёзд» (факт, не способ). `LOGIC-BOIL-01` — «колёса считаются от вала машины по одному; лишние ни к чему не подходят». Ошибка с лишним колесом — `FB-BOIL01-N` «Вал башни стоит» (не называет, какое колесо лишнее); `REACT-BOIL01-3` — о лишних колёсах |

### 0.2. Словарь зоны 10

| RU | EN | Заметка |
|---|---|---|
| погреб | the cellar | |
| котельная | the boiler room | |
| стеллаж с бутылками; бутылка-рукоять | wine rack; bottle handle | |
| кладовая | the pantry | |
| список для прачки | the laundry list | улика 8 |
| чёрная (графитовая) смазка / бурое масло | black (graphite) grease / brown oil | |
| мазок | smear | |
| манометр, баллон, перепускной кран, предохранитель | gauge, cylinder, transfer cock, safety valve | |
| шток, затвор | spindle, bolt | |
| кальки | tracings | |
| отвод, секция паропровода, свищ | outlet, pipe section, leak | |
| щит передач, колесо, перемычка, вал башни, кожух, лоток | gear panel, wheel, bridge, tower shaft, cover, tray | |
| топка | firebox | |
| ход, порог хода | passage, the threshold | |
| шкаф-дверь, упор-крючок, носик-зацеп | bookcase door, catch hook, hook nose | |

---

## 1. Вход: утро на кухне (`EV-ZONE10-ENTER`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z10-001 | VP-KIT-1, вход · КЛАРА (мысли, calm) | «Утро. Пахнет мылом и крахмалом. Марта уже за работой.» | "Morning. A smell of soap and starch. Martha's already at work." | `kit_laundry` |
| DLG-MARTHA-Z10-001 | сцена, без выбора · МАРТА (upset) | «Встали, госпожа Вест? А у нас вот те на: у барышни Иды ночью лист пропал. Со стола, пока спала.» | "Up already, Miss West? Well I never — Miss Ida's sheet went missing in the night. Off her desk, while she slept." | → `CL-FRAG-STOLEN` |
| DLG-MARTHA-Z10-002 | МАРТА (sad) | «Сама не своя с утра. Боится, что на неё подумают. Господь с вами, кто ж на неё подумает…» | "She's been all of a flutter since morning. Afraid people will think it was her. Lord, who'd think that of her…" | подозрение — через отрицание; без версий |
| DLG-MARTHA-Z10-003 | МАРТА (neutral) | «Вероника с господином Ромом с утра в город, к нотариусу: без хозяина он к нам ехать не стал. К ужину вернутся.» | "Miss Veronica and Mr Rom went into town first thing, to the notary — he wouldn't come out without the master. They'll be back for supper." | 0.1 п. 1; → `fact.martha.notary` |
| DLG-MARTHA-Z10-004 | МАРТА (upset), открывает кладовую · `pantry_open` | «И вот ещё напасть: третью ночь из кладовой хлеб пропадает. Не мыши ж — мыши караваи не носят.» | "And another thing: third night running, bread's gone from the pantry. Not mice — mice don't carry off loaves." | → `CL-BREAD` |
| DLG-MARTHA-Z10-005 | МАРТА (neutral), листок на столе | «А тут бельё для прачки. Манжета вся в чёрном — ума не приложу, чем это отстирывать.» | "And here's the washing for the laundress. A cuff all black — I can't think what'll shift that." | → `DOC-KITCHEN-LAUNDRY`, `CL-LAUNDRY`; имени нет — инициалы на листке |
| DLG-KIT-Z10-001 | листок прочитан · КЛАРА (мысли, thoughtful) | «"Ф.Р." — и чёрная смазка на манжете. Где её так можно испачкать?» | "'F.R.' — and black grease on the cuff. Where would you get that on yourself?" | → `Q-GREASE`; без «он» |
| DLG-KIT-Z10-002 | КЛАРА (calm) | «Хлеб уходит вниз? Дайте мне ключ от погреба, Марта.» | "Is the bread going downstairs? Give me the cellar key, Martha." | |
| DLG-MARTHA-Z10-006 | МАРТА (neutral) | «Берите, берите. Мне туда спускаться — колени уж не те.» | "Take it, take it. My knees aren't up to those stairs any more." | → `IT-CELLAR-KEY`; → `G-42` |
| DLG-KIT-Z10-010 | кладовая, `cu_kit_pantry` · КЛАРА (мысли, calm) | «Полка для хлеба пустая. А муки — целый мешок. Возьму горсть: пригодится.» | "The bread shelf is empty. But there's a whole sack of flour. I'll take a handful — it may come in useful." | → `IT-FLOUR` |
| DLG-KIT-Z10-010-B | кладовая повторно · КЛАРА (мысли, calm) | «Ещё горсть муки.» | "Another handful of flour." | без ограничения |

### 1.1. Марта днём (`MARTHA10`, необязательно)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MARTHA-Z10-010 | вступление · МАРТА (neutral) | «Обед ровно в {lunch_time}, госпожа Вест. А до того я вся тут, при корыте.» | "Lunch is at {lunch_time} sharp, Miss West. Till then I'm right here at the tub." | `{lunch_time}` — цифрами («13:00»), spec v0.3 |
| DLG-MARTHA-Z10-011 | MARTHA10.bread · МАРТА (upset) | «Третью ночь, говорю. Полкаравая — как не бывало. И дверь кладовой не взломана.» | "Third night, I tell you. Half a loaf — gone, just like that. And the pantry door not forced." | |
| DLG-MARTHA-Z10-012 | MARTHA10.cellar, после П24 · МАРТА (neutral) | «Погреб-то? Хозяин туда вино спускал. А я — только за соленьями, и то днём.» | "The cellar? The master kept his wine down there. I only go for the pickles, and that by day." | |

---

## 2. Погреб (VP-CEL-1) — КЛАРА (мысли)

### 2.1. Вход, дверь котельной, провод

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CEL-001 | первый вход · calm | «Холодно. Кирпичный свод, бочки — на каждой мелом год.» | "Cold. A brick vault, barrels — a year chalked on each." | |
| DLG-CEL-002 | следом · thoughtful | «Огарок на нижней ступени, в лужице воска. Сюда ходят — и недавно.» | "A candle stub on the bottom step, in a puddle of wax. Someone comes down here — and recently." | |
| DLG-CEL-003 | следом · thoughtful | «Огонёк в фонаре дрогнул. Сквозняк — под землёй?» | "The lantern flame flickered. A draught — underground?" | семя `CEL-01` |
| DLG-CEL-020 | провод на стене у R2 · thoughtful | «Провод звонка. Сверху, из кухни, — вниз и в стену.» | "The bell wire. From the kitchen above — down, and into the wall." | закрывает `Q-WIRE` → `q.wire.closed` |
| DLG-CEL-030 | дверь котельной, до `CEL-04` · calm | «Не поддаётся. А стрелки у манометров разные.» | "It won't give. And the gauge needles don't match." | |
| DLG-CEL-031 | шток, до `CEL-04` · calm | «Шток не идёт. Затвор ещё держит.» | "The spindle won't turn. The bolt's still holding." | |
| DLG-CEL-032 | после `CEL-05` · surprised | «Дверь ушла внутрь. Тёплым пахнет — здесь недавно топили.» | "The door swings inward. A warm smell — someone's had a fire going here not long ago." | `GT-P31`; → `G-44` |

### 2.2. Ночные визиты (`CEL-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CEL-010 | `crumbs` · thoughtful | «Крошки. Свежие.» | "Crumbs. Fresh ones." | |
| DLG-CEL-011 | `wax` · thoughtful | «Капли воска — цепочкой. Несли свечу.» | "Drops of wax — in a trail. Someone carried a candle." | |
| DLG-CEL-012 | `path` · thoughtful | «Пыль стёрта полосой. Ходят одной дорогой.» | "A strip worn through the dust. Always the same way." | |
| DLG-CEL-013 | `smear`, Н и С · surprised | «На перилах — чёрное. Блестит. Как в списке Марты.» | "Something black on the banister. Shiny. Like on Martha's list." | опора `STUDY-06` на С |
| DLG-CEL-014 | `match`, С · thoughtful | «Обгорелая спичка. Свечу задувало — сквозняком?» | "A burnt match. The candle kept blowing out — in a draught?" | |
| DLG-CEL-015 | все цели найдены · thoughtful | «Сюда ходят по ночам — со свечой и с хлебом. От лестницы к стеллажам.» | "Someone comes down here at night — with a candle and bread. From the stairs to the racks." | → `CL-CRUMBS` |

### 2.3. Вход в ходы через погреб (`CEL-01`, `CEL-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CEL-040 | стеллажи без муки · thoughtful | «Три одинаковых стеллажа. Сквозит. Откуда?» | "Three identical racks. There's a draught. From where?" | |
| DLG-CEL-041 | после `CEL-01` · surprised | «Мука ушла под средний стеллаж — полосой. Оттуда тянет.» | "The flour streamed under the middle rack. That's where the draught comes from." | → `CL-DRAFT` |
| DLG-CEL-042 | R2 после `CL-DRAFT` · thoughtful | «Бутылки на этом стеллаже — с рукоятями. Как на схеме в кукольном погребе.» | "The bottles on this rack have handles. Like on the diagram in the doll's-house cellar." | ведёт к `SNAP-DOLL-CELLAR` |
| DLG-CEL-051 | Л, рукояти отщёлкнулись · thoughtful | «На снимке лесенка с другой стороны.» | "On the sketch the little ladder is on the other side." | опора Л |
| DLG-CEL-050 | после `CEL-03` · surprised | «Стеллаж ушёл внутрь. Ход. Лесенка вниз — и темнота.» | "The rack swings inward. A passage. A ladder going down — and darkness." | `GT-P33`; → `Q-PASSAGE` |

---

## 3. Котельная (VP-BOIL-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BOIL-001 | первый вход · calm | «Чугун, медь, копоть. И тепло.» | "Cast iron, copper, soot. And it's warm." | |
| DLG-BOIL-002 | осмотр котла · surprised | «Котёл тёплый. А им, говорили, двадцать лет не пользуются.» | "The boiler's warm. Yet they said it hasn't been used for twenty years." | → `CL-BOILER-WARM`; без имени |
| DLG-BOIL-003 | валы под потолком · thoughtful | «Валы уходят в стену, на восток. К башне?» | "Shafts run into the wall, eastward. Towards the tower?" | |
| DLG-BOIL-020 | паропроводы до `BOIL-03` · thoughtful | «У отводов только номера. Какой куда ведёт?» | "The outlets only have numbers. Which one goes where?" | |
| DLG-BOIL-021 | после `BOIL-03` · thoughtful | «Кальки легли. Один отвод — к ходам, другой — к башне. Остальные — в дом.» | "The tracings fit. One outlet to the passages, another to the tower. The rest into the house." | → `CL-STEAM-ROUTE`, `SNAP-BOIL-ROUTE` |
| DLG-BOIL-022 | после `BOIL-02` · surprised | «Трубы загудели. Пар пошёл — к задвижке и к башне.» | "The pipes start to hum. Steam's through — to the valve and the tower." | → `CL-STEAM-SET` |
| DLG-BOIL-010 | щит до `BOIL-02` · calm | «Машина стоит. Пара нет.» | "The engine's still. No steam." | |
| DLG-BOIL-012 | экран щита, первое открытие, Н и С · thoughtful | «Колёс в лотке больше, чем пустых гнёзд.» | "There are more wheels in the tray than empty sockets." | v0.2: лишние колёса; факт, не способ |
| DLG-BOIL-011 | после `BOIL-01` · surprised | «Вал башни пошёл. Кожух сбоку отщёлкнулся — за ним латунное перо. Шестое.» | "The tower shaft turns. The side cover clicks open — a brass feather behind it. The sixth." | → F6, `CL-PATH-F6` |
| DLG-BOIL-015 | С, знак пера затёрт · thoughtful | «Знак затёрт чёрной смазкой. Здесь бывают часто.» | "The sign is smeared with black grease. Someone's here often." | касание «Протереть» |
| DLG-BOIL-030 | после `BOIL-04` · surprised | «Штамп библиотеки. И карандашные стрелки — у развилок.» | "The library stamp. And pencil arrows — at the forks." | → `CL-FELIX-PLAN`, `SNAP-PLANS-BURNT` |
| DLG-BOIL-031 | следом · thoughtful | «"Строительные планы". А говорили — отдали хозяину в руки.» | "'Building plans.' Yet we were told they went straight into the master's hands." | улика 4; без имени |

---

## 4. Ветка «кабинет»: Юлиан и шкаф (`BIL-03`, `STUDY-06`)

### 4.1. Юлиан (`JUL10`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-JUL10-001 | вступление, до `BIL-03` · ЮЛИАН (guarded) | «Опять вы. Я всё сказал — даже то, чего не стоило.» | "You again. I've told you everything — even what I shouldn't have." | |
| DLG-JUL10-010 | JUL10.night · КЛАРА (calm) | «Про ту ночь, Юлиан. Вы сказали не всё.» | "About that night, Julian. You haven't told me everything." | |
| DLG-JUL10-011 | ЮЛИАН (smile) | «Сказал, что хотел. Ваш ход, госпожа Вест.» | "I said what I meant to. Your move, Miss West." | → экран слотов |
| DLG-JUL10-020 | слоты верны · ЮЛИАН (thoughtful) | «Звонили изнутри, а снаружи никто не входил… Значит, дело не в моих долгах.» | "The call came from inside, and nobody came in from outside… So it's not about my debts." | |
| DLG-JUL10-021 | ЮЛИАН (guarded) | «Ладно. В половине первого, у сейфа. Книжный шкаф стоял не вплотную — щель.» | "All right. Half past midnight, at the safe. The bookcase wasn't flush — there was a gap." | |
| DLG-JUL10-022 | ЮЛИАН (thoughtful) | «И пахло смазкой. Резко, как от машин. Я решил — дядины игрушки.» | "And there was a smell of grease. Sharp, like machinery. I thought — uncle's toys." | графитовую не называет |
| DLG-JUL10-023 | ЮЛИАН (smile) | «А раньше, в {felix_back_time}, ко мне заглянул Феликс. Мокрый: "Только что с автобуса".» | "And earlier, at {felix_back_time}, Felix looked in. Soaked. 'Just off the bus.'" | вместо `DLG-BILJ-031` (13 п. 4); → `CL-FELIX-2330`, `fact.felix.back` |
| DLG-JUL10-024 | ЮЛИАН (upset) | «Я молчал, потому что сам был у сейфа. Теперь — всё. Правда всё.» | "I kept quiet because I was at the safe myself. That's all now. Really all." | |
| DLG-JUL10-025 | следом · КЛАРА (мысли, thoughtful) | «Щель у шкафа в кабинете — в половине первого. Кабинет пуст, а шкаф не на месте.» | "A gap at the study bookcase — at half past midnight. The study empty, and the bookcase out of place." | → `CL-JULIAN-SHELF`, `bookcase_seam` |
| DLG-JUL10-030 | вступление после `BIL-03` · ЮЛИАН (sad) | «Колода ждёт. А я, кажется, наконец выспался.» | "The deck's waiting. And I think I've finally had a night's sleep." | без бравады |

### 4.2. Шкаф кабинета (`STUDY-06`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-Z10-001 | шкаф до `CL-JULIAN-SHELF` · КЛАРА (мысли, calm) | «Книжный шкаф. Книги, пыль — ничего особенного.» | "The bookcase. Books, dust — nothing out of the ordinary." | шва не видно |
| DLG-STUDY-Z10-002 | шкаф после `CL-JULIAN-SHELF` · КЛАРА (мысли, thoughtful) | «Шов по раме. Значит, шкаф отходит. За книгами нижней полки — крючки.» | "A seam along the frame. So the bookcase moves. Behind the books on the bottom shelf — hooks." | → экран `STUDY-06` |
| DLG-STUDY-Z10-003 | экран, первое открытие, Н и С · КЛАРА (мысли, thoughtful) | «Три крючка. У каждого — носик-зацеп, смотрит вбок. Тронешь — перевернётся.» | "Three hooks. Each has a little nose that points sideways. Touch it and it flips." | v0.2; про мазок — ни слова |
| DLG-STUDY-060 | после `STUDY-06` · КЛАРА (мысли, surprised) | «Вот куда уходили по ночам.» | "So this is the way someone went at night." | без местоимения; `GT-P32`; → `Q-PASSAGE` |

---

## 5. Люди днём (необязательно)

### 5.1. Ида в библиотеке (`IDA10`)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDA10-001 | вступление · ИДА (sad) | «Госпожа Вест… Вы уже знаете?» | "Miss West… You've heard?" | `ida_lib` |
| DLG-IDA10-010 | IDA10.sheet · КЛАРА (calm) | «Расскажите, как пропал лист.» | "Tell me how the sheet went missing." | |
| DLG-IDA10-011 | ИДА (sad) | «Я уснула прямо за столом. Проснулась — листа нет. Только лампа догорела.» | "I fell asleep at my desk. When I woke, the sheet was gone. Only the lamp had burnt out." | → `fact.ida.stolen` |
| DLG-IDA10-012 | ИДА (upset) | «Марта со мной не разговаривает. Она думает, я сама его спрятала.» | "Martha won't speak to me. She thinks I hid it myself." | |
| DLG-IDA10-013 | ИДА (sad) | «Я бы не стала. Это всё, что от деда осталось.» | "I wouldn't. It's all I had left of my grandfather." | никого не обвиняет |
| DLG-IDADOOR-Z10 | дверь Иды в галерее · КЛАРА (мысли, calm) | «Заперто. Теперь Ида запирает дверь, даже когда уходит.» | "Locked. Ida locks her door now, even when she goes out." | spec 1.3 |

### 5.2. Доктор в гостиной (`CORD10`)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORD10-001 | вступление · ДОКТОР (guarded) | «А, госпожа Вест. Доброе утро… если его, знаете ли, можно так назвать.» | "Ah, Miss West. Good morning… if one can call it that, you know." | без «голубушки» — была в зоне 9 |
| DLG-CORD10-010 | CORD10.night · ДОКТОР (upset) | «Об оранжерее? Помилуйте, мне и так неловко. Вероника всё сказала — и правильно.» | "About the orangery? Please, I'm embarrassed enough. Veronica told you everything — and rightly." | |
| DLG-CORD10-020 | CORD10.cellar, после П24 · ДОКТОР (surprised) | «В погребе? Так-так… Помилуйте, я туда и дороги не знаю. Вина мне Марта носит.» | "In the cellar? Well, well… I don't even know the way down there. Martha brings me my wine." | о ходах не знает |

---

## 6. Документы и надписи

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.kitchen.laundry.title | `DOC-KITCHEN-LAUNDRY`, просмотрщик | Список для прачки | The laundry list | |
| doc.kitchen.laundry | листок Марты (B) | Для прачки. 17 окт.\nСкатерти, салфетки\nПростыни гостевые\nФартуки\nРубашка Ф.Р. — манжета: чёрная смазка. Чем выводить? | For the laundress. 17 Oct.\nTablecloths, napkins\nGuest sheets\nAprons\nShirt, F.R. — cuff: black grease. How to get it out? | без чисел-штук; дата — сюжет |
| pz.cel04.plate | подпись под табличкой Тарна (`CEL-04`) | Дверь — при равном давлении у двери.\nЗапасной — пуст. | The door — when the pressure at the door is equal.\nThe spare — empty. | 0.1 п. 5 |
| pz.cel04.limit | табличка, Н и С | Предохранитель: не больше {limit} перепусков | Safety valve: no more than {limit} transfers | |
| pz.boil02.plate | подпись под табличкой (`BOIL-02`) | Пар — только туда, куда велено.\nОткрытый конец — свищ. | Steam goes only where it's sent.\nAn open end is a leak. | |
| pz.boil01.plate | подпись под табличкой (`BOIL-01`) | Колёса сходятся, когда зубьев у пары — как на перемычке. | Two wheels mesh when their teeth add up to the number on the bridge. | |
| pz.bil03.title | экран-разговор | Разговор с Юлианом | Talking to Julian | |
| pz.bil03.s1 | реплика Клары, слот 1 | Ночью звонили со служебной линии. Доказательство: {gap}. | Someone used the works line that night. The proof: {gap}. | `{gap}` — карточка в именительном (0.1 п. 3) |
| pz.bil03.s2 | реплика Клары, слот 2 | После отметки в {gate_evening} ворота открывали один раз. Доказательство: {gap}. | After the mark at {gate_evening}, the gate was opened once. The proof: {gap}. | |
| pz.bil03.say | кнопка | Сказать | Say it | |

---

## 7. Блокнот

### 7.1. Карточки, вопросы, факты, снимки

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_laundry | `CL-LAUNDRY` (улика 8) | Рубашка Ф.Р.: на манжете — чёрная смазка | Shirt, F.R.: black grease on the cuff | |
| card.cl_bread | `CL-BREAD` | Третью ночь из кладовой пропадает хлеб | Bread has gone from the pantry three nights running | |
| card.cl_frag_stolen | `CL-FRAG-STOLEN` | Ночью у Иды со стола пропал лист деда | In the night Ida's grandfather's sheet vanished from her desk | |
| card.cl_crumbs | `CL-CRUMBS` | По ночам в погреб ходят: со свечой и хлебом, от лестницы к стеллажам | Someone goes down to the cellar at night: with a candle and bread, from the stairs to the racks | без имени |
| card.cl_boiler_warm | `CL-BOILER-WARM` | Котёл тёплый, хотя им «двадцать лет не пользуются» | The boiler is warm, though it 'hasn't been used for twenty years' | |
| card.cl_steam_route | `CL-STEAM-ROUTE` | Отвод {route_valve} — к задвижке ходов, отвод {route_tower} — к башне; остальные — в дом | Outlet {route_valve} — to the passage valve, outlet {route_tower} — to the tower; the rest — to the house | |
| card.cl_steam_set | `CL-STEAM-SET` | Пар пущен к задвижке ходов и к башне | Steam is let through to the passage valve and the tower | |
| card.cl_path_f6 | `CL-PATH-F6` | Шестое перо — Луна. За кожухом щита в котельной | The sixth feather — the Moon. Behind the panel cover in the boiler room | |
| card.cl_path_f6.hard | `CL-PATH-F6`, только С (spec 13 19.4, решение 88) | Шестое перо — знак затёрт смазкой. За кожухом щита в котельной | The sixth feather — its sign smeared with grease. Behind the panel cover in the boiler room | на С знак не назван (OBS-05) |
| card.cl_felix_plan | `CL-FELIX-PLAN` | Сожжённые «Строительные планы» — со стрелками у развилок ходов | The burnt 'Building plans' — with arrows at the passage forks | ID из spec; текст без имени |
| card.cl_draft | `CL-DRAFT` | Из-под среднего стеллажа тянет: мука уходит в щель | There's a draught from under the middle rack: the flour is drawn into a gap | |
| card.cl_julian_shelf | `CL-JULIAN-SHELF` (улика 10) | Юлиан: в половине первого у книжного шкафа кабинета — щель и запах смазки | Julian: at half past midnight, a gap at the study bookcase and a smell of grease | |
| card.cl_felix_2330 | `CL-FELIX-2330` | Юлиан: в {felix_back_time} Феликс вошёл мокрый — «только что с автобуса» | Julian: at {felix_back_time} Felix came in soaked — 'just off the bus' | `GATE-04` (зона 11) |
| q.grease | `Q-GREASE` | Откуда чёрная смазка на манжете? | Where did the black grease on the cuff come from? | |
| q.passage | `Q-PASSAGE` | Куда ведёт ход? | Where does the passage lead? | |
| q.wire.closed | `Q-WIRE` закрыт, `DLG-CEL-020` | Провод звонка уходит в погреб — и в стену | The bell wire goes down to the cellar — and into the wall | ответ на `q.wire` зоны 2 |
| fact.martha.notary | «Люди → Марта», `MARTHA-Z10-003` | Нотариус без хозяина не приехал; Вероника и господин Ром уехали к нему, вернутся к ужину | The notary wouldn't come without the master; Veronica and Mr Rom went to him and will be back for supper | |
| fact.ida.stolen | «Люди → Ида», `IDA10-011` | Уснула за столом — проснулась, листа нет | Fell asleep at her desk — woke to find the sheet gone | |
| snap.boil_route | `SNAP-BOIL-ROUTE` | Схема котельной с кальками | The boiler-room diagram with tracings | |
| snap.plans_burnt | `SNAP-PLANS-BURNT` | Обгоревшие «Строительные планы» | The burnt 'Building plans' | |
| nb.margin.feather6 | `CL-PATH-F6` | Перо шестое — под землёй. Тарн ведёт меня всё ниже. | Feather six — underground. Tarn is leading me further down. | ряд `nb.margin.feather*` |
| nb.margin.cellar | после `CL-CRUMBS` | Хлеб, свеча, чёрная смазка. Кто-то живёт ночью — внизу. | Bread, a candle, black grease. Someone lives by night — down below. | карандаш, без имени |
| nb.casepage.zone10 | страница дела, после `EV-ZONE10-END` | 17 октября, утро. У Иды ночью пропал лист деда. Вероника и господин Ром — у нотариуса в городе. В погребе следы ночных походов, котёл тёплый; пар пущен к ходам и к башне, шестое перо — Луна. Вход в ходы открыт. | 17 October, morning. Ida's grandfather's sheet vanished in the night. Veronica and Mr Rom are at the notary's in town. In the cellar, signs of night visits; the boiler is warm; steam is through to the passages and the tower, the sixth feather is the Moon. The way into the passages is open. | без вывода о виновном |
| nb.casepage.zone10.hard | страница дела, только С (spec 13 19.4, решение 88) | 17 октября, утро. У Иды ночью пропал лист деда. Вероника и господин Ром — у нотариуса в городе. В погребе следы ночных походов, котёл тёплый; пар пущен к ходам и к башне, шестое перо — в смазке, знака не разобрать. Вход в ходы открыт. | 17 October, morning. Ida's grandfather's sheet vanished in the night. Veronica and Mr Rom are at the notary's in town. In the cellar, signs of night visits; the boiler is warm; steam is through to the passages and the tower, the sixth feather is smeared, its sign unreadable. The way into the passages is open. | без вывода о виновном; знак F6 не назван |

`fact.felix.back` открывается после `DLG-JUL10-023`. Ключ заведён в зоне 2 (`slice-02-texts.md`, там время цифрами); по spec v0.3 текст теперь здесь, с подстановкой. Строку в зоне 2 при следующей правке убрать, чтобы ключ не жил в двух файлах:

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| fact.felix.back | «Люди → Феликс», `JUL10-023` | Около {felix_back_time} заглянул к Юлиану мокрый: «только что с автобуса» (Юлиан) | About {felix_back_time} looked in on Julian, soaked: 'just off the bus' (Julian) | заменяет текст зоны 2 |

### 7.2. Поля карточек (`.where` / `.seen` / `.thought`)

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_laundry.where | Кухня, список Марты для прачки | The kitchen, Martha's laundry list |
| nb.clue.cl_laundry.seen | Рубашка с инициалами «Ф.Р.»; на манжете — чёрная смазка. | A shirt marked 'F.R.'; black grease on the cuff. |
| nb.clue.cl_laundry.thought | Чёрная, блестящая. Такой в доме не мажут ни двери, ни часы. | Black and shiny. Not what the doors or clocks in the house are oiled with. |
| nb.clue.cl_julian_shelf.where | Бильярдная, слова Юлиана | The billiard room, Julian's words |
| nb.clue.cl_julian_shelf.seen | В половине первого — щель у книжного шкафа, запах смазки. Кабинет пуст. | At half past midnight — a gap at the bookcase, a smell of grease. The study empty. |
| nb.clue.cl_julian_shelf.thought | Шкаф отходит. Куда — и кто через него ходит? | The bookcase moves. Where to — and who goes through it? |
| nb.clue.cl_crumbs.where | Погреб, пол у лестницы и перила | The cellar, the floor by the stairs and the banister |
| nb.clue.cl_crumbs.seen | Свежие крошки, воск цепочкой, тропа в пыли до стеллажей. | Fresh crumbs, a trail of wax, a path in the dust to the racks. |
| nb.clue.cl_crumbs.thought | Хлеб из кладовой уходит сюда. Дальше — куда? | The bread from the pantry comes down here. And then where? |

---

## 8. Конец зоны: порог и обед

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z10-OPEN-A | порог хода, нет F6, Л и Н · КЛАРА (мысли, thoughtful) | «Сначала котельная. Я там ещё не всё поняла.» | "The boiler room first. There's still something there I haven't worked out." | 13 п. 6 |
| DLG-Z10-OPEN-B | нет `CL-CRUMBS`, Л и Н · КЛАРА (мысли, thoughtful) | «Сначала — пол погреба. Внизу я ещё не всё осмотрела.» | "First, the cellar floor. I haven't looked at everything down here yet." | |
| DLG-Z10-OPEN-H | любое незакрытое, С · КЛАРА (мысли, calm) | «Не сейчас.» | "Not now." | |
| DLG-Z10-THRESH | порог, обязательное есть, до касания Марты · КЛАРА (мысли, thoughtful) | «Лесенка вниз — и темнота. Пойду после обеда, с полным фонарём.» | "A ladder down — and darkness. I'll go after lunch, with the lantern filled." | без предчувствия |
| DLG-Z10-LUNCH-001 | `EV-Z10-LUNCH`, колокольчик сверху · МАРТА (neutral), голос | «Госпожа Вест! Обед!» | "Miss West! Lunch!" | звук `martha_bell`; → `G-46` |
| DLG-MARTHA-Z10-020 | касание Марты на кухне · МАРТА (smile) | «Садитесь, пока не остыло. Вероника с господином Ромом к ужину будут.» | "Sit down before it gets cold. Miss Veronica and Mr Rom will be back for supper." | → `EV-ZONE10-END` |
| DLG-Z10-002 | после `MARTHA-Z10-020` · КЛАРА (мысли, calm) | «Ходы подождут до после обеда. Куда они ведут — увижу сама.» | "The passages can wait until after lunch. Where they lead, I'll see for myself." | → `UI-END10-01` |

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g42 | `G-42` | Погреб | The cellar |
| goal.g42.where | Л, Н | Дверь погреба — на кухне, ключ у меня | The cellar door is in the kitchen; I have the key |
| goal.g42.hard | С | Куда уходит хлеб? | Where is the bread going? |
| goal.g43 | `G-43`, после П24 | Тяжёлая дверь | The heavy door |
| goal.g43.where | Л, Н | Дверь с манометрами — в погребе | The door with the gauges — in the cellar |
| goal.g43.hard | С | Что за дверью в погребе? | What's behind the door in the cellar? |
| goal.g44 | `G-44`, после П31 | Котельная | The boiler room |
| goal.g44.where | Л, Н | Котельная — за погребом | The boiler room — beyond the cellar |
| goal.g44.hard | С | Зачем здесь топили? | Why has a fire been lit here? |
| goal.g45 | `G-45`, после П24 | Куда ходят по ночам | Where someone goes at night |
| goal.g45.where | Л, Н | Стеллажи в погребе или Юлиан в бильярдной | The racks in the cellar, or Julian in the billiard room |
| goal.g45.hard | С | Откуда ночью уходили из дома? | How did someone leave the house at night? |
| goal.g46 | `G-46` | Обед | Lunch |
| goal.g46.where | Л, Н | Марта зовёт на кухню | Martha is calling me to the kitchen |
| goal.g46.hard | С | Марта звонит в колокольчик | Martha is ringing the bell |

`goal.g45.where` называет обе ветки Ф-V-1 сразу — выбор остаётся за игроком.

---

## 10. Логика, ошибки, реакции, подсказки

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

Звучат только после решения.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-CEL-02 | `CEL-02` | «Крошки, воск, тропа — от лестницы к стеллажам. Ходят одной дорогой.» | "Crumbs, wax, a path — from the stairs to the racks. Always the same way." | |
| LOGIC-CEL-04 | `CEL-04` | «Переливать до краёв или до дна — иначе не отмерить. Половина — через запасной.» | "Pour till full or till empty — there's no other way to measure. Halve it through the spare." | |
| LOGIC-BOIL-03 | `BOIL-03` | «Крестики к крестикам — и линии продолжают отводы.» | "Cross to cross — and the lines carry on from the outlets." | |
| LOGIC-BOIL-02 | `BOIL-02` | «Пар — только в два отвода. В дом — ни трубы, и ни одного открытого конца.» | "Steam to two outlets only. None to the house, and no open ends." | |
| LOGIC-BOIL-01 | `BOIL-01` | «Зубья пары — как на перемычке: колёса считаются от вала машины по одному. Лишние ни к чему не подходят.» | "A pair's teeth match the bridge: count the wheels one by one from the engine shaft. The spare ones fit nothing." | v0.2: лишние колёса |
| LOGIC-BOIL01-DIR | `BOIL-01`, Н и С, следом | «Каждое колесо поворачивает ход назад — стрелка башни выбирает цепочку.» | "Each wheel turns the motion back — the tower's arrow picks the chain." | |
| LOGIC-BOIL-04 | `BOIL-04` | «Штамп и ярлык — с пустого места на полке библиотеки.» | "The stamp and the label — from the empty space on the library shelf." | |
| LOGIC-CEL-01 | `CEL-01` | «Мука уходит туда, где тянет.» | "The flour goes where the draught pulls it." | |
| LOGIC-CEL-03 | `CEL-03` | «Домик видно с изнанки. Лесенка — с другой стороны, и крутить — в другую сторону.» | "The doll's house is seen from behind. The ladder is on the other side, and the turns go the other way." | |
| LOGIC-BIL-03 | `BIL-03` | «Звонили изнутри, ворота открывали раз. Юлиан понял: я ищу не его.» | "The call came from inside, the gate opened once. Julian understood: I'm not after him." | |
| LOGIC-STUDY-06 | `STUDY-06`, Н и С | «Свежая чёрная смазка — там, где крючок стоит каждую ночь. И с той стороны, куда трётся его зацеп.» | "Fresh black grease — where each hook rests every night. And on the side its nose rubs against." | v0.2, spec 14.1 п. 6 |
| LOGIC-STUDY-06-E | `STUDY-06`, Л | «Свежая чёрная смазка — там, где крючок стоит каждую ночь. Бурое масло — старое.» | "Fresh black grease — where each hook rests every night. The brown oil is old." | на Л стороны нет |

### 10.2. Ошибки (`FB-*`)

Л — реплики ниже. Н и С — поведение вещи и пауза 3 → 6 → 10 с; проверка целиком, текст не говорит, что именно не так (решение 76).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-CEL02-GUESS | Н, С, пять пустых касаний | «Так я ничего не найду. Смотреть, а не тыкать.» | "I won't find anything like this. Look, don't poke." | + пауза |
| FB-CEL04-RESET | Н, С, предохранитель | «Шипение — и стрелки вернулись. Предохранитель.» | "A hiss — and the needles are back. The safety valve." | + пауза |
| FB-CEL03-N | Н, С, «Потянуть» | «Рукояти отщёлкнулись назад.» | "The handles click back." | + пауза; Л — `DLG-CEL-051` |
| FB-BOIL02-N | Н, С, «Пустить пар» | «Свищ. Или не туда.» | "A leak. Or the wrong way." | + пауза |
| FB-BOIL01-E | Л, колесо не сходится | «Это колесо не сходится с перемычкой.» | "That wheel doesn't fit the bridge." | |
| FB-BOIL01-DIR | все, вторая цепочка | «Крутится — но не туда.» | "It turns — but the wrong way." | + пауза на Н, С |
| FB-BOIL01-JAM | все, обе цепочки | «Заклинило.» | "Jammed." | + пауза на Н, С |
| FB-BOIL01-N | Н, С, прочее (лишнее колесо, не сходится, рычаг на «дом») | «Вал башни стоит.» | "The tower shaft won't move." | v0.2; не называет, какое колесо + пауза |
| FB-BIL03-E | Л, неверная карточка · ЮЛИАН (smile) | «И что это доказывает?» | "And what does that prove?" | слот подсвечен |
| FB-BIL03-N | Н, С · ЮЛИАН (smile) | «Не убедили. Ваш ход.» | "Not convinced. Your move." | + пауза |
| FB-STUDY06-E | Л, крючок не в том гнезде | «Не щёлкнуло.» | "No click." | |
| FB-STUDY06-N | Н, С, «Нажать» | «Не поддаётся.» | "It won't give." | v0.2: одна на гнездо и на носик + пауза |

### 10.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-CEL04-1 | clean · smile | «Отмерила с первого раза. Отец гордился бы — и тут же нашёл бы, к чему придраться.» | "Measured it first time. Father would've been proud — and found something to pick at straight away." |
| REACT-CEL04-2 | story · thoughtful | «Тарн запер котельную задачкой. От кого — от чужих или от своих?» | "Tarn locked the boiler room with a puzzle. Against whom — strangers or his own?" |
| REACT-CEL04-3 | after_errors · calm | «Я лила наугад. А надо было до краёв.» | "I was pouring at random. It should have been to the brim." |
| REACT-BOIL03-1 | clean · calm | «Кальки легли сразу. Тарн чертил точно.» | "The tracings fit at once. Tarn drew precisely." |
| REACT-BOIL03-2 | story · thoughtful | «Пар — к ходам и к башне. Дом ходит паром?» | "Steam — to the passages and the tower. Does this house run on steam?" |
| REACT-BOIL03-3 | after_errors · calm | «Чужая калька меня сбила. Водопровод — не ходы.» | "The stray tracing threw me. Water pipes aren't passages." |
| REACT-BOIL02-1 | clean · calm | «Ни одного свища. Трубы гудят ровно.» | "Not one leak. The pipes hum evenly." |
| REACT-BOIL02-2 | story · thoughtful | «Котёл тёплый, а дом холодный. Кому здесь нужен пар по ночам?» | "The boiler's warm, but the house is cold. Who needs steam down here at night?" |
| REACT-BOIL02-3 | after_errors · calm | «Сначала — куда, потом — как. Я опять начала с конца.» | "First where, then how. I started from the wrong end again." |
| REACT-BOIL01-1 | clean · smile | «Ни одного лишнего зуба. Великий механик — на одно утро.» | "Not a tooth too many. A great mechanic — for one morning." |
| REACT-BOIL01-2 | story · thoughtful | «Вал ушёл к башне. Что Тарн там завёл?» | "The shaft turns towards the tower. What has Tarn set going there?" |
| REACT-BOIL01-3 | after_errors · calm | «Я хваталась за колёса, которые просто лежали рядом. Сначала — стрелка, потом — счёт.» | "I kept grabbing wheels that were just lying there. The arrow first, then the counting." |
| REACT-CEL03-1 | clean · calm | «Стеллаж ушёл с первого раза. Домик не соврал.» | "The rack gave way first time. The doll's house didn't lie." |
| REACT-CEL03-2 | story · thoughtful | «Тарн нарисовал дверь для ребёнка. А пользуется ею взрослый.» | "Tarn drew the door for a child. But a grown-up uses it." |
| REACT-CEL03-3 | after_errors · calm | «Изнанка, Клара. Я смотрела на домик так, будто стою перед ним.» | "From behind, Clara. I looked at the doll's house as if I stood in front of it." |
| REACT-STUDY06-1 | clean · calm | «Три крючка — три щелчка.» | "Three hooks — three clicks." |
| REACT-STUDY06-2 | story · thoughtful | «Шкаф, мимо которого я ходила с первого дня.» | "A bookcase I've walked past since the first day." |
| REACT-CEL02-1 | clean · calm | «Крошки, воск, тропа — пол рассказал всё сам.» | "Crumbs, wax, a path — the floor told me everything itself." |
| REACT-CEL02-2 | story · thoughtful | «Хлеб из кладовой, свеча, одна и та же дорога. Сколько ночей подряд?» | "Bread from the pantry, a candle, the same path. How many nights running?" |
| REACT-CEL02-3 | after_errors · calm | «Я тыкала в пол наугад. Смотреть надо было, Клара.» | "I was prodding the floor at random. I should have looked, Clara." |
| REACT-BOIL04-1 | clean · calm | «Листы сошлись, как будто их и не жгли.» | "The sheets came together as if they'd never been burnt." |
| REACT-BOIL04-2 | story · thoughtful | «Книгу из библиотеки сожгли этой ночью. Кому так нужно, чтобы её не нашли?» | "A library book burnt last night. Who needs so badly for it not to be found?" |
| REACT-BOIL04-3 | after_errors · calm | «Газета меня сбила. Штамп, Клара, — ищи штамп.» | "The newspaper threw me. The stamp, Clara — look for the stamp." |
| REACT-CEL01-1 | clean · calm | «Одна горсть — и сквозняк сам показал дорогу.» | "One handful — and the draught showed the way itself." |
| REACT-CEL01-2 | story · thoughtful | «За стеллажом тянет, как из трубы. Что там, за кирпичом?» | "There's a draught behind the rack like a chimney. What's behind the brick?" |
| REACT-CEL01-3 | after_errors · calm | «Горсть за горстью — по всем стеллажам. Огонёк фонаря подсказал бы раньше.» | "Handful after handful — at every rack. The lantern flame would have told me sooner." |
| REACT-BIL03-1 | clean · smile | «Две карточки — и Юлиан перестал играть. Партия за мной. Пока.» | "Two cards — and Julian stopped playing. My game. For now." |
| REACT-BIL03-2 | story · thoughtful | «Он молчал не о дяде, а о сейфе. А видел больше, чем сказал.» | "He wasn't keeping quiet about his uncle, but about the safe. And he saw more than he said." |
| REACT-BIL03-3 | after_errors · calm | «Юлиана не уговоришь — только докажешь. Сначала бумаги.» | "You can't talk Julian round — only prove it to him. Papers first." |
| REACT-STUDY06-3 | after_errors · calm | «Мазок говорил не только где, но и с какой стороны. Я смотрела вполглаза.» | "The smear said not just where, but which side. I was only half looking." |

`REACT-STUDY06-3` на Л (там нет стороны) не звучит — вместо неё `-3E`:

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-STUDY06-3E | after_errors, Л · calm | «Бурое — старое. Я опять поверила первому пятну.» | "Brown is old. I trusted the first stain again." |

### 10.4. Подсказки «Мысли» (только навигация)

Тексты одни для Л и Н; на С кнопки нет. Без способа и значений. Где формулировка spec 8.3 подсказывала способ, она заменена (13 п. 2).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-Z10-A1 | вход | «Марта на кухне.» | "Martha in the kitchen." | |
| HINT-NAV-G42-A1 | `G-42` | «Дверь погреба на кухне.» | "The cellar door in the kitchen." | |
| HINT-NAV-G43-A1 | `G-43` | «Тяжёлая дверь в погребе, у манометров.» | "The heavy door in the cellar, by the gauges." | |
| HINT-NAV-G44-A1 | `G-44` | «Котельная — за дверью погреба.» | "The boiler room — through the cellar door." | |
| HINT-NAV-CEL02-A1 | `CEL-02` | «Пол у лестницы в погребе.» | "The floor by the cellar stairs." | |
| HINT-NAV-CEL02-P1 | точно | «Перила и нижние ступени.» | "The banister and the bottom steps." | |
| HINT-NAV-CEL04-A1 | `CEL-04` | «Манометры у тяжёлой двери.» | "The gauges by the heavy door." | |
| HINT-NAV-CEL04-P1 | точно | «Табличка Тарна у кранов.» | "Tarn's plate by the cocks." | |
| HINT-NAV-CEL05-A1 | `CEL-05` | «Шток двери котельной.» | "The boiler-room door spindle." | |
| HINT-NAV-CEL05-M-VALVE | | «Ключ-вентиль — в сумке.» | "The valve key is in my bag." | |
| HINT-NAV-BOIL03-A1 | `BOIL-03` | «Схема на стене котельной.» | "The diagram on the boiler-room wall." | |
| HINT-NAV-BOIL03-P1 | точно | «Тубус под схемой.» | "The tube under the diagram." | |
| HINT-NAV-BOIL02-A1 | `BOIL-02` | «Паропроводы у стены.» | "The steam pipes by the wall." | |
| HINT-NAV-BOIL02-P1 | точно | «Отводы по краям решётки.» | "The outlets round the edge of the grid." | вместо «Номера отводов — со схемы» |
| HINT-NAV-BOIL02-M-ROUTE | | «Маршрут пара — в "Снимках".» | "The steam route is in 'Snapshots'." | |
| HINT-NAV-BOIL01-A1 | `BOIL-01` | «Щит передач.» | "The gear panel." | |
| HINT-NAV-BOIL01-P1 | точно | «Табличка Тарна на щите.» | "Tarn's plate on the panel." | |
| HINT-NAV-BOIL04-A1 | `BOIL-04` | «Топка котла.» | "The boiler firebox." | |
| HINT-NAV-G45-A1 | `G-45` | «Стеллажи в погребе — или Юлиан в бильярдной.» | "The racks in the cellar — or Julian in the billiard room." | обе ветки |
| HINT-NAV-CEL01-A1 | `CEL-01` | «Стеллажи в погребе.» | "The racks in the cellar." | |
| HINT-NAV-CEL01-P1 | точно | «Пол перед стеллажами.» | "The floor in front of the racks." | вместо «Огонёк фонаря» |
| HINT-NAV-CEL01-M-FLOUR | муки нет | «Мука — в кладовой на кухне.» | "Flour — in the kitchen pantry." | |
| HINT-NAV-CEL03-A1 | `CEL-03` | «Рукояти на стеллаже, откуда тянет.» | "The handles on the rack with the draught." | после `CL-DRAFT` |
| HINT-NAV-CEL03-M-DOLL | | «Снимок погреба домика — в "Снимках".» | "The doll's-house cellar sketch is in 'Snapshots'." | P «Лесенка на снимке» снята — это способ |
| HINT-NAV-BIL03-A1 | `BIL-03` | «Юлиан в бильярдной.» | "Julian in the billiard room." | |
| HINT-NAV-BIL03-P1 | точно | «Карточки о той ночи — в блокноте.» | "The cards about that night are in my notebook." | без названий карточек |
| HINT-NAV-STUDY06-A1 | `STUDY-06` | «Книжный шкаф кабинета.» | "The study bookcase." | |
| HINT-NAV-STUDY06-P1 | точно | «Крючки за книгами нижней полки.» | "The hooks behind the books on the bottom shelf." | вместо «Цвет смазки у крючков» |
| HINT-NAV-STUDY06-M-LAUNDRY | | «Список для прачки — в блокноте.» | "The laundry list is in my notebook." | |
| HINT-NAV-G46-A1 | `G-46` | «Марта на кухне.» | "Martha in the kitchen." | только после колокольчика |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.cellar_key | сумка | Ключ от погреба | Cellar key | |
| item.cellar_key.desc | осмотр | Большой железный ключ. Марта отдала: «колени уж не те». | A big iron key. Martha handed it over: 'my knees aren't up to it.' | |
| item.flour | сумка | Горсть муки | A handful of flour | |
| item.flour.desc | осмотр | Мука из мешка в кладовой. Тратится; мешок остаётся. | Flour from the sack in the pantry. It gets used up; the sack stays. | |
| item.feather6 | слот «Совиный путь» | Латунное перо: шестое | Brass feather: the sixth | |
| item.feather6.desc | осмотр | Шестое латунное перо Совиного пути. На нём луна. Было за кожухом щита передач в котельной. | The sixth brass feather of the Owl Path. A moon is cut into it. It was behind the gear-panel cover in the boiler room. | |
| item.feather6.desc2.hard | осмотр, только С (текст — slice-13-texts 8.3, решение 86) | Шестое латунное перо Совиного пути. Знак на нём затёрт чёрной смазкой. Было за кожухом щита передач в котельной. | The sixth brass feather of the Owl Path. The sign on it is smeared with black grease. It was behind the gear-panel cover in the boiler room. | на С луна не названа: иначе сторона SE выдана (OBS-05) |
| room.cellar | подпись, карта | Погреб | Cellar | |
| room.boiler | подпись, карта | Котельная | Boiler room | |
| map.sheet.basement | лист карты | Подвал | Basement | |
| vp.VP-CEL-1 | точка | Погреб | Cellar | |
| vp.VP-BOIL-1 | точка | Котельная | Boiler room | |
| exit.to_cellar | переход | В погреб | To the cellar | из кухни и из котельной |
| exit.to_kitchen_up | переход | Наверх, на кухню | Up to the kitchen | |
| exit.to_boiler | переход | В котельную | To the boiler room | |
| end.zone.LOC-CELLAR | «Не осмотрено:» | погреб | the cellar | |
| end.zone.LOC-BOILER | то же | котельная | the boiler room | |
| slice.10.title | заголовок зоны | Утро: погреб и котельная | Morning: the cellar and the boiler room | |
| pz.title.PZ-CEL-01 | экран | Мука на полу | Flour on the floor | |
| pz.title.PZ-CEL-02 | экран | Ночные визиты | Night visits | |
| pz.title.PZ-CEL-03 | экран | Рукояти стеллажа | The rack handles | |
| pz.title.PZ-CEL-04 | экран | Манометры у двери | The gauges by the door | |
| pz.title.PZ-CEL-05 | экран | Ключ-вентиль | The valve key | |
| pz.title.PZ-BOIL-01 | экран | Щит передач | The gear panel | |
| pz.title.PZ-BOIL-02 | экран | Паропроводы | The steam pipes | |
| pz.title.PZ-BOIL-03 | экран | Кальки Тарна | Tarn's tracings | |
| pz.title.PZ-BOIL-04 | экран | Обгоревшие планы | The burnt plans | |
| pz.title.PZ-BIL-03 | экран | Разговор с Юлианом | Talking to Julian | |
| pz.title.PZ-STUDY-06 | экран | Шкаф-дверь | The bookcase door | |
| cu.open.PZ-CEL-02 | кнопка | Осмотреть пол | Search the floor | |
| cu.open.PZ-CEL-04 | то же | Заняться манометрами | See to the gauges | |
| cu.open.PZ-BOIL-01 | то же | Открыть щит | Open the panel | |
| cu.open.PZ-BOIL-02 | то же | Заняться трубами | See to the pipes | |
| cu.open.PZ-BOIL-03 | то же | Достать кальки | Take out the tracings | |
| cu.open.PZ-BOIL-04 | то же | Достать листы из топки | Take the sheets from the firebox | |
| cu.open.PZ-CEL-03 | то же | Взяться за рукояти | Try the handles | |
| cu.open.PZ-STUDY-06 | то же | Заглянуть за книги | Look behind the books | |
| pz.cel04.reset | рычаг | Сбросить | Reset | |
| pz.cel04.counter | подпись счётчика, Н и С | Перепуски | Transfers | |
| pz.boil02.steam | кнопка | Пустить пар | Let the steam in | |
| pz.boil01.run | кнопка | Запустить | Start | |
| pz.boil01.wipe | касание, С | Протереть | Wipe it | |
| pz.cel01.pour | действие | Сыпнуть муки | Sprinkle flour | |
| pz.cel03.turn | действие, Л | Повернуть | Turn | |
| pz.cel03.turn_left | действие, Н и С | Влево | Left | |
| pz.cel03.turn_right | действие, Н и С | Вправо | Right | |
| pz.cel03.pull | рычаг | Потянуть | Pull | |
| pz.study06.press | рычаг | Потянуть шкаф | Pull the bookcase | |
| opened.gt-p32 | карточка решения, «Открылось:» | ход за книжным шкафом | the passage behind the bookcase | QA r1 В-3: ход откроется в зоне 11, места у гейта нет |
| opened.gt-p33 | то же | ход за стеллажом в погребе | the passage behind the cellar rack | то же |
| topic.jul10.night | тема Юлиана | О той ночи | About that night | |
| topic.ida10.sheet | тема Иды | Пропавший лист | The missing sheet | |
| topic.cord10.night | тема доктора | Об оранжерее | About the orangery | |
| topic.cord10.cellar | тема доктора, после П24 | О погребе | About the cellar | |
| topic.martha10.bread | тема Марты | Хлеб | The bread | |
| topic.martha10.cellar | тема Марты, после П24 | Погреб | The cellar | |
| UI-END10-01 | заголовок | Конец зоны 10 | End of zone 10 | |
| UI-END10-02 | подзаголовок | После обеда — следующая зона | After lunch — next zone | |
| UI-END10-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` — `stats_total` |
| UI-END10-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END10-05 | необязательное осталось | Осталось кое-что необязательное. Идти обедать? | Something optional is still left. Go to lunch? | без места: в ветке «погреб» может остаться Юлиан наверху (QA r1 М-7) |
| UI-END10-06 | кнопка | Обедать | Go to lunch | |
| UI-END10-07 | кнопка | Остаться | Stay | |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает нужное (в мире) | Замечание |
|---|---|---|
| `CEL-02` | цели видны на экране, силуэты в списке | ✓ |
| `CEL-04` | ёмкости и стрелки на шкалах; табличка «равно у двери, запасной пуст» | ✓ |
| `CEL-05` | ключ-вентиль с зоны 5, бирка «котёл» (`item.valve_key.desc`) | ✓ |
| `BOIL-03` | реперные крестики на схеме и кальках | ✓ |
| `BOIL-02` | `CL-STEAM-ROUTE` с номерами; табличка «открытый конец — свищ» | ✓ |
| `BOIL-01` | зубья и перемычки — цифры; стрелки на E и O; табличка; лишние колёса названы фактом (`DLG-BOIL-012`); `FB-BOIL01-DIR` честно показывает обратный ход | ✓ |
| `BOIL-04` | штамп библиотеки (зона 3, `DLG-LIB-009`), ярлык пустого места | ✓ |
| `CEL-01` | огонёк (`DLG-CEL-003`), «сквозит» (`DLG-CEL-040`), мука из кладовой «пригодится» | ✓ исследование без выбора |
| `CEL-03` | `SNAP-DOLL-CELLAR` (зона 9, `DLG-NURS-026`); «домик ко мне спиной» (зона 9) — то же правило; на Л — `DLG-CEL-051` | ✓ |
| `BIL-03` | улики 5 и 7 в блокноте (зоны 1, 8); слоты называют предмет своими словами | ✓ |
| `STUDY-06` | список для прачки «чёрная смазка»; на Н/С — мазок на перилах (`DLG-CEL-013`); носик-зацеп и что он переворачивается — `DLG-STUDY-Z10-003`; сторона — полумесяц мазка (картинка) | ✓ |

### 12.1. Сюжет и знание

- Марта не знает, что смазка — улика: просто не может отстирать. Инициалы Ф.Р. игрок связывает сам (книга выдачи, зона 3).
- Юлиан называет Феликса как факт (видел), без обвинения; Клара после этого Феликса не называет.
- Доктор и Ида о ходах не знают. Ида никого не обвиняет.
- «Двадцать лет не пользуются» — Клара цитирует без имени.
- Ни одна строка не обещает опасности: порог — «после обеда, с полным фонарём».

---

## 13. Предложения правок spec v0.2 (сценарист spec не менял)

1. **7.1 и 2.1 п. 2 — нотариус.** Добавить: «нотариус утром телефонировал: без хозяина не приедет», иначе спорит с телеграммой зоны 8 «приезд семнадцатого подтверждается». Итог приезда — 0.1 п. 1, для spec акта VI (ужин 17-го) и библии 6.2/7.3; ждёт решения директора.
2. **8.3 и 13.1 — подсказки, которые дают способ,** заменены навигацией:
   - `BOIL-02` P «Номера отводов — со схемы» → «Отводы по краям решётки»;
   - `CEL-01` P «Огонёк фонаря у стеллажей» → «Пол перед стеллажами»;
   - `CEL-03` P «Лесенка на снимке домика» — снята (ключ к отражению); A — «Рукояти на стеллаже, откуда тянет»;
   - `STUDY-06` P «Цвет смазки у крючков» (в 8.3 и в риске 13.1) → «Крючки за книгами нижней полки». С v0.2 цвет и сторона мазка — это и есть ответ;
   - `BIL-03` P «Ночной звонок и ворота» (называет ответы) → «Карточки о той ночи — в блокноте».
3. **Время 23:30 — подстановкой.** Последний автобус в библии помечен [ТЕСТ] (23:25), и `GATE-04` в зоне 11 сравнивает его с возвращением Феликса. Предлагаю ключ `CL-FELIX-2330.felix_back_time` (тест 23:30) и проверку data_build: последний автобус ≥ 23:20 и раньше `felix_back_time`. 00:30 (Юлиан у сейфа) — сюжет зоны 3, словами. ID `CL-FELIX-2330` с числом в имени — при желании переименовать в `CL-FELIX-BACK` (тогда и `card.cl_felix_2330`).
4. **`DLG-BILJ-031`** (зона 2, в данных не звучит) заменяется на `DLG-JUL10-023`. В `slice-02-texts.md` пометить LEGACY при следующей правке зоны 2. `fact.felix.back` остаётся.
5. **6.10, слоты `BIL-03`.** «Это видно по …» требует дательного падежа, а на С в слот кладут любую из ~40 карточек. Слоты переписаны: «…Доказательство: {gap}.» В слот 2 введено `{gate_evening}`.
6. **7.3, `DLG-Z10-OPEN-A`** — смысл spec «Тарн писал, что дом ходит паром»: такого письма нет ни в библии, ни в зонах 1–9. Заменено: «Сначала котельная. Я там ещё не всё поняла».
7. **Цели `G-43…G-45`** в spec не названы. Предлагаю: `G-43` «Тяжёлая дверь» (после П24), `G-44` «Котельная» (после П31), `G-45` «Куда ходят по ночам» (после П24, закрывается входом в ходы). Внести в 11.1.
8. **v0.2, `STUDY-06` и `BOIL-01`:** новые строки `DLG-STUDY-Z10-003` (носик виден и переворачивается — Н/С, при первом открытии), `LOGIC-STUDY-06-E` (Л, без стороны), `REACT-STUDY06-3E` (Л), `DLG-BOIL-012` (лишние колёса — факт, Н/С), `LOGIC-BOIL01-DIR`, `FB-BOIL01-N` (общая ошибка, в т. ч. лишнее колесо). Внести в 9 и 6.6/6.11.
9. **Новые строки сверх spec 9:** `DLG-Z10-001/002`, `DLG-Z10-THRESH`, `DLG-KIT-Z10-001/002/010-B`, `DLG-MARTHA-Z10-010…012`, `DLG-CEL-015/041/042`, `DLG-BOIL-011/021/022/031`, `DLG-JUL10-*`, `DLG-STUDY-Z10-001…003`, `DLG-IDA10-*`, `DLG-IDADOOR-Z10`, `DLG-CORD10-*`, `FB-BOIL01-E`, `FB-BIL03-E`, `FB-STUDY06-E`, `LOGIC-*` по 10.1, `REACT-*` по 10.3, `q.wire.closed`, `fact.martha.notary`, `fact.ida.stolen`, `nb.margin.feather6/cellar`, `nb.clue.*` по 7.2, `pz.*` и `cu.open.*` по 11, `topic.*10.*`.
10. **`DLG-MARTHA-Z10-010`** — сделано по v0.3: «Обед ровно в {lunch_time}», читается с цифрами («13:00»).
11. **Список для прачки** — сделано по v0.3: `DOC-KITCHEN-LAUNDRY`, ключи `doc.kitchen.laundry*` (префикс `doc.kit.*` остаётся за аптечкой зоны 4).
13. **Слоты `BIL-03`** (v0.3): слова «служебной линии» / "works line" и «ворота» / "gate" в `pz.bil03.s1/s2` оставлены — на них держится единственность ответа.
12. **Программисту (sync):** зона 10 в `LATER_ZONES` (`first: "## 1. Вход"`, `end: "## 11. Строки интерфейса"`).

---

## 14. Запрещённые слова — проверка сборки, зона 10

Регулярные выражения — Python `re`, `IGNORECASE | UNICODE`. Область — игровые строки зоны 10 (RU/EN).

| # | RU | EN | Что ловит | Исключения |
|---|---|---|---|---|
| 1 | `Хальд\w*` · `инспектор\w*` · `полици\w*` | `Hald\b` · `inspector` · `police` | звонок Хальд — зона 11 | нет |
| 2 | `Гримм\w*` | `Grimm\w*` | лишнее в зоне 10 | нет |
| 3 | `будьте\s+осторожн\w*` · `случит\w*` · `не\s+ходите` | `be\s+careful` · `something\s+will` · `don't\s+go` | предчувствие | нет |
| 4 | `виноват\w*` · `преступник\w*` | `guilty` · `culprit` | обвинение до акта VI | нет |
| 5 | `Элиз\w*` | `Eliza` | имя матери Вероники | нет |

Ручная проверка: «Феликс» — только `DLG-JUL10-023`, `card.cl_felix_2330`; «господин Ром» / "Mr Rom" — у Марты, в `fact.martha.notary` и на странице дела; «23:30» в текстах нет (подстановка).
