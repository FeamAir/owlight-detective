# Зона 7 «День 2, ближе к вечеру: привратник, лодочный сарай, архив» — тексты RU/EN

Статус: **v0.2.1 (18.12.2026) — правка ЛД по spec v0.3 [РЕШЕНИЕ ЛД]: только строки бонуса `ARCH-05`** (ставень обсерватории → дверь башни, сравнение от фонтана; новые `DLG-ARCH-050-H`, `DLG-ARCH-052-H`, `LOGIC-ARCH-05-H`, `FB-ARCH05-OLD/-SAME`, `doc.arch.photo.back_late`, `snap.arch_tower_late`, `pz.arch05.*`, `cu.open.PZ-ARCH-05.hard`; `card.cl_tower_shutter` → `card.cl_tower_door`, `q.tower_shutter` → `q.tower_door`). Сценаристке — вычитать голос. **v0.2 (17.12.2026), сценарист, черновик.** v0.2 — по spec v0.2: Феликс о ключе от сарая — «в ящике у входа их нет, видно, хозяин унёс в мастерскую» (`DLG-FELS-021`); «Гримма» на счёте нет, номер и суммы счёта — из values. v0.1 написано по `docs/levels/slice-07-spec.md` **v0.1** и решению директора 63 (`docs/00-brief.md`). Механика, ID узлов и значения берутся из spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID — раздел 13.
Опоры:
- библия **v7.0**: 4 — Феликс, Ида; 6.2; 7.2 — П06, П30; таблица актов и «Кража фрагмента»; 7.4 — локации 14, 17, 23; 13.12;
- `docs/story/dialogue-style.md`;
- `slice-06-texts.md` v0.1 — формат, словарь (Привратник / the Doorman, Щегол).

---

## 0. Правила файла

- **Формат** — как `slice-06-texts.md` 0. Символа `|` в текстах нет.
- **Числа.** Значения загадок в текст не вписаны. Это подстановки `{param}` из `values`:
  - зубцы и суммы на чертеже;
  - насечки грузов и шеста;
  - вес груза без насечек (`{unmarked}`);
  - номера патента и заводской (`{patent_no}`, `{serial_no}`);
  - номера свай и глубина;
  - год старого фото (`{photo_year}`);
  - номер и суммы счёта (`{invoice_no}`, `{sum_true}`, `{sum_altered}` — spec v0.2).

  Сюжетные числа — словами или годом: «1901», «семнадцатое», «две недели», «тридцать лет», «четыре часа».
- **Голос Клары.**
  - Наблюдение плюс вопрос.
  - Самолюбование — не чаще одной реплики из пяти на локацию, с поправкой: мастерская — `REACT-WORK04-1`, сарай — `REACT-PIER02-1`, архив — `REACT-ARCH03-1`.
  - Версии — «карандашом».
- **Чего никто не говорит в зоне 7:**
  - Феликс виновен;
  - «ходы», «смазка», «масло» (в том числе на петле — см. 0.1 п. 2), «23:30»;
  - кто сжёг счёт и когда (акт V);
  - «соавтор» — только «чертили двое».

  «Гримм» в зоне 7 не встречается нигде (v0.2: только письма из сейфа, зона 8).
- **Ида** после признания — по имени и с фамилией. Белый список проверки фамилии (`slice-06-texts.md` 14) действует, всё зоны 7 идёт после `EV-IDA-CONF`. Раздел 14 здесь — только новые запреты.
- **Без предчувствия «Ночи 2».** В сцене с фрагментом и у ужина Клара спокойна. Ни «зря», ни «надеюсь, ничего не случится».
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели без адреса (`*.hard`).
- **Программисту (sync):** раздел `TEXTS7` — тело реплик от «## 1. Вход» до «## 11. Строки интерфейса». Говорящие: `КЛАРА`, `МАРТА`, `ИДА`, `ФЕЛИКС` (уже есть с зоны 1).

### 0.1. Ответы на вопросы ЛД (spec 14.1) и директора (бриф 63)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | Передача фрагмента | **Канон зоны 7** (библия v7.0, «Кража фрагмента»). Тексты `DLG-FRAGI-001…010` — раздел 8 |
| 2 | **Масло на петле сарая (С)** | **Раскрывает — заменить.** Причин две. 1) «Свежее масло» лексически ведёт к «смазке» — главной улике акта V, а её до акта V не называем. 2) Запасной ключ с якорем лежал в автомате с 7 октября. «Замком недавно пользовались» значит, что есть второй ключ, а он есть только у Феликса (библия 6.2, проверка «ключи Феликса»). Внимательный игрок на С выйдет на него на акт раньше. **Замена цели:** «сеть на стене у крюка примята — пальто прижимало её всю ночь». Реплика `DLG-SHED-034` — новая (раздел 3.3). То, что сарай ночью открывали, игрок и так знает из `CL-COAT-SHED`: пальто здесь висело. Вывод «чьим ключом» — акт V |
| 3 | **Феликс в кабинете Тарна** | **Годится по его линии.** Он секретарь: бумаги для нотариуса к семнадцатому — его прямая работа, и семья это знает. Под этим — его настоящая цель: найти новое завещание раньше нотариуса (библия 4: завещание запускает аудит). Вслух этого нет. Тон — услужливо-спокойный, платок, пальцы. Подозрительно ровно настолько, насколько надо: одна фраза об архиве («ничего интересного») — честная зацепка к `ARCH-04`, без вывода Клары. Никаких ходов, смазки, ночи |
| 4 | Строка-переход конца зоны 6 к «Полночи» | Конец зоны 6 (`DLG-IDAC-025`, `DLG-END6-001`) не меняю. Переход — первые строки зоны 7: Ида говорит, что господин Ром с обеда в кабинете хозяина (`DLG-Z7-002`), Клара: «"Полночь" подождёт — при нём я её будить не стану» (`DLG-Z7-003`). Так причина в мире названа до того, как игрок дойдёт до кабинета |
| 5 | **Окно архива на север** | **Да.** Библия 7.4, локация 23: слуховое окно на северном скате, ровный свет; башни из него не видно. Ставень обсерватории — из окна коридора на старом фото (бонус `ARCH-05`). Исправлено в v7.0. **v0.2.1 (ЛД):** ставня на росписи нет — `ARCH-05` теперь сравнивает старый снимок с дверью башни от фонтана (spec v0.3, 6.9) |
| 6 | Новые тексты | Опись сундука — 7.2; записка на чертеже — 7.1; таблички патента — 7.3; маршрут на карте глубин — 7.2; патентный лист и счёт — 7.4–7.5 |
| 7 | Время | **Да.** Зона 7 — «день 2, ближе к вечеру, ещё светло», часы холла — четыре. «Вечер» акта IV — с ужина (зона 8). В строках: «до ужина», «ещё светло» |
| бриф 63 | Счёт актов в библии | Сверено с `puzzle-list.md` (2.х): в акте III было 19, минус `WORK-04`, `PIER-02/03/04` → **15**; в акте IV было 19, плюс те же 4 → **23**. Итог 104 не меняется. Исправлено в таблице актов (v7.0) |

### 0.2. Словарь зоны 7 (дополнение к `slice-06-texts.md` 0.2)

| RU | EN | Заметка |
|---|---|---|
| привод, ось, барабан | drive, axle, spring drum | |
| зубцы | teeth | |
| таль, противовес, грузы, насечки | hoist, counterweight, weights, notches | |
| шест с крюком | hooked pole | `IT-HOOK-POLE` |
| ключ с якорем | anchor key | `IT-ANCHOR-KEY` |
| калитка к воде | water gate | LL-5 |
| свая | pile | номера свай — values |
| слуховое окно | skylight | в скате крыши, на север |
| патентный лист | patent sheet | |
| наколы, реперы | pinholes, register marks | |
| табличка (на изделии) | maker's plate | |
| фабрика «Совиные часы» | the Owl Clock Works | на табличках и пластине сундука |
| господин Ром | Mr Rom | так Феликса зовут Ида и Марта |

---

