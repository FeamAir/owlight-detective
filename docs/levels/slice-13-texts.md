# Зона 13 «Обсерватория и обвинение» (финал) и эпилог — тексты RU/EN

Статус: **v0.1 (24.12.2026), сценарист, черновик.** Написано по `docs/levels/slice-13-spec.md` **v0.2** и решению директора 87 (`docs/00-brief.md`). Если ID здесь и в spec разойдутся, ID берётся из spec, текст — отсюда. Новые ID и правки spec — раздел 13, концы сюжетных линий — раздел 15.
Опоры:
- библия **v7.3**: 4 (голоса и секреты), 6.1, 6.2, 6.4–6.6, 6.7, 10 (финальный ролик), 13.1, 13.5 (очки);
- spec 18 (v0.2): картина — на западной стене, лицом на восток; луна — 2 диска от горизонта; меток на оборотах перьев пока нет;
- `slice-12-texts.md` — формат, Тарн в камере, `CL-LOCK-SET`; `slice-11-texts.md` — голос Хальд, `CL-FELIX-STAYED`, `CL-DIN-1945`; `slice-10-texts.md` — нотариус без хозяина не приехал (`DLG-MARTHA-Z10-003`); карточки улик зон 2–11 — `game/data/ui/strings_zone*.yaml`.

---

## 0. Правила файла

- **Формат** — как `slice-12-texts.md` 0. Реплики: `ID | Контекст | RU | EN | Заметка`; RU в «ёлочках», EN в "прямых"; цитата внутри RU — в "прямых", внутри EN — в 'одинарных'. Документы и интерфейс: `Ключ | Где | RU | EN | Заметка`, без кавычек. Символа `|` в текстах нет.
- **Числа.** Только подстановки `[a-z_]`: `{felix_reg_no}`, `{telegram_time}` (spec 11.1 `text_params`), `{gap}` (пропуск отчёта), в итогах — `{n}`, `{m}`. Коды венца, высота телескопа, метки на оборотах перьев, дата приезда в шкатулке — только картинка. Сюжетные константы — словами, одни в test и release: «тридцать лет», «в тысяча девятьсот первом», «в тридцать первом», «с двадцать седьмого» (год сделки Вероники и начало утечек — как в карточках `CL-VER-SALE`, `CL-TWO-LEAKS`, это сюжет), «семь звёзд» (LL-2).
- **Имя Феликса как виновного** — только с шага 2 `CASE-05` и после. В сцене у люка Клара говорит ему «вы»; в документах глобуса его имени нет.
- **Голоса.** Тарн Кларе — «ты». Хальд Кларе — «Вест». Доктор — «знаете ли», «помилуйте», «так-так»; Марта — «уж», о Тарне «хозяин»; Юлиан — картёжные слова, о Тарне «дядя».
- **Без насилия и предчувствий.** Феликс не угрожает телом и не нападает (spec 7.2). Единственная тревожная нота — финальный ролик (библия 10); его текст здесь только на графике.
- **Подсказки** — только навигация: **Л** сразу, **Н** по таймеру, **С** — нет; цели на С без адреса (`*.hard`).
- **Ключи** не повторяют ключи зон 1–12 (проверено по `slice-01…12-texts.md` и `game/data/ui/*.yaml`). Переиспользуются: `item.glasses`, `item.weld_seal`, `item.signet`, `pz.common.flip`, `menu.title`, `menu.new_game`. Описания перьев — новые ключи (8.3), старые `item.featherN.desc` в зонах 3–10 правятся отдельно (13 п. 11).
- **Программисту (sync):** раздел `TEXTS13` — от «## 1. Вход» до «## 11. Строки интерфейса». Все говорящие уже есть в `SPEAKERS`. Зону 13 добавить в `LATER_ZONES`.

### 0.1. Ответы на вопросы ЛД (spec 17)

| # | Вопрос | Ответ |
|---|---|---|
| 1 | **Сцена Феликса у люка** | `DLG-FELIX13-000…006` (раздел 4). Он слышал колокола и вежливо требует бумаги «для нотариуса». Потом давит положением («вы гостья»), в конце холодно: «Отдайте». Угроз телу нет. Клара отказывает, и её последняя строка открывает обвинение: «Давайте я расскажу, что было в ту ночь» |
| 2 | **Отчёт `CASE-05`** | `pz.case05.s1…s8` (раздел 6). Сверено по текстам карточек. **Два места spec надо поправить, иначе ответ не единственный:** (а) пропуск 3 «с 1927 года под номером» говорит и `CL-GRIMM-LETTERS` («с 1927 года… рег. № {felix_reg_no}»). Сузила до **двух утечек**: «Копии уходили под номером {felix_reg_no} ещё до сделки Вероники: утечек было две» — это только `CL-TWO-LEAKS`; (б) пропуск 8 «звонок дёрнули снизу» говорит и бонусная `CL-WIRE-TUG` зоны 11 («…дёрнули из хода»). Сузила до **подготовки**: «Звонок подготовили заранее: от провода "Гостиной" вниз шёл лишний провод» — это только `CL-BELL-WIRE`, а `CL-WIRE-TUG` становится ложной того же типа. Мелочь: факт `fact.hald.call` («ТФ в {telegram_time}») совпадает с пропуском 5, если факты «Людей» тоже идут фишками. Предлагаю фишки — только `CL-*` (13 п. 2) |
| 3 | **Документы глобуса** | Раздел 3: завещание, признание, подпись к чертежам. Нет ни утечек, ни «Гримма», ни имени Феликса. **Знал ли Тарн о «Гримме»** — нет. Он подозревал, что со счетами фабрики что-то не так, но не знал, что именно и кто. Поэтому 7 октября просил «Атлас» проверить страховку, а в завещании велит проверить счета за все годы — бухгалтерская строка, без слова «утечка» |
| 4 | **После обвинения** | Феликс улик не оспаривает. Мотив — одна фраза характера, не оправдание: «Годами я переписывал его чертежи набело. За жалованье секретаря». На «И поэтому — в башню?» он отвечает «Я его кормил» и бежит (`DLG-CASE05-WIN-002…004`). Холодно, ничего не прощает |
| 5 | **Опровержения** | `DLG-CASE05-REF-*`, по две строки на каждого: голос из памяти и мысль Клары. Опора — карточки spec 6.6 (раздел 5.2) |
| 6 | **Строки эпилога за необязательное** | Раздел 9.3: шесть строк с условиями — `LIV-03` (снимок 1901), `KIT-02` (конверты), `BIL-02` (краплёная колода), `DOC-02` (письмо Вероники доктору), `BOUD-02` (помолвка), `PASS-01` (провод звонка). Флаги — по моему списку, ЛД сверить (13 п. 6) |
| 7 | **Подарок Тарна** | В шкатулке — **часовые очки-лупы Тарна** (на портрете они сдвинуты у него на лоб) и записка: «Одну линзу ты оставила телескопу. Возьми мои. Ты умеешь смотреть. А. Т.». Это закрывает линию очков (линза Клары осталась в окуляре после `OBS-01`) и даёт предмет на вторую часть, ничего не выдавая из ролика. Свободной прогулки нет (решение 87 п. 5), поэтому шкатулку Тарн отдаёт в холле, экран `STUDY-07` открывается там же. Можно отказаться: «Открою в поезде» |
| 8 | **Ночь у механизма** | Да, голос слышен по лестничному стволу: дверь камеры открыта, решётки звук пропускают. Пять строк: Тарн спрашивает и успокаивается («тридцать лет ждал — одну ночь подожду»), Феликс молчит (`DLG-Z13-NIGHT-001…005`) |
| 9 | **Хальд у двери** | `DLG-EPI-001…006`. «Вы, конечно, не дождались рассвета» — сухо, без упрёка; Клара: «Зато он дождался. За решёткой». Хальд арестовывает Феликса по имени и фамилии и спрашивает, где старик; её последняя строка — эхо собственного «старик ушёл погулять» |
| 10 | **Цели** | Раздел 10 |
| 11 | **Итоговый экран и страница дела** | `UI-END13-01…08` (раздел 11), `nb.casepage.final` (8.1, два варианта: с подарком и без). Число ошибок обвинения — на всех уровнях (решение 87 п. 2), слова «оценка» нет. После экрана — титры, потом главное меню; сохранение помечено «Дело закрыто» (87 п. 5) |
| 12 | **Слова о зеркалах** | До решения — только то, что видно: «на штанге одно зеркало, а у рычага нарисованы два» (`DLG-OBS-031`), «сова на глобусе смотрит в другую сторону» (`DLG-OBS-041`). Выводы («второе возвращает», «небо снаружи») — только в `LOGIC-*`, после решения |
| 13 | **Описания перьев** (v0.2) | Раздел 8.3. Новые описания F1–F6 с названным знаком лицевой стороны (у F2 — «перо», у F1 описание впервые), общая строка оборота «На обороте — циферблат с одной стрелкой» без числа и вариант F6 для С: «знак затёрт чёрной смазкой». **Важно:** в зоне 10 `item.feather6.desc` говорит «На нём луна» на всех уровнях, а на С знак F6 должен быть затёрт (библия 6.7, `OBS-05` С) — иначе сторона SE не выводится, а просто читается. Нужен вариант описания для С (13 п. 11) |
| 14 | **Высота луны** (v0.2) | Слова «берег» в текстах зоны нет. Кольцо высоты — «высота», риски — «риски высоты» (`DLG-OBS-021`), отсчёт не назван (это способ). В подсказке P — «Картина в холле», без «берега» и «горизонта» |

