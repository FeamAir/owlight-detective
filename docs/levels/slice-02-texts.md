# Зона 2 «Дом, первый этаж, акт I» — тексты RU/EN

Статус: **v1.0, утв. сценаристом 30.11.2026** (основание — решения директора `docs/round-tables/2026-11-30-zone2.md`; черновик — `2026-11-30-zone2/writer.md`). Механика, ID узлов и значения — `docs/levels/slice-02-spec.md` (левел-дизайн). Если ID здесь и в spec разойдутся, ID берётся из spec, текст — отсюда (раздел 13 — что согласовать).
Опоры: библия v6.3 (3, 4, 6.1–6.8, 7.2–7.5, 13.1–13.8), `slice-01-spec.md` v1.4 (формат раздела 4, 7.3), `test-set-01.md` (карточки головоломок).

## 0. Правила файла

- **Формат строк для `sync_lines_from_spec.py`.** Таблицы реплик: `ID | Контекст | RU | EN | Заметка`. ID — только префиксы `DLG-`, `FB-`, `LOGIC-`, `HINT-`, `REACT-` (иначе скрипт строку не увидит). RU — в «ёлочках», EN — в "прямых кавычках"; внутри RU цитата — "прямые", внутри EN — 'одинарные'. Символа `|` в текстах нет. Говорящий и эмоция — в столбце «Контекст» (скрипт ставит по умолчанию `CLARA` / `thought`; программист правит `speaker_id`, `emotion`, `style` по контексту).
- **Строки интерфейса и документы** (`ui/strings.yaml`, без аудио) — отдельные таблицы `Ключ | Где | RU | EN | Заметка`, тексты без кавычек; перевод строки в документах — `\n`.
- **Голос Клары** (библия 3, 13.8): мысли от первого лица, в женском роде; самолюбование — не чаще одной реплики из пяти в локации, всегда с поправкой; в акте I Клара не говорит «подстава» и не исключает, что Тарн сделал всё сам. Проверка по локациям — раздел 12.
- **EN** — британская орфография, "Miss West", слуги о Тарне — "the master". Имена: Clara West, Aurelius Tarn, Martha, Veronica, Felix Rom, Julian, Dr Cord, Ida; сова — Midnight.
- **Схема ID.** `DLG-HALL-001…008` — вход; `DLG-HALL-010+`, `DLG-CORR-*`, `DLG-LIV-*`, `DLG-DIN-100+`, `DLG-KIT-100+`, `DLG-STUDY-*` — осмотр; `DLG-KIT-001…099` — Марта на кухне (`090+` — прощание); `DLG-VER-*`, `DLG-FELIX-*`, `DLG-BILJ-*`, `DLG-P21-*` — персонажи. Повтор у двери — суффиксы `B`, `C` (по кругу b, c, b, c…), варианты по уровню — `-E` / `-N` / `-H`. Утверждённые раньше реплики (библия 13.x) повторены здесь с тем же ID и текстом, чтобы скрипт взял их из одного файла.
- **Пометки:** [ТЕСТ] — тестовое значение (в релизе — из `values`); {param} — подстановка движка; [LOC-IMG] — текст на картинке.

---

## 1. Вход в дом (`EV-ZONE2-ENTER`)

После `PORCH-040/041` и тапа по парадной с ключом: затемнение, VP-HALL-1 лицом к напольным часам, Марта с чемоданом справа. Звук: тиканье из всех комнат, большие часы молчат.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-001 | VP-HALL-1 · МАРТА (neutral) | «Вот и дом. Чемодан пусть постоит у лестницы.» | "Here's the house. Your case can wait by the stairs." | чемодан стоит у лестницы до П21 |
| DLG-HALL-002 | КЛАРА (мысли, thoughtful) | «Тикает отовсюду. Кроме самых больших часов.» | "Ticking from every room. Except the biggest clock." | |
| DLG-HALL-003 | МАРТА (neutral) | «Хозяин их остановил на прошлой неделе. Сказал: пусть отдохнут.» | "The master stopped it last week. Said it could do with a rest." | библия 6.1 «Часы пусть отдохнут»; 7-е — за неделю с лишним до 15-го |
| DLG-HALL-004 | ВЕРОНИКА у телефона (guarded), субтитр без портрета | «…Нет. Встречу переносим. Не по телефону.» | "…No. We'll move the meeting. Not over the telephone." | ложный след (Гримм, акт IV), имени нет |
| DLG-HALL-005 | КЛАРА (мысли, calm) | «Великий сыщик входит в дом. Пока — в прихожую.» | "The great detective enters the house. The hall, for now." | единственное самолюбование холла, с поправкой |
| DLG-HALL-006 | переход: Марта ведёт в VP-CORR-1, лицом к двери кабинета · МАРТА (upset) | «Вот его дверь. Открывайте сами, я не стану.» | "That's his door. You open it — I won't." | смотреть через стекло террасы — не то же, что войти |
| DLG-HALL-007 | КЛАРА (calm) | «Спасибо, Марта. Я осторожно.» | "Thank you, Martha. I'll be careful." | |
| DLG-HALL-008 | МАРТА (neutral), уходит на кухню вне поля зрения | «Я на кухне. Про звонок не забудьте.» | "I'll be in the kitchen. Don't forget the bell." | повтор крючка `PORCH-041` |

Затем первое касание двери кабинета → `DLG-CORR-003` → `EV-STUDY-OPEN` → `DLG-FELIX-001…004` (4.3) → вход в кабинет.

---

## 2. Осмотр по точкам обзора

Все — КЛАРА (мысли), при первом осмотре; повтор — долгим нажатием. Новых фактов нет: только то, что видно. Где реплика зависит от состояния, условие — в «Контексте».

### 2.1. VP-HALL-1 «Холл»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-010 | напольные часы; нет ни груза, ни ключа завода | «Большие часы молчат. Маятник без груза, ключа завода нет.» | "The big clock is silent. No bob on the pendulum, no winding key." | направление к `LIV-02`, `DIN-01` без адреса |
| DLG-HALL-010B | часы; груз есть, ключа нет | «Груз у меня. Теперь нужен ключ завода.» | "I have the bob. Now I need the winding key." | |
| DLG-HALL-010C | часы; ключ есть, груза нет | «Ключ завода есть. А маятнику нужен груз.» | "I have the winding key. The pendulum still needs its bob." | |
| DLG-HALL-010D | часы после `HALL-01` | «Идут. Ровно, как пульс.» | "Going. Steady as a pulse." | не повторяет `REACT-HALL01-1` |
| DLG-HALL-011 | картина «Сова над озером» (LL-2, автоснимок) | «"Сова над озером". Звёзды, луна, сова смотрит в сторону. Тарн верен себе.» | "'Owl over the Lake'. Stars, a moon, an owl looking aside. Tarn, true to form." | числа звёзд в тексте нет — только на картине |
| DLG-HALL-012 | расписание автобуса у телефона (автоснимок) | «Расписание автобуса: в город и обратно, остановка у ворот. Последний — поздно вечером.» | "A bus timetable: to town and back, stopping at the gate. The last one runs late in the evening." | время — только на картинке (класс A); значения — 5.6 |
| DLG-HALL-013 | телефон общей линии | «Телефон. Инспектору пока нечего сказать.» | "The telephone. Nothing to tell the inspector yet." | |
| DLG-HALL-016 | вешалка | «Вешалка: пальто гостей, зонты. Светлого пальто Тарна здесь нет.» | "The coat stand: guests' coats, umbrellas. No pale coat of Tarn's here." | копия к `KIT-051` (Тарн вешает своё в алькове) |
| DLG-HALL-017 | зеркало | «Зеркало. Берет съехал набок. Поправлю — и за дело.» | "A mirror. My beret's slipped. Straighten it — and back to work." | силуэт Клары (библия 4) |
| DLG-HALL-018 | чемодан у лестницы | «Мой чемодан. Подождёт, пока не станет ясно, где мне ночевать.» | "My case. It can wait until I know where I'm sleeping." | |

Двери холла (библиотека, лестница) — раздел 3.

### 2.2. VP-CORR-1 «Восточный коридор»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CORR-002 | окно на башню | «Из окна видна башня. Циферблат тёмный, стрелок не разобрать.» | "The tower, through the window. A dark clock face; the hands can't be made out." | библия 7.4 (2): время башни в акте I не задаётся |
| DLG-CORR-003 | дверь кабинета, первое касание с ключом (→ `EV-STUDY-OPEN`) | «Ключ "Кабинет". Посмотрим, тот ли.» | "The key tagged 'Study'. Let's see if it's the right one." | ключ исчезает после применения |

Дверь кабинета секретаря (П27) — раздел 3.

### 2.3. VP-LIV-1 «Гостиная: камин»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-001 | первый вход в гостиную | «Гостиная. В рамке изразцов у камина — пустые гнёзда.» | "The drawing room. The tile frame round the fireplace has empty sockets." | нехватка видна до первого тапа |
| DLG-LIV-002 | корзина для дров с изразцами | «Изразцы в корзине для дров, завёрнуты в газету от седьмого октября. Не выпали — их сняли. Аккуратно.» | "Tiles in the log basket, wrapped in a newspaper from the seventh of October. They didn't fall out — they were taken down. Carefully." | причина в мире (решение 4); кто снял — не сказано |
| DLG-LIV-003 | рамка после `LIV-01` | «Знаки на своих местах. Таблица — в блокноте.» | "The signs are back in place. The table's in my notebook." | |
| DLG-LIV-004 | шкатулка на каминной полке | «Тяжёлая шкатулка. Пустая, а внутри что-то перекатывается.» | "A heavy box. Empty — yet something rolls about inside." | вопрос `Q-BOX` |
| DLG-LIV-005 | `LIV-02`, этап 3, шкатулка перевёрнута; Л и Н | «Где-то я уже видела это дно… Не в альбоме ли?» | "I've seen this base somewhere… In the album, perhaps?" | test-set, риски |
| DLG-LIV-005-H | то же, С | «Розетки. Нажать какие-то из них.» | "Rosettes. Some of them must be pressed." | |
| DLG-LIV-006 | шкатулка после `LIV-02` | «Пустая шкатулка. Теперь — по-настоящему.» | "An empty box. Truly empty, now." | |
| DLG-LIV-007 | зеркальце на полке (взять) | «Карманное зеркальце. Лёгкое — возьму с собой.» | "A pocket mirror. Light enough to take along." | назначение не названо |
| DLG-LIV-008 | кочерга (взять) | «Кочерга. Тяжёлая. Возьму, мало ли что.» | "A poker. Heavy. I'll take it, just in case." | в зоне не нужна |

### 2.4. VP-LIV-2 «Гостиная: у окна»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-010 | фотоальбом, первый осмотр | «Семейный альбом. Свадьба, фабрика, пикник у озера…» | "The family album. A wedding, the factory, a picnic by the lake…" | |
| DLG-LIV-011 | снимок со шкатулкой (в «Снимки», можно вращать) | «Тарн, ещё без седины, у этого камина. Девочка на коленях — и та самая шкатулка, дном к объективу.» | "Tarn, not yet grey, by this very fireplace. A little girl on his knee — and that same box, base to the camera." | имени девочки нет |
| DLG-LIV-011-H | С: второй снимок со шкатулкой | «Ещё один снимок со шкатулкой.» | "Another photo with a box." | не говорит «другая» |
| DLG-LIV-012 | рамка с копией снимка мастерской | «"Мастерская". Тот же снимок, что в альбоме? Почти.» | "'The Workshop'. The same photo as in the album? Almost." | приглашение к бонусу `LIV-03` |
| DLG-LIV-013 | шнур звонка до `KIT-01` | «Шнур звонка. Дёргаю — тишина.» | "The bell pull. I tug it — nothing." | ведёт к `KIT-01` |
| DLG-LIV-013B | шнур после `KIT-01` | «Шнур снова работает. Где-то на кухне поднялся флажок.» | "The bell pull works again. Somewhere in the kitchen, a flag's gone up." | |

Отличия `LIV-03` (касание на любом из двух снимков; счётчик — 11):

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-LIV-040 | главное отличие, все уровни | «На оригинале у верстака второй мастер. На копии — пустое место.» | "In the original there's a second craftsman at the bench. In the copy — an empty space." | решает задачу |
| DLG-LIV-041 | вывеска над дверью, все уровни | «Над дверью другая вывеска.» | "A different sign over the door." | |
| DLG-LIV-042 | часы на стене, все уровни | «Часы на стене показывают другое время.» | "The wall clock shows a different time." | стрелки на снимке не читаются как данные |
| DLG-LIV-043 | цифры на ящике, Н и С | «Цифры на ящике не те.» | "The figures on the crate don't match." | |
| DLG-LIV-044 | кошка на подоконнике, Н и С | «На подоконнике кошка. На копии её нет.» | "A cat on the windowsill. Not on the copy." | |
| DLG-LIV-045 | тень от лампы, С | «Тень от лампы легла иначе.» | "The lamp's shadow falls differently." | |
| DLG-LIV-046 | отражение в окне, С | «В окне отражение. На копии стекло пустое.» | "A reflection in the window. On the copy, the glass is blank." | |

Двери гостиной (салон, оранжерея) — раздел 3.

### 2.5. VP-DIN-1 «Столовая»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-DIN-100 | первый вход | «Столовая. Буфет с чашками — в ряду одно пустое место.» | "The dining room. A dresser full of cups — with one gap in the row." | |
| DLG-DIN-101 | замок нижней дверцы буфета | «Нижняя дверца буфета: замок из трёх колец с узорами. Как каймы чашек.» | "The dresser's lower door: a lock of three patterned rings. Like the borders on the cups." | |
| DLG-DIN-102 | ряд чашек | «Пять чашек, у каждой своя кайма. Шестое блюдце пустое.» | "Five cups, each with its own border. The sixth saucer is empty." | |
| DLG-DIN-103 | карточки рассадки (LL-6, автоснимок) | «Карточки рассадки со вчерашнего ужина. Их так и не убрали.» | "Place cards from last night's dinner. Nobody's cleared them away." | почему — `DLG-KIT-071` |
| DLG-DIN-104 | буфет после `DIN-01` | «Дверца открыта. Бархат пустой — ключ у меня.» | "The door's open. The velvet's bare — the key's with me." | |
| DLG-DIN-105 | замок, если `CL-STUDY-CUP` ещё нет (вопрос `Q-CUP`) | «Чей узор ждёт этот замок? Чьей чашки здесь нет?» | "Whose pattern does this lock want? Whose cup is missing?" | ведёт к теме «Чашки» и в кабинет |

Дверь бильярдной — раздел 3 (Юлиан).

### 2.6. VP-KIT-1 «Кухня»

