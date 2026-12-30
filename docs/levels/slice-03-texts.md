# Зона 3 «Вечер дня 1: библиотека, галерея, Юлиан» — тексты RU/EN

Статус: **v1.2 (11.12.2026), сценарист.** v1.2 — тексты вместо заглушек каркаса: `DLG-JULDOOR-001/B/C` (раздел 3), описания предметов, места, план второго этажа, переходы (13.1а), подписи экранов загадок `pz3.*` и профили `sil.*` (13.1б); вопросы 20–23 раздела 15. v1.1 — правки по spec v0.3, 16.2: `fact.felix.name` (новая строка), новый смысл `FB-LIB01-E1` на Л, цифры `GAL-01` в 14, год рождения Вероники в release (15 п. 3); вопросы 5, 18, 19 раздела 15 закрыты. v1.0 — Работа по `docs/levels/slice-03-spec.md` **v0.2**: портрет Тарна на северной стене галереи, Юлиан на скамье под средним окном фасада, `DLG-WORKDOOR-*` сняты, вместо них `DLG-GGATE-100`. Механика, ID узлов и значения — spec. Если ID здесь и в spec разойдутся, ID берётся из spec, а текст отсюда. Новые ID, которых в spec нет, перечислены в разделе 15.
Опоры: библия **v6.6** (4, 4.1, 5, 6.1–6.5, 7.4, 9, 13.1, 13.8, 13.9), `docs/story/dialogue-style.md`, `slice-02-texts.md` v2.1 (формат, словарь 0.2).

## 0. Правила файла

- Формат — как в `slice-02-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`. RU в «ёлочках», EN в "прямых"; внутри RU цитата в "прямых", внутри EN — в 'одинарных'. Символа `|` в текстах нет. Строки интерфейса и документы: `Ключ | Где | RU | EN | Заметка`, без кавычек, перевод строки — `\n`.
- **Числа.** Значения загадок и документов (ярлыки, суммы, коды, даты книги выдачи, годы на табличках, дата холста Тарна) в текст не вписаны. Это подстановки `{param}` из `values` (ключи — в «Заметке»). Сюжетные числа («шесть», «в семь», «половина первого», 00:30) пишутся словами или временем, как в зонах 1–2 (`dialogue-style.md` 2).
- **Голос Клары.** Наблюдение плюс вопрос; самолюбование не чаще одной реплики из пяти на локацию и всегда с поправкой; версии — «карандашом». В зоне 3 Клара не говорит «Тарна увели», «Феликс», «подлог»: только «к половине первого кабинет был пуст».
- **Правило знания.** Реплика зависит от состояния (что в сумке, что решено), а не от порядка. Клара не называет мастерскую «дверью» до `DOC-PATH-002`, доктора — по имени, пока не прозвучало «Кто наверху?», Иду — по имени, пока Марта её не назвала.
- **Подсказки** (раздел 12) — только навигация: **Л** — сразу; **Н** — по таймеру после нажатия (фразы ожидания — библия 8); **С** — подсказок нет. Тексты одни для Л и Н; на С цели блокнота без адреса (`*.hard`).
- Пометки: [ТЕСТ], {param}, [LOC-IMG] — как в зоне 2.

### 0.1. Ответы на вопросы ЛД (spec 14.1) — коротко; канон — библия v6.6

| # | Вопрос | Решение |
|---|---|---|
| 1 | Тетрадь долгов | **Да.** Юлиан — картёжник с кодексом: «карточный долг — долг чести», поэтому честно считает, кому должен. Последняя запись — оправдание для себя: «Дядю не застал: кабинет открыт, кресло пустое, чай холодный. Взял сам. Верну всё». Текст — 7.7 |
| 2 | Почему расписка в сейфе | **Не тронул нарочно:** «Долг есть долг. Я вор, а не жулик — это разные вещи» (`DLG-JCONF-013`, новый ID). Расписка «не замечена под шкатулкой» не годится: тогда он вор случайно-честный, а нам нужен характер |
| 3 | Доктор у больного | **Да.** Уехал на своей машине после обеда, к ужину вернётся. Ворота открыты с 08:55, лента ночи не меняется. Тема Марты — «Кто наверху?» (Клара могла не знать, что в доме доктор) |
| 4 | Ида за дверью | **Одна реплика голосом** + две мысли Клары. Первое знакомство без лица, без фактов |
| 5 | Таблички | **Сняты Тарном 7 октября**, записка на крышке (7.3). Обманки на С — Элиза и Матиас; причина («портретов он так и не заказал») **не пишется в ящике** (выдала бы обманки), а звучит после решения мыслью Клары `DLG-GAL-005-H` вопросом |
| 6 | Имена предков | Библия 4.1: Бенедикт, Гертруда, Леопольд, Доротея, Конрад, Луиза, Генрих, Клементина Тарн (EN: Benedict, Gertrude, Leopold, Dorothea, Conrad, Louisa, Heinrich, Clementine). Годы — как в spec [ТЕСТ]. Обманки: Элиза 1868–1920, Матиас 1867–1912 |
| 7 | `DOC-PATH-002` | **Устраивает, но с причиной по делу:** «Идите туда утром, при дневном свете. Главное там видно только на просвет» (световой стол `WORK-05`, во флигеле нет электричества). Текст — 7.8 |
| 8 | Признание | Пределы spec приняты. Добавлены строка о расписке (`JCONF-013`) и ответ Юлиана на С (`JCONF-014-H`): «Так я и думал! О нём я не врал. Только о себе». Последняя мысль — «Он сказал правду. Но, кажется, не всю» |
| 9 | Год рождения Вероники | **В галерее**, решено до росписи: дата холста портрета Тарна (1893 [ТЕСТ], Тарну 32) и закреплённая табличка «Аврелий Тарн. Писан в год, когда родилась дочь». Альбом без года (как нарисован). Библия 7.4 исправлена: «только в `MUS-02`» означало «не на снимке», конфликта больше нет. Вопрос ЛД — 15 п. 3 |
| 10 | Феликс о планах | **Ложь смягчена:** «Брал по просьбе хозяина, для кровельщика. В тот же день отдал ему в руки». Гладко, непроверяемо (Тарна нет), опровергается в акте V (`BOIL-04`). Иначе Феликс подставлялся бы раньше Юлиана и доктора |
| 11 | Ужин | `DLG-SUP-011` — Марта накрыла хозяйское место. Кто за столом — зона 4 |
| 12 | Словарь | 0.2 |

### 0.2. Словарь зоны 3 (дополнение к `slice-02-texts.md` 0.2)

| Вещь | RU | EN | Не писать |
|---|---|---|---|
| бумажка с номером на корешке | ярлык | label | «шифр», «индекс» |
| книга учёта выдачи | книга выдачи | loan book | «формуляр», «журнал» |
| деревяшка на месте взятой книги | заместитель | stand-in | «закладка», "placeholder" |
| закрытая нижняя часть шкафа | шкафчик | lower cupboard | «тумба», «ящик» |
| книга, которая наклоняется | книга-рычаг (в репликах — «книга не вынимается — наклоняется») | the lever book | «кнопка» |
| карточка из часов | карточка с прорезями (лицевая), оборот карточки | the punched card; the back of the card | «трафарет» в репликах |
| тетради в шкафчике | тетради «Хроники мастерской» | the Workshop Chronicle notebooks | «журналы» |
| тома с чёрными профилями | тома с профилями | the silhouette volumes | «силуэты» без «томов» в первой строке |
| латунная планка над томами | планка | brass bar | «стопор» (стопор — у буфета) |
| латунные таблички портретов | таблички | nameplates | «бирки» |
| дата в углу холста | дата холста | the date on the canvas | «подпись» |
| табло бильярдной | табло | scoreboard | «счёты» |
| проволока с бусинами | струна | string (of beads) | "wire" (wire — провод звонка) |
| лунка стола | луза; «челюсти лузы» | pocket; the jaws of the pocket | — |
| сейфовая коробка | денежная шкатулка | cash box | просто «шкатулка» (шкатулка — `LIV-02`) |
| долговая бумага | расписка | IOU | «вексель» |
| книжка Юлиана | тетрадь долгов | debt book | — |
| футляр | футляр скрипки | violin case | "case" без "violin" (case — дело, чемодан) |
| игрушка Юлиана | металлофон | metallophone | «ксилофон» |
| стойка | стойка для киёв; барабан из колец | cue rack; the drum of rings | — |
| знаки повтора / вольты | знаки повтора; скобки «1.» и «2.» | repeat signs; the '1.' and '2.' brackets | «вольта» в репликах |

### 0.3. Голоса новых говорящих (дополнение к `dialogue-style.md` 3)

| Кто | Ритм | Слова | Эмоция | Чего не делает |
|---|---|---|---|---|
| **Юлиан** | быстро, с подколкой, фраза обрывается смешком | картёжное: «блеф», «ставка», «партия», «ваш ход»; о Тарне — «дядя» | бравада, под ней страх и стыд | не говорит о Феликсе, шкафе, запахе; не плачет — злится |
| **Ида** (голос) | коротко, вежливо, на одном дыхании | «простите», «пожалуйста» | настороженность | ничего о себе |

EN: Юлиан — лёгкий разговорный ("Oh, come off it", "your move"), без сленга; Ида — сухо-вежливый.

---

## 1. Вход и вечер (`EV-ZONE3-ENTER`, `EV-EVENING-1`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-EVE-001 | `EV-EVENING-1`, часы холла бьют (мелодия LL-3) · КЛАРА (мысли, thoughtful) | «Часы в холле бьют шесть. День ушёл быстрее, чем дело.» | "The hall clock strikes six. The day has gone faster than the case." | сюжетный час; values `EV-EVENING-1.all.clock` = 18:00 и в release |
| DLG-EVE-002 | первый подъём по лестнице · КЛАРА (мысли, calm) | «Наверху комнаты гостей. Вероника разрешила смотреть — смотреть, а не хозяйничать.» | "The guest rooms are upstairs. Veronica said I may look — look, not make myself at home." | |

---

## 2. Библиотека (VP-LIB-1)

Все — КЛАРА (мысли), при первом осмотре; повтор — долгим нажатием.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIB-001 | первый вход · calm | «Библиотека. На каждом шкафу номер, на каждом корешке ярлык. Тарн пронумеровал даже книги.» | "The library. A number on every bookcase, a label on every spine. Tarn has numbered even his books." | |
| DLG-LIB-002 | книга выдачи, первый осмотр · thoughtful | «Книга выдачи: что взяли, кто и когда. Вернул — галочка. Мой отец завёл бы такую же.» | "The loan book: what was taken, by whom and when. Returned — a tick. My father would have kept one just like it." | затем `DLG-GLASS-002` |
| DLG-GLASS-002 | книга выдачи, сразу после `LIB-002`, один раз за игру · calm | «Без очков эту строчку не разобрать. Стекло у них сильное.» | "I can't make this line out without my glasses. Strong lenses, these." | библия 13.5 (RU утв.) |
| DLG-LIB-003 | правила в рамке · smile | «Правила Тарна. Взял книгу — поставь на её место заместитель. Узнаю его.» | "Tarn's rules. Take a book — put a stand-in in its place. That's him all over." | документ 7.1 |
| DLG-LIB-004 | первый экран полки, все уровни · calm | «На ярлыке три числа: шкаф, полка, номер книги.» | "Three numbers on each label: bookcase, shelf, book." | описание мира (spec 13.1) |
| DLG-LIB-009 | первый экран полки, после `LIB-004` · calm | «И штамп библиотеки на каждом корешке: раскрытая книга и два листка. Своё Тарн метит.» | "And the library stamp on every spine: an open book and two leaves. Tarn marks what's his." | семя `BOIL-04` |
| DLG-LIB-010 | первый взгляд на верхние полки · calm | «Лестница на колёсиках — до самого потолка. До верхних полок Тарн добирался сам.» | "A ladder on wheels, right up to the ceiling. Tarn reached the top shelves himself." | |
| DLG-LIB-008 | пюпитр со справочником · smile | «Справочник телеграфа: коды, тарифы, сокращения. Скучнее чтения не придумать.» | "A telegraph directory: codes, tariffs, abbreviations. I can't imagine duller reading." | семя улики 6 (акт IV); в блокнот не идёт |
| DLG-LIB-005 | полка «Усадьба»: Л — сразу при открытии полки; Н, С — по касанию пустого места → `S-11` · thoughtful | «Здесь стояла книга. Вокруг пыль, а на её месте чисто.» | "A book stood here. Dust all round, and a clean patch where it was." | |
| DLG-LIB-006 | заместитель, Н и С · calm | «Деревянный заместитель: "в переплётной". Этот том отдан по правилам.» | "A wooden stand-in: 'at the binder's'. This one went by the rules." | надпись — 7.1 |
| DLG-LIB-007 | том на столе выдачи, С · calm | «А этот том никуда не делся: лежит раскрытый на столе. Чертёж флюгера.» | "And this one hasn't gone anywhere: it lies open on the desk. A drawing of a weathervane." | ярлык тома виден на крупном плане |
| DLG-LIB-011 | карточка из часов на экране полки, Л и Н, один раз · thoughtful | «На обороте карточки — крошечные циферблаты с одной стрелкой. Совсем как окошки часов в холле.» | "On the back of the card, tiny clock faces with a single hand. Just like the little windows on the hall clock." | на С не звучит |
| DLG-LIB-020 | дверца шкафчика шкафа 11 до `LIB-04` · thoughtful | «У дверцы шкафчика нет скважины. Как же её открывают?» | "The cupboard door has no keyhole. So how does it open?" | на других шкафчиках — `DLG-LIB-021` |
| DLG-LIB-021 | дверца любого другого шкафчика · calm | «Заперто изнутри. Тарн ничего не держит просто так.» | "Locked from the inside. Tarn keeps nothing just for the sake of it." | новый ID; одна строка, без круга |
| DLG-LIB-012 | `LIB-04` верно: книга-рычаг наклонилась · surprised | «Книга не вынимается — наклоняется. Внизу что-то щёлкнуло.» | "The book won't come out — it tilts. Something clicked below." | перед `REACT-LIB04-*` |
| DLG-LIB-013 | шкафчик шкафа 11 открыт, первый взгляд · thoughtful | «Наверху тонкие тетради со знаками на корешках. Внизу — тома с чёрными профилями, а над ними латунная планка.» | "Thin notebooks above, with signs down their spines. Below, volumes with black profiles, and a brass bar across them." | |
| DLG-LIB-015 | тома до `LIB-02` · calm | «Планка держит тома крепко. Не поддаётся — значит, не время.» | "The bar holds the volumes fast. It won't give — so it isn't time yet." | |
| DLG-LIB-017 | `LIB-02` верно, планка отщёлкнулась (после `REACT-LIB02-*`) · surprised | «Планка над профилями отщёлкнулась. На изнанке гравировка: "Сначала — старшие".» | "The bar over the profiles has sprung free. Engraved on its underside: 'Eldest first.'" | источник порядка `LIB-03` (15 п. 1); надпись — `lib.bar.inscription` |
| DLG-LIB-016 | тома после `LIB-02`, без `CL-GAL-DATES` · thoughtful | «Профили на корешках. Кто эти люди и кто из них старше? Наверняка где-то в доме есть их лица.» | "Profiles on the spines. Who are these people, and who is the eldest? Their faces must be somewhere in the house." | догадка «наверняка» (правило знания) |
| DLG-LIB-018 | ниша, F2 взято · surprised | «Второе перо. И снова записка — его рукой.» | "The second feather. And another note — in his hand." | → `DOC-PATH-002` (7.8) |
| DLG-LIB-019 | после чтения `DOC-PATH-002` · calm | «Мастерская — утром, раз Тарн просит. Знаки её двери у меня.» | "The workshop, then — in the morning, as Tarn asks. I have the signs for its door." | только после `DOC-PATH-002` (spec 11.3 п. 16) |
| DLG-LIB-030 | после `LIB-01` (после `REACT-LIB01-*`) · thoughtful | «"Ф.Р." — Феликс Ром? Пишу карандашом. Зачем секретарю планы дома?» | "'F.R.' — Felix Rom? In pencil. Why would a secretary want plans of the house?" | вопрос, без вывода; открывает `FELIX.plans`, `Q-FR` |
| FB-LIB04-E1 | `LIB-04`, Л: неверная книга | «Не та книга: не совпадает {part}.» | "Wrong book: {part} doesn't match." | `{part}` = `lib.part.case` / `.shelf` / `.book` (13.1) — первое несовпавшее число |
| FB-LIB04-N1 | Н, С: неверная книга, по кругу | «Обычная книга.» | "Just a book." | + пауза |
| FB-LIB04-N2 | по кругу | «Просто книга. На место её.» | "Only a book. Back it goes." | |
| FB-LIB04-N3 | по кругу | «Не она.» | "Not this one." | |