### 0.2. Словарь зоны 13

| RU | EN | Заметка |
|---|---|---|
| обсерватория, люк | the observatory, the hatch | |
| телескоп, окуляр, оправа | telescope, eyepiece, mount | |
| кольцо сторон, высоты, луны | the direction ring, the altitude ring, the moon ring | |
| горизонт | the horizon | не «берег» (17 п. 14) |
| стол-экран, звёздная карта, прокол | the viewing table, the star map, pinhole | |
| второе зеркало, шторка, стекло | the second mirror, the shutter, the glass | |
| небесный глобус, штифт, венец, меридиан | the celestial globe, pin, crown, meridian | |
| по ходу солнца | sunwise | |
| отчёт, утверждение, пропуск | the report, the statement, the gap | |
| тамбур, наружная дверь | the vestibule, the outer door | |
| завещание, признание, чертежи | the will, the confession, the drawings | |

---

## 1. Вход (`EV-ZONE13-ENTER`, VP-OBS-1)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z13-001 | Клара выходит из люка · КЛАРА (мысли, surprised) | «Купол, телескоп, глобус. Здесь Тарн смотрел на небо.» | "A dome, a telescope, a globe. This is where Tarn watched the sky." | → `G-53`, автосохранение |
| DLG-OBS-001 | касание люка вниз до `EV-FELIX-RUNS` · КЛАРА (мысли, calm) | «Вниз — не сейчас. Сначала то, ради чего я поднялась.» | "Not down — not yet. First, what I came up here for." | |

---

## 2. Обсерватория — КЛАРА (мысли)

### 2.1. Окуляр (`OBS-01`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-OBS-010 | `HS-OBS-EYEPIECE`, первое касание · КЛАРА (мысли, thoughtful) | «Окуляр выкручен. Оправа пустая — по размеру как стекло очков.» | "The eyepiece has been taken out. The mount is empty — just the size of a spectacle lens." | факт, все уровни |
| DLG-OBS-011 | после `OBS-01` · КЛАРА (мысли, smile) | «Почти лупа, говорила я. Вот и пригодилась.» | "Almost a magnifier, I used to say. And now it's come in useful." | эхо `DLG-GLASS-001`; → `CL-SCOPE-READY` |

### 2.2. Телескоп (`OBS-02`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-OBS-020 | кольца до `OBS-01` · КЛАРА (мысли, calm) | «Без окуляра смотреть не во что.» | "Without an eyepiece there's nothing to look through." | |
| DLG-OBS-021 | Н и С, первое касание · КЛАРА (мысли, thoughtful) | «Три кольца: знаки по кругу, риски высоты, луны в стёклах.» | "Three rings: signs round the edge, altitude marks, moons in the glasses." | без «берега» (17 п. 14) |
| DLG-OBS-021-L | только Л, то же · КЛАРА (мысли, calm) | «Кольцо со знаками и сторонами света. Остальные уже стоят.» | "A ring with signs and compass points. The others are already set." | |
| DLG-OBS-022 | после `OBS-02` · КЛАРА (мысли, calm) | «Телескоп смотрит туда же, куда сова на картине.» | "The telescope looks the same way as the owl in the painting." | → `CL-SCOPE-AIMED`, автосохранение |

### 2.3. Стол-экран (`OBS-03`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-OBS-030 | стол до `OBS-02` · КЛАРА (мысли, calm) | «Стол тёмный. Телескоп смотрит в пустое небо.» | "The table's dark. The telescope is looking at empty sky." | |
| DLG-OBS-031 | первое касание · КЛАРА (мысли, thoughtful) | «Звёздная карта в три кольца. На штанге одно зеркало — а у рычага нарисованы два.» | "A star map in three rings. One mirror on the arm — yet two are drawn by the lever." | факт (0.1 п. 12) |
| DLG-OBS-033 | только С, следом · КЛАРА (мысли, thoughtful) | «Штанга с цветными стёклами. На ней выбито: "Цвет — по стороне".» | "An arm of coloured glasses. Cut into it: 'Colour by direction'." | = `pz.obs03.rule` |
| DLG-OBS-032 | после `OBS-03` · КЛАРА (мысли, surprised) | «Звёзды картины легли на проколы. А эти светлые точки — лишние: их нет на картине.» | "The painting's stars fall on the pinholes. But these pale dots are extra: they're not in the painting." | → `CL-STARS-MAP` |

### 2.4. Глобус: штифты (`OBS-04`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-OBS-040 | штифты до `OBS-03` · КЛАРА (мысли, thoughtful) | «Звёзд на глобусе больше, чем на картине. Какие из них — не знаю.» | "There are more stars on the globe than in the painting. Which ones — I don't know." | |
| DLG-OBS-041 | только Н, первое касание · КЛАРА (мысли, thoughtful) | «На глобусе та же сова, что на картине. Только смотрит в другую сторону.» | "The same owl as in the painting is on the globe. Only it faces the other way." | факт (0.1 п. 12) |
| DLG-OBS-041-H | только С, то же · КЛАРА (мысли, thoughtful) | «Сову на глобусе стёрли. На головках штифтов — знаки.» | "The owl on the globe has been rubbed away. There are signs on the pin heads." | |
| DLG-OBS-041-L | только Л, то же · КЛАРА (мысли, calm) | «На глобусе сова — как на картине. И штифты-звёзды.» | "An owl on the globe — just like the painting. And star pins." | |
| DLG-OBS-042 | после `OBS-04` · КЛАРА (мысли, surprised) | «Семь звёзд. Венец глобуса щёлкнул.» | "Seven stars. The globe's crown clicked." | → `CL-GLOBE-PINS`, `G-54`, автосохранение |

### 2.5. Венец (`OBS-05`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-OBS-050 | венец до `OBS-04` · КЛАРА (мысли, calm) | «Венец не поворачивается. Его держат штифты.» | "The crown won't turn. The pins are holding it." | |
| DLG-OBS-051 | первое касание · КЛАРА (мысли, thoughtful) | «Гнёзда по кругу. На меридиане — надпись и дуга солнца со стрелкой.» | "Sockets in a ring. On the meridian — an inscription and the sun's arc with an arrow." | |
| DLG-OBS-054 | только С, касание пера с затёртым знаком · КЛАРА (мысли, thoughtful) | «Знак на этом пере затёрт чёрной смазкой. Оборот — чистый.» | "The sign on this feather is smeared with black grease. The back is clean." | факт; библия 6.7 |
| DLG-OBS-052 | после `OBS-05`, глобус раскрылся · КЛАРА (мысли, surprised) | «Две метки рядом. Как он и обещал.» | "Two marks side by side. Just as he promised." | |
| DLG-OBS-053 | следом · КЛАРА (мысли, thoughtful) | «Завещание. Признание. И чертежи — с двумя метками.» | "The will. A confession. And the drawings — with both marks." | → документы, автосохранение |

---

## 3. Документы глобуса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| doc.will.title | «Документы» | Завещание Тарна | Tarn's will | |
| doc.will | `DOC-WILL` | Я, Аврелий Тарн, в здравом уме оставляю половину моего имущества и долю в фабрике наследникам Оскара Вельда — его вдове Берте и внучке Иде. Прочее — по прежнему завещанию. Прошу проверить счета фабрики за все годы: пусть цифры говорят сами. Вскрыть при всех. А. Т. | I, Aurelius Tarn, being of sound mind, leave half of my estate and a share in the works to the heirs of Oscar Veld — his widow Bertha and his granddaughter Ida. All else as in my former will. I ask that the works' accounts be checked for every year: let the figures speak for themselves. To be opened before everyone. A. T. | без утечек и имени Феликса (0.1 п. 3) |
| doc.confession.title | «Документы» | Признание | A confession | |
| doc.confession | `DOC-CONFESSION` | «Совиные часы» мы сделали вдвоём — Оскар Вельд и я, в тысяча девятьсот первом. Ход — его, сова — моя. Когда он уехал лечиться на юг, я взял патент на одно имя. Обещал не оставить его семью — и оставил. Тридцать лет я молчал. Пусть теперь на часах стоят обе метки: сова в круге и маятник в квадрате. А. Т. | We made the Owl Clock together — Oscar Veld and I, in nineteen hundred and one. The movement was his, the owl was mine. When he went south for his health, I took out the patent in one name. I promised not to abandon his family — and I abandoned them. For thirty years I kept silent. Let both marks stand on the clock now: the owl in a circle and the pendulum in a square. A. T. | год словами — сюжет; «умер» нет (ролик) |
| doc.blueprints.title | «Документы» | Чертежи «Совиных часов» | The Owl Clock drawings | |
| doc.blueprints | `DOC-BLUEPRINTS`, подпись | Общие листы мастерской. В углу каждого — две метки: сова в круге и маятник в квадрате. | The workshop's shared sheets. In the corner of each — two marks: the owl in a circle and the pendulum in a square. | даты листов — картинка; листа из ролика здесь нет |

---

