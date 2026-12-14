# Сверка «что звучит — что на экране»: ролики #1 и #2 (tt-voice-editor, 14.12.2026)

Повод: замечание владельца — при показе подозреваемого Клара говорит одно, а на экране написано другое.
Правило (роль `tt-voice-editor`): что звучит — то и написано, слово в слово. Без голоса — только заголовок, хук первой секунды и «Comment A, B or C».

## Что было не так (до правки)

### Ролик #2 «Shoes at the Doors» (v2.1)
| Звучало | На экране | Совпадало? |
|---|---|---|
| At midnight the valet shines every pair, from the stairs, door by door. | Midnight: the valet shines every pair — from the stairs, door by door, no skipping. | нет (другие слова) |
| He swears his were out by eleven. | A: “Out by eleven. Slept like a log.” | нет (пересказ другими словами) |
| Hers too... and the valet shined only one. | B: “Out by eleven. The valet did only ONE of mine!” | нет |
| His too. Dull as mud. | C: “Out by eleven. Dull as mud.” | нет |
| [dryly] Three alibis. One of them is lying. | Three alibis. One of them is lying. | да |
Плюс плашка во время таймера «From the stairs · door by door · no skipping» — слов «no skipping» Клара не говорит.

### Ролик #1 «Ice in the Lemonade» (p3 v2)
| Звучало | На экране | Совпадало? |
|---|---|---|
| [softly] Thirty minutes ago, a brooch vanished from this room. | A brooch vanished from this room 30 minutes ago. | нет (другой порядок слов) |
| Every guest gets four big ice cubes, the moment they sit down. | Every guest gets 4 big ice cubes the moment they sit down. | почти (цифра «4» вместо слова) |
| She swears she sat down a minute ago. | A: “I sat down a minute ago.” | нет |
| He's been here over an hour. | B: “I've been here over an hour.” | нет |
| And he sat down a minute ago. | C: “I sat down a minute ago.” | нет |
| [dryly] Same lemonade. Same shade. One of them is lying. | Same lemonade. Same shade. One of them is lying. | да |

## Что сделано
- Реплики подозреваемых Клара теперь **читает сама, с буквой**: «A: Out by eleven. Slept like a log.» На экране — то же, слова гостя в кавычках (кавычки не звучат). Факты загадки #2 не тронуты: все трое «out by eleven»; у B камердинер начистил только ОДНУ туфлю («The valet shined just ONE.»); слов-подсказок нет.
- Субтитры в сборке больше не пишутся отдельно: `SUBS` берутся прямо из реплик yaml (`v02_build.py`, `p3_build.py`) — разойтись больше не могут.
- Ролик #2: плашка правила при таймере — «Every pair · from the stairs · door by door» (слова из реплики 1). Финал по указанию директора: вспышка Клары со спины убрана; последние 1,8 с — общий план с парами и A/B/C, «Comment A, B or C», камера плавно приходит ровно к кадру 0 (стык петли без скачка; блики тоже совпадают по фазе). Длина **17,2 с** (было 16,7): темп голоса ×1,2, паузы внутри реплики ≤0,18 с.
- Ролик #1: субтитры 1–2 приведены к тому, что звучит; реплики A/B/C переозвучены с буквой. Паузы ≤0,22 с. Длина **19,9 с** (было 19,2).

## Как проверено
- **ElevenLabs speech-to-text не сработал:** у API-ключа нет права `speech_to_text` (ответ 401, кредиты не списаны). Скрипт готов — `team/video/stt_check.py`; нужно включить это право у ключа (настройки ElevenLabs → API keys), тогда проверку стоит повторить.
- Запасная проверка — локальный распознаватель pocketsphinx (`team/video/voice_sync_check.py v02|p3`) по звуку готового mp4: выравнивание текста субтитра на голос (все слова встали по порядку и по времени), отдельная проверка «не прозвучал ли тег тона», свободное распознавание (модель слабая — для справки, не для вердикта).
- Громкость обоих роликов −14,0 LUFS (замер сборки), фон 0,05 — голос не заглушён.

## Ролик #2 после правки (17,2 с)
| Время (голос / субтитр), с | Что звучит | Что на экране | Совпадает? |
|---|---|---|---|
| 0,70–4,57 / 0,65–4,67 | At midnight the valet shines every pair, from the stairs, door by door. | At midnight the valet shines every pair, from the stairs, door by door. | да |
| 4,73–7,08 / 4,68–7,20 | A: Out by eleven. Slept like a log. | A: “Out by eleven. Slept like a log.” | да* |
| 7,26–10,17 / 7,21–10,29 | B: Out by eleven. The valet shined just ONE. | B: “Out by eleven. The valet shined just ONE.” | да |
| 10,35–12,29 / 10,30–12,41 | C: Out by eleven. Dull as mud. | C: “Out by eleven. Dull as mud.” | да |
| 12,46–14,80 / 12,41–15,05 | Three alibis. One of them is lying. (тег [dryly] не звучит) | Three alibis. One of them is lying. | да |
| 0–0,7 | — | Shoes don't lie. One guest does. (хук) | без голоса — допустимо |
| 15,37–17,2 | — | Comment A, B or C | без голоса — допустимо |

Финал проверен по кадрам: `v02-shoes_end3s.png` (последние 3 с по 4 кадра/с + последний кадр + кадр 0) — последний кадр и кадр 0 совпадают (тот же общий план и масштаб), меняется только надпись.

## Ролик #1 после правки (19,9 с)
| Время (голос / субтитр), с | Что звучит | Что на экране | Совпадает? |
|---|---|---|---|
| 0,12–3,28 / 0,07–3,41 | Thirty minutes ago, a brooch vanished from this room. (тег [softly] не звучит) | Thirty minutes ago, a brooch vanished from this room. | да |
| 3,49–7,13 / 3,44–7,20 | Every guest gets four big ice cubes, the moment they sit down. | Every guest gets four big ice cubes, the moment they sit down. | да |
| 7,32–9,22 / 7,27–9,45 | A: I sat down a minute ago. | A: “I sat down a minute ago.” | да* |
| 9,55–11,17 / 9,50–11,42 | B: I've been here over an hour. | B: “I've been here over an hour.” | да |
| 11,52–13,24 / 11,47–13,49 | C: I sat down a minute ago. | C: “I sat down a minute ago.” | да |
| 13,69–17,08 / 13,64–17,33 | Same lemonade. Same shade. One of them is lying. (тег [dryly] не звучит) | Same lemonade. Same shade. One of them is lying. | да |
| 19,2–19,9 | — | Comment A, B or C | без голоса — допустимо |

\* Буква «A» в начале: текст выравнивается, но слабая локальная модель букву «A» распознаёт неуверенно (то как «ay», то как «and»), у «B» и «C» — уверенно. Обрыва и лишних слов нет. **Нужна проверка на слух** (ролик #2 на 4,7 с, ролик #1 на 7,3 с) или настоящим распознаванием, когда у ключа будет право speech_to_text.

## Расход
Голос: 8 запросов, **281 знак, 123 кредита** (счётчик подписки 78 559 → 78 682). Распознавание ElevenLabs: 0 (отказ). Генерации картинок/видео: нет.
