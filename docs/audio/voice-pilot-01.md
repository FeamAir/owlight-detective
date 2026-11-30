# Голосовой пилот 01 — Клара и Марта (ElevenLabs), 30.11.2026

Основание: решения 30–32 в `docs/00-brief.md`, круглый стол `docs/round-tables/2026-12-01-vision.md` (п. 10),
предложение звукорежиссёра `docs/round-tables/2026-12-01-vision/sound-designer.md` (§3).
Это **пилот для прослушивания**, а не замена временной озвучки: файлы RHVoice в `game/assets/audio/voice/` не тронуты,
скрипты игры и `voice_cast.yaml` не менялись. Решение по голосам принимают команда и владелец.

> Я сам звук не слышу (в среде нет вывода звука). Ниже «что хорошо и что плохо» — по измерениям (высота голоса,
> темп, паузы). Оценку на слух должны поставить минимум 2 человека, один из них — носитель русского (лист в разделе 6).

## 1. Расход кредитов

| Шаг | Отправлено знаков | Примечание |
|---|---|---|
| Voice Design Клары, 3 кандидата (EN-образец 220 знаков) | 220 | счётчик подписки **не изменился** — превью дизайна бесплатны |
| Voice Design Марты, 2 захода × 3 кандидата | 205 × 2 | тоже 0 |
| Проверка RU у 3 кандидатов Клары (DLG-INTRO-002) | 3 × 59 = 177 | |
| Проверка RU у Марты (DLG-INTRO-003) | 38 | |
| Пилот: 15 реплик × RU/EN, `eleven_v3` | 2 047 | 30 файлов |
| A/B ударения: 3 реплики RU без знаков ударения | 127 | |
| A/B модель: 4 реплики Клары × RU/EN на `eleven_v4` | 537 | |
| **Итого отправлено в синтез** | **2 926** | лимит пилота 15 000 |
| **Списано по счётчику подписки** | **1 917** (30 029 → 31 946) | счётчик может догнать до ≈ 2 900 |

Остаток на 30.11 после пилота: **≈ 99 000** кредитов из 131 000 (общий с другим проектом, сброс 23.12).

## 2. Голоса (сохранены в аккаунте)

| Персонаж | voice_id | Имя в аккаунте | Как получен |
|---|---|---|---|
| **Клара — основной** | `QkaQEN3vKEXz4Esvof6f` | OWL Clara West (design c3, main) | Voice Design, `eleven_ttv_v3`, seed 3401, guidance 5 |
| Клара — запасной | `vJOXVg0TFx1SFvP3n3Jp` | OWL Clara West (design c2, backup) | тот же заход, кандидат 2. Можно удалить после выбора (занимает слот) |
| **Марта** | `JoqXVmPCSdSUUb8M5ced` | OWL Marta (design r2c1, main) | Voice Design, `eleven_ttv_v3`, seed 6102, guidance 8 (второй заход) |

Кандидат Клары c1 (`QnCLntfYc4dRGOVh9sFM`) удалён. Слоты: было 18/30 (голоса другого проекта «HS…» не трогал), стало 21/30.
Все голоса — синтетические, по текстовому описанию; реальных людей не клонировали, известных актёров не имитировали.

**Описание Клары (вход дизайна, EN):** 34-year-old woman, 1930s insurance investigator; mezzo, mid register, warm, slightly
husky, clear diction; dry warm humour, «smiling at the corner of her mouth»; medium pace with thinking pauses, turns statements
into quiet questions; self-ironic, never arrogant; neutral, softly British-leaning English (вариант АкА); close-mic; not an
announcer, not breathy, not girlish, no whisper. Полный текст — в разделе 8.

**Описание Марты (второй заход):** deep low-pitched female voice, about sixty, dark chesty contralto, head housekeeper of a 1930s
manor; restrained even intonation, slow, short factual sentences, firm and dignified with quiet warmth; never sing-song, never
frail; neutral English. Первый заход (просто «61 год, грудной голос») дал голоса **выше Клары** (≈ 215 Гц) и певучие
(диапазон до 15 полутонов) — то самое «сказочная бабушка», чего бриф просит избегать. Эти превью лежат в черновиках как антипример.

### Как выбирал (замеры)
| Кандидат | EN, медиана тона | RU, медиана тона | Сдвиг RU↔EN | Диапазон интонации EN | «Окраска» (центроид) |
|---|---|---|---|---|---|
| Клара c1 | 160 Гц | 180 Гц | +2 полутона — **в RU звучит как другой человек** | 9,0 пт | 1 780 Гц |
| Клара c2 | 157 Гц | 155 Гц | ≈ 0 | 6,3 пт (ровнее, суше) | 1 990 Гц (светлее) |
| **Клара c3** | 163 Гц | 157 Гц | −0,6 пт | 9,8 пт (живее) | 1 630 Гц (теплее, темнее) |
| **Марта r2c1** | 144 Гц | 145 Гц | ≈ 0 | 7,4 пт | — |