При первом входе Марта сама начинает `DLG-KIT-001…004` (4.1).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-101 | щит звонков до `KIT-01` | «Щит звонков. Флажок "Гостиная" опущен.» | "The bell board. The 'Drawing room' flag is down." | виден от входа |
| DLG-KIT-101B | щит после `KIT-01` | «Все флажки подняты. Щит в порядке.» | "All the flags are up. The board's in order." | |
| DLG-KIT-102 | оборот щита, первое открытие | «На обороте — доска с латунными перемычками. Рукой Тарна: "звонки — по меди".» | "On the back, a board of brass links. In Tarn's hand: 'bells — follow the copper'." | подпись Тарна — строка `pz.kit01.note` |
| DLG-KIT-103 | хозяйственная книга | «Хозяйственная книга. Марта записывает всё — до кроны и до минуты.» | "The household book. Martha writes everything down — to the crown and to the minute." | готовит строки 20:00 и 21:00 |
| DLG-KIT-104 | прейскурант и почтовые сборы | «Прейскурант лавки и почтовые сборы. На гвозде у двери.» | "The shop's price list and the postal rates. On a nail by the door." | ловушку керосина не называет |
| DLG-KIT-105 | кошелёк на хозяйство | «Кошелёк на хозяйство: купюры, монеты, квитанции.» | "The housekeeping purse: notes, coins, receipts." | |
| DLG-KIT-106 | чайник | «Хозяйский чайник со вчерашнего вечера. На дне тёмный осадок. Пахнет горько.» | "The master's teapot, left from last night. Dark sediment at the bottom. It smells bitter." | ветка Ф-I-1; тема `MARTHA.teapot` |
| DLG-KIT-107 | полка специй | «Полка специй. Одна баночка пустая и чистая.» | "A spice shelf. One jar is empty and clean." | баночка — единственная пустая прозрачная |
| DLG-KIT-108 | взять баночку | «Пустая баночка из-под специй. Возьму.» | "An empty spice jar. I'll take it." | |
| DLG-KIT-109 | С: баночка с остатками перца (взять для пробы) | «С перцем? Проба испортится — нужна чистая.» | "With pepper in it? That would spoil the sample — I need a clean one." | только С; отказ мира, не ошибка (директор) |
| DLG-KIT-110 | страница книги прочитана, кадка уже осмотрена (→ `CL-BARREL`) | «"Кадку у фонтана вылила" — в восемь вечера. А утром она была полна через край.» | "'Emptied the barrel by the fountain' — at eight in the evening. And by morning it was brimming over." | связь двух источников; порядок 1 |
| DLG-ALLEY-003B | VP-ALLEY-1, кадка, страница книги уже есть (→ `CL-BARREL`) | «Марта вылила её в восемь вечера. А теперь — через край.» | "Martha emptied it at eight last night. And now it's overflowing." | порядок 2; заменяет `ALLEY-003` |

Двери кухни (погреб, кладовая) — раздел 3.

### 2.7. VP-STUDY-1 «Кабинет: стол»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-001 | первый вход в кабинет | «Кабинет Тарна. Пустое кресло, чашка на столе. Будто он вышел на минуту.» | "Tarn's study. An empty chair, a cup on the desk. As if he'd stepped out for a minute." | |
| DLG-STUDY-002 | «Полночь» до `STUDY-02` | «"Полночь". Латунная сова, веки опущены. Как её разбудить? Тарн наверняка где-то это зарисовал.» | "Midnight. A brass owl, eyelids lowered. How to wake her? Tarn must have drawn it somewhere." | эскиз виден с того же экрана |
| DLG-STUDY-003-E | эскиз под стеклом, Л | «Эскиз "Полночи" под стеклом. Части пронумерованы.» | "A sketch of Midnight under the glass. The parts are numbered." | |
| DLG-STUDY-003 | эскиз под стеклом, Н и С | «Эскиз "Полночи" под стеклом. Часть номеров закрыло кольцо от чашки.» | "A sketch of Midnight under the glass. A cup ring has covered some of the numbers." | |
| DLG-STUDY-004 | «Полночь» после `STUDY-02` | «Глаза горят янтарём. Своё "Полночь" сказала.» | "Her eyes glow amber. Midnight has said her piece." | |
| DLG-STUDY-005 | чашка Тарна (→ `CL-STUDY-CUP`) | «Чашка Тарна. Кайма: листья, совиные глаза, зубцы. На дне — горький осадок.» | "Tarn's cup. Its border: leaves, owl eyes, gear teeth. Bitter sediment at the bottom." | остаток холодного чая — «собрать осадок со дна» |
| DLG-STUDY-020-E | чашка или чайник без баночки, Л | «Это надо сохранить. Нужна чистая баночка — на кухне есть полка специй.» | "I should keep this. I need a clean jar — there's a spice shelf in the kitchen." | test-set `STUDY-01` |
| DLG-STUDY-020-N | то же, Н | «Это надо сохранить. Нужна чистая баночка.» | "I should keep this. I need a clean jar." | на С реплики нет |
| DLG-STUDY-022 | вторая ёмкость после пробы | «Проба уже есть.» | "I already have a sample." | и чашка, и чайник |
| DLG-STUDY-006 | бювар | «Промокашка. Отпечатки букв — задом наперёд.» | "The blotter. The letters are printed backwards." | затем `DLG-GLASS-001`, если не звучала у журнала |
| DLG-STUDY-007 | эскиз изразцов (→ `CL-SIGNS-1`, ветка Ф-I-2) | «Эскиз изразцов камина. Знаки, точки, цвета — и стороны света.» | "A sketch of the fireplace tiles. Signs, dots, colours — and the points of the compass." | |
| DLG-STUDY-008 | папка с вырезками, первый осмотр | «Папка с вырезками. Пожар на складе, подлог на сорок тысяч… Это мои дела.» | "A folder of cuttings. A warehouse fire, a forty-thousand fraud… These are my cases." | затем документы 5.1 |
| DLG-CLIP-001 | после `DOC-CLIP-001` | «Это же я.» | "That's me." | утв. (библия 13.4) |
| DLG-CLIP-002 | сразу после `CLIP-001` | «Двадцать шесть лет в одной папке с моими делами.» | "Twenty-six years, in one folder with my cases." | утв. (библия 13.4), EN — новый |
| DLG-CLIP-003 | сразу после `CLIP-002` | «Мог бы и написать. Хоть строчку за двадцать шесть лет.» | "He could have written. One line in twenty-six years." | библия 3: сначала раздражение |
| DLG-CLIP-004 | после `DOC-CLIP-004` (некролог) | «Некролог тысяча девятьсот второго года. Зачем Тарн хранит его рядом с моими делами?» | "An obituary from nineteen-oh-two. Why does Tarn keep it with my cases?" | вопрос, без вывода |
| DLG-STUDY-009 | фотография Тарна на столе | «Тарн на снимке: белая грива, насмешливый взгляд. Таким я его и помню.» | "Tarn in the photograph: white mane, amused eyes. Just as I remember him." | тёплый бит |
| DLG-STUDY-012 | дневник, раскрыт на последней странице | «Последняя запись — вчерашняя. К концу почерк расползается.» | "The last entry is yesterday's. Towards the end the writing sprawls." | затем `DOC-DIARY-1014` |
| DLG-STUDY-013 | после `DOC-DIARY-1014` | «"Девочка с ярмарки" — это обо мне. А последняя строка обрывается на полуслове.» | "'The girl from the fair' — that's me. And the last line breaks off mid-word." | наблюдение, не вывод |
| DLG-STUDY-031 | после записки `DOC-PATH-000`, если `HALL-01` уже решена | «"Верните им голос". Часы уже бьют. Выходит, Совиный путь я начала, не зная о нём.» | "'Give it back its voice.' The clock already strikes. So I'd started the Owl Path without knowing it." | решение 4: `HALL-01` без `CL-OWLPATH-1`; цель `G-05` в этом случае не ставится |

### 2.8. VP-STUDY-2 «Кабинет: альков»

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-STUDY-010 | альков | «Постель не тронута. У изголовья два пустых крючка.» | "The bed hasn't been slept in. Two empty hooks by the headboard." | копия к `KIT-051`: пальто и шляпа висели здесь |
| DLG-STUDY-014 | сейф | «Сейф. Кода я не знаю. Пока.» | "A safe. I don't know the code. Yet." | акт II |
| DLG-STUDY-015 | книжный шкаф | «Книжный шкаф во всю стену: часы, механика, звёзды.» | "A bookcase the length of the wall: clocks, mechanics, stars." | о щели и смазке — ни слова (акт V) |
| DLG-STUDY-016 | стеклянная дверь террасы, изнутри (П19) | «Стеклянная дверь на террасу. Изнутри открывается — короткий путь на аллею.» | "The glass door to the terrace. It opens from inside — a short cut to the drive." | |
| DLG-ALLEY-012D | VP-ALLEY-1, терраса снаружи после П19 | «Терраса кабинета. Дверь я открыла изнутри — так короче.» | "The study terrace. I opened the door from inside — it's quicker this way." | заменяет `ALLEY-012/B/C` после П19 |

Смежная дверь к секретарю (П26) — раздел 3.

---

## 3. Запертые двери и границы зоны (3 фразы по кругу)

Первое касание — основная (a), дальше b, c, b, c… Касание, пока реплика звучит, игнорируется. Все — КЛАРА (мысли), кроме `DLG-BILJ-005`.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-HALL-015 | библиотека (П20) без ключа, a | «Библиотека. Заперто, скважина под старинный ключ.» | "The library. Locked — an old-fashioned keyhole." | «скважина» = метка ключа |
| DLG-HALL-015B | b | «В скважину видны корешки книг. И только.» | "Through the keyhole: the spines of books. Nothing more." | |
| DLG-HALL-015C | c | «Ключ от библиотеки где-то в доме. Тарн бы не запер её навсегда.» | "The library key is somewhere in the house. Tarn wouldn't lock it up for good." | без адреса |
| DLG-HALL-014 | лестница (П21) до события, Вероника рядом, a | «Наверху гости. Без слова Вероники — неловко.» | "Guests upstairs. Not without Veronica's word." | метка «ладонь» |
| DLG-HALL-014B | b | «Вероника стоит у лестницы, как часовой. Без спроса я не поднимусь.» | "Veronica stands by the stairs like a sentry. I won't go up without asking." | |
| DLG-HALL-014C | c | «Лестница никуда не денется. Гости наверху — тоже.» | "The stairs aren't going anywhere. Nor are the guests." | |
| DLG-BILJ-005 | бильярдная (П16), дверь приоткрыта, a · ЮЛИАН (smile), голос из-за двери | «Не сейчас, прошу. Я как раз проигрываю сам себе.» | "Not now, please. I'm busy losing to myself." | граница зоны; одна реплика Юлиана |
| DLG-BILJ-005B | b | «Юлиан занят партией с самим собой. Не буду мешать — пока.» | "Julian's busy with a game against himself. I won't interrupt — for now." | |
| DLG-BILJ-005C | c | «Бильярдная подождёт. И Юлиан, похоже, тоже.» | "The billiard room can wait. So, it seems, can Julian." | |
| DLG-LIV-030 | музыкальный салон (П17), граница, a | «Музыкальный салон. Музыку оставлю на потом.» | "The music room. The music can wait." | плашка `[срез]` |
| DLG-LIV-030B | b | «Ноты подождут. Дело — нет.» | "The notes can wait. The case can't." | |
| DLG-LIV-030C | c | «Пианола и шкатулки молчат. Пусть пока молчат.» | "The pianola and the music boxes are silent. Let them be, for now." | |
| DLG-LIV-031 | оранжерея (П11), a | «Стеклянная дверь в оранжерею разбухла от сырости. Не открыть.» | "The glass door to the orangery has swollen with the damp. It won't open." | заготовка `CONS-01` (акт II) |
| DLG-LIV-031B | b | «Силой тут не взять: стекло лопнет раньше, чем дверь.» | "Force won't do it: the glass would go before the door." | |
| DLG-LIV-031C | c | «За стеклом зелень и лейки. Войду, когда придумаю как.» | "Greenery and watering cans behind the glass. I'll get in once I work out how." | |
| DLG-CORR-010 | кабинет секретаря (П27), до `EV-STUDY-OPEN`, a | «Кабинет секретаря. Заперто, за дверью шуршат бумаги.» | "The secretary's office. Locked; papers rustling behind the door." | после `EV-STUDY-OPEN` касание → разговор с Феликсом (4.3) |
| DLG-CORR-010B | b | «Феликс у себя. Сначала — кабинет Тарна.» | "Felix is in. Tarn's study first." | |
| DLG-CORR-010C | c | «Ключи — всё к нему. И от этой двери, разумеется.» | "Keys all go to him. This door's included, naturally." | эхо `INTRO-023`, читается и без неё |
| DLG-STUDY-011 | смежная дверь к секретарю (П26), a | «Дверь к секретарю. Заперто. Скважина плоская, странная.» | "The door through to the secretary's. Locked. A flat, odd keyhole." | замок под пластину (библия 6.2) |
| DLG-STUDY-011B | b | «Ключа под такую скважину я не видела. Скорее пластина, чем ключ.» | "I've never seen a key for a slot like that. More a plate than a key." | готовит П26 (акт IV) |
| DLG-STUDY-011C | c | «С той стороны — кабинет Феликса. С этой — тишина.» | "Felix's office lies beyond. On this side — silence." | |
| DLG-KIT-120 | погреб (П24) до `KIT-01`, a | «Дверь в погреб. Заперто. Ключ, надо думать, у Марты на поясе.» | "The cellar door. Locked. The key's on Martha's belt, I'd imagine." | связка на поясе — портрет Марты |
| DLG-KIT-120B | b | «Из-под двери тянет холодом и сыростью.» | "Cold, damp air seeps from under the door." | |
| DLG-KIT-120C | c | «Погреб подождёт. Вино мне сейчас ни к чему.» | "The cellar can wait. I've no need of wine just now." | |
| DLG-KIT-120D | погреб после `KIT-01`, заменяет a | «Лишний провод уходит туда, вниз. А погреб заперт. Запомню.» | "The spare wire runs down there. And the cellar's locked. I'll remember that." | вопрос `Q-WIRE`; b, c — те же |
| DLG-KIT-121 | кладовая, a | «Кладовая на замке. Марта своё хозяйство бережёт.» | "The pantry's locked. Martha guards her stores." | открывается вечером дня 1 (акт II) |
| DLG-KIT-121B | b | «Пахнет яблоками и мылом. И только.» | "A smell of apples and soap. Nothing more." | |
| DLG-KIT-121C | c | «В кладовую — только вместе с Мартой.» | "The pantry — only with Martha." | |

Самолюбования в дверях нет. Конец зоны (библиотека с ключом, лестница после П21) — экран, строки `UI-END2-*` (11).

---

## 4. Разговоры

Экран тем — как в зоне 1 (`slice-01-spec` 4.2): вступление один раз, кнопки ≤ 18 знаков RU, прощание всегда, обязательных тем нет. Невыбранные темы ворот и крыльца переезжают к Марте на кухню. Подписи тем — 4.6.