## 1. Вход (`EV-ZONE7-ENTER`, библиотека сразу после признания)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z7-001 | ИДА (neutral), берёт сумку | «Лоток я отнесу в мастерскую. Привратник ждал его две недели.» | "I'll take the tray to the workshop. The Doorman has waited two weeks for it." | лоток — с начала октября (библия 4) |
| DLG-Z7-002 | ИДА (neutral) | «И ещё. Господин Ром с обеда сидит в кабинете хозяина. Говорит — бумаги для нотариуса.» | "And one more thing. Mr Rom has been sitting in the master's study since lunch. Papers for the notary, he says." | причина в мире (бриф 63 п. 2) |
| DLG-Z7-003 | Ида уходит под затемнением · КЛАРА (мысли, thoughtful) | «"Полночь" подождёт — при нём я её будить не стану. Сначала привратник.» | "Midnight can wait — I won't wake her in front of him. The Doorman first." | → `G-24`; переход от `DLG-IDAC-025` |
| DLG-Z7-004 | холл, часы стоят на четырёх · КЛАРА (мысли, calm) | «Четыре. До ужина ещё светло.» | "Four o'clock. Still light until supper." | `clock_16`; один раз |

### 1.1. Кабинет Тарна: Феликс (`FELIXSTUDY`, все темы необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-FELS-001 | вход, Феликс за столом Тарна · ФЕЛИКС (smile) | «Госпожа Вест. Простите, не встаю — бумаги для нотариуса. Семья просила.» | "Miss West. Forgive me for not getting up — papers for the notary. The family asked." | вытирает пальцы платком |
| DLG-FELS-010 | FELIXSTUDY.papers · КЛАРА (calm) | «Что за бумаги?» | "What papers?" | |
| DLG-FELS-011 | FELIXSTUDY.papers · ФЕЛИКС (neutral) | «Счета, договоры. Нотариус будет семнадцатого — всё должно лежать в порядке.» | "Accounts, contracts. The notary comes on the seventeenth — everything must be in order." | нотариус 17-го (библия 6.2) |
| DLG-FELS-020 | FELIXSTUDY.shed · КЛАРА (calm) | «Ключ от лодочного сарая — где он?» | "The key to the boathouse — where is it?" | |
| DLG-FELS-021 | FELIXSTUDY.shed · ФЕЛИКС (neutral) | «Запасные висели в ящике у входа. Раз их там нет — видно, хозяин унёс в мастерскую.» | "The spares hung in the box by the entrance. If they're not there — the master must have taken them to the workshop." | v0.2 (spec v0.2): в зоне 1 Феликс о мастерской не говорил; опора `Q-SHED` |
| DLG-FELS-030 | FELIXSTUDY.archive (сразу или после вида люка — 13 п. 3) · КЛАРА (calm) | «А что наверху, под крышей?» | "And what's upstairs, under the roof?" | |
| DLG-FELS-031 | FELIXSTUDY.archive · ФЕЛИКС (smile) | «Архив. Счета фабрики за тридцать лет. Ничего интересного, уверяю вас.» | "The archive. Thirty years of factory accounts. Nothing of interest, I assure you." | честная зацепка к `ARCH-04`; Клара без вывода |
| DLG-STUDY-Z7 | «Полночь», применить перфокарту · КЛАРА (мысли, calm) | «Не при нём. Вернусь, когда кабинет опустеет.» | "Not in front of him. I'll come back when the study is empty." | блок `IT-PUNCH-CARD` |
| DLG-STUDY-Z7-PLATE | «Полночь», крупный план таблички · КЛАРА (мысли, calm) | «Табличка фабрики. Два номера — заводской и патент.» | "A maker's plate. Two numbers — the serial and the patent." | на Л: «Табличка фабрики. Номер патента.» — `-E` |
| DLG-STUDY-Z7-PLATE-E | то же, Л | «Табличка фабрики. Номер патента.» | "A maker's plate. The patent number." | |
| DLG-HALL-Z7-MECH | механизм часов холла, табличка · КЛАРА (мысли, calm) | «На механизме — та же табличка, что у "Полночи".» | "The movement carries the same plate as Midnight." | вторая ветка Ф-IV-2; если первая не видена: «На механизме — табличка фабрики. Номер патента.» (`-B`) |
| DLG-HALL-Z7-MECH-B | то же, «Полночь» не видена | «На механизме — табличка фабрики. Два номера.» | "The movement has a maker's plate. Two numbers." | на Л «Номер патента.» / "The patent number." |

---

## 2. Мастерская: привратник (VP-WORK-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-WORK-121 | автомат, первый осмотр в зоне 7 · calm | «Лоток на месте — там, где был чистый квадрат в пыли.» | "The tray is back — where the clean square was in the dust." | |
| DLG-WORK-122 | дверца на груди · thoughtful | «Барабан с пружиной и пустые оси — до самого рычага руки.» | "A spring drum and empty axles — all the way to the arm lever." | |
| DLG-WORK-123 | чертёж привода, Н и С · thoughtful | «На чертеже не колёса, а числа между осями.» | "The drawing doesn't show wheels — only numbers between the axles." | |
| DLG-WORK-123-E | то же, Л · calm | «На чертеже у каждой оси — число зубцов.» | "On the drawing, each axle has its number of teeth." | |
| DLG-WORK-124 | поля чертежа · calm | «На полях — рукой Тарна. Правило.» | "In the margin, in Tarn's hand. A rule." | → `DOC-WORK-DRIVE-NOTE` |
| DLG-WORK-125 | С, нижний край чертежа · thoughtful | «Низ чертежа оторван. Последних чисел нет. Шестерни приносила Ида — может, она их переписала.» | "The bottom of the drawing is torn off. The last numbers are missing. Ida brought the gears — perhaps she wrote them down." | опора `HINT-NAV-WORK04-M-CARDS` |
| DLG-WORK-130 | после `WORK-04`, рука поднялась · surprised | «Рука поднялась к двери — и в ладони ключ с якорем. Хозяин отдал его привратнику на хранение.» | "The arm rises towards the door — and in the palm lies the anchor key. The master left it with his doorman for safekeeping." | → `IT-ANCHOR-KEY`, `G-25` |
| DLG-PIER-Z7-001 | замок сарая, с ключом · calm | «Ключ с якорем — к навесному замку. Подошёл.» | "The anchor key to the padlock. It fits." | `GT-P06` |

---

## 3. Лодочный сарай (VP-SHED-1) — КЛАРА (мысли)

### 3.1. Вход и подъёмник

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SHED-001 | первый вход · thoughtful | «Тесно и сыро. Пахнет смолой и водой.» | "Cramped and damp. It smells of tar and water." | |
| DLG-SHED-002 | следом · calm | «И всё на своих местах. Порядок Тарна — даже здесь.» | "And everything in its place. Tarn's order — even here." | |
| DLG-SHED-003 | взгляд на балку · thoughtful | «Под балкой висит шест с крюком. Высоко — рукой не достать.» | "A hooked pole hangs under the beam. Too high to reach by hand." | |
| DLG-SHED-004 | калитка к воде, взгляд · calm | «Низкая калитка к воде. Ржавая.» | "A low water gate. Rusty." | без вывода, вывод — `PIER-03` |
| DLG-SHED-005 | сундук · calm | «Сундук с такелажем. Сверху — опись, рука Тарна.» | "A chest of rigging. On top, an inventory in Tarn's hand." | → `DOC-SHED-INVENTORY` |
| DLG-SHED-020 | экран `PIER-02`, первое открытие · thoughtful | «Шест на тали. На другом конце троса — пустой крюк для противовеса.» | "The pole is on a hoist. At the other end of the rope — an empty hook for a counterweight." | |
| DLG-SHED-021 | полка с грузами · calm | «Чугунные грузы, на каждом насечки.» | "Cast-iron weights, each with notches." | |
| DLG-SHED-022 | надпись на балке · calm | «На балке вырезано, сколько весит шест.» | "Cut into the beam: how much the pole weighs." | |
| DLG-SHED-023 | С, груз без насечек · thoughtful | «А на этом насечек нет. Сколько он весит?» | "But this one has no notches. How much does it weigh?" | опора `-M-INV` |
| DLG-SHED-024 | после `PIER-02` · calm | «Шест опустился плавно. Длинный, железный крюк — до любого потолка дотянется.» | "The pole comes down smoothly. Long, with an iron hook — it would reach any ceiling." | → `IT-HOOK-POLE`, `G-26` |