c3 выбран как самый тёплый и живой при ровном RU/EN; c2 — запасной «суше и спокойнее». Если на слух c3 окажется слишком
игривой — переключиться на c2 стоит 0 кредитов на дизайн и ≈ 1 160 на перегенерацию 10 реплик.

## 3. Настройки синтеза

- Модель: **`eleven_v3`** (эмоциональные теги), `language_code` = `ru` / `en`; `voice_settings`: stability 0.5 (Natural),
  similarity_boost 0.75; seed 1930; `mp3_44100_128` → обработка как у RHVoice: обрезка тишины, громкость −18 LUFS
  (мысли/подсказки `style: thought` — −21 LUFS, как правило `thought` в `voice_cast.yaml`), моно 24 кГц, Vorbis q5.
- Эмоции из поля `emotion`, не больше одного тега: calm/neutral/нет → без тега; thoughtful → `[thoughtful]`;
  surprised → `[surprised]`; upset → `[sad]`; guarded → `[hesitant]`.
- Ударения RU: словарь `game/data/audio/pronunciation_ru.yaml` применён тем же кодом, что у RHVoice (класс `Pron` из
  `tts_voice.py`, только чтение): «+» → знак ударения U+0301 в тексте (замо́к, замке́, Та́рн, Ве́ст, Она́, отку́да, почему́, ни сло́ва).
  Время «23:10» → «двадцать три десять» / "twenty-three ten". Словарь произношения ElevenLabs не создавал — проверяем
  сначала, хватает ли знаков ударения (A/B ниже).
- Генератор пилота — временный скрипт вне репозитория; игровые скрипты не менялись.

## 4. Файлы

- Пилот (ogg, как в игре): `game/assets/audio/voice_pilot/{ru,en}/<line_id>.ogg` — 15 реплик × 2 языка.
- A/B: `game/assets/audio/voice_pilot/ab/{ru,en}/<line_id>__v4.ogg` (модель v4) и `ab/ru/<line_id>__v3-nostress.ogg` (без ударений).
- Исходники mp3: `assets/audio/drafts/voice_pilot01/<персонаж>_<язык>_<вариант>_<line_id>.mp3`.
- Превью дизайна: `assets/audio/drafts/clara_en_c1..c3.mp3`, `clara_ru_c1..c3.mp3`, `marta_en_c1..c3.mp3` (антипример),
  `marta_en_r2_c1..c3.mp3`, `marta_ru_r2c1.mp3`.
- Для сравнения с временной озвучкой: тот же `<line_id>.ogg` в `game/assets/audio/voice/{ru,en}/` (RHVoice).

## 5. Что видно по замерам (до прослушивания)

**Хорошо**
- «Тот же человек» на двух языках: медиана тона Клары RU 167 / EN 158 Гц (≈ 1 полутон), Марты 148 / 151 Гц.
- Паузы естественные: внутри реплик не длиннее 1,2 с (у многоточий и тире), обрывов и длинной тишины нет.
- Темп ближе к живой речи, чем у RHVoice: Клара 9–16 знаков/с, на «мыслях» медленнее (DLG-INTRO-002 RU 5,3 с против 3,3 с у RHVoice).
- Voice Design превью не тратят кредиты → подбор голосов остальным персонажам почти бесплатен.

**Плохо или под вопросом**
- **Клару и Марту плохо разводит высота**: всего ≈ 2 полутона (≈ 160 против ≈ 148 Гц). Различать будут тембр и темп —
  проверить на слух. Если мало: опустить Марту (третий заход дизайна, бесплатно) или взять Клару c2/c3 чуть выше.
- **Скачет высота Клары между репликами**: от 140 до 219 Гц (REACT-ALLEY01-3 RU 219, DLG-GATEM-004 RU 201,
  DLG-INTRO-004 EN 211). Natural (0.5) в v3 очень «актёрский». На слух проверить, не звучит ли это как разные люди
  в коротких репликах. Лекарство — stability 1.0 (Robust) или эталонная реплика; стоит ≈ 1 200 кредитов на пересинтез Клары.
- Теги `[surprised]`/`[sad]` у Марты удлиняют реплики (DLG-HOOK-002 RU 6,5 с при 3,9 с у RHVoice): возможно, лишняя драма.
- Ударения: работает ли знак U+0301 в v3 — пока неизвестно, это главный вопрос к носителю RU (A/B ниже).
- Время «двадцать три десять» / "twenty-three ten" звучит канцелярски; в EN естественнее "eleven ten" — вопрос к сценаристу
  (правило «как в RHVoice» оставил ради честного сравнения).

## 6. A/B: лист прослушивания

Оценка 1–5. Слушают ≥ 2 человека, один — носитель RU. «Тот же человек» — сравнивать RU и EN подряд.