---

## 3. Галерея (VP-GAL-1)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-GAL-001 | первый вход → `S-12` · thoughtful | «Портреты в два ряда. А под каждым пустая рамка — для таблички.» | "Portraits in two rows. And under each, an empty frame — for a nameplate." | |
| DLG-GAL-002 | ящик на скамье → `DOC-GAL-LID` · thoughtful | «Таблички не упали — их сняли и сложили в ящик. На крышке рука Тарна.» | "The nameplates didn't fall — someone took them down and boxed them. Tarn's hand on the lid." | |
| DLG-GAL-003 | портрет Тарна (северная стена) · smile | «Тарн молодым. Волосы ещё тёмные, а взгляд тот же, насмешливый, — как на снимке в кабинете.» | "Tarn as a young man. His hair still dark, but the same amused look as in the photo in his study." | v0.2: северная стена |
| DLG-GAL-004 | табличка под портретом Тарна, сразу после `GAL-003` → снимок `SNAP-GAL-TARN` (сам, все уровни) · calm | «Его табличка на месте: "Писан в год, когда родилась дочь". Год — в углу холста.» | "His nameplate is still in place: 'Painted in the year his daughter was born.' The year is in the corner of the canvas." | новый ID; источник `MUS-02` (15 п. 3) |
| DLG-GAL-003-AUTO | `GAL-01` решена, портрет Тарна не осматривали — снимок `SNAP-GAL-TARN` приходит сам (решение 99) · thoughtful | «Портрет Тарна на северной стене — пусть будет в блокноте, на всякий случай.» | "Tarn's portrait on the north wall — into my notebook with it, just in case." | решение 99: источник `MUS-02` (зона 8); год — только на холсте |
| DLG-GAL-006 | `GAL-01` решена, второе дно ящика · surprised | «Под вторым дном — эмалевая пластинка. Три знака, точки, цвета, стрелки. Как рамка камина.» | "Under a false bottom, an enamel plate. Three signs, dots, colours, arrows. Like the fireplace frame." | новый ID; → `CL-SIGNS-2`, страница «Знаки», строки 5–7 |
| DLG-GAL-005-H | С, после `GAL-006`: две таблички остались в лотке · thoughtful | «Две таблички остались без рамок: Элиза и Матиас Тарн. Таблички есть, портретов нет. Не заказал — или не смог?» | "Two nameplates left with no frame: Eliza and Matthias Tarn. Nameplates, but no portraits. He never ordered them — or couldn't bring himself to?" | новый ID; причина обманок — только после решения |
| DLG-CUCKOO-001 | часы-кукушка → `Q-CUCKOO` · thoughtful | «Часы-кукушка. Две гири на шнурах, а третий крюк пуст. Стоят.» | "A cuckoo clock. Two weights on their cords, the third hook empty. Stopped." | |
| DLG-HATCH-001 | люк над портретом Тарна → `Q-HATCH` · calm | «В потолке люк — на чердак, надо думать. Рукой не достать.» | "A hatch in the ceiling — to the attic, I'd imagine. Out of reach." | |
| DLG-DOCDOOR-001 | дверь гостевой доктора, a (до темы «Кто наверху?») · calm | «Стучу — тишина. Хозяина нет дома?» | "I knock — silence. Nobody in?" | |
| DLG-DOCDOOR-001B | b | «За дверью ни звука. И под дверью темно.» | "Not a sound behind the door. Dark underneath it, too." | |
| DLG-DOCDOOR-001C | c | «Постучу позже. Чья бы это ни была комната.» | "I'll knock later. Whoever's room this is." | |
| DLG-DOCDOOR-002 | любое касание после темы «Кто наверху?», заменяет a–c · calm | «Комната доктора. Марта сказала: он у больного в деревне, к ужину вернётся.» | "The doctor's room. Martha said he's with a patient in the village and will be back for supper." | копия знания (spec 7.3) |
| DLG-IDADOOR-001 | дверь гостевой Иды, первое касание · ГОЛОС ЗА ДВЕРЬЮ (Ида, guarded) | «Простите, я работаю. Позже, пожалуйста.» | "I'm sorry, I'm working. Later, please." | `ui.speaker.voice_door`; портрет в рамке — по spec 7.2 |
| DLG-IDADOOR-002 | повторное касание, b · КЛАРА (мысли, thoughtful) | «Голос молодой. И настороженный — будто ждали совсем другого стука.» | "A young voice. And a wary one — as if expecting a very different knock." | |
| DLG-IDADOOR-003 | c · КЛАРА (мысли, calm) | «Не буду мешать. Пока.» | "I won't disturb her. For now." | |
| DLG-NURSDOOR-001 | дверь детской, a → `Q-NURSERY` · thoughtful | «Заперто. На ручке пыль — сюда годами никто не входил.» | "Locked. Dust on the handle — nobody has been in for years." | |
| DLG-NURSDOOR-001B | b | «Ключа в скважине нет. И следов на пыли тоже.» | "No key in the lock. And no marks in the dust." | |
| DLG-NURSDOOR-001C | c | «Эта дверь ждёт не сегодня. Запомню её.» | "This door isn't waiting for today. I'll remember it." | |
| DLG-JULDOOR-001 | дверь Юлиана (ЮЗ), до П22, a; Юлиан на скамье у среднего окна · КЛАРА (мысли, calm) | «Заперто. А Юлиан тасует колоду в двух шагах и даже не поднимает головы.» | "Locked. And Julian sits shuffling his deck two steps away, without so much as looking up." | v1.2; ID из данных (`viewpoints.yaml`), в spec 9 нет (15 п. 20) |
| DLG-JULDOOR-001B | b · КЛАРА (мысли, thoughtful) | «Ключ, надо думать, у него в кармане. Просто так он его не отдаст.» | "The key's in his pocket, I'd imagine. He won't hand it over for nothing." | догадка «надо думать» (правило знания) |
| DLG-JULDOOR-001C | c · КЛАРА (мысли, calm) | «Ломать двери в чужом доме я не стану. Сначала нужен повод спросить.» | "I'm not breaking down doors in someone else's house. First I need a reason to ask." | навигация к П22 без спойлера: повод — расписка из сейфа |
| FB-GAL01-E1 | `GAL-01`, Л: дата холста вне жизни | «Эта пара не сходится по годам: в год холста кого-то из них ещё не было — или уже нет.» | "This pair doesn't fit the years: when the canvas was painted, one of them wasn't born yet — or was already gone." | |
| FB-GAL01-E2 | Л: мужчина и женщина в паре перепутаны | «Пара верная, а таблички поменялись местами.» | "The right pair, but the nameplates have swapped places." | |
| FB-GAL01-E3 | Л: годы подходят, возраст лица нет | «Годы подходят, а лицо — нет: на холсте человек другого возраста.» | "The years fit, the face doesn't: the person on the canvas is a different age." | |
| FB-GAL01-N1 | Н, С: таблички выпали | «Таблички выпали. Что-то не сходится.» | "The nameplates have dropped out. Something doesn't fit." | + пауза |

---

## 4. Юлиан

### 4.1. Галерея: разговор (`GALJUL`, с `EV-EVENING-1` до П22)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-JULT-001 | вступление, первое касание · ЮЛИАН (smile) | «А, страховая. Наверху тоже ищете? Под коврами смотрели?» | "Ah, the insurance lady. Searching upstairs too? Tried under the rugs?" | |
| DLG-JULT-002 | вступление повторно · ЮЛИАН (smile) | «Опять вы. Ваш ход, госпожа Вест.» | "You again. Your move, Miss West." | новый ID |
| DLG-JULT-010 | JULIAN.uncle · КЛАРА (calm) | «Вы не тревожитесь за дядю?» | "Aren't you worried about your uncle?" | |
| DLG-JULT-011 | JULIAN.uncle · ЮЛИАН (smile) | «Дядя всегда возвращается. Сто раз уходил на рассвете к озеру — и сто раз приходил к чаю.» | "Uncle always comes back. A hundred times he's gone down to the lake at dawn — and a hundred times he's been back for tea." | библия 7.4: по утрам на мостках |
| DLG-JULT-012 | JULIAN.uncle · ЮЛИАН (upset) | «Вернётся. Должен вернуться… Я бы на это поставил. Последнее бы поставил.» | "He'll be back. He has to… I'd bet on it. I'd bet my last crown." | бравада ломается |
| DLG-JULT-020 | JULIAN.evening · КЛАРА (calm) | «Что вы делали вчера вечером?» | "What did you do yesterday evening?" | |
| DLG-JULT-021 | JULIAN.evening · ЮЛИАН (smile) | «Играл. Сам с собой — единственный партнёр, который не просит в долг. А потом лёг. Рано, представьте.» | "Played. Against myself — the only partner who never asks for a loan. Then went to bed. Early, if you can believe it." | ложь (библия 6.5); `fact.julian.evening` — фраза «играл… лёг рано» |
| DLG-JULT-022 | JULIAN.evening · КЛАРА (мысли, thoughtful) | «"Рано". Сказано слишком легко. Карандашом.» | "'Early.' Said far too lightly. Pencil." | |
| DLG-JULT-030 | JULIAN.board (после первого взгляда на табло) · ЮЛИАН (smile) | «Табло видели? Дядина игрушка. Сам собирал, сам и считал.» | "Seen the scoreboard? Uncle's toy. He built it himself, and kept the score himself." | вместо «старше меня» (15 п. 9) |
| DLG-JULT-031 | JULIAN.board · ЮЛИАН (guarded) | «Только партию мою не трогайте. Я её ещё доиграю.» | "Just don't touch my game. I'll finish it yet." | |
| DLG-JULT-090 | прощание · ЮЛИАН (smile) | «Колода ждёт. Ваш ход, госпожа Вест, — где-нибудь в другом месте.» | "The deck's waiting. Your move, Miss West — somewhere else." | |

### 4.2. П22: расписка (`JULIAN.iou` «!», `IT-IOU` в сумке)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-P22-001 | КЛАРА (calm) | «Это из сейфа вашего дяди. Ваша расписка.» | "This was in your uncle's safe. Your IOU." | |
| DLG-P22-002 | ЮЛИАН (smile) | «Моя. Я должен дяде — весь дом знает. Тоже мне тайна.» | "Mine. I owe my uncle money — the whole house knows. Some secret." | |
| DLG-P22-003 | КЛАРА (calm) | «А денежная шкатулка в сейфе пуста.» | "And the cash box in the safe is empty." | |
| DLG-P22-004 | ЮЛИАН (angry) | «И вы сразу ко мне? Вы что же, обвиняете меня?» | "So you come straight to me? Are you accusing me?" | |
| DLG-P22-005 | КЛАРА (calm) | «Я ничего не утверждаю. Я проверяю.» | "I'm not claiming anything. I'm checking." | |
| DLG-P22-006 | ЮЛИАН (angry), бросает ключ на скамью → `IT-JUL-KEY`, под экраном уходит вниз | «Проверяйте! Вот ключ от моей комнаты. Ищите — сколько влезет.» | "Check away! Here's the key to my room. Search all you like." | |
| DLG-P22-007 | после ухода · КЛАРА (мысли, thoughtful) | «Отдал ключ не глядя. Блефует — или ему правда нечего прятать?» | "Handed over the key without a second look. Bluffing — or has he really nothing to hide?" | вопрос, без вывода |

### 4.3. Комната Юлиана (VP-JUL-1) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-JULR-001 | первый вход · calm | «Ноты, карты, пепел — и неубранная постель. Здесь хотя бы спали.» | "Sheet music, cards, ash — and an unmade bed. Somebody slept here, at least." | |
| DLG-JULR-002 | футляр скрипки · thoughtful | «Футляр скрипки — на замке с колёсиками. Скрипку так не запирают.» | "A violin case — with a wheel lock. Nobody locks up a violin like that." | |
| DLG-JULR-003 | ноты на пюпитре → `SNAP-JUL-SCORE` · smile | «Ноты. Часть тактов обведена, рядом пиковая масть. Картёжник — даже в нотах.» | "Sheet music. Some bars circled, a spade drawn beside them. A card player — even in his music." | |
| DLG-JULR-006 | ноты, второй взгляд (цветные точки) → `Q-METAL` · thoughtful | «Над нотами ещё и цветные точки. Жёлтая, зелёная… Это для чего-то другого.» | "Coloured dots above the notes as well. Yellow, green… That's for something else." | новый ID (бонус `JUL-02`) |
| DLG-JULR-004 | стол → `DOC-JUL-IOUS` · thoughtful | «На столе требования: клуб, портной, "верните к пятнице". Все свежие.» | "Demands on the desk: a club, a tailor, 'repay by Friday'. All recent." | не «расписки» (15 п. 6) |
| DLG-JULR-005 | металлофон · calm | «Детский металлофон. Цветные пластинки, молоточки разной формы. Игрушку из детства так не берегут — а он бережёт.» | "A child's metallophone. Coloured bars, hammers of different shapes. People don't keep childhood toys this carefully — but he does." | |
| DLG-JULR-009 | `JUL-01` решена, футляр открыт · surprised | «Футляр открыт — а скрипки нет. Зато есть кое-что другое.» | "The case is open — and there's no violin. Something else instead." | новый ID; → «Взять» пачку и тетрадь |
| DLG-JULR-007 | пачка в ленте · thoughtful | «Пачка в банковской ленте. На ленте печать — сова в круге, как на шкатулке в сейфе.» | "A bundle in a bank band. On the band, a seal — an owl in a circle, like the one on the box in the safe." | |
| DLG-JULR-008 | после чтения `DOC-JUL-DEBTS` · thoughtful | «Половина первого. Кресло пустое, чай холодный. Значит, Тарна в кабинете уже не было?» | "Half past midnight. Empty chair, cold tea. So Tarn was already gone from his study?" | только после `DOC-JUL-DEBTS` |

### 4.4. Бильярдная: признание (`BILJUL`, `JULIAN.money` «!», после `JUL-01`)