### 3.2. Поиск: где ночевало пальто (`PIER-03`)

| ID | Цель | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SHED-030 | сухой крюк · thoughtful | «Всё в сарае сырое. А этот крюк — сухой и чистый.» | "Everything in this shed is damp. But this hook is dry and clean." | |
| DLG-SHED-031 | ворсинки · surprised | «Светлые шерстяные ворсинки на гвозде. Как у пальто на мостках.» | "Pale wool fibres on a nail. Like the coat on the jetty." | |
| DLG-SHED-032 | след в пыли · thoughtful | «На полке под крюком — круг без пыли. Здесь лежала шляпа.» | "On the shelf under the hook — a circle free of dust. A hat lay here." | |
| DLG-SHED-033 | калитка к воде · thoughtful | «Засов прикипел ржавчиной, паутина от засова к раме цела. Эту калитку давно не открывали.» | "The bolt is rusted fast, and the web from bolt to frame is unbroken. No one has opened this gate in a long time." | LL-5 → `CL-WATERGATE` |
| DLG-SHED-035 | капли, Н и С · thoughtful | «Под крюком на полу ни одного натёка. Пальто пришло сухим.» | "Not a single drip mark on the floor under the hook. The coat came in dry." | |
| DLG-SHED-036 | порог, Н и С · thoughtful | «Следы на пороге без воды. Заходили до дождя.» | "Footprints on the threshold, no water in them. Someone came in before the rain." | без «кто» |
| DLG-SHED-034 | **замена** «масла на петле», С: сеть у крюка примята · thoughtful | «Сеть на стене у крюка примята. Пальто прижимало её всю ночь.» | "The net on the wall by the hook is pressed flat. The coat leaned against it all night." | 0.1 п. 2; ID прежний |
| DLG-SHED-037 | бечёвка, С · calm | «Обрывок бечёвки на крюке. Пальто висело на плечиках.» | "A scrap of string on the hook. The coat hung on a hanger." | |
| DLG-SHED-038 | всё найдено · thoughtful | «Пальто провело ночь здесь, под крышей, сухим. А к воде отсюда никто не выходил.» | "The coat spent the night here, under a roof, dry. And no one went out to the water from here." | → `CL-COAT-SHED`, `CL-WATERGATE` |

### 3.3. Карта глубин и вёсла (`PIER-04`, бонус)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SHED-040 | карта под стеклом · calm | «Карта глубин. Сваи с номерами, островок, мостки. Внизу — путь, рукой Тарна.» | "A depth chart. Numbered piles, the islet, the jetty. At the bottom, a route in Tarn's hand." | → `map.route.*` |
| DLG-SHED-041 | доска с вёслами · calm | «Пары вёсел на крюках с номерами. Номер крюка — номер лодки.» | "Pairs of oars on numbered hooks. The hook's number is the boat's number." | |
| DLG-SHED-042 | после `PIER-04` · thoughtful | «У мостков мелко. И все вёсла на месте: лодки никто не брал.» | "It's shallow by the jetty. And every pair of oars is in place: no one took a boat." | → `CL-SHALLOW` |

---

## 4. Галерея и архив (VP-GAL-1, VP-ARCH-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-GAL-Z7-HATCH | люк, есть шест · calm | «Кольцо люка — как раз под крюк.» | "The hatch ring — just right for the hook." | `ARCH-01`; без шеста — прежние `DLG-GAL-HATCH-*` |
| DLG-ARCH-001 | первый вход · thoughtful | «Мансарда. Пыль, стропила — и счета фабрики, перевязанные бечёвкой. Тридцать лет, год к году.» | "The attic. Dust, rafters — and the factory's accounts, tied with string. Thirty years, year by year." | |
| DLG-ARCH-002 | окно в скате · calm | «Окно в крыше смотрит на север. Свет ровный, без солнца — для чертежей.» | "The skylight faces north. Even light, no sun — for drawings." | 0.1 п. 5 |
| DLG-ARCH-003 | наклонная доска под окном · calm | «Доска под окном — как световой стол в мастерской.» | "The board under the window — like the light table in the workshop." | |
| DLG-ARCH-004 | сундук · thoughtful | «Окованный сундук. Пять колёс с цифрами — и пластина фабрики с совой в круге.» | "An iron-bound chest. Five numbered wheels — and a factory plate with an owl in a circle." | |
| DLG-ARCH-020 | экран `ARCH-02`, нет `CL-PATENT-NO` · thoughtful | «Пять цифр. Что у фабрики записано пятью цифрами?» | "Five digits. What does a factory write in five digits?" | |
| DLG-ARCH-021 | то же, есть `CL-PATENT-NO` · calm | «Номер патента — тот, что на каждом изделии.» | "The patent number — the one on every piece they make." | |
| DLG-ARCH-022 | после `ARCH-02` · surprised | «Патентные бумаги 1901 года. Сверху — лист "Совиных часов".» | "Patent papers from 1901. On top — the sheet for the Owl Clock." | |
| DLG-ARCH-023 | патентный лист, текст · thoughtful | «"Изобретатель: Аврелий Тарн". Одно имя.» | "'Inventor: Aurelius Tarn.' One name." | |
| DLG-ARCH-030 | экран `ARCH-03`, первое открытие · calm | «На листе — тонкие наколы. А во фрагменте — два пробитых отверстия.» | "Fine pinholes on the sheet. And two punched holes in the fragment." | |
| DLG-ARCH-031 | после `ARCH-03` · surprised | «Лёг один в один. Сова Тарна — на своей сове.» | "It lies exactly. Tarn's owl — over its own owl." | |
| DLG-ARCH-032 | следом · thoughtful | «А там, где стоял маятник, — светлое шершавое пятно. Метку соскоблили.» | "And where the pendulum stood — a pale, rough patch. The mark was scraped off." | → `CL-COAUTHOR`, `G-28` |
| DLG-ARCH-040 | печка · thoughtful | «В печке обгорелые клочки. А рядом папка "Счета" — целая.» | "Charred scraps in the stove. And next to it, a folder marked 'Accounts' — intact." | |
| DLG-ARCH-041 | экран `ARCH-04`, клочки собраны · thoughtful | «Тот же счёт, что в папке. Почти тот же.» | "The same invoice as in the folder. Almost the same." | |
| DLG-ARCH-042 | после `ARCH-04` · thoughtful | «Сгорела настоящая копия. В папке сумма другая — и подпись чужой рукой.» | "The real copy was burned. The one in the folder has a different sum — and a signature in another hand." | → `CL-ALTERED-INVOICE`; без «кто» и «когда» |
| DLG-ARCH-050 | коробка с фото, снимок башни, Л и Н · calm | «Старый снимок башни. На обороте — год и откуда снимали: от фонтана.» | "An old photograph of the tower. On the back — the year, and where it was taken: by the fountain." | → `SNAP-ARCH-TOWER-OLD`; v0.2.1: «Фонтан» — подпись VP-ALLEY-1 на карте |
| DLG-ARCH-050-H | то же, С · calm | «Два снимка башни, оба от фонтана. Годы на обороте разные.» | "Two photographs of the tower, both from the fountain. Different years on the back." | v0.2.1; → `SNAP-ARCH-TOWER-OLD`, `SNAP-ARCH-TOWER-LATE` |
| DLG-ARCH-051 | VP-ALLEY-1, башня (`HS-ALLEY-TOWER`), режим сравнения · thoughtful | «Снимали отсюда. Сравню.» | "It was taken from here. Let me compare." | v0.2.1; бонус `ARCH-05` |
| DLG-ARCH-052 | после `ARCH-05`, Л и Н · surprised | «На снимке у двери башни ручка и скважина. Теперь — ни того, ни другого. Открыть её можно только изнутри.» | "In the photograph the tower door has a handle and a keyhole. Now it has neither. It can only be opened from inside." | v0.2.1; → `CL-TOWER-DOOR`, `Q-TOWER-DOOR` |
| DLG-ARCH-052-H | после `ARCH-05`, С · surprised | «На снимке {photo_year_late} у двери ещё ручка и скважина. Сняли их позже. Открыть дверь можно только изнутри.» | "In the {photo_year_late} photograph the door still has its handle and keyhole. They were taken off later. The door can only be opened from inside." | v0.2.1; → `CL-TOWER-DOOR`, `Q-TOWER-DOOR` |