| Сравнение | Файлы | Вопрос |
|---|---|---|
| A. ElevenLabs против RHVoice | `voice_pilot/{ru,en}/X.ogg` ↔ `voice/{ru,en}/X.ogg` | стоит ли переходить; естественность |
| B. «Тот же человек» RU↔EN | `voice_pilot/ru/X.ogg` ↔ `voice_pilot/en/X.ogg` | один ли это человек (Клара, Марта) |
| C. Совпадение с портретом | все 10 Клары / 5 Марты | тёплая сухая ирония? строгая с теплом, не «бабушка»? |
| D. Ударения: со знаком ↔ без | `voice_pilot/ru/{DLG-INTRO-004,HINT-NAV-GATE01-P1,DLG-PIER-002B}.ogg` ↔ `ab/ru/…__v3-nostress.ogg` | «замо́к», «замке́», «Она́ самая», «отку́да», «Та́рн» — где верно? |
| E. Модель v3 ↔ v4 | `voice_pilot/{ru,en}/X.ogg` ↔ `ab/{ru,en}/X__v4.ogg` для DLG-INTRO-002, DLG-GATEM-004, DLG-GATE-013, REACT-GATE01-1 | какая естественнее; v4 «самая быстрая» — кандидат для эфиров. В v4 тегов не ставил |
| F. Кандидаты Клары | `drafts/clara_en_c2.mp3` ↔ `clara_en_c3.mp3` (+ `clara_ru_c2/c3`) | c3 (теплее, живее) или c2 (суше, ровнее) |
| G. Эмоции | DLG-KIT-046 (`[sad]`), DLG-HOOK-002 (`[surprised]`), DLG-GATEM-050 (`[hesitant]`) | эмоция уместна или перебор |
| H. 10 повторов | DLG-PIER-002B, HINT-NAV-GATE01-P1 | не надоедает ли (самые частые типы реплик) |

## 7. Варианты на обсуждение (решают команда и владелец)

**Клара**
- **К1.** Оставить c3 (Voice Design) как голос серии и эфиров. Наш, уникальный, бесплатен в дизайне.
- **К2.** c2 — если c3 на слух слишком игривая.
- **К3.** Ещё заход дизайна с другим акцентом EN (АкБ — лёгкий «континентальный», АкВ — трансатлантика 1930-х): 0 кредитов на
  превью + ≈ 200 на RU-проверку.
- **К4.** Актриса + клон по договору (ГВ из §3.2) — не в рамках пилота; синтетика остаётся до решения.

**Марта**
- **М1.** Оставить r2c1 (Voice Design) — сделано.
- **М2.** Третий заход дизайна ниже и медленнее, если не хватит отличия от Клары (бесплатно).
- **М3.** Голос из библиотеки (кредиты не тратил, только поиск): «Olga Orlova — Clear and Engaging» (`d60rsXo2p0OwikDR5bS7`,
  серьёзный RU, middle-aged), «Babushka Valya» (`ZgfahluxUmUzBjjL81NN` — по описанию «народная бабушка», риск карикатуры).
  Минусы библиотеки: голос живого человека, звучит у других, снятие с публикации с уведомлением за 730 дней, занимает слот.

**Настройки** — после прослушивания: stability 0.5 или 1.0; v3 или v4; знаки ударения или словарь ElevenLabs.

**Следующий шаг после решения:** зафиксировать голос + настройки + эталонную реплику, затем озвучка остальных персонажей
по тому же пути (дизайн бесплатен, синтез ≈ 1 кредит за знак).

## 8. Тексты для Voice Design (для повторяемости)

Клара (`eleven_ttv_v3`, seed 3401, guidance_scale 5, loudness 0.5):
> A 34-year-old woman, a 1930s insurance investigator. Mezzo-soprano, mid register, warm and slightly husky, clear diction. Dry, warm humour: she sounds like she is smiling at the corner of her mouth. Medium pace with thinking pauses, often turns statements into quiet questions to herself. Intelligent, grounded, self-ironic, never arrogant. Neutral, softly British-leaning English with no strong regional accent. Natural, intimate studio recording, close microphone. Not a commercial announcer, not breathy, not girlish, no whisper.

Образец: «Twenty-six years without a word. And now a ticket. The insurers are my job; detective is my calling. Key, tag, time... all arranged in advance. Did he know he wouldn't be there to meet me? I'll note that down. In pencil.»

Марта (`eleven_ttv_v3`, seed 6102, guidance_scale 8, loudness 0.5):
> Deep, low-pitched female voice of a strong woman around sixty: a dark, chesty contralto, noticeably lower than an average woman's voice. She is the head housekeeper of a 1930s manor. Restrained, even intonation with little melody; slow, deliberate pace; short factual sentences, firm and dignified with quiet warmth. Calm and grounded, never sing-song, never shaky or frail. Clear neutral English, no regional accent. Close-mic studio recording.

Образец: «Miss West? From the insurance company? Forty years I've served this house. The master doesn't walk off and leave his tea. I only saw it from the road. I didn't stop... the master told me to meet the train.»