Порядок: 001, 002, 003, 004, 005, 006, 013, 007, 008, 009, 010, [С: 011-H, 014-H], 012.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BIL-008 | вход в бильярдную после П22, Юлиан у стола · КЛАРА (мысли, thoughtful) | «Юлиан снова у стола. Теперь мне есть что ему сказать.» | "Julian is back at the table. And now I have something to say to him." | звучит, когда у Клары `IT-MONEY`; до этого — `DLG-BIL-008B` |
| DLG-BIL-008B | вход после П22, денег ещё нет · КЛАРА (мысли, calm) | «Юлиан у стола. Делает вид, что меня нет. Пусть пока.» | "Julian's at the table. Pretending I'm not here. Let him, for now." | новый ID |
| DLG-JCONF-001 | КЛАРА (calm) | «Это лежало в вашем футляре. Лента с печатью вашего дяди.» | "This was in your violin case. A band with your uncle's seal." | |
| DLG-JCONF-002 | ЮЛИАН (upset) | «…Да. Взял я. Можете не продолжать.» | "…Yes. I took it. You needn't go on." | |
| DLG-JCONF-003 | ЮЛИАН (upset) | «В половине первого. Кабинет был открыт — и пуст.» | "At half past midnight. The study was open — and empty." | `fact.julian.0030` |
| DLG-JCONF-004 | ЮЛИАН (upset) | «Кресло пустое, чай холодный. Я решил, дядя лёг у себя в нише.» | "Empty chair, cold tea. I thought uncle had gone to bed in his alcove." | |
| DLG-JCONF-005 | КЛАРА (calm) | «Постель в нише не тронута.» | "The alcove bed hasn't been slept in." | `CL-BED` (зона 2) |
| DLG-JCONF-006 | ЮЛИАН (guarded) | «Я туда не заглядывал. Взял — и вон.» | "I didn't look in there. Took it and got out." | |
| DLG-JCONF-013 | ЮЛИАН (guarded) | «А расписку не тронул. Долг есть долг. Я вор, а не жулик — это разные вещи.» | "I left the IOU where it was. A debt's a debt. I'm a thief, not a cheat — there's a difference." | новый ID (14.1 п. 2) |
| DLG-JCONF-007 | ЮЛИАН (upset) | «Дверь за мной хлопнула. Замок там английский — защёлкивается сам.» | "The door slammed behind me. It's a latch lock — it locks itself." | `fact.julian.slam`; новый для игрока факт |
| DLG-JCONF-008 | КЛАРА (мысли, thoughtful) | «Вот почему утром кабинет был заперт.» | "So that's why the study was locked in the morning." | |
| DLG-JCONF-009 | ЮЛИАН (angry) | «Я молчал, потому что я вор. А не потому, что сделал что-то с дядей. Слышите?» | "I kept quiet because I'm a thief. Not because I did anything to my uncle. Do you hear?" | |
| DLG-JCONF-010 | ЮЛИАН (upset) | «Я верну. Всё верну, до кроны.» | "I'll pay it back. Every crown." | |
| DLG-JCONF-011-H | только С · КЛАРА (calm) | «А утром вы говорили, что дядя лёг пораньше.» | "And this morning you said your uncle turned in early." | версия с доски `CASE-01` |
| DLG-JCONF-014-H | только С · ЮЛИАН (upset) | «Так я и думал! О нём я не врал. Только о себе.» | "That's what I thought! I wasn't lying about him. Only about me." | новый ID |
| DLG-JCONF-012 | конец сцены · КЛАРА (мысли, thoughtful) | «Он сказал правду. Но, кажется, не всю.» | "He told the truth. But not, I think, all of it." | без предмета подозрения |
| DLG-JULB-001 | после признания, по кругу, a · ЮЛИАН (guarded) | «Оставьте меня с моей партией.» | "Leave me to my game." | |
| DLG-JULB-001B | b · ЮЛИАН (upset) | «Я всё сказал, госпожа Вест. Деньги верну.» | "I've said my piece, Miss West. I'll return the money." | |
| DLG-JULB-001C | c · ЮЛИАН (smile), себе под нос | «Ещё партию, Юлиан? Ещё партию…» | "Another frame, Julian? Another frame…" | эхо `LIFE-027` |

---

## 5. Бильярдная и кабинет — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BIL-001 | первый вход (после `EV-EVENING-1`) · thoughtful | «Бильярдная без хозяина. Партия брошена на середине — шары так и лежат.» | "The billiard room, and nobody in it. A game abandoned halfway — the balls still where they lay." | |
| DLG-BIL-002 | стол → `DOC-BIL-NOTE`, `SNAP-BIL-TABLE` · smile | «Шары с номерами и записка Юлиана: партию не трогать. Не трону. Посчитаю.» | "Numbered balls and a note from Julian: don't touch the game. I won't. I'll count." | |
| DLG-BIL-003 | табло → `S-09`, `SNAP-BIL-BOARD`, `DOC-BIL-RULES` · thoughtful | «Табло: струны с бусинами, без подписей. И табличка с правилами игры.» | "A scoreboard: strings of beads, no labels. And a board with the rules of the game." | без числа струн (values) |
| DLG-BIL-004 | С: второй ракурс стола · surprised | «С этого конца видны номера, которых с того не видно.» | "From this end I can see numbers that don't show from the other." | |
| DLG-BIL-009 | С: шар в челюстях лузы, первый взгляд · thoughtful | «Один шар застрял в челюстях лузы. Не упал — но и на сукне не лежит.» | "One ball's stuck in the jaws of the pocket. Not down — but not on the cloth either." | новый ID; правило — на табличке |
| DLG-BIL-005-E | Л: табло, стол и правила осмотрены · thoughtful | «Если всё это счёт, на табло очков больше, чем бывает за целую партию.» | "If this is all score, there are more points on the board than a whole game can give." | верно на всех значениях: сумма струн > 120 |
| DLG-BIL-006 | стойка до `BIL-01` → `Q-RACK` · thoughtful | «Стойка для киёв, внизу барабан из колец с номерами. Не для красоты он тут.» | "A cue rack with a drum of numbered rings at its base. That isn't there for decoration." | |
| DLG-BIL-010 | после `BIL-01`, Л и Н · thoughtful | «Числа до ста, одно за другим. Как деления на диске сейфа.» | "Numbers under a hundred, one after another. Like the marks on a safe dial." | без «четыре»: на Л чисел три (15 п. 8) |
| DLG-STUDY-100 | сейф без `CL-SAFE-CODE` · calm | «Сейф Тарна. Без кода и пробовать нечего.» | "Tarn's safe. No point trying without the code." | вместо зонного `STUDY-014` |
| DLG-STUDY-101 | сейф с `CL-SAFE-CODE`, первый показ экрана · thoughtful | «Числа у меня есть. А на табличке под диском стрелки — куда крутить.» | "I have the numbers. And the plate under the dial has arrows — which way to turn." | |
| DLG-STUDY-102 | сейф открыт, после чтения расписки · thoughtful | «Денежная шкатулка пуста. А под ней расписка — Юлиана.» | "The cash box is empty. And under it, an IOU — Julian's." | |
| DLG-STUDY-103 | сейф потом · calm | «Сейф открыт и пуст. Расписка у меня.» | "The safe's open and empty. I have the IOU." | новый ID |

---

## 6. Кухня, Феликс, калитка, ужин

### 6.1. Марта — кухня, новые темы (все необязательны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-200 | MARTHA.upstairs «Кто наверху?» (сразу) · КЛАРА (calm) | «Марта, а кто сейчас наверху, в комнатах гостей?» | "Martha, who's upstairs now, in the guest rooms?" | тема вместо «Где доктор?» (15 п. 5) |
| DLG-KIT-201 | MARTHA.upstairs · МАРТА (neutral) | «Барышня Ида у себя, пишет свой каталог. А доктор после обеда уехал в деревню, к больному. К ужину обещал быть.» | "Miss Ida's in her room, writing her catalogue. The doctor drove off to the village after lunch, to a patient. He promised to be back for supper." | `fact.doctor.away` — вторая фраза |
| DLG-KIT-202 | MARTHA.upstairs · МАРТА (neutral) | «Комната его — в галерее, в углу, у портретов.» | "His room's off the gallery, in the corner by the portraits." | копия: `DOCDOOR-002` |
| DLG-KIT-210 | MARTHA.pantry (после касания двери кладовой) · МАРТА (neutral) | «Кладовая? Заперта, заперта. Недосуг мне сейчас — тесто.» | "The pantry? Locked, yes. I've no time for it now — the dough." | |
| DLG-KIT-211 | MARTHA.pantry · МАРТА (neutral) | «К ужину открою. Не раньше.» | "I'll open it for supper. Not before." | граница зоны |
| DLG-KIT-220 | MARTHA.nursery (после `DLG-NURSDOOR-001`) · КЛАРА (calm) | «Наверху запертая комната, на ручке пыль. Чья она?» | "There's a locked room upstairs, dust on the handle. Whose is it?" | |
| DLG-KIT-221 | MARTHA.nursery · МАРТА (upset) | «Детская это. Сколько лет уж не открывали… Ключа я в руках не держала. Хозяин знает, где он.» | "That's the nursery. Not opened in years… I've never had the key in my hand. The master knows where it is." | |
| DLG-KIT-230 | MARTHA.julian (после П22) · КЛАРА (calm) | «Юлиан часто просит у дяди денег?» | "Does Julian often ask his uncle for money?" | |
| DLG-KIT-231 | MARTHA.julian · МАРТА (upset) | «Опять деньги? Ох, мальчик… С восьми лет у нас рос, хозяин ему вместо отца. А всё карты эти, будь они неладны.» | "Money again? Oh, that boy… He's grown up here since he was eight; the master's been a father to him. It's those wretched cards." | библия 4 |
| DLG-KIT-240 | MARTHA.supper · МАРТА (neutral) | «Ужин в семь, как всегда. Хоть бы и без хозяина — порядок есть порядок.» | "Supper's at seven, as always. Master or no master — order is order." | сюжетный час (15 п. 10) |

### 6.2. Феликс — через дверь (`FELIX.plans`, после `LIB-01`, необязательна; `carry: true`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-FELIX-100 | КЛАРА (calm) | «Господин Ром, вы брали в библиотеке "Строительные планы усадьбы"?» | "Mr Rom, did you borrow 'Building Plans of the Estate' from the library?" | обращение — как `DLG-CORR-020` зоны 2; полное имя — `fact.felix.name` |
| DLG-FELIX-101 | ФЕЛИКС (smile), голос за приоткрытой дверью | «Брал, по просьбе хозяина, — для кровельщика. И в тот же день отдал ему в руки. Куда он их дел, боюсь, не знаю.» | "I did, at the master's request — for the roofer. And handed them back to him that same day. Where he put them, I fear I couldn't say." | ложь (библия 13.9); `fact.felix.plans` |
| DLG-FELIX-102 | КЛАРА (мысли, thoughtful) | «Отдал хозяину в руки — а галочки в книге нет. И спросить не у кого. Карандашом.» | "Handed back to the master — yet no tick in the book. And nobody to ask. Pencil." | |

### 6.3. Калитка в сад (зона 1, граница) — v0.2

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-GGATE-100 | калитка в сад после `DOC-PATH-002`, заменяет прежние реплики калитки · КЛАРА (мысли, calm) | «Мастерская Тарна — где-то за садом. Он просил идти утром, при дневном свете. Подожду до утра.» | "Tarn's workshop is somewhere beyond the garden. He asked me to go in the morning, by daylight. I'll wait till morning." | до `DOC-PATH-002` — прежние реплики калитки (spec 9.6); «за садом» — по spec v0.2 |

### 6.4. Колокольчик и конец зоны

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-SUP-001 | `EV-SUPPER-BELL`: звук колокольчика из холла | — | — | без текста; подпись звука — `sfx.supper_bell` (13.1) |
| DLG-SUP-002 | сразу после звука · КЛАРА (мысли, calm) | «Колокольчик внизу. Семь часов — Марта зовёт к ужину.» | "A bell downstairs. Seven o'clock — Martha's calling us to supper." | где бы ни была Клара |
| DLG-SUP-010 | холл, касание Марты · МАРТА (neutral) | «Ужин на столе, госпожа Вест. Остынет — не прощу.» | "Supper's on the table, Miss West. Let it go cold and I'll not forgive you." | |
| DLG-SUP-011 | МАРТА (upset) | «Хозяйское место я тоже накрыла. Рука не поднялась убрать.» | "I've laid the master's place too. I couldn't bring myself to clear it." | тон зоны 4 |
| DLG-SUP-012 | КЛАРА (calm) | «Иду. Посмотрим, кто сегодня сядет за стол.» | "Coming. Let's see who sits down at the table tonight." | → `EV-ZONE3-END` |

---

## 7. Документы и надписи (класс B — текстовым слоем; [LOC-IMG] — локализованная картинка)

Каждый документ — в просмотрщике (≥ 18 sp), без таймера; «Дальше» — когда игрок готов, затем плашка `hud.added_notebook`.

### 7.1. Библиотека

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.lib.rules.title | правила в рамке | Правила библиотеки | Library rules | |
| doc.lib.rules | текст | 1. Ярлык книги: шкаф, полка, номер.\n2. Взял книгу — поставь на её место заместитель и запиши в книгу выдачи.\n3. Вернул — поставь в книге выдачи галочку.\n4. Книга в переплётной — на её месте заместитель с пометкой.\nА. Т. | 1. A book's label: bookcase, shelf, number.\n2. Take a book — put a stand-in in its place and enter it in the loan book.\n3. Returned it — put a tick in the loan book.\n4. A book at the binder's — a stand-in with a note in its place.\nA. T. | галочка в книге — символ ✓, не слово |
| doc.lib.loanbook.title | книга выдачи, заголовок | Книга выдачи | Loan book | |
| doc.lib.loanbook.cols | шапка столбцов | Ярлык · Книга · Взята · Кто · Возврат | Label · Book · Taken · By · Returned | |
| doc.lib.loanbook.row | шаблон строки | {label} · {title} · {date} · {who} · {returned} | {label} · {title} · {date} · {who} · {returned} | всё из values `PZ-LIB-01.<lvl>.loan_entries`; `{returned}` = ✓ или пусто; `{who}` = `who.*` ниже; `{title}` = `loan.title.*` (15 п. 4) |
| who.FR | инициалы | Ф.Р. | F.R. | |
| who.AT | инициалы | А.Т. | A.T. | |
| who.VT | инициалы | В.Т. | V.T. | |
| who.JT | инициалы | Ю.Т. | J.T. | |
| who.SC | инициалы | С.К. | S.C. | |
| who.ML | инициалы | М.Л. | M.L. | Иды в книге нет |
| loan.title.plans | раздел «Усадьба», ответ | Строительные планы усадьбы | Building Plans of the Estate | ответная книга (`3.5.09` [ТЕСТ]) |
| loan.title.garden | «Усадьба», заместитель (Н, С) | Сад и оранжерея | The Garden and Orangery | |
| loan.title.vanes | «Усадьба», на столе (С) | Флюгеры и водостоки | Weathervanes and Gutters | А.Т., 12 окт., без галочки — ловушка |
| loan.title.lake | «Усадьба», декор | Озеро и берега | The Lake and Its Shores | |
| loan.title.clocks | декор | Башенные часы | Tower Clocks | |
| loan.title.stars | декор | Звёздный атлас | Star Atlas | |
| loan.title.springs | декор | Пружины и маятники | Springs and Pendulums | |
| loan.title.ledger | Ф.Р., возвращена (С) | Счетоводство для фабрик | Book-keeping for Manufacturers | |
| loan.title.patents | декор | Патентное право | Patent Law | |
| loan.title.violin | Ю.Т. | Этюды для скрипки | Studies for the Violin | |
| loan.title.cards | Ю.Т. | Карточные игры и их правила | Card Games and Their Rules | |
| loan.title.birds | С.К. | Птицы озёрного края | Birds of the Lake Country | |
| loan.title.house | М.Л. | Домоводство | Household Management | |
| loan.title.preserves | М.Л. | Варенья и соленья | Jams and Pickles | |
| loan.title.textile | В.Т. | Ткацкие станки | Looms | |
| loan.title.trade | В.Т. | Торговое право | Commercial Law | |
| loan.title.optics | А.Т. | Оптика | Optics | |
| loan.title.bells | А.Т. | Колокола и звонницы | Bells and Belfries | |
| loan.title.automata | А.Т. | Автоматы старых мастеров | Automata of the Old Masters | |
| loan.title.weather | А.Т. | Погода по приметам | Weather Lore | |
| doc.lib.standin | надпись на заместителе (Н, С) | В переплётной. А. Т. | At the binder's. A. T. | на ярлыке заместителя — номер тома (values) |
| doc.lib.standin.blank | заместитель в экране `LIB-01` («Какого тома нет?») | Нет тома: {n} | Missing volume: {n} | `{n}` — колёсики 00–99 |
| lib.section.estate | эмблема раздела (домик) — подпись в крупном плане | Усадьба | The Estate | [LOC-IMG] не нужен: эмблема — рисунок, подпись — слой |
| lib.chronicle.spine | корешок тетрадей | Хроника мастерской | Workshop Chronicle | только на экране шкафчика (слой) |
| lib.bar.inscription | изнанка планки, после `LIB-02` | Сначала — старшие. | Eldest first. | источник порядка `LIB-03` (15 п. 1) |
| lib.part.case | `{part}` для `FB-LIB04-E1` | шкаф | the bookcase | |
| lib.part.shelf | то же | полка | the shelf | |
| lib.part.book | то же | номер книги | the book number | |