## 4. Феликс у люка (`EV-FELIX-ARRIVES`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-FELIX13-000 | шаги на лестнице · КЛАРА (мысли, guarded) | «Шаги. Кто-то поднимается по винтовой.» | "Footsteps. Someone is coming up the spiral stairs." | звук, не предчувствие |
| DLG-FELIX13-001 | у люка, не входит · ФЕЛИКС (calm) | «Госпожа Вест. Колокола было слышно даже в моём кабинете.» | "Miss West. The bells could be heard even in my office." | |
| DLG-FELIX13-002 | ФЕЛИКС (smile) | «Бумаги хозяина — моя забота. Отдайте их мне, я передам нотариусу.» | "The master's papers are my concern. Give them to me and I'll pass them to the notary." | |
| DLG-FELIX13-003 | КЛАРА (calm) | «Нет. Бумаги останутся у меня.» | "No. The papers stay with me." | |
| DLG-FELIX13-004 | ФЕЛИКС (guarded) | «Вы гостья в этом доме. А я служу ему много лет.» | "You are a guest in this house. I have served it for many years." | |
| DLG-FELIX13-005 | ФЕЛИКС (angry) | «Отдайте. Это не ваше дело и не ваш дом.» | "Hand them over. This isn't your business, and it isn't your house." | без угрозы телу |
| DLG-FELIX13-006 | КЛАРА (calm) | «Это моё дело с тех пор, как Тарн прислал мне билет. Давайте я расскажу, что было в ту ночь.» | "It's been my business since Tarn sent me a ticket. Let me tell you what happened that night." | → `CASE-05`, `G-55`, автосохранение |

---

## 5. Обвинение (`CASE-05`)

### 5.1. После верного отчёта (`DLG-CASE05-WIN-*`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CASE05-WIN-001 | отчёт принят · КЛАРА (calm) | «Вы не уезжали, Феликс. Вы знали ходы. Вы продавали чертежи. И каждую ночь носили хлеб в башню.» | "You never left, Felix. You knew the passages. You sold the drawings. And every night you carried bread to the tower." | первое имя-обвинение |
| DLG-CASE05-WIN-002 | ФЕЛИКС (guarded) | «Годами я переписывал его чертежи набело. За жалованье секретаря.» | "For years I made fair copies of his drawings. On a secretary's wages." | характер, не оправдание |
| DLG-CASE05-WIN-003 | КЛАРА (calm) | «И поэтому — в башню?» | "And that's why — the tower?" | |
| DLG-CASE05-WIN-004 | ФЕЛИКС (neutral) | «Я его кормил.» | "I fed him." | → бегство |
| DLG-CASE05-WIN-005 | Феликс бросается вниз · КЛАРА (мысли, surprised) | «Вниз! К наружной двери.» | "Down! To the outer door." | → ролик `vid_felix_grate` |
| DLG-Z13-RUN-001 | после ролика, Клара у механизма · КЛАРА (мысли, calm) | «Решётки упали — и над тамбуром, и под ним. Механизм сработал, как просил Тарн.» | "The grilles came down — above the vestibule and below it. The mechanism worked, just as Tarn asked." | G1 и G2 (87 п. 4); `CL-ACCUSED`; закрыты `q.tower`, `q.tower_door` |

### 5.2. Неверный обвиняемый (`DLG-CASE05-REF-*`)

Голос — из памяти (портрет в рамке, субтитр курсивом), потом мысль Клары. Затем снова шаг «Кто». На Н и С — пауза; на всех уровнях ошибка идёт в счётчик итогового экрана (решение 87 п. 2).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-CASE05-REF-JUL-1 | обвинила Юлиана · ЮЛИАН (из памяти, upset) | «В половине первого кабинет был пуст. Кресло, холодный чай — и никого.» | "At half past midnight the study was empty. The chair, the cold tea — and no one." | `CL-JULIAN-0030` |
| DLG-CASE05-REF-JUL-2 | КЛАРА (мысли, calm) | «Когда Юлиан вошёл, Тарна уже не было. Деньги взял он — а Тарна нет.» | "When Julian came in, Tarn was already gone. He took the money — not Tarn." | `CL-DIARY-LAST`, `CL-JULIAN-SHELF` |
| DLG-CASE05-REF-IDA-1 | обвинила Иду · ИДА (из памяти, guarded) | «Я искала чертежи деда. Шкаф не открылся. Я ушла до дождя.» | "I was looking for my grandfather's drawings. The cabinet wouldn't open. I left before the rain." | |
| DLG-CASE05-REF-IDA-2 | КЛАРА (мысли, calm) | «О ходах она не знала: "Строительные планы" брал "Ф.Р.".» | "She knew nothing of the passages: 'F.R.' took the 'Building Plans'." | `CL-PLANS-FR` |
| DLG-CASE05-REF-VER-1 | обвинила Веронику · ВЕРОНИКА (из памяти, angry) | «Да, я продала права. В тридцать первом. Чтобы фабрика жила.» | "Yes, I sold the rights. In thirty-one. So the works could survive." | |
| DLG-CASE05-REF-VER-2 | КЛАРА (мысли, calm) | «Копии уходили с двадцать седьмого — до её сделки. А в ту ночь она была в оранжерее с доктором.» | "Copies had been going out since twenty-seven — before her deal. And that night she was in the conservatory with the doctor." | `CL-TWO-LEAKS` |
| DLG-CASE05-REF-CORD-1 | обвинила доктора · ДОКТОР (из памяти, guarded) | «Саквояж, помилуйте, весь вечер стоял в холле. Любой мог, знаете ли.» | "My bag, good heavens, stood in the hall all evening. Anyone could have, you know." | |
| DLG-CASE05-REF-CORD-2 | КЛАРА (мысли, calm) | «Капли его — но саквояж стоял у всех на виду. А ночью он был с Вероникой.» | "The drops are his — but the bag stood in plain sight. And that night he was with Veronica." | `CL-BAG-HALL` |

---

## 6. Отчёт: экран `CASE-05`

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| pz.case05.who | шаг 1, заголовок | Кто запер Тарна в башне? | Who locked Tarn in the tower? | |
| pz.case05.name.felix | портрет | Феликс Ром | Felix Rom | |
| pz.case05.name.julian | портрет | Юлиан Тарн | Julian Tarn | |
| pz.case05.name.ida | портрет | Ида Вельд | Ida Veld | фамилия — после зоны 6 |
| pz.case05.name.veronica | портрет | Вероника Тарн | Veronica Tarn | |
| pz.case05.name.cord | портрет | Доктор Корд | Dr Cord | |
| pz.case05.why | шаг 2, заголовок | Почему я так думаю | Why I think so | |
| pz.case05.lead | шаг 2, первая строка | Тарна запер в Тихой камере Феликс Ром. | Felix Rom locked Tarn in the Silent Chamber. | |
| pz.case05.s1 | пропуск 1, Л Н С | Он не уезжал из усадьбы в ту ночь: {gap} | He never left the estate that night: {gap} | только `CL-FELIX-STAYED` |
| pz.case05.s2 | пропуск 2, Л Н С | Он знал ходы: «Строительные планы» брал он сам: {gap} | He knew the passages: he took the 'Building Plans' himself: {gap} | только `CL-PLANS-FR` |
| pz.case05.s3 | пропуск 3, Л Н С | Копии уходили под номером {felix_reg_no} ещё до сделки Вероники: утечек было две: {gap} | Copies went out under No. {felix_reg_no} before Veronica's deal: there were two leaks: {gap} | только `CL-TWO-LEAKS` (0.1 п. 2а) |
| pz.case05.s4 | пропуск 4, Н С | Без четверти восемь к двери хода незаметно мог пройти только он: {gap} | At a quarter to eight, only he could have reached the passage door unseen: {gap} | только `CL-DIN-1945` |
| pz.case05.s5 | пропуск 5, Н С | В {telegram_time} телеграмму продиктовали по телефону из его кабинета: {gap} | At {telegram_time} the telegram was dictated by telephone from his office: {gap} | только `CL-TELEGRAM-PHONE` |
| pz.case05.s6 | пропуск 6, Н С | Чёрная смазка ходов и механизмов — на его одежде: {gap} | The black grease of the passages and the machinery — on his clothes: {gap} | только `CL-LAUNDRY` (на человеке) |
| pz.case05.s7 | пропуск 7, С | Тарна увели из кабинета через книжный шкаф: {gap} | Tarn was taken out of the study through the bookcase: {gap} | только `CL-JULIAN-SHELF` |
| pz.case05.s8 | пропуск 8, С | Звонок подготовили заранее: от провода «Гостиной» вниз шёл лишний провод: {gap} | The bell was rigged in advance: a spare wire ran down from the drawing-room line: {gap} | только `CL-BELL-WIRE` (0.1 п. 2б) |
| pz.case05.check | кнопка | Предъявить | Present it | |
| pz.case05.again | после опровержения | Кто же тогда? | Who, then? | |

---

## 7. Ночь (`EV-NIGHT-WAIT`)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-Z13-NIGHT-001 | Клара на ступенях у механизма · КЛАРА (мысли, calm) | «Внизу шаги. Туда — и обратно. Туда — и обратно.» | "Footsteps below. There — and back. There — and back." | Феликс в тамбуре |
| DLG-Z13-NIGHT-002 | голос снизу, по лестнице · ТАРН (голос, thoughtful) | «Клара? Я слышал колокола. А потом — решётку.» | "Clara? I heard the bells. And then — the grille." | 0.1 п. 8 |
| DLG-Z13-NIGHT-003 | КЛАРА (calm) | «Он заперт. Хальд будет на рассвете.» | "He's locked in. Hald will be here at dawn." | |
| DLG-Z13-NIGHT-004 | ТАРН (голос, smile) | «Тогда подождём. Тридцать лет ждал — одну ночь как-нибудь подожду.» | "Then we'll wait. I waited thirty years — I can manage one night." | |
| DLG-Z13-NIGHT-005 | КЛАРА (мысли, calm) | «Тихо. Только часы башни идут над головой.» | "Quiet. Only the tower clock ticking overhead." | → затемнение, рассвет, автосохранение |