---

## 5. Комната Иды: дверь до `ARCH-03`

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-IDADOOR-Z7 | дверь Иды до `ARCH-03` · ГОЛОС ЗА ДВЕРЬЮ (Ида, sad) | «Простите. Мне нужно побыть одной.» | "I'm sorry. I need to be alone for a while." | `ui.speaker.voice_door` |

---

## 6. Документы и надписи (класс B — текстом; класс C — [LOC-IMG])

### 6.1. Мастерская: записка на чертеже привода (C)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.work.drive_note.title | `DOC-WORK-DRIVE-NOTE` | Записка на полях чертежа | The note in the drawing's margin | |
| doc.work.drive_note | поля чертежа привода, рукой Тарна | Между осями пишу сумму зубцов пары.\nКолёса одного шага сцепляются, только если сумма та самая.\nА. Т. | Between axles I write the sum of the pair's teeth.\nWheels of one pitch mesh only if the sum is right.\nA. T. | правило, не ответ; числа на чертеже — слой values |

### 6.2. Лодочный сарай: опись и карта (B)

Опись — лист в сундуке, рукой Тарна. Строки по уровням: на С добавляется вес груза без насечек и часть маршрута (`PIER-04`).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.shed.inventory.title | `DOC-SHED-INVENTORY` | Опись сарая | The boathouse inventory | |
| doc.shed.inventory | опись, все уровни | Канат пеньковый — 3 бухты.\nСети — 2, на стене.\nВёсла — по паре на лодку, на крюках с номерами.\nФонарь — 1.\nШест с крюком — на тали, грузы на полке.\nА. Т. | Hemp rope — 3 coils.\nNets — 2, on the wall.\nOars — a pair per boat, on numbered hooks.\nLantern — 1.\nHooked pole — on the hoist, weights on the shelf.\nA. T. | счёт вещей — декор, не значения загадок |
| doc.shed.inventory.unmarked | строка, только С | Груз без насечек — {unmarked}. | The unmarked weight — {unmarked}. | `PZ-PIER-02.hard.unmarked`; «насечек» в единицах — так Тарн считает вес |
| doc.shed.inventory.route | строка, только С | Для лодки: {route_tail} | For the boat: {route_tail} | `{route_tail}` — последние шаги маршрута из `map.route.*` (2 шага по values) |
| doc.shed.map.title | `HS-SHED-MAP` | Карта глубин | The depth chart | |
| map.route.title | подпись под картой | Как подходить к мосткам: | How to come in to the jetty: | |
| map.route.from_sign | шаг маршрута | от сваи со знаком «{sign}» | from the pile marked '{sign}' | `{sign}` — ключ `sign.*`; на Л и Н — сова |
| map.route.to_islet | шаг | — к островку | — to the islet | |
| map.route.to_pile | шаг | — к свае № {n} | — to pile No. {n} | номер — values |
| map.route.turn_shore | шаг | — там к берегу | — there, turn for the shore | |
| map.route.along_shore | шаг | — вдоль берега до мостков | — along the shore to the jetty | |
| map.route.end | конец | Глубину читать у конца мостков. | Read the depth at the end of the jetty. | |
| map.depth_unit | подпись цифр | м | m | глубины — числа (A) |

Маршрут собирается из шагов по `PZ-PIER-04.<lvl>.route_steps`; слова «третья», «пятая» не используются — номера свай цифрами (`№ {n}` / `No. {n}`).

### 6.3. Таблички с номером патента (C, Ф-IV-2)

Одна и та же табличка на «Полночи» и на механизме часов холла. Шрифт — по языку, цифры одни (values).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| plate.maker | табличка, строка 1 | Фабрика «Совиные часы» | The Owl Clock Works | |
| plate.master | строка 2 | А. Тарн | A. Tarn | |
| plate.patent | строка 3 | Патент № {patent_no} | Patent No. {patent_no} | все уровни |
| plate.serial | строка 4, Н и С | Заводской № {serial_no} | Serial No. {serial_no} | на Л строки нет |
| plate.chest | пластина на крышке сундука | Фабрика «Совиные часы»\n[сова в круге] | The Owl Clock Works\n[an owl in a circle] | номера на сундуке нет |

### 6.4. Архив: патентный лист (C, решению не нужен)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.arch.patent.title | `SNAP-ARCH-PATENT` | Патент 1901 года | The 1901 patent | |
| doc.arch.patent | шапка листа | Патент № {patent_no}\nЧасы с совой. Анкерный спуск особого устройства.\nИзобретатель: Аврелий Тарн.\n1901 | Patent No. {patent_no}\nA clock with an owl. An anchor escapement of special design.\nInventor: Aurelius Tarn.\n1901 | «одно имя» — сюжет |

### 6.5. Архив: счёт (C, `ARCH-04`)

Обгорелая копия — подлинная, в папке — переправленная. Цифры — values. **v0.2:** «Гримма» на счёте нет — он только в письмах из сейфа (зона 8).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.arch.invoice.title | `SNAP-ARCH-INVOICE` | Счёт из печки | The invoice from the stove | |
| doc.arch.invoice | обгорелый (собранный) | Фабрике «Совиные часы»\nСчёт № {invoice_no}\nЛатунь листовая — {sum_true} крон\nПринял: [подпись] | To the Owl Clock Works\nInvoice No. {invoice_no}\nSheet brass — {sum_true} crowns\nReceived: [signature] | v0.2: values `invoice_no` (test 1927/114, год в номере), `sum_true` (test 1 240); подпись — рисунок |
| doc.arch.invoice_folder | экземпляр из папки | Фабрике «Совиные часы»\nСчёт № {invoice_no}\nЛатунь листовая — {sum_altered} крон\nПринял: [подпись] | To the Owl Clock Works\nInvoice No. {invoice_no}\nSheet brass — {sum_altered} crowns\nReceived: [signature] | v0.2: `sum_altered` (test 1 840); другая подпись (рисунок); фамилий на счёте нет |
| doc.arch.invoice_stamp | штамп на экземпляре из папки (`ARCH-04`, снимок «Два счёта») | Рег. № {felix_reg_no} | Reg. No. {felix_reg_no} | v0.2.3, решение 71 п. 6: values `PZ-SEC-02.all.felix_reg_no` (test 43/27) — тот же номер в письмах сейфа `SEC-02` и в `PASS-04`; только на переправленной копии (обгорелый угол подлинника — без штампа); полем сравнения не является, ответ `ARCH-04` прежний |
| doc.arch.photo.back | оборот старого снимка башни | Башня. Вид от фонтана. {photo_year} | The tower, from the fountain. {photo_year} | `PZ-ARCH-05.all.photo_year`; v0.2.1: «от фонтана» |
| doc.arch.photo.back_late | оборот позднего снимка, только С | Башня. Вид от фонтана. {photo_year_late} | The tower, from the fountain. {photo_year_late} | v0.2.1; `PZ-ARCH-05.all.photo_year_late` |

---

## 7. Блокнот

