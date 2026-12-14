# Шаблон роликов «в стиле игры» (утверждён владельцем 13.12.2026 на ролике «Ice in the Lemonade»)

Образец: `clips/p3-ice-lemonade.yaml` + `p3_build.py` (сборка) + `fal_call.py` (генерация с кэшем, журналом и потолками).
Для нового ролика: скопировать yaml и `p3_build.py` под новый id, заменить кадры/реплики/координаты улики.

## 1. Структура (18–20 с, 1080×1920, 30 к/с)
| № | Кадр | Длина | Движение | Текст на экране |
|---|---|---|---|---|
| 1 | **Хук**: Клара со спины на переднем плане смотрит на подозреваемых; на переднем плане — «пустое место» преступления (пустая коробочка и т. п.) | реплика 1 + 0,25 с (~3,4) | Kling: въезд камеры через плечо | заголовок рубрики + окно диалога |
| 2 | **Правило**: все улики-предметы рядом, крупно, хозяева за ними; буквы A/B/C | реплика 2 + 0,15 с | Ken Burns 1,00→1,10 | окно диалога вверху |
| 3–5 | **Подозреваемые по одному**: лицо сверху, улика крупно внизу | реплика + 0,35–0,45 с | Kling, камера неподвижна; улика — неподвижная вклейка из проверенной картинки; лёгкий наезд 1,00→1,04 | одна строка «A: “…”» вверху (заголовок скрыт), буква у предмета |
| 6 | **Таймер**: снова общий план улик | 0,6 + 5 с | медленный наезд 1,03→1,08 | итоговая реплика + таймер с совой 5→1 |
| 7 | **Финал**: «Comment A, B or C» | 0,75 с | — | горчичная плашка |

Голос: 6 коротких реплик Клары (сюжет и слова подозреваемых — её голосом), темп ×1,12, паузы ≤0,3 с.
Звук: тихий фон комнаты (синтез), «вжух» в первую секунду, «тр-р-р» перед таймером и в финале, щелчки ключика каждую секунду; −14 LUFS. Музыка — только с проверенной лицензией (CC0/своя).

## 2. Картинки (Nano Banana 2 на fal, $0.08 за 1K; правка — тот же вызов с картинкой на входе)
Образцы стиля (только как образец, в ролик не идут): `pilot3/refs/ref_dining.jpg`, `ref_fire.jpg`, `ref_bedroom.jpg` (вырезки из `docs/art/zone2-r10/dining_cu.png`, `living_cu.png`, `docs/art/zone4-r1/doc_pano_small.jpg` ветки игры).

Хвост стиля для первого кадра:
> Rendering style: match the attached reference images exactly in look — a realistic real-time 3D rendered detective adventure game from the 2000s-2010s, warm lamp light, dark polished wood panelling, patterned green wallpaper, rich wood and brass materials, soft shadows, slightly painterly game textures. The references are ONLY a style guide: do not copy their rooms or furniture; build a new room.

Клара со спины (паспорт; лицо не утверждено):
> Foreground, seen strictly from behind (face not visible at all): a slim young woman detective — dark copper-red hair in a low loose knot at the nape, a dark green felt beret tilted to her right side, a mustard-yellow wool coat.
Генератор почти всегда кладёт берет на её левую сторону и оставляет край щеки. Рабочий приём: отзеркалить кадр (берет окажется справа) и правкой «cover the visible sliver of her cheek with her copper-red hair». Если хук зеркальный, **все остальные кадры тоже зеркалить** (рассадка должна совпадать) и раздавать буквы A/B/C слева направо уже после зеркала.

Крупный план подозреваемого — подавать первый кадр как образец персонажей:
> Same 3D detective adventure game, same room, same light as in the first attached frame; keep the same character design. Vertical 9:16 close shot, camera at table height. The [предмет] stands in the lower centre of the frame, big and sharp, filling about 40 percent of the frame height; the person sits right behind it, upper half of the frame, slightly soft focus. [что ровно в предмете, с числами: «exactly FOUR …»]. No [всё лишнее].

Общий план улик: подать все крупные планы как образцы: «each [предмет] is an exact copy of that owner's [предмет] in the attached images».

## 3. Проверка улики (обязательно)
- Каждую картинку смотреть с увеличением именно в месте улики; считать предметы.
- Что генератор делает плохо: «правка всей картинки» часто возвращает её без изменений → вырезать предмет (кадр 9:16 / 2:3 / 3:4), править вырезку, вклеивать с мягкой маской только по месту улики.
- Лишние предметы на дальнем плане (копии стаканов) — убирать правкой «remove …».
- Тени/призраки улики в другом предмете — заглаживать размытием внутри предмета (код), без рисования новых деталей.
- Мелкая улика должна читаться на общем плане в размере телефона (540×960).

## 4. Оживление (Kling 2.5 Turbo Pro image-to-video, $0.35 за 5 с)
- Хук: «Smooth cinematic dolly-in … stays seen strictly from behind … never turns her head»; negative: «the detective turning her head, her face, her cheek, her profile visible, beret changing». Брать только начало, где лица нет (проверять кадры с увеличением).
- Крупные планы: «Locked-off static camera … [действие человека] … The [предмет] stays completely still and unchanged»; negative: «camera movement, zoom, the glass changing, ice changing». В сборке улику всегда подменять неподвижной картинкой (`glass_mask`): Kling «плавит» мелкие детали. Проверить, что камера стоит (разница фона ≈ шум).
- Отбрасывать хвосты с артефактами (руки, газета и т. п.).

## 5. Экранные слои (код, `p3_build.py`)
- Заголовок рубрики `WHO'S LYING?` — Caladea Bold 84, слоновая кость, обводка; под ним плашка `CASE #N · Clara West is an AI character`.
- Окно диалога: тёмная панель (12,16,13, α 205), горчичная рамка 3 px, радиус 18, имя `CLARA` горчичным 30, текст Caladea Bold 50; x 60–920, y 320 (вверху, на общих планах).
- Слова подозреваемых на крупных планах: одна строка вверху (y 150), заголовок в это время скрыт.
- **Клара — единственный голос** (решение владельца 14.12.2026, экономия): слова подозреваемых показываются как пересказ Клары — метка `CLARA` и буква впереди: `A: “…”`. Отдельных голосов и меток с именами подозреваемых нет.
- Буквы A/B/C: горчичный круг r 56–62, кольцо слоновой кости, тёмно-зелёная буква.
- Таймер: `puzzle_clip.Timer` (латунная сова + цифра), x 740, y 150.
- Тонировка: тёплый сдвиг (R×1.03, B×0.96), виньетка, зерно σ 3,2 — склеивает картинки и видео.
- Безопасные зоны: низ 20 % (y > 1536) и правые 150 px — без важного.