---

## 8. Блокнот

### 8.1. Карточки, вопросы, страница дела

| Ключ | Где / когда | RU | EN | Заметка |
|---|---|---|---|---|
| card.cl_scope_ready | `CL-SCOPE-READY` | Окуляр на месте — в нём линза из моих очков | The eyepiece is in place — with a lens from my glasses | |
| card.cl_scope_aimed | `CL-SCOPE-AIMED` | Телескоп смотрит туда же, куда сова на картине | The telescope looks the same way as the owl in the painting | |
| card.cl_stars_map | `CL-STARS-MAP` | Звёзды картины легли на карту; светлые лишние точки видны только в телескоп | The painting's stars lie on the map; the pale extra dots show only through the telescope | |
| card.cl_globe_pins | `CL-GLOBE-PINS` | Семь звёзд на глобусе выставлены, венец свободен | Seven stars set on the globe; the crown is free | |
| card.cl_accused | `CL-ACCUSED` | Феликс Ром: обвинён, заперт решётками в тамбуре башни до приезда Хальд | Felix Rom: accused, locked behind the grilles in the tower vestibule until Hald arrives | после `CASE-05` |
| q.tower.closed | `Q-TOWER` закрыт | Башню держали запертой изнутри — из ходов, а не через дверь | The tower was kept locked from inside — through the passages, not the door | |
| q.tower_door.closed | `Q-TOWER-DOOR` закрыт | Изнутри башню запирал Феликс: он ходил к ней ходами | Felix locked the tower from inside: he reached it through the passages | после обвинения имя можно |
| q.sec_call.closed | `Q-SEC-CALL` закрыт, после `CASE-05` | Звонил Феликс: телеграмму продиктовали из его кабинета | It was Felix: the telegram was dictated from his office | решение директора по QA r1 Н-2; после обвинения имя можно |
| q.reg_no.closed | `Q-REG-NO` закрыт, после `CASE-05` | Номер {felix_reg_no} — Феликса: под ним копии уходили ещё до сделки Вероники | No. {felix_reg_no} is Felix's: copies went out under it before Veronica's deal | то же |
| nb.margin.globe | после `OBS-05` | Глаза — мастера. Крылья — путь. Я прошла его весь. | The eyes are the craftsmen. The wings are the path. I walked all of it. | карандаш |
| nb.margin.night | после ночи | Ночь в башне. Самая спокойная за эти дни. | A night in the tower. The calmest in days. | |
| nb.casepage.zone13 | страница дела, после ночи | 17 октября, ночь. Обсерватория: телескоп, карта, глобус — по картине из холла. В глобусе — завещание, признание Тарна и чертежи с двумя метками. Феликс поднялся за бумагами. Я рассказала, что было в ту ночь, — он побежал вниз, и решётки его заперли. Тарн ждёт в камере. Хальд — на рассвете. | 17 October, night. The observatory: telescope, map and globe — by the painting in the hall. In the globe — the will, Tarn's confession and the drawings with both marks. Felix came up for the papers. I told him what happened that night — he ran down, and the grilles locked him in. Tarn is waiting in the chamber. Hald — at dawn. | |
| nb.casepage.final | страница дела, после эпилога, `STUDY-07` открыт | Дело закрыто. Тарна усыпили, увели ходами и заперли в Тихой камере. Это сделал его секретарь Феликс Ром: он продавал копии чертежей и боялся проверки счетов. Тарн при всех признал Оскара Вельда соавтором. Ида получила долю и лист деда, Вероника — фабрику и честную проверку, Юлиан вернул деньги. Хальд увезла Феликса в город. А я уезжаю — с очками Тарна в кармане. | Case closed. Tarn was drugged, led through the passages and locked in the Silent Chamber. It was done by his secretary, Felix Rom: he was selling copies of the drawings and feared an audit of the accounts. Tarn acknowledged Oscar Veld as co-creator in front of everyone. Ida received her share and her grandfather's sheet, Veronica the works and an honest audit, and Julian returned the money. Hald took Felix to town. And I'm leaving — with Tarn's glasses in my pocket. | |
| nb.casepage.final.nogift | то же, `STUDY-07` не открыт | Дело закрыто. Тарна усыпили, увели ходами и заперли в Тихой камере. Это сделал его секретарь Феликс Ром: он продавал копии чертежей и боялся проверки счетов. Тарн при всех признал Оскара Вельда соавтором. Ида получила долю и лист деда, Вероника — фабрику и честную проверку, Юлиан вернул деньги. Хальд увезла Феликса в город. А я уезжаю — со шкатулкой Тарна, ещё закрытой. | Case closed. Tarn was drugged, led through the passages and locked in the Silent Chamber. It was done by his secretary, Felix Rom: he was selling copies of the drawings and feared an audit of the accounts. Tarn acknowledged Oscar Veld as co-creator in front of everyone. Ida received her share and her grandfather's sheet, Veronica the works and an honest audit, and Julian returned the money. Hald took Felix to town. And I'm leaving — with Tarn's box, still unopened. | |

### 8.2. Поля карточки `CL-ACCUSED`

| Ключ | RU | EN |
|---|---|---|
| nb.clue.cl_accused.where | Обсерватория, отчёт Клары | The observatory, Clara's report |
| nb.clue.cl_accused.seen | Не спорил. Сказал: «Я его кормил» — и побежал вниз. | He didn't argue. He said 'I fed him' — and ran down. |
| nb.clue.cl_accused.thought | Решётки держат. До рассвета — недолго. | The grilles are holding. It isn't long till dawn. |

### 8.3. Описания перьев (17 п. 13)

Знак лицевой стороны назван у всех; оборот — одна общая строка, метка — только картинка (spec 18.3). Где лежало перо — как в старых описаниях. Ключи `item.featherN.desc2` заменяют `item.featherN.desc` зон 3–10, когда дорисуют обороты (13 п. 11).

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.feather1 | `IT-FEATHER-1`, осмотр | Латунное перо: первое | Brass feather: the first | у F1 своё имя (сейчас только слот `item.owlpath`) |
| item.feather1.desc | описание | Первое латунное перо Совиного пути. На нём ключ. Выпало из корпуса часов в холле. | The first brass feather of the Owl Path. A key is cut into it. It fell from the case of the hall clock. | |
| item.feather2.desc2 | описание | Второе латунное перо Совиного пути. На нём перо. Лежало в нише за томами предков, с запиской Тарна. | The second brass feather of the Owl Path. A quill is cut into it. It lay in the niche behind the forebears' volumes, with a note from Tarn. | вместо `item.feather2.desc` (знака не было); EN «quill» — чтобы не «feather on a feather» |
| item.feather3.desc2 | описание | Третье латунное перо Совиного пути. На нём шестерня. Лежало в шкафу чертежей, под листом тысяча девятьсот первого года. | The third brass feather of the Owl Path. A gear is cut into it. It lay in the plan cabinet, under the sheet from nineteen hundred and one. | год словами |
| item.feather4.desc2 | описание | Четвёртое латунное перо Совиного пути. На нём звезда. Лежало в нише под алтарём часовни, рядом с печаткой. | The fourth brass feather of the Owl Path. A star is cut into it. It lay in the niche under the chapel altar, beside a seal. | |
| item.feather5.desc2 | описание | Пятое латунное перо Совиного пути. На нём волна. Лежало в сундуке с игрушками в детской. | The fifth brass feather of the Owl Path. A wave is cut into it. It lay in the toy chest in the nursery. | |
| item.feather6.desc2 | описание, Л и Н | Шестое латунное перо Совиного пути. На нём луна. Было за кожухом щита передач в котельной. | The sixth brass feather of the Owl Path. A moon is cut into it. It was behind the gear-panel cover in the boiler room. | |
| item.feather6.desc2.hard | описание, только С | Шестое латунное перо Совиного пути. Знак на нём затёрт чёрной смазкой. Было за кожухом щита передач в котельной. | The sixth brass feather of the Owl Path. The sign on it is smeared with black grease. It was behind the gear-panel cover in the boiler room. | иначе `OBS-05` С теряет вывод (0.1 п. 13) |
| item.feather.back | оборот любого пера, после «Перевернуть» | На обороте — циферблат с одной стрелкой. | On the back — a clock face with a single hand. | без числа |

---

## 9. Эпилог (`EPILOGUE`, 18 октября, утро)

### 9.1. Дверь башни (E1, `cu_tower_tambour`, рассвет)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-EPI-001 | наружная дверь открыта, в проёме · ХАЛЬД (guarded) | «Вест. Вы, конечно, не дождались рассвета.» | "West. Naturally, you didn't wait for dawn." | без упрёка (0.1 п. 9) |
| DLG-EPI-002 | КЛАРА (smile) | «Зато он дождался. За решёткой.» | "But he did. Behind the grille." | |
| DLG-EPI-003 | ХАЛЬД (neutral) | «Вижу. Феликс Ром, вы задержаны.» | "So I see. Felix Rom, you're under arrest." | |
| DLG-EPI-004 | ХАЛЬД (thoughtful) | «А где старик?» | "And where's the old man?" | эхо «ваш старик», зона 11 |
| DLG-EPI-005 | КЛАРА (calm) | «Внизу, в камере под башней. Дверь открыта — он вас ждёт.» | "Below, in the chamber under the tower. The door's open — he's waiting for you." | |
| DLG-EPI-006 | ХАЛЬД (smile) | «Ушёл погулять, значит. Выведем.» | "Went for a walk, did he. We'll bring him out." | эхо её «старик ушёл погулять» (библия 4) |