### 7.1. Карточки, вопросы, факты

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_coat_shed | `CL-COAT-SHED` | Пальто провисело ночь в сарае, сухим | The coat spent the night in the boathouse, dry | |
| card.cl_watergate | `CL-WATERGATE` | Калитку к воде давно не открывали: ржавчина, паутина цела | The water gate hasn't been opened in years: rust, the web unbroken | LL-5 |
| card.cl_shallow | `CL-SHALLOW` | У мостков мелко; все лодки на месте | It's shallow by the jetty; every boat is in place | бонус |
| card.cl_patent_no | `CL-PATENT-NO` | Номер патента «Совиных часов» — на табличке каждого изделия | The Owl Clock patent number — on every piece's maker's plate | |
| card.cl_coauthor | `CL-COAUTHOR` | Лист чертили двое; вторую метку с патента соскоблили | Two people drew the sheet; the second mark was scraped off the patent | без «соавтор» |
| card.cl_altered_invoice | `CL-ALTERED-INVOICE` | Счёт {invoice_year} года: настоящую копию сожгли, в папке сумма переправлена | The {invoice_year} invoice: the real copy was burned, the one in the folder has an altered sum | QA r1: год — из values (`invoice_no`: test 1927, release 1928) |
| card.cl_tower_door | `CL-TOWER-DOOR` (бывш. `CL-TOWER-SHUTTER`) | С двери башни сняли ручку и скважину — её запирают изнутри | The handle and keyhole were taken off the tower door — it is locked from inside | бонус; v0.2.1 |
| q.shed | `Q-SHED` | Ключ от сарая — у хозяина в мастерской? | The boathouse key — with the master in the workshop? | |
| q.tower_door | `Q-TOWER-DOOR` (бывш. `Q-TOWER-SHUTTER`) | Кто запирает башню изнутри? | Who locks the tower from inside? | бонус; v0.2.1; `Q-TOWER` зоны 1 остаётся |
| fact.felix.study | «Люди → Феликс», `FELS-011` | С обеда в кабинете Тарна: бумаги для нотариуса | In Tarn's study since lunch: papers for the notary | |
| fact.felix.archive | «Люди → Феликс», `FELS-031` | Об архиве: «ничего интересного» | On the archive: 'nothing of interest' | карандаш |
| fact.ida.fragment | «Люди → Ида», после `EV-FRAG-IDA` | Лист 1901 года — у неё до утра | Has the 1901 sheet until morning | |
| nb.margin.patent | `ARCH-03` | «Изобретатель: Аврелий Тарн». А чертили двое. | 'Inventor: Aurelius Tarn.' Yet two people drew it. | |
| nb.margin.shed | `PIER-03` | Пальто ночевало под крышей. Кто его сюда принёс — и как отпер? | The coat spent the night under a roof. Who brought it here — and how did they get in? | вопрос, без ответа (акт V) |
| nb.casepage.zone7 | страница дела, после `EV-ZONE7-END` | 16 октября, перед ужином. Привратник отдал ключ, сарай открыт: пальто ночевало там. Патент 1901 года — одно имя, вторая метка соскоблена. Лист у Иды до утра. | 16 October, before supper. The Doorman gave up the key, the boathouse is open: the coat spent the night there. The 1901 patent — one name, the second mark scraped away. Ida has the sheet until morning. | |
| snap.arch_patent | `SNAP-ARCH-PATENT` | Патент и фрагмент на просвет | The patent and the fragment against the light | |
| snap.arch_tower_old | `SNAP-ARCH-TOWER-OLD` | Башня. Вид от фонтана. {photo_year} | Tower. View from the fountain. {photo_year} | v0.2.2: год из values, как на обороте (revisit 18.12) |
| snap.arch_tower_late | `SNAP-ARCH-TOWER-LATE`, только С | Башня. Вид от фонтана. {photo_year_late} | Tower. View from the fountain. {photo_year_late} | v0.2.1; v0.2.2: год из values |
| snap.arch_invoice | `SNAP-ARCH-INVOICE` | Два счёта {invoice_year} года | Two invoices from {invoice_year} | QA r1: год — из values |

### 7.2. Поля карточек (`.where` / `.seen` / `.thought`)

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_coat_shed.where | Лодочный сарай, крюк у двери | The boathouse, the hook by the door |
| nb.clue.cl_coat_shed.seen | Сухой крюк, светлые ворсинки, круг от шляпы в пыли. | A dry hook, pale wool fibres, a hat's circle in the dust. |
| nb.clue.cl_coat_shed.thought | Ночью пальто было здесь. На мостки его вынесли потом. | At night the coat was here. It was carried out to the jetty later. |
| nb.clue.cl_watergate.where | Лодочный сарай, калитка к воде | The boathouse, the water gate |
| nb.clue.cl_watergate.seen | Засов прикипел, паутина от засова к раме цела. | The bolt is rusted fast; the web from bolt to frame is whole. |
| nb.clue.cl_watergate.thought | К воде отсюда никто не выходил. | No one went out to the water from here. |
| nb.clue.cl_coauthor.where | Архив, слуховое окно | The archive, the skylight |
| nb.clue.cl_coauthor.seen | Фрагмент лёг на патент по наколам. Сова Тарна на месте, на месте маятника — соскоблено. | The fragment fits the patent by its pinholes. Tarn's owl is in place; where the pendulum was — scraped away. |
| nb.clue.cl_coauthor.thought | Чертили двое, а в патенте одно имя. | Two people drew it, yet the patent bears one name. |
| nb.clue.cl_altered_invoice.where | Архив, печка и папка «Счета» | The archive, the stove and the 'Accounts' folder |
| nb.clue.cl_altered_invoice.seen | Один счёт в двух копиях. Сумма и подпись разные. | One invoice in two copies. Different sums and signatures. |
| nb.clue.cl_altered_invoice.thought | Кто-то правил счета и жёг подлинники. Давно? | Someone altered the accounts and burned the originals. For how long? |

---

## 8. Сцена `EV-FRAG-IDA` (комната Иды, без выбора) и ужин

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-FRAGI-001 | Клара кладёт лист и показывает снимок патента · КЛАРА (calm) | «Патент "Совиных часов". Сова Тарна — на месте.» | "The Owl Clock patent. Tarn's owl is in its place." | |
| DLG-FRAGI-002 | КЛАРА (calm) | «А там, где стоял маятник, бумагу соскоблили.» | "And where the pendulum stood, the paper was scraped." | |
| DLG-FRAGI-003 | Ида долго смотрит · ИДА (thoughtful) | «…Значит, бабушка ничего не придумала.» | "…So Grandmother didn't make it up." | |
| DLG-FRAGI-004 | ИДА (sad) | «Ей тридцать лет говорили: обида, горе, показалось.» | "For thirty years they told her: it's bitterness, it's grief, you imagined it." | |
| DLG-FRAGI-005 | ИДА (guarded) | «Госпожа Вест… можно, лист побудет у меня до утра?» | "Miss West… may I keep the sheet until morning?" | |
| DLG-FRAGI-006 | КЛАРА (calm) | «Зачем?» | "Why?" | |
| DLG-FRAGI-007 | ИДА (sad) | «Побыть с дедом. Хоть одну ночь.» | "To be with my grandfather. Just for one night." | |
| DLG-FRAGI-008 | КЛАРА (calm) | «Хорошо. До утра. Копия у меня есть.» | "All right. Until morning. I have a copy." | `IT-BLUEPRINT-FRAG` уходит, `SNAP-BLUEPRINT` остаётся |
| DLG-FRAGI-009 | ИДА (neutral), кладёт лист под лампу | «Спасибо. Я положу его под лампу и не трону.» | "Thank you. I'll put it under the lamp and won't touch it." | слой `frag_on_ida_desk` |
| DLG-FRAGI-010 | КЛАРА (мысли, calm) | «Две метки — и её калька рядом. Пусть побудут вместе.» | "Two marks — and her tracing beside them. Let them keep each other company." | без предчувствия «Ночи 2» |
| DLG-SUPPER2-001 | галерея, Марта с колокольчиком · МАРТА (neutral) | «Ужин, госпожа Вест! Второй раз звать не стану.» | "Supper, Miss West! I won't call twice." | `martha_gal_bell` |
| DLG-SUPPER2-002 | МАРТА (neutral) | «И барышню Иду позовите — опять над бумагами просидит.» | "And call Miss Ida too — she'll sit over those papers again otherwise." | |
| DLG-SUPPER2-003 | КЛАРА (мысли, thoughtful) | «Привратник, сарай, архив. А "Полночь" всё ждёт. После ужина кабинет опустеет.» | "The Doorman, the boathouse, the archive. And Midnight is still waiting. After supper the study will be empty." | → «Конец зоны 7»; мост к зоне 8 |

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g24 | `G-24` | Привратник | The Doorman |
| goal.g24.where | Л, Н | Привратник — в мастерской; лоток вернулся | The Doorman — in the workshop; the tray is back |
| goal.g24.hard | С | Что держит привратник? | What is the Doorman holding? |
| goal.g25 | `G-25` | Лодочный сарай | The boathouse |
| goal.g25.where | Л, Н | Лодочный сарай — в конце мостков, у озера | The boathouse — at the end of the jetty, by the lake |
| goal.g25.hard | С | Что Тарн держал в сарае? | What did Tarn keep in the boathouse? |
| goal.s20 | `S-20` | Сарай: где было пальто | The boathouse: where the coat was |
| goal.s20.where | Л, Н | Где было пальто — угол у двери сарая | Where the coat was — the corner by the boathouse door |
| goal.s20.hard | С | Где пальто провело ночь? | Where did the coat spend the night? |
| goal.g26 | `G-26` | Люк в галерее | The hatch in the gallery |
| goal.g26.where | Л, Н | Люк в потолке галереи — нужен шест | The hatch in the gallery ceiling — I need the pole |
| goal.g26.hard | С | Что под крышей? | What is under the roof? |
| goal.g27 | `G-27` | Архив | The archive |
| goal.g27.where | Л, Н | Архив — в мансарде, сундук с патентами | The archive — in the attic, the chest of patents |
| goal.g27.hard | С | Что в патенте 1901 года? | What does the 1901 patent say? |
| goal.g28 | `G-28` | Ида | Ida |
| goal.g28.where | Л, Н | Ида — у себя в комнате | Ida — in her room |
| goal.g28.hard | С | Показать Иде патент | Show Ida the patent |