### 4.1. Марта — кухня (VP-KIT-1, с первого входа до конца зоны)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-KIT-001 | вступление, первый вход · МАРТА (neutral) | «Без десяти девять я заваривала хозяину чай. Тут звонок: гостиная.» | "Ten to nine, I was brewing the master's tea. Then the bell: drawing room." | утв. (библия 13.7) |
| DLG-KIT-002 | вступление · МАРТА (neutral) | «Пошла туда — никого. Вернулась, налила чай и отнесла в кабинет.» | "I went. Nobody. Came back, poured the tea, took it to the study." | утв. |
| DLG-KIT-003 | вступление · МАРТА (upset) | «С тех пор флажок так и висит. А дёрнешь шнур в гостиной — тишина.» | "The flag's been down ever since. And pull the cord in there — nothing." | утв. |
| DLG-KIT-004 | вступление · КЛАРА (мысли, thoughtful) | «Звонили из пустой комнаты. Или не из комнаты?» | "A bell from an empty room. Or not from the room at all?" | утв.; цель `S-04` |
| DLG-KIT-010 | MARTHA.book (сразу) · МАРТА (neutral) | «Хозяин даёт на неделю, я записываю до кроны. Проверяйте, раз уж вы из страховой.» | "The master gives me the week's money, and I write down every crown. Check it, since you're from the insurers." | утв.; приглашение к `KIT-02` |
| DLG-KIT-011 | MARTHA.book · МАРТА (neutral) | «На почту хожу я. Что в письмах — не моё дело.» | "I'm the one who goes to the post. What's in the letters is none of my business." | утв. |
| DLG-KIT-012 | `KIT-02`: игрок назвал получателя по имени · КЛАРА (мысли, calm) | «Может быть. Но документы говорят только одно: знак.» | "Maybe. But the papers say only one thing: a mark." | утв. |
| DLG-KIT-020 | MARTHA.meter (страница книги получена) · МАРТА (neutral) | «Это служебный телефон, у господина Рома в кабинете. Хозяин велел каждый вечер списывать счётчик.» | "That's the works telephone, in Mr Rom's office. The master had me copy down the meter every evening." | LL-4; копия — заголовок строки в книге |
| DLG-KIT-021 | MARTHA.meter · КЛАРА (мысли, thoughtful) | «Тарн всё сверяет. Эта привычка мне нравится.» | "Tarn checks everything. I like that habit." | |
| DLG-KIT-030 | MARTHA.barrel (после `KIT-01`) · МАРТА (neutral) | «В восемь вылила. Хозяин за ужином сказал: к ночи польёт.» | "I emptied it at eight. The master said at dinner it'd rain by night." | решение 3 |
| DLG-KIT-031 | MARTHA.barrel · МАРТА (neutral) | «В книге записано. Я всё записываю.» | "It's in the book. I write everything down." | |
| DLG-KIT-032 | MARTHA.barrel · КЛАРА (мысли, thoughtful) | «Вечером пустая, утром через край. Ночью лило, и сильно.» | "Empty in the evening, brimming by morning. It poured in the night." | карточку не даёт (её даёт связь книги и кадки, 2.6) |
| DLG-KIT-040 | MARTHA.dinner (сразу) · МАРТА (neutral) | «Хозяин сказал за ужином: исправлю старую несправедливость. Нотариус приедет семнадцатого.» | "At dinner the master said: I'll put an old wrong right. The notary comes on the seventeenth." | копия — промокашка `STUDY-03` |
| DLG-KIT-041 | MARTHA.dinner · МАРТА (guarded) | «Вероника вспылила и ушла. Господин Юлиан опять просил денег.» | "Veronica flared up and left. Mr Julian asked for money again." | ложные следы акта II |
| DLG-KIT-042 | MARTHA.dinner · МАРТА (neutral) | «А без четверти восемь господин Ром при мне надел пальто.» | "And at a quarter to eight Mr Rom put on his coat in front of me." | 19:45 для `GATE-04` |
| DLG-KIT-043 | MARTHA.dinner · МАРТА (neutral) | «Сказал: в город, телеграмму нотариусу. Вернусь последним автобусом.» | "Said: into town, a telegram for the notary. Back on the last bus." | |
| DLG-KIT-044 | MARTHA.dinner · КЛАРА (мысли, calm) | «19:45. Время — это факт. Запишу чернилами.» | "19:45. A time is a fact. That goes down in ink." | факт «Люди → Феликс» (6.3) |
| DLG-KIT-050 | MARTHA.things (после П18) · КЛАРА (calm) | «Где Тарн держит пальто?» | "Where does Tarn keep his coat?" | |
| DLG-KIT-051 | MARTHA.things · МАРТА (neutral) | «В кабинете, в алькове. В прихожей он своё не вешает.» | "In the study, in the alcove. He never hangs his things in the hall." | новый факт мира (библия 7.4); копия — `STUDY-010`, `HALL-016` |
| DLG-KIT-060 | MARTHA.teapot (чайник осмотрен) · МАРТА (guarded) | «Хозяйский чайник я не трогала. Утром не до того было.» | "I haven't touched the master's teapot. No time this morning." | почему проба на кухне честна |
| DLG-KIT-070 | MARTHA.seating (карточки осмотрены) · КЛАРА (calm) | «Карточки на столе — со вчерашнего ужина?» | "The place cards on the table — from last night?" | |
| DLG-KIT-071 | MARTHA.seating · МАРТА (neutral) | «Да. Хозяин ставит их сам и сам снимает. Я не трогаю.» | "Yes. The master sets them out and takes them in himself. I don't touch them." | новый факт мира; почему LL-6 цела утром |
| DLG-KIT-080 | MARTHA.where (сразу) · МАРТА (neutral) | «Доктор и барышня Ида у себя наверху. Вероника велела не тревожить.» | "The doctor and Miss Ida are in their rooms upstairs. Veronica said not to disturb them." | почему наверх нельзя |
| DLG-KIT-081 | MARTHA.where · МАРТА (neutral) | «Господин Юлиан в бильярдной, как всегда. Господин Ром у себя, при бумагах.» | "Mr Julian's in the billiard room, as ever. Mr Rom's in his office, with his papers." | |
| DLG-DIN-001 | MARTHA.cups (столовая осмотрена) · МАРТА (neutral) | «У каждого в семье своя чашка. Хозяин и мне подарил.» | "Everyone in the family has their own cup. The master gave me one too." | утв.; единственная обязательная тема, копии — пустое место в буфете, чашка в кабинете |
| DLG-DIN-002 | MARTHA.cups · МАРТА (neutral) | «А свою он носит в кабинет.» | "His own he takes to the study." | утв. |
| DLG-KIT-090 | прощание · МАРТА (neutral) | «Я тут, при плите. Спрашивайте, если что.» | "I'll be here at the stove. Just ask." | |

Переезжают с крыльца без изменений: `DLG-PORCH-030…032` («Следы у тропы»). У Марты в зоне 2 нет темы «Погреб»: погреб — граница зоны (3).

### 4.2. Вероника — холл, у лестницы и телефона (с входа до П21)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-VER-001 | вступление · ВЕРОНИКА (guarded) | «Госпожа Вест. Я у телефона — жду звонков.» | "Miss West. I'm by the telephone — waiting for calls." | |
| DLG-VER-010 | VERONICA.police · ВЕРОНИКА (neutral) | «В восемь я звонила инспектору. Ответ вы знаете: двое суток.» | "At eight I rang the inspector. You know the answer: two days." | 6.2, 08:00 |
| DLG-VER-011 | VERONICA.police · КЛАРА (calm) | «А вы сами верите в прогулку?» | "And do you believe in the stroll yourself?" | |
| DLG-VER-012 | VERONICA.police · ВЕРОНИКА (guarded) | «Я верю в то, что можно доказать.» | "I believe in what can be proved." | условие П21 названо |
| DLG-VER-013 | VERONICA.police · КЛАРА (мысли, thoughtful) | «Доказательства. Значит, разговор у нас ещё будет.» | "Proof. Then we'll be talking again." | |
| DLG-VER-020 | VERONICA.upstairs (или касание лестницы при ней) · КЛАРА (calm) | «Можно подняться наверх?» | "May I go upstairs?" | |
| DLG-VER-021 | VERONICA.upstairs · ВЕРОНИКА (guarded) | «Наверху гости. Пока отец "просто гуляет", тревожить их не дам.» | "My guests are upstairs. While father is 'just out walking', I won't have them disturbed." | |
| DLG-VER-030 | VERONICA.meeting (после `HALL-004`) · КЛАРА (calm) | «Вы говорили по телефону о встрече?» | "You mentioned a meeting on the telephone?" | |
| DLG-VER-031 | VERONICA.meeting · ВЕРОНИКА (guarded) | «Дела фабрики. Они не ждут, даже сегодня.» | "Factory business. It doesn't wait, not even today." | ложный след (акт IV) |
| DLG-VER-032 | VERONICA.meeting · ВЕРОНИКА (guarded) | «Страховой это не касается.» | "That's no concern of the insurers." | |
| DLG-VER-040 | VERONICA.prints (после `ALLEY-01`) · ВЕРОНИКА (neutral) | «Утром я выходила к крыльцу, искала отца. К озеру — нет.» | "This morning I went out front, looking for father. Not down to the lake." | начало цепочки затоптано (6.2) |
| DLG-VER-090 | прощание · ВЕРОНИКА (neutral) | «Я буду здесь, у телефона.» | "I'll be here, by the telephone." | |

Переезжают с фонтана без изменений: `DLG-INTRO-021/022` («Ваш отец»). Тема «Это не прогулка» → сцена П21 (4.5).

### 4.3. Феликс — дверь кабинета секретаря (VP-CORR-1)

На каждом `FELIX-005` — портретная анимация: протирает пальцы платком (библия 4). Феликс в кабинет Тарна при Кларе не входит.

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-FELIX-001 | `EV-STUDY-OPEN`, один раз; выходит в коридор · ФЕЛИКС (smile) | «Открыли? Хозяин и мне кода от ящика не сказал.» | "You got it open? The master didn't give even me the code to the box." | следит за Кларой (6.2) |
| DLG-FELIX-002 | то же · КЛАРА (calm) | «Ящик ждал гостя с поезда.» | "The box was waiting for the guest off the train." | |
| DLG-FELIX-003 | то же · ФЕЛИКС (smile) | «Тогда поздравляю, госпожа Вест. Не буду мешать.» | "Then congratulations, Miss West. I won't be in your way." | уходит к себе |
| DLG-FELIX-004 | то же · КЛАРА (мысли, thoughtful) | «Улыбается вежливо. А глаза — считают.» | "A polite smile. The eyes are doing sums." | |
| DLG-FELIX-005 | вступление, касание его двери после `EV-STUDY-OPEN` · ФЕЛИКС (smile) | «Госпожа Вест? Простите, не приглашаю — бумаги разложены.» | "Miss West? Forgive me for not asking you in — papers everywhere." | |
| DLG-FELIX-010 | FELIX.telegram · КЛАРА (calm) | «Что было в телеграмме нотариусу?» | "What was in the telegram to the notary?" | |
| DLG-FELIX-011 | FELIX.telegram · ФЕЛИКС (smile) | «Подтверждение: семнадцатое, как условились.» | "Confirmation: the seventeenth, as agreed." | |
| DLG-FELIX-012 | FELIX.telegram · ФЕЛИКС (smile) | «Сдал на почте сам. Квитанция где-то здесь.» | "I handed it in at the post office myself. The receipt's here somewhere." | ложь; ломает «ТФ» (акт IV); мысли Клары нет нарочно |
| DLG-FELIX-020 | FELIX.lake (после `PIER-01`) · КЛАРА (calm) | «Тарн часто ходил к озеру?» | "Did Tarn often go down to the lake?" | |
| DLG-FELIX-021 | FELIX.lake · ФЕЛИКС (guarded) | «Каждое утро, с удочкой. Туман, скользкие доски…» | "Every morning, with his rod. Mist, slippery boards…" | подсказывает «утонул» — игрок это уже опроверг |
| DLG-FELIX-022 | FELIX.lake · ФЕЛИКС (guarded) | «Простите. Не хочу об этом думать.» | "Forgive me. I'd rather not think about it." | оговорки «пальто и шляпа» нет (решение 3) |
| DLG-FELIX-030 | FELIX.shed (после `Q-SHED`) · КЛАРА (calm) | «Ключ от лодочного сарая у вас?» | "Do you have the boathouse key?" | |
| DLG-FELIX-031 | FELIX.shed · ФЕЛИКС (smile) | «Увы. Хозяин держит его в мастерской.» | "Alas, no. The master keeps it in the workshop." | направление акта III; свой ключ скрывает (6.2) |
| DLG-FELIX-040 | FELIX.prints (после `ALLEY-01`) · ФЕЛИКС (smile) | «К мосткам? В такую сырость? Я человек кабинетный.» | "Down to the pier? In this damp? I'm an indoor man." | ложь (акт V) |
| DLG-FELIX-050 | FELIX.office · КЛАРА (calm) | «Можно взглянуть на ваш кабинет?» | "May I look at your office?" | |
| DLG-FELIX-051 | FELIX.office · ФЕЛИКС (smile) | «Бумаги фабрики, госпожа Вест. Без хозяина — не могу.» | "Factory papers, Miss West. Not without the master." | почему П27 заперта всегда |
| DLG-FELIX-060 | FELIX.bus · КЛАРА (calm) | «Каким автобусом вы вернулись?» | "Which bus did you come back on?" | |
| DLG-FELIX-061 | FELIX.bus · ФЕЛИКС (smile) | «Последним, из города. Он останавливается у ворот.» | "The last one, from town. It stops at the gate." | времени не называет: источник — расписание |
| DLG-FELIX-062 | FELIX.bus · ФЕЛИКС (smile) | «Расписание висит в холле, у телефона. Сверьте, если угодно.» | "The timetable hangs in the hall, by the telephone. Do check, if you like." | копия в мире (решение 3); гладкая уверенность лжеца |
| DLG-FELIX-090 | прощание · ФЕЛИКС (smile) | «Бумаги ждут, госпожа Вест. Простите.» | "The papers are waiting, Miss West. Forgive me." | |

Переезжает с фонтана без изменений: `DLG-FOUNT-030` («Вчерашний вечер»). Ни одна тема Феликса ничего не открывает.

### 4.4. Юлиан

В зоне 2 — только `DLG-BILJ-005` у двери бильярдной (3). Для акта V (текст утверждён сейчас, в данных зоны 2 не звучит):

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-BILJ-031 | JULIAN.night, акт V (тема переезжает: бильярдная → его комната) · ЮЛИАН (smile) | «Около половины двенадцатого заглянул Феликс. Мокрый: "Только что с автобуса".» | "About half past eleven Felix looked in. Soaked. 'Just off the bus.'" | 23:30 для `GATE-04`; мокрый — дождь с 23:15 (6.2); копия — факт «Люди» |

### 4.5. П21 — Вероника пускает наверх (тема «Это не прогулка», после `STUDY-02` + `CASE-01`)

Порядок показа: 001, 002, 006, 007, 003, 008, 009, 004, 005. Клара говорит только доказанное: сухое пальто и дождь, осадок, нотариус, записка Тарна. Ни имён, ни «подставы».

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-P21-001 | ВЕРОНИКА (neutral) | «Вы хотели меня видеть, госпожа Вест?» | "You wanted to see me, Miss West?" | утв. (библия 13.2), EN новый |
| DLG-P21-002 | КЛАРА (calm) | «Пальто вашего отца сухое. А ночью шёл дождь.» | "Your father's coat is dry. And it rained in the night." | верно для обеих веток (лента и кадка) |
| DLG-P21-006 | ВЕРОНИКА (surprised) | «Его пальто? Где?» | "His coat? Where?" | дом о пальто не знал (`GATEM-051`) |
| DLG-P21-007 | КЛАРА (calm) | «На мостках. Я просила Марту молчать, пока не осмотрю.» | "On the pier. I asked Martha to say nothing until I'd looked." | |
| DLG-P21-003 | КЛАРА (calm) | «На дне его чашки горький осадок. И он ждал нотариуса.» | "There's a bitter residue at the bottom of his cup. And he was expecting the notary." | утв. (библия 13.2) |
| DLG-P21-008 | КЛАРА (calm) | «А мне он оставил записку в "Полночи". Путь по дому — для меня.» | "And he left me a note inside Midnight. A path through the house — for me." | новая: причина в мире, почему П21 ждёт `STUDY-02` |
| DLG-P21-009 | ВЕРОНИКА (guarded) | «Его почерк. Он и правда звал вас сюда.» | "His handwriting. He really did call you here." | |
| DLG-P21-004 | ВЕРОНИКА (upset) | «Значит, не прогулка.» | "Then it wasn't a stroll." | утв. |
| DLG-P21-005 | ВЕРОНИКА (neutral) | «Комнаты гостей наверху. Смотрите что нужно. Я скажу, что разрешила.» | "The guest rooms are upstairs. Look wherever you need to. I'll say I allowed it." | утв.; → П21 открыт, лестница = конец зоны |
| DLG-CASE-010 | после `CASE-01`, если `STUDY-02` ещё нет · КЛАРА (мысли, thoughtful) | «Веронике я покажу всё разом — когда узнаю, что Тарн оставил мне в кабинете.» | "I'll show Veronica everything at once — when I know what Tarn left me in the study." | вместо «Дальше: показать Веронике» |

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
| topic.veronica.police | VERONICA.police | Полиция | The police | |
| topic.veronica.upstairs | VERONICA.upstairs | Наверх | Upstairs | |
| topic.veronica.meeting | VERONICA.meeting | Встреча | The meeting | |
| topic.veronica.prints | VERONICA.prints | Следы у тропы | Prints on the path | как у Марты |
| topic.veronica.notstroll | П21 | Это не прогулка | This was no stroll | |
| topic.veronica.bye | прощание | Не буду мешать | I'll leave you be | |
| topic.felix.telegram | FELIX.telegram | Телеграмма | The telegram | |
| topic.felix.lake | FELIX.lake | Озеро | The lake | |
| topic.felix.shed | FELIX.shed | Сарай | The boathouse | |
| topic.felix.prints | FELIX.prints | Следы у тропы | Prints on the path | |
| topic.felix.office | FELIX.office | Ваш кабинет | Your office | |
| topic.felix.bus | FELIX.bus | Автобус | The bus | |
| topic.felix.bye | прощание | Благодарю | Thank you | как `topic.fount.bye` |

