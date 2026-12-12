# Зона 4 «Вечер дня 1: доктор, оранжерея, сад» — тексты RU/EN

Статус: **v1.2 (11.12.2026), сценарист.** v1.2 — по spec v0.4 14.5: новая `LOGIC-CONS-03-E` (Л: чёт/нечет, ветка C закрыта) и заметка к `doc.cons.schedule.row`; `HINT-NAV-MAZE01-A2` — лабиринт за домом, к северу; `jul_time` переписана, чтобы абзац 1 доски читался без условной `jul_said`; строки крупных планов 13.4; тема `MARTHA.room` снята; QA zone4-blockout-r1: `DLG-DIN-110` (Н12), текст легенды `doc.maze.legend.*` (К1), заголовок `doc.cuckoo.note.title` (Н2); `pz.title.PZ-*` зоны 4 (Н11). v1.1 — по spec v0.3 14.5: подсказка `DOC01-P1` без пузырька; ключ `doc.cord.journal.ml`; луна у заголовка журнала (`DOCR-002`); `DOCR-007` — только в аптечке; строка остатка в журнале — канон; доска говорит «подпись по имени» (фамилии Вельд и Вест — не второе «В.»). v1.0 написана по `docs/levels/slice-04-spec.md` **v0.2** (решения директора: улица в сумерках, ужин — статичный кадр, «Ночь 1» по предложению ЛД, блокнот в тумбе насоса — Тарна; кукушка по готовой картинке, гири-цилиндры 500 г, стрелки стоят на 12:00). Механика, ID узлов и значения — spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID, которых в spec нет, перечислены в разделе 15.
Опоры: библия **v6.7** (4 — Корд, Вероника; 5 — расстановка зоны 4; 6.1; 6.2 — оранжерея 22–23, саквояж, ночь 15–16; 6.4 улика 3; 7.2 П08, П11, П12; 7.3; 7.4 л. 11, 12, 13, 16; 12), `docs/story/dialogue-style.md`, `slice-03-texts.md` v1.2 (формат, словарь).

## 0. Правила файла