---

## 10. «Почему», ошибки, реакции, подсказки

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-WORK-04 | `WORK-04`, Н и С | «Между осями — сумма зубцов. От барабана по цепочке каждое колесо одно.» | "Between axles — the sum of the teeth. From the drum along the chain, each wheel is the only one." | |
| LOGIC-WORK-04-E | `WORK-04`, Л | «У каждой оси своё число зубцов — и колесо под него одно.» | "Each axle has its number of teeth — and only one wheel fits it." | |
| LOGIC-PIER-02 | `PIER-02` | «Противовес должен весить столько же, сколько шест.» | "The counterweight must weigh as much as the pole." | |
| LOGIC-PIER-03 | `PIER-03` | «Пальто провело ночь под крышей, сухим. К воде никто не выходил.» | "The coat spent the night under a roof, dry. No one went out to the water." | |
| LOGIC-PIER-04 | `PIER-04` | «По подписи Тарна — к концу мостков. Там мелко, и вёсла все на месте.» | "Following Tarn's route — to the end of the jetty. It's shallow there, and every oar is in place." | |
| LOGIC-ARCH-02 | `ARCH-02` | «Патент на "Совиные часы" один — и номер его на каждом изделии.» | "There is one Owl Clock patent — and its number is on every piece." | |
| LOGIC-ARCH-03 | `ARCH-03` | «По наколам листы легли один в один: чертили двое, а вторую метку стёрли.» | "By the pinholes the sheets lie exactly: two drew it, and the second mark was erased." | |
| LOGIC-ARCH-04 | `ARCH-04` | «Сгорела настоящая копия. В папке — та, где сумму переправили.» | "The real copy burned. The folder holds the one with the altered sum." | |
| LOGIC-ARCH-05 | `ARCH-05`, Л и Н | «На старом снимке у двери ручка и скважина. Сейчас их нет — снаружи дверь не открыть.» | "In the old photograph the door has a handle and a keyhole. Now they're gone — the door can't be opened from outside." | v0.2.1 |
| LOGIC-ARCH-05-H | `ARCH-05`, С | «Всё, что уже есть на снимке {photo_year_late}, изменилось раньше. Позже изменилась только дверь.» | "Everything already in the {photo_year_late} photograph changed earlier. After that, only the door changed." | v0.2.1 |

### 10.2. Реакции на ошибку (`FB-*`)

Л — реплики ниже. Н и С — поведение вещи, пауза 3 → 6 → 10 с или «уверенность». Счётчика нет.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-WORK04-E | Л, передача встала | «Здесь колесо не цепляет.» | "This wheel doesn't mesh." | видно где |
| FB-WORK04-N | Н, С, «Завести» неверно | «Не крутится.» | "It won't turn." | + пауза |
| FB-PIER02-E | Л, стрелка показывает разницу | «Не хватает. Стрелка показывает сколько.» | "Not enough. The needle shows how much." | или «Лишнее…» (`-E2`) |
| FB-PIER02-E2 | Л, перевес | «Лишнее. Стрелка показывает сколько.» | "Too much. The needle shows how much." | |
| FB-PIER02-LIGHT | Н, легче | «Шест упал на стопор. Противовес легче.» | "The pole drops onto the stop. The counterweight is lighter." | + пауза |
| FB-PIER03-GUESS | Н, С, 5 пустых касаний подряд (решение 70) | «Так я ничего не найду. Сначала посмотрю, потом трону.» | "I won't find anything this way. Look first, then touch." | + пауза 3 → 6 → 10 с |
| FB-PIER02-HEAVY | Н, тяжелее | «Шест не идёт. Противовес тяжелее.» | "The pole won't move. The counterweight is heavier." | + пауза |
| FB-PIER02-N | С, любая ошибка | «Шест не идёт.» | "The pole won't move." | + пауза |
| FB-ARCH01-N | не тот предмет | «Не достать. Нужно что-то длинное — с крюком.» | "I can't reach. I need something long — with a hook." | + 3 с |
| FB-ARCH02-E | Л, неверное колесо | «Это колесо не щёлкнуло.» | "That wheel didn't click." | |
| FB-ARCH02-N | Н, С | «Сундук не открылся.» | "The chest stays shut." | + пауза |
| FB-ARCH03-N | Н, С | «Отверстия не на наколах. Не сходится.» | "The holes aren't on the pinholes. It doesn't line up." | + пауза |
| FB-ARCH04-N | «сравнить», неверная отметка | «Здесь одинаково.» | "This part is the same." | − уверенность |
| FB-ARCH05-OLD | `ARCH-05`, С: «Ответить» на отличии, которое есть и на позднем снимке | «На снимке {photo_year_late} уже так. Это старше.» | "It's already like this in the {photo_year_late} photograph. That's older." | + пауза; v0.2.1 |
| FB-ARCH05-SAME | `ARCH-05`, С: «Ответить» там, где отличий нет | «Здесь всё как на снимках.» | "Here everything matches the photographs." | + пауза; v0.2.1 |