Пиктограммы групп на обороте карточки (шкаф, полка, книга) — рисунки, без слов (класс A).

### 7.2. Галерея

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.gal.lid.title | крышка ящика | Записка на крышке | The note on the lid | |
| doc.gal.lid | Л, Н | Каждый — рядом с тем, с кем прожил жизнь.\nПортрет пишут с живого.\nА. Т. | Each beside the one they shared a life with.\nA portrait is painted from the living.\nA. T. | на Л ещё рисунок: стрелка от даты холста к годам (без слов) |
| doc.gal.lid.hard | С | Каждый — рядом с тем, с кем прожил жизнь.\nА. Т. | Each beside the one they shared a life with.\nA. T. | |
| gal.plaque | шаблон таблички | {name}\n{born}–{died} | {name}\n{born}–{died} | годы — values `PZ-GAL-01.all.ancestors`; [LOC-IMG]: слой на латуни |
| gal.name.AN1 | табличка | Бенедикт Тарн | Benedict Tarn | м |
| gal.name.AN2 | табличка | Гертруда Тарн | Gertrude Tarn | ж |
| gal.name.AN3 | табличка | Леопольд Тарн | Leopold Tarn | м |
| gal.name.AN4 | табличка | Доротея Тарн | Dorothea Tarn | ж |
| gal.name.AN5 | табличка | Конрад Тарн | Conrad Tarn | м |
| gal.name.AN6 | табличка | Луиза Тарн | Louisa Tarn | ж |
| gal.name.AN7 | табличка | Генрих Тарн | Heinrich Tarn | м |
| gal.name.AN8 | табличка | Клементина Тарн | Clementine Tarn | ж |
| gal.name.ELIZA | обманка С | Элиза Тарн | Eliza Tarn | ж; годы values `decoy_plaques` (1868–1920 [ТЕСТ]) |
| gal.name.MATTHIAS | обманка С | Матиас Тарн | Matthias Tarn | м; 1867–1912 [ТЕСТ] |
| gal.plaque.tarn | закреплённая табличка под портретом Тарна | Аврелий Тарн\nПисан в год, когда родилась дочь | Aurelius Tarn\nPainted in the year his daughter was born | [LOC-IMG] слой; лет на табличке нет; год — дата холста `{veronica_year}` (15 п. 3) |

Даты холстов — цифры в углу (класс A, слой по values).

### 7.3. Бильярдная

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.bil.rules.title | табличка у табло | Правила игры | Rules of the game | [LOC-IMG] слой |
| doc.bil.rules | текст | 1. Забитый шар приносит столько очков, сколько на нём номер.\n2. Шаров на столе — пятнадцать.\n3. Шар, застрявший в лузе, считается забитым.\n4. Очки ведут на табло: десятки — слева, единицы — справа. | 1. A pocketed ball scores as many points as the number on it.\n2. There are fifteen balls on the table.\n3. A ball stuck in a pocket counts as pocketed.\n4. Points are kept on the scoreboard: tens on the left, units on the right. | «пятнадцать» — правило игры, не значение загадки |
| doc.bil.note | записка Юлиана на борту | Партия не окончена. Не трогать! Ю. | Game not finished. Do not touch! J. | |

### 7.4. Расписка (`IT-IOU`, сейф)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.iou.title | заголовок | Расписка | IOU | |
| doc.iou | текст | Я, Юлиан Тарн, взял в долг у дяди, Аврелия Тарна, {iou_sum} крон и обязуюсь вернуть.\nСовиный Холм, июль.\nЮ. Тарн | I, Julian Tarn, have borrowed {iou_sum} crowns from my uncle, Aurelius Tarn, and undertake to repay them.\nOwl Hill, July.\nJ. Tarn | `{iou_sum}` — `PZ-STUDY-04.all.iou_sum` |

### 7.5. Требования на столе Юлиана (`DOC-JUL-IOUS`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.jul.ious.title | заголовок | Бумаги на столе Юлиана | Papers on Julian's desk | |
| doc.jul.ious | текст (три записки, разной рукой) | Клуб: напоминаем о долге за сентябрь. Просим погасить к пятнице.\n—\nПортной: счёт за смокинг всё ещё не оплачен.\n—\nЛомбард: срок выкупа заклада истекает в конце месяца. | The club: a reminder of your September debt. Kindly settle by Friday.\n—\nThe tailor: the bill for the dinner jacket remains unpaid.\n—\nThe pawnbroker: the redemption date for your pledge expires at the end of the month. | сумм нет — числа только в тетради (values) |

### 7.6. Черновик письма (`DOC-JUL-LETTER`, бонус `JUL-02`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.jul.letter.title | заголовок | Черновик письма Юлиана | Julian's draft letter | |
| doc.jul.letter | текст, без даты, зачёркивания | Дядя,\nпятый раз начинаю это письмо.\nСкрипку, что ты мне подарил, я заложил. Прости.\nПомоги в последний раз — и я брошу карты. Честно.\nТы сам говорил, когда сделал мне этот металлофон: «Музыка — да, карты — нет».\nЮ. | Uncle,\nthis is the fifth time I've started this letter.\nThe violin you gave me — I've pawned it. Forgive me.\nHelp me one last time and I'll give up cards. Honestly.\nYou said it yourself when you made me this metallophone: 'Music, yes. Cards, no.'\nJ. | «пятый» — не значение; строка эпилога — библия 4 |

### 7.7. Тетрадь долгов (`DOC-JUL-DEBTS`, футляр скрипки)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.jul.debts.title | заголовок | Тетрадь долгов Юлиана | Julian's debt book | |
| doc.jul.debts | последняя страница | Должен:\n— клубу, за сентябрь — {debt_club} кр.\n— портному — {debt_tailor} кр.\n— выкуп скрипки — {debt_pawn} кр.\n— дяде, по расписке — {iou_sum} кр.\n15 окт., 00:30. Дяде — ещё {money} кр., из сейфа.\nДядю не застал: кабинет открыт, кресло пустое, чай холодный. Взял сам. Верну всё.\nЮ. | I owe:\n— the club, for September — {debt_club} cr.\n— the tailor — {debt_tailor} cr.\n— to redeem the violin — {debt_pawn} cr.\n— uncle, by IOU — {iou_sum} cr.\n15 Oct., 00:30. Uncle — another {money} cr., from the safe.\nUncle wasn't there: study open, chair empty, tea cold. Took it myself. Will pay it all back.\nJ. | `{money}` — `PZ-JUL-01.all.money`; `{iou_sum}` — как в расписке; `{debt_*}` — новые ключи-декор `PZ-JUL-01.all.debts.*` (15 п. 7); → `CL-JULIAN-0030` |

### 7.8. Записка при пере F2 (`DOC-PATH-002`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.path002.title | заголовок | Записка при втором пере | The note with the second feather | |
| doc.path002 | текст (библия 13.1) | Перо второе.\nПуть шёл через мою семью, а дальше ведёт в мою мастерскую.\nЗнаки её двери вы уже нашли: те четыре, что стояли под Совой.\nИдите туда утром, при дневном свете. Главное там видно только на просвет.\nА. Т. | Feather two.\nThe path ran through my family; from here it leads to my workshop.\nYou have already found the signs for its door: the four that stood beneath the Owl.\nGo there in the morning, by daylight. What matters most there can only be seen against the light.\nA. T. | «вы» — дистанция письма; «на просвет» — задел `WORK-05`. Пометка переводчику: "against the light" = held up to the light |

---

## 8. Блокнот (`ui/strings.yaml`)

Правило карточек: заголовок — факт, а не вывод; до 8 слов. Поля карточки — как `slice-02-texts.md` 6.1.

### 8.1. Карточки, вопросы, факты «Люди», коды

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_shelf_no | `CL-SHELF-NO`, `LIB-04` | Оборот карточки — книга {shelf_label} | The back of the card: book {shelf_label} | `{shelf_label}` — `PZ-LIB-04.all.answer` |
| card.cl_workshop_signs | `CL-WORKSHOP-SIGNS`, `LIB-02` | Хроника мастерской: четыре знака под Совой | The Workshop Chronicle: four signs beneath the Owl | до `DOC-PATH-002` (15 п. 2) |
| card.cl_workshop_signs.door | то же, после `DOC-PATH-002` | Знаки двери мастерской | The signs for the workshop door | заголовок меняется |
| card.cl_plans_fr | `CL-PLANS-FR`, улика 4 | «Строительные планы» взял «Ф.Р.» в сентябре. Не вернул | 'Building Plans' taken by 'F.R.' in September. Not returned | месяц — сюжет; день — в документе (values) |
| card.cl_gal_dates | `CL-GAL-DATES`, `GAL-01` | Годы жизни восьми предков Тарна | Life dates of Tarn's eight forebears | открывает список 4.1 (имена + `{born}–{died}`) |
| card.cl_signs_2 | `CL-SIGNS-2`, `GAL-01` | Знаки пластинки: число, цвет, сторона | Signs on the plate: number, colour, direction | строки 5–7 страницы «Знаки» |
| card.cl_safe_code | `CL-SAFE-CODE`, `BIL-01` | Табло — не только счёт. Остальные струны: {safe_code} | The scoreboard isn't just a score. The other strings: {safe_code} | `{safe_code}` — `PZ-BIL-01.<lvl>.code`, через запятую |
| card.cl_safe_empty | `CL-SAFE-EMPTY`, `STUDY-04` | Денежная шкатулка в сейфе пуста | The cash box in the safe is empty | |
| card.cl_julian_0030 | `CL-JULIAN-0030`, тетрадь | 00:30: кабинет открыт и пуст, чай холодный | 00:30: study open and empty, tea cold | |
| card.cl_study_slam | `CL-STUDY-SLAM`, признание | Уходя, Юлиан захлопнул дверь кабинета | Leaving, Julian slammed the study door shut | |
| card.cl_marked_deck | `CL-MARKED-DECK`, `BIL-02` | В тайнике стойки — краплёная колода | A marked deck hidden in the cue rack | |
| q.cuckoo | `Q-CUCKOO` | Где третья гиря кукушки? | Where is the cuckoo clock's third weight? | |
| q.hatch | `Q-HATCH` | Люк в потолке галереи — чем достать? | The hatch in the gallery ceiling — how to reach it? | |
| q.nursery | `Q-NURSERY` | Запертая комната наверху | The locked room upstairs | после `KIT-221`: «Детская заперта» / "The nursery is locked" (`q.nursery.known`) |
| q.nursery.known | то же | Детская заперта много лет | The nursery has been locked for years | |
| q.rack | `Q-RACK` (бонус) | Барабан с номерами на стойке для киёв | The numbered drum on the cue rack | |
| q.metal | `Q-METAL` (бонус) | Цветные точки над нотами Юлиана | Coloured dots above Julian's music | |
| q.workshop | `Q-WORKSHOP`, после `DOC-PATH-002` | Мастерская Тарна — утром | Tarn's workshop — in the morning | |
| q.fr | `Q-FR`, после `LIB-01`, карандашом | «Ф.Р.» — Феликс Ром? Зачем ему планы? | 'F.R.' — Felix Rom? Why the plans? | |
| fact.julian.evening | «Люди → Юлиан», `JULT-021` | Говорит: вчера играл один и лёг рано (Юлиан) | Says: last night he played alone and went to bed early (Julian) | карандаш |
| fact.julian.iou | «Люди → Юлиан», `STUDY-04` | Должен дяде по расписке — она в сейфе | Owes his uncle by IOU — it's in the safe | |
| fact.julian.0030 | «Люди → Юлиан», признание | В 00:30 взял деньги из сейфа: кабинет открыт и пуст (Юлиан) | At 00:30 took money from the safe: study open and empty (Julian) | |
| fact.julian.slam | «Люди → Юлиан», признание | Уходя, захлопнул дверь кабинета: замок английский (Юлиан) | Leaving, slammed the study door: it's a latch lock (Julian) | |
| fact.felix.name | «Люди → Феликс», после `line.DLG-CORR-020`, `line.DLG-FELIX-023` или `line.DLG-INTRO-023` (что раньше) | Секретарь Тарна, господин Феликс Ром | Mr Tarn's secretary, Mr Felix Rom | v1.1, решение директора (spec v0.3 16.2 п. 1); опора `DLG-LIB-030`, `q.fr`, `DLG-FELIX-100` |
| fact.felix.plans | «Люди → Феликс», `FELIX-101` | Говорит: брал планы для кровельщика, в тот же день отдал хозяину (Феликс) | Says: took the plans for the roofer, gave them back to the master that day (Felix) | карандаш; `carry` → `CASE-02` |
| fact.felix.fr | «Люди → Феликс», после `LIB-01` | «Ф.Р.» в книге выдачи — он? | 'F.R.' in the loan book — him? | карандаш |
| fact.doctor.away | «Люди → доктор», `KIT-201` | После обеда уехал к больному в деревню, вернётся к ужину (Марта) | Drove to a patient in the village after lunch, back for supper (Martha) | |
| fact.ida.door | «Люди → Ида», `IDADOOR-001` | За дверью гостевой: «Я работаю. Позже» | Behind her door: 'I'm working. Later.' | |