### 9.2. Холл (E2, E4)

Порядок: 010–015, 020–022, 030–031, 040–042, 050–051, 060–062, затем 9.3 по условиям, затем 9.4.

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-EPI-010 | все в холле, Тарн в кресле · ТАРН (calm) | «Я скажу при всех. "Совиные часы" мы сделали вдвоём — я и Оскар Вельд.» | "I'll say it in front of everyone. We made the Owl Clock together — Oscar Veld and I." | |
| DLG-EPI-011 | ТАРН (sad) | «Патент я взял на одно имя. Тридцать лет молчал. Больше не буду.» | "I took out the patent in one name. Thirty years I kept quiet. No longer." | |
| DLG-EPI-012 | ТАРН (calm) | «Ида. Половина — тебе и Берте. И его имя — рядом с моим.» | "Ida. Half is for you and Bertha. And his name — beside mine." | `DOC-WILL` |
| DLG-EPI-013 | ИДА (sad) | «Я хотела только, чтобы рядом с его совой снова стоял дедов маятник.» | "All I wanted was for my grandfather's pendulum to stand beside his owl again." | эхо признания зоны 6 |
| DLG-EPI-014 | Клара отдаёт лист · КЛАРА (calm) | «Это ваше, Ида. Лист деда — из тайника в ходах.» | "This is yours, Ida. Your grandfather's sheet — from the cache in the passages." | E4; `CL-FRAG-FOUND` |
| DLG-EPI-015 | ИДА (smile) | «Спасибо. Я думала, больше его не увижу.» | "Thank you. I thought I'd never see it again." | |
| DLG-EPI-020 | ВЕРОНИКА (guarded) | «Отец, права за границей продала я. Ты уже знаешь.» | "Father, I'm the one who sold the rights abroad. You know that already." | |
| DLG-EPI-021 | ТАРН (calm) | «Знаю. Спасай фабрику — но честно. Проверку начнём с моих книг.» | "I know. Save the works — but honestly. We'll start the audit with my own books." | |
| DLG-EPI-022 | ВЕРОНИКА (smile) | «Честно. И ещё, отец: мы с Сайласом помолвлены. Я обещала сказать сама.» | "Honestly. And one more thing, Father: Silas and I are engaged. I promised to tell you myself." | закрывает её письмо («я сама ему скажу») |
| DLG-EPI-030 | ДОКТОР (smile) | «Так-так. Аврелий, а вам — постель и бульон. Это, знаете ли, назначение.» | "Well, well. Aurelius, for you — bed and broth. Doctor's orders, you know." | |
| DLG-EPI-031 | ДОКТОР (guarded) | «А капли теперь — под замок. И остаток по шкале — каждый вечер.» | "And the drops go under lock and key from now on. With the level checked every evening." | его недосмотр (библия 4) |
| DLG-EPI-040 | ЮЛИАН (smile) | «Дядя, тут пачка в банковской ленте. Ваша. Всё до кроны.» | "Uncle, here's a bundle in a bank band. Yours. Every last crown." | |
| DLG-EPI-041 | ТАРН (smile) | «Долг есть долг?» | "A debt's a debt?" | эхо тетради Юлиана |
| DLG-EPI-042 | ЮЛИАН (smile) | «Именно. Я не жулик, дядя. Теперь даже не вор.» | "Exactly. I'm no cheat, Uncle. Not even a thief any more." | эхо «я вор, это другое» |
| DLG-EPI-050 | МАРТА (calm) | «Я, хозяин, молчала, как обещала. Теперь уж можно и не молчать.» | "I kept quiet, sir, as I promised. Now I suppose I needn't." | её секрет (библия 4) |
| DLG-EPI-051 | МАРТА (smile) | «Обед в полдень. И уж в этот раз — все к столу.» | "Lunch at noon. And this time — everyone at the table." | «полдень» — сюжет |
| DLG-EPI-060 | ТАРН (calm) | «Нотариус без хозяина ехать не хотел. Теперь хозяин дома — пусть едет.» | "The notary wouldn't come without the master. Now the master is home — let him come." | закрывает телеграмму и `DLG-MARTHA-Z10-003` |
| DLG-EPI-061 | ХАЛЬД (neutral) | «Показания — завтра, в городе. Вест, вас это тоже касается.» | "Statements tomorrow, in town. West, that includes you." | |
| DLG-EPI-062 | КЛАРА (smile) | «Приеду. Со своим блокнотом.» | "I'll be there. With my own notebook." | у Хальд — блокнот в клетку |

### 9.3. Строки за необязательные находки (E3)

Каждая звучит после 9.2, если выполнено условие; порядок — как в таблице. Флаги сверить ЛД (13 п. 6).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-EPI-OPT-PHOTO | если решена `LIV-03` (снимок «Мастерская, 1901») · КЛАРА (calm) | «Господин Тарн, в альбоме есть снимок, где вы у верстака вдвоём. Оригинал, не копия.» | "Mr Tarn, there's a photograph in the album of the two of you at the bench. The original, not the copy." | |
| DLG-EPI-OPT-PHOTO-2 | следом · ТАРН (sad) | «Тогда пусть его и напечатают. Без ретуши.» | "Then let them print that one. Without retouching." | |
| DLG-EPI-OPT-ENV | если есть `CL-ENVELOPES` (`KIT-02`) · МАРТА (calm) | «А письма с маятником, хозяин, — я так и носила каждую неделю, как велели.» | "And the letters with the pendulum, sir — I took them every week, just as you said." | объяснение конвертов (библия 6.1) |
| DLG-EPI-OPT-ENV-2 | следом · ТАРН (calm) | «Берте. Вдове Оскара. Теперь можно писать и имя.» | "To Bertha. Oscar's widow. Now the name can be written too." | «до востребования» не трогаем (библия 10) |
| DLG-EPI-OPT-DECK | если решена `BIL-02` (краплёная колода) · ЮЛИАН (smile) | «А краплёную колоду — в камин. Так и не пригодилась.» | "And the marked deck — into the fire. Never did come in handy." | |
| DLG-EPI-OPT-LETTER | если найдено письмо Вероники (`DOC-02`, `DOC-VER-LETTER`) · ДОКТОР (smile) | «Ваше письмо, Вероника, я хранил под пузырьком. Самое надёжное место, помилуйте.» | "I kept your letter under the vial, Veronica. The safest place there is, good heavens." | |
| DLG-EPI-OPT-BALLERINA | если решена `BOUD-02` (`fact.epilogue.engagement`) · ВЕРОНИКА (smile) | «Письмо Сайласа я больше не прячу в балерину. Пусть лежит на столе.» | "I don't hide Silas's letter in the ballerina any more. Let it lie on the desk." | вместо `-OPT-RING` (spec 19.3 п. 1); после `EPI-022` — о тайнике, не о новости |
| DLG-EPI-OPT-WIRE | если решена `PASS-01` (`CL-WIRE-TUG`) · МАРТА (guarded) | «Звонок из гостиной, значит, снизу дёргали. А я-то, уж грешным делом, на привидение думала.» | "So the drawing-room bell was pulled from below. And there was I, half thinking it was a ghost." | |

### 9.4. Подарок Тарна (`STUDY-07`) и отъезд (E5, E6)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| DLG-EPI-070 | ТАРН (smile) | «Клара. Это тебе — шкатулка с моего стола. Откроешь сама: ты знаешь как.» | "Clara. This is for you — the box from my desk. Open it yourself: you know how." | → экран `STUDY-07` или «Открою в поезде» |
| DLG-EPI-GIFT | после `STUDY-07` · КЛАРА (мысли, surprised) | «Его очки-лупы. И записка.» | "His jeweller's spectacles. And a note." | → `IT-TARN-LOUPE`, `doc.gift.note` |
| DLG-EPI-GIFT-2 | следом · КЛАРА (calm) | «Спасибо. Теперь у меня снова две линзы.» | "Thank you. Now I have two lenses again." | |
| DLG-EPI-GIFT-SKIP | «Открою в поезде» · КЛАРА (calm) | «Открою в поезде. Будет чем заняться в дороге.» | "I'll open it on the train. Something to do on the way." | бонус пропущен |
| DLG-EPI-071 | ТАРН (calm) | «Ты умеешь смотреть. Я это знал ещё на ярмарке.» | "You know how to look. I knew it at the fair." | |
| DLG-EPI-072 | у ворот, Марта у машины · МАРТА (smile) | «Садитесь, госпожа Вест. На станцию — как тогда, только в обратную сторону.» | "In you get, Miss West. To the station — like before, only the other way." | кольцо с вступлением |
| DLG-EPI-073 | дорога вдоль озера · КЛАРА (мысли, calm) | «Тот же туман над озером. А мостки — пустые.» | "The same mist over the lake. And the jetty — empty." | → финальный ролик |

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| item.tarn_loupe | `IT-TARN-LOUPE` | Очки-лупы Тарна | Tarn's jeweller's spectacles | предмет на вторую часть |
| item.tarn_loupe.desc | описание | Часовые очки с откидными линзами. Подарок Тарна. | Watchmaker's spectacles with flip-down lenses. A gift from Tarn. | |
| doc.gift.note | записка в шкатулке | Одну линзу ты оставила телескопу. Возьми мои. Ты умеешь смотреть. А. Т. | You left one lens to the telescope. Take mine. You know how to look. A. T. | |
| pz.study07.title | экран | Подарок Тарна | Tarn's gift | |
| pz.study07.lid1 | надпись на крышке, этап 1 | С чего начался путь | Where the path began | знак первого пера |
| pz.study07.lid2 | этап 2 | Чем запел дом | What the house sang | мелодия часов холла |
| pz.study07.lid3 | этап 3 | Когда ты приехала | When you arrived | день — циферблатным шифром |
| pz.study07.later | кнопка | Открою в поезде | I'll open it on the train | |
| vid.final.headline | ролик, заголовок газеты [LOC-IMG] | Изобретатель Тарн признал соавтора | Inventor Tarn Acknowledges Co-Creator | библия 10 |
| vid.final.telegram | ролик, подпись телеграммы [LOC-IMG] | Гримм | Grimm | |
| vid.final.envelope | ролик, конверт [LOC-IMG] | Кларе Вест | To Clara West | |
| vid.final.title | ролик, титр | Совиный путь не закончен | The Owl Path is not finished | |