### 10.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-WORK04-1 | clean · smile | «Привратник поднял руку — как перед гостьей. Приятно. Хотя ключ он подал бы любому, кто умеет считать.» | "The Doorman raised his hand — as if for a lady guest. How pleasant. Though he'd hand the key to anyone who can add." |
| REACT-WORK04-2 | story · thoughtful | «Ключ от сарая отдан автомату. Тарн не хотел, чтобы туда ходили без него?» | "The boathouse key, entrusted to an automaton. Didn't Tarn want anyone going there without him?" |
| REACT-WORK04-3 | after_errors · calm | «Колёса не спорят — спорила я. Цепочку надо читать с начала.» | "The wheels didn't argue — I did. A chain is read from the start." |
| REACT-PIER02-1 | clean · smile | «Шест сошёл плавно, как по нотам. Отец бы сказал: баланс сведён. Он, правда, сводил его быстрее.» | "The pole came down smoothly, right on cue. Father would say: the balance is struck. Though he struck it faster." |
| REACT-PIER02-2 | story · thoughtful | «Длинный шест с крюком. Куда Тарн им дотягивался?» | "A long pole with a hook. What did Tarn reach with it?" |
| REACT-PIER02-3 | after_errors · calm | «Грузы туда, грузы обратно. Шест терпеливее меня.» | "Weights on, weights off. The pole is more patient than I am." |
| REACT-PIER03-1 | clean · thoughtful | «Крюк, ворсинки, круг от шляпы. Пальто ночевало здесь.» | "The hook, the fibres, the hat's circle. The coat spent the night here." |
| REACT-PIER03-2 | story · thoughtful | «Сухим оно было не от чуда. Кто-то его сюда принёс — и вынес утром?» | "It stayed dry by no miracle. Someone brought it here — and carried it out in the morning?" |
| REACT-PIER03-3 | after_errors · calm | «Я обшарила полсарая. Хорошо, что сыщики не платят за пыль.» | "I searched half the shed. Lucky detectives don't pay for dust." |
| REACT-PIER04-1 | clean · calm | «Мелко у мостков. Вёсла на месте.» | "Shallow by the jetty. The oars are in place." |
| REACT-PIER04-2 | story · thoughtful | «Ни одной лодки не брали. Значит, по воде отсюда никто не уходил.» | "Not one boat was taken. So no one left here by water." |
| REACT-PIER04-3 | after_errors · smile | «Я трижды сбилась у сваи. Моряка из меня не выйдет.» | "I lost my way at the pile three times. I'll never make a sailor." |
| REACT-ARCH02-1 | clean · calm | «Пять цифр — и крышка поднялась.» | "Five digits — and the lid lifts." |
| REACT-ARCH02-2 | story · thoughtful | «Номер на каждой вещи в доме. Патент, которым он гордился, — или прятал?» | "That number on everything in the house. A patent he was proud of — or one he hid behind?" |
| REACT-ARCH02-3 | after_errors · calm | «Заводской номер — не патент. Запомню.» | "A serial number isn't a patent. I'll remember." |
| REACT-ARCH03-1 | clean · smile | «Наколы на наколах — с первого раза. Почти с первого.» | "Pinholes on pinholes — at the first go. Nearly the first." |
| REACT-ARCH03-2 | story · thoughtful | «Метку соскоблили. Тарн сам — или по его просьбе?» | "The mark was scraped off. By Tarn himself — or at his request?" |
| REACT-ARCH03-3 | after_errors · calm | «Я крутила лист, а надо было смотреть на наколы. Сначала смотреть, Клара.» | "I kept turning the sheet when I should have looked at the pinholes. Look first, Clara." |
| REACT-ARCH04-1 | clean · thoughtful | «Две копии, одна сгорела. Сравнила.» | "Two copies, one burned. Compared." |
| REACT-ARCH04-2 | story · thoughtful | «Счета правили годами. Кто держал их в руках?» | "The accounts were altered for years. Who had them in hand?" |
| REACT-ARCH04-3 | after_errors · calm | «Цифры похожи, как близнецы. Отец бы заметил сразу. Я — со второго раза.» | "The figures look alike as twins. Father would have seen it at once. I saw it the second time." |
| REACT-ARCH05-1 | clean · surprised | «Ни ручки, ни скважины. А на снимке — были.» | "No handle, no keyhole. Yet in the photograph — there were." |
| REACT-ARCH05-2 | story · thoughtful | «"Хозяин туда никого не пускает". А кто тогда запирает изнутри?» | "'The master lets no one up there.' Then who locks it from inside?" |
| REACT-ARCH05-3 | after_errors · calm | «Плющ, клумба, окна — всё менялось. А важна одна дверь.» | "Ivy, flower bed, windows — everything changed. Only the door matters." |

v0.2.1: `REACT-ARCH05-2` цитирует Марту из зоны 1 (`DLG-INTRO-018`). `-3` возможна только на С (ошибки есть только там).

`REACT-ARCH04-3` — третье упоминание отца в зоне (с `REACT-PIER02-1` — в другой локации). Самолюбования в ней нет. Если директор сочтёт, что отца много, — заменить на «Цифры похожи, как близнецы. Сравнивать — медленно».

### 10.4. Подсказки «Мысли» (только навигация)