### 8.2. Поля карточек

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| nb.clue.cl_shelf_no.where | `CL-SHELF-NO` | Библиотека, шкаф с книгой-рычагом | The library, the bookcase with the lever book | |
| nb.clue.cl_shelf_no.seen | | Стрелки на обороте карточки дали ярлык. Книга не вынимается — наклоняется и открывает шкафчик. | The hands on the back of the card gave a label. The book won't come out — it tilts and opens the cupboard. | |
| nb.clue.cl_shelf_no.thought | | Часы в холле были ключом к библиотеке дважды. | The hall clock was the key to the library twice over. | |
| nb.clue.cl_workshop_signs.where | `CL-WORKSHOP-SIGNS` | Библиотека, шкафчик, тетради «Хроники мастерской» | The library, the cupboard, the Workshop Chronicle notebooks | |
| nb.clue.cl_workshop_signs.seen | | Карточка с прорезями легла на один корешок: Сова — и под ней четыре знака подряд. | The punched card fitted one spine: the Owl — and four signs in a row beneath it. | значки знаков — рисунком |
| nb.clue.cl_workshop_signs.thought | | Четыре знака — что ими запирают? | Four signs — what do they lock? | после `DOC-PATH-002` → `.thought2` |
| nb.clue.cl_workshop_signs.thought2 | | Тарн написал: это знаки двери его мастерской. | Tarn wrote it: these are the signs for his workshop door. | |
| nb.clue.cl_plans_fr.where | `CL-PLANS-FR` | Библиотека, раздел «Усадьба»; книга выдачи | The library, 'The Estate' section; the loan book | |
| nb.clue.cl_plans_fr.seen | | На полке пустое место, вокруг пыль. В книге выдачи: «Строительные планы усадьбы», {plans_date}, «Ф.Р.», галочки нет. | A gap on the shelf, dust all round. In the loan book: 'Building Plans of the Estate', {plans_date}, 'F.R.', no tick. | `{plans_date}` — values |
| nb.clue.cl_plans_fr.thought | | Записал — а заместителя не поставил. Почему одно правило соблюдено, а другое нет? | Signed for it — but left no stand-in. Why keep one rule and not the other? | карандаш |
| nb.clue.cl_plans_fr.proves | | — | — | `CASE-02` (зона 4) |
| nb.clue.cl_gal_dates.where | `CL-GAL-DATES` | Галерея, таблички портретов | The gallery, the portrait nameplates | |
| nb.clue.cl_gal_dates.seen | | Восемь Тарнов, четыре пары, от основателя рода до родителей Аврелия. | Eight Tarns, four couples, from the founder of the line to Aurelius's parents. | список имён и лет — ниже карточки |
| nb.clue.cl_gal_dates.thought | | Таблички снял он сам. Зачем ему, чтобы я знала его предков? | He took the nameplates down himself. Why does he want me to know his forebears? | |
| nb.clue.cl_signs_2.where | `CL-SIGNS-2` | Галерея, второе дно ящика с табличками | The gallery, the false bottom of the nameplate box | |
| nb.clue.cl_signs_2.seen | | Три знака: перо, маятник, звезда. У каждого — точки, цвет, стрелка. Те же знаки — в руках трёх предков. | Three signs: feather, pendulum, star. Each with dots, a colour, an arrow. The same signs are in three forebears' hands. | |
| nb.clue.cl_signs_2.thought | | Язык Тарна стал длиннее. | Tarn's language has grown longer. | |
| nb.clue.cl_safe_code.where | `CL-SAFE-CODE` | Бильярдная, табло | The billiard room, the scoreboard | |
| nb.clue.cl_safe_code.seen | | Две струны — партия Юлиана: сходится с шарами на столе. Остальные струны счётом быть не могут. | Two strings are Julian's game: they match the balls on the table. The other strings can't be a score. | |
| nb.clue.cl_safe_code.thought | | Чья это запись — и что она открывает? | Whose record is this — and what does it open? | |
| nb.clue.cl_safe_code.proves | | Код сейфа Тарна. | The code to Tarn's safe. | после `STUDY-04` |
| nb.clue.cl_safe_empty.where | `CL-SAFE-EMPTY` | Кабинет Тарна, сейф | Tarn's study, the safe | |
| nb.clue.cl_safe_empty.seen | | Денежная шкатулка с печатью «сова в круге» пуста. Под ней — расписка Юлиана. | The cash box with the owl-in-a-circle seal is empty. Under it, Julian's IOU. | |
| nb.clue.cl_safe_empty.thought | | Деньги взяли, долг оставили. Странный вор. | The money taken, the debt left. An odd sort of thief. | |
| nb.clue.cl_julian_0030.where | `CL-JULIAN-0030` | Комната Юлиана, тетрадь долгов в футляре скрипки | Julian's room, the debt book in the violin case | |
| nb.clue.cl_julian_0030.seen | | «15 окт., 00:30. Дяде — ещё {money} кр., из сейфа. Дядю не застал: кабинет открыт, кресло пустое, чай холодный». | '15 Oct., 00:30. Uncle — another {money} cr., from the safe. Uncle wasn't there: study open, chair empty, tea cold.' | дословно из 7.7 |
| nb.clue.cl_julian_0030.thought | | Дневник обрывается в половине десятого. В половине первого кресло уже пустое. | The diary breaks off at half past nine. By half past midnight the chair is empty. | |
| nb.clue.cl_julian_0030.proves | | — | — | `CASE-02` |
| nb.clue.cl_study_slam.where | `CL-STUDY-SLAM` | Бильярдная, со слов Юлиана | The billiard room, Julian's account | |
| nb.clue.cl_study_slam.seen | | Уходя, Юлиан захлопнул дверь. Замок английский, защёлкивается сам. | Leaving, Julian slammed the door. It's a latch lock; it locks itself. | |
| nb.clue.cl_study_slam.thought | | Вот кто запер кабинет. Но не вот кто его опустошил. | So that's who locked the study. Not who emptied it. | |
| nb.clue.cl_marked_deck.where | `CL-MARKED-DECK` | Бильярдная, тайник в стойке для киёв | The billiard room, the hiding place in the cue rack | |
| nb.clue.cl_marked_deck.seen | | Колода с крапом на рубашках. Новая, почти не тронутая. | A deck with marks on the backs. New, barely used. | |
| nb.clue.cl_marked_deck.thought | | Его обыгрывали — или он собирался отыграться так? | Was he being cheated — or planning to win it back like this? | |

### 8.3. Хроника ночи, поля, страница дела, снимки

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| chron.0030 | 00:30, после признания | Юлиан в кабинете: пусто, чай холодный. Взял деньги, захлопнул дверь | Julian in the study: empty, tea cold. Took the money, slammed the door | до признания — `chron.0030.debt` |
| chron.0030.debt | 00:30, после тетради | Юлиан: «кабинет открыт, кресло пустое» (тетрадь) | Julian: 'study open, chair empty' (debt book) | |
| nb.margin.feather2 | `DOC-PATH-002` | Перо второе. Он считает мои шаги — и знает, сколько их ещё. | Feather two. He's counting my steps — and knows how many are left. | |
| nb.margin.plaques | `GAL-01` | Восемь лиц на стене — и все отводят глаза. Только Тарн смотрит прямо. | Eight faces on the wall — and all of them look away. Only Tarn looks straight at me. | |
| nb.margin.iou | `STUDY-04` | Отец говорил: кто берёт деньги и оставляет расписку, тот ещё собирается вернуть. | Father used to say: whoever takes the money and leaves the IOU still means to pay it back. | |
| nb.casepage.lib01 | после `LIB-01` | 15 октября, вечер. «Строительные планы усадьбы» взяты в сентябре и не возвращены. Взял «Ф.Р.». | 15 October, evening. 'Building Plans of the Estate' taken in September and never returned. Taken by 'F.R.'. | |
| nb.casepage.lib03 | после `LIB-03` | Второе перо — за томами предков. Тарн ведёт в мастерскую, утром. | The second feather — behind the forebears' volumes. Tarn leads me to the workshop, in the morning. | |
| nb.casepage.jconf | после признания | В половине первого ночи кабинет был открыт и пуст. Деньги взял Юлиан; дверь захлопнул он же. | At half past midnight the study was open and empty. Julian took the money; he slammed the door too. | |
| nb.casepage.sup | после `DLG-SUP-012` | Конец первого дня. Улик больше, чем ответов. | The end of the first day. More clues than answers. | |
| snap.gal_tarn | `SNAP-GAL-TARN`, сам, все уровни | Портрет Тарна: дата холста и табличка | Tarn's portrait: the canvas date and nameplate | новый снимок (15 п. 3) |
| snap.card_back | `SNAP-CARD-BACK` | Оборот карточки из часов | The back of the clock card | |
| snap.bil_board | `SNAP-BIL-BOARD` | Табло в бильярдной | The billiard-room scoreboard | |
| snap.bil_table | `SNAP-BIL-TABLE` | Шары на столе | The balls on the table | на С — оба ракурса |
| snap.jul_score | `SNAP-JUL-SCORE` | Ноты Юлиана | Julian's music | |
| snap.gal_wall | `SNAP-GAL-WALL` | Стена портретов | The portrait wall | |

---

## 9. Цели блокнота

`text` — базовый; `.where` — Л и Н; `.hard` — С.

| Ключ | Цель / когда | RU | EN | Заметка |
|---|---|---|---|---|
| goal.g08 | `G-08`, вход в зону | Что Тарн оставил в библиотеке? | What did Tarn leave in the library? | |
| goal.g08.where | Л, Н | Что Тарн оставил в библиотеке? Дверь в холле | What did Tarn leave in the library? The door in the hall | |
| goal.g08.hard | С | Куда ведёт Совиный путь? | Where does the Owl Path lead? | |
| goal.s09 | `S-09`, первый взгляд на табло | Странный счёт на табло | An odd score on the board | |
| goal.s09.where | Л, Н | Странный счёт на табло: бильярдная | An odd score on the board: the billiard room | |
| goal.s09.hard | С | Чей это счёт? | Whose score is this? | |
| goal.s10 | `S-10`, `CL-SAFE-CODE` | Сейф Тарна | Tarn's safe | |
| goal.s10.where | Л, Н | Сейф Тарна: кабинет | Tarn's safe: the study | |
| goal.s10.hard | С | Что открывают эти числа? | What do these numbers open? | |
| goal.g09 | `G-09`, `STUDY-04` | Расписка Юлиана | Julian's IOU | |
| goal.g09.where | Л, Н | Расписка Юлиана: он в галерее | Julian's IOU: he's in the gallery | |
| goal.g09.hard | С | Спросить Юлиана о расписке | Ask Julian about the IOU | |
| goal.g10 | `G-10`, П22 | Что Юлиан прячет у себя? | What is Julian hiding in his room? | |
| goal.g10.where | Л, Н | Что Юлиан прячет у себя? Его комната — дверь из галереи | What is Julian hiding in his room? His door is off the gallery | |
| goal.g10.hard | С | Что прячет Юлиан? | What is Julian hiding? | |
| goal.g11 | `G-11`, `JUL-01` | Поговорить с Юлианом о деньгах | Talk to Julian about the money | |
| goal.g11.where | Л, Н | Поговорить с Юлианом о деньгах: бильярдная | Talk to Julian about the money: the billiard room | |
| goal.g11.hard | С | Деньги нашлись. Что скажет Юлиан? | The money's turned up. What will Julian say? | |
| goal.s11 | `S-11`, `DLG-LIB-005` | Пустое место на полке | A gap on the shelf | |
| goal.s11.where | Л, Н | Пустое место на полке «Усадьба»: кто брал книгу? | A gap on 'The Estate' shelf: who took the book? | |
| goal.s11.hard | С | Какой книги нет — и у кого она? | Which book is missing — and who has it? | |
| goal.s12 | `S-12`, `DLG-GAL-001` | Портреты без табличек | Portraits without nameplates | |
| goal.s12.where | Л, Н | Портреты без табличек: ящик на скамье в галерее | Portraits without nameplates: the box on the gallery bench | |
| goal.s12.hard | С | Кто есть кто на портретах? | Who is who in the portraits? | |
| goal.g12 | `G-12`, `EV-SUPPER-BELL` | К ужину | To supper | |
| goal.g12.where | Л, Н | К ужину: Марта в холле | To supper: Martha is in the hall | |
| goal.g12.hard | С | Марта звонила к ужину | Martha rang for supper | |

---

## 10. «Почему» и реакции на ошибку

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-LIB-04 | `LIB-04` | «Стрелки дали три числа: шкаф, полку и номер книги. Ноль, повтор и конец — с окошек часов в холле.» | "The hands gave three numbers: bookcase, shelf and book. Zero, repeat and end — from the windows of the hall clock." | |
| LOGIC-LIB-01 | `LIB-01` | «Тома нет ни на полке, ни на заместителе, ни на столе — значит, его унесли. В книге выдачи его строка без галочки: "Ф.Р.", сентябрь.» | "The volume isn't on the shelf, on a stand-in, or on the desk — so it was taken away. Its line in the loan book has no tick: 'F.R.', September." | верно на всех уровнях |
| LOGIC-LIB-02 | `LIB-02` | «Точка у прорези — знак номер один, Сова. Только на одном корешке под Совой подряд четыре знака, а не розетки.» | "The dot by the slot means sign number one, the Owl. Only one spine has four signs in a row beneath the Owl, not rosettes." | на Л: «Рисунок совы у прорези — значит, там Сова…» → `LOGIC-LIB-02-E` |
| LOGIC-LIB-02-E | `LIB-02`, Л | «Сова у прорези — значит, в прорези Сова. Под ней на одном корешке четыре знака подряд.» | "An owl by the slot — so the slot shows the Owl. Below it, on one spine, four signs in a row." | |
| LOGIC-GAL-01 | `GAL-01` | «Портрет пишут с живого: дата холста — внутри жизни, лицо — того же возраста. А супруги висят рядом, в парных рамах.» | "A portrait is painted from the living: the canvas date falls within a life, and the face is the right age. Married couples hang side by side, in matching frames." | |
| LOGIC-LIB-03 | `LIB-03` | «Профили — с портретов галереи. "Сначала — старшие": по году рождения, от первого Тарна до родителей Аврелия.» | "The profiles are from the gallery portraits. 'Eldest first': by year of birth, from the first Tarn to Aurelius's parents." | |
| LOGIC-BIL-01 | `BIL-01`, Л и Н | «Из всех очков партии вычла номера на сукне — вышло {pocketed}. Так сходятся только две струны. Остальные — не счёт, а запись.» | "From all the points in a game I took away the numbers on the cloth — that leaves {pocketed}. Only two strings add up to that. The rest isn't a score; it's a record." | `{pocketed}` — `PZ-BIL-01.<lvl>.pocketed` |
| LOGIC-BIL-01-H | `BIL-01`, С | «Шар в челюстях лузы — забитый, так велят правила. Тогда забито {pocketed}, и сходятся только две струны. Остальные — запись.» | "A ball in the jaws of a pocket counts as pocketed — the rules say so. Then {pocketed} were scored, and only two strings fit. The rest is a record." | новый ID |
| LOGIC-STUDY-04 | `STUDY-04` | «Числа с табло — сверху вниз. А куда крутить, показали стрелки на табличке сейфа.» | "The numbers from the scoreboard, top to bottom. Which way to turn, the arrows on the safe plate showed." | |
| LOGIC-JUL-01 | `JUL-01` | «Такты с пиковой мастью — в том порядке, как их играют, с повтором. Повтор дал ещё одну цифру — как раз на лишнее колёсико.» | "The bars with a spade, in the order they're played, repeats and all. The repeat gave one more digit — just right for the extra wheel." | |
| LOGIC-BIL-02 | `BIL-02` | «"Партия не окончена" — и стойка заперта на шары, что остались на сукне.» | "'Game not finished' — and the rack is locked to the balls still on the cloth." | |
| LOGIC-JUL-02 | `JUL-02` | «Цветные точки над нотами — это пластинки металлофона. У Юлиана одна нота — один цвет.» | "The coloured dots above the notes are the metallophone's bars. For Julian, one note is one colour." | |

### 10.2. Реакции на ошибку (`FB-*`)

