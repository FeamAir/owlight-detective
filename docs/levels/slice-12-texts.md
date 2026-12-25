# Зона 12 «Башня: Тихая камера и механизм» — тексты RU/EN

Статус: **v0.1 (24.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-12-spec.md` **v0.1** и решению директора 85 (`docs/00-brief.md`). Если ID здесь и в spec разойдутся, ID берётся из spec, текст — отсюда. Новые ID и правки spec — раздел 13, правки библии — раздел 15.
Опоры:
- библия **v7.1**: 6.6 (развязка), 6.7 (перья), 13.1 (`DLG-QUIET-001…017`), 13.4 (заметка о ярмарке), 3 (Тарн говорит Кларе «ты», как на ярмарке);
- `docs/story/dialogue-style.md`;
- `slice-11-texts.md` — формат; `slice-08-texts.md` — голос Тарна (валики); `slice-10-texts.md` — `CL-STEAM-SET`, щит передач; `slice-07-texts.md` — `item.hook_pole`; `slice-02-texts.md` — `code.melody`, `doc.clip001`.

---

## 0. Правила файла

- **Формат** — как `slice-11-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`; RU в «ёлочках», EN в "прямых"; цитата внутри RU — в "прямых", внутри EN — в 'одинарных'. Документы и интерфейс: `Ключ | Где | RU | EN | Заметка`, без кавычек. Символа `|` в текстах нет.
- **Числа.** Только подстановки `[a-z_]` из `text_params` spec 11.1: `{found_at}` (время из вырезки, test '17:20', release '16:50'), `{lock_steps}` (список «замка», рисует код), в итогах — `{n}`, `{m}`. Времени ярмарки цифрами нет нигде, в том числе на циферблате и в `LOGIC-MECH-04`. Сюжетные константы словами, одинаковые в test и release: «шесть» перьев (`DLG-QUIET-011`, библия), «тридцать лет» (`DLG-QUIET-013`, библия). Числа на экранах загадок (зубья, риски, щелчки) — картинка.
- **Голос Тарна.** Кларе — «ты» (библия 3: в камере — как на ярмарке). Фразы короткие, мастерские, без жалоб; тот же человек, что на валиках зоны 8, только тише. Клара Тарну — «вы».
- **Голос Клары.** Самолюбование — не чаще одной реплики из пяти на место: камера — `REACT-QUIET01-1`, механизм — `REACT-MECH01-1` (с поправкой).
- **Чего никто не говорит в зоне 12** (spec 9):
  - **имя Феликса** — ни Тарн, ни Клара. Тарн о нём: «тот, кто кормил», «он». Имя — только в обвинении (зона 13);
  - Клара не говорит «он виновен», «похититель», «преступник»;
  - **предчувствия**: ни «будь осторожна», ни «он придёт». Бой колоколов — факт звука (`DLG-Z12-010`), не тревога. Просьба Тарна о «замке» — план, а не страх.
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели на С без адреса (`*.hard`). Тема `TARN12.hint` на С не открывается.
- **Ключи** не повторяют ключи зон 1–11 (проверено по `slice-01…11-texts.md` и `game/data/ui/*.yaml`). Переиспользуются без копирования: `item.owl`, `item.hook_pole`, `code.melody`, `doc.clip001`, `nb.tab.snaps`. Занятый ключ, которого избегаю: `nb.margin.cellar` (зона 10).
- **Программисту (sync):** раздел `TEXTS12` — от «## 1. Вход» до «## 11. Строки интерфейса». Говорящие `КЛАРА`, `ТАРН` уже есть в `SPEAKERS`. Зону 12 добавить в `LATER_ZONES`.

### 0.1. Ответы на вопросы ЛД (spec 16)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | **Сцена Тарна: вода, лестница, обещание** | Фляги у Клары нет, нового предмета не заводим. В камере под окошком стоит кувшин, на дне ещё есть вода (подали прошлой ночью). Тарну до двери не дойти, Клара наливает ему кружку (`DLG-QUIET-021…022`). Потом библейские `010…017` и новая `018`: механизм умеет запирать лестницу, перевести в «замок» прежде, чем подниматься (библия 6.6 — смысл `CL-TARN-ASK`; в `017` его нет). В конце Клара предлагает вывести Тарна ходами; Тарн: «Мне не дойти — ни ходами, ни по лестнице… Только дверь не закрывай»; Клара: «И вернусь за вами» (`023…026`). Без предчувствий. **Порядок сцены:** 001, 020, 021, 022, 010, 011, 012, 013, 014, 015, 016 (на С вместо неё `015-H`), 018, 017, 023, 024, 025, 026 |
| 2 | **Имя Феликса** | Согласна: Тарн не называет. В `TARN12.felix` Клара спрашивает прямо «Кто он?», и Тарн отказывается **по причине**: «Ты и сама знаешь. Докажи — а не повтори за мной» (`DLG-TARN12-006`). Это держит вес обвинения зоны 13 и в характере Тарна («ты умеешь смотреть») |
| 3 | **`DLG-QUIET-040`** | «Тарн зачёркивал строки. А какие-то потом повторял — и ставил галочку.» Факт о стене, не способ. Только Л и Н |
| 4 | **Огарок** | Оставил тот, кто кормил: подал в окошко вместе с хлебом. Две строки: Клара у миски видит воск, как у лесенки в ходах (`DLG-QUIET-031`, связь с зоной 11 `DLG-PASS-003`); Тарн в теме `TARN12.felix`: «Огарок подал он же. Видно, пожалел» (`DLG-TARN12-004`). Это даёт Феликсу человеческую черту без оправдания |
| 5 | **Бой колоколов** | «Теперь знает весь дом» — прямо и с оттенком угрозы. Взяла мягче и фактом звука: «Колокола слышно на весь дом. Теперь все знают, что башня открыта.» (`DLG-Z12-010`). «Не спрятаться» — предчувствие, не беру |
| 6 | **Окно «Всё ли собрано?»** | `UI-P39-CHECK-01…06` (раздел 11): заголовок, одна строка «Дальше — наверх. Обратно в дом дороги не будет.», заголовок списка «Ещё не найдено:», строка «Всё необязательное найдено.» для пустого списка, кнопки «Подняться» / «Ещё не сейчас». О том, что наверху, — ничего |
| 7 | **Темы Тарна** | `TARN12.felix` — 6 реплик (вопрос, «тот, кто кормил», огарок, «кто он?» — отказ); `TARN12.path` — 3 (зачем перья, «наверху они станут крыльями» — эхо `DOC-PATH-001`); `TARN12.hint` — 3, Л и Н (механизм наверху, записки здесь; «сначала замок»; после колоколов — «иди наверх»). Глаза совы и метки мастеров Клара в теме **не** называет: это решение `OBS-05` (зона 13) |
| 8 | **Вырезка в релизе** | **Проблема есть.** В `slice-02-texts.md` (строка `doc.clip001`) и в `game/data/ui/strings_zone2.yaml` время стоит **цифрами «17:20»**, а заметка в texts говорит про `{fair_time}`. В релизе вырезка покажет тестовое время, и `MECH-04` в релизе (ответ 4:50) станет нерешаемым. Правка — раздел 13 п. 1: текст с `{found_at}` (имя из spec 11.1, а не `{fair_time}`), в зоне 2 нужен `text_params.found_at`. В библии 13.4 — то же (раздел 15) |
| 9 | **Реплики-блокировки** | Раздел 3 и 4. **`DLG-MECH-041`** в spec («Это знает только он») звучит, когда нет `CL-BELL-HOUR`, то есть **до камеры** — Клара ещё не знает, что Тарн жив и что час у него. Заменено: «Стрелки ходят. Но на какой час их ставить?». **`DLG-MECH-002`** — без «сначала дверь» как приказа: «Пустить можно — но зачем? Может, ответ за дверью внизу». Добавлены `DLG-MECH-033/034` (щит без рычага режима / без хода) и `052` (колокола без боя) — в 3.2 их нет, но условия там есть (13 п. 4) |
| 10 | **Цели** | `goal.g50…g52` + `.where` / `.hard` — раздел 9 |

### 0.2. Словарь зоны 12

| RU | EN | Заметка |
|---|---|---|
| Тихая камера | the Silent Chamber | как у директора |
| нижняя площадка башни | the tower's lower landing | как зона 11 |
| окошко (для еды), засов | the hatch, the bolt | |
| плита с дисками, кольцо | the plate with discs, the ring | |
| записки углём | the charcoal notes | |
| комната механизма, клеть | the mechanism room, the cage | |
| станина, вал, муфта, храповик, шестерня | the frame, shaft, coupling, ratchet, gear | |
| «прямо» / «через шестерню» | 'direct' / 'via a gear' | надписи муфт |
| установочный циферблат, изнанка циферблата | the setting dial, the back of the clock face | |
| щит, рычаг, колесо, тяга, стопор | the panel, lever, wheel, linkage, stop | |
| режим «замок» | 'lock' mode | |
| нижний пролёт | the lower flight | решётка G1 |
| рукоять, колокол, молоточек | handle, bell, hammer | |
| бой | the strike | часы, колокола |
| перстень «Сова в круге» | the signet ring, 'Owl in a Circle' | |

---

## 1. Вход (`EV-ZONE12-ENTER`, `cu_tower_landing`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z12-001 | продолжение кадра зоны 11 · КЛАРА (мысли, thoughtful) | «Дверь. А внизу — окошко, как для миски.» | "A door. And low down — a hatch, the size of a bowl." | → `G-50`, автосохранение |
| DLG-Z12-002 | касание `HS-TOW-HATCH` · КЛАРА (мысли, thoughtful) | «Засов на окошке — снаружи. Отсюда кто-то подавал еду.» | "The hatch bolts from the outside. Someone has been passing food in from here." | |
| DLG-Z12-003 | касание `HS-TOW-DOOR`, первый раз · КЛАРА (мысли, calm) | «На плите — сова. Вокруг — диски со знаками.» | "An owl on the plate. Around it — discs with signs." | без «как моя»: это решение |
| DLG-Z12-004 | касание `HS-TOW-STAIR`, первый раз · КЛАРА (мысли, calm) | «Винтовая лестница — наверх, в темноту.» | "A spiral stair — going up, into the dark." | |

---

## 2. Тихая камера

### 2.1. Дверь (`QUIET-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-TOW-010 | после `QUIET-01`, дверь открылась · КЛАРА (мысли, surprised) | «Та же сова. Тот же клюв — только смотрит на меня.» | "The same owl. The same beak — only it's looking at me." | `GT-P37` |

### 2.2. Сцена Тарна (`EV-TARN-FOUND`)

Порядок: 001, 020, 021, 022, 010, 011, 012, 013, 014, 015, 016 (Л, Н) / 015-H (С), 018, 017, 023, 024, 025, 026.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-QUIET-001 | Клара входит, на лавке у стены · ТАРН (smile) | «Я знал, что ты её сбережёшь. Ты и тогда смотрела внимательнее всех.» | "I knew you'd keep her safe. Even then you looked more carefully than anyone." | библия 13.1; «её» — сову |
| DLG-QUIET-020 | КЛАРА (surprised) | «Господин Тарн… Я ищу вас с самого приезда.» | "Mr Tarn… I've been looking for you since the day I arrived." | новая |
| DLG-QUIET-021 | КЛАРА (calm) | «Вот, пейте. В кувшине у двери ещё осталась вода.» | "Here, drink. There's still some water in the jug by the door." | новая; кружка у миски |
| DLG-QUIET-022 | ТАРН (smile) | «Спасибо. До двери я сегодня уже не дохожу.» | "Thank you. I can't manage as far as the door today." | новая; без жалобы |
| DLG-QUIET-010 | ТАРН (calm) | «Перья. Сколько ты собрала?» | "The feathers. How many have you gathered?" | библия |
| DLG-QUIET-011 | КЛАРА (calm) | «Шесть. И печатку из часовни.» | "Six. And the seal from the chapel." | библия; все перья на обязательном пути |
| DLG-QUIET-012 | ТАРН (calm) | «Тогда возьми и мою.» | "Then take mine as well." | → `IT-SIGNET` |
| DLG-QUIET-013 | ТАРН (thoughtful) | «Наверху наши метки должны встать рядом. Я тридцать лет не решался.» | "Up above, our marks must stand side by side. For thirty years I didn't dare." | библия; «тридцать» — сюжет |
| DLG-QUIET-014 | ТАРН (calm) | «Башня отзовётся только на свой час. Час, когда я нашёл тебя на ярмарке.» | "The tower will answer only to its own hour. The hour I found you at the fair." | → `CL-BELL-HOUR` |
| DLG-QUIET-015 | КЛАРА (thoughtful) | «Я не помню, который был час.» | "I don't remember what time it was." | библия |
| DLG-QUIET-016 | Л и Н · ТАРН (smile) | «Зато я сохранил газету. Она в моей папке.» | "But I kept the newspaper. It's in my folder." | библия; на С не звучит |
| DLG-QUIET-015-H | только С, вместо 016 · ТАРН (smile) | «Вспомнишь. Ты умеешь смотреть.» | "You'll remember. You know how to look." | новая; эхо ярмарки, без адреса |
| DLG-QUIET-018 | ТАРН (calm) | «Механизм наверху умеет запирать лестницу. Переведи его в "замок" — прежде чем подниматься.» | "The mechanism up there can lock the stairs. Put it into 'lock' — before you go up." | новая; смысл `CL-TARN-ASK` (библия 6.6) |
| DLG-QUIET-017 | ТАРН (thoughtful) | «А как запереть лестницу — на стене. Я писал так, чтобы он не понял.» | "And how to lock the stairs — that's on the wall. I wrote it so that he wouldn't understand." | → `CL-TARN-ASK`; «он» без имени |
| DLG-QUIET-023 | КЛАРА (calm) | «Идёмте отсюда. Я выведу вас ходами в дом.» | "Let's get you out of here. I'll take you back to the house through the passages." | новая |
| DLG-QUIET-024 | ТАРН (calm) | «Мне не дойти — ни ходами, ни по лестнице. Я подожду здесь. Только дверь не закрывай.» | "I'd never make it — not through the passages, not up the stairs. I'll wait here. Just don't close the door." | новая |
| DLG-QUIET-025 | КЛАРА (calm) | «Не закрою. И вернусь за вами.» | "I won't. And I'll come back for you." | новая |
| DLG-QUIET-026 | ТАРН (smile) | «Знаю. Ступай, Клара.» | "I know. Go on, Clara." | → `G-51`, закрыт `Q-TARN`, автосохранение |

### 2.3. Камера: осмотр

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-QUIET-030 | миска у двери · КЛАРА (мысли, thoughtful) | «Хлеб тот же, что в тайнике. Та же краюха.» | "The same bread as in the cache. The same loaf." | |
| DLG-QUIET-031 | огарок у миски · КЛАРА (мысли, thoughtful) | «Огарок. Воск — как у лесенки в ходах.» | "A candle stub. The same wax as by the ladder in the passages." | 16 п. 4 |
| DLG-QUIET-041 | `HS-QUIET-WALL`, первое касание · КЛАРА (мысли, calm) | «Циферблаты углём, у каждого две стрелки. Строка за строкой.» | "Clock faces in charcoal, two hands on each. Line after line." | все уровни; без сравнения с перфокартой |
| DLG-QUIET-040 | Л и Н, следом · КЛАРА (мысли, thoughtful) | «Тарн зачёркивал строки. А какие-то потом повторял — и ставил галочку.» | "Tarn crossed lines out. And some he repeated afterwards — and put a tick." | факт, не способ; на С не звучит |
| DLG-QUIET-042 | после `QUIET-02` · КЛАРА (мысли, calm) | «Записано. Что и чем — по порядку Тарна.» | "Written down. What to move, and how — in Tarn's order." | → `CL-LOCK-MODE`, автосохранение |

---

## 3. Комната механизма — КЛАРА (мысли)

### 3.1. Вход и общее

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MECH-001 | первый вход в VP-MECH-1 · КЛАРА (мысли, surprised) | «Комната механизма. Клеть, щит на стене — а над решёткой колокола.» | "The mechanism room. The cage, a panel on the wall — and above the grating, the bells." | |
| DLG-MECH-002 | следом, если сцены Тарна ещё не было · КЛАРА (мысли, thoughtful) | «Всё стоит. Пустить можно — но зачем? Может, ответ за дверью внизу.» | "Everything's still. I could start it — but why? Perhaps the answer is behind the door below." | вместо «Сначала — дверь внизу» (0.1 п. 9) |
| DLG-MECH-060 | касание решётки П39 до колоколов · КЛАРА (мысли, calm) | «Решётка над лестницей. Заперта.» | "A grille over the stairs. Locked." | все уровни (spec v0.3) |

### 3.2. Станина (`MECH-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MECH-010 | `HS-MECH-FRAME`, первое касание · КЛАРА (мысли, thoughtful) | «Вал снизу — из котельной. Муфты, храповики. И одно гнездо пустое.» | "The shaft from below — from the boiler room. Couplings, ratchets. And one empty socket." | |
| DLG-MECH-012 | только С, следом · КЛАРА (мысли, thoughtful) | «На валу стрелки не видно — всё в смазке.» | "No arrow to be seen on the shaft — it's all under grease." | факт; на Л и Н стрелка есть |
| DLG-MECH-011 | после `MECH-01` · КЛАРА (мысли, surprised) | «Пошло. Стрелки на циферблате дрогнули.» | "It's moving. The hands on the clock face gave a twitch." | → `CL-MECH-RUN`, автосохранение |

### 3.3. Высокий рычаг (`MECH-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MECH-020 | касание рукой · КЛАРА (мысли, calm) | «Рычаг под колесом колоколов. Рукой не дотянуться.» | "A lever under the bell wheel. Out of reach." | |
| DLG-MECH-021 | после `MECH-02` · КЛАРА (мысли, smile) | «Шест из лодочного сарая пригодился и здесь.» | "The pole from the boathouse comes in handy here too." | → `CL-MODE-LEVER`; spec «с мостков» → по `item.hook_pole.desc` |

### 3.4. Башенные часы (`MECH-04`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MECH-040 | касание без `CL-MECH-RUN` · КЛАРА (мысли, calm) | «Стрелки не сдвинуть. Механизм стоит.» | "The hands won't budge. The mechanism isn't running." | |
| DLG-MECH-041 | касание без `CL-BELL-HOUR` · КЛАРА (мысли, thoughtful) | «Стрелки ходят. Но на какой час их ставить?» | "The hands move. But what hour should they be set to?" | без «он»: может звучать до камеры (0.1 п. 9) |
| DLG-MECH-042 | Л и Н, первое касание с ходом · КЛАРА (мысли, calm) | «Установочный циферблат. Его стрелки ходят вместе с большими.» | "The setting dial. Its hands move with the big ones." | |
| DLG-MECH-043 | только С, то же · КЛАРА (мысли, thoughtful) | «Гнездо пустое — установочного циферблата нет. Остаётся большой, с изнанки.» | "The socket's empty — the setting dial is missing. That leaves the big one, from behind." | |
| DLG-MECH-044 | после `MECH-04` · КЛАРА (мысли, calm) | «Часы на часе ярмарки. Бой взведён.» | "The clock stands at the hour of the fair. The strike is wound." | → `CL-BELLS-ARMED` |

### 3.5. Щит режима (`MECH-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MECH-034 | касание без `CL-MECH-RUN` · КЛАРА (мысли, calm) | «Щит не отвечает, пока механизм стоит.» | "The panel's dead while the mechanism stands still." | новая (13 п. 4) |
| DLG-MECH-033 | ход есть, нет `CL-MODE-LEVER` · КЛАРА (мысли, thoughtful) | «Рычаги не идут. Режим держит что-то ещё — повыше.» | "The levers won't go. Something else holds the mode — higher up." | новая (13 п. 4) |
| DLG-MECH-030 | ход и рычаг есть, нет `CL-LOCK-MODE` · КЛАРА (мысли, thoughtful) | «Рычаги, колёса, тяги. В каком порядке их трогать?» | "Levers, wheels, linkages. In what order do I touch them?" | spec 3.2 |
| DLG-MECH-031 | всё есть, первое касание · КЛАРА (мысли, calm) | «Рычаги и колёса со знаками. За стеклом — тяги.» | "Levers and wheels with signs. Behind the glass — linkages." | |
| DLG-MECH-032 | после `MECH-03` · КЛАРА (мысли, calm) | «Взведено. Нижний пролёт закроется за тем, кто пойдёт вниз.» | "It's set. The lower flight will close behind whoever goes down." | → `CL-LOCK-SET`, `G-52`, автосохранение |

### 3.6. Колокола (`MECH-05`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-MECH-050 | касание без `CL-LOCK-SET` · КЛАРА (мысли, calm) | «Сначала — замок на лестницу. Тарн просил.» | "The lock on the stairs first. Tarn asked me to." | если нет обоих условий — эта |
| DLG-MECH-052 | замок есть, нет `CL-BELLS-ARMED` · КЛАРА (мысли, calm) | «Рукояти не поддаются. Бой не взведён.» | "The handles won't move. The strike isn't wound." | новая (13 п. 4) |
| DLG-MECH-051 | Л и Н, первое касание · КЛАРА (мысли, calm) | «Рукояти в ряд. От каждой — проволока вверх, к колоколу.» | "A row of handles. From each one, a wire runs up to a bell." | |
| DLG-MECH-051-H | только С, то же · КЛАРА (мысли, thoughtful) | «Рукояти в ряд. Проволоки уходят в короб. На коробе — латунная схема, у одной точки выбито: "лестница".» | "A row of handles. The wires vanish into a casing. On the casing — a brass diagram, one point marked 'stairs'." | факт, не способ (spec v0.3, 6.8); слово «лестница» / "stairs" — то же, что на схеме [LOC-IMG] |

---

## 4. Тарн: темы после сцены (`TARN12.*`, камера)

### 4.1. «Кто вас запер?» (`TARN12.felix`)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-TARN12-001 | `TARN12.felix` · КЛАРА (calm) | «Кто вас запер?» | "Who locked you in?" | |
| DLG-TARN12-002 | ТАРН (guarded) | «Тот, кто кормил. Каждую ночь — хлеб в окошко, и ни слова.» | "The one who fed me. Every night — bread through the hatch, and not a word." | без имени |
| DLG-TARN12-003 | КЛАРА (thoughtful) | «А огарок?» | "And the candle stub?" | |
| DLG-TARN12-004 | ТАРН (sad) | «Огарок подал он же. Видно, пожалел.» | "He passed that in too. Took pity, I suppose." | 16 п. 4 |
| DLG-TARN12-005 | КЛАРА (calm) | «Кто он?» | "Who is he?" | |
| DLG-TARN12-006 | ТАРН (calm) | «Ты и сама знаешь. Докажи — а не повтори за мной.» | "You know already. Prove it — don't just repeat it after me." | отказ с причиной (0.1 п. 2) |

### 4.2. «Перья» (`TARN12.path`)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-TARN12-010 | `TARN12.path` · КЛАРА (thoughtful) | «Зачем перья, господин Тарн? Можно было просто написать.» | "Why the feathers, Mr Tarn? You could simply have written." | |
| DLG-TARN12-011 | ТАРН (smile) | «Написанное крадут. А путь надо пройти самой.» | "What's written gets stolen. A path has to be walked yourself." | |
| DLG-TARN12-012 | ТАРН (thoughtful) | «Перья — по всему дому, где я жил. Наверху они станут крыльями.» | "Feathers all through the house where I lived. Up above, they'll become wings." | эхо `DOC-PATH-001`; без глаз и меток (0.1 п. 7) |

### 4.3. «Что дальше?» (`TARN12.hint`, только Л и Н)

| ID | Тема / когда · говорящий | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-TARN12-020 | `TARN12.hint`, нет `CL-LOCK-SET` · ТАРН (calm) | «Механизм — наверху, по винтовой лестнице. Записки — здесь, на стене.» | "The mechanism's up the spiral stairs. The notes are here, on the wall." | навигация |
| DLG-TARN12-021 | то же, есть `CL-LOCK-MODE` · ТАРН (calm) | «Сначала замок. Потом пусть башня отзовётся.» | "The lock first. Then let the tower answer." | порядок из `CL-TARN-ASK`, не способ |
| DLG-TARN12-022 | после `EV-BELLS` · ТАРН (smile) | «Слышал. Иди наверх, Клара. Я подожду.» | "I heard. Go on up, Clara. I'll wait." | на С — тоже (не подсказка: решать уже нечего) |

---

## 5. Бой колоколов и решётка (`EV-BELLS`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z12-010 | после `MECH-05`, звук колоколов · КЛАРА (мысли, thoughtful) | «Колокола слышно на весь дом. Теперь все знают, что башня открыта.» | "The bells carry through the whole house. Now everyone knows the tower is open." | мягче spec (0.1 п. 5); факт, не тревога |
| DLG-Z12-011 | решётка П39 поднимается · КЛАРА (мысли, calm) | «Решётка над лестницей поднялась. Путь наверх открыт.» | "The grille over the stairs has lifted. The way up is open." | → `GT-P39`, автосохранение |

`UI-P39-CHECK-*` и `UI-END12-*` — раздел 11.

---

## 6. Экраны загадок: надписи и кнопки

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.quiet01.turn | кнопка, Н и С | Повернуть кольцо | Turn the ring | |
| pz.quiet02.act.up | действие в гнезде | поднять | raise | также для `{lock_steps}` |
| pz.quiet02.act.down | то же | опустить | lower | |
| pz.quiet02.act.right | то же | повернуть вправо | turn right | |
| pz.quiet02.act.left | то же | повернуть влево | turn left | |
| pz.quiet02.join | разделитель шагов `{lock_steps}` | ; | ; | пробел после — добавляет движок |
| pz.quiet02.write | кнопка, Н и С | Записать | Write down | |
| pz.mech01.direct | надпись на муфте | прямо | direct | |
| pz.mech01.gear | надпись на муфте | через шестерню | via a gear | |
| pz.mech01.rule | выбито на станине | d = (z₁ + z₂) : 2 | d = (z₁ + z₂) / 2 | знак деления — по языку; z с индексом — картинка, если шрифт не тянет |
| pz.mech01.start | кнопка, Н и С | Пустить | Start | |
| pz.mech02.mode.clock | положение рычага | часы | clock | |
| pz.mech02.mode.lock | положение рычага | замок / бой | lock / strike | «/» — не `|` |
| pz.mech04.forward | рукоять | Вперёд | Forward | |
| pz.mech04.back | рукоять | Назад | Back | |
| pz.mech04.strike | кнопка, Н и С | Пустить бой | Release the strike | |
| pz.mech03.arm | рычаг | Взвести | Set | |
| pz.mech03.reset | рычаг | Сброс | Reset | |
| pz.mech05.ring | кнопка, Н и С | Звонить | Ring | |
| pz.mech05.plate.stair | схема проводки на коробе, только С | лестница | stairs | надпись на схеме, [LOC-IMG] |
| sfx.z12.bells | субтитр звука | [Бьют колокола башни] | [The tower bells ring out] | |

---

## 7. Блокнот

### 7.1. Карточки, предметы, факты, вопросы

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| item.signet | `IT-SIGNET` | Перстень Тарна | Tarn's signet ring | |
| item.signet.desc | описание | На печатке — «Сова в круге». Тарн отдал мне перстень в Тихой камере. | The seal is an Owl in a Circle. Tarn gave it to me in the Silent Chamber. | |
| card.cl_bell_hour | `CL-BELL-HOUR` | Башня отзовётся на час, когда Тарн нашёл меня на ярмарке | The tower will answer to the hour when Tarn found me at the fair | без числа |
| card.cl_tarn_ask | `CL-TARN-ASK` | Тарн просит: прежде чем подниматься — механизм в «замок». Как — на стене камеры | Tarn asks: before going up — put the mechanism into 'lock'. How — on the chamber wall | |
| card.cl_lock_mode | `CL-LOCK-MODE` | Режим «замок» по запискам Тарна: {lock_steps} | 'Lock' mode, from Tarn's notes: {lock_steps} | порядок записки, не порядок щита |
| card.cl_mech_run | `CL-MECH-RUN` | Механизм башни пошёл: пар из котельной дошёл до часов | The tower mechanism is running: the boiler-room steam has reached the clock | |
| card.cl_mode_lever | `CL-MODE-LEVER` | Высокий рычаг — в положении «замок / бой» | The high lever is set to 'lock / strike' | |
| card.cl_bells_armed | `CL-BELLS-ARMED` | Башенные часы на часе ярмарки, бой взведён | The tower clock stands at the hour of the fair; the strike is wound | |
| card.cl_lock_set | `CL-LOCK-SET` | Нижний пролёт закроется за тем, кто пойдёт вниз | The lower flight will close behind whoever goes down | для зоны 13 |
| fact.tarn.found | «Люди → Тарн», после сцены | Найден в Тихой камере под башней. Ослаб; ни ходами, ни по лестнице ему не дойти | Found in the Silent Chamber under the tower. Weak; he can't manage the passages or the stairs | |
| fact.tarn.fed | «Люди → Тарн», `TARN12-002` | Запер и кормил его один человек — хлеб через окошко. Имени Тарн не назвал | One person locked him in and fed him — bread through the hatch. Tarn wouldn't give a name | |
| fact.tarn.signet | «Люди → Тарн», `QUIET-012` | Отдал мне свой перстень: «наверху наши метки должны встать рядом» | Gave me his signet ring: 'up above, our marks must stand side by side' | |
| q.tarn.closed | `Q-TARN` закрыт, после сцены | Тарн — в Тихой камере под башней | Tarn is in the Silent Chamber under the tower | ключа `Q-TARN` в данных нет (13 п. 6) |
| q.owl.closed | `Q-OWL` закрыт, после `QUIET-01` | Знаки на донце совы открывают Тихую камеру | The signs on the owl's base open the Silent Chamber | вопрос зоны 1 `q.owl` |
| nb.margin.quiet | после сцены Тарна | Ключ к нему я все эти годы носила в кармане. | All these years I carried the key to him in my pocket. | карандаш |
| nb.margin.bells | после `EV-BELLS` | Колокола — на весь дом. Час ярмарки пробил. | The bells — through the whole house. The hour of the fair has struck. | о звуке, не о беде |
| nb.casepage.zone12 | страница дела, после «Подняться» | 17 октября, вечер. Тихая камера под башней открылась знаками с моей совы. Тарн там — ослаб, но говорит. Он отдал мне перстень. Механизм башни пущен, нижний пролёт — в режиме «замок», часы — на часе ярмарки. Колокола пробили на весь дом, решётка наверх поднята. Тарн ждёт внизу, дверь открыта. | 17 October, evening. The Silent Chamber under the tower opened to the signs on my owl. Tarn is there — weak, but talking. He gave me his ring. The tower mechanism is running, the lower flight is in 'lock' mode, the clock stands at the hour of the fair. The bells rang through the whole house, and the grille to the top is up. Tarn is waiting below, the door open. | без имени Феликса |

### 7.2. Поля карточек

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_bell_hour.where | Тихая камера, слова Тарна | The Silent Chamber, Tarn's words |
| nb.clue.cl_bell_hour.seen | «Башня отзовётся только на свой час. Час, когда я нашёл тебя на ярмарке.» | 'The tower will answer only to its own hour. The hour I found you at the fair.' |
| nb.clue.cl_bell_hour.thought | Я того часа не помню. Кто-то его записал? | I don't remember that hour. Did someone write it down? |
| nb.clue.cl_lock_mode.where | Тихая камера, западная стена | The Silent Chamber, the west wall |
| nb.clue.cl_lock_mode.seen | Циферблаты углём; часть строк зачёркнута, одна — подтверждена. | Charcoal clock faces; some lines crossed out, one confirmed. |
| nb.clue.cl_lock_mode.thought | Это порядок Тарна. Совпадёт ли он с порядком щита? | That's Tarn's order. Will the panel agree with it? |
| nb.clue.cl_lock_set.where | Комната механизма, щит на северной стене | The mechanism room, the panel on the north wall |
| nb.clue.cl_lock_set.seen | Щит взведён: рычаги и колёса стоят по запискам. | The panel is set: levers and wheels stand as the notes say. |
| nb.clue.cl_lock_set.thought | Тарн просил — сделано. Сверху вниз дорога одна. | Tarn asked — it's done. There's only one way down from the top. |

---

## 8. Конец зоны

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z12-OPEN-A | «Ещё не сейчас» в окне П39 · КЛАРА (мысли, calm) | «Ещё минуту. Потом — наверх.» | "One more minute. Then — up." | П39 остаётся открытой |

`UI-P39-CHECK-*`, `UI-END12-*` — раздел 11.

---

## 9. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g50 | `G-50` | Дверь под башней | The door under the tower |
| goal.g50.where | Л, Н | Дверь на нижней площадке башни | The door on the tower's lower landing |
| goal.g50.hard | С | Что за дверью под башней? | What's behind the door under the tower? |
| goal.g51 | `G-51` | Механизм башни | The tower mechanism |
| goal.g51.where | Л, Н | Комната механизма — по винтовой лестнице; записки — на стене камеры | The mechanism room is up the spiral stairs; the notes are on the chamber wall |
| goal.g51.hard | С | Как перевести механизм в «замок»? | How do I put the mechanism into 'lock'? |
| goal.g52 | `G-52` | Наверх | Up to the top |
| goal.g52.where | Л, Н | Рукояти колоколов в комнате механизма | The bell handles in the mechanism room |
| goal.g52.hard | С | Как открыть путь наверх? | How do I open the way up? |

---

## 10. Логика, ошибки, реакции, подсказки

### 10.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли), после решения

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-QUIET-01 | `QUIET-01` | «Донце смотрит вниз. Дверь — на меня. Лево и право меняются местами.» | "The base faces down. The door faces me. Left and right swap places." | |
| LOGIC-QUIET-02 | `QUIET-02` | «Тарн зачёркивал, когда сомневался. И повторял, когда был уверен.» | "Tarn crossed out when he was unsure. And repeated when he was certain." | |
| LOGIC-MECH-01 | `MECH-01` | «Каждая лишняя шестерня поворачивает вал наоборот. Храповик говорит, нужен ли поворот.» | "Every extra gear turns the shaft the other way. The ratchet says whether a turn is needed." | |
| LOGIC-MECH-02 | `MECH-02` | «Рычаг поставили высоко, чтобы не тронули случайно. Шест — не случайность.» | "The lever was set high so nobody would knock it by chance. A pole is no chance." | новая |
| LOGIC-MECH-04 | `MECH-04` | «Башенный циферблат не знает, утро сейчас или вечер.» | "A tower clock face can't tell morning from evening." | без чисел (spec: «Семнадцать — это пять» — время в тексте) |
| LOGIC-MECH-03 | `MECH-03` | «Тарн написал, что сделать. Тяги решают, в каком порядке.» | "Tarn wrote what to do. The linkages decide in what order." | |
| LOGIC-MECH-05 | `MECH-05` | «Мелодия та же, что в холле. Колокола просто громче.» | "The same tune as in the hall. The bells are just louder." | |

### 10.2. Ошибки (`FB-*`)

Л — реплики ниже, паузы нет (решения 70, 83). Н и С — проверка целиком, пауза 3 → 6 → 10 с; текст не говорит, где ошибка (решение 76).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-QUIET01-E | Л, диск не тот | «Этот диск не щёлкнул.» | "That disc didn't click." | |
| FB-QUIET01-N | Н, С, «Повернуть кольцо» | «Кольцо не поворачивается.» | "The ring won't turn." | + пауза |
| FB-QUIET02-E | Л, гнездо не то | «Эта строка читается иначе.» | "That line reads differently." | |
| FB-QUIET02-N | Н, С, «Записать» | «Записка так не читается.» | "The notes don't read that way." | + пауза |
| FB-MECH01-E | Л, муфта или колесо не то | «Не сцепилось. Эта ступень не такая.» | "It didn't catch. This stage isn't right." | |
| FB-MECH01-N | Н, С, «Пустить» | «Вал дёрнулся и встал.» | "The shaft jerked and stopped." | + пауза |
| FB-MECH04-E | Л, стрелки не там | «Стрелки стоят не там.» | "The hands aren't in the right place." | |
| FB-MECH04-N | Н, С, «Пустить бой» | «Бой не взводится.» | "The strike won't wind." | + пауза |
| FB-MECH03-E | Л, тяга сдвинула лишний рычаг | «Тяга потянула лишний рычаг. Назад он не идёт — только "Сброс".» | "The linkage pulled the wrong lever. It won't go back — only 'Reset'." | место видно — это Л; «Сброс» без паузы |
| FB-MECH03-N | Н, С, «Взвести» | «Щит не взводится. Всё — в начало.» | "The panel won't set. Everything back to the start." | авто-«Сброс» + пауза |
| FB-MECH05-E | Л, не та нота | «Не та нота.» | "Wrong note." | |
| FB-MECH05-N | Н, С, «Звонить» | «Колокола сбились.» | "The bells fall out of tune." | + пауза |

`MECH-02` ошибок не имеет (предмет без выбора).

### 10.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`. У `MECH-02` ошибок нет — `-3` не нужен.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-QUIET01-1 | clean · smile | «Я эту сову знаю с детства. И снизу тоже.» | "I've known this owl since I was a child. From underneath, too." |
| REACT-QUIET01-2 | story · thoughtful | «Замок — под мою сову. Он задумал это ещё тогда, на ярмарке?» | "A lock made for my owl. Did he plan this even then, at the fair?" |
| REACT-QUIET01-3 | after_errors · calm | «Донце смотрит в пол, а дверь — на меня. Лево и право меняются, Клара.» | "The base faces the floor, the door faces me. Left and right swap, Clara." |
| REACT-QUIET02-1 | clean · calm | «Зачёркнутое — не всегда отменённое. Тарн просто сомневался вслух.» | "Crossed out isn't always cancelled. Tarn was just doubting out loud." |
| REACT-QUIET02-2 | story · thoughtful | «Из окошка эту стену видно наискось. Видно — и всё равно не прочесть.» | "From the hatch you see this wall at a slant. You can see it — and still not read it." |
| REACT-QUIET02-3 | after_errors · calm | «Я выбросила нужное вместе с лишним. Галочка стояла не для красоты.» | "I threw out what mattered along with the rest. That tick wasn't there for decoration." |
| REACT-MECH01-1 | clean · smile | «Ни одной лишней шестерни. Механик из меня вышел бы неплохой. Ну, сносный.» | "Not one gear too many. I'd have made a decent mechanic. Well, a passable one." |
| REACT-MECH01-2 | story · thoughtful | «Пар из котельной дошёл до самой башни. Весь дом — один механизм.» | "The steam from the boiler room has reached the tower itself. The whole house is one machine." |
| REACT-MECH01-3 | after_errors · calm | «Колесо подбирают не по расстоянию, а по полусумме. Это же выбито на станине.» | "You choose the wheel by the half-sum, not the distance. It's cut right into the frame." |
| REACT-MECH02-1 | clean · calm | «Крюк за кольцо — и рычаг пошёл.» | "Hook through the ring — and the lever gives." |
| REACT-MECH02-2 | story · thoughtful | «Высоко поставлен. Чтобы режим не сбили случайным плечом.» | "Set up high. So no stray shoulder could knock the mode." |
| REACT-MECH04-1 | clean · calm | «Час ярмарки. Башня помнит его лучше меня.» | "The hour of the fair. The tower remembers it better than I do." |
| REACT-MECH04-2 | story · thoughtful | «Тот самый вечер. Я сидела у павильона, а он спросил, на что я смотрю.» | "That very evening. I was sitting by the pavilion, and he asked me what I was looking at." |
| REACT-MECH04-3 | after_errors · calm | «Вечерний час на круглом циферблате — тот же, что утренний. Запомню.» | "On a round clock face, an evening hour looks just like a morning one. I'll remember." |
| REACT-MECH03-1 | clean · calm | «Сначала стопор, потом рычаг. И ни одного "Сброса".» | "The stop first, then the lever. And not a single 'Reset'." |
| REACT-MECH03-2 | story · thoughtful | «Тарн писал по памяти, в темноте. Про тяги он просто забыл.» | "Tarn wrote from memory, in the dark. He simply forgot the linkages." |
| REACT-MECH03-3 | after_errors · calm | «В записке — что сделать. Порядок — за мной.» | "The notes say what to do. The order is up to me." |
| REACT-MECH05-1 | clean · calm | «Мелодия холла, только громче. Её не спутаешь.» | "The hall's tune, only louder. You can't mistake it." |
| REACT-MECH05-2 | story · thoughtful | «Башня отозвалась. Как он и обещал.» | "The tower answered. Just as he promised." |
| REACT-MECH05-3 | after_errors · calm | «Я шла по месту рукояти, а надо было — по колоколу.» | "I went by where the handle stood, when I should have gone by the bell." |

### 10.4. Подсказки «Мысли» (только навигация, Л и Н)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-Z12-A1 | вход, `G-50` | «Дверь на нижней площадке.» | "The door on the lower landing." | |
| HINT-NAV-QUIET01-A1 | `QUIET-01` | «Плита с дисками на двери.» | "The plate with discs on the door." | |
| HINT-NAV-QUIET01-P1 | точно | «Сова на плите.» | "The owl on the plate." | |
| HINT-NAV-QUIET01-M-OWL | | «Моя сова — в кармане.» | "My owl is in my pocket." | |
| HINT-NAV-G51-A1 | `G-51` после сцены | «Механизм — наверху, по винтовой лестнице.» | "The mechanism is up the spiral stairs." | |
| HINT-NAV-QUIET02-A1 | `QUIET-02` | «Записки на стене камеры.» | "The notes on the chamber wall." | |
| HINT-NAV-QUIET02-P1 | точно | «Значки под первой строкой.» | "The marks under the first line." | spec «Правило — …»: слово «правило» — способ |
| HINT-NAV-QUIET02-M-DIAL | | «Окошки часов холла — в "Снимках".» | "The hall clock windows are in 'Snapshots'." | |
| HINT-NAV-MECH01-A1 | `MECH-01` | «Станина у восточной стены.» | "The frame by the east wall." | |
| HINT-NAV-MECH01-P1 | точно | «Храповики над муфтами.» | "The ratchets above the couplings." | |
| HINT-NAV-MECH01-M-BOIL | | «Щит передач котельной — в "Снимках".» | "The boiler-room gear panel is in 'Snapshots'." | на Л и Н стрелка на валу (13 п. 7) |
| HINT-NAV-MECH02-A1 | `MECH-02` | «Рычаг под колоколами.» | "The lever under the bells." | |
| HINT-NAV-MECH02-M-POLE | | «Шест — в сумке.» | "The pole is in my bag." | |
| HINT-NAV-MECH04-A1 | `MECH-04` | «Установочный циферблат на клети.» | "The setting dial on the cage." | вариант С не нужен (13 п. 8) |
| HINT-NAV-MECH04-P1 | точно | «Час — у Тарна, время — в газете.» | "The hour is Tarn's, the time is in the newspaper." | |
| HINT-NAV-MECH04-M-CLIP | | «Вырезка — в "Документах".» | "The cutting is in 'Documents'." | |
| HINT-NAV-MECH03-A1 | `MECH-03` | «Щит на северной стене.» | "The panel on the north wall." | |
| HINT-NAV-MECH03-P1 | точно | «Тяги за стеклом.» | "The linkages behind the glass." | |
| HINT-NAV-MECH03-M-LOCK | | «Записки Тарна — в блокноте.» | "Tarn's notes are in my notebook." | |
| HINT-NAV-MECH05-A1 | `MECH-05` | «Рукояти колоколов у западной стены.» | "The bell handles by the west wall." | |
| HINT-NAV-MECH05-P1 | точно | «Колокола — над головой.» | "The bells are overhead." | |
| HINT-NAV-MECH05-M-MELODY | | «Бой часов холла — в блокноте.» | "The hall clock's chime is in my notebook." | как `code.melody` |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| room.tower_landing | подпись, карта | Нижняя площадка башни | The tower's lower landing | |
| room.quiet | подпись, карта | Тихая камера | The Silent Chamber | |
| room.mech | подпись, карта | Комната механизма | The mechanism room | |
| vp.VP-TOW-LANDING | точка, панорама площадки | Башня: нижняя площадка | Tower: lower landing | вместо `vp.cu_tower_landing` (кадра больше нет) |
| vp.VP-QUIET-1 | точка | Тихая камера | The Silent Chamber | |
| vp.VP-MECH-1 | точка | Комната механизма | The mechanism room | |
| exit.to_quiet | переход | В камеру | Into the chamber | |
| exit.to_landing | переход | На площадку | To the landing | |
| exit.tower_up | переход | Вверх по винтовой лестнице | Up the spiral stairs | |
| exit.tower_down | переход | Вниз по винтовой лестнице | Down the spiral stairs | |
| exit.to_passages | переход | Назад, к ходам | Back to the passages | `exit.to_passage` (зона 11) — другой ключ |
| exit.tower_top | переход за П39 | Наверх, за решётку | Up, past the grille | открывает `UI-P39-CHECK` |
| end.zone.LOC-QUIET | «Не осмотрено:» | Тихая камера | the Silent Chamber | |
| end.zone.LOC-MECH | «Не осмотрено:» | комната механизма | the mechanism room | |
| slice.12.title | заголовок зоны | Вечер: Тихая камера | Evening: the Silent Chamber | |
| pz.title.PZ-QUIET-01 | экран | Дверь Тихой камеры | The Silent Chamber door | |
| pz.title.PZ-QUIET-02 | экран | Записки на стене | The notes on the wall | |
| pz.title.PZ-MECH-01 | экран | Передача от котельной | The drive from the boiler room | |
| pz.title.PZ-MECH-02 | экран | Высокий рычаг | The high lever | |
| pz.title.PZ-MECH-04 | экран | Башенные часы | The tower clock | |
| pz.title.PZ-MECH-03 | экран | Режим «замок» | 'Lock' mode | |
| pz.title.PZ-MECH-05 | экран | Колокола | The bells | |
| cu.open.PZ-QUIET-01 | кнопка | Набрать знаки | Set the signs | |
| cu.open.PZ-QUIET-02 | то же | Читать записки | Read the notes | |
| cu.open.PZ-MECH-01 | то же | Осмотреть станину | Examine the frame | |
| cu.open.PZ-MECH-02 | то же | Достать рычаг | Reach the lever | |
| cu.open.PZ-MECH-04 | то же | Поставить часы | Set the clock | |
| cu.open.PZ-MECH-03 | то же | Заняться щитом | See to the panel | |
| cu.open.PZ-MECH-05 | то же | Взяться за рукояти | Take hold of the handles | |
| topic.tarn12.felix | тема Тарна | Кто вас запер? | Who locked you in? | |
| topic.tarn12.path | тема Тарна | Перья | The feathers | |
| topic.tarn12.hint | тема Тарна, Л и Н | Что дальше? | What next? | на С темы нет |
| people.tarn.found | «Люди», подпись к портрету после сцены | Найден | Found | если движок меняет статус |
| UI-P39-CHECK-01 | окно, заголовок | Всё ли собрано? | Have you gathered everything? | |
| UI-P39-CHECK-02 | окно, текст | Дальше — наверх. Обратно в дом дороги не будет. | From here — up. There'll be no way back to the house. | без того, что наверху |
| UI-P39-CHECK-03 | окно, заголовок списка | Ещё не найдено: | Not yet found: | список рисует код |
| UI-P39-CHECK-04 | окно, список пуст | Всё необязательное найдено. | Every optional find is in the notebook. | |
| UI-P39-CHECK-05 | кнопка | Подняться | Go up | |
| UI-P39-CHECK-06 | кнопка | Ещё не сейчас | Not just yet | |
| UI-END12-01 | заголовок | Конец зоны 12 | End of zone 12 | |
| UI-END12-02 | подзаголовок | Наверху — следующая зона | Up above — the next zone | |
| UI-END12-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | |
| UI-END12-04 | статистика | Улик и находок: {n} | Clues and finds: {n} | |
| UI-END12-05 | необязательное осталось | В башне осталось кое-что необязательное. Идти дальше? | Something optional is still left in the tower. Go on? | обычно не нужен: окно П39 уже спросило; на случай, если движок требует |
| UI-END12-06 | кнопка | Дальше | Go on | |
| UI-END12-07 | кнопка | Остаться | Stay | |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает нужное | Замечание |
|---|---|---|
| `QUIET-01` | сова на плите в той же позе (`DLG-Z12-003` называет сову, но не «мою»); донце `IT-OWL` с зоны 1, `q.owl`; «вид снизу» — сам предмет | ✓ «Та же сова» — только после решения |
| `QUIET-02` | правило значками на стене; `DLG-QUIET-040` (Л, Н); легенда окошек часов холла (`CL-HALL-DIAL`, зона 2); знаки 1–8 | ✓ на С без `040` — правило видно на стене |
| `MECH-01` | стрелка на валу D (Л, Н) или щит `BOIL-01` (С, `SNAP-BOIL-PANEL`); храповики; правило на станине `pz.mech01.rule` | ✓ `DLG-MECH-012` на С называет факт, не путь |
| `MECH-02` | рычаг не достать (`020`); шест в инвентаре с зоны 7 | ✓ |
| `MECH-04` | правило — `DLG-QUIET-014` / `CL-BELL-HOUR`; время — `doc.clip001` с `{found_at}` (**после правки 13 п. 1**); на Н напоминание `016`, на С — нет | ✓ при правке зоны 2; без неё в релизе ✗ |
| `MECH-03` | `CL-LOCK-MODE`; тяги и стопоры за стеклом; на С табличка значками | ✓ |
| `MECH-05` | `code.melody` (зона 2); молоточки с цветом и формой у всех колоколов; Л — формы на рукоятях; Н — проволоки видны; С — рукояти без меток, на коробе латунная схема проводки с отметкой «лестница» (`DLG-MECH-051-H`), колокол над лестницей виден снизу (spec v0.3, 6.8). Шкатулки салона не нужны | ✓ тексты без цвета и формы |

### 12.1. Сюжет и знание

- До сцены Тарна Клара не знает, что он жив: `DLG-Z12-002` («кто-то подавал еду»), `DLG-MECH-002` и `041` — без «он» и без «Тарн». После сцены — можно.
- Тарн знает о Кларе из своей папки, о перьях — потому что сам их разложил; кто ходит с хлебом, он знает, но не называет (`TARN12-006`).
- Огарок: подал тот же человек, что носил хлеб; воск — тот же, что у лесенки (зона 11). Ни Тарн, ни Клара не делают вывода «это Феликс».
- Тарн остаётся в камере всю зону; дверь открыта; выходит в эпилоге (spec 15).
- Бой колоколов — звук на весь дом; что Феликс поднимется, не сказано (`DLG-Z12-010`).

---

## 13. Предложения правок spec v0.1 и данных (сценарист spec не менял)

1. **Вырезка `DOC-CLIP-001` — тестовое время цифрами (16 п. 8).** `slice-02-texts.md` (`doc.clip001`) и `game/data/ui/strings_zone2.yaml` содержат «17:20» буквально; заметка в texts зоны 2 называет параметр `{fair_time}`. Нужно: текст «…найдена в {found_at} у павильона механических игрушек…» / "…was found at {found_at} by the mechanical toy pavilion…", в `slice_02.yaml` — `text_params.found_at: DOC-CLIP-001.all.found_at`, в `release.yaml` — '16:50' (14.3 B1). Иначе в релизе `MECH-04` нерешаем. Правку `slice-02-texts.md` и синхронизацию — по указанию директора (я файл зоны 2 не трогала).
2. **`LOGIC-MECH-04`** «Семнадцать — это пять…» — время в тексте и неверно в релизе (16:50 → 4:50). Заменено: «Башенный циферблат не знает, утро сейчас или вечер.»
3. **`DLG-MECH-041`** «Это знает только он» звучит до камеры (условие — нет `CL-BELL-HOUR`). Заменено без «он». **`DLG-MECH-002`** — без приказа.
4. **Новые блокировки:** `DLG-MECH-033` (нет `CL-MODE-LEVER`), `DLG-MECH-034` (нет `CL-MECH-RUN`) для `MECH-03`; `DLG-MECH-052` (нет `CL-BELLS-ARMED`) для `MECH-05`. Приоритет при нескольких: `MECH-03` — 034 → 033 → 030; `MECH-05` — 050 → 052. Плюс `DLG-MECH-060` (решётка П39 до колоколов) и `DLG-Z12-003/004`, `DLG-QUIET-031/041/042`, `DLG-MECH-010…012`, `042…044`, `031…032`, `051`, `051-H`, `DLG-Z12-011`, `LOGIC-MECH-02`.
5. **Сцена Тарна:** добавить в `EV-TARN-FOUND.lines` `DLG-QUIET-018` и `020…026`, `skip_on_hard: [DLG-QUIET-016]`, `only_on_hard: [DLG-QUIET-015-H]`; порядок — 0.1 п. 1. `IT-SIGNET` — на `012`, `CL-BELL-HOUR` — на `014`, `CL-TARN-ASK` — на `017` (смысл «прежде чем подниматься» — в `018`).
6. **`Q-TARN`** — в данных такого вопроса нет (`game/data` не находит). Либо завести вопрос («Где Тарн?») раньше, либо закрывать то, что есть: предлагаю закрыть `q.owl` (`q.owl.closed`) после `QUIET-01` и `Q-TARN` → `q.tarn.closed` только если вопрос заведут. `q.tower` («Заперто изнутри?») и `q.tower_door` (зона 7) — закрываются в зоне 13 (кто запирал — обвинение).
7. **`HINT-NAV-MECH01-M-BOIL`** на Л и Н почти лишняя: стрелка D на валу. Текст оставлен; если подсказки выдаются только на Л и Н, а снимок щита нужен лишь на С (где подсказок нет), — можно заменить на «Стрелка — на валу снизу».
8. **Подсказка `MECH-04` A на С** («изнанка циферблата») — на С подсказок нет вовсе (правила). Вариант С не нужен; если нужен для цели — он в `goal.g51.hard` не уместен (адрес).
9. **`QUIET-02` P** «Правило — под первой строкой» → «Значки под первой строкой» (слово «правило» подсказывает способ).
10. **`DLG-MECH-021`** «Шест с мостков» → «из лодочного сарая» (по `item.hook_pole.desc`, зона 7).
11. **Окно П39:** ключи `UI-P39-CHECK-01…06` (одна строка spec → шесть строк). `exit.tower_top` — переход, который открывает окно.
12. **`TARN12.hint`** на С не открывается; `DLG-TARN12-022` (после колоколов) — на всех уровнях: решать уже нечего.
13. **Программисту (sync):** зона 12 в `LATER_ZONES` (`first: "## 1. Вход"`, `end: "## 11. Строки интерфейса"`). Ключи `pz.quiet02.act.*` и `pz.quiet02.join` — для сборки `{lock_steps}` (иконки знаков + слова действий).

---

## 14. Запрещённые слова — проверка сборки, зона 12

| # | RU | EN | Что ловит | Исключения |
|---|---|---|---|---|
| 1 | `Феликс\w*` | `Felix\w*` | имя до обвинения | карточки прошлых зон (spec 11.2 п. 8) |
| 2 | `виновен\w*` · `виноват\w*` · `похит\w*` · `преступник\w*` | `guilty` · `kidnap\w*` · `culprit` | обвинение | нет |
| 3 | `будь\w*\s+осторожн\w*` · `он\s+придёт` · `не\s+спрятаться` | `be\s+careful` · `he'll\s+come` · `nowhere\s+to\s+hide` | предчувствие | нет |
| 4 | `\d{1,2}:\d{2}` | `\d{1,2}:\d{2}` | время цифрами | нет (только `{found_at}`) |
| 5 | `Гримм\w*` · `Элиз\w*` | `Grimm\w*` · `Eliza` | лишнее | нет |

Ручная проверка: «он» о том, кто кормил, — только у Тарна (`DLG-QUIET-017`, `TARN12-004`) и в вопросе Клары «Кто он?» (`TARN12-005`). Клара о нём выводов не делает.

---

## 15. Правки библии (для v7.2; сама библию не меняла)

1. **13.1** — после `DLG-QUIET-017` дописать новые реплики сцены: `015-H` (только С), `018`, `020…026` и порядок сцены (0.1 п. 1); темы `TARN12.felix` (`DLG-TARN12-001…006`), `TARN12.path` (`010…012`), `TARN12.hint` (`020…022`). Отметить: Тарн не называет Феликса по причине «докажи — а не повтори за мной».
2. **13.1, `DLG-QUIET-018`** — смысл библии 6.6 («просит перевести в "замок", прежде чем подниматься») теперь отдельной репликой; `017` остаётся как есть.
3. **13.4** — «найдена в 17:20 [ТЕСТ]» → «найдена в {found_at}» с пометкой «test '17:20', release '16:50' (решение 85)». То же в 7.5, строка «доп.» («найдена в 17:20 [ТЕСТ]»).
4. **6.6** — одна строка: огарок в камере подавал тот же человек, что хлеб; вода — в кувшине под окошком; Тарн остаётся в камере с открытой дверью до эпилога.
5. **12 (проверка противоречий)** — пункт «Тихая камера» дополнить: «Тарн не может идти ни ходами, ни по лестнице — поэтому в зоне 12 он остаётся внизу».