---

## 10. Цели блокнота

| Ключ | Цель / когда | RU | EN |
|---|---|---|---|
| goal.g53 | `G-53` | Обсерватория | The observatory |
| goal.g53.where | Л, Н | Телескоп в центре обсерватории | The telescope in the middle of the observatory |
| goal.g53.hard | С | Что Тарн спрятал наверху? | What did Tarn hide up here? |
| goal.g54 | `G-54` | Что в глобусе | What's in the globe |
| goal.g54.where | Л, Н | Венец небесного глобуса | The crown of the celestial globe |
| goal.g54.hard | С | Как открыть глобус? | How do I open the globe? |
| goal.g55 | `G-55` | Кто это сделал | Who did it |
| goal.g55.where | Л, Н | Блокнот: страница «Обвинение» | The notebook: the 'Accusation' page |
| goal.g55.hard | С | Кто запер Тарна? | Who locked Tarn in? |

---

## 10А. Логика, ошибки, реакции, подсказки

### 10А.1. «Почему» (`LOGIC-*`) — КЛАРА (мысли), после решения

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| LOGIC-OBS-01 | `OBS-01` | «Отец заказывал эти очки у часовщика. Линза — как у лупы.» | "Father had these glasses made by a watchmaker. The lens is as strong as a magnifier." | эхо `DLG-GLASS-003` |
| LOGIC-OBS-02 | `OBS-02` | «Сова смотрит на меня. Значит — туда, куда смотрит стена.» | "The owl looks at me. So — the way the wall faces." | стена западная, лицом на восток (spec 18.1) |
| LOGIC-OBS-03 | `OBS-03` | «Одно зеркало переворачивает небо. Второе — возвращает.» | "One mirror turns the sky over. The second turns it back." | |
| LOGIC-OBS-04 | `OBS-04` | «Глобус — небо снаружи. Сова на нём смотрит в другую сторону — и звёзды тоже.» | "The globe is the sky from outside. Its owl faces the other way — and so do the stars." | |
| LOGIC-OBS-05 | `OBS-05` | «Глаза — мастера. Крылья — путь, который я прошла.» | "The eyes are the craftsmen. The wings are the path I walked." | |
| LOGIC-CASE-05 | `CASE-05` | «Не уезжал. Знал ходы. Продавал чертежи. И каждую ночь носил хлеб.» | "He never left. He knew the passages. He sold the drawings. And every night he carried bread." | |

### 10А.2. Ошибки (`FB-*`)

Л — реплики ниже, паузы нет. Н и С — проверка целиком, пауза 3 → 6 → 10 с, без места ошибки (решение 76).

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| FB-OBS02-E | Л, кольцо не то | «Не туда смотрит.» | "It's not looking the right way." | |
| FB-OBS02-N | Н, С, «Навести» | «В окуляре — пустое небо.» | "Nothing but empty sky in the eyepiece." | + пауза |
| FB-OBS03-E | Л, кольцо не совпало | «Проколы этого кольца не легли.» | "This ring's pinholes don't line up." | |
| FB-OBS03-N | Н, С, «Открыть шторку» | «Свет пятнами. Звёзды не легли.» | "Light in blotches. The stars don't line up." | шторка закрывается + пауза |
| FB-OBS04-E | Л, штифт лишний | «Этой звезды на картине нет.» | "That star isn't in the painting." | |
| FB-OBS04-N | Н, С, «Закрепить» | «Венец не отпускает.» | "The crown won't release." | + пауза |
| FB-OBS05-E | Л, барабан не тот | «Этот барабан не щёлкнул.» | "That drum didn't click." | этап 1 на Л — сам |
| FB-OBS05-N | Н, С, «Вставить все» или «Открыть» | «Глобус молчит.» | "The globe stays shut." | + пауза |
| FB-CASE05-E-1 | Л, пропуск 1, не та карточка | «Это о воротах. А мне нужно — что он вообще не уезжал.» | "That's about the gate. What I need is that he never left at all." | |
| FB-CASE05-E-2 | Л, пропуск 2 | «Ходы есть, планы сожгли — да. Но кто их брал?» | "There are passages, the plans were burned — yes. But who took them out?" | |
| FB-CASE05-E-3 | Л, пропуск 3 | «Это одна утечка. А их было две.» | "That's one leak. There were two." | |
| FB-CASE05-N | Н, С, «Предъявить» | «Феликс усмехается. Где-то я ошиблась.» | "Felix smirks. I've got something wrong." | лист очищается + пауза; без места |
| FB-CASE05-WHO | неверный обвиняемый, после опровержения | «Не тот человек. Ещё раз.» | "Wrong person. Again." | счётчик ошибок +1 |

На Л три пропуска, поэтому `FB-CASE05-E-4…8` не нужны (13 п. 3).

### 10А.3. Реакции после решения (`REACT-*`)

Теги: 1 `clean`, 2 `story`, 3 `after_errors`. Самолюбование — одна реплика на место: `REACT-OBS03-1` (с поправкой). У `OBS-01` ошибок нет, `-3` не нужен.

| ID | Контекст | RU | EN |
|---|---|---|---|
| REACT-OBS01-1 | clean · calm | «Одна линза — телескопу. Читать буду одним глазом.» | "One lens for the telescope. I'll read with one eye." |
| REACT-OBS01-2 | story · thoughtful | «Он ведь знал, что очки у меня с собой. Из газет?» | "He knew I'd have my glasses with me. From the newspapers?" |
| REACT-OBS02-1 | clean · calm | «Взгляд совы — вот и вся стрелка компаса.» | "The owl's gaze — that's the whole compass needle." |
| REACT-OBS02-2 | story · thoughtful | «Картина висела в холле все эти годы. Каждый проходил мимо.» | "The painting hung in the hall all these years. Everyone walked past it." |
| REACT-OBS02-3 | after_errors · calm | «Смотрит не стена — смотрит сова. А сова смотрит на меня.» | "It isn't the wall that looks — it's the owl. And the owl looks at me." |
| REACT-OBS03-1 | clean · smile | «Три кольца и два зеркала — с первого раза. Отец бы проверил дважды. И был бы прав.» | "Three rings and two mirrors — first time. Father would have checked twice. And he'd be right." |
| REACT-OBS03-2 | story · thoughtful | «Тарн проколол небо так, как видел его снизу. Как на картине.» | "Tarn pricked out the sky as he saw it from below. As in the painting." |
| REACT-OBS03-3 | after_errors · calm | «Мерить надо от глаза совы, а не от края. Центр — там, куда она смотрит.» | "You measure from the owl's eye, not the edge. The centre is where she looks." |
| REACT-OBS04-1 | clean · calm | «Семь звёзд — и ни одной лишней.» | "Seven stars — and not one too many." |
| REACT-OBS04-2 | story · thoughtful | «Картина, витраж, глобус. Тарн повторял одно небо по всему дому.» | "The painting, the window, the globe. Tarn repeated one sky all through the house." |
| REACT-OBS04-3 | after_errors · calm | «Снаружи небо зеркальное. Сова на глобусе говорила это с самого начала.» | "From outside, the sky is mirrored. The owl on the globe said so from the start." |
| REACT-OBS05-1 | clean · calm | «Каждое перо — на своё место. Путь сложился в крылья.» | "Every feather in its place. The path folded into wings." |
| REACT-OBS05-2 | story · thoughtful | «Перстень и печатка — глаза одной совы. Тридцать лет порознь.» | "The ring and the seal — the eyes of one owl. Thirty years apart." |
| REACT-OBS05-3 | after_errors · calm | «По ходу солнца — и от совы. Не по номерам перьев.» | "Sunwise — and from the owl. Not in the order of the feathers." |
| REACT-CASE05-1 | clean · calm | «Каждое слово — с уликой. Ни одного лишнего.» | "Every word with its evidence. Not one too many." |
| REACT-CASE05-2 | story · thoughtful | «"Еду в город" — первое, что я услышала у фонтана. А он и не уезжал.» | "'Off to town' — the first thing I heard by the fountain. And he never went." |
| REACT-CASE05-3 | after_errors · calm | «Верная карточка — ещё не та. Каждая говорит своё.» | "A true card isn't always the right one. Each says its own thing." |