Л — реплики ниже; Н и С — поведение вещи, «уверенность» (`FB-CONF-RESET`, зона 2) и общие `FB-GEN-01/02`. Счётчика «N из M» нет. `FB-LIB04-*`, `FB-GAL01-*` — разделы 2, 3.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-LIB01-E1 | `LIB-01`, Л: номер вне раздела (не 01–22) | «Такого номера в разделе нет: ярлыки на полке идут подряд.» | "There's no such number in this section: the labels on the shelf run in order." | v1.1, spec v0.3 16.2 п. 2 |
| FB-LIB01-E2 | Л: выбрана строка с галочкой | «Эту книгу вернули: галочка на месте.» | "This one came back: the tick's there." | |
| FB-LIB01-E3 | Л: номер есть на полке | «Этот том на полке стоит. Посмотрю ярлыки ещё раз.» | "That volume is on the shelf. I'll look at the labels again." | |
| FB-LIB01-N1 | Н, С: пачка не сошлась | «Не сходится. Перечитаю книгу выдачи.» | "That doesn't hold. I'll reread the loan book." | − уверенность |
| FB-LIB02-E1 | `LIB-02`, Л: в прорези с совой не Сова | «Прорезь с совой должна открыть Сову.» | "The slot with the owl should show the Owl." | |
| FB-LIB02-E2 | Л: в прорезях розетки | «В прорезях розетки. Нужны знаки.» | "Rosettes in the slots. I need signs." | |
| FB-LIB02-E3 | Л: карточка обратной стороной | «Знак Тарна на карточке смотрит от меня. Переверну.» | "Tarn's mark on the card is facing away from me. I'll turn it over." | |
| FB-LIB02-N1 | Н, С | «Карточка спрыгнула.» | "The card slips off." | + пауза |
| FB-LIB03-E1 | `LIB-03`, Л: не тот том (проверка по тому) | «Этот — не следующий. Кто из оставшихся родился раньше?» | "That's not the next one. Which of those left was born first?" | |
| FB-LIB03-N1 | Н, С | «Тома с лязгом задвинулись.» | "The volumes slam back with a clang." | + пауза |
| FB-BIL01-E1 | `BIL-01`, Л: неверное «забито» | «Забито не столько. Сколько очков во всей партии — и сколько лежит на сукне?» | "That's not what was scored. How many points in a whole game — and how many are still on the cloth?" | |
| FB-BIL01-E2 | Л: число верно, струны не те | «Эти струны вместе дают другое число.» | "Those strings add up to something else." | |
| FB-BIL01-N1 | Н, С | «Не сходится.» | "That doesn't hold." | − уверенность |
| FB-STUDY04-E1 | `STUDY-04`, Л: числа не по порядку | «Ручка не идёт. Числа — в том порядке, как на табло?» | "The handle won't move. Are the numbers in the order they are on the board?" | |
| FB-STUDY04-E2 | Л: не в ту сторону | «Не идёт. На табличке стрелки — я крутила не туда.» | "Won't move. The plate has arrows — I turned the wrong way." | |
| FB-STUDY04-N1 | Н, С | «Ручка не идёт.» | "The handle won't move." | + пауза |
| FB-JUL01-E1 | `JUL-01`, Л: набраны отмеченные такты без повтора | «Цифр меньше, чем колёсиков. Какие такты играют дважды?» | "Fewer digits than wheels. Which bars are played twice?" | |
| FB-JUL01-N1 | Н, С | «Защёлка не поддаётся.» | "The catch won't give." | + пауза |
| FB-BIL02-E1 | `BIL-02`, Л: номера нет на сукне | «Этот шар не на сукне.» | "That ball isn't on the cloth." | |
| FB-BIL02-N1 | Н, С | «Ящик не выдвигается.» | "The drawer won't open." | |
| FB-JUL02-E1 | `JUL-02`, Л | «Сбилась. Цвета над нотами — по порядку, слева направо.» | "Lost my place. The colours above the notes — in order, left to right." | |
| FB-JUL02-N1 | Н, С | «Пластинки задребезжали. Не та фраза.» | "The bars rattle. Not that phrase." | |

---

## 11. Реакции после решения (`REACT-*`, 30)

Номер — тег: 1 `clean`, 2 `story`, 3 `after_errors`. Общих зачинов в зоне нет. Самолюбование — одно, `REACT-BIL01-1` (бильярдная), с поправкой. Обращений к Тарну в реакциях зоны нет. `story` — вопросом; после `LIB-03` и `JUL-01` нет вывода «Тарна увели».

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| REACT-LIB04-1 | clean · surprised | «Щелчок внизу — и шкафчик открылся. Тарн прячет двери в книгах.» | "A click below — and the cupboard opens. Tarn hides doors in books." | |
| REACT-LIB04-2 | story · thoughtful | «Шифр с часов холла открыл книгу в библиотеке. Сколько ещё замков он связал друг с другом?» | "A cipher from the hall clock opened a book in the library. How many more locks has he tied together?" | |
| REACT-LIB04-3 | after_errors · calm | «Перебрала полку, как новенькая конторщица. Зато стрелки Тарна я теперь читаю.» | "Went through the shelf like a new office junior. But I can read Tarn's hands now." | биография (конторщица) |
| REACT-LIB01-1 | clean · calm | «Пустое место заговорило: у него есть строчка в книге выдачи.» | "The gap has spoken: it has a line in the loan book." | |
| REACT-LIB01-2 | story · thoughtful | «Планы дома взяли в сентябре и не вернули. Кому понадобилось знать, как устроен этот дом?» | "The house plans were taken in September and never returned. Who needed to know how this house is built?" | |
| REACT-LIB01-3 | after_errors · calm | «Сверять записи — моё ремесло. Сегодня ремесло со мной спорило.» | "Checking records is my trade. Today the trade argued back." | |
| REACT-LIB02-1 | clean · calm | «Карточка легла, как родная. Четыре знака — один к одному.» | "The card sits as if it was made for it. Four signs, one after another." | |
| REACT-LIB02-2 | story · thoughtful | «Хроника мастерской — и в ней четыре знака подряд. Что ими запирают?» | "A workshop chronicle — with four signs in a row. What do they lock?" | без «двери» (15 п. 2) |
| REACT-LIB02-3 | after_errors · calm | «Вверх, вниз, перевернуть… Карточка оказалась терпеливее меня.» | "Up, down, turn it over… The card was more patient than I was." | |
| REACT-GAL01-1 | clean · calm | «Таблички на местах. Галерея снова знает, кто есть кто.» | "The nameplates are back. The gallery knows who's who again." | |
| REACT-GAL01-2 | story · thoughtful | «Восемь лиц, и все — Тарны. Почему он снял их имена именно теперь?» | "Eight faces, all of them Tarns. Why take their names down now, of all times?" | |
| REACT-GAL01-3 | after_errors · smile | «Я поженила не тех и пережила не тех. Хорошо, что предки не жалуются.» | "I married off the wrong people and outlived the wrong ones. Good thing the ancestors don't complain." | |
| REACT-LIB03-1 | clean · surprised | «Стенка уехала вбок — а на бархате перо. Второе!» | "The back panel slides away — and on the velvet, a feather. The second!" | |
| REACT-LIB03-2 | story · thoughtful | «Он ведёт меня по своей жизни, шаг за шагом. Что ждёт в конце, кроме завещания?» | "He's leading me through his life, step by step. What waits at the end, besides the will?" | завещание в конце пути — `CL-NOTARY-NOTE` |
| REACT-LIB03-3 | after_errors · calm | «"Сначала — старшие". Усвоила со второго раза. Или с третьего.» | "'Eldest first.' Learnt it the second time. Or the third." | |
| REACT-BIL01-1 | clean · smile | «Счёт сошёлся, а лишние числа остались. Великий сыщик любит, когда цифры себя выдают. Счетовод — тоже.» | "The score adds up, and the spare numbers are left over. The great detective loves it when figures give themselves away. So does an accountant." | самолюбование бильярдной, с поправкой |
| REACT-BIL01-2 | story · thoughtful | «Две струны — партия Юлиана. А остальная запись чья, и что она открывает?» | "Two strings are Julian's game. Then whose is the rest of the record — and what does it open?" | |
| REACT-BIL01-3 | after_errors · calm | «Дочь счетовода — и пересчитывала шары. Отец бы промолчал. Выразительно.» | "An accountant's daughter — counting the balls again. Father would have said nothing. Pointedly." | |
| REACT-STUDY04-1 | clean · calm | «Щелчок, ещё щелчок — и дверца поддалась.» | "A click, another click — and the door gives." | |
| REACT-STUDY04-2 | story · thoughtful | «Денег нет, а расписка цела. Кто берёт деньги и оставляет долг?» | "No money, but the IOU's intact. Who takes the money and leaves the debt?" | |
| REACT-STUDY04-3 | after_errors · calm | «Сейф ждал, пока я вспомню, где право, где лево. Дождался.» | "The safe waited for me to remember left from right. It got there." | |
| REACT-JUL01-1 | clean · surprised | «Защёлка поддалась. Мелодия сыграна — хоть и без скрипки.» | "The catch gives. The tune is played — even without a violin." | |
| REACT-JUL01-2 | story · thoughtful | «Деньги дяди — в футляре племянника. И половина первого ночи. Что он видел?» | "The uncle's money — in the nephew's violin case. And half past midnight. What did he see?" | |
| REACT-JUL01-3 | after_errors · calm | «Повторы, скобки… Ноты я читаю медленнее, чем счета.» | "Repeats, brackets… I read music more slowly than accounts." | |
| REACT-BIL02-1 | clean · calm | «Кольца встали — и ящик выдвинулся. Партия и правда не окончена.» | "The rings line up — and a drawer slides out. The game really isn't finished." | |
| REACT-BIL02-2 | story · thoughtful | «Краплёная колода. Его обыгрывали — или он собирался отыграться так?» | "A marked deck. Was he being cheated — or meaning to win it back this way?" | |
| REACT-BIL02-3 | after_errors · calm | «Три кольца — а попыток куда больше трёх. Но ящик открыт.» | "Three rings — and a good deal more than three tries. But the drawer is open." | |
| REACT-JUL02-1 | clean · surprised | «Металлофон зазвенел — и в футляре что-то звякнуло в ответ.» | "The metallophone rings out — and something in its box chimes back." | |
| REACT-JUL02-2 | story · thoughtful | «Черновик письма дяде. Сколько раз он его начинал — и так и не отправил?» | "A draft letter to his uncle. How many times did he start it — and never send it?" | |
| REACT-JUL02-3 | after_errors · calm | «Детская игрушка — и та сдалась мне не сразу.» | "A child's toy — and even that didn't give in to me straight away." | |

---

## 12. Подсказки «Мысли» (только навигация)

**По уровням:** Л — подсказка сразу по кнопке; Н — по кнопке запускается таймер (фразы ожидания `HINT-WAIT-*`, библия 8), подсказка — по его окончании, текст выбирается в момент выдачи; С — кнопки нет. Тексты ниже одинаковы для Л и Н. Ни одна не называет код, порядок, число или способ; не говорит «здесь» и «рядом». Ступени: `A` — область, `P` — точно, `R` — всё есть, `M` — чего не хватает.