- Формат — как в `slice-03-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`. RU в «ёлочках», EN в "прямых"; внутри RU цитата в "прямых", внутри EN — в 'одинарных'. Символа `|` в текстах нет. Строки интерфейса и документы: `Ключ | Где | RU | EN | Заметка`, без кавычек, перевод строки — `\n`.
- **Числа.** Значения загадок и документов (капли, мл, граммы, клейма гирь, номера растений, правила графика, времена саквояжа в документах) в текст не вписаны: это подстановки `{param}` из `values` (ключи — в «Заметке»). Сюжетные числа пишутся словами или временем, как в зонах 1–3: ужин «в семь», «восемь», «с десяти», «до одиннадцати», «три часа ночи», «семнадцатое».
- **Голос Клары.** Наблюдение плюс вопрос; самолюбование не чаще одной реплики из пяти на локацию и всегда с поправкой; версии — «карандашом». В зоне 4 Клара не говорит «Феликс», «ходы», «смазка», «23:30», «помолвка»: про доктора и Веронику — только «были вместе», «С.» и «В.».
- **Правило знания.** Клара не называет «С.» доктором и «В.» Вероникой до доски `CASE-02` (вывод доски); не говорит «сегодня пятнадцатое» в оранжерее (вывод `CONS-03`); не знает, что гиря доктора подойдёт, до `GAL-02`.
- **Подсказки** (раздел 12.4) — только навигация: **Л** — сразу; **Н** — по таймеру после нажатия (фразы ожидания — библия 8); **С** — подсказок нет. Тексты одни для Л и Н; на С цели блокнота без адреса (`*.hard`).
- **Программисту (sync):** в `sync_lines_from_spec.py` нет зоны 4 и нет говорящего «ДОКТОР» в `SPEAKERS` — нужно добавить `"ДОКТОР": "DOCTOR"` и раздел `TEXTS4` (тело реплик — от «## 1. Ужин» до «## 13. Строки интерфейса», как в зоне 3).
- Пометки: [ТЕСТ], {param}, [LOC-IMG] — как в зоне 2.

### 0.1. Ответы на вопросы ЛД (spec 14.1) — коротко; полностью — в spec 14.1, канон — библия v6.7

| # | Вопрос | Решение |
|---|---|---|
| 1 | Голос доктора | Неторопливый, округлый, «знаете ли», «помилуйте», изредка «голубушка» (EN "my dear"); пенсне и часы — в словах. Лжёт гладко, но поспешно и сам уводит к саквояжу |
| 2 | Ужин | 12 реплик без выбора; Ида ужинает у себя («она всегда так, когда пишет»); доктор называет себя «Сайлас Корд» |
| 3 | Записки | Тексты — 8.3. Порваны в 23:00 и спрятаны в землю: в оранжерее нет огня, утром дверь разбухла. «В.» — единственное имя на «В.»/"V." среди людей дома (подписи по имени, как «С.» = Сайлас; фамилии Вельд и Вест не в счёт); почерк карточек рассадки — Тарна, не опора |
| 4 | «Ночь 1» | Часы бьют три; свет под дверью бильярдной гаснет. Без вывода |
| 5 | Калитка в сад | Не запиралась никогда |
| 6 | Наружная дверь оранжереи | Зимний засов снаружи (ветер с озера) |
| 7 | Бонусы | У каждой ветки своя находка: флёрдоранж (`DOC-01`), письмо Вероники в аптечке (`DOC-02`), «Для В.… Папа» (`GAL-02`), блокнот Тарна (`CONS-03`) |
| 8 | Блокнот | Тарна (решение директора) |
| 9 | Где спит Клара | Бывшая комната кухарки за кухней, без панорамы |
| 10 | Журнал 15 окт. | Подходит; строка о саквояже — «В {bag_out} отнёс наверх», не «ложась» |

### 0.2. Словарь зоны 4 (дополнение к `slice-03-texts.md` 0.2)

| Вещь | RU | EN | Не писать |
|---|---|---|---|
| бутылочка с каплями | пузырёк снотворного | the vial of sleeping drops | «флакон», «склянка» |
| учёт выдачи у врача | журнал выдачи (на обложке — журнал дозировок) | dispensing journal | «книга выдачи» (это библиотека) |
| таблица на форзаце | таблица доз | dose table | — |
| замок аптечки | замок-коромысло; коромысло, чашки, плечи | the balance lock; beam, pans, arms | «весы» (весы — на столике) |
| грузики аптечки | гирьки | small weights | — |
| грузы весов доктора и кукушки | гири; гиря-цилиндр с кольцом | weights; a cylinder weight with a ring | «гирька» для них, «шишка» |
| подвес кукушки | шнур, скоба | cord, hook | «цепь» (на картинке шнуры) |
| дверь в оранжерею | разбухла; петли; притвор | swollen; hinges; the edge of the door | «заклинило» в репликах |
| бумажки в кадке | клочки, записки | scraps, notes | «письма» |
| растения | таблички с номерами | numbered labels | — |
| полив | схема труб, вентиль, насос, график полива, галочка | pipe diagram, valve, pump, watering chart, tick | «кран» |
| сад | лабиринт, калитка лабиринта, столбик-развилка, табличка с планом, легенда знаков | the maze, the maze gate, fork post, the plan plate, the key to the signs | «карта лабиринта» |
| центр лабиринта | солнечные часы, гнездо стержня, статуи, часовня | sundial, the socket for the gnomon rod, statues, chapel | «гномон» в репликах (EN "gnomon" можно только в заметках) |

### 0.3. Голос нового говорящего (дополнение к `dialogue-style.md` 3)

| Кто | Ритм | Слова | Эмоция | Чего не делает |
|---|---|---|---|---|
| **Доктор Корд** | неторопливо, округло, как у постели больного; когда лжёт — вдруг быстро и с лишними подробностями | «знаете ли», «помилуйте», «так-так», «голубушка» (один раз за разговор); о Тарне — «Аврелий» | добродушие, под ним неловкость; глаз не поднимает | не говорит о Веронике ничего личного; не обвиняет никого по имени; не повторяет «спал» иначе, чем слово в слово |

EN: доктор — старомодно-учтивый ("dear me", "I dare say", "my dear Miss West"), без латыни и врачебного жаргона.

---

## 1. Ужин и вечер (`EV-SUPPER`, `EV-AFTER-SUPPER`)

Статичный кадр `scene_supper`, диалог без выбора. За столом Вероника, Юлиан, доктор, Феликс, Клара; хозяйское место накрыто и пусто; Иды нет. Портреты сменяются по говорящему.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SUPPER-001 | кадр стола · МАРТА (upset) | «Суп, господа. А хозяйское место я оставила как есть — не обессудьте.» | "Soup, everyone. And I've left the master's place as it is — don't hold it against me." | эхо `DLG-SUP-011` |
| DLG-SUPPER-002 | МАРТА (neutral) | «Барышня Ида попросила ужин к себе. Она всегда так, когда пишет.» | "Miss Ida asked for a tray in her room. She always does when she's writing." | Иды нет до акта III |
| DLG-SUPPER-003 | ВЕРОНИКА (guarded) | «Садитесь, госпожа Вест. Отец вас пригласил — значит, и ужинать вам за него.» | "Sit down, Miss West. Father invited you — so you may as well dine in his place." | |
| DLG-SUPPER-004 | ДОКТОР (smile) | «Корд. Сайлас Корд, лечу это семейство с тех пор, как Вероника носила косички. Рад, хоть и не к случаю.» | "Cord. Silas Cord — I've doctored this family since Veronica wore plaits. Glad to meet you, though hardly the occasion." | первое появление доктора; вторая опора для «С.» |
| DLG-SUPPER-005 | ДОКТОР (thoughtful) | «Аврелий найдётся, вот увидите. В его годы память, знаете ли, шутит, а ноги ещё ходят.» | "Aurelius will turn up, you'll see. At his age the memory plays tricks, I dare say, but the legs still work." | версия «заблудился» (библия 6.2), не факт |
| DLG-SUPPER-006 | ЮЛИАН (upset), тихо | «Соль, будьте добры. И нет, госпожа Вест, сегодня я не играю. Ни во что.» | "The salt, if you would. And no, Miss West, I'm not playing tonight. Not at anything." | после признания (зона 3) |
| DLG-SUPPER-007 | ФЕЛИКС (smile) | «Позвольте, я налью. Хозяин не любит, когда за столом молчат.» | "Allow me to pour. The master dislikes a silent table." | «не любит» — настоящее время; ровно, без нажима |
| DLG-SUPPER-008 | ВЕРОНИКА (angry) | «Хозяина здесь нет, Феликс.» | "The master isn't here, Felix." | трещина на миг |
| DLG-SUPPER-009 | ДОКТОР (guarded) | «Вероника, вы ничего не едите.» | "Veronica, you've eaten nothing." | подтекст, не факт |
| DLG-SUPPER-010 | ВЕРОНИКА (guarded) | «Я не голодна, доктор.» | "I'm not hungry, Doctor." | «доктор» — подчёркнуто |
| DLG-SUPPER-011 | КЛАРА (мысли, thoughtful) | «Доктор весь ужин смотрит в тарелку Вероники. А на меня — ни разу.» | "All through supper the doctor watches Veronica's plate. And not once at me." | наблюдение без вывода |
| DLG-SUPPER-012 | КЛАРА (мысли, calm) | «Четверо за столом, два пустых места — и ни слова о вчерашнем вечере.» | "Four at the table, two empty places — and not a word about last night." | → `EV-AFTER-SUPPER` |
| DLG-EVE-010 | `EV-AFTER-SUPPER`, часы холла бьют восемь · КЛАРА (мысли, calm) | «Восемь. Ужин кончился. Доктор вернулся — а у меня для него проба осадка.» | "Eight o'clock. Supper's over. The doctor's back — and I have a sample for him." | → `G-13`; сюжетный час |

**Столовая после ужина (QA Н12).** Крупный план карточек рассадки (LL-6) после `EV-SUPPER` говорит `DLG-DIN-110` **вместо** `DLG-DIN-103` зоны 2. Условие для программиста: `requires: EV-SUPPER`. До ужина остаётся `DIN-103`. Автоснимок `SNAP-DIN-SEATING` и сами карточки не меняются: слой `din_after_supper` их не убирает (spec 9.7).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-DIN-110 | карточки рассадки после `EV-SUPPER` · КЛАРА (мысли, thoughtful) | «Карточки рассадки — всё ещё с ужина четырнадцатого. Сегодня мы ужинали при них, и никто их не тронул.» | "The place cards are still from the dinner on the fourteenth. We ate tonight with them still there, and nobody touched them." | новый ID (v1.2; был `DIN-104`, но он занят в зоне 2 — `DIN-100…107` зоны 2, `110` свободен); дата — сюжет |

---

## 2. Доктор в гостиной (`LIVCORD`)

### 2.1. Вступление и темы

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORD-001 | вступление, первое касание · ДОКТОР (smile) | «А, госпожа Вест. Присаживайтесь к огню. Позвольте, протру пенсне — совсем запотело.» | "Ah, Miss West. Do sit by the fire. Allow me to wipe my pince-nez — quite misted over." | руки — в словах |
| DLG-CORD-002 | вступление повторно · ДОКТОР (smile) | «Снова вы? Так-так. Спрашивайте.» | "You again? Well, well. Ask away." | новый ID (как `JULT-002`) |
| DLG-CORD-010 | CORD.who · КЛАРА (calm) | «Вы давно знаете семью, доктор?» | "Have you known the family long, Doctor?" | |
| DLG-CORD-011 | CORD.who · ДОКТОР (smile) | «Целую жизнь. Приехал вчера к вечеру — на юбилей Аврелия. Хорош юбилей вышел…» | "A lifetime. I arrived yesterday towards evening — for Aurelius's birthday. Some birthday it turned out." | «вчера», не «позавчера» (spec 9.2, 15 п. 2) |
| DLG-CORD-012 | CORD.who · ДОКТОР (neutral) | «А сегодня с обеда был в деревне, у больного. Вернулся к самому ужину.» | "And today, from lunch on, I was in the village with a patient. Got back just in time for supper." | копия `fact.doctor.away` |
| DLG-CORD-020 | CORD.tarn · КЛАРА (calm) | «Как здоровье господина Тарна?» | "How is Mr Tarn's health?" | |
| DLG-CORD-021 | CORD.tarn · ДОКТОР (thoughtful) | «Крепок, как дуб. Но сердце, голубушка… и память в его годы шалит. Мог выйти — и забыть, куда шёл.» | "Sound as an oak. But the heart, my dear… and the memory, at his age, plays up. He could step out and forget where he was going." | «голубушка» — один раз |
| DLG-CORD-022 | CORD.tarn · КЛАРА (мысли, thoughtful) | «Удобная версия: ушёл и забыл. Для кого удобная? Карандашом.» | "A convenient theory: he wandered off and forgot. Convenient for whom? Pencil." | вопрос, без вывода |
| DLG-CORD-030 | CORD.weight (после П23) · КЛАРА (calm) | «Можно взять гирю с ваших весов?» | "May I borrow a weight from your scales?" | |
| DLG-CORD-032 | CORD.weight · ДОКТОР (smile) | «Гирю? Берите, мне не жалко. Только по одной — у меня всё по счёту.» | "A weight? Take one, by all means. Only one at a time — I keep count of everything." | новый ID; «по одной» — правило механики; разрешение уже есть в `P23-006` |
| DLG-CORD-040 | CORD.night (после `CONS-02`) · КЛАРА (calm) | «Доктор, ещё раз: где вы были вчера, с десяти до одиннадцати?» | "Doctor, once more: where were you last night, between ten and eleven?" | не обвиняет, спрашивает |
| DLG-CORD-041 | CORD.night · ДОКТОР (guarded) | «Спал. Как убитый, с десяти. Я ведь уже говорил.» | "Asleep. Dead to the world, from ten. I did tell you." | слово в слово |
| DLG-CORD-042 | CORD.night · КЛАРА (мысли, thoughtful) | «Повторил слово в слово. Так повторяют заученное.» | "Word for word, the same. That's how people repeat something learnt by heart." | → `Q-DOC-NIGHT` |
| DLG-CORD-090 | прощание · ДОКТОР (smile) | «Газета, камин — и в постель. Доброй ночи, госпожа Вест. Который час… уже девятый.» | "The paper, the fire — and bed. Good night, Miss West. What's the time… gone eight already." | часы на цепочке — в словах |

### 2.2. П23: проба осадка (`CORD.sediment` «!», `IT-SEDIMENT-JAR` в сумке)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-P23-001 | КЛАРА (calm) | «Доктор, понюхайте. Это осадок из хозяйского чая.» | "Doctor, smell this. It's the residue from the master's tea." | годится для пробы и из чашки, и из чайника (Ф-I-1) |
| DLG-P23-002 | ДОКТОР (surprised) | «Горечь… знакомая. Помилуйте, это же мои капли, снотворные. Откуда?..» | "That bitterness… I know it. Good heavens, those are my drops, the sleeping drops. Where on earth…" | `fact.doctor.drops` |
| DLG-P23-003 | КЛАРА (calm) | «Где вы были прошлой ночью, доктор?» | "Where were you last night, Doctor?" | |
| DLG-P23-004 | ДОКТОР (guarded), быстро | «Спал. Как убитый, с десяти. Я, знаете ли, рано ложусь.» | "Asleep. Dead to the world, from ten. I keep early hours, you know." | ложь (библия 6.2); `fact.doctor.sleep`, `CL-DOC-SLEEP` |
| DLG-P23-005 | ДОКТОР (upset) | «А саквояж весь вечер стоял внизу, на вешалке в холле. Любой мог открыть, понимаете? Любой.» | "And my bag stood downstairs all evening, on the hall stand. Anyone could have opened it, you see? Anyone." | `fact.doctor.bag`; сам уводит разговор |
| DLG-P23-006 | ДОКТОР (neutral), встаёт → под экраном ведёт наверх, открывает гостевую, возвращается в кресло (`EV-P23`) | «Пойдёмте наверх, проверим. Смотрите что угодно — мне скрывать нечего.» | "Come upstairs, let's check. Look at anything you like — I've nothing to hide." | разрешение на гостевую и весы |
| DLG-P23-007 | после сцены · КЛАРА (мысли, thoughtful) | «"С десяти" — ответил раньше, чем я договорила. Карандашом.» | "'From ten' — he answered before I'd finished asking. Pencil." | только после `P23-004` (spec 11.2 п. 9) |
| DLG-DOCDOOR-003 | дверь доктора после ужина, до П23, заменяет `DOCDOOR-001*`/`002` · КЛАРА (мысли, calm) | «Доктор вернулся — он внизу, в гостиной. Без него в его комнату не войду.» | "The doctor's back — he's downstairs in the drawing room. I won't go into his room without him." | |

### 2.3. Юлиан — бильярдная (`JULIAN.doctor`, после П23, необязательна)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-JULB-010 | КЛАРА (calm) | «Доктор говорит, что ночью спал как убитый.» | "The doctor says he slept like the dead last night." | новые ID (в spec нет, 15 п. 4) |
| DLG-JULB-011 | ЮЛИАН (smile) | «Доктор? Спал? Ну-ну. В этом доме ночью все спят — особенно те, кто не спит.» | "The doctor? Slept? Well, well. Everyone in this house sleeps at night — especially the ones who don't." | намёк без факта |

---

## 3. Гостевая доктора (VP-DOC-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-DOCR-001 | первый вход; взгляд ставится на саквояж · calm | «Порядок, как в аптеке, и пахнет карболкой. Кровать застелена по линейке. На кресле — раскрытый саквояж.» | "Order as in a chemist's, and a smell of carbolic. The bed made as if with a ruler. On the armchair, an open bag." | ведёт к `DOCR-004` (spec 13.1) |
| DLG-DOCR-004 | саквояж · thoughtful | «Саквояж пустой. На ручке латунная табличка: "Д-р С. Корд".» | "The bag is empty. A brass plate on the handle: 'Dr S. Cord'." | опора «С.» (spec 6.2, 7.3); надпись — `doc.cord.bag_plate` |
| DLG-DOCR-002 | журнал на столе → `DOC-CORD-JOURNAL` · smile | «Журнал выдачи: дата, кому, сколько капель. У заголовка "Снотворные капли" — луна. Педант. Отец бы его полюбил.» | "A dispensing journal: date, patient, how many drops. A moon beside the heading 'Sleeping drops'. A stickler. Father would have liked him." | v1.1: луна — на странице журнала (опора строки «сон» в `DOC-02` на С) |
| DLG-DOCR-007 | пузырёк — только в открытой аптечке, после `DOC-02` · thoughtful | «Пузырёк снотворного. На стекле шкала, на этикетке — луна.» | "The vial of sleeping drops. A scale on the glass, a moon on the label." | новый ID; луна — значок «на ночь» (полумесяц без круга), не знак мастерской |
| DLG-DOCR-003 | весы на столике · calm | «Аптекарские весы и коробка гирь — латунные цилиндры с кольцом. На донце у каждой выбито число.» | "Apothecary's scales and a box of weights — brass cylinders with a ring. Each has a number stamped on its base." | рифма с гирями кукушки (форма) |
| DLG-DOCR-005 | аптечка на комоде · thoughtful | «Аптечка на замке: латунное коромысло с чашками. Под стеклом крышки — таблица рецептов.» | "The medicine chest is locked: a brass beam with two pans. Under the glass of the lid, a table of prescriptions." | |
| DLG-CORD-031 | записка на крышке аптечки (`doc.kit.note`) · smile | «"Открывается по рецепту". Даже замок у доктора — с рецептом.» | "'Opens by prescription.' Even the doctor's lock needs a prescription." | доктор внизу; ID из spec 9.2 |
| DLG-DOCR-006 | окно · thoughtful | «Из окна видна стеклянная крыша оранжереи. Внизу темно.» | "From the window you can see the glass roof of the orangery. Dark below." | без вывода |
| DLG-DOCR-008 | после `DOC-01` или `DOC-02`, повторный вход · calm | «Капли доктора, недостача записана. Остальное здесь — его, не моё.» | "The doctor's drops, the shortfall noted. The rest of this room is his business, not mine." | новый ID |

---

## 4. Кухня (`MARTHA.oil`, `MARTHA.garden`; обе необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-250 | MARTHA.oil · КЛАРА (calm) | «Марта, у вас не найдётся маслёнки?» | "Martha, would you have an oil can?" | |
| DLG-KIT-251 | MARTHA.oil · МАРТА (neutral) | «Маслёнка? На полке у двери кладовой, где ж ей быть. Я её весь день с собой таскала — после сырой ночи все замки заело.» | "The oil can? On the shelf by the pantry door, where else. I carried it round all day — every lock in the house stuck after that wet night." | библия 7.4 л. 6 |
| DLG-KIT-252 | MARTHA.oil · МАРТА (neutral) | «Берите. Только назад поставьте.» | "Take it. Just put it back after." | |
| DLG-KIT-260 | MARTHA.garden · КЛАРА (calm) | «Калитка в сад заперта?» | "Is the garden gate locked?" | |
| DLG-KIT-261 | MARTHA.garden · МАРТА (neutral) | «Да кто ж её запирает? Сад хозяйский. Лабиринт он сам стриг, никого не подпускал.» | "Who'd lock it? It's the master's garden. He clipped the maze himself, wouldn't let anyone near it." | открывает `S-16` (spec 13.1) |
| DLG-KIT-262 | касание кладовой дальше полки · МАРТА (neutral) | «Дальше полки не ходите, госпожа Вест. Там мой порядок.» | "Not past the shelf, Miss West. That's my order in there." | граница до акта V |

---

## 5. Гостиная и оранжерея

### 5.1. Дверь оранжереи (VP-LIV-1, `HS-LIV-ORANGERY`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-100 | Н: осмотр двери · thoughtful | «Дверь в оранжерею разбухла — и петли скрипят.» | "The orangery door has swollen — and the hinges creak." | values `PZ-CONS-01.normal.line_hint` |
| DLG-LIV-100-E | Л: осмотр двери · thoughtful | «Петли сухие, рыжие. А у притвора щель — на уровне ручки.» | "The hinges are dry and rusty. And there's a gap at the edge of the door — level with the handle." | `PZ-CONS-01.easy.line_hint`; на С реплики нет |

### 5.2. Оранжерея (VP-CONS-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CONS-001 | первый вход · surprised | «Тепло, сыро, пальмы. За одной дверью — другой климат.» | "Warm, damp, palms. One door, and a whole other climate." | |
| DLG-CONS-004 | скамья у стекла · thoughtful | «На скамье две чашки и плед. Здесь сидели двое — и не убрали за собой.» | "Two cups and a rug on the bench. Two people sat here — and didn't clear up after themselves." | без имён |
| DLG-CONS-002 | кадка пальмы → `S-15` · thoughtful | «В земле у пальмы — клочки бумаги. Их не сожгли. Их спрятали.» | "Scraps of paper in the soil under the palm. Not burnt. Hidden." | |
| DLG-CONS-003 | таблички растений · calm | «У каждого растения — табличка с номером.» | "Every plant has a numbered label." | без чисел |
| DLG-CONS-005 | схема труб и график · thoughtful | «Схема труб, вентили и график полива. Карандашные галочки — и вдруг обрываются.» | "A pipe diagram, valves and a watering chart. Pencil ticks — and then they stop." | не «по вчерашнее число»: «вчера» — вывод `CONS-03` (правило знания) |
| DLG-CONS-007 | тумба насоса, до `CONS-03` · thoughtful | «Тумба насоса заперта. Ни скважины, ни кода — только ручка насоса.» | "The pump housing is locked. No keyhole, no code — just the pump handle." | новый ID |
| DLG-CONS-006 | наружная дверь в сад · calm | «Наружная дверь заложена засовом снаружи — на зиму, от ветра. В сад отсюда не выйти, только с аллеи.» | "The outer door is barred from the outside — for winter, against the wind. No way into the garden from here; only from the drive." | библия 6.1, 7.2 П12 |

---

## 6. Кукушка и сад

### 6.1. Кукушка (VP-GAL-1, `HS-GAL-CUCKOO`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CUCKOO-022 | касание любой гири, все уровни (до `GAL-02`) · calm | «Гиря висит на скобе — её можно снять.» | "The weight hangs on a hook — it comes off." | описание мира (spec 6.5, риск С) |
| DLG-CUCKOO-020-E | Л: после крупного плана донца · thoughtful | «Две гири одинаковые. Третья должна быть такой же.» | "The two weights are the same. The third should match them." | `PZ-GAL-02.easy.stamp` |
| DLG-CUCKOO-021 | `GAL-02` верно, дверца открылась · surprised | «Часы пошли — и кукушка вынесла свёрнутую бумажку!» | "The clock's going — and the cuckoo has brought out a rolled-up slip of paper!" | → «Взять» (C.1) |
| DLG-CUCKOO-023 | после «Взять»: оборот бумажки (`doc.cuckoo.note`) · thoughtful | «"Для В." — и подпись: "Папа". Эти часы он делал не для гостей.» | "'For V.' — and signed 'Papa'. He didn't make this clock for guests." | новый ID; бонус `GAL-02`; «В.» здесь Клара не расшифровывает |

### 6.2. Калитка, вход в лабиринт, центр — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-GGATE-110 | калитка в сад после `EV-AFTER-SUPPER`, заменяет `GGATE-100` · calm | «Калитка не заперта. Мастерская — утром, как просил Тарн. А сад можно посмотреть и сейчас.» | "The gate isn't locked. The workshop can wait till morning, as Tarn asked. But the garden I can see now." | |
| DLG-GARD-001 | первый приход к лабиринту · thoughtful | «Лабиринт. Изгородь выше моего роста. На столбике у калитки — табличка с планом.» | "The maze. The hedge is taller than I am. On the post by the gate, a plate with the plan." | сумерки |
| DLG-GARD-003 | план до `CL-MAZE-LEGEND` · thoughtful | «На развилках плана — знаки, как у Тарна. Но что они велят?» | "Signs at the forks on the plan, Tarn's kind. But what do they tell me to do?" | |
| DLG-GARD-004 | план после `CL-MAZE-LEGEND`, один раз · calm | «Легенда у меня. Теперь знаки на плане читаются.» | "I have the key now. The signs on the plan can be read." | новый ID |
| DLG-GARD-002 | калитка лабиринта до `MAZE-01`, a · calm | «Наугад, в сумерках? Нет уж. Сначала пойму план.» | "At random, in the dusk? No, thank you. The plan first." | |
| DLG-GARD-002B | b · smile | «Великий сыщик, заблудившийся в кустах. Такой заголовок мне не нужен.» | "Great detective lost in the shrubbery. That's one headline I can do without." | новый ID; самолюбование сада, с поправкой |
| DLG-GARD-002C | c · calm | «План у калитки. С него и начну.» | "The plan's by the gate. I'll start with that." | новый ID |
| DLG-MAZE-001 | центр, первый вход · thoughtful | «Центр. Солнце уже село. Часы без стержня, часовня заперта — это до утра.» | "The centre. The sun's already down. A sundial with no rod, a locked chapel — that's for the morning." | → `Q-GNOMON`, `Q-CHAPEL` |
| DLG-MAZE-010 | солнечные часы · thoughtful | «Солнечные часы, а гнездо для стержня пустое. Без него тени не будет.» | "A sundial — and the socket for its rod is empty. Without it, no shadow." | |
| DLG-MAZE-011 | статуи · thoughtful | «Статуи не поворачиваются. Будто под плитами что-то сцеплено.» | "The statues won't turn. As if something under the flagstones holds them fast." | → `Q-STATUES` |
| DLG-MAZE-012 | дверь часовни · calm | «Дверь часовни на замке со знаками. Кода у меня нет.» | "The chapel door has a lock of signs. I don't have the code." | |

---

## 7. Конец зоны и «Ночь 1»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-200 | холл, касание Марты (после `CASE-02` и `MAZE-01`) · МАРТА (neutral) | «Ваша комната готова, госпожа Вест. За кухней, где кухарка жила: наверху все гостевые заняты. Поздно уже.» | "Your room's ready, Miss West. Behind the kitchen, where the cook used to sleep — the guest rooms upstairs are all taken. It's late." | библия 5 |
| DLG-HALL-201 | КЛАРА (calm) | «Иду. День вышел длиннее, чем казался утром.» | "Coming. The day turned out longer than it looked this morning." | → `EV-NIGHT1` |
| DLG-NIGHT1-001 | кадр 1: тёмный холл, часы бьют три · КЛАРА (мысли, calm) | «Не спится. Часы в холле бьют три.» | "Can't sleep. The hall clock strikes three." | сюжетный час |
| DLG-NIGHT1-002 | кадр 2: тёмная столовая, полоска света под дверью бильярдной · КЛАРА (мысли, thoughtful) | «Под дверью бильярдной — полоска света. В три часа ночи?» | "A strip of light under the billiard-room door. At three in the morning?" | |
| DLG-NIGHT1-003 | кадр 2, свет погас · КЛАРА (мысли, thoughtful) | «…Погасла. Кто-то ещё не спит в этом доме. Утром.» | "…Gone out. Someone else in this house isn't sleeping. Morning." | без вывода; → `EV-ZONE4-END` |

---

## 8. Документы и надписи (класс B — текстовым слоем; класс C — [LOC-IMG])

Каждый документ — в просмотрщике (≥ 18 sp), без таймера; «Дальше» — когда игрок готов, затем плашка `hud.added_notebook`.

### 8.1. Гостевая доктора

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.cord.bag_plate | табличка на ручке саквояжа | Д-р С. Корд | Dr S. Cord | [LOC-IMG] слой; опора «С.» |
| doc.cord.journal.title | обложка журнала | Журнал дозировок. Д-р С. Корд | Dosage journal. Dr S. Cord | |
| doc.cord.journal.drug | заголовок страницы | Снотворные капли. Получено {received_date}: {received} кап. | Sleeping drops. Received {received_date}: {received} drops. | `PZ-DOC-01.all.vial`; у заголовка — пиктограмма луны (рисунок, полумесяц без круга; v1.1) |
| doc.cord.journal.ml | шапка страницы, только С | 1 мл = {drops_per_ml} кап. | 1 ml = {drops_per_ml} drops | v1.1, spec v0.3 14.5; тот же текст, что `doc.cord.vial.ml` |
| doc.cord.journal.cols | шапка | Дата · Кому · Сколько | Date · Patient · Amount | на Л ещё столбец `doc.cord.journal.col_left` |
| doc.cord.journal.col_left | столбец, только Л | Остаток | Remaining | значения — values |
| doc.cord.journal.row | строка выдачи | {date} · {who} · {drops} кап. | {date} · {who} · {drops} drops | `PZ-DOC-01.<lvl>.entries` |
| doc.cord.journal.row_ml | строка в мл (С) | {date} · {who} · {ml} мл | {date} · {who} · {ml} ml | пересчёт — шапка страницы `doc.cord.journal.ml` |
| doc.cord.journal.row_struck | зачёркнутая строка (С) | {date} · {who} · {drops} кап. — не дал: отказался | {date} · {who} · {drops} drops — not given: refused | строка зачёркнута рисунком |
| doc.cord.journal.bag | строка о саквояже (читается без решения) | 14 окт. Приехал {bag_in}. Саквояж с лекарствами — на вешалке в холле. В {bag_out} отнёс наверх. | 14 Oct. Arrived {bag_in}. Medicine bag on the hall stand. Took it upstairs at {bag_out}. | `PZ-DOC-01.all.bag`; не «ложась» (15 п. 2); → `CL-BAG-HALL` |
| doc.cord.journal.check | строка остатка (spec v0.3) | 15 окт., вечер. Остаток по шкале — {vial_reading} кап. | 15 Oct., evening. Remaining by the scale — {vial_reading} drops. | педант перемерил после П23; на неё опирается `DOC-01` |
| journal.who.town | кому | пациентка в городе | a patient in town | |
| journal.who.postmaster | кому | почтмейстер | the postmaster | |
| journal.who.miller | кому | вдова мельника | the miller's widow | |
| journal.who.teacher | кому | учитель | the schoolmaster | |
| journal.who.village | кому, 15 окт. | больной в деревне | a patient in the village | та самая поездка (зона 3) |
| doc.cord.doses.title | форзац журнала | Сколько капель на приём | Drops per dose | |
| doc.cord.doses.row | строка таблицы доз | {dose} — {drops} кап. | {dose} — {drops} drops | `PZ-DOC-01.<lvl>.dose_table` |
| dose.child | доза | ребёнку | for a child | |
| dose.calm | доза | успокоить | to calm the nerves | |
| dose.sleep_light | доза | на лёгкий сон | for a light sleep | |
| dose.sleep_strong | доза, ответ | на крепкий сон | for a deep sleep | `.all.answer.dose` |
| dose.elderly | доза | старику, вполовину | for the elderly, half | |
| dose.pain | доза | при сильной боли | for severe pain | |
| doc.cord.vial | этикетка пузырька | Снотворные капли. Получено {received_date}: {received} кап. | Sleeping drops. Received {received_date}: {received} drops. | + луна (рисунок); шкала — слой `{vial_reading}` |
| doc.cord.vial.ml | этикетка пузырька в аптечке, С (необязательна для `DOC-01`) | 1 мл = {drops_per_ml} кап. | 1 ml = {drops_per_ml} drops | `drops_per_ml` = 20 (свойство капель, одно в test и release) |
| doc.cord.vial.tag | бирка на пузырьке в аптечке (`DOC-02`) | Остаток по выдаче: {expected} кап. | Remaining by the journal: {expected} drops | `expected` = received − выдано |
| doc.cord.blossom | бонус `DOC-01`: закладка в журнале | Засушенный цветок флёрдоранжа | A pressed orange blossom | без подписи; → `fact.doctor.blossom` |
| doc.kit.note | записка на крышке аптечки | Открывается по рецепту. С. К. | Opens by prescription. S. C. | ещё одна опора «С.» |
| doc.kit.table.title | под стеклом крышки | Рецепты | Prescriptions | |
| doc.kit.table.cols | шапка | Части · Доза | Parts · Dose | |
| doc.kit.table.row | строка | {name} — {a} : {b}, {dose_g} г | {name} — {a} : {b}, {dose_g} g | на С `{name}` пусто, только пиктограмма; на Л строка «Сон» под лентой |
| kit.name.sleep | строка, ответ | Сон | Sleep | пиктограмма — полумесяц без круга |
| kit.name.heart | строка | Сердце | Heart | |
| kit.name.cough | строка | Кашель | Cough | |
| kit.name.fever | строка | Жар | Fever | |
| kit.name.pain | строка | Боль | Pain | |
| kit.name.stomach | строка | Желудок | Stomach | |
| doc.ver.letter.title | бонус `DOC-02`, в аптечке под пузырьком | Письмо Вероники | Veronica's letter | заголовок просмотрщика — после доски `CASE-02`; до неё — `doc.ver.letter.title0` |
| doc.ver.letter.title0 | то же, до `CASE-02` | Письмо, подписанное «В.» | A letter signed 'V.' | правило знания |
| doc.ver.letter | текст, кремовая бумага | Сайлас,\nподожди ещё немного. Когда отец успокоится после семнадцатого, я сама ему скажу.\nВ. | Silas,\nwait a little longer. When Father has calmed down after the seventeenth, I'll tell him myself.\nV. | «семнадцатое» — нотариус (сюжет); строка эпилога |

### 8.2. Оранжерея

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.cons.note_a.title | собранная записка А | Записка на бланке рецепта | A note on a prescription form | |
| doc.cons.note_a | текст [LOC-IMG], наклонный почерк, синие чернила, бумага в линейку | 14 окт.\nВ десять, в оранжерее.\nНам надо поговорить, пока не поздно.\nС. | 14 Oct.\nAt ten, in the orangery.\nWe must talk before it's too late.\nS. | класс C; время словами — сюжет (`PZ-CONS-02.all.meeting`) |
| doc.cons.note_b.title | собранная записка Б | Записка на кремовой бумаге | A note on cream paper | |
| doc.cons.note_b | текст [LOC-IMG], прямой почерк, чёрные чернила, водяной знак | Приду.\nНо до одиннадцати — потом Марта гасит лампы внизу.\nВ. | I'll come.\nBut only till eleven — then Martha puts out the lamps downstairs.\nV. | класс C; водяной знак — сова над шестернёй (фабрика, рисунок) |
| doc.cons.seeds | обманки С, обрывки пакетика | Семена… | Seeds… | печатный обрывок, крафт; [LOC-IMG] |
| doc.cons.schedule.title | график полива | График полива. Галочка — полито. А. Т. | Watering chart. A tick means watered. A. T. | столбцы — числа месяца (рисунок) |
| doc.cons.schedule.row | строка правила | Растение {n}: {rule} | Plant {n}: {rule} | `PZ-CONS-03.<lvl>.rules`; v1.2: на Л тоже правила словами, только `cons.rule.even` и `cons.rule.odd`; точек в столбце нет (spec v0.4 6.6) |
| cons.rule.even | правило | по чётным числам | on even dates | |
| cons.rule.odd | правило | по нечётным числам | on odd dates | |
| cons.rule.days | правило | в дни месяца: {days} | on these dates: {days} | `{days}` — числа через запятую |
| cons.rule.multiple | правило | в дни, кратные {k} | on dates divisible by {k} | |
| cons.rule.every_other | правило (С) | через день от последней галочки | every other day from the last tick | |
| cons.rule.every_k | правило (С) | раз в {k} дня от последней галочки | once every {k} days from the last tick | RU: values `k` ∈ {2, 3, 4} (форма «дня») |
| cons.pipes.title | схема труб | Полив | Watering | |
| cons.pipes.inscription | надпись на схеме | Лишний вентиль — течь. А. Т. | One valve too many means a leak. A. T. | правило `CONS-03` |
| doc.garden.book.title | бонус `CONS-03`, в тумбе насоса | Садовый блокнот Тарна | Tarn's garden notebook | |
| doc.garden.book | текст + рисунок легенды | Сад и лабиринт.\nИзгородь подстричь до заморозков. Знаки на столбиках подкрасить.\nВ. в детстве выходила из лабиринта быстрее меня.\n14 окт. Полил. Лабиринт подстриг. Завтра — гость с утреннего поезда.\nА. Т. | The garden and the maze.\nClip the hedge before the frosts. Touch up the signs on the posts.\nAs a child, V. always got out of the maze faster than I did.\n14 Oct. Watered. Clipped the maze. Tomorrow — a guest off the morning train.\nA. T. | легенда — тот же рисунок, что у кукушки; эхо `CL-DIARY-LAST` |

### 8.3. Кукушка и сад

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.maze.legend.title | бумажка кукушки / страница блокнота | Легенда садовых знаков | The key to the garden signs | рисунок Тарна (знаки в ряд, стрелка «к центру»); под рисунком — текстовый слой ниже (v1.2, QA К1) |
| doc.maze.legend.rule | текст легенды, все уровни | К центру — по знакам, по порядку их чисел: от первого к следующему, и так до конца. | To the centre — follow the signs in the order of their numbers: from the first to the next, and so on to the end. | правило `MAZE-01` (spec 6.7) |
| doc.maze.legend.row | строка списка знаков: число и знак | {n} — {sign} | {n} — {sign} | `{sign}` — ключи `sign.*` (`sign.owl` … `sign.star`), `{n}` — число знака из таблицы «Знаки». Какие строки показывать — values `PZ-MAZE-01.<lvl>.legend_rows`: Л — знаки пути с числами (spec 6.7: «первые три подписаны»; ЛД решает, все ли 1–4); Н и С — **строк нет**, числа знаков берутся со страницы «Знаки» блокнота (иначе шаг «сверить с таблицей» исчезает). Волна (8) в саду не используется и в легенде не выводится |
| doc.maze.legend.more | строка после списка, Л | Дальше — по тому же счёту. | Then on, counting the same way. | |
| doc.maze.legend.upside | текст легенды, только С (под перечёркнутым перевёрнутым знаком) | Знак вверх ногами — тупик. | A sign upside down means a dead end. | spec 6.7 |
| doc.cuckoo.note.title | заголовок оборота бумажки (`DOC-CUCKOO-NOTE`), в просмотрщике и блокноте | Записка «Для В.» | The note 'For V.' | v1.2, QA Н2: своё имя, не «Легенда садовых знаков» |
| doc.cuckoo.note | оборот бумажки кукушки | Для В.\nИди по знакам, как по счёту.\nПапа | For V.\nFollow the signs the way you count.\nPapa | бонус `GAL-02`; «как по счёту» — не правило решения сверх рисунка (правило — сам рисунок 1 → 2 → 3) |
| doc.maze.plan.title | табличка у калитки | План лабиринта | The maze plan | на табличке слов нет; заголовок — только в просмотрщике |

---

## 9. Блокнот

Правило карточек: заголовок — факт, а не вывод; до 8 слов. Поля карточки — как `slice-02-texts.md` 6.1.

### 9.1. Карточки, вопросы, факты «Люди»

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_doc_sleep | `CL-DOC-SLEEP`, П23 | Говорит: ночью спал с десяти (доктор) | Says he slept from ten that night (the doctor) | карандаш |
| card.cl_bag_hall | `CL-BAG-HALL`, журнал | Саквояж доктора до {bag_out} — на вешалке в холле | The doctor's bag stood on the hall stand till {bag_out} | `PZ-DOC-01.all.bag.out` |
| card.cl_drops_short | `CL-DROPS-SHORT`, улика 3 | В пузырьке доктора не хватает {shortfall} капель | The doctor's vial is {shortfall} drops short | `PZ-DOC-01.all.answer.shortfall` |
| card.cl_cons_meeting | `CL-CONS-MEETING`, `CONS-02` | 14-го с десяти до одиннадцати «С.» и «В.» — в оранжерее | On the 14th, from ten till eleven, 'S.' and 'V.' were in the orangery | время словами — сюжет |
| card.cl_maze_legend | `CL-MAZE-LEGEND` | Легенда садовых знаков | The key to the garden signs | |
| card.cl_case02 | `CL-CASE02`, доска | Оба солгали, но не о том | Both lied, but not about that | |
| q.doc_night | `Q-DOC-NIGHT`, после `CONS-02`, карандашом | Почему доктор говорит, что спал? | Why does the doctor say he was asleep? | |
| q.gnomon | `Q-GNOMON` | Где стержень солнечных часов? | Where is the sundial's rod? | |
| q.chapel | `Q-CHAPEL` | Часовня заперта знаками | The chapel is locked with signs | |
| q.statues | `Q-STATUES` | Статуи в центре не поворачиваются | The statues at the centre won't turn | |
| fact.doctor.name | «Люди → доктор», `SUPPER-004` или `DOCR-004` (что раньше) | Доктор Сайлас Корд, семейный врач | Dr Silas Cord, the family doctor | после `DOCR-004` без ужина — «Д-р С. Корд» (`fact.doctor.name0`) |
| fact.doctor.name0 | то же, если имя только с таблички | Д-р С. Корд — табличка на саквояже | Dr S. Cord — the plate on his bag | |
| fact.doctor.drops | «Люди → доктор», `P23-002` | Узнал по горечи свои снотворные капли (доктор) | Recognised his own sleeping drops by the bitterness (the doctor) | |
| fact.doctor.sleep | «Люди → доктор», `P23-004` | Говорит: спал как убитый, с десяти (доктор) | Says: slept like the dead, from ten (the doctor) | карандаш |
| fact.doctor.bag | «Люди → доктор», `P23-005` | Говорит: саквояж весь вечер стоял внизу (доктор) | Says: his bag stood downstairs all evening (the doctor) | |
| fact.doctor.blossom | «Люди → доктор», бонус `DOC-01` | В журнале закладка — цветок флёрдоранжа | A pressed orange blossom marks his journal | без вывода |
| fact.doctor.letter | «Люди → доктор», бонус `DOC-02` | В аптечке хранит письмо, подписанное «В.» | Keeps a letter signed 'V.' in his medicine chest | после `CASE-02` — `fact.doctor.letter2` |
| fact.doctor.letter2 | то же, после `CASE-02` | В аптечке хранит письмо Вероники | Keeps Veronica's letter in his medicine chest | |
| fact.veronica.cons | «Люди → Вероника», после `CASE-02` | 14-го с десяти до одиннадцати — в оранжерее с доктором | On the 14th, from ten till eleven — in the orangery with the doctor | карандаш до признания (акт IV) |
| fact.veronica.cuckoo | «Люди → Вероника», бонус `GAL-02`, после `CASE-02` | Кукушку в галерее отец сделал для неё | Her father made the gallery cuckoo clock for her | до `CASE-02` — в «Заметках»: `nb.margin.cuckoo` |
| fact.tarn.garden | «Люди → Тарн», бонус `CONS-03` | 14-го поливал сад и ждал гостя с утреннего поезда | On the 14th he watered the garden and expected a guest off the morning train | |
| fact.julian.doctor | «Люди → Юлиан», `JULB-011` | О докторе: «Ночью все спят — особенно те, кто не спит» | On the doctor: 'Everyone sleeps at night — especially those who don't' | |

### 9.2. Поля карточек

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.clue.cl_doc_sleep.where | `CL-DOC-SLEEP` | Гостиная, со слов доктора | The drawing room, the doctor's account | |
| nb.clue.cl_doc_sleep.seen | | «Спал как убитый, с десяти». Ответил раньше, чем я договорила. | 'Slept like the dead, from ten.' He answered before I'd finished. | |
| nb.clue.cl_doc_sleep.thought | | Почему так быстро? | Why so quick? | карандаш |
| nb.clue.cl_doc_sleep.proves | | — | — | `CASE-02` |
| nb.clue.cl_bag_hall.where | `CL-BAG-HALL` | Гостевая доктора, журнал дозировок | The doctor's room, the dosage journal | |
| nb.clue.cl_bag_hall.seen | | «14 окт. Приехал {bag_in}. Саквояж с лекарствами — на вешалке в холле. В {bag_out} отнёс наверх». | '14 Oct. Arrived {bag_in}. Medicine bag on the hall stand. Took it upstairs at {bag_out}.' | дословно из 8.1 |
| nb.clue.cl_bag_hall.thought | | До {bag_out} к саквояжу мог подойти любой, кто шёл через холл. И кто же в {bag_out} был на ногах? | Until {bag_out} anyone passing through the hall could get at that bag. And who was up and about at {bag_out}? | вопрос, не вывод |
| nb.clue.cl_drops_short.where | `CL-DROPS-SHORT` | Гостевая доктора: журнал и пузырёк | The doctor's room: the journal and the vial | |
| nb.clue.cl_drops_short.seen | | По журналу в пузырьке должно быть больше. Не хватает ровно дозы «на крепкий сон». | By the journal the vial should hold more. It's short by exactly one dose 'for a deep sleep'. | |
| nb.clue.cl_drops_short.thought | | Капли его. А чья рука? | His drops. Whose hand? | |
| nb.clue.cl_drops_short.proves | | Улика: в чай Тарна попали капли доктора. | Evidence: the doctor's drops ended up in Tarn's tea. | после `CASE-02` |
| nb.clue.cl_cons_meeting.where | `CL-CONS-MEETING` | Оранжерея, клочки в кадке пальмы | The orangery, the scraps in the palm tub | |
| nb.clue.cl_cons_meeting.seen | | Две записки, две бумаги, два почерка. «В десять, в оранжерее. С.» — «Приду. Но до одиннадцати. В.» | Two notes, two papers, two hands. 'At ten, in the orangery. S.' — 'I'll come. But only till eleven. V.' | |
| nb.clue.cl_cons_meeting.thought | | Порвали и спрятали, а не сожгли. Кто такие «С.» и «В.»? | Torn up and hidden, not burnt. Who are 'S.' and 'V.'? | до `CASE-02` |
| nb.clue.cl_cons_meeting.thought2 | | Доктор и Вероника. Час, о котором оба молчат. | The doctor and Veronica. An hour neither of them mentions. | после `CASE-02` |
| nb.clue.cl_maze_legend.where | `CL-MAZE-LEGEND` | Кукушка в галерее — или блокнот Тарна в оранжерее | The gallery cuckoo clock — or Tarn's notebook in the orangery | что было первым |
| nb.clue.cl_maze_legend.seen | | Знаки в ряд, стрелка к центру. | Signs in a row, an arrow to the centre. | рисунок легенды ниже |
| nb.clue.cl_maze_legend.thought | | Это ключ к плану у калитки лабиринта? | Is this the key to the plan at the maze gate? | |
| nb.clue.cl_case02.where | `CL-CASE02` | Доска дела | The case board | |
| nb.clue.cl_case02.seen | | Юлиан солгал о себе, доктор — о ночи. Капли мог взять любой. | Julian lied about himself, the doctor about the night. Anyone could have taken the drops. | |
| nb.clue.cl_case02.thought | | Кто тогда «любой»? | Then who is 'anyone'? | |

### 9.3. Хроника ночи, поля, страница дела, снимки

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| chron.2200 | 22:00–23:00, после `CONS-02` | «С.» и «В.» — в оранжерее | 'S.' and 'V.' in the orangery | после `CASE-02` — `chron.2200.named` |
| chron.2200.named | то же | Доктор и Вероника — в оранжерее | The doctor and Veronica in the orangery | |
| chron.2215 | 22:15, после журнала | Доктор уносит саквояж наверх | The doctor takes his bag upstairs | время — `bag_out` |
| nb.margin.doctor | П23 | Доктор не смотрит в глаза. Смотрит в огонь, в пенсне, на часы. | The doctor won't meet my eyes. He looks at the fire, at his pince-nez, at his watch. | |
| nb.margin.notes | `CONS-02` | Записку порвали — значит, её было что бояться. | Someone tore up the note — so there was something in it to fear. | |
| nb.margin.cuckoo | бонус `GAL-02` | «Для В.… Папа». Часы, которые однажды кому-то пели. | 'For V.… Papa.' A clock that once sang for someone. | |
| nb.margin.garden | бонус `CONS-03` | Последняя запись в саду — 14-го: «завтра — гость». Он меня ждал. | His last garden entry, the 14th: 'tomorrow — a guest'. He was expecting me. | |
| nb.casepage.p23 | после П23 | 15 октября, вечер. Горечь в чае — снотворные капли доктора. Доктор говорит, что спал. | 15 October, evening. The bitterness in the tea — the doctor's sleeping drops. The doctor says he was asleep. | |
| nb.casepage.cons02 | после `CONS-02` | Той ночью в оранжерее были двое: «С.» и «В.». | That night two people were in the orangery: 'S.' and 'V.'. | |
| nb.casepage.maze | после `MAZE-01` | Центр лабиринта: часы без стержня, часовня на замке. До утра. | The maze centre: a sundial with no rod, a chapel under lock. Until morning. | |
| nb.casepage.night1 | после «Ночи 1» | Три часа ночи, свет в бильярдной. Кто-то не спит. | Three in the morning, a light in the billiard room. Someone is awake. | |
| snap.doc_vial | `SNAP-DOC-VIAL` | Шкала на пузырьке доктора | The scale on the doctor's vial | |
| snap.maze_plan | `SNAP-MAZE-PLAN` | План лабиринта у калитки | The maze plan at the gate | Н/С — по кнопке |
| snap.cons_pipes | `SNAP-CONS-PIPES` | Схема труб и график полива | The pipe diagram and the watering chart | |

---

## 10. Цели блокнота

`text` — базовый; `.where` — Л и Н; `.hard` — С.

| Ключ | Цель / когда | RU | EN | Заметка |
|---|---|---|---|---|
| goal.g13 | `G-13`, `EV-AFTER-SUPPER` | Доктор вернулся: показать ему осадок | The doctor's back: show him the residue | |
| goal.g13.where | Л, Н | Показать доктору осадок: он в гостиной, у камина | Show the doctor the residue: he's in the drawing room, by the fire | |
| goal.g13.hard | С | Что скажет доктор о горечи? | What will the doctor say about the bitterness? | |
| goal.s13 | `S-13`, `GT-P23` | Улика в гостевой доктора | Evidence in the doctor's room | |
| goal.s13.where | Л, Н | Улика в гостевой доктора: дверь из галереи | Evidence in the doctor's room: the door off the gallery | |
| goal.s13.hard | С | Чьи это капли — и сколько их пропало? | Whose drops are these — and how many are gone? | |
| goal.s14 | `S-14`, дверь осмотрена | Оранжерея: дверь разбухла | The orangery: the door has swollen | |
| goal.s14.where | Л, Н | Оранжерея: дверь в гостиной разбухла | The orangery: the drawing-room door has swollen | |
| goal.s14.hard | С | Как открыть оранжерею? | How to get into the orangery? | |
| goal.s15 | `S-15`, `GT-P11` | Что спрятано в оранжерее? | What's hidden in the orangery? | |
| goal.s15.where | Л, Н | Что спрятано в оранжерее? Кадка большой пальмы | What's hidden in the orangery? The big palm's tub | |
| goal.s15.hard | С | Что спрятали в оранжерее? | What was hidden in the orangery? | |
| goal.s16 | `S-16`, план или `KIT-261` | Лабиринт: как дойти до центра? | The maze: how to reach the centre? | |
| goal.s16.where | Л, Н | Лабиринт: как дойти до центра? Калитка в сад с аллеи | The maze: how to reach the centre? The garden gate off the drive | |
| goal.s16.hard | С | Что в центре лабиринта? | What's at the centre of the maze? | |
| goal.g14 | `G-14`, все карточки доски | Доска: Юлиан и доктор | The board: Julian and the doctor | |
| goal.g14.where | Л, Н | Доска: Юлиан и доктор — страница дела в блокноте | The board: Julian and the doctor — the case page in my notebook | |
| goal.g14.hard | С | Кто из них лгал — и о чём? | Which of them lied — and about what? | |
| goal.g15 | `G-15`, `CASE-02` + `MAZE-01` | Пора спать | Time for bed | |
| goal.g15.where | Л, Н | Пора спать: Марта в холле | Time for bed: Martha is in the hall | |
| goal.g15.hard | С | Конец долгого дня | The end of a long day | |

---

## 11. Доска `CASE-02` «Юлиан и доктор» (spec 6.8)

Этап один — «Отчёт Клары»: пропуски заполняются фишками своего типа (только найденное); проверка — по пропуску на Л, по абзацу на Н и С. «Уверенность» Н 5, С 3. Абзацы: Л — 1, 3, 4; Н — 1–5; С — 1–5 и пропуск `when_poured` в абзаце 4. Кнопки, печать, «уверенность» — ключи `pz.case01.*` и `pz.confidence` зоны 2.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.case02.title | заголовок доски | Юлиан и доктор | Julian and the doctor | |
| pz.case02.report.title | заголовок отчёта | Отчёт для «Атласа». Ночь на 15 октября: Юлиан и доктор | Report for Atlas. The night before 15 October: Julian and the doctor | |
| pz.case02.p1.title | абзац 1 | Юлиан | Julian | |
| pz.case02.p2.title | абзац 2 (Н, С) | Что это значит | What it means | spec: абзац 2 на Л нет |
| pz.case02.p3.title | абзац 3 | Доктор | The doctor | |
| pz.case02.p4.title | абзац 4 | Капли | The drops | |
| pz.case02.p5.title | абзац 5 (Н, С) | Планы дома | The house plans | |
| pz.case02.s.jul_said | абз. 1, **условное**: только если известен `fact.julian.evening` | Юлиан говорил, что в тот вечер {gap}. | Julian said that, that evening, he {gap}. | верно `chip.played_alone` (spec v0.4 6.8) |
| pz.case02.s.jul_time | абз. 1 | В {gap} Юлиан был в кабинете Тарна. | At {gap} Julian was in Tarn's study. | v1.2: без «На деле» — абзац может начинаться с этой фразы; верно — время `00:30` (values `chips.time`) |
| pz.case02.s.jul_took | абз. 1 | Он взял оттуда {gap}. | He took {gap} from there. | верно `chip.safe_money` |
| pz.case02.s.jul_study | абз. 1 | Кабинет в тот час был {gap}. | At that hour the study was {gap}. | верно `chip.empty` |
| pz.case02.s.gone | абз. 2 | Значит, в {gap} Тарна в кабинете уже не было. | So at {gap} Tarn was already gone from his study. | верно `00:30`; ложные «23:10», «21:30» — не доказаны |
| pz.case02.s.julian_saw | абз. 2 | Куда Тарн делся, Юлиан {gap}. | Where Tarn went, Julian {gap}. | верно `chip.did_not_see` |
| pz.case02.s.doc_said | абз. 3 | Доктор говорит, что ночью {gap}. | The doctor says that during the night he {gap}. | верно `chip.slept_from_ten` (`CL-DOC-SLEEP`) |
| pz.case02.s.doc_where | абз. 3 | Но с десяти до одиннадцати «С.» был {gap}. | But from ten till eleven 'S.' was {gap}. | верно `chip.in_orangery` (`CL-CONS-MEETING`) |
| pz.case02.s.s_is | абз. 3 | «С.» на бланке рецепта — первая буква имени, как на табличке «Д-р С. Корд»: это {gap}. | The 'S.' on the prescription form is the initial of a first name, as on the plate 'Dr S. Cord': it is {gap}. | v1.1; верно `chip.doctor`; правило «подпись по имени» — опора для «В.» |
| pz.case02.s.v_is | абз. 3 | А «В.» на кремовой бумаге — тоже по имени: это {gap}. | And the 'V.' on the cream paper is a first name too: it is {gap}. | v1.1; верно `chip.veronica`: единственное **имя** на «В.»/"V." среди людей дома. Фамилии на «В.» есть (Ида Вельд / Veld в обоих языках; Клара Вест — только в RU), их отсекает правило «по имени» |
| pz.case02.s.drops_whose | абз. 4 | Снотворное в чае Тарна — из пузырька {gap}. | The sleeping drops in Tarn's tea came from {gap}'s vial. | верно `chip.doctor_gen` |
| pz.case02.s.drops_short | абз. 4 | В пузырьке не хватает {gap}. | The vial is short by {gap}. | верно `chip.deep_sleep_dose` (`CL-DROPS-SHORT`) |
| pz.case02.s.bag_where | абз. 4 | Но до {bag_out} саквояж стоял {gap}. | But until {bag_out} the bag stood {gap}. | верно `chip.in_hall` (`CL-BAG-HALL`) |
| pz.case02.s.when_poured | абз. 4, только С | В чайник капли попали, пока Марту отозвали звонком: в {gap}. | The drops went into the teapot while Martha was called away by the bell: at {gap}. | верно `20:50` (`CL-BELL`); ложные `22:15`, `00:30` |
| pz.case02.s.who_could | абз. 4 | Значит, взять капли мог {gap}. | So the drops could have been taken by {gap}. | верно `chip.anyone` |
| pz.case02.s.plans_who | абз. 5 | «Строительные планы» в сентябре взял {gap} — и не вернул. | 'Building Plans' were taken in September by {gap} — and never returned. | верно `chip.fr` (`CL-PLANS-FR`) |
| pz.case02.s.plans_why | абз. 5 | Кто-то изучал {gap}. | Someone was studying {gap}. | верно `chip.how_house_built`; Феликса не называет |
| pz.case02.s.verdict | итог | Оба солгали: Юлиан — о себе, доктор — {gap}. | Both lied: Julian about himself, the doctor {gap}. | верно `chip.about_night` |
| pz.case02.s.verdict_after | итог, после верного | Капли мог взять любой в доме. Кто — пока не знаю. | Anyone in the house could have taken the drops. Who — I don't know yet. | |
| pz.case02.chip.played_alone | `fact.julian.evening`, верная | играл один и лёг рано | played alone and went to bed early | |
| pz.case02.chip.uncle_early | ложная | видел, как дядя лёг пораньше | saw his uncle turn in early | не доказано ни одной карточкой |
| pz.case02.chip.safe_money | `CL-SAFE-EMPTY`, верная | деньги из сейфа | the money from the safe | |
| pz.case02.chip.iou | ложная | свою расписку | his own IOU | расписка осталась (`CL-SAFE-EMPTY`) |
| pz.case02.chip.empty | верная | пуст | empty | опора `CL-JULIAN-0030` |
| pz.case02.chip.tarn_asleep | ложная | Тарн спал в кресле | Tarn was asleep in the chair | |
| pz.case02.chip.slam | `CL-STUDY-SLAM`, ложная здесь | захлопнут | slammed shut | верно, но позже: дверь захлопнул сам Юлиан, уходя |
| pz.case02.chip.did_not_see | верная | не видел | didn't see | |
| pz.case02.chip.led_him | ложная | увёл его сам | led him away himself | |
| pz.case02.chip.slept_from_ten | `CL-DOC-SLEEP`, верная | спал с десяти | slept from ten | |
| pz.case02.chip.in_orangery | `CL-CONS-MEETING`, верная | в оранжерее | in the orangery | |
| pz.case02.chip.in_billiard | ложная | в бильярдной | in the billiard room | |
| pz.case02.chip.in_drawing | ложная | в гостиной | in the drawing room | |
| pz.case02.chip.doctor | верная | доктор Корд | Dr Cord | |
| pz.case02.chip.veronica | верная | Вероника | Veronica | |
| pz.case02.chip.ida | ложная | Ида | Ida | обманка «Вельд»/"Veld" — фамилия, а подписи по имени (как «С.» = Сайлас); одинаково в RU и EN. Фишки «Клара» нет |
| pz.case02.chip.julian | ложная | Юлиан | Julian | |
| pz.case02.chip.doctor_gen | верная, абз. 4 | доктора | the doctor | EN в шаблоне — "{gap}'s vial" |
| pz.case02.chip.tarn_gen | ложная | самого Тарна | Tarn | |
| pz.case02.chip.martha_gen | ложная | Марты | Martha | |
| pz.case02.chip.deep_sleep_dose | `CL-DROPS-SHORT`, верная | дозы на крепкий сон | one dose for a deep sleep | |
| pz.case02.chip.nothing | ложная | ничего | nothing | |
| pz.case02.chip.in_hall | `CL-BAG-HALL`, верная | на вешалке в холле | on the hall stand | |
| pz.case02.chip.in_his_room | ложная | у него в комнате | in his room | |
| pz.case02.chip.anyone | верная | любой в доме | anyone in the house | |
| pz.case02.chip.only_doctor | ложная | только доктор | only the doctor | |
| pz.case02.chip.only_veronica | ложная | только Вероника | only Veronica | |
| pz.case02.chip.fr | `CL-PLANS-FR`, верная | «Ф.Р.» | 'F.R.' | инициалы из книги выдачи, не имя |
| pz.case02.chip.at | ложная | «А.Т.» | 'A.T.' | |
| pz.case02.chip.sc | ложная | «С.К.» | 'S.C.' | |
| pz.case02.chip.how_house_built | верная | устройство дома | how the house is built | |
| pz.case02.chip.garden | ложная | сад | the garden | |
| pz.case02.chip.factory | ложная | фабрику | the factory | |
| pz.case02.chip.about_night | верная | о ночи | about the night | |
| pz.case02.chip.about_drops | ложная | о каплях | about the drops | доктор не лгал о каплях: сам их узнал |
| pz.case02.chip.about_tarn | ложная | о Тарне | about Tarn | |
| nb.chapter2.title | страница блокнота после итога | Глава 2. Юлиан и доктор | Chapter 2. Julian and the doctor | |
| nb.chapter2.sign | подпись | К. Вест, 15 октября | C. West, 15 October | |

Фишки времени («00:30», «23:10», «21:30», «20:50», «22:15») — значения из values `chips.time`, отдельных строк не нужно. Пул по уровням — values `PZ-CASE-02.<lvl>` (Л 10, Н 18, С 24; ЛД подбирает из списка выше).

---

## 12. «Почему», реакции на ошибку, реакции после решения, подсказки

### 12.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-CONS-01 | `CONS-01` | «Сухие петли — смазать, разбухшую створку — отжать рычагом. Сначала масло, потом сила.» | "Dry hinges — oil them; a swollen door — lever it. Oil first, then force." | |
| LOGIC-CONS-02 | `CONS-02` | «Две бумаги, два почерка. Одна записка зовёт в десять, другая обещает прийти до одиннадцати.» | "Two papers, two hands. One note asks for ten o'clock, the other promises to come until eleven." | без имён |
| LOGIC-DOC-01 | `DOC-01` | «Получено, минус выдано — столько должно остаться. На шкале меньше. Разница — ровно доза на крепкий сон.» | "Received, minus given out — that's what should be left. The scale shows less. The difference is exactly one dose for a deep sleep." | все уровни; на С — с пересчётом мл и без зачёркнутой строки (`-H`) |
| LOGIC-DOC-01-H | `DOC-01`, С | «Миллилитры — в капли по этикетке, зачёркнутую выдачу — не считать. Разница с шкалой — доза на крепкий сон.» | "Millilitres into drops by the label, the struck-out entry not counted. The gap to the scale is one dose for a deep sleep." | |
| LOGIC-DOC-02 | `DOC-02` | «Длинное плечо втрое длиннее — значит, ровно встаёт при грузах один к трём. А вместе — доза из строки "сон".» | "The long arm is three times the short one — so the beam levels at one part to three. Together they make the dose from the 'sleep' line." | без чисел граммов |
| LOGIC-GAL-02 | `GAL-02`, Л и Н | «Гири у таких часов одинаковые. Не хватало третьей — точно такой же, с тем же клеймом.» | "The weights on such a clock are all the same. The third was missing — the very same, with the same stamp." | |
| LOGIC-GAL-02-H | `GAL-02`, С | «Клейма нет — я взвесила гирю кукушки на весах доктора. Третья должна весить столько же.» | "No stamp — so I weighed the cuckoo's weight on the doctor's scales. The third must weigh the same." | |
| LOGIC-CONS-03 | `CONS-03`, Н и С | «Галочки кончаются вчерашним числом — значит, сегодня следующее. Вода только к тем, кому сегодня полив, и ни одного лишнего вентиля.» | "The ticks end at yesterday's date — so today is the next one. Water only to the plants due today, and not one valve too many." | |
| LOGIC-CONS-03-E | `CONS-03`, Л | «Галочки кончаются четырнадцатым — значит, сегодня пятнадцатое, нечётное. Вода только тем, кого поливают по нечётным. А третью ветку не трогать: там сегодня поливать некого.» | "The ticks end on the fourteenth — so today is the fifteenth, an odd date. Water only for the plants watered on odd dates. And leave the third branch alone: nothing on it needs water today." | v1.2 (spec v0.4 14.5 п. 4); «четырнадцатое/пятнадцатое» — сюжетная дата дела, одна в test и release |
| LOGIC-MAZE-01 | `MAZE-01`, Л и Н | «Легенда: знаки по порядку их чисел, от Совы и дальше. На каждой развилке — ветка со следующим знаком.» | "The key: the signs in the order of their numbers, starting from the Owl. At every fork, the branch with the next sign." | |
| LOGIC-MAZE-01-H | `MAZE-01`, С | «По порядку чисел — и мимо перевёрнутых знаков: в легенде перевёрнутый перечёркнут.» | "In number order — and past the upside-down signs: the key crosses an upside-down sign out." | |
| LOGIC-CASE-02 | `CASE-02` | «Оба солгали, но не о том. Юлиан — о себе, доктор — о ночи. А капли до четверти одиннадцатого стояли в холле — бери кто хочет.» | "Both lied, but not about that. Julian about himself, the doctor about the night. And until a quarter past ten the drops stood in the hall — for anyone to take." | «четверть одиннадцатого» = 22:15 сюжетно (одно в test и release) |

### 12.2. Реакции на ошибку (`FB-*`)

Л — реплики ниже; Н и С — поведение вещи, «уверенность» (`FB-CONF-RESET`, зона 2) и общие `FB-GEN-01/02`. Счётчика «N из M» нет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-CONS01-1 | `CONS-01`, все уровни: рычаг до смазки | «Петли визжат и держат. Створка ни с места.» | "The hinges shriek and hold. The door won't budge." | + пауза 3 с; предмет — в сумку |
| FB-CONS01-E1 | Л, после `FB-CONS01-1` | «Сухие петли держат. Сначала — они.» | "Dry hinges hold. They come first." | |
| FB-CONS02-E1 | `CONS-02`, Л: клочок не с того листа | «Этот клочок — с другого листа: бумага другая.» | "This scrap belongs to the other note: different paper." | |
| FB-CONS02-E2 | Л: край не сошёлся | «Края не сходятся. И строчки не продолжаются.» | "The edges don't meet. And the lines don't run on." | |
| FB-CONS02-N1 | Н, С | «Клочки разлетелись.» | "The scraps scatter." | − уверенность |
| FB-DOC01-E1 | `DOC-01`, Л: неверная недостача | «Не сходится. Сколько получено, сколько выдано — и сколько на шкале?» | "That doesn't add up. How much came in, how much went out — and what does the scale say?" | |
| FB-DOC01-E2 | Л: доза не та | «Такой дозы в таблице нет — или она другая.» | "There's no such dose in the table — or it's a different one." | |
| FB-DOC01-N1 | Н, С | «Не сходится. Пересчитаю журнал.» | "That doesn't hold. I'll go through the journal again." | − уверенность |
| FB-DOC02-E1 | `DOC-02`, Л: коромысло наклонено | «Коромысло не ровно.» | "The beam isn't level." | |
| FB-DOC02-E2 | Л: ровно, но не та доза | «Ровно — а на чашках не та доза.» | "Level — but the pans don't hold the right dose." | |
| FB-DOC02-N1 | Н, С | «Замок не щёлкнул.» | "The lock doesn't click." | + пауза |
| FB-GAL02-E1 | `GAL-02`, Л: не та гиря | «Эта гиря не такая, как две другие.» | "This weight isn't like the other two." | |
| FB-GAL02-N1 | все уровни: гиря сползла | «Шнур с гирей сполз до упора. Хода нет.» | "The cord runs down to the stop. No ticking." | + пауза; гиря — в сумку |
| FB-CONS03-E1 | `CONS-03`, Л: лишний вентиль | «Течь! Открыт лишний вентиль.» | "A leak! One valve too many is open." | |
| FB-CONS03-E2 | Л: вода не дошла | «Вода не дошла туда, где сегодня полив.» | "The water didn't reach a plant that's due today." | |
| FB-CONS03-N1 | Н, С | «Насос захрипел. Не так.» | "The pump wheezes. Not like that." | + пауза |
| FB-MAZE01-E1 | `MAZE-01`, Л: неверный поворот | «Тупик. Знак на этой ветке — не следующий по счёту.» | "Dead end. The sign on this branch isn't the next in line." | |
| FB-MAZE01-N1 | Н, С | «Тупик. Назад, к калитке.» | "Dead end. Back to the gate." | + пауза 3 → 6 → 10 с |
| FB-CASE02-E1 | `CASE-02`, Л: неверная фишка | «Это не сходится с записями.» | "That doesn't match my notes." | |
| FB-CASE02-N1 | Н, С: абзац | «Абзац не сходится. Перечитаю карточки.» | "The paragraph doesn't hold. I'll reread the cards." | − уверенность |

### 12.3. Реакции после решения (`REACT-*`, 24)

Номер — тег: 1 `clean`, 2 `story`, 3 `after_errors`. Самолюбование — `REACT-CONS02-1` (оранжерея) и `DLG-GARD-002B` (сад), каждое с поправкой. `story` — вопросом; ни одна не называет «С.» и «В.» до доски.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| REACT-CONS01-1 | clean · surprised | «Треск — и дверь поддалась. Пахнуло теплом и землёй.» | "A crack — and the door gives. A breath of warmth and earth." | |
| REACT-CONS01-2 | story · thoughtful | «Разбухла к утру, после дождя. А вчера вечером, выходит, открывалась легко?» | "Swollen by morning, after the rain. So last night it opened easily?" | опора — ночной дождь (зона 1) |
| REACT-CONS01-3 | after_errors · calm | «Сначала сила, потом ум. Обычно я делаю наоборот.» | "Force first, brains second. I usually do it the other way round." | |
| REACT-CONS02-1 | clean · smile | «Две записки из кучи клочков. Великий сыщик за пазлом — мама бы гордилась, она их любила.» | "Two notes from a heap of scraps. The great detective at a jigsaw — Mother would be proud; she loved them." | самолюбование оранжереи, с поправкой (ирония «великий сыщик за пазлом»); число клочков не называется — оно зависит от уровня |
| REACT-CONS02-2 | story · thoughtful | «"В десять" — "до одиннадцати". Кто были эти двое — и почему молчат?» | "'At ten' — 'till eleven'. Who were these two — and why do they keep quiet?" | |
| REACT-CONS02-3 | after_errors · calm | «Клочки упрямее свидетелей. Но и они сдались.» | "Scraps are more stubborn than witnesses. But they gave in too." | |
| REACT-DOC01-1 | clean · calm | «Журнал не врёт. Врёт шкала — вернее, тот, кто к ней прикасался.» | "The journal doesn't lie. The scale does — or rather, whoever got at it." | |
| REACT-DOC01-2 | story · thoughtful | «Ровно доза на крепкий сон. Кто знал, сколько капель нужно?» | "Exactly one dose for a deep sleep. Who knew how many drops it takes?" | |
| REACT-DOC01-3 | after_errors · calm | «Счёт капель — не счёт крон. Отец бы покачал головой.» | "Counting drops isn't counting crowns. Father would have shaken his head." | |
| REACT-DOC02-1 | clean · surprised | «Коромысло встало ровно — и замок щёлкнул.» | "The beam settles level — and the lock clicks." | |
| REACT-DOC02-2 | story · thoughtful | «Пузырёк — с биркой, а под ним письмо. Что ещё доктор хранит под замком?» | "The vial, with a tag — and under it, a letter. What else does the doctor keep under lock?" | |
| REACT-DOC02-3 | after_errors · calm | «Аптекарь из меня так себе. Зато весы я теперь понимаю.» | "I'd make a poor apothecary. But I understand scales now." | |
| REACT-GAL02-1 | clean · surprised | «Ход, щелчок — кукушка! И не с пустыми руками.» | "Ticking, a click — the cuckoo! And not empty-handed." | |
| REACT-GAL02-2 | story · thoughtful | «Часы стояли годами, а бумажка ждала внутри. Кому она предназначалась?» | "The clock stood still for years, and the paper waited inside. Who was it meant for?" | |
| REACT-GAL02-3 | after_errors · calm | «Туда-сюда по галерее с гирями. Кукушка, надеюсь, оценила.» | "Back and forth along the gallery with weights. I hope the cuckoo appreciated it." | |
| REACT-CONS03-1 | clean · calm | «Вода пошла ровно туда, куда надо. Тумба открылась.» | "The water runs exactly where it should. The housing opens." | |
| REACT-CONS03-2 | story · thoughtful | «Он поливал сад четырнадцатого — и ждал гостя. А утром его уже не было.» | "He watered the garden on the fourteenth — and expected a guest. By morning he was gone." | только если блокнот прочитан; иначе `REACT-CONS03-2B` |
| REACT-CONS03-2B | story, блокнот не открыт · thoughtful | «Полив пущен по графику Тарна. Кто будет поливать завтра?» | "The watering's running to Tarn's chart. Who'll water tomorrow?" | новый ID |
| REACT-CONS03-3 | after_errors · calm | «Залила полоранжереи. Пальмы, надеюсь, не в обиде.» | "Flooded half the orangery. I hope the palms don't mind." | |
| REACT-MAZE01-1 | clean · calm | «Знак за знаком — и изгородь расступилась. Центр.» | "Sign after sign — and the hedge opens up. The centre." | |
| REACT-MAZE01-2 | story · thoughtful | «Он выстриг целый лабиринт под свой язык знаков. Что он прячет в центре?» | "He clipped an entire maze to fit his language of signs. What is he hiding at the centre?" | |
| REACT-MAZE01-3 | after_errors · smile | «Пару раз я поздоровалась с одними и теми же кустами. Но дошла.» | "Once or twice I said good evening to the same bushes. But I got there." | |
| REACT-CASE02-1 | clean · calm | «Две лжи — и обе не о Тарне. Глава закрыта, дело — нет.» | "Two lies — and neither of them about Tarn. A chapter closed, but not the case." | |
| REACT-CASE02-2 | story · thoughtful | «Капли стояли в холле — бери кто хочет. Кто же взял?» | "The drops stood in the hall for anyone to take. So who took them?" | |
| REACT-CASE02-3 | after_errors · calm | «Перебирала карточки, как пасьянс. Юлиан бы оценил.» | "Shuffled the cards like a game of patience. Julian would have approved." | |

### 12.4. Подсказки «Мысли» (только навигация)

**По уровням:** Л — подсказка сразу по кнопке; Н — по кнопке запускается таймер (фразы ожидания `HINT-WAIT-*`, библия 8), подсказка — по его окончании, текст выбирается в момент выдачи; С — кнопки нет. Тексты ниже одинаковы для Л и Н. Ни одна не называет число, порядок, массу или способ; не говорит «здесь» и «рядом». Ступени: `A` — область, `P` — точно, `R` — всё есть, `M` — чего не хватает.

| ID | Контекст (узел, ступень) | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-P23-A1 | `G-13`, область | «Доктор вернулся к ужину. А у меня для него проба осадка.» | "The doctor came back for supper. And I have a sample for him." | |
| HINT-NAV-P23-P1 | `G-13`, точно | «Доктор внизу, в гостиной, у камина. Покажу ему баночку.» | "The doctor's downstairs in the drawing room, by the fire. I'll show him the jar." | spec 8.3 |
| HINT-NAV-DOC01-A1 | `DOC-01`, область 1 | «В гостевой доктора — его журнал.» | "The doctor's journal is in his room." | |
| HINT-NAV-DOC01-A2 | область 2 | «Доктор педант. Такой записывает каждую каплю.» | "The doctor's a stickler. That sort writes down every drop." | |
| HINT-NAV-DOC01-P1 | точно 1 | «В журнале есть всё: сколько получено, сколько выдано и что осталось по шкале.» | "The journal has it all: how much came in, how much went out, and what's left by the scale." | v1.1: пузырька на столе нет (spec v0.3 14.5) |
| HINT-NAV-DOC01-P2 | точно 2 | «На форзаце журнала — таблица доз.» | "There's a dose table inside the journal's cover." | |
| HINT-NAV-DOC01-R | готовность | «Всё для счёта — в комнате доктора.» | "Everything for the count is in the doctor's room." | |
| HINT-NAV-DOC01-M | нет `GT-P23` | «Без доктора в его комнату не войти. Он внизу.» | "I can't go into the doctor's room without him. He's downstairs." | |
| HINT-NAV-DOC02-A1 | `DOC-02`, область 1 | «Аптечка доктора заперта странным замком.» | "The doctor's medicine chest has an odd sort of lock." | |
| HINT-NAV-DOC02-P1 | точно 1 | «На крышке аптечки — таблица рецептов. А замок — те же весы.» | "There's a table of prescriptions on the lid. And the lock is a pair of scales." | |
| HINT-NAV-DOC02-P2 | точно 2 | «Какое лекарство пропало? Его строка в таблице.» | "Which medicine went missing? Its line in the table." | |
| HINT-NAV-DOC02-R | готовность | «Гирьки и таблица — в аптечке. Всё у меня перед глазами.» | "The weights and the table are both at the chest. It's all in front of me." | |
| HINT-NAV-GAL02-A1 | `GAL-02`, область 1 | «Кукушка в галерее стоит: одной гири нет.» | "The cuckoo clock in the gallery has stopped: a weight is missing." | |
| HINT-NAV-GAL02-A2 | область 2 | «Где в доме есть гири похожей формы?» | "Where in this house are there weights of that shape?" | |
| HINT-NAV-GAL02-P1 | точно 1 | «У доктора на столике — весы с гирями.» | "The doctor has scales with weights on his side table." | |
| HINT-NAV-GAL02-P2 | точно 2 (на С подсказок нет) | «Две гири на часах одинаковые. Сколько весит каждая?» | "The two weights on the clock are the same. How much does each weigh?" | spec 6.5 |
| HINT-NAV-GAL02-R | готовность | «Гиря у меня. Часы ждут.» | "I have the weight. The clock is waiting." | |
| HINT-NAV-GAL02-M | нет `GT-P23` | «Без доктора к его весам не попасть.» | "I can't get to the doctor's scales without him." | |
| HINT-NAV-OIL-A1 | `CONS-01`, нет `IT-OIL-CAN` | «Кладовую Марта обещала открыть к ужину.» | "Martha promised to open the pantry for supper." | spec 8.3 |
| HINT-NAV-CONS01-A1 | `CONS-01`, область | «Дверь из гостиной в оранжерею заело.» | "The door from the drawing room to the orangery is stuck." | |
| HINT-NAV-CONS01-P1 | точно 1 | «Петли сухие. Чем в этом доме смазывают петли — знает Марта.» | "The hinges are dry. Martha knows what oils the hinges in this house." | |
| HINT-NAV-CONS01-P2 | точно 2 | «У притвора щель. Нужно что-то длинное и крепкое — в гостиной такое было.» | "There's a gap at the edge of the door. I need something long and strong — there was such a thing in the drawing room." | |
| HINT-NAV-CONS01-R | готовность | «Всё для двери у меня в сумке.» | "I've got everything for the door in my bag." | |
| HINT-NAV-CONS02-A1 | `CONS-02`, область | «В оранжерее что-то спрятано.» | "Something is hidden in the orangery." | |
| HINT-NAV-CONS02-P1 | точно 1 | «В кадке большой пальмы — клочки бумаги.» | "Scraps of paper in the big palm's tub." | |
| HINT-NAV-CONS02-P2 | точно 2 | «Бумага двух сортов. Разложу по сортам.» | "Two kinds of paper. I'll sort them." | spec 6.2 |
| HINT-NAV-CONS02-R | готовность | «Все клочки — в одной кадке. Больше их нигде нет.» | "All the scraps are in one tub. There are none anywhere else." | |
| HINT-NAV-CONS02-M | нет `GT-P11` | «Оранжерея заперта — дверь разбухла.» | "The orangery's shut — the door has swollen." | |
| HINT-NAV-CONS03-A1 | `CONS-03`, область | «Тумба насоса в оранжерее заперта.» | "The pump housing in the orangery is locked." | |
| HINT-NAV-CONS03-P1 | точно 1 | «Схема труб, вентили и график полива — у южной стены.» | "The pipe diagram, the valves and the watering chart — on the south wall." | |
| HINT-NAV-CONS03-P2 | точно 2 | «Галочки в графике обрываются. На каком числе?» | "The ticks on the chart stop. On which date?" | |
| HINT-NAV-CONS03-R | готовность | «Всё для полива — в оранжерее.» | "Everything for the watering is in the orangery." | |
| HINT-NAV-CONS03-M | нет `GT-P11` | «Оранжерея заперта — дверь разбухла.» | "The orangery's shut — the door has swollen." | |
| HINT-NAV-MAZE01-A1 | `MAZE-01`, область 1 | «В сад с аллеи можно пройти. Я там ещё не была.» | "You can get into the garden from the drive. I haven't been yet." | не «калитка больше не заперта»: она не запиралась |
| HINT-NAV-MAZE01-A2 | область 2 | «Лабиринт — за домом, с северной стороны.» | "The maze is behind the house, on the north side." | v1.2: лабиринт перенесён (spec v0.4) |
| HINT-NAV-MAZE01-P1 | точно 1 | «У входа в лабиринт — план с теми же знаками.» | "At the maze entrance there's a plan with the same signs." | |
| HINT-NAV-MAZE01-P2 | точно 2 | «Легенда показала, как читать знаки. Сверю с планом.» | "The key showed how to read the signs. I'll check it against the plan." | |
| HINT-NAV-MAZE01-R | готовность | «Легенда и план у меня. Пора в лабиринт.» | "I have the key and the plan. Time for the maze." | |
| HINT-NAV-MAZE01-M-CUCKOO | нет `CL-MAZE-LEGEND`; ближе галерея | «Кукушка в галерее стоит. Может, Тарн доверил ей не только время.» | "The cuckoo clock in the gallery has stopped. Perhaps Tarn trusted it with more than the time." | выбор `-M-*` — в момент выдачи (spec 6.7) |
| HINT-NAV-MAZE01-M-CONS | нет легенды; ближе оранжерея | «Сад Тарн вёл сам. А тумба насоса в оранжерее заперта.» | "Tarn kept the garden himself. And the pump housing in the orangery is locked." | |
| HINT-NAV-CASE02-A1 | `G-14`, область | «Пора сложить, что я знаю про Юлиана и доктора.» | "Time to put together what I know about Julian and the doctor." | |
| HINT-NAV-CASE02-P1 | точно | «Доска дела — в блокноте, на странице дела.» | "The case board is in my notebook, on the case page." | |
| HINT-NAV-CASE02-M-P23 | нет `EV-P23` | «Доктор ещё не видел осадка.» | "The doctor hasn't seen the residue yet." | spec 8.3: «какой карточки не хватает» |
| HINT-NAV-CASE02-M-DOC | нет `CL-DROPS-SHORT` | «О каплях доктора я знаю не всё. Его комната наверху.» | "I don't know everything about the doctor's drops. His room is upstairs." | |
| HINT-NAV-CASE02-M-CONS | нет `CL-CONS-MEETING` | «Что было в оранжерее той ночью, я ещё не знаю.» | "I don't yet know what happened in the orangery that night." | |
| HINT-NAV-END4-M-MAZE | нет `MAZE-01` | «До центра лабиринта я так и не дошла.» | "I never did reach the centre of the maze." | |
| HINT-NAV-END4-M-CASE | нет `CASE-02` | «Про Юлиана и доктора я ещё не сложила всё вместе.» | "I still haven't put it all together about Julian and the doctor." | |
| HINT-NAV-END4-P1 | `G-15` | «Поздно. Марта ждёт в холле.» | "It's late. Martha's waiting in the hall." | |

---

## 13. Строки интерфейса (`ui/strings.yaml`, без аудио)

### 13.1. Сумка, места, переходы, экраны

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.oil_can | сумка | Маслёнка | Oil can | |
| item.oil_can.desc | осмотр | Маслёнка Марты, носик в масле. С полки у кладовой. | Martha's oil can, the spout still oily. From the shelf by the pantry. | |
| item.doc_weight | сумка | Гиря доктора | The doctor's weight | |
| item.doc_weight.desc | осмотр | Латунная гиря-цилиндр с кольцом, с весов доктора. На донце клеймо: {stamp}. | A brass cylinder weight with a ring, from the doctor's scales. Stamped on the base: {stamp}. | `{stamp}` — масса выбранной гири (values `doctor_set`) |
| item.cuckoo_weight | сумка, С | Гиря кукушки | The cuckoo's weight | |
| item.cuckoo_weight.desc | осмотр, С | Гиря-цилиндр с часов в галерее. Клейма нет. | A cylinder weight from the gallery clock. No stamp. | |
| loc.doc | карта: место | Гостевая доктора | The doctor's room | |
| loc.cons | карта: место | Оранжерея | Orangery | |
| loc.gard | карта: место | Вход в лабиринт | Maze entrance | |
| loc.maze | карта: место | Центр лабиринта | Maze centre | |
| vp.VP-DOC-1 | имя точки | Гостевая доктора | The doctor's room | |
| vp.VP-CONS-1 | имя точки | Оранжерея | Orangery | |
| vp.VP-GARD-1 | имя точки | Вход в лабиринт | Maze entrance | |
| vp.VP-MAZE-C | имя точки | Центр лабиринта | Maze centre | |
| map.garden | лист карты | Сад | Garden | |
| exit.to_doctor | метка перехода | В комнату доктора | To the doctor's room | после П23 |
| exit.to_orangery | метка перехода | В оранжерею | To the orangery | |
| exit.to_garden | метка перехода | В сад | Into the garden | калитка с аллеи |
| exit.to_maze | метка перехода | В лабиринт | Into the maze | после `MAZE-01` |
| exit.back_to_gate | метка перехода | Назад, к калитке | Back to the gate | из центра |
| exit.to_alley | метка перехода | На аллею | To the drive | |
| end.zone.LOC-DOC | конец зоны, «Не осмотрено:» | гостевая доктора | the doctor's room | |
| end.zone.LOC-CONS | то же | оранжерея | the orangery | |
| end.zone.LOC-GARD | то же | вход в лабиринт | the maze entrance | |
| end.zone.LOC-MAZE | то же | центр лабиринта | the maze centre | |
| slice.04.title | заголовок зоны | Первый вечер: доктор и сад | The first evening: the doctor and the garden | |
| pz.cons02.assemble | кнопка | Сложить | Put together | |
| pz.cons02.rotate | кнопка (Н, С) | Повернуть | Rotate | |
| pz.cons02.flip | кнопка (С) | Перевернуть | Turn over | |
| pz.doc01.step1 | `DOC-01`, шаг 1 | Не хватает, капель: | Short by, drops: | колёсики 00–99 |
| pz.doc01.step2 | шаг 2 | Это доза: | That's the dose: | выбор строки таблицы |
| pz.doc01.write | кнопка | Записать | Note it down | |
| pz.doc02.left | чашка | Левая чашка | Left pan | |
| pz.doc02.right | чашка | Правая чашка | Right pan | |
| pz.doc02.box | лоток гирек | Коробка | Box | |
| pz.doc02.close | кнопка | Закрыть крышку | Close the lid | |
| pz.gal02.take | весы доктора | Взять гирю | Take a weight | одна в руках |
| pz.gal02.put_back | весы доктора, гиря в сумке | Положить на место | Put it back | |
| pz.gal02.hang | кукушка | Повесить | Hang it | |
| pz.gal02.take_off | кукушка, С | Снять гирю | Take the weight off | |
| pz.gal02.weigh | весы доктора, С | Уравновесить | Balance | |
| pz.cons03.pump | ручка насоса | Качнуть насос | Work the pump | |
| pz.maze01.go | план лабиринта | Пройти | Walk it | |
| pz.maze01.clear | план лабиринта | Стереть маршрут | Clear the route | |
| pz.maze01.snap | план лабиринта (Н, С) | Снять план | Photograph the plan | → `SNAP-MAZE-PLAN` |
| pz.maze01.walking | затемнение перехода | Клара проходит лабиринт… | Clara walks the maze… | |
| pz.title.PZ-CONS-01 | заголовок экрана загадки | Разбухшая дверь | The swollen door | v1.2, QA Н11: заголовок экрана — `pz.title.*`, как в зонах 1–2, не цель `goal.s14` и не предмет |
| pz.title.PZ-CONS-02 | заголовок экрана | Клочки в кадке | Scraps in the tub | |
| pz.title.PZ-DOC-01 | заголовок экрана | Журнал доктора | The doctor's journal | |
| pz.title.PZ-DOC-02 | заголовок экрана | Аптечка с замком-коромыслом | The chest with the balance lock | |
| pz.title.PZ-GAL-02 | заголовок экрана | Кукушка без гири | The cuckoo short of a weight | |
| pz.title.PZ-CONS-03 | заголовок экрана | График полива | The watering chart | |
| pz.title.PZ-MAZE-01 | заголовок экрана | План лабиринта | The maze plan | |

### 13.2. Подписи тем

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| topic.cord.who | CORD.who | Кто вы? | Who are you? | |
| topic.cord.tarn | CORD.tarn | Господин Тарн | Mr Tarn | |
| topic.cord.sediment | CORD.sediment «!» | Осадок | The residue | |
| topic.cord.weight | CORD.weight | Гиря | A weight | |
| topic.cord.night | CORD.night | Где вы были ночью? | Where were you that night? | |
| topic.cord.bye | прощание | Доброй ночи | Good night | |
| topic.martha.oil | MARTHA.oil | Маслёнка | The oil can | |
| topic.martha.garden | MARTHA.garden | Сад | The garden | |
| topic.julian.doctor | JULIAN.doctor | Доктор | The doctor | |

### 13.3. Конец зоны

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| UI-END4-01 | заголовок | Конец зоны 4 | End of zone 4 | |
| UI-END4-02 | подзаголовок | Утро второго дня — следующая зона | The morning of day two — next zone | |
| UI-END4-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` = 8 (values `stats_total`) |
| UI-END4-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END4-05 | карточка, если остались бонусы | Остались необязательные загадки. Идти спать? | Some optional puzzles are left. Go to bed? | |
| UI-END4-06 | список (Л, Н) | Не осмотрено: | Not yet examined: | |
| UI-END4-07 | кнопка | Спать | Go to bed | |
| UI-END4-08 | кнопка | Остаться | Stay | |

### 13.4. Крупные планы (v1.2, по запросу программиста)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| cu.open.PZ-CONS-01 | кнопка крупного плана двери оранжереи | Заняться дверью | Work on the door | как `cu.open_puzzle` зоны 1 |
| cu.open.PZ-GAL-02 | кнопка крупного плана кукушки | Заняться гирями | Work on the weights | |
| cu.open.PZ-MAZE-01 | кнопка у таблички с планом | Проложить путь | Plot the route | |
| cu.cons_door.hinges | часть разбухшей двери (цель для маслёнки) | Петли | Hinges | |
| cu.cons_door.gap | часть разбухшей двери (цель для кочерги) | Щель у притвора | Gap at the door's edge | |

Тема `MARTHA.room` из spec 9 не нужна (решение директора): «Ваша комната готова» говорит Марта в холле (`DLG-HALL-200`), отдельных текстов у темы нет.

---

## 14. Проверка честности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Единственность | Замечание |
|---|---|---|---|
| `CONS-01` | сухие петли и щель на крупном плане двери; маслёнка — полка у кладовой (Марта `KIT-251` или сама полка); кочерга — каминная полка гостиной (зона 2) | порядок проверяется миром (`FB-CONS01-1`); предметная, исключение из «≥ 300» (решение директора) | на С без реплики — только вид двери; достаточно |
| `CONS-02` | бумага, чернила, почерк, края и строки на клочках; обманки С — крафт с печатью, без чернил | раскладка единственна (генерация краёв, spec 11.2 п. 2) | время в записках словами — одинаково в RU и EN; «С.» и «В.» не расшифровываются здесь |
| `DOC-01` | всё на странице журнала: заголовок (получено), строки (выдано), строка «Остаток по шкале», таблица доз; С — «1 мл = …» в шапке страницы, зачёркнутая строка | Н [ТЕСТ]: 100 − (15+10+15+10) = 50; остаток 30 → 20 = «на крепкий сон», единственная строка (5 строк, все числа разные) | пузырёк один, в аптечке (spec v0.3); `LOGIC-DOC-01` «на шкале меньше» сходится со строкой остатка |
| `DOC-02` | насечки плеч 3 и 1 на коромысле; коромысло двигается по физике; строка «сон» (Л — лента, Н — слово и луна, С — луна; луна же на этикетке пузырька); клейма гирек | Н: левая 2 только {2}; правая 6 из {1,4,5,7,9} только {1,5}; С: то же, 3+3 нет (одна «3») — сверено со spec 6.4 | луна-полумесяц ≠ знак Луна в круге (spec) |
| `GAL-02` | клеймо на донце гирь кукушки (Л, Н); С — снять гирю и взвесить на весах доктора; форма и размер гири; правило «гири у часов одинаковые» — в мире: две висящие одинаковы (`CUCKOO-020-E` на Л) | 500 входит в набор доктора один раз (spec 10.2) | на С правило «одинаковые» опирается на две равные гири — игрок видит, что они одного размера; взвесить одну достаточно |
| `CONS-03` | график (правила словами + галочки по 14-е), таблички растений, схема труб, надпись «Лишний вентиль — течь»; дата дела 15 октября — на странице дела блокнота с зоны 1 | Л (v0.4): правила «по чётным» / «по нечётным», 15 нечётное → {2, 5}, ветка C закрыта; Н: {2,3,5,7,9} — проверено по правилам 6.6 (15 нечётное, кратно 3 и 5, «1-го и 15-го»); С: 4 — через день от 13-го → 15 да; 9 — каждые 3 дня от 14-го → 17, нет → {2,3,4,5,7} | `DLG-CONS-005` не говорит «вчера» — это вывод |
| `MAZE-01` | план на табличке (развилки со знаками), легенда (рисунок 1 → 2 → 3, стрелка к центру; С — перевёрнутый перечёркнут), числа знаков 1–7 — страница «Знаки» (зоны 2–3) | генерация + решатель (spec 11.2 п. 7); Волна не используется | легенда без слов — одинаково в RU и EN |
| `CASE-02` | все карточки собраны до доски (3.2); «С.» — табличка саквояжа (`DOCR-004`, обязательный взгляд), записка на аптечке, «Сайлас Корд» за ужином; «В.» — единственное имя на «В.»/"V." в «Людях», правило «подпись по имени» показано в `s.s_is` (табличка «Д-р С. Корд»); фамилии Вельд (RU, EN) и Вест (только RU) этим правилом отсекаются, фишки «Клара» нет; 22:15 — журнал; 20:50 — `CL-BELL` | у каждого пропуска одна верная фишка: проверено по списку 11 (ложные фишки либо опровергаются карточкой, либо не доказаны) | не называет Феликса: «Ф.Р.» — инициалы из книги выдачи, «кто-то изучал устройство дома» |

Сюжет: ни одна реплика зоны не называет Феликса виновным, не упоминает ходы, шкаф, смазку, 23:30; свет в бильярдной — без вывода; помолвка не названа — только «были вместе», флёрдоранж и письмо (бонусы).

---

## 15. Вопросы левел-дизайнеру (spec v0.2 не менял; ответы на 14.1 — в самой spec)

1. **(Закрыт в spec v0.3: пузырёк только в аптечке, строка остатка в журнале.)** **Пузырёк один, а лежит в двух местах.** 6.3: на столе («доктор положил, проверяя саквояж»), 6.4: заперт в аптечке, открывается `DOC-02`. При порядке «сначала `DOC-01`, потом `DOC-02`» он окажется и там, и там. Предлагаю: пузырёк живёт в аптечке (доктор запер его назад по привычке, «по рецепту»), а для `DOC-01` педант после П23 сам перемерил остаток и вписал в журнал: «15 окт., вечер. Остаток по шкале — {vial_reading} кап.» (`doc.cord.journal.check`). Счёт `DOC-01` тот же (получено − выдано − остаток), а шкала пузырька видна после `DOC-02`. `SNAP-DOC-VIAL` тогда — после `DOC-02`. Реплика `DLG-DOCR-007` написана так, что годится для любого места.
2. **Строка журнала о саквояже** (6.3, 7.3): «забрал, ложась, в 22:15» спорит с библией 6.2 — в 22:15 доктор не ложился, он был с Вероникой в оранжерее 22–23 и выходил за саквояжем. Текст: «В {bag_out} отнёс наверх» (`doc.cord.journal.bag`). Противоречие со «спал с десяти» остаётся. И 9.2: «гостит с позавчера» → «со вчерашнего дня» (`DLG-CORD-011`).
3. **7.3, опора «В.» на С:** «почерк как на карточке рассадки» не годится — карточки пишет и ставит Тарн (библия 6.2, 7.4 л. 5). Опора на всех уровнях — единственное **имя** на «В.» / "V." среди людей дома (принято в v0.3). Уточнение v1.1: фамилии на «В.» есть — Ида Вельд (RU и EN) и Клара Вест (только RU), поэтому доска сама говорит, что подписи по имени (`pz.case02.s.s_is`, опора — табличка «Д-р С. Корд»). Прошу в 7.3 и 11.2 п. 12 писать «имя», не «буква».
4. **Новые ID** (добавить в spec 9 и в данные): `DLG-CORD-002`, `DLG-CORD-032` (ответ доктора в `CORD.weight`; в spec 9.2 `CORD-030` — «доктор», у меня `030` — вопрос Клары, `031` занят мыслью об аптечке), `DLG-DOCR-007`, `DLG-DOCR-008`, `DLG-CONS-007`, `DLG-CUCKOO-022` (гиря снимается — защита С из 6.5), `DLG-CUCKOO-023` (бонус), `DLG-GARD-002B/C`, `DLG-GARD-004`, `DLG-JULB-010/011` (`JULIAN.doctor`), `DLG-NIGHT1-001…003`, `LOGIC-DOC-01-H`, `LOGIC-GAL-02-H`, `LOGIC-CONS-03-E`, `LOGIC-MAZE-01-H`, `REACT-CONS03-2B`, `HINT-NAV-MAZE01-M-CUCKOO/-M-CONS`, `HINT-NAV-CASE02-M-*`, `HINT-NAV-END4-P1`, все `FB-*` 12.2.
5. **Бонус `DOC-VER-LETTER`** перенесён из тумбы насоса (6.6) в аптечку доктора (`DOC-02`): у Вероники нет доступа к замку Тарна, а доктор хранит её письмо под замком. Бонус `CONS-03` — садовый блокнот Тарна с записью 14 окт. (8.2). Бонус `GAL-02` — оборот легенды «Для В.… Папа», бонус `DOC-01` — флёрдоранж. Так вторая ветка каждой развилки что-то даёт.
6. **Кукушка зоны 3.** `DLG-CUCKOO-001` в `slice-03-texts.md` говорит «две гири на цепях», а на готовой картинке — шнуры (5.8). Поправлю в зоне 3 текст на «на шнурах» / "on their cords" — нужно согласие директора (зона 3 уже собрана, реплика без озвучки).
7. **Стрелки кукушки.** 10.1 `stopped_at` = "4:40" [ТЕСТ]; директор 11.12: стрелки стоят на **12:00**, время нейтральное, не улика (библия v6.7, 6.1, 7.4 л. 11). Прошу привести 10.1; «12:00» не совпадает ни с одним временем хроники. В текстах время кукушки не называется.
8. **`DLG-CONS-005`:** в spec 9.4 смысл «галочки по вчерашнее число». «Вчерашнее» — уже вывод `CONS-03` (какой сегодня день). Написала «галочки… и вдруг обрываются».
9. **`HINT-NAV-MAZE01-A1`:** в spec «Калитка в сад больше не заперта» — но она не запиралась (14.1 п. 5). Текст другой.
10. **Подпись плана этажа** `room.doc` = «Западная гостевая» (зона 3, правило знания). После П23 Клара знает, чья это комната; если движок умеет менять подпись по флагу — ключ `room.doc.known` «Комната доктора» / "The doctor's room".
11. **Ужин и карточки рассадки (LL-6).** Кадр ужина не должен показывать карточки 14-го убранными со стола в панораме столовой: источник LL-6 «никогда не закрывается» (библия 7.5). На кадре ужина карточек нет (новый ужин), в панораме VP-DIN-1 после ужина (`din_after_supper`) — снимок `SNAP-DIN-SEATING` уже в блокноте; прошу проверить, что слой не стирает карточки, если игрок их ещё не снял (на Н, С снимок по кнопке?).