### 10А.4. Подсказки «Мысли» (только навигация, Л и Н)

| ID | Контекст | RU | EN | Заметка |
|---|---|---|---|---|
| HINT-NAV-Z13-A1 | вход, `G-53` | «Телескоп.» | "The telescope." | |
| HINT-NAV-OBS01-A1 | `OBS-01` | «Гнездо окуляра.» | "The eyepiece socket." | |
| HINT-NAV-OBS01-M-GLASSES | | «Очки — в сумке.» | "My glasses are in my bag." | |
| HINT-NAV-OBS02-A1 | `OBS-02` | «Кольца телескопа.» | "The telescope rings." | |
| HINT-NAV-OBS02-P1 | точно | «Картина в холле.» | "The painting in the hall." | не «куда смотрит сова», не «горизонт» |
| HINT-NAV-OBS02-M-PAINT | | «Картина — в "Снимках".» | "The painting is in 'Snapshots'." | |
| HINT-NAV-OBS03-A1 | `OBS-03` | «Стол-экран.» | "The viewing table." | |
| HINT-NAV-OBS03-P1 | точно | «Зеркала над столом.» | "The mirrors above the table." | |
| HINT-NAV-OBS03-M-PAINT | | «Картина — в "Снимках".» | "The painting is in 'Snapshots'." | |
| HINT-NAV-OBS04-A1 | `OBS-04` | «Штифты глобуса.» | "The globe's pins." | |
| HINT-NAV-OBS04-P1 | точно, Н | «Сова на глобусе.» | "The owl on the globe." | |
| HINT-NAV-OBS04-M-PAINT | | «Картина — в "Снимках".» | "The painting is in 'Snapshots'." | |
| HINT-NAV-OBS05-A1 | `OBS-05` | «Венец глобуса.» | "The globe's crown." | |
| HINT-NAV-OBS05-P1 | точно | «Надпись на меридиане.» | "The inscription on the meridian." | |
| HINT-NAV-OBS05-M-FEATHERS | | «Перья — в слоте "Совиный путь".» | "The feathers are in the 'Owl Path' slot." | |
| HINT-NAV-CASE05-A1 | `CASE-05` | «Блокнот: обвинение.» | "The notebook: the accusation." | |
| HINT-NAV-CASE05-M-NOTEBOOK | | «Улики — в блокноте, по зонам.» | "The evidence is in my notebook, zone by zone." | |

---

## 11. Строки интерфейса

| Ключ | Где | RU | EN | Заметка |
|---|---|---|---|---|
| room.obs | подпись, карта | Обсерватория | The observatory | |
| vp.VP-OBS-1 | точка | Обсерватория | The observatory | |
| vp.cu_tower_tambour | кадр | Башня: тамбур у наружной двери | Tower: the vestibule by the outer door | |
| exit.obs_down | переход, после бегства | Вниз, к механизму | Down to the mechanism | |
| end.zone.LOC-OBS | «Не осмотрено:» | обсерватория | the observatory | |
| slice.13.title | заголовок зоны | Ночь: обсерватория | Night: the observatory | |
| slice.epilogue.title | заголовок эпилога | Утро | Morning | |
| pz.title.PZ-OBS-01 | экран | Окуляр | The eyepiece | |
| pz.title.PZ-OBS-02 | экран | Азимут и фаза | Bearing and phase | |
| pz.title.PZ-OBS-03 | экран | Проекция на карту | Projection onto the map | |
| pz.title.PZ-OBS-04 | экран | Семь звёзд | Seven stars | |
| pz.title.PZ-OBS-05 | экран | Крылья Совиного пути | The wings of the Owl Path | |
| pz.title.PZ-CASE-05 | экран | Обвинение | The accusation | |
| pz.title.PZ-STUDY-07 | экран | Подарок Тарна | Tarn's gift | |
| cu.open.PZ-OBS-01 | кнопка | Осмотреть окуляр | Examine the eyepiece | |
| cu.open.PZ-OBS-02 | то же | Навести телескоп | Aim the telescope | |
| cu.open.PZ-OBS-03 | то же | Склониться над столом | Lean over the table | |
| cu.open.PZ-OBS-04 | то же | Осмотреть глобус | Examine the globe | |
| cu.open.PZ-OBS-05 | то же | Заняться венцом | See to the crown | |
| cu.open.PZ-CASE-05 | то же | Открыть обвинение | Open the accusation | |
| pz.obs02.ring.azimuth | подпись кольца | стороны | directions | |
| pz.obs02.ring.altitude | подпись кольца | высота | altitude | |
| pz.obs02.ring.phase | подпись кольца | луна | moon | |
| pz.obs02.aim | кнопка, Н и С | Навести | Aim | |
| pz.obs03.mirror | рычаг | Второе зеркало | Second mirror | |
| pz.obs03.shutter | кнопка, Н и С | Открыть шторку | Open the shutter | |
| pz.obs03.rule | выбито на штанге, С | Цвет — по стороне | Colour by direction | |
| pz.obs04.fix | кнопка, Н и С | Закрепить | Fix in place | |
| pz.obs05.engraving | гравировка на меридиане | Каждый знак — на свою сторону | Each sign to its own side | дуга солнца и стрелка — картинка |
| pz.obs05.insert_all | кнопка, Н и С | Вставить все | Set them all | |
| pz.obs05.open | кнопка | Открыть | Open | |
| UI-END13-01 | итоговый экран, заголовок | Дело закрыто | Case closed | |
| UI-END13-02 | подзаголовок | Совиный Холм | Owl Hill | = `menu.title` |
| UI-END13-03 | статистика | Головоломок: {n} из {m} | Puzzles: {n} of {m} | |
| UI-END13-04 | статистика | Необязательных находок: {n} из {m} | Optional finds: {n} of {m} | |
| UI-END13-05 | статистика | Ошибок в обвинении: {n} | Mistakes in the accusation: {n} | все уровни, без «оценки» (87 п. 2) |
| UI-END13-06 | статистика, если ошибок нет | Обвинение — без единой ошибки | The accusation — without a single mistake | вместо 05 |
| UI-END13-07 | кнопка | Титры | Credits | |
| UI-END13-08 | кнопка | В главное меню | Main menu | после титров — тоже сюда |
| compass.short.N | азимутальное кольцо, Л | С | N | сокращение стороны; полные слова — `compass.*` (зоны 2, 9) |
| compass.short.NE | то же | СВ | NE | |
| compass.short.E | то же | В | E | |
| compass.short.SE | то же | ЮВ | SE | |
| compass.short.S | то же | Ю | S | |
| compass.short.SW | то же | ЮЗ | SW | |
| compass.short.W | то же | З | W | |
| compass.short.NW | то же | СЗ | NW | |
| moon.phase.new | подпись фильтра луны | новолуние | new moon | на Н и С фильтры — картинка; подпись — если движок её показывает |
| moon.phase.waxing_crescent | то же | растущий серп | waxing crescent | |
| moon.phase.first_quarter | то же | первая четверть | first quarter | |
| moon.phase.waxing_gibbous | то же | растущая луна | waxing gibbous | |
| moon.phase.full | то же | полнолуние | full moon | |
| moon.phase.waning_gibbous | то же | убывающая луна | waning gibbous | |
| moon.phase.last_quarter | то же | последняя четверть | last quarter | |
| moon.phase.waning_crescent | то же | убывающий серп | waning crescent | |
| credits.presents | титры, первая строка | Owlight представляет | Owlight presents | название компании не переводится |
| credits.title | титры | Над игрой работали | Made by | |
| credits.game | титры, название | Совиный Холм | Owl Hill | = `menu.title` |
| credits.role.direction | роль | Режиссура и продюсирование | Direction and production | имён пока нет — только роли |
| credits.role.story | роль | Сюжет и тексты | Story and writing | |
| credits.role.level | роль | Дизайн уровней и головоломок | Level and puzzle design | |
| credits.role.code | роль | Программирование | Programming | |
| credits.role.art | роль | Графика | Art | |
| credits.role.sound | роль | Звук и музыка | Sound and music | |
| credits.role.qa | роль | Тестирование | Testing | |
| credits.team | под каждой ролью | Команда Owlight | The Owlight team | |
| credits.assets | титры, в конце | Временные графика, звуки и музыка взяты из свободных источников. | Placeholder art, sounds and music come from free sources. | список лицензий — отдельным файлом, если источники требуют указать авторов |
| credits.thanks | последняя строка | Спасибо, что дошли до конца Совиного пути. | Thank you for walking the Owl Path to the end. | |
| credits.skip | кнопка | Пропустить | Skip | |
| save.case_closed | метка сохранения в меню | Дело закрыто | Case closed | 87 п. 5; продолжать нельзя, есть `menu.new_game` |

---

## 12. Проверка честности (сценарист)