| ID | Контекст (узел, ступень) | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-LIB04-A1 | `LIB-04`, область 1 | «В библиотеке всё пронумеровано. А у меня карточка из часов.» | "Everything in the library is numbered. And I have the card from the clock." | |
| HINT-NAV-LIB04-A2 | область 2 | «Ключ от библиотеки был в часах вместе с карточкой. Не случайно же.» | "The library key was in the clock with the card. That can't be chance." | |
| HINT-NAV-LIB04-P1 | точно 1 | «На обороте карточки — циферблаты. Как окошки часов в холле.» | "Clock faces on the back of the card. Like the windows on the hall clock." | |
| HINT-NAV-LIB04-P2 | точно 2 | «У каждой книги в библиотеке ярлык из чисел. Какой из них на карточке?» | "Every book in the library has a label of numbers. Which one is on the card?" | |
| HINT-NAV-LIB04-R | готовность | «Карточка прочитана. Осталось найти эту книгу на полке.» | "I've read the card. Now to find that book on the shelf." | |
| HINT-NAV-LIB04-M | нет снимка легенды (`CL-HALL-DIAL` не просмотрен) | «Без легенды циферблатов не прочесть. Часы в холле её показывают.» | "I can't read the clock faces without the key. The hall clock shows it." | |
| HINT-NAV-LIB01-A1 | `LIB-01`, область 1 | «В библиотеке есть раздел о самом доме.» | "The library has a section on the house itself." | |
| HINT-NAV-LIB01-A2 | область 2 | «Полка с домиком на эмблеме. Всё ли там на месте?» | "The shelf with the little house on its emblem. Is everything there?" | |
| HINT-NAV-LIB01-P1 | точно 1 | «На полке "Усадьба" не хватает тома. Книга выдачи помнит, кто брал.» | "A volume is missing from 'The Estate' shelf. The loan book remembers who took it." | |
| HINT-NAV-LIB01-P2 | точно 2 | «Ярлыки на полке, заместители и книга выдачи. Сверю одно с другим.» | "The labels on the shelf, the stand-ins and the loan book. I'll check one against another." | |
| HINT-NAV-LIB01-R | готовность | «Всё для сверки — полка и стол выдачи в библиотеке.» | "Everything to check is on the shelf and the loan desk in the library." | |
| HINT-NAV-LIB02-A1 | `LIB-02`, область 1 | «В шкафчике библиотеки — тетради со знаками. Я их ещё не разобрала.» | "There are notebooks with signs in the library cupboard. I haven't worked them out yet." | |
| HINT-NAV-LIB02-A2 | область 2 | «Карточка из часов ещё не всё сказала. У неё есть и лицевая сторона.» | "The clock card hasn't told me everything yet. It has a front as well." | |
| HINT-NAV-LIB02-P1 | точно 1 | «Тетради "Хроники мастерской" и карточка с прорезями. Приложу одно к другому.» | "The Workshop Chronicle notebooks and the punched card. I'll lay one against the other." | |
| HINT-NAV-LIB02-P2 | точно 2 | «У одной прорези на карточке есть пометка. Что она значит у Тарна?» | "One slot on the card has a mark beside it. What does that mean in Tarn's language?" | |
| HINT-NAV-LIB02-R | готовность | «Карточка и тетради — в одном шкафчике. Всё у меня перед глазами.» | "The card and the notebooks are in the same cupboard. It's all in front of me." | |
| HINT-NAV-LIB02-M | шкафчик закрыт | «Тетради, наверное, за той дверцей без скважины. Сначала — она.» | "The notebooks must be behind that door with no keyhole. That first." | |
| HINT-NAV-GAL01-A1 | `GAL-01`, область 1 | «В галерее наверху портреты без табличек.» | "Upstairs in the gallery, the portraits have no nameplates." | |
| HINT-NAV-GAL01-A2 | область 2 | «Под портретами пустые рамки. Таблички где-то должны быть.» | "Empty frames under the portraits. The nameplates must be somewhere." | |
| HINT-NAV-GAL01-P1 | точно 1 | «Таблички — в ящике на скамье. На крышке записка.» | "The nameplates are in the box on the bench. There's a note on the lid." | |
| HINT-NAV-GAL01-P2 | точно 2 | «Годы на табличках, даты в углах холстов, рамы и лица. Сверю.» | "Years on the nameplates, dates in the corners of the canvases, frames and faces. I'll compare." | |
| HINT-NAV-GAL01-R | готовность | «Всё для портретов — в галерее.» | "Everything for the portraits is in the gallery." | |
| HINT-NAV-LIB03-A1 | `LIB-03`, область 1 | «В шкафчике библиотеки — тома с профилями. Планка с них уже снята.» | "The volumes with profiles in the library cupboard. The bar's off them now." | |
| HINT-NAV-LIB03-A2 | область 2 | «Путь в библиотеке ещё не пройден до конца.» | "The path through the library isn't finished yet." | |
| HINT-NAV-LIB03-P1 | точно 1 | «Профили на томах — с портретов в галерее.» | "The profiles on the volumes are from the gallery portraits." | |
| HINT-NAV-LIB03-P2 | точно 2 | «На планке над томами гравировка. Перечитаю её.» | "There's an engraving on the bar over the volumes. I'll read it again." | |
| HINT-NAV-LIB03-R | готовность | «Кто есть кто и кто старше — я знаю. Тома ждут.» | "I know who's who and who's eldest. The volumes are waiting." | |
| HINT-NAV-LIB03-M | нет `CL-GAL-DATES` | «Кто эти люди — знают таблички в галерее.» | "The gallery nameplates know who these people are." | |
| HINT-NAV-LIB03-M-BAR | нет `LIB-02` | «Тома держит планка. Сначала тетради над ними.» | "The bar holds the volumes. The notebooks above them come first." | |
| HINT-NAV-BIL01-A1 | `BIL-01`, область 1 | «Бильярдная опустела — Юлиан ушёл, а партия осталась.» | "The billiard room's empty — Julian left, the game stayed." | |
| HINT-NAV-BIL01-A2 | область 2 | «В бильярдной табло без подписей. Странный это счёт.» | "The billiard room has a scoreboard with no labels. An odd sort of score." | |
| HINT-NAV-BIL01-P1 | точно 1 | «Табло, шары на столе и правила. Сходится ли одно с другим?» | "The scoreboard, the balls on the table and the rules. Does one match the other?" | |
| HINT-NAV-BIL01-P2 | точно 2 | «Правила на табличке у табло. Перечитаю до последней строчки.» | "The rules are on the board by the scoreboard. I'll read them to the last line." | |
| HINT-NAV-BIL01-R | готовность | «Всё для счёта — в бильярдной. Осмотрю стол со всех сторон.» | "Everything for the count is in the billiard room. I'll look at the table from every side." | |
| HINT-NAV-STUDY04-A1 | `STUDY-04`, область 1 | «Числа с табло у меня. Где в доме диск с числами до ста?» | "I have the numbers from the scoreboard. Where in the house is a dial that goes up to a hundred?" | |
| HINT-NAV-STUDY04-A2 | область 2 | «Я уже видела в доме дверцу с диском. Кода тогда не было.» | "I've seen a door with a dial in this house. I didn't have the code then." | |
| HINT-NAV-STUDY04-P1 | точно 1 | «Сейф в кабинете Тарна.» | "The safe in Tarn's study." | |
| HINT-NAV-STUDY04-P2 | точно 2 | «Сейф в кабинете, под диском табличка со стрелками.» | "The safe in the study — a plate with arrows under the dial." | |
| HINT-NAV-STUDY04-R | готовность | «Числа есть, сейф ждёт.» | "I have the numbers; the safe is waiting." | |
| HINT-NAV-P22-A1 | `G-09`, область | «Расписка Юлиана у меня. Где он сам?» | "I have Julian's IOU. Where is he?" | |
| HINT-NAV-P22-P1 | точно | «Юлиан наверху, в галерее. Покажу ему расписку.» | "Julian's upstairs in the gallery. I'll show him the IOU." | |
| HINT-NAV-JUL01-A1 | `JUL-01`, область 1 | «Юлиан отдал ключ от комнаты. Ищите, сказал.» | "Julian gave me the key to his room. Search, he said." | |
| HINT-NAV-JUL01-A2 | область 2 | «В комнате Юлиана есть что-то запертое.» | "There's something locked in Julian's room." | |
| HINT-NAV-JUL01-P1 | точно 1 | «Футляр скрипки на замке. А на пюпитре ноты с пометками.» | "The violin case is locked. And there's marked-up music on the stand." | |
| HINT-NAV-JUL01-P2 | точно 2 | «Отмеченные такты есть. А колёсиков на замке больше.» | "There are marked bars. And the lock has more wheels than that." | |
| HINT-NAV-JUL01-R | готовность | «Ноты и футляр — в одной комнате. Всё у меня.» | "The music and the case are in the same room. I have everything." | |
| HINT-NAV-JCONF-P1 | `G-11`, точно | «Деньги нашлись. Юлиан в бильярдной — пора поговорить.» | "The money's turned up. Julian's in the billiard room — time to talk." | |
| HINT-NAV-BIL02-A1 | `BIL-02` (бонус), область | «Не обязательно, но… у стойки для киёв в бильярдной барабан с номерами.» | "Not essential, but… the cue rack in the billiard room has a numbered drum." | |
| HINT-NAV-BIL02-P1 | точно | «Записка Юлиана: партия не окончена. А номера на барабане — как на шарах.» | "Julian's note: the game isn't finished. And the numbers on the drum are like those on the balls." | |
| HINT-NAV-BIL02-R | готовность | «Всё для стойки — в бильярдной.» | "Everything for the rack is in the billiard room." | |
| HINT-NAV-JUL02-A1 | `JUL-02` (бонус), область | «Не обязательно, но… у Юлиана в комнате детский металлофон.» | "Not essential, but… there's a child's metallophone in Julian's room." | |
| HINT-NAV-JUL02-P1 | точно | «Цветные точки над нотами Юлиана. И цветные пластинки металлофона.» | "Coloured dots above Julian's music. And the metallophone's coloured bars." | |
| HINT-NAV-JUL02-R | готовность | «Ноты и металлофон — в одной комнате.» | "The music and the metallophone are in the same room." | |
| HINT-NAV-SUP-P1 | `G-12` | «Ужин. Марта ждёт в холле.» | "Supper. Martha's waiting in the hall." | |
| HINT-NAV-END3-M-LIB | колокольчик ждёт: нет `LIB-03` | «В библиотеке я ещё не всё нашла.» | "I haven't found everything in the library yet." | |
| HINT-NAV-END3-M-JUL | нет признания | «С Юлианом я не договорила.» | "I haven't finished with Julian." | |
| HINT-NAV-END3-M-SHELF | нет `LIB-01` | «Пустое место на полке не даёт покоя.» | "That gap on the shelf won't leave me alone." | если `DLG-LIB-005` не звучала — `-M-SHELF0` |
| HINT-NAV-END3-M-SHELF0 | нет `LIB-01`, полку не открывала | «В библиотеке есть раздел о самом доме. Я его не смотрела.» | "The library has a section on the house itself. I haven't looked at it." | |

---

## 13. Строки интерфейса (`ui/strings.yaml`, без аудио)

### 13.1. Экраны, сумка, звук

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.iou | сумка | Расписка Юлиана | Julian's IOU | |
| item.jul_key | сумка | Ключ от комнаты Юлиана | Key to Julian's room | |
| item.money | сумка | Пачка в банковской ленте | Bundle in a bank band | |
| item.feather2 | слот «Совиный путь» | Латунное перо: второе | Brass feather: the second | |
| pz.lib01.step1 | `LIB-01`, шаг 1 | Какого тома нет? | Which volume is missing? | |
| pz.lib01.step2 | шаг 2 | Кто взял? | Who took it? | |
| pz.lib01.write | кнопка | Записать | Note it down | |
| pz.lib02.flip | кнопка | Перевернуть | Turn over | как `doc.flip` |
| pz.lib02.press | кнопка | Прижать | Press | |
| pz.gal01.fix | кнопка | Закрепить | Fix in place | |
| pz.gal01.tray | лоток | Таблички | Nameplates | |
| pz.lib03.title | экран томов | Тома с профилями | The silhouette volumes | |
| pz.bil01.pocketed | поле | Забито очков: | Points scored: | |
| pz.bil01.pick | подсказка экрана | Струны партии — касанием | Tap the strings of the game | |
| pz.bil01.check | кнопка | Это партия | That's the game | |
| pz.bil01.done | плашка | Числа записаны | Numbers noted | |
| pz.bil01.flip_view | кнопка крупного плана стола, С | Другой торец | Other end | |
| pz.study04.open | ручка сейфа | Открыть | Open | |
| pz.jul01.open | защёлка | Открыть | Open | |
| pz.bil02.check | кнопка | Проверить | Check | |
| pz.title.PZ-BIL-02 | экран, окно «Всё ли собрано?» | Стойка для киёв | The cue rack | бонус; название по предмету, без ответа (spec 6.9) |
| pz.title.PZ-JUL-02 | то же | Детский металлофон | The toy glockenspiel | бонус; по предмету, а не «Мелодия на полях» из spec 6.10 — «на полях» указывает, где ответ |
| pz.reset | все многошаговые (C.5) | Сбросить | Reset | если в зоне 2 ключ уже есть — взять его |
| pz.lib02.done | плашка | Знаки записаны | Signs noted | |
| sfx.supper_bell | подпись звука (субтитр) | [колокольчик к ужину] | [the supper bell] | `DLG-SUP-001` |
| map.floor2 | лист карты | Второй этаж | Upper floor | |
| vp.VP-LIB-1 | имя точки | Библиотека | Library | |
| vp.VP-GAL-1 | имя точки | Галерея | Gallery | |
| vp.VP-JUL-1 | имя точки | Комната Юлиана | Julian's room | |
| vp.VP-BIL-1 | имя точки | Бильярдная | Billiard room | |

#### 13.1а. Описания предметов, места, план этажа, переходы (v1.2, вместо заглушек `strings_zone3_stub.yaml`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.iou.desc | осмотр в сумке | Расписка Юлиана на имя дяди. Лежала в сейфе Тарна, рядом с пустой денежной шкатулкой. | Julian's IOU to his uncle. It lay in Tarn's safe, next to the empty cash box. | сумма — только в документе 7.4 (`{iou_sum}`) |
| item.jul_key.desc | то же | Ключ от комнаты Юлиана. Бросил на скамью сам: «Ищите — сколько влезет». | The key to Julian's room. He tossed it onto the bench himself: 'Search all you like.' | эхо `DLG-P22-006` |
| item.money.desc | то же | Пачка в банковской ленте, на ленте печать — сова в круге. Нашлась в футляре скрипки Юлиана. | A bundle in a bank band, sealed with an owl in a circle. Found in Julian's violin case. | без суммы; эхо `DLG-JULR-007` |
| item.feather2.desc | то же | Второе латунное перо Совиного пути. Лежало в нише за томами предков, с запиской Тарна. | The second brass feather of the Owl Path. It lay in the niche behind the forebears' volumes, with a note from Tarn. | |
| loc.lib | карта: место | Библиотека | Library | |
| loc.gal | карта: место | Галерея | Gallery | |
| loc.jul | карта: место | Комната Юлиана | Julian's room | |
| loc.bil | карта: место | Бильярдная | Billiard room | |
| room.gal | план второго этажа | Галерея | Gallery | |
| room.jul | план второго этажа | Комната Юлиана | Julian's room | |
| room.doc | план второго этажа | Западная гостевая | West guest room | не «комната доктора»: имя — только после «Кто наверху?» (правило знания, 15 п. 21) |
| room.ida | план второго этажа | Восточная гостевая | East guest room | то же |
| room.nurs | план второго этажа | Детская | Nursery | на старом плане дома комната подписана — поэтому Клара может спросить о ней Марту |
| exit.upstairs | метка перехода | Наверх | Upstairs | |
| exit.downstairs | метка перехода | Вниз, в холл | Down to the hall | |
| exit.to_library | метка перехода | В библиотеку | To the library | |
| exit.to_billiard | метка перехода | В бильярдную | To the billiard room | |
| exit.to_julian | метка перехода | В комнату Юлиана | To Julian's room | |
| exit.to_gallery | метка перехода | В галерею | To the gallery | |
| speaker.IDA | имя говорящего (после встречи лицом) | Ида | Ida | за дверью — `ui.speaker.voice_door` |
| speaker.DOCTOR | имя говорящего | Доктор Корд | Dr Cord | имя — библия 1 (EN-имена), Марта называет его в `DLG-INTRO-015` |
| slice.03.title | заголовок зоны | Вечер первого дня | The first evening | |
| end.zone.LOC-LIB | экран конца зоны, «Не осмотрено:» | библиотека | the library | |
| end.zone.LOC-GAL | то же | галерея | the gallery | |
| end.zone.LOC-JUL | то же | комната Юлиана | Julian's room | |
| end.zone.LOC-BIL | то же | бильярдная | the billiard room | |

#### 13.1б. Экраны загадок: подписи (`pz3.*`) и профили томов (`sil.*`)

Подписи только называют то, что на экране; способ решения в них не подсказывается.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz3.card_back | `LIB-04`, заголовок | Оборот карточки | Back of the card | |
| pz3.hall_dial | `LIB-04`, под карточкой (после `CL-HALL-DIAL`) | Окошки на циферблате в холле | The windows on the hall clock face | только заголовок: сами окошки — рисунок; толкование «0 / повтор / конец» в подпись не выносить (15 п. 22) |
| pz3.case | `LIB-04`, колёсико | Шкаф | Bookcase | как `DLG-LIB-004` |
| pz3.shelf | `LIB-04`, колёсико | Полка | Shelf | |
| pz3.book | `LIB-04`, колёсико | Номер | Book | |
| pz3.take_book | `LIB-04`, кнопка | Потянуть книгу | Pull the book | |
| pz3.ordinary_book | `LIB-04`, неверная книга | Обычная книга | Just a book | как `FB-LIB04-N1` |
| pz3.shelf_row | `LIB-01`, заголовок; дальше движок дописывает «· Усадьба · №» | Полка раздела | Section shelf | не «Полка "Усадьба"»: название раздела уже идёт следом (`lib.section.estate`) |
| pz3.standin | `LIB-01`, на заместителе | заместитель | stand-in | |
| pz3.on_desk | `LIB-01`, С, пустое место | на столе выдачи | on the loan desk | |
| pz3.spine | `LIB-02`, колёсико | Корешок | Spine | |
| pz3.cell | `LIB-02`, колёсико | Верхняя прорезь: клетка | Top slot: cell | |
| pz3.face_front | `LIB-02`, сторона карточки | Сторона 1 | Side 1 | не «лицевая (сова к себе)»: на С сторону выводят по точке, слово выдало бы ответ (15 п. 22) |
| pz3.face_back | `LIB-02`, сторона карточки | Сторона 2 | Side 2 | то же |
| pz3.frame | `GAL-01`, рама | Рама | Frame | |
| pz3.young | `GAL-01`, лицо на холсте | в молодости | young | после «мужчина, » / «женщина, »: форма без рода (RU) |
| pz3.older | `GAL-01`, лицо на холсте | в возрасте | older | то же; полосы — библия 4.1 |
| pz3.man | `GAL-01` | мужчина | man | |
| pz3.woman | `GAL-01` | женщина | woman | |
| pz3.pull | `LIB-03`, кнопка | Выдвинуть | Pull out | |
| pz3.reset | `JUL-02`, кнопка: сыграть фразу заново | Заново | Start again | не путать с `pz.reset` |
| pz3.ring | `BIL-02`, колёсико (+ номер) | Кольцо | Ring | |
| pz3.balls | `BIL-01`, `BIL-02` | Шары на сукне | Balls on the cloth | |
| pz3.in_jaw | `BIL-01`, С | застрял в лузе | stuck in the pocket | как `DLG-BIL-009` |
| pz3.face_down | `BIL-01`, шар | номером вниз | number down | |
| pz3.bars | `JUL-01` | Такты | Bars | |
| pz3.dial_dir | `STUDY-04` | Куда крутить | Which way | |
| pz3.arrows | `STUDY-04`, заголовок | Стрелки на табличке | Arrows on the plate | |
| pz3.wheels | `JUL-01`, заголовок | Колёсики замка | Lock wheels | |
| pz3.marks | `JUL-02`, заголовок | Цветные точки над нотами | Coloured dots above the notes | как `DLG-JULR-006` |
| pz3.smudged | `JUL-02`, С | залито кофе | coffee-stained | |
| pz3.marks_elsewhere | `JUL-02`, С, подпись участка нот | Другие такты | Other bars | не «те же ноты в других тактах»: это и есть вывод (15 п. 22) |
| pz3.bars_metal | `JUL-02`, металлофон | Пластинки | Tone bars | EN не «Bars»: на соседнем экране так названы такты |
| sil.wig_bow | `LIB-03`, корешок / `GAL-01` | парик с косичкой и бантом | wig with a queue and bow | AN1, библия 4.1 |
| sil.lace_cap | то же | кружевной чепец | lace cap | AN2 |
| sil.high_collar | то же | высокий воротник, бакенбарды | high collar, side-whiskers | AN3 |
| sil.turban | то же | высокий тюрбан | tall turban | AN4 |
| sil.cravat | то же | шейный платок узлом | knotted cravat | AN5 |
| sil.curls | то же | локоны у висков | curls at the temples | AN6 |
| sil.muttonchops | то же | густые бакенбарды до подбородка | mutton-chop whiskers | AN7; RU без кавычек «котлеты» — звучит в озвучке как еда |
| sil.hair_net | то же | гладкий пробор, сетка | smooth parting, hair net | AN8 |
| sil.D1 | `LIB-03`, С, обманка | мужчина с трубкой · коричневый переплёт | man with a pipe · brown binding | spec 6.5: переплёт — видимое отличие обманок |
| sil.D2 | то же | женщина с зонтиком · коричневый переплёт | woman with a parasol · brown binding | то же |