Тексты одни для Л и Н; на С кнопки нет. Без значений, порядка и способа; без «здесь» и «рядом».

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-WORK04-A1 | `G-24` | «Привратник в мастерской. Лоток вернулся.» | "The Doorman in the workshop. The tray is back." | |
| HINT-NAV-WORK04-P1 | точно | «Чертёж привода на стене. На полях — правило.» | "The drive drawing on the wall. There's a rule in the margin." | |
| HINT-NAV-PIER02-A1 | `G-25`, область | «Шест висит в сарае.» | "The pole hangs in the boathouse." | |
| HINT-NAV-PIER02-P1 | точно | «На балке вырезано, сколько он весит.» | "The beam says how much it weighs." | |
| HINT-NAV-PIER03-A1 | `S-20` | «В сарае ночевало пальто?» | "Did the coat spend the night in the boathouse?" | |
| HINT-NAV-PIER03-P1 | точно | «Угол у двери и калитка к воде.» | "The corner by the door, and the water gate." | |
| HINT-NAV-ARCH01-A1 | `G-26` | «Люк в потолке галереи.» | "The hatch in the gallery ceiling." | |
| HINT-NAV-ARCH01-M-POLE | нет шеста | «Нужен длинный шест с крюком.» | "I need a long pole with a hook." | |
| HINT-NAV-ARCH02-A1 | `G-27` | «Сундук в архиве.» | "The chest in the archive." | |
| HINT-NAV-ARCH02-P1 | точно | «Номер патента — на изделиях фабрики.» | "The patent number is on the factory's pieces." | |
| HINT-NAV-ARCH02-M-PLATE | нет `CL-PATENT-NO` | «Табличка на "Полночи" или в часах холла.» | "The plate on Midnight, or in the hall clock." | |
| HINT-NAV-ARCH03-A1 | `ARCH-03` | «Окно в скате крыши.» | "The window in the roof slope." | |
| HINT-NAV-ARCH03-P1 | точно | «Фрагмент и патент — на просвет.» | "The fragment and the patent — against the light." | |
| HINT-NAV-G28-A1 | `G-28` | «Ида у себя.» | "Ida is in her room." | |
| HINT-NAV-END7-M-SHED | `PIER-03` не решена | «В сарае я ещё не всё осмотрела.» | "I haven't finished looking round the boathouse." | условие конца зоны |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.anchor_key | сумка | Ключ с якорем | Anchor key | |
| item.anchor_key.desc | осмотр | Железный ключ, на кольце — маленький якорь. Из руки привратника. | An iron key with a small anchor on its ring. From the Doorman's hand. | |
| item.hook_pole | сумка | Шест с крюком | Hooked pole | |
| item.hook_pole.desc | осмотр | Длинный шест с железным крюком. С тали в лодочном сарае. | A long pole with an iron hook. From the hoist in the boathouse. | |
| room.shed | подпись, карта | Лодочный сарай | Boathouse | |
| room.archive | подпись, карта | Архив | Archive | |
| vp.VP-SHED-1 | точка | Лодочный сарай | Boathouse | |
| vp.VP-ARCH-1 | точка | Архив в мансарде | The attic archive | |
| exit.to_shed | переход | В сарай | Into the boathouse | |
| exit.to_pier | переход | На мостки | Out onto the jetty | |
| exit.to_archive | переход | Наверх, в архив | Up to the archive | |
| exit.to_gallery_down | переход | Вниз, в галерею | Down to the gallery | |
| end.zone.LOC-SHED | «Не осмотрено:» | лодочный сарай | the boathouse | |
| end.zone.LOC-ARCH | то же | архив | the archive | |
| slice.07.title | заголовок зоны | До ужина: привратник, сарай, архив | Before supper: the Doorman, the boathouse, the archive | |
| pz.title.PZ-WORK-04 | экран | Привратник | The Doorman | |
| pz.title.PZ-PIER-02 | экран | Подъёмник | The hoist | |
| pz.title.PZ-PIER-03 | экран | Где ночевало пальто | Where the coat spent the night | |
| pz.title.PZ-PIER-04 | экран | Карта глубин | The depth chart | |
| pz.title.PZ-ARCH-01 | экран | Люк в потолке | The hatch in the ceiling | QA r1: заголовок экрана люка (spec 3: «Люк в потолке») |
| pz.title.PZ-ARCH-02 | экран | Сундук с патентами | The chest of patents | |
| pz.title.PZ-ARCH-03 | экран | Патент на просвет | The patent against the light | |
| pz.title.PZ-ARCH-04 | экран | Счета в печке | Invoices in the stove | |
| pz.title.PZ-ARCH-05 | экран | Дверь башни | The tower door | v0.2.1 |
| cu.open.PZ-WORK-04 | кнопка | Собрать привод | Assemble the drive | |
| cu.open.PZ-PIER-02 | то же | Заняться талью | Work the hoist | |
| cu.open.PZ-PIER-03 | то же | Осмотреть угол | Search the corner | |
| cu.open.PZ-PIER-04 | то же | Изучить карту | Study the chart | |
| cu.open.PZ-ARCH-02 | то же | Крутить колёса | Turn the wheels | |
| cu.open.PZ-ARCH-03 | то же | Положить на просвет | Lay it against the light | |
| cu.open.PZ-ARCH-04 | то же | Собрать клочки | Piece the scraps together | |
| cu.open.PZ-ARCH-05 | то же | Сравнить со снимком | Compare with the photograph | |
| cu.open.PZ-ARCH-05.hard | то же, С | Сравнить со снимками | Compare with the photographs | v0.2.1 |
| pz.arch05.task | `ARCH-05`, Л и Н, над картинками | Найдите, что изменилось | Find what has changed | v0.2.1; рядом счётчик {n}/{m} |
| pz.arch05.task.hard | `ARCH-05`, С | Что у башни изменилось позже всего? | What changed at the tower most recently? | v0.2.1 |
| pz.arch05.answer | `ARCH-05`, С, кнопка | Ответить | Answer | v0.2.1 |
| pz.work04.wind | кнопка | Завести | Wind | |
| pz.pier02.release | кнопка | Отпустить | Release | |
| pz.arch02.open | кнопка | Открыть | Open | |
| pz.arch03.check | кнопка | Сверить | Compare | как `IDA-03` |
| pz.arch04.compare | режим | Сравнить | Compare | |
| pz.pier04.mark | кнопка | Поставить метку | Place a marker | |
| topic.felix.papers | тема | Бумаги | The papers | |
| topic.felix.shed | тема | Ключ от сарая | The boathouse key | |
| topic.felix.archive | тема | Мансарда | The attic | |
| UI-END7-01 | заголовок | Конец зоны 7 | End of zone 7 | |
| UI-END7-02 | подзаголовок | День второй, вечер — следующая зона | Day two, evening — next zone | |
| UI-END7-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` — `stats_total` |
| UI-END7-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END7-05 | бонусы остались | Остались необязательные загадки. Идти ужинать? | Some optional puzzles are left. Go to supper? | |
| UI-END7-06 | кнопка | Ужинать | Go to supper | |
| UI-END7-07 | кнопка | Остаться | Stay | |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Замечание |
|---|---|---|
| `WORK-04` | правило — записка на полях (`doc.work.drive_note`); числа — чертёж; на С низ — опись Иды на её столе | ✓ решение по цепочке от барабана одно (spec 6.11) |
| `PIER-02` | вес шеста — на балке; насечки — на грузах; на С груз без насечек — опись в сундуке (`doc.shed.inventory.unmarked`) | ✓ суммы подмножеств различны |
| `PIER-03` | всё видно в углу; на С 8-я цель — примятая сеть вместо масла | ✓; см. 0.1 п. 2 |
| `PIER-04` | маршрут — подпись на карте (на С 2 шага — в описи) | ✓ шаги с номерами свай, без порядковых слов |
| `ARCH-01` | кольцо на 3,5 м, шест в сумке | ✓ |
| `ARCH-02` | две таблички (Ф-IV-2), «Патент №» подписан, заводской — иначе | ✓ |
| `ARCH-03` | наколы видны; отверстия во фрагменте видны | ✓ |
| `ARCH-04` | клочки и папка рядом | ✓ |
| `ARCH-05` | v0.2.1: снимок(ки) в коробке, «от фонтана» на обороте; дверь башни на ALLEY-1 без ручки и скважины (зона 1) | ✓ на С: годы двух снимков — values |

Сюжет:
- никто не называет Феликса виновным, ходы, смазку, 23:30; «масло» не звучит;
- фраза Феликса об архиве — честная зацепка, без вывода Клары;
- сцена с фрагментом — без предчувствия;
- «соавтор» не звучит; «чертили двое» — да;
- окно архива — на север (библия v7.0, лок. 23); v0.2.1: снимок башни сравнивается у фонтана, «ходы» не звучат — только «запирают изнутри».

---

## 13. Вопросы левел-дизайнеру (spec v0.1 не менял)

1. **`HINT-NAV-WORK04-M-CARDS` и `-M-INV` (8.3) стоят на «сложном»**, а на С подсказок нет (правило). Предлагаю: на С опора — реплики `DLG-WORK-125` («низ оторван») и `DLG-SHED-023` («у этого насечек нет»), а `-M-*` убрать. Если нужна навигация на Н — там низ чертежа целый, груза без насечек нет, ключи не нужны.
2. **Цель `PIER-03` С «дверная петля, свежее масло»** → «сеть у крюка примята» (0.1 п. 2). Прошу заменить в 6.3 и в 11.2 п. 7.
3. **Темы Феликса**: `FELIXSTUDY.papers / .shed / .archive`. Тему `.archive` открывать после вида люка на галерее (`DLG-GAL-HATCH-*`) или сразу — на ваше решение.
4. **(Снят в spec v0.2: ключи `invoice_no`, `sum_true`, `sum_altered` есть, «Гримма» на счёте нет.)**
5a. **(Снят в spec v0.2.)** Реплика Феликса о ключе от сарая переписана: в зоне 1 он о мастерской не говорил.
5. **`DLG-HALL-Z7-MECH`** — дверца часов холла открыта с зоны 2; если там уже есть реплика осмотра механизма, моя идёт как `-Z7`-вариант.
6. **Новые ID:**
   - `DLG-Z7-004`, `DLG-FELS-*`, `DLG-STUDY-Z7-PLATE(-E)`, `DLG-HALL-Z7-MECH(-B)`, `DLG-PIER-Z7-001`, `DLG-GAL-Z7-HATCH`;
   - `DLG-WORK-123-E`, `DLG-SHED-023/024/035–038/042`, `DLG-ARCH-052`;
   - `FB-PIER02-*`, `LOGIC-PIER-04`, `LOGIC-ARCH-05`, `HINT-NAV-END7-M-SHED`;
   - строки `map.route.*`, `plate.*`, `doc.arch.*`, `doc.shed.*`.
7. **`exit.to_gallery_down`** — проверить конфликт с ключом `exit.to_gallery` (зона 6).

---

## 14. Запрещённые слова — проверка сборки, зона 7 (расширение `slice-06-texts.md` 14)

### 14.1. Фамилия Иды

С зоны 7 (всё после `EV-IDA-CONF`) правила 13.1–13.2 зоны 5 для **новых** строк не действуют. Старые строки зон 1–6 проверяются как раньше.

### 14.2. Новые запреты (зона 7, до акта V)

Регулярные выражения — Python `re`, `IGNORECASE | UNICODE`. Область — игровые строки зоны 7 (RU/EN), включая документы, карточки, подсказки, реакции.

| # | RU | EN | Что ловит |
|---|---|---|---|
| 1 | `смаз\w*` · `масл\w*` | `grease\w*` · `oil\w*` · `lubric\w*` | смазка до акта V. Исключение: нет |
| 2 | `\bход(ы|ов|ами|ах)?\b` в значении «потайной» — ловить `потайн\w*\s+ход\w*`, `ход\w*\s+в\s+стен\w*` | `secret\s+passage\w*` · `passage\w*\s+in\s+the\s+wall\w*` | ходы до акта V |
| 3 | `23[:.]30` | `23[:.]30` · `11[:.]30\s*p\.?m` | время возвращения Феликса |
| 4 | `Феликс\w*\|Ром\w*` в одной строке с `виноват\w*\|украл\w*\|сжёг\|сжег\|подделал\w*` | `Felix\|Rom` с `guilty\|stole\|burn(ed\|t)\|forged` | обвинение до акта V |
| 5 | `Гримм\w*` | `Grimm\w*` | в зоне 7 запрещено везде (v0.2) |
| 6 | `соавтор\w*` | `co-?author\w*` | только ID карточки `CL-COAUTHOR` (не текст) |

### 14.3. Ложные срабатывания

- `Ром` — фамилия Феликса: «Господин Ром» в `DLG-Z7-002` — допустимо (правило 4 требует пары).
- «ходу», «на ходу», «выход» — не потайные ходы; правило 2 ловит только сочетания.
- «масл» внутри других слов («смасливать») в текстах нет.

### 14.4. Что сейчас в текстах зоны 7 (проверено вручную)

- «масло», «смазка» — **нет** (цель С заменена, 0.1 п. 2).
- «Гримм» — нет (v0.2).
- «соавтор» — нет; `card.cl_coauthor` — «Лист чертили двое».
- «23:30», «ходы» — нет.