| Загадка | Откуда игрок знает нужное | Замечание |
|---|---|---|
| `OBS-01` | оправа «как стекло очков» (`DLG-OBS-010`); `DLG-GLASS-001…003` в актах I–IV | ✓ |
| `OBS-02` | `SNAP-HALL-PAINTING`; картина на западной стене холла, лицом на восток (spec 18.1); луна в двух дисках над горизонтом (18.2) | ✓ после проверки 18.2 в игре |
| `OBS-03` | одно зеркало на штанге и два у рычага — факт (`031`); центр — глаз совы; на С «Цвет — по стороне» + азимут `OBS-02` + цвета 9.1 | ✓ |
| `OBS-04` | сова на глобусе смотрит иначе (`041`, Н); лишние точки названы (`032`); на С витраж | ✓ при 18.4 (блики на снимке) |
| `OBS-05` | гравировка + дуга солнца; страница «Знаки»; обороты перьев (`pz.common.flip`, `item.feather.back`); `CL-HALL-DIAL`; на С F6 затёрт (`desc2.hard`) | ✓ когда дорисуют обороты (18.3) и поправят описание F6 |
| `CASE-05` | все верные карточки обязательны (spec 6.7); утверждения сужены (0.1 п. 2) | ✓ после правки 13 п. 1 |
| `STUDY-07` | крышка: «С чего начался путь» (F1, ключ — `item.feather1.desc`), «Чем запел дом» (мелодия), «Когда ты приехала» (вступление) | ✓ бонус |

### 12.1. Сюжет и знание

- Феликс слышал колокола в доме (зона 12) и пришёл за бумагами; о «замке» не знает — решётки для него неожиданность.
- Тарн не знал о «Гримме»; в документах — только проверка счетов (0.1 п. 3).
- Хальд знает о телеграфе и кондукторе (звонок зоны 11) — арест обоснован.
- Вероника говорит о помолвке сама, как обещала в письме доктору; доктор исправляет свой недосмотр с каплями.
- Финальный ролик до показа ничего не опровергает: в эпилоге Вельд — «Оскар», слова «умер» нет.

---

## 13. Предложения правок spec v0.2 (сценарист spec не менял)

1. **Утверждения `CASE-05`, пропуски 3 и 8** — сузить, как в `pz.case05.s3` и `s8` (0.1 п. 2): иначе подходят и `CL-GRIMM-LETTERS` (п. 3), и бонусная `CL-WIRE-TUG` (п. 8). Теги: `leak_before_1931` → `two_leaks`; `bell_from_below` → `bell_rigged`. `CL-WIRE-TUG` — в ложные пропуска 8.
2. **Пул фишек `CASE-05` на Н и С** — «весь блокнот». Если в него входят факты «Людей», `fact.hald.call` совпадает с пропуском 5. Предлагаю: фишки — только карточки `CL-*`.
3. **`FB-CASE05-E-1…8`** — на Л три пропуска, нужны только `E-1…3`. Добавлены `FB-CASE05-WHO` и `pz.case05.again`.
4. **Свободная прогулка (spec 15.1 E5, 14.2 п. 5) снята решением 87 п. 5.** Шкатулку `STUDY-07` Тарн отдаёт в холле (`DLG-EPI-070`), экран там же, с кнопкой «Открою в поезде». Предмет `IT-TARN-LOUPE` — на вторую часть. `nb.casepage.final` — в двух вариантах.
5. **Итоговый экран** — `UI-END13-01…08`. Ошибки обвинения — на всех уровнях (87 п. 2), а не только на С: `PZ-CASE-05.<lvl>.penalty` заменить счётчиком `accusation_mistakes`.
6. **Флаги строк за необязательное (9.3)** — сверить ID: `LIV-03`, `CL-ENVELOPES`, `BIL-02`, `DOC-02`, `BOUD-02` (решено, spec 19.3 п. 1: письмо в балерине — `DLG-EPI-OPT-BALLERINA`), `PASS-01`.
7. **Новые ID:** `DLG-OBS-021-L`, `033`, `041-H`, `041-L`, `054`; `DLG-FELIX13-000`; `DLG-CASE05-WIN-005`, `DLG-Z13-RUN-001`; `DLG-EPI-001…073`, `-OPT-*`, `-GIFT*`; `LOGIC-OBS-01`; `slice.epilogue.title`; `save.case_closed`; `vid.final.*`; `item.tarn_loupe`, `doc.gift.note`; `item.feather1`, `item.feather*.desc2`, `item.feather.back`.
8. **Ролик решёток** — в `DLG-Z13-RUN-001` две решётки (G1 и G2, 87 п. 4).
9. **Зона 2:** в `card.cl_bell` время «20:50» цифрами. Это сюжет, но по правилу «время только через подстановки» его стоит перевести на ключ values (как `{meter_time}` в зоне 8). Финал не блокирует.
10. **Программисту (sync):** зона 13 в `LATER_ZONES` (`first: "## 1. Вход"`, `end: "## 11. Строки интерфейса"`).
11. **Перья (17 п. 13, 18.3).** Когда дорисуют обороты (14.3 B9), заменить `item.feather2…6.desc` зон 3–10 на `desc2` из 8.3 и завести F1 (`item.feather1`, `.desc`). **Срочное до росписи:** у F6 на С нужно описание `item.feather6.desc2.hard` — нынешнее «На нём луна» (зона 10) выдаёт сторону SE на С. Оборот — `item.feather.back` для всех шести.

---

## 14. Запрещённые слова — проверка сборки, зона 13

| # | RU | EN | Что ловит | Исключения |
|---|---|---|---|---|
| 1 | `Феликс\w*` | `Felix\w*` | имя до обвинения | `pz.case05.*`, `DLG-CASE05-WIN-*`, `FB-CASE05-N`, `DLG-EPI-*`, `card.cl_accused`, `q.tower_door.closed`, `q.sec_call.closed`, `q.reg_no.closed`, `nb.casepage.*` |
| 2 | `утечк\w*` · `Гримм\w*` | `leak\w*` · `Grimm\w*` | в `doc.will`, `doc.confession`, `doc.blueprints` | `pz.case05.s3`, `vid.final.telegram`, `FB-CASE05-E-3` |
| 3 | `\d{1,2}:\d{2}` | `\d{1,2}:\d{2}` | время цифрами | нет |
| 4 | `оценк\w*` | `score\w*` · `rating` | итоговый экран (87 п. 2) | нет |
| 5 | `умер\w*` (об Оскаре) | `died` · `dead` | спойлер ролика | нет |
| 6 | `берег\w*` | `shore` | высота луны (17 п. 14) | нет (DLG-EPI-073 — «озеро», не «берег») |

---

## 15. Концы сюжетных линий (проверка финала)

| Линия | Чем кончается | Где |
|---|---|---|
| **Тарн** | найден (зона 12), ночью ждёт в камере, выведен Хальд; признаёт Вельда при всех; велит проверить счета и звать нотариуса; дарит Кларе очки | `DLG-Z13-NIGHT-*`, `EPI-006`, `010–012`, `021`, `060`, `070–071` |
| **Феликс** | обвинён, мотив — одной фразой, заперт решётками, арестован Хальд, увезён в город | `CASE05-WIN-*`, `EPI-003`, `nb.casepage.final` |
| **Ида** | доля по завещанию, имя деда рядом, лист деда возвращён; её последняя строка — эхо признания; дальше — ролик | `EPI-012…015`, ролик |
| **Хальд** | приезжает на рассвете, открывает дверь, арестовывает, «показания завтра» | `EPI-001…006`, `061` |
| **Юлиан** | возвращает пачку «всё до кроны»; бонус — колода в камин | `EPI-040…042`, `-OPT-DECK` |
| **Доктор** | помолвку объявляет Вероника, капли — под замок, назначение Тарну | `EPI-022`, `030–031`, `-OPT-LETTER` |
| **Вероника** | признаётся отцу, получает фабрику с честной проверкой, сама говорит о помолвке | `EPI-020…022` |
| **Марта** | её молчание кончилось; обед «все к столу»; везёт Клару на станцию; бонусы — конверты, звонок | `EPI-050–051`, `072`, `-OPT-*` |
| **Берта** | доля по завещанию; бонус — «теперь можно писать и имя» | `doc.will`, `-OPT-ENV-2` |
| **Нотариус и телеграмма** | «теперь хозяин дома — пусть едет» | `EPI-060` |
| **Очки Клары** | линза осталась в телескопе — Тарн дарит свои | `OBS-011`, `EPI-GIFT*` |

### 15.1. Что остаётся открытым

**Намеренно — для второй части** (библия 10):
1. «Гримм и сыновья»: кто покупал копии, будет ли дело против фирмы. Хальд о «Гримме» в эпилоге не говорит.
2. «Атлас» и проверка страховки фабрики (письмо Тарна 7 октября) — в игре нигде не закрыто.
3. Конверты «до востребования» — кто их забирал (единственная деталь, которую ролик позволяет перечитать).
4. Оскар Вельд — ролик.

**Не намеренно — нужен ответ директора или ЛД:**
5. **«Полночь»** — сова-автомат в эпилоге не упомянута. Свободной прогулки нет (87 п. 5), а эпилог идёт в холле; можно одну строку Тарна. Предлагаю не добавлять: её история закончилась в акте IV.
6. **Снотворное:** кто отвечает за отлитые капли, вслух не сказано — подразумевается в «показания завтра». По-моему, достаточно.
7. **Линза Клары в телескопе** закрывается только при открытом `STUDY-07`; без него Клара уезжает со шкатулкой, ещё закрытой (`nb.casepage.final.nogift`). Приемлемо: это бонус.