---

## 5. Документы и надписи (класс B — текстовым слоем; C — локализованная картинка)

### 5.1. Папка с вырезками (кабинет, `DOC-CLIP-*`, автосохранение в «Документы»)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.clips.title | заголовок | Папка с вырезками | Folder of cuttings | |
| doc.clip001 | `DOC-CLIP-001`, заметка о ярмарке | Осенняя ярмарка. Девочка восьми лет, потерявшаяся днём, найдена в 17:20 [ТЕСТ] у павильона механических игрушек. Нашедший её господин назваться не пожелал. | Autumn fair. An eight-year-old girl, lost during the day, was found at 17:20 [TEST] by the mechanical toy pavilion. The gentleman who found her declined to give his name. | утв. (библия 13.4); источник «ярмарка» (`MECH-04`); время — `{fair_time}` из values |
| doc.clip002 | `DOC-CLIP-002` | Страховой следователь доказала поджог\nОпись «сгоревшего» товара владелец склада составил за неделю до пожара. Проверку провела К. Вест, общество «Атлас». | Insurance investigator proves arson\nThe warehouse owner drew up his list of 'burnt' stock a week before the fire. The inquiry was led by Miss C. West of Atlas Assurance. | заголовок — строка 1 (крупно) |
| doc.clip003 | `DOC-CLIP-003`, со снимком Клары | Подлог на 40 000 раскрыт по одной квитанции\nВ деле о пропаже груза следователь «Атласа» К. Вест заметила квитанцию, выписанную в воскресенье. | Fraud of 40,000 exposed by a single receipt\nIn a case of missing cargo, Atlas investigator C. West spotted a receipt made out on a Sunday. | тот снимок, что Тарн показал Марте (`INTRO-011`) |
| doc.clip004 | `DOC-CLIP-004`, некролог | 1902. После долгой болезни, на юге, скончался Оскар Вельд, мастер-механик. Знавшие его вспоминают: рейсфедер он носил в нагрудном кармане даже в праздник. | 1902. After a long illness, in the south, Oscar Veld, master mechanic, has died. Those who knew him recall that he kept a drawing pen in his breast pocket even on holidays. | библия 7.4 (7), 10: даты совпадают; о мастерской Тарна ни слова |

### 5.2. Дневник Тарна, последняя страница (`DOC-DIARY-1014`)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.diary.title | заголовок | Дневник Тарна | Tarn's diary | |
| doc.diary1014 | последняя запись; почерк к концу расползается (шрифт с наклоном вниз) | 14 октября, 21:30.\nСемьдесят. За ужином сказал то, что должен был сказать тридцать лет назад. Вероника не простит сразу. Юлиан простит, если дать денег, — не дам.\nСемнадцатого приедет нотариус. Завтра — девочка с ярмарки. Только бы дали дождаться.\nЧай нынче горчит. Глаза слипаются, а ведь ещё н | 14 October, 21:30.\nSeventy. At dinner I said what I should have said thirty years ago. Veronica won't forgive me at once. Julian will, if I give him money — I shan't.\nThe notary comes on the seventeenth. Tomorrow — the girl from the fair. If only they let me wait that long.\nThe tea is bitter tonight. My eyes keep closing, and I still have to w | обрыв на полуслове нарочно; «дали дождаться» — эхо письма («мне не дали дождаться»); строки о ключе (LL-1) здесь нет — она переезжает (библия 7.5) |

### 5.3. Книга Марты — страница 8–14 октября (`KIT-01` сохраняет её в «Документы»; она же документ 1 `KIT-02`)