### 13.2. Подписи тем

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| topic.julian.uncle | JULIAN.uncle | Дядя | Your uncle | |
| topic.julian.evening | JULIAN.evening | Вчерашний вечер | Last night | |
| topic.julian.board | JULIAN.board | Табло | The scoreboard | |
| topic.julian.iou | JULIAN.iou «!» | Расписка | The IOU | |
| topic.julian.money | JULIAN.money «!» | Деньги | The money | |
| topic.julian.bye | прощание | Не буду мешать | I'll leave you be | как зона 2 |
| topic.martha.upstairs | MARTHA.upstairs | Кто наверху? | Who's upstairs? | вместо `MARTHA.doctor` |
| topic.martha.pantry | MARTHA.pantry | Кладовая | The pantry | |
| topic.martha.nursery | MARTHA.nursery | Запертая комната | The locked room | |
| topic.martha.julian | MARTHA.julian | Юлиан | Julian | |
| topic.martha.supper | MARTHA.supper | Ужин | Supper | |
| topic.felix.plans | FELIX.plans | Строительные планы | The building plans | |

### 13.3. Конец зоны

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| UI-END3-01 | заголовок | Конец зоны 3 | End of zone 3 | |
| UI-END3-02 | подзаголовок | Ужин — следующая зона | Supper — next zone | |
| UI-END3-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | `{m}` = 10 |
| UI-END3-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END3-05 | карточка, если остались бонусы | Остались необязательные загадки. Идти к ужину? | Some optional puzzles are left. Go to supper? | |
| UI-END3-06 | список (Л, Н) | Не осмотрено: | Not yet examined: | |
| UI-END3-07 | кнопка | Продолжить | Continue | |
| UI-END3-08 | кнопка | Остаться | Stay | |

---

## 14. Проверка честности (сценарист)

| Загадка | Откуда игрок знает всё нужное (в мире) | Единственность | Замечание |
|---|---|---|---|
| `LIB-04` | оборот карточки (зона 2, в сумке); легенда 0/повтор/конец — окошки циферблата холла (`CL-HALL-DIAL`, снимок); формат ярлыка — ярлыки на всех корешках, правила библиотеки п. 1, `DLG-LIB-004` | Н: 1, повтор, конец → 11; 4; 1, 0 → 10 → `11.4.10`; ярлыки уникальны (`data_build`) | ок |
| `LIB-01` | полка (ярлыки по порядку), заместитель с пометкой, правила п. 2–4, книга выдачи с галочками; С — том на столе с ярлыком и строкой «А.Т., без галочки» | ровно один номер отсутствует везде, у него одна строка без галочки | **название тома** должно стоять в строке книги выдачи (`loan.title.plans`), иначе карточка «Строительные планы» не опирается на мир (15 п. 4) |
| `LIB-02` | точка = номер знака — урок изразцов (`LIV-01/02`, страница «Знаки»); знак Тарна на карточке — «к себе»; Л — рисунок совы | одно (корешок, клетка, сторона) — решатель | заголовок карточки до `DOC-PATH-002` без слова «дверь» (15 п. 2) |
| `GAL-01` | записка на крышке (две фразы; С — одна), годы на табличках, даты холстов, лица, парные рамы | проверено вручную: годы одни ставят AN1/AN2 на 1786, AN7/AN8 на 1866; 1801 и 1817 разводит возраст лиц (43/41 против 27/21; полосы «молодой» / «в возрасте», пустой промежуток 31–39). Обманки 1867/1868 > 1866 — ни к одному холсту | v1.1: годы AN4 1760, AN8 1826 (spec v0.3) — снято |
| `LIB-03` | силуэт = главный признак портрета; годы рождения — `CL-GAL-DATES`; **правило порядка — гравировка «Сначала — старшие»** | ответы spec для Л/Н/С пересчитаны по годам рождения — сходятся | без гравировки порядок не выводился из мира (15 п. 1) |
| `BIL-01` | табличка правил (очки = номер, 15 шаров, шар в лузе забит, десятки/единицы), шары с двух торцов, записка «Партия не окончена» | пересчитано: Л 60 — только 26+34; Н 72 — только 27+45 (троек и четвёрок нет, минимум четвёрки 90); С 68 — только 27+41, ловушка 62 — ни одного подмножества | «сам с собой» знать не обязательно: подмножество одно при любом размере |
| `STUDY-04` | числа — `CL-SAFE-CODE` сверху вниз; направления — стрелки на табличке сейфа; длина = числу стрелок | одна | `DLG-BIL-010` без «четыре» |
| `JUL-01` | ноты: номера тактов, ♠, знаки повтора; Л и Н — стрелка Юлиана; число колёсиков | Л 335, Н 2447, С 46479; без развёртки длина ≠ колёсикам | С: скобки «1.»/«2.» — нотная грамота; выводятся и по числу колёсиков (15 п. 11) |
| `BIL-02` | записка «Партия не окончена»; 3 кольца × 2 гнезда = 6 шаров на сукне; номера 1–15 как на шарах | решатель (spec 11.3 п. 10) | бонус |
| `JUL-02` | цветные точки над нотами; пластинки с цветом и формой (9.3); С — та же высота на той же линейке | решатель | бонус |

Сюжет: ни одна реплика зоны не называет Феликса виновным, не упоминает шкаф, смазку, 23:30; «утром» мастерская — по причине в записке Тарна; Вероника за кадром.

---

## 15. Вопросы левел-дизайнеру (spec v0.2 не менял)

1. **`LIB-03`: источник порядка.** В spec порядок «от старшего к младшему» нигде не виден в мире (только в решении и в подсказке «Порядок — по годам», которая сама почти решение). Добавила гравировку на изнанке планки: «Сначала — старшие.» / "Eldest first." (`lib.bar.inscription`), видна после `LIB-02` в `DLG-LIB-017`. Прошу внести в 6.5 «Источники» и в роспись планки (слой текста, класс B). Подсказка `-P1` заменена на навигационную (`-P2` ведёт к гравировке).
2. **`LIB-02` опережает знание.** Spec 6.3 и 8.2: «страница "Знаки двери мастерской"» и карточка «Знаки двери мастерской» сразу после `LIB-02`. Что это знаки двери, игрок узнаёт только из `DOC-PATH-002` (бриф 28). Предлагаю: после `LIB-02` — «Хроника мастерской: четыре знака под Совой» (`card.cl_workshop_signs`), после записки — заголовок `card.cl_workshop_signs.door`.
3. **Год рождения Вероники (14.1 п. 9) — решено: галерея.** Нужно до росписи: (а) дата холста портрета Тарна — слой по values, новый ключ `PZ-MUS-02.all.veronica_year` = 1893 [ТЕСТ], **release — 1892** (v1.1, канон — библия 4, Тарн). Ей 38 на 15 октября 1931 в обеих сборках: в тесте день рождения до 15 октября, в релизе после. Поэтому месяц и день рождения Вероники и число «38» рядом с годом нигде в игре не ставить. Ни 1891, ни 1894 не годятся. Тарну на холсте 32 / 31, «молодой»; (б) закреплённая табличка `gal.plaque.tarn` (слой, [LOC-IMG]); (в) автоснимок `SNAP-GAL-TARN` при `DLG-GAL-003/004` (источник для акта IV, как источники дальних связей — сохраняется сам); (г) `puzzle-list` `MUS-02`: «год рождения Вероники — портрет Тарна в галерее», не «альбом или галерея».
4. **Книга выдачи:** в строках нужно название тома (`loan.title.*`), иначе «Строительные планы» в карточке не опираются на мир. Прошу поле `title_key` в `PZ-LIB-01.<lvl>.loan_entries`; набор названий — 7.1 (20 штук на С). Шаблон строки — `doc.lib.loanbook.row`.
5. **[Закрыт, spec v0.3: AN4 1760, AN8 1826, полосы «молодой / в возрасте»]** **`GAL-01`, возрастные полосы.** В таблице 6.4 AN2 в 55 лет — «пожилая», а полоса «средних лет» = 36–55; AN8 в 36 — на самой границе; правило «запас ≥ 6 лет» не выполнено. Единственности это не ломает (возраст нужен только чтобы развести 1801 и 1817: 43/38 против 27/21), но приёмка «3 человека называют возраст» на AN2 и AN8 даст разнобой. Предлагаю: возраст на портрете использовать только как «молодой / не молодой» (≤ 35 / ≥ 36) или сдвинуть годы AN2 и AN8.
6. **`DOC-JUL-IOUS`:** «расписки на столе» у должника быть не может — расписки хранят кредиторы. Сделала «требования кредиторов» (клуб, портной, ломбард), ID прежний; `DLG-JULR-004` по этому.
7. **Новые значения-декор:** `PZ-JUL-01.all.debts.club / tailor / pawn` для тетради долгов (в загадках не участвуют; release может совпадать с test).
8. **`DLG-BIL-010`:** в spec «Четыре числа до ста», а на Л кода три числа. Текст без числа.
9. **`JULIAN.board`:** «старше меня» убрано — оно подсказывало, что лишние струны не партия. Теперь «Сам собирал, сам и считал» + «партию не трогайте».
10. **Сюжетные часы в репликах:** `DLG-EVE-001` («шесть»), `DLG-SUP-002` и `DLG-KIT-240` («семь»). Значит, `EV-EVENING-1.all.clock` и `EV-SUPPER-BELL.all.clock` в release те же (18:00, 19:00) — это не значения загадок.
11. **`JUL-01` на С:** скобки «1.»/«2.» (вольты) — нотная грамота, не всем известная. Решаемо и без неё: по числу колёсиков (5) из четырёх отмеченных тактов повторяется ровно один, и «1.» над тактом 6 подсказывает, какой выпадает. Если тестировщик застрянет — предлагаю пометку учителя под скобками (рисунок «1×» / «2×», без слов).
12. **Тема Марты** `MARTHA.doctor` → `MARTHA.upstairs` «Кто наверху?»: Клара могла не слышать о докторе (тема `KIT-080` зоны 2 необязательна). Ответ даёт и Иду, и доктора, и где его дверь (`DOCDOOR-002`). Темы `pantry` и `nursery` открываются после касания этих дверей (иначе Клара спрашивает о том, чего не видела).
13. **Новые ID** (добавить в spec 9 и в данные): `DLG-LIB-021`, `DLG-GAL-004`, `DLG-GAL-005-H`, `DLG-GAL-006`, `DLG-JULT-002`, `DLG-JULR-006`, `DLG-JULR-009`, `DLG-BIL-008B`, `DLG-BIL-009`, `DLG-JCONF-013`, `DLG-JCONF-014-H`, `DLG-STUDY-103`, `DLG-DOCDOOR-002`, `DLG-KIT-200…202` (новый смысл), `LOGIC-LIB-02-E`, `LOGIC-BIL-01-H`, `HINT-NAV-LIB03-M-BAR`, `HINT-NAV-END3-M-*` (разбиты на 4 ID), `FB-*` раздела 10.2. Порядок признания — 4.4.
14. **Ида за дверью:** в spec 7.2 «голос и портрет в рамке диалога». Подпись говорящего — `ui.speaker.voice_door` (как Феликс до приоткрытия): Клара не видела Иду. Портрет в рамке при этом выдаёт лицо раньше встречи — оставить ли силуэт?
15. **`DLG-SUP-001`** — звук без реплики; субтитр — `sfx.supper_bell`.
16. **Обманки `GAL-01` на С:** причина («таблички есть, портретов нет») — только в `DLG-GAL-005-H` после решения. Надпись в ящике выдала бы, какие таблички лишние.
17. **Феликс (14.1 п. 10):** реплика изменена на непроверяемую ложь («отдал хозяину в руки»). Факт `fact.felix.plans` с `carry: true` для `CASE-02` — как в spec.
19. **[Закрыт: `fact.felix.name`, решение директора]** **Имя «Феликс Ром»** в `DLG-LIB-030` и `q.fr`: Клара связывает «Ф.Р.» с секретарём. Полное имя звучит в необязательных темах (`FOUNT-023` «Кто вы?», Марта «Кто ночевал?»). Прошу проверить, что имя есть в карточке «Люди → Феликс» с первой встречи у фонтана на всех уровнях. Если нет, то `LIB-030` нужно заменить на «"Ф.Р." — чьи это инициалы?».
20. **`DLG-JULDOOR-001/B/C`** (v1.2) — ID взят из данных каркаса (`viewpoints.yaml`, дверь Юлиана до П22), в spec 9 его нет. Прошу внести в 9.x: дверь `GAL-1 → JUL-1`, до `GT-P22`, по кругу a–b–c. Реплики рассчитаны на то, что Юлиан в это время сидит на скамье в галерее (с `EV-EVENING-1` до П22 — так по 2.1 и 7.2). `001C` ведёт к поводу (расписке), не называя его.
21. **Подписи на плане второго этажа** (`room.doc`, `room.ida`): «Комната доктора» на плане до темы «Кто наверху?» нарушила бы правило знания (как `DLG-DOCDOOR-001*`). Сейчас обе — «Западная / Восточная гостевая». Если движок умеет менять подпись по флагу, после `MARTHA.upstairs` можно показывать «Комната доктора» / «Комната Иды» (ключи дам). «Детская» оставлена: на старом плане дома комната подписана, иначе Кларе не с чего спрашивать Марту о ней. То же правило к `exit.to_julian` и `room.jul` до первого разговора с Юлианом — мелочь, оставила: он сидит у самой двери.
22. **Подписи экранов загадок не должны решать за игрока** (13.1б): (а) `pz3.face_front` было «Лицевая (сова к себе)» — на С сторону выводят по точке (spec 6.3), слово выдавало ответ; теперь «Сторона 1 / 2», а какая лицевая, игрок видит на рисунке карточки; (б) `pz3.marks_elsewhere` было «те же ноты в других тактах» — это сам вывод `JUL-02` на С; теперь «Другие такты»; (в) `pz3.hall_dial` содержал толкование окошек — теперь только заголовок, окошки — рисунок; (г) `pz3.shelf_row` + раздел дублировали «Усадьбу» — теперь «Полка раздела · Усадьба · №». (д) RU: `pz3.young` / `pz3.older` стоят после «мужчина, » / «женщина, », поэтому без рода: «в молодости / в возрасте».
23. **`DLG-JULB-001B/C`**: тексты есть в 4.4 с v1.0 и в `lines_zone3.yaml`, но в `npcs.yaml` (`BILJUL.farewell`) подключена только `001`. По spec 9 («после признания, по кругу») нужен круг a–b–c — это правка данных/движка, не моя.
18. **[Закрыт: новый смысл, spec v0.3 6.2]** **`FB-LIB01-E1`:** на Л заместителя нет (в Л отсутствует только 09), строка на Л не сработает. Оставить её для Н как пояснение при сбросе «уверенности» — или убрать.