Строки 20:00 и 21:00 — на всех уровнях (источники Ф-I-3 и LL-4); в кассу они не входят. [знак] — картинка «маятник в квадрате», не текст. Числа — [ТЕСТ] из values `PZ-KIT-02`, `LL-4`.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.ledger.title | заголовок | Книга Марты | Martha's book | |
| doc.ledger.easy | Л | 8 окт. Получено от хозяина на неделю — 200\nХлеб, 2 буханки — 6\nЧай, 1 пачка — 12\nПочта, письмо [знак] — 52\nЯйца, 2 десятка — 12\nСвечи, 1 пачка — 8\nИтого — 90. Остаток — 110\n14 окт. 20:00 — кадку у фонтана вылила\n14 окт. 21:00 — счётчик служ. телефона (каб. Ф. Р.): 0412 | 8 Oct. Received from the master for the week — 200\nBread, 2 loaves — 6\nTea, 1 packet — 12\nPost, letter [mark] — 52\nEggs, 2 × ten — 12\nCandles, 1 packet — 8\nTotal — 90. Left — 110\n14 Oct. 20:00 — emptied the barrel by the fountain\n14 Oct. 21:00 — works telephone meter (F. R.'s office): 0412 | «десяток» ≠ dozen (test-set) |
| doc.ledger.normal | Н | 8 окт. Получено от хозяина на неделю — 200\n8 окт. Хлеб, 2 буханки — 6\n8 окт. Молоко, 3 л — 6\n9 окт. Чай, 1 пачка — 12\n9 окт. Почта, письмо [знак] — 52\n10 окт. Керосин, 2 л — 12\n11 окт. Яйца, 2 десятка — 12\n12 окт. Хлеб, 3 буханки — 9\n12 окт. Мыло, 2 куска — 8\n13 окт. Сахар, 2 кулька — 14\n14 окт. Масло, 2 пачки — 18\n14 окт. Свечи, 1 пачка — 8\n14 окт. 20:00 — кадку у фонтана вылила\n14 окт. 21:00 — счётчик служ. телефона (каб. Ф. Р.): 0412 | 8 Oct. Received from the master for the week — 200\n8 Oct. Bread, 2 loaves — 6\n8 Oct. Milk, 3 l — 6\n9 Oct. Tea, 1 packet — 12\n9 Oct. Post, letter [mark] — 52\n10 Oct. Paraffin, 2 l — 12\n11 Oct. Eggs, 2 × ten — 12\n12 Oct. Bread, 3 loaves — 9\n12 Oct. Soap, 2 bars — 8\n13 Oct. Sugar, 2 bags — 14\n14 Oct. Butter, 2 packs — 18\n14 Oct. Candles, 1 packet — 8\n14 Oct. 20:00 — emptied the barrel by the fountain\n14 Oct. 21:00 — works telephone meter (F. R.'s office): 0412 | керосин — "paraffin" (брит.) |
| doc.ledger.hard | С: Н + две почтовые строки | как Н; после «10 окт. Керосин» — «11 окт. Почта, открытка — 1»; после «13 окт. Сахар» — «13 окт. Почта, бандероль — 5» | as normal; after "10 Oct. Paraffin" — "11 Oct. Post, postcard — 1"; after "13 Oct. Sugar" — "13 Oct. Post, parcel — 5" | собрать строкой программно |
| doc.ledger.prev | прежние страницы (Н, С) | 11 сент. Почта, письмо [знак] — 52\n18 сент. Почта, письмо [знак] — 52\n25 сент. Почта, письмо [знак] — 52\n2 окт. Почта, письмо [знак] — 52 | 11 Sept. Post, letter [mark] — 52\n18 Sept. Post, letter [mark] — 52\n25 Sept. Post, letter [mark] — 52\n2 Oct. Post, letter [mark] — 52 | только почтовые строки недель; прочие строки — фон |
| doc.pricelist | прейскурант лавки (Н, С) | Хлеб, буханка — 3\nМолоко, литр — 2\nЯйца, десяток — 6\nМасло, пачка — 9\nКеросин, литр — 5\nСахар, кулёк — 7\nЧай, пачка — 12\nМыло, кусок — 4\nСвечи, пачка — 8\nС 10 октября керосин — 6 | Bread, per loaf — 3\nMilk, per litre — 2\nEggs, per ten — 6\nButter, per pack — 9\nParaffin, per litre — 5\nSugar, per bag — 7\nTea, per packet — 12\nSoap, per bar — 4\nCandles, per packet — 8\nFrom 10 October, paraffin — 6 | последняя строка — карандашом (ловушка Н) |
| doc.postal | почтовые сборы | Почтовые сборы. Письмо — 2. Открытка — 1. Бандероль — 5. Заказное письмо — 3. | Postal rates. Letter — 2. Postcard — 1. Parcel — 5. Registered letter — 3. | на Л — на одном листке с ценами, без строки о керосине |
| doc.receipt.shop | кошелёк: квитанция лавки | Лавка, 12 окт.: хлеб 3 — 9, мыло 2 — 8, итого 17 | Shop, 12 Oct.: bread 3 — 9, soap 2 — 8, total 17 | |
| doc.receipt.post | кошелёк: квитанция почты | Квитанция № 318. Ценное письмо. Объявленная ценность — 50. Сбор — 2. Адресат: до востребования | Receipt No. 318. Insured letter. Declared value — 50. Fee — 2. Addressee: poste restante | на Л приколота к странице |
| doc.receipt.note | кошелёк: записка Тарна | Марта, на неделю. А. Т. | Martha, for the week. A. T. | |
| doc.receipt.old | С: старая квитанция | Лавка, 3 окт.: керосин 2 л — 10 | Shop, 3 Oct.: paraffin 2 l — 10 | старая цена |
| doc.purse | подпись кошелька | Кошелёк на хозяйство | Housekeeping purse | купюры и монеты — картинка |

### 5.4. Промокашка Тарна — письмо нотариусу (`STUDY-03`, класс C)

Логика одинакова на RU и EN: на бюваре зеркальные отпечатки; нужный — свежее и темнее; зеркальце разворачивает буквы. На каждом языке картинка рисуется с зеркальным текстом своего языка; движок показывает в блокноте прямой текст. «Семнадцатого» — канон (библия 1), не тест.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.notary.title | заголовок | Промокашка: письмо нотариусу | Blotter: letter to the notary | |
| doc.notary.main | нужный отпечаток, все уровни | Господин нотариус, приезжайте семнадцатого, как условились. Завещание ждёт в конце Совиного пути. А. Т. | Dear Sir, please come on the seventeenth, as agreed. The will awaits at the end of the Owl Path. A. T. | → `CL-NOTARY-NOTE` |
| doc.notary.decoy1 | Н, С: поверх, бледнее | В лавку: масло для часов, щёточки, фитили. | For the shop: clock oil, small brushes, wicks. | без чисел |
| doc.notary.decoy2 | С: третий отпечаток, старше | В общество «Атлас». Прошу прислать для проверки госпожу К. Вест. | To Atlas Assurance. Please send Miss C. West for the inspection. | письмо 7 октября (6.1); на С клякса закрывает часть нужного — вести зеркалом вдоль |

### 5.5. Записки Совиного пути (библия 13.1)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.path000.title | заголовок | Записка из клюва «Полночи» | The note from Midnight's beak | |
| doc.path000 | `DOC-PATH-000`, `STUDY-02` | Клара,\nесли «Полночь» отдала вам это, вы уже в доме. Хорошо.\nСовиный путь начинается с часов.\nТе, что в холле, я остановил седьмого октября.\nВерните им голос.\nИ не спешите: этот дом не любит спешки.\nА. Т. | Clara,\nif Midnight has given you this, you are already in the house. Good.\nThe Owl Path begins with the clock.\nI stopped the one in the hall on the seventh of October.\nGive it back its voice.\nAnd don't hurry: this house dislikes haste.\nA. T. | утв. (библия 13.1) |
| doc.path001.title | заголовок | Записка при пере | The note with the feather | |
| doc.path001 | `DOC-PATH-001`, `HALL-01` | Перо первое. Остальные пять — дальше по дому.\nНаверху они станут крыльями. А. Т. | Feather one. The other five are further on, through the house.\nUp above, they will become wings. A. T. | RU утв.; EN новый |

### 5.6. Надписи в мире (класс A — накладывает движок)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| bus.title | расписание в холле | Автобус «Совиный Холм — Город». Ежедневно | Bus: Owl Hill — Town. Daily | |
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
| paper.masthead | газета с изразцами | Вечерний курьер · 7 октября | The Evening Courier · 7 October | вымышленная газета; дата видна на крупном плане |
| sketch.cap.ears | эскиз «Полночи», рисунок (а) | глаза — только при поднятых ушках | eyes only with the ear tufts up | test-set |
| sketch.cap.tail | рисунок (б) | хвост — только при раскрытых крыльях | tail only with the wings open | |
| sketch.margin | поля, карандаш | Проснулась — огляделась — расправила крылья | Woke — looked round — spread her wings | порядок сохранять |
| sketch.cap.claws | С, рисунок (в) | когти — последними перед клювом, иначе уронит | claws last before the beak, or she'll drop it | |
| sketch.cap.crossed | С, зачёркнуто | хвост — сразу после завода | tail — straight after winding | ложное правило |
| sketch.cap.wind | ① | завести до упора | wind fully | |
| sketch.cap.beak | ⑥ / ⑦ | нажать — отдаст | press — she'll give it up | |
| tag.library | бирка ключа из часов | Библиотека | Library | |
| frame.workshop | подпись рамки `LIV-03` | Мастерская | The Workshop | года на рамке нет |

**Тестовые значения расписания (предложение левел-дизайну, [ТЕСТ]):** от ворот в город — 07:20, 13:10, **19:50**; из города к воротам — 12:05, 18:45, **23:25**. Условия: последний рейс у ворот ≥ 23:20 (иначе отметка 23:10 читается как возвращение); вечерний «в город» — через 5–10 мин после 19:45; ни одно время не равно 09:40, 09:35, 09:50, 08:40, 10:40, 08:55, 10:35, 17:20, 17:30, 03:50, 23:10, 23:15, 02:00.

---

## 6. Улики, вопросы, факты, коды (`ui/strings.yaml`)

Правило карточек: факт, а не вывод; до 8 слов.

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_study_cup | `CL-STUDY-CUP`, осмотр чашки | Чашка Тарна: листья, совиные глаза, зубцы. Горький осадок | Tarn's cup: leaves, owl eyes, gear teeth. Bitter residue | библия 6.8 |
| card.cl_sediment | `CL-SEDIMENT`, `STUDY-01` | Горький осадок в чашке Тарна | Bitter residue in Tarn's cup | улика 1; та же при пробе из чайника |
| card.cl_bell | `CL-BELL`, `KIT-01` | Звонок из пустой гостиной в 20:50 | Bell from the empty drawing room at 20:50 | улика 2 |
| card.cl_bell_wire | `CL-BELL-WIRE`, `KIT-01` (ID — согласовать) | От провода «Гостиной» — лишняя скрутка вниз | A spare splice runs down off the drawing-room wire | заготовка `PASS-01` |
| card.cl_owlpath_1 | `CL-OWLPATH-1`, `STUDY-02` | Совиный путь начинается с часов | The Owl Path begins with the clock | |
| card.cl_notary_note | `CL-NOTARY-NOTE`, `STUDY-03` | Тарн ждал нотариуса 17-го | Tarn expected the notary on the 17th | = К6 доски |
| card.cl_signs_1 | `CL-SIGNS-1`, `LIV-01` или эскиз | Знаки изразцов: число, цвет, сторона | Tile signs: number, colour, direction | таблица — вкладка «Знаки» |
| card.cl_envelopes | `CL-ENVELOPES`, `KIT-02` | С сентября: 50 крон в неделю, ценным письмом. Вместо имени — знак | Since September: 50 crowns a week, insured post. A mark, not a name | библия 6.8 (длиннее 8 слов — утв. ранее) |
| card.cl_weld_cut | `CL-WELD-CUT`, `LIV-03` | С копии снимка убрали второго мастера | The copy of the photo lost its second craftsman | бонус |
| card.cl_hall_dial | `CL-HALL-DIAL`, `HALL-01` | Окошки циферблата: ноль, повтор, конец | Dial windows: zero, repeat, end | легенда 9.2 |
| card.cl_barrel | `CL-BARREL`, книга + кадка | Кадку вылили в 20:00, к утру полна | Barrel emptied at 20:00, full by morning | решение 4; время дождя не даёт |
| card.cl_hall_clock | пул С доски (обманка) | Часы холла стоят с 7 октября | The hall clock stopped on 7 October | из `DOC-PATH-000` |
| card.cl_family_cups | пул С доски (обманка) | У каждого в семье своя чашка | Each of the family has their own cup | из `DLG-DIN-001` |
| q.cup | `Q-CUP`, `DIN-105` | Чьей чашки нет в буфете? | Whose cup is missing from the dresser? | закрывается `CL-STUDY-CUP` |
| q.box | `Q-BOX`, `LIV-004` | Что перекатывается в шкатулке? | What's rolling about in the box? | |
| q.wire | `Q-WIRE`, после `KIT-01` | Куда уходит лишний провод? | Where does the spare wire go? | ответ — акт V |
| q.barrel.line2 | вторая строка `Q-BARREL` (Л, Н) после страницы книги | Марта вылила её в 20:00. | Martha emptied it at 20:00. | |
| q.prints.note | `Q-PRINTS`, когда спрошены Марта, Вероника, Феликс | Никто не признаётся. | Nobody owns up. | карандашом; закрывается в акте V |
| fact.felix.left | «Люди → Феликс», `KIT-044` | В 19:45 надел пальто: в город, телеграмма нотариусу, назад последним автобусом (Марта) | At 19:45 put on his coat: to town, telegram to the notary, back on the last bus (Martha) | обязательное знание `GATE-04` |
| fact.felix.back | «Люди → Феликс», `BILJ-031` (акт V) | Около 23:30 заглянул к Юлиану мокрый: «только что с автобуса» (Юлиан) | About 23:30 looked in on Julian, soaked: 'just off the bus' (Julian) | |
| fact.martha.bell | «Люди → Марта», `KIT-001/002` | В 20:50 ушла на звонок из гостиной — там никого | At 20:50 went to answer a bell from the drawing room — nobody there | |
| fact.tarn.dinner | «Люди → Тарн», `KIT-040` | За ужином: «исправлю старую несправедливость», нотариус 17-го | At dinner: 'I'll put an old wrong right', notary on the 17th | |
| fact.tarn.coat | «Люди → Тарн», `KIT-051` | Пальто держит в алькове кабинета | Keeps his coat in the study alcove | |
| fact.tarn.seating | «Люди → Тарн», `KIT-071` | Карточки рассадки ставит и убирает сам | Sets out and clears the place cards himself | |
| fact.veronica.police | «Люди → Вероника», `VER-010` | В 8:00 звонила в полицию: ждать двое суток | Rang the police at 8:00: wait two days | |
| code.meter | «Коды и числа», страница книги | Счётчик служ. телефона, 14 окт., 21:00 | Works telephone meter, 14 Oct., 21:00 | значение — values `LL-4` (0412 [ТЕСТ]) |
| code.melody | «Коды и числа», `HALL-01` | Бой часов холла | The hall clock's chime | ноты — картинкой (LL-3) |

---

## 7. Цели блокнота

`text` — базовый (Л/Н для «Выполнено», С — везде, если нет `text_hard`); `text_when` — «с адресом» на Л и Н; `text_hard` — на С: «что», а не «где». ID — по spec левел-дизайна (13).

| Ключ | Цель / когда | RU | EN | Заметка |
|---|---|---|---|---|
| goal.g03.where_house | `G-03`, `text_when` после входа в дом | Открыть кабинет Тарна: восточный коридор | Open Tarn's study: the east corridor | заменяет `goal.g03.where` в доме |
| goal.g04 | `G-04`, после П18; закрывает `STUDY-02` | Что Тарн оставил в кабинете? | What did Tarn leave in his study? | |
| goal.g04.where | Л, Н | Что Тарн оставил в кабинете? «Полночь» на столе | What did Tarn leave in his study? Midnight on the desk | |
| goal.g04.hard | С | Что Тарн оставил для меня? | What did Tarn leave for me? | |
| goal.g05 | `G-05`, после `STUDY-02`, если `HALL-01` не решена | Совиный путь начинается с часов | The Owl Path begins with the clock | |
| goal.g05.where | Л, Н | Совиный путь начинается с часов: напольные часы в холле | The Owl Path begins with the clock: the grandfather clock in the hall | |
| goal.g06 | `G-06`, после `STUDY-02` + `CASE-01` | Показать Веронике, что это не прогулка | Show Veronica this was no stroll | |
| goal.g06.where | Л, Н | Показать Веронике, что это не прогулка: она в холле, у лестницы | Show Veronica this was no stroll: she's in the hall, by the stairs | |
| goal.g07 | `G-07`, после `HALL-01` | Открыть библиотеку | Open the library | |
| goal.g07.where | Л, Н | Открыть библиотеку: дверь в холле | Open the library: the door in the hall | |
| goal.s04 | `S-04`, после `KIT-004`; закрывает `KIT-01` | Почему молчит гостиная? | Why is the drawing room silent? | |
| goal.s04.where | Л, Н | Почему молчит гостиная? Щит звонков на кухне | Why is the drawing room silent? The bell board in the kitchen | |
| goal.s04.hard | С | Кто звонил из пустой комнаты? | Who rang from an empty room? | |
| goal.s05 | `S-05`, после `DIN-100`; закрывает `DIN-01` | Чьей чашки нет в буфете? | Whose cup is missing from the dresser? | |
| goal.s05.where | Л, Н, есть `CL-STUDY-CUP` | Узор чашки Тарна — к замку буфета в столовой | Tarn's cup pattern — for the dresser lock in the dining room | |
| goal.s05.where_nocup | Л, Н, `CL-STUDY-CUP` нет | Чьей чашки нет в буфете? Спросить Марту о чашках | Whose cup is missing from the dresser? Ask Martha about the cups | тема — направление, не условие |
| goal.s05.hard | С | Чей узор ждёт замок из колец? | Whose pattern does the ring lock want? | |
| goal.s06 | `S-06`, после `LIV-004`; закрывает `LIV-02` | Что перекатывается в шкатулке? | What's rolling about in the box? | |
| goal.s06.where | Л, Н | Что в шкатулке? Она на камине в гостиной | What's in the box? It's on the drawing-room mantelpiece | |
| goal.s07 | `S-07`, после `DLG-STUDY-005` или `KIT-106`; закрывает `STUDY-01` | Взять пробу горького осадка | Take a sample of the bitter residue | |
| goal.s07.where | Л, Н | Взять пробу осадка: нужна чистая баночка | Take a sample of the residue: I need a clean jar | |
| goal.s08 | `S-08`, когда собраны 3 карточки доски; закрывает `CASE-01` | Ушёл ли Тарн сам? | Did Tarn leave on his own? | |
| goal.s08.where | Л, Н | Ушёл ли Тарн сам? Доска в блокноте | Did Tarn leave on his own? The board in my notebook | |

Бонусы (`KIT-02`, `LIV-03`) целей не ставят: их ведут вопросы и подсказки «необязательно».

---

## 8. Головоломки: доска `CASE-01`, «Почему», реакции на ошибку

### 8.1. Доска `CASE-01` (`ui/strings.yaml`, класс B)

Слоты Н: С1–С5; Л: С2, С4, С5; С: С1–С6. С1 принимает `CL-RAIN` **или** `CL-BARREL` (решение 4). Каждый неверный вывод опровергается слотом на всех уровнях (Л — через С2 и С5).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.case01.title | заголовок доски | Ушёл ли Тарн сам? | Did Tarn leave on his own? | |
| pz.case01.claim | строка рамки | доказывает, что… | proves that… | |
| pz.case01.slot.c1 | С1 | …ночью шёл сильный дождь | …it rained heavily in the night | подходит и ленте, и кадке |
| pz.case01.slot.c2 | С2 | …вещи Тарна положили на мостки уже после дождя | …Tarn's things were put on the pier after the rain | К2 или К3 |
| pz.case01.slot.c3 | С3 | …после дождя кто-то сходил к мосткам и вернулся | …after the rain, someone went down to the pier and came back | |
| pz.case01.slot.c4 | С4 | …в чае Тарна было что-то горькое | …there was something bitter in Tarn's tea | |
| pz.case01.slot.c5 | С5 | …Тарн не собирался исчезать до встречи с нотариусом | …Tarn had no plan to vanish before seeing the notary | |
| pz.case01.slot.c6 | С6 (только С) | …пока заваривался чай, Марту позвали в пустую комнату | …while the tea was brewing, Martha was called to an empty room | без «нарочно» (13.8) |
| pz.case01.concl.A | вывод А | Тарн ушёл к озеру ночью, в дождь, и утонул. | Tarn went down to the lake in the night, in the rain, and drowned. | против С1–С2 |
| pz.case01.concl.B | вывод Б | Тарн уехал из усадьбы в 23:10, когда открывали ворота. | Tarn left the estate at 23:10, when the gate was opened. | против С5 (и С4); время — `{gate_night}` |
| pz.case01.concl.C | вывод В (верный) | Это не прогулка: вещи принесли на мостки после дождя, а Тарн ждал нотариуса и пил горький чай. | This was no stroll: his things were brought to the pier after the rain, and Tarn was expecting the notary and drank bitter tea. | без «подставы» и без «чтобы все решили» |
| pz.case01.concl.D | вывод Г | Тарн ушёл гулять вечером, до дождя, и пальто лежит там с тех пор. | Tarn went for a walk in the evening, before the rain, and the coat has lain there ever since. | против С1–С2; повтор урока `PIER-01` |
| pz.case01.done | кнопка | Готово | Done | |
| pz.case01.pool | заголовок пула | Карточки | Cards | |
| pz.case01.conclusion | заголовок выводов | Вывод | Conclusion | |

Единственность после правки — проверяет левел-дизайн (решение 4).

### 8.2. «Почему» (`LOGIC-*`) — КЛАРА (мысли)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-KIT-01 | `KIT-01` | «Звонок цел, контакт оборвали. А от провода "Гостиной" уходит лишняя скрутка — вниз, к погребу.» | "The bell works; the contact was torn. And a spare splice runs off the drawing-room wire — down, towards the cellar." | писатель п. 6: вниз, не в стену крыла |
| LOGIC-KIT-02 | `KIT-02` | «Письмо стоит две кроны, а записано пятьдесят две. Касса сходится, квитанция объясняет: пятьдесят — внутри. Каждую неделю, тому, чей это знак.» | "A letter costs two crowns, yet fifty-two are entered. The till balances, and the receipt explains it: fifty went inside. Every week, to whoever owns that mark." | test-set; суммы — [ТЕСТ] |
| LOGIC-LIV-01 | `LIV-01` | «Кайма сошлась — каждый изразец на своём месте. Роза ветров в середине: место изразца и есть его сторона.» | "The border runs true — every tile in its place. A compass rose at the centre: where a tile sits is its direction." | |
| LOGIC-LIV-02-S1 | `LIV-02`, этап 1 | «От одной точки к четырём — так и сдвигаются.» | "From one dot to four — that's the order." | на Л и С «к трём» / «к пяти»: `{max_dots}` |
| LOGIC-LIV-02-S2 | этап 2 | «Каждая стрелка — к своей стенке, под стенкой знак, у знака число.» | "Each arrow points to a wall; each wall hides a sign; each sign has a number." | |
| LOGIC-LIV-02-S3 | этап 3, Н | «На снимке шкатулка вверх дном: клеймо с другой стороны. Значит, и пальцы — с другой.» | "In the photo the box is upside down — the stamp's on the other side. So are his fingers." | |
| LOGIC-LIV-02-S3-E | этап 3, Л | «На снимке Тарн держит шкатулку так же, как я. И палец там же.» | "In the photo Tarn holds the box just as I do. And his finger's in the same place." | |
| LOGIC-LIV-02-S3-H | этап 3, С | «На снимке шкатулка повёрнута на четверть оборота. Повернула и пальцы.» | "In the photo the box is turned a quarter round. So I turned his fingers too." | |
| LOGIC-LIV-02 | карточка решения | «Точки — порядок стенок, знаки под ними — цифры, снимок Тарна — розетки дна.» | "Dots for the order of the walls, the signs beneath for the digits, Tarn's photo for the rosettes." | |
| LOGIC-LIV-03 | `LIV-03` | «Снимок тот же, но у верстака на копии пусто. Человека убрали при ретуши.» | "The same photo, but on the copy the bench is empty. The man was retouched out." | |
| LOGIC-DIN-01 | `DIN-01` | «Пустое место в буфете — чашка Тарна. Листья, совиные глаза, зубцы — как на той, что в кабинете.» | "The empty place in the dresser is Tarn's cup. Leaves, owl eyes, gear teeth — like the one in his study." | test-set |
| LOGIC-STUDY-01 | `STUDY-01` | «Осадок горчит — и теперь он в баночке. В доме есть врач: пусть скажет, что это.» | "The residue is bitter — and now it's in a jar. There's a doctor in the house: let him say what it is." | заготовка П23 |
| LOGIC-STUDY-02 | `STUDY-02`, Н | «Ушки, потом глаза, потом крылья, и только тогда хвост — как на эскизе. Сова сначала просыпается, потом расправляется.» | "Ears, then eyes, then wings, and only then the tail — just like the sketch. An owl wakes first, then spreads out." | test-set |
| LOGIC-STUDY-02-E | Л | «Завод, ушки, глаза, клюв — по номерам на эскизе.» | "Wind, ears, eyes, beak — by the numbers on the sketch." | |
| LOGIC-STUDY-02-H | С | «Ушки, глаза, крылья, хвост — и когти перед самым клювом, чтобы не уронила.» | "Ears, eyes, wings, tail — and the claws just before the beak, so she doesn't drop it." | зачёркнутое правило не считается |
| LOGIC-STUDY-03 | `STUDY-03` | «В зеркале буквы встали на место: письмо нотариусу. Семнадцатого — и завещание в конце Совиного пути.» | "In the mirror the letters fall into place: a letter to the notary. The seventeenth — and the will at the end of the Owl Path." | |
| LOGIC-HALL-01-S1 | `HALL-01`, этап 1 | «Груз на своей риске, колесо с пятью спицами, когти вниз — как нарисовал Тарн.» | "Bob on its mark, the five-spoke wheel, claws down — as Tarn drew it." | без «средней» — верно на всех уровнях |
| LOGIC-HALL-01-S2 | этап 2 | «Один завод — для хода, второй — для боя. Стрелка на двенадцать, и они заговорили.» | "One winding for the going, one for the strike. Hand to twelve — and it speaks." | |
| LOGIC-HALL-01 | карточка решения | «Схема на дверце, груз из шкатулки, ключ из буфета — и часы снова говорят.» | "The diagram on the door, the bob from the box, the key from the dresser — and the clock speaks again." | |
| LOGIC-CASE-01 | `CASE-01`, в С1 (или в пуле) — `CL-RAIN` | «Дождь кончился около {rain_end_words}. Пальто и шляпа сверху сухие — их положили потом, на мокрые доски. Следы свежие, чай горький, нотариус ждал. Нет, это не прогулка.» | "The rain stopped at around {rain_end_words}. The coat and hat are dry on top — they were laid later, on wet boards. Fresh tracks, bitter tea, a notary expected. No — this was no stroll." | `{rain_end_words}` как в `LOGIC-GATE-02` (RU «двух», EN "two") |
| LOGIC-CASE-01-B | `CASE-01`, ветка кадки (`CL-BARREL`, нет `CL-RAIN`) | «Ночью лило — кадка к утру полна. А пальто и шляпа сверху сухие: их положили после дождя. Следы свежие, чай горький, нотариус ждал. Нет, это не прогулка.» | "It poured in the night — the barrel was full by morning. Yet the coat and hat are dry on top: they were laid after the rain. Fresh tracks, bitter tea, a notary expected. No — this was no stroll." | времени не называет |

### 8.3. Реакции на ошибку (`FB-*`) — КЛАРА (мысли)

На Н «Неверно. Верно N из M» — `UI-FB-COUNT`, на С — `UI-FB-WRONG` (как в зоне 1). Ниже — реплики Л и состояния механизмов (Н и С: это поведение вещи, а не помощь).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-GEN-01 | общая: порядок сбился (`STUDY-02`, `LIV-02` этап 1), Н | «Сбилось.» | "Out of step." | |
| FB-GEN-02 | общая: не та вещь / не тот вариант, Н | «Не то.» | "Not that." | |
| FB-KIT01-N1 | `KIT-01`, «Проверка» при разомкнутой цепи, Н | «Тихо. Где-то разрыв.» | "Silent. There's a break somewhere." | на Л ток светится до разрыва, на С — тишина |
| FB-KIT01-E1 | `KIT-01`, закреплённая перемычка, все уровни | «Эта на винте, не сдвинуть.» | "This one's screwed down. It won't turn." | свойство мира |
| FB-KIT02-E1 | `KIT-02`, Л: строка верна, сумма 52 | «Строка та. А разница с почтовым сбором другая.» | "Right line. But the gap from the postage is different." | |
| FB-KIT02-E2 | Л: «Марта взяла себе» | «Касса сходится до кроны. И есть квитанция почты.» | "The till balances to the crown. And there's a post-office receipt." | |
| FB-KIT02-E3 | Л: ошибка счёта самого игрока | «Итог у Марты верный. Пересчитаю.» | "Martha's total is right. I'll add it up again." | |
| FB-KIT02-N1 | Н: строка керосина | «Прейскурант я прочла до конца?» | "Did I read the price list to the end?" | test-set |
| FB-LIV01-E1 | `LIV-01`, Л и Н: изразец не в своё гнездо | «Кайма не сходится. Этому изразцу — в другое гнездо.» | "The border doesn't line up. This tile belongs in another socket." | |
| FB-LIV01-H1 | С: осколок от другой печи | «Не встаёт. Глазурь чужая — от другой печи.» | "It won't sit. The glaze is wrong — from another stove." | свойство мира |
| FB-LIV02-E1 | `LIV-02`, Л: этап 1 по убыванию | «Сбилось на первом шаге. Пластинка в центре говорит, откуда начинать.» | "Wrong from the first step. The little plate in the middle says where to begin." | |
| FB-LIV02-E2 | Л: этап 2, знаки в порядке сдвига или по кругу | «Числа из таблицы, но колёсики смотрят на стенки, а не на порядок.» | "Numbers from the table, but the wheels look at the walls, not at the order." | |
| FB-LIV02-E3 | Л: этап 2, точки со стрелок | «Точки — для стенок. Для колёсиков — знаки.» | "The dots are for the walls. The wheels want the signs." | |
| FB-LIV02-N1 | Н: этап 2 | «Над колёсиками стрелки. Куда они смотрят?» | "There are arrows above the wheels. Where do they point?" | test-set |
| FB-LIV02-N2 | Н: этап 3 без поворота | «Не то. Клеймо на снимке не там, где у меня.» | "Not that. The stamp in the photo isn't where it is on mine." | |
| FB-LIV03-E1 | `LIV-03`, промах | «Тут они одинаковые.» | "They're the same here." | после 3 промахов за 10 с — `pz.liv03.slow` |
| FB-DIN01-E1 | `DIN-01`, Л: собрана кайма чашки с полки | «Это чья-то чашка с полки. А чьей там нет?» | "That's one of the cups on the shelf. Whose is missing?" | |
| FB-DIN01-N1 | Н: не тот узор | «Не открывается. Не тот узор.» | "It won't open. Wrong pattern." | |
| FB-DIN01-N2 | Н: среднее сбито штифтом | «Внешнее и внутреннее вроде на месте… а среднее ушло.» | "Outer and inner look right… but the middle one's moved." | видно в окошке |
| FB-STUDY02-E1 | `STUDY-02`, Л | «Сбилось на шаге {step}. На эскизе он другой.» | "It went wrong at step {step}. The sketch shows something else." | номер шага, не действие |
| FB-HALL01-E1 | `HALL-01`, Л: анкер когтями вверх | «Передача обрывается на анкере: он не цепляет зубья.» | "The drive stops at the anchor: it isn't catching the teeth." | |
| FB-HALL01-E2 | Л: груз не на риске | «Маятник качается, но сбивается: груз не там.» | "The pendulum swings, then falters: the bob's in the wrong place." | |
| FB-HALL01-E3 | Л: заведено одно отверстие | «Часы идут, но молчат. Завод боя пустой.» | "The clock's going, but silent. The striking side isn't wound." | |
| FB-HALL01-E4 | Л: на 12 часовая стрелка | «Не та стрелка. На рисунке — с совой.» | "Wrong hand. The drawing shows the one with the owl." | |
| FB-HALL01-N1 | Н и С: механизм | «Не идёт.» | "It won't go." | |
| FB-HALL01-N2 | Н и С: груз не там | «Тикает и останавливается.» | "It ticks, then stops." | |
| FB-HALL01-N3 | Н и С: одно отверстие | «Идут, но молчат.» | "Going, but silent." | |
| FB-HALL01-N4 | Н и С: не та стрелка | «Не бьют.» | "It won't strike." | |
| FB-CASE01-E1 | `CASE-01`, Л: `CL-GATE-2310` в слоте | «Ворота открывали в 23:10. А этот довод — о другом.» | "The gate opened at 23:10. This point is about something else." | верно для обеих веток |
| FB-CASE01-E2 | Л: вывод А при верных слотах | «Карточки легли верно, а вывод — нет. Пальто под дождём не мокло. Как же он ушёл в дождь?» | "The cards are in the right places; the conclusion isn't. The coat was never rained on. So how did he go out in the rain?" | |
| FB-CASE01-E3 | Л: вывод Б | «Карточки легли верно, а вывод — нет. Человек, который ждёт нотариуса, не уезжает в ночь.» | "The cards are in the right places; the conclusion isn't. A man expecting his notary doesn't leave in the night." | |
| FB-CASE01-E4 | Л: вывод Г | «Карточки легли верно, а вывод — нет. С вечера под дождём пальто промокло бы насквозь.» | "The cards are in the right places; the conclusion isn't. Out in the rain since evening, that coat would be soaked." | |
| FB-CASE01-N1 | Н: слоты верны, вывод нет | «Слоты верны. Вывод с ними не сходится.» | "The slots are right. The conclusion doesn't fit them." | |
| FB-CASE01-N2 | Н, после решения, если игрок ставил `CL-BELL` в С4 | «Звонок говорит, что Марту увели. Что в чае была горечь, говорит только осадок.» | "The bell says Martha was drawn away. Only the residue says the tea was bitter." | test-set, риски |

---

## 9. Реакции после решения (`REACT-*`, 33)

Номер = тег: 1 `clean`, 2 `story`, 3 `after_errors`. КЛАРА (мысли), эмоция портрета — в «Контексте». Правило 13.8 проверено (раздел 12).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| REACT-KIT01-1 | clean · surprised | «Звенит! Марта, ваш звонок снова в строю.» | "It rings! Martha, your bell's back in service." | |
| REACT-KIT01-2 | story · thoughtful | «Пока Марта ходила на пустой звонок, чайник стоял один. Мне это не нравится.» | "While Martha answered an empty bell, the teapot stood alone. I don't like that." | осадок не назван |
| REACT-KIT01-3 | after_errors · calm | «Провода победили меня дважды. На третий раз — я их.» | "The wires beat me twice. The third time, I beat them." | |
| REACT-KIT02-1 | clean · surprised | «Одна статья не сходится — и я её нашла. Лучшая минута в моей работе.» | "One entry doesn't add up — and I found it. The best minute in my line of work." | самолюбование кухни (1) |
| REACT-KIT02-2 | story · thoughtful | «Пятьдесят крон в неделю — и вместо имени знак. Кому Тарн платит так тихо?» | "Fifty crowns a week — and a mark instead of a name. Who is Tarn paying so quietly?" | сумма — [ТЕСТ] |
| REACT-KIT02-3 | after_errors · calm | «Дочь счетовода — и запуталась в кухонной книге. Хорошо, что Марта не видела.» | "An accountant's daughter, tangled in a kitchen ledger. Good thing Martha didn't see." | |
| REACT-LIV01-1 | clean · calm | «Панно целое. Эти знаки я уже видела — на воротах.» | "The panel's whole. I've seen these signs before — on the gateposts." | |
| REACT-LIV01-2 | story · thoughtful | «Знак, число, цвет, сторона. Тарн придумал свой язык. Для кого?» | "Sign, number, colour, direction. Tarn invented a language. For whom?" | |
| REACT-LIV01-3 | after_errors · calm | «Изразцы на месте. Не с первого раза — зато все.» | "The tiles are in. Not first time — but every one." | |
| REACT-LIV02-1 | clean · surprised | «Груз маятника — в шкатулке для безделушек. Тарн, вы неисправимы.» | "A pendulum bob in a trinket box. Tarn, you're incorrigible." | обращение к Тарну в гостиной (1) |
| REACT-LIV02-2 | story · thoughtful | «Этот секрет он когда-то показывал дочери. Знает ли она, что в шкатулке теперь?» | "He once showed this secret to his daughter. Does she know what's in the box now?" | задел акта IV |
| REACT-LIV02-3 | after_errors · calm | «Три замка в одной шкатулке. Попыток я насчитала больше.» | "Three locks in one box. I counted more attempts than that." | |
| REACT-LIV03-1 | clean · calm | «Хорошая ретушь. Но не безупречная.» | "Good retouching. But not flawless." | |
| REACT-LIV03-2 | story · thoughtful | «Кого убрали со снимка мастерской? И кто об этом попросил?» | "Who was taken out of the workshop photo? And who asked for it?" | |
| REACT-LIV03-3 | after_errors · calm | «Искать различия — почти как ловить подлоги. Почти.» | "Spotting differences is almost like catching fraud. Almost." | |
| REACT-DIN01-1 | clean · calm | «Кайма сошлась — и замок сдался.» | "The border lined up — and the lock gave in." | |
| REACT-DIN01-2 | story · thoughtful | «Ключ лежал среди семейных чашек. Тарн доверил его своим.» | "The key lay among the family cups. Tarn trusted it to his own." | |
| REACT-DIN01-3 | after_errors · calm | «Узор я помнила. Кольца — нет. Теперь договорились.» | "I remembered the pattern. The rings didn't. We've come to terms." | |
| REACT-STUDY01-1 | clean · calm | «Баночка для специй — лучшая улика утра. Марта простит.» | "A spice jar — the best evidence of the morning. Martha will forgive me." | |
| REACT-STUDY01-2 | story · thoughtful | «Горько. Он пил это вчера вечером. А что было потом?» | "Bitter. He drank this last night. And what happened after?" | |
| REACT-STUDY01-3 | after_errors · calm | «Аккуратность — не мой конёк. Но проба цела.» | "Neatness isn't my strong point. But the sample's intact." | |
| REACT-STUDY02-1 | clean · surprised | «Она моргнула. Кажется, я тоже.» | "She blinked. I think I did too." | |
| REACT-STUDY02-2 | story · thoughtful | «Путь для меня он проложил ещё неделю назад. От кого такие предосторожности?» | "He laid this path for me a week ago. Who were all these precautions against?" | |
| REACT-STUDY02-3 | after_errors · calm | «Сова проснулась не сразу. В этом мы похожи.» | "The owl took a while to wake. We have that in common." | |
| REACT-STUDY03-1 | clean · calm | «Зеркальце из гостиной — и письмо читается. Мелочь, а приятно.» | "The little mirror from the drawing room — and the letter reads. A small thing, but pleasing." | |
| REACT-STUDY03-2 | story · thoughtful | «Завещание — в конце Совиного пути. Кто ещё в доме знает про этот путь?» | "The will waits at the end of the Owl Path. Who else in this house knows about it?" | |
| REACT-STUDY03-3 | after_errors · calm | «Читать задом наперёд я умею. Как выяснилось, не с первого раза.» | "I can read backwards. Not first time, as it turns out." | |
| REACT-HALL01-1 | clean · surprised | «Дом снова тикает в полный голос. А мелодию я уже не забуду.» | "The house is ticking at full voice again. And I won't forget that tune." | |
| REACT-HALL01-2 | story · thoughtful | «Перо первое. Значит, где-то есть последнее. Куда вы меня ведёте?» | "Feather one. So somewhere there's a last. Where are you leading me?" | мысленно к Тарну; обращение в холле (1) |
| REACT-HALL01-3 | after_errors · calm | «Часовщик управился бы за минуту. Я — за несколько. Зато бьют.» | "A clockmaker would have managed in a minute. I took several. But it strikes." | |
| REACT-CASE01-1 | clean · calm | «Улик больше, чем версий. Вот теперь это дело.» | "More clues than theories. Now this is a case." | отклик на `INTRO-033` |
| REACT-CASE01-2 | story · thoughtful | «Не прогулка. Тогда где он провёл эту ночь — и где он сейчас?» | "Not a stroll. Then where did he spend the night — and where is he now?" | |
| REACT-CASE01-3 | after_errors · calm | «Карточки я перекладывала не раз. Хорошо, что карандашом.» | "I moved those cards around more than once. Good thing it was in pencil." | мотив «чернила и карандаш» |

---

## 10. Подсказки «Мысли» (только навигация; Л — сразу, Н — по таймеру)

Правила — библия 8, `slice-01-spec` 7.3: «куда» → «что там», по две формулировки; ни кода, ни порядка, ни решения; без «здесь» и «рядом». Узлы и их порядок в очереди — spec левел-дизайна. Общие фразы Н (`HINT-WAIT-*`, `HINT-READY-01`, `HINT-SELF-01`) — из зоны 1.

| ID | Контекст (узел, ступень) | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-P18-A1 | П18 (дверь кабинета), область 1 | «Ключ от кабинета у меня. Марта показала дверь.» | "I have the study key. Martha showed me the door." | |
| HINT-NAV-P18-A2 | П18, область 2 | «Кабинет в восточном крыле. Ключ — в сумке.» | "The study's in the east wing. The key's in my bag." | |
| HINT-NAV-P18-P1 | П18, точно 1 | «Дверь кабинета в восточном коридоре. Ключ подойдёт.» | "The study door, in the east corridor. The key will fit." | |
| HINT-NAV-P18-P2 | П18, точно 2 | «Восточный коридор, дверь Тарна. Пора открыть.» | "The east corridor, Tarn's door. Time to open it." | |
| HINT-NAV-KIT01-A1 | `KIT-01`, область 1 | «Марта просила взглянуть на звонок. Она на кухне.» | "Martha asked me to look at the bell. She's in the kitchen." | |
| HINT-NAV-KIT01-A2 | область 2 | «Марта говорила о звонке. Кухня должна это помнить.» | "Martha spoke of a bell. The kitchen should remember it." | test-set |
| HINT-NAV-KIT01-P1 | точно 1 | «Щит звонков на кухне. Почему молчит "Гостиная"?» | "The bell board in the kitchen. Why is the drawing room silent?" | test-set |
| HINT-NAV-KIT01-P2 | точно 2 | «Щит звонков открывается, как дверца. Что у него на обороте?» | "The bell board opens like a door. What's on the back?" | |
| HINT-NAV-KIT01-R | готовность | «Всё нужное у меня перед глазами. Ещё раз — по меди.» | "Everything I need is in front of me. Once more — follow the copper." | test-set |
| HINT-NAV-KIT02-A1 | `KIT-02` (бонус), область 1 | «Не обязательно, но… у Марты на кухне всё записано.» | "Not essential, but… Martha writes everything down in the kitchen." | test-set |
| HINT-NAV-KIT02-A2 | область 2 | «Касса Марты. Дочь счетовода не может пройти мимо.» | "Martha's accounts. An accountant's daughter can't walk past." | |
| HINT-NAV-KIT02-P1 | точно 1 | «Книга расходов Марты. Сходится ли касса?» | "Martha's account book. Does the till balance?" | test-set |
| HINT-NAV-KIT02-P2 | точно 2 | «Книга, кошелёк и цены на стене. Сверю.» | "The book, the purse and the prices on the wall. I'll check them against each other." | |
| HINT-NAV-KIT02-R | готовность | «Все бумаги для сверки — на кухне.» | "All the papers for the check are in the kitchen." | |
| HINT-NAV-KIT02-M | не хватает (нет `GATE-02` и `CASE-01`) | «Касса подождёт. Сначала разберусь с той ночью.» | "The accounts can wait. That night comes first." | |
| HINT-NAV-LIV01-A1 | `LIV-01`, область 1 | «В гостиной у камина что-то не так.» | "Something's not right at the drawing-room fireplace." | |
| HINT-NAV-LIV01-A2 | область 2 | «Камин в гостиной. В рамке пустые гнёзда.» | "The fireplace in the drawing room. Empty sockets in the frame." | |
| HINT-NAV-LIV01-P1 | точно 1 | «Изразцы в корзине у камина. Где их место?» | "Tiles in the basket by the fireplace. Where do they belong?" | |
| HINT-NAV-LIV01-P2 | точно 2 | «Изразцы сняли с камина. Вернуть бы их на место.» | "Someone took the tiles off the fireplace. They should go back." | |
| HINT-NAV-LIV01-R | готовность | «Всё для камина — в гостиной.» | "Everything for the fireplace is in the drawing room." | |
| HINT-NAV-LIV02-A1 | `LIV-02`, область 1 | «В гостиной что-то тяжёлое лежит не на своём месте.» | "Something heavy in the drawing room isn't where it belongs." | test-set |
| HINT-NAV-LIV02-A2 | область 2 | «В гостиной есть вещь с секретом. У Тарна других не бывает.» | "There's something with a secret in the drawing room. Tarn makes nothing else." | |
| HINT-NAV-LIV02-P1 | точно 1 | «Шкатулка на камине. В ней что-то перекатывается.» | "The box on the mantelpiece. Something's rolling inside." | test-set |
| HINT-NAV-LIV02-P2 | точно 2 | «Шкатулка на камине. Тарн не делал простых коробок.» | "The box on the mantelpiece. Tarn never made a plain box." | |
| HINT-NAV-LIV02-R | готовность | «Всё нужное для шкатулки — в гостиной.» | "All I need for the box is in the drawing room." | правка test-set: без «в этой комнате» |
| HINT-NAV-LIV02-M | не хватает (нет `CL-SIGNS-1`) | «Знаков на шкатулке я пока не понимаю. Где Тарн их объяснял?» | "I can't read these signs yet. Where did Tarn explain them?" | test-set |
| HINT-NAV-LIV03-A1 | `LIV-03` (бонус), область 1 | «Не обязательно, но… в гостиной два одинаковых снимка. Почти.» | "Not essential, but… there are two identical photos in the drawing room. Almost." | |
| HINT-NAV-LIV03-A2 | область 2 | «Снимок мастерской в рамке. Где-то я видела такой же.» | "The framed workshop photo. I've seen one just like it." | |
| HINT-NAV-LIV03-P1 | точно 1 | «Альбом и рамка в гостиной. Что изменилось на копии?» | "The album and the frame in the drawing room. What changed on the copy?" | |
| HINT-NAV-LIV03-P2 | точно 2 | «Оригинал в альбоме, копия в рамке. Сравню.» | "The original in the album, the copy in the frame. I'll compare." | |
| HINT-NAV-LIV03-R | готовность | «Оба снимка — в гостиной.» | "Both photos are in the drawing room." | |
| HINT-NAV-DIN01-A1 | `DIN-01`, область 1 | «В столовой что-то заперто.» | "Something's locked in the dining room." | test-set |
| HINT-NAV-DIN01-A2 | область 2 | «Буфет в столовой. В ряду чашек пусто одно место.» | "The dresser in the dining room. One place in the row of cups is empty." | |
| HINT-NAV-DIN01-P1 | точно 1 | «Буфет в столовой. Чей узор ждёт этот замок?» | "The dresser in the dining room. Whose pattern does the lock want?" | test-set |
| HINT-NAV-DIN01-P2 | точно 2 | «Замок из колец на буфете. Узоры — как каймы чашек.» | "The ring lock on the dresser. The patterns are like cup borders." | |
| HINT-NAV-DIN01-R | готовность | «Для этого замка у меня всё есть.» | "I have everything for this lock." | test-set |
| HINT-NAV-DIN01-M | не хватает (нет `CL-STUDY-CUP`) | «Мне не хватает одной чашки. Где Тарн пил свой чай?» | "One cup's missing. Where did Tarn drink his tea?" | test-set |
| HINT-NAV-STUDY01-A1 | `STUDY-01`, область 1 | «Чашка Тарна пахла горько. Это надо сохранить.» | "Tarn's cup smelt bitter. That should be kept." | |
| HINT-NAV-STUDY01-A2 | область 2 | «Горький осадок. В доме есть врач — пусть потом посмотрит.» | "A bitter residue. There's a doctor in the house — he can look at it later." | |
| HINT-NAV-STUDY01-P1 | точно 1 | «Осадок в чашке Тарна. Нужна чистая баночка.» | "The residue in Tarn's cup. I need a clean jar." | |
| HINT-NAV-STUDY01-P2 | точно 2 | «Осадок есть и в чашке, и в чайнике на кухне. Хватит одной пробы.» | "There's residue in the cup and in the kitchen teapot. One sample will do." | ветка Ф-I-1 |
| HINT-NAV-STUDY01-R | готовность | «Баночка у меня. Осталось взять пробу.» | "I have the jar. Now to take the sample." | |
| HINT-NAV-STUDY01-M | не хватает (нет `IT-JAR`) | «Нужна чистая баночка. У Марты на кухне полка специй.» | "I need a clean jar. Martha has a spice shelf in the kitchen." | |
| HINT-NAV-STUDY02-A1 | `STUDY-02`, область 1 | «Кабинет Тарна. Он ничего не делал без секрета.» | "Tarn's study. He never made anything without a secret." | test-set |
| HINT-NAV-STUDY02-A2 | область 2 | «"Полночь" на столе Тарна. Она молчит.» | "Midnight on Tarn's desk. She's silent." | |
| HINT-NAV-STUDY02-P1 | точно 1 | «"Полночь" на столе. Надо понять, как её разбудить.» | "Midnight on the desk. I need to work out how to wake her." | test-set |
| HINT-NAV-STUDY02-P2 | точно 2 | «Как будить "Полночь", Тарн наверняка зарисовал. Стол у него под стеклом.» | "Tarn must have drawn how to wake Midnight. His desk has a glass top." | |
| HINT-NAV-STUDY02-R | готовность | «Всё нужное — на столе Тарна. Подумаю ещё.» | "Everything I need is on Tarn's desk. Let me think again." | правка test-set: без «на этом» |
| HINT-NAV-STUDY03-A1 | `STUDY-03`, область 1 | «Последнее, что писал Тарн, могло остаться в кабинете.» | "The last thing Tarn wrote may still be in the study." | |
| HINT-NAV-STUDY03-A2 | область 2 | «Стол Тарна. Бумага помнит больше, чем кажется.» | "Tarn's desk. Paper remembers more than you'd think." | |
| HINT-NAV-STUDY03-P1 | точно 1 | «Промокашка на бюваре. Буквы на ней задом наперёд.» | "The blotter on the desk. The letters on it run backwards." | |
| HINT-NAV-STUDY03-P2 | точно 2 | «Зеркальные буквы на промокашке. Чем бы их перевернуть?» | "Mirror writing on the blotter. What would turn it round?" | |
| HINT-NAV-STUDY03-R | готовность | «Зеркальце у меня. Осталось приложить.» | "I have the mirror. I just need to use it." | |
| HINT-NAV-STUDY03-M | не хватает (нет `IT-HAND-MIRROR`) | «Нужно зеркало, маленькое, по руке. В гостиной на камине было одно.» | "I need a mirror, a small one. There was one on the drawing-room mantelpiece." | |
| HINT-NAV-HALL01-A1 | `HALL-01`, область 1, есть `CL-OWLPATH-1` | «"Совиный путь начинается с часов". Часы в холле стоят.» | "'The Owl Path begins with the clock.' The hall clock has stopped." | test-set |
| HINT-NAV-HALL01-A2 | область 2 (и область 1 без `CL-OWLPATH-1`) | «Большие часы в холле молчат. Их можно пустить.» | "The big clock in the hall is silent. It could be got going." | |
| HINT-NAV-HALL01-P1 | точно 1 | «Напольные часы в холле. Надо заставить их пойти.» | "The hall clock. I need to get it going." | test-set |
| HINT-NAV-HALL01-P2 | точно 2 | «Схема на дверце часов. Тарн нарисовал, как всё собрать.» | "The diagram on the clock door. Tarn drew how it all goes together." | |
| HINT-NAV-HALL01-R | готовность | «Для часов у меня, похоже, всё есть.» | "I seem to have everything for the clock." | test-set |
| HINT-NAV-HALL01-M | не хватает обоих | «Часам чего-то не хватает. В доме это где-то спрятано.» | "The clock's missing something. It's hidden somewhere in the house." | test-set |
| HINT-NAV-HALL01-M-LIV | не хватает груза | «Часам ещё чего-то не хватает. Загляну в гостиную.» | "The clock still needs something. I'll look in the drawing room." | комната, не предмет |
| HINT-NAV-HALL01-M-DIN | не хватает ключа | «Часам ещё чего-то не хватает. Загляну в столовую.» | "The clock still needs something. I'll look in the dining room." | |
| HINT-NAV-CASE01-A1 | `CASE-01`, область 1 | «Пора сложить, что я знаю о той ночи.» | "Time to put together what I know about that night." | test-set |
| HINT-NAV-CASE01-A2 | область 2 | «Улик всё больше. Пора разложить их по порядку.» | "The clues keep coming. Time to put them in order." | |
| HINT-NAV-CASE01-P1 | точно 1 | «Доска в блокноте. Ушёл ли Тарн сам?» | "The board in my notebook. Did Tarn leave on his own?" | test-set |
| HINT-NAV-CASE01-P2 | точно 2 | «Доска "Ушёл ли Тарн сам?" ждёт карточек.» | "The 'Did Tarn leave on his own?' board is waiting for cards." | |
| HINT-NAV-CASE01-R | готовность | «Карточек для доски у меня достаточно.» | "I've got enough cards for the board." | test-set |
| HINT-NAV-CASE01-M | не хватает фактов | «Для доски мне не хватает фактов. Я осмотрела не всё у ворот, у озера и в кабинете.» | "I'm missing facts for the board. I haven't checked everything at the gate, the lake and the study." | test-set, утв. |
| HINT-NAV-CASE01-M-RAIN | Л, Н: нет ни `CL-RAIN`, ни `CL-BARREL` | «Ночью шёл дождь — но чем это доказать? Лента в сторожке. Или кадка у фонтана.» | "It rained in the night — but how do I prove it? The tape in the gatehouse. Or the barrel by the fountain." | обе ветки Ф-I-3 |
| HINT-NAV-P21-A1 | `G-06`, область 1 | «Вероника верит в то, что можно доказать. Теперь мне есть что показать.» | "Veronica believes in what can be proved. Now I have something to show her." | |
| HINT-NAV-P21-A2 | область 2 | «Вероника в холле, у лестницы. Пора поговорить.» | "Veronica's in the hall, by the stairs. Time we talked." | |
| HINT-NAV-P21-P1 | точно 1 | «Вероника у лестницы. Покажу ей, что это не прогулка.» | "Veronica by the stairs. I'll show her this was no stroll." | |
| HINT-NAV-P21-P2 | точно 2 | «Холл, лестница, Вероника. Доказательства — при мне.» | "The hall, the stairs, Veronica. I have the proof with me." | |
| HINT-NAV-END2-A1 | конец зоны, есть `IT-LIB-KEY` | «Ключ от библиотеки у меня.» | "I have the library key." | |
| HINT-NAV-END2-P1 | конец зоны, точно | «Дверь библиотеки в холле. Ключ подойдёт.» | "The library door, in the hall. The key will fit." | |
| HINT-NAV-END2-A2 | конец зоны, П21 открыт | «Наверх теперь можно. Вероника разрешила.» | "I can go upstairs now. Veronica has said so." | |

---

## 11. Строки интерфейса новых экранов (`ui/strings.yaml`, без аудио)

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.reset | общая кнопка | Сброс | Reset | |
| pz.source | лоток «источник рядом» | Рядом: {source} | Beside it: {source} | `{source}` — подпись снимка или карточки |
| pz.attach | лоток `DIN-01`, `LIV-02` | Приложить из блокнота | Attach from notebook | |
| pz.stage | многоэтапные | Этап {n} из {m} | Stage {n} of {m} | |
| pz.kit01.title | `KIT-01` | Щит звонков: оборот | Bell board: back | |
| pz.kit01.check | кнопка | Проверка | Test | как на щите |
| UI-TUT-12 | первый экран `KIT-01` | Коснитесь перемычки, чтобы повернуть | Tap a link to turn it | |
| pz.kit02.question | `KIT-02` | Какая строка не сходится — и куда ушла разница? | Which entry doesn't add up — and where did the difference go? | |
| pz.kit02.claim.line | довод 1 | …эта строка расходится с ценами | …this entry doesn't match the prices | |
| pz.kit02.claim.explain | довод 2 | …а это объясняет, куда ушла разница | …and this explains where the difference went | |
| pz.kit02.claim.till | довод 3 | …и касса сходится до кроны | …and the till balances to the crown | |
| pz.liv01.title | `LIV-01` | Рамка изразцов | The tile frame | |
| UI-TUT-13 | первый экран `LIV-01` | Перетащите изразец в гнездо | Drag a tile into a socket | |
| UI-TUT-14 | `LIV-01`, С | Коснитесь изразца, чтобы повернуть | Tap a tile to turn it | |
| pz.liv02.title | `LIV-02` | Шкатулка | The box | |
| pz.liv02.flip | кнопка | Перевернуть | Turn over | |
| UI-TUT-15 | этап 1 `LIV-02` | Сдвиньте стенку пальцем | Slide a wall with your finger | |
| snaps.rotate | «Снимки», кнопка | Повернуть снимок | Rotate photo | инструмент на всех уровнях (решение 4) |
| pz.liv03.question | `LIV-03` | Что ретушёр убрал с копии? | What did the retoucher remove from the copy? | |
| pz.liv03.counter | счётчик | Найдено: {n} из {m} | Found: {n} of {m} | |
| pz.liv03.slow | пауза 2 с после 3 промахов за 10 с | Не торопиться | Easy does it | |
| pz.liv03.original | подпись | Оригинал | Original | |
| pz.liv03.copy | подпись | Копия | Copy | |
| pz.din01.title | `DIN-01` | Замок буфета | The dresser lock | |
| UI-TUT-16 | первый экран `DIN-01` | Проведите по кольцу, чтобы повернуть | Swipe along a ring to turn it | |
| UI-TUT-17 | первое применение вещи (`STUDY-01`) | Выберите вещь в сумке и коснитесь, к чему её приложить | Pick an item in the bag, then tap what to use it on | если в зоне 1 такой строки нет |
| pz.study02.title | `STUDY-02` | «Полночь» | Midnight | |
| UI-TUT-18 | `STUDY-03` | Ведите зеркальцем по промокашке | Slide the mirror over the blotter | |
| pz.hall01.title | `HALL-01` | Часы холла | The hall clock | |
| pz.hall01.stage1 | этап 1 | Механизм | Movement | |
| pz.hall01.stage2 | этап 2 | Завод и бой | Winding and striking | |
| pz.hall01.tray | лоток деталей | Детали | Parts | |
| pz.hall01.start | рычаг | Пустить | Start | |
| UI-TUT-19 | `HALL-01` | Перетащите деталь на место | Drag a part into place | |
| UI-TUT-20 | `HALL-01` | Коснитесь детали, чтобы перевернуть | Tap a part to turn it over | анкер |
| item.jar | сумка | Пустая баночка | Empty jar | |
| item.jar.desc | | Баночка из-под специй. Чистая. | A spice jar. Clean. | |
| item.sediment_jar | | Проба осадка | Residue sample | улика 1 |
| item.sediment_jar.desc | | Горький осадок из чашки Тарна. | Bitter residue from Tarn's cup. | при пробе из чайника — `item.sediment_jar.desc_pot` |
| item.sediment_jar.desc_pot | | Горький осадок из хозяйского чайника. | Bitter residue from the master's teapot. | |
| item.hand_mirror | | Карманное зеркальце | Pocket mirror | исчезает после `STUDY-03` |
| item.hand_mirror.desc | | Маленькое, по руке. | Small enough for the hand. | |
| item.poker | | Кочерга | Poker | |
| item.poker.desc | | Тяжёлая, из гостиной. | Heavy, from the drawing room. | |
| item.pendulum_bob | | Груз маятника | Pendulum bob | |
| item.pendulum_bob.desc | | Латунный диск с крюком. Лежал в шкатулке. | A brass disc with a hook. It was in the box. | |
| item.clock_key | | Ключ завода | Winding key | |
| item.clock_key.desc | | Квадратная головка. Лежал в буфете. | Square head. It was in the dresser. | |
| item.lib_key | | Ключ от библиотеки | Library key | |
| item.lib_key.desc | | С биркой «Библиотека». Выпал из часов. | Tagged 'Library'. It fell out of the clock. | |
| item.clock_card | | Карточка с прорезями | Punched card | |
| item.clock_card.desc | | На обороте — ряд маленьких циферблатов. | A row of tiny clock faces on the back. | шифр 9.2 — позже |
| item.owlpath | | Совиный путь | The Owl Path | мешочек перьев |
| item.owlpath.desc | | Перьев: {n}. | Feathers: {n}. | |
| doc.path.meta | страница блокнота | Метазагадка | The meta-puzzle | восемь пустых контуров |
| snap.painting | «Снимки» | Картина «Сова над озером» | 'Owl over the Lake' painting | LL-2 |
| snap.bus | | Расписание автобуса | Bus timetable | |
| snap.placecards | | Карточки рассадки | Place cards | LL-6 |
| snap.box_photo | | Снимок: Тарн со шкатулкой | Photo: Tarn with the box | |
| snap.midnight_sketch | | Эскиз «Полночи» | Sketch of Midnight | |
| snap.tiles_sketch | | Эскиз изразцов | Sketch of the tiles | |
| snap.cup | | Чашка Тарна | Tarn's cup | для лотка `DIN-01` |
| vp.VP-HALL-1 | название точки / карта | Холл | The hall | |
| vp.VP-CORR-1 | | Восточный коридор | East corridor | |
| vp.VP-LIV-1 | | Гостиная: камин | Drawing room: fireplace | |
| vp.VP-LIV-2 | | Гостиная: у окна | Drawing room: window | |
| vp.VP-DIN-1 | | Столовая | Dining room | |
| vp.VP-KIT-1 | | Кухня | Kitchen | |
| vp.VP-STUDY-1 | | Кабинет: стол | Study: desk | |
| vp.VP-STUDY-2 | | Кабинет: альков | Study: alcove | |
| exit.to_hall | метка перехода | В холл | To the hall | |
| exit.to_corr | | В восточный коридор | To the east corridor | |
| exit.to_living | | В гостиную | To the drawing room | |
| exit.to_window | | К окну | To the window | |
| exit.to_fireplace | | К камину | To the fireplace | |
| exit.to_dining | | В столовую | To the dining room | |
| exit.to_kitchen | | На кухню | To the kitchen | |
| exit.to_study | | В кабинет | To the study | |
| exit.to_alcove | | К алькову | To the alcove | |
| exit.to_desk | | К столу | To the desk | |
| exit.to_terrace | | На террасу | To the terrace | П19 |
| exit.to_house | с аллеи через террасу | В кабинет через террасу | Into the study by the terrace | |
| map.floor1 | заголовок плана | Первый этаж | Ground floor | |
| UI-END2-01 | экран конца зоны, заголовок | Конец зоны 2 | End of zone 2 | |
| UI-END2-02 | подзаголовок | Библиотека и второй этаж — следующая зона | The library and the upper floor — next zone | |
| UI-END2-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | |
| UI-END2-04 | статистика | Улик акта I: {n} | Act I clues: {n} | |
| UI-END2-05 | карточка, если не всё решено | Остались нерешённые загадки. Идти дальше? | Some puzzles are still unsolved. Go on? | |
| UI-END2-06 | список (Л, Н) | Не осмотрено: | Not yet examined: | |
| UI-END2-07 | кнопка | Продолжить | Continue | |
| UI-END2-08 | кнопка | Остаться | Stay | |

---

## 12. Счёт и проверка

### 12.1. Счёт

| Группа | Реплик (`DLG/FB/LOGIC/HINT/REACT`) | Из них новых | Где |
|---|---|---|---|
| Вход | 8 | 8 | 1 |
| Осмотр (8 точек, состояния, уровни, отличия `LIV-03`, `ALLEY-003B/012D`) | 76 | 74 (`CLIP-001/002` — утв. в библии 13.4; `CLIP-002` получил EN) | 2 |
| Запертые двери | 28 | 28 | 3 |
| Марта на кухне | 27 | 18 (9 утв. — библия 13.7: `KIT-001…004, 010…012`, `DIN-001/002`) | 4.1 |
| Вероника | 12 | 12 | 4.2 |
| Феликс | 20 | 20 | 4.3 |
| Юлиан (`BILJ-031`, акт V) | 1 | 1 | 4.4 |
| П21 + `CASE-010` | 10 | 5 (`P21-001…005` утв. в библии 13.2, EN новый) | 4.5 |
| «Почему» | 21 | 12 (9 — из test-set, 2 из них с правкой) | 8.2 |
| Реакции на ошибку | 34 | 7 (27 — из test-set, впервые с EN) | 8.3 |
| Реакции после решения | 33 | 33 (черновик writer.md, принят директором) | 9 |
| Подсказки | 76 | 53 (23 — из test-set, 2 с правкой) | 10 |
| **Итого** | **346** | **271** | |

Строки интерфейса и документы (без аудио): подписи тем 22; документы 27 (вырезки 5, дневник 2, книга Марты и `KIT-02` 12, промокашка 4, записки 4 — с заголовками); надписи в мире 23; улики, вопросы, факты, коды 27; цели 23; доска `CASE-01` 15; новые экраны, сумка, снимки, точки, переходы, конец зоны 90 — **итого 227 ключей**.

### 12.2. Проверка

- **Голос Клары (13.8, одна из пяти на локацию).** Холл: самолюбование одно (`HALL-005`) на ~27 реплик холла (вход, осмотр, двери, `REACT-HALL01`). Кухня: одно (`REACT-KIT02-1`) на ~30. Гостиная: ни одного прямого («неисправимы» — о Тарне). Кабинет: «лучшая улика утра» (`STUDY01-1`) — о баночке, с поправкой «Марта простит». Двери — ни одного. Обращения к Тарну: гостиная — `LIV02-1`, холл — `HALL01-2`; в других локациях нет. Зачины реакций не повторяются; «X из меня Y» в зоне 2 нет.
- **Не больше доказанного.** Вывод В доски, `LOGIC-CASE-01/-B`, `P21-*`, `S-04 hard` не говорят «подстава», «подложили, чтобы…», «нарочно»; Тарн не исключён. Слот С6 переписан без «нарочно».
- **Время и место.** 19:45 — `KIT-042/044` и факт «Люди»; 23:30 — `BILJ-031` (акт V); расписание — время только на картинке, условие ≥ 23:20 (5.6); кадка вылита в 20:00 (`KIT-030`, книга), «у фонтана» — как в зоне 1; провод — «вниз, к погребу» (`LOGIC-KIT-01`, `KIT-120D`). Дневник — 21:30, обрыв; строки о ключе (LL-1) в нём нет. Часы холла: в текстах времени нет.
- **Кто что знал.** Марта о пальто не говорила в доме (`GATEM-051`) → Вероника удивлена (`P21-006`). Феликс не называет время автобуса и не говорит о шляпе. Юлиан о 23:30 — только в акте V. Доктор и Ида не появляются (`KIT-080`).
- **Копии обязательного знания.** Чашки — пустое место + чашка в кабинете (`DIN-100/102`, `STUDY-005`); звонок — флажок и шнур (`KIT-101`, `LIV-013`); нотариус — промокашка (`doc.notary.main`) и дневник; кадка — книга (`doc.ledger.*`); 19:45 — Марта на кухне всю зону + факт; автобус — расписание (`HALL-012`); пальто в алькове — крючки (`STUDY-010`) и вешалка (`HALL-016`).
- **Локализация.** Игры слов нет. Класс C — только промокашка (5.4); «десяток» → "per ten"; "paraffin" (брит.). Знак «маятник в квадрате» — картинка. Цифры времени — 24 ч.

---

## 13. Левел-дизайнеру: что согласовать / поменять в spec

1. **ID**, которые я ввёл сам (spec ещё не было): цели `G-04…G-07`, `S-04…S-08`; карточки `CL-BELL-WIRE`, `CL-HALL-CLOCK`, `CL-FAMILY-CUPS` (обманки пула С); вопросы `Q-CUP`, `Q-BOX`, `Q-WIRE`; узлы подсказок `P18`, `P21`, `END2`; темы `MARTHA.meter/barrel/dinner/things/teapot/seating/where`, `VERONICA.police/upstairs/meeting/prints/notstroll`, `FELIX.telegram/lake/shed/prints/office/bus`. Если в spec другие — меняю ID у себя, тексты те же.
2. **П21 и `STUDY-02`.** Добавлены `DLG-P21-008/009` — причина в мире, почему Вероника ждёт и записку «Полночи». Если `CASE-01` решена раньше `STUDY-02` — мысль `DLG-CASE-010` вместо «Дальше: Показать Веронике»; тема «Это не прогулка» появляется только при обоих.
3. **`HALL-01` раньше `STUDY-02`.** После записки звучит `DLG-STUDY-031`; цель `G-05` не ставится, сразу `G-07`. Подсказка `HINT-NAV-HALL01-A2` не ссылается на записку.
4. **`CL-BARREL`** выдаётся в двух порядках: `DLG-KIT-110` (книга после кадки) и `DLG-ALLEY-003B` (кадка после книги). `logic_line` доски выбирается по карточке в С1 (или, на Л, по наличию `CL-RAIN`): `LOGIC-CASE-01` / `LOGIC-CASE-01-B`.
5. **Доска `CASE-01`**: новые выводы А и Б тоже переформулированы (А — «ночью, в дождь, и утонул», Б — «уехал в 23:10») — чтобы на Л каждый неверный вывод опровергался слотом (А, Г — С2; Б — С5). Прошу заново проверить единственность на трёх уровнях.
6. **Расписание автобуса**: тестовые значения — 5.6 (последний к воротам 23:25, вечерний в город 19:50).
7. **`STUDY-01`**: «соскрести» → «собрать осадок со дна» (в чашке остаток холодного чая, `INTRO-009`); в test-set К5-пресет поправить.
8. **`KIT-01`** в puzzle-list: «провод в стену восточного крыла» → «вниз, к погребу».
9. **`LIV-02` stage 1 logic** для Л и С — параметр `{max_dots}` (или отдельные строки — скажи, сделаю).
10. **Тексты test-set с правкой**: `HINT-NAV-LIV02-R`, `HINT-NAV-STUDY02-R` (убрано «в этой комнате», «на этом столе» — библия 8); `LOGIC-HALL-01-S1` (без «средней»); слот С6 (без «нарочно»).
11. **В данных зоны 1**: `card.cl_hat` в `strings.yaml` («Шляпа на пальто сухая целиком») расходится с библией 6.8 и test-set К3 («Шляпа лежит на пальто, тоже сухая»). Для доски нужен один текст — предлагаю оставить библейский.
12. Часы холла после `HALL-01` не должны показывать 5:20, 17:20, 9:40; стрелки на снимках мастерской (`LIV-042`) — нечитаемы как время.
