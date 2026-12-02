# Паспорт героини — этап A (поиск лица), журнал запросов fal

Решение владельца № 37, паспорт `docs/art/clara-passport.md` раздел 6. Потолок этапа **3 USD** (указание директора). Запрос = блок ID паспорта (6.2) дословно + хвост 6.3 №1 (face); для 3/4 и полного роста — тот же блок ID (+ блок костюма для full) и хвост ниже. В запросах нет имени героини и названия проекта; референс владельца на вход не подавался. Результаты — `game/art_src/characters/clara/candidates/` (в git не кладём).

## Цены (страницы моделей fal, 01.12)

| Модель | Цена | Что выходит за 1024×1536 (1,57 Мп, округление вверх до 2 Мп) |
|---|---|---|
| `fal-ai/flux/dev` | 0,025 $ / Мп | 0,050 $ |
| `fal-ai/flux-pro/v1.1` | 0,04 $ / Мп (в описании страницы встречается 0,055) | 0,080 $ (берём с запасом 0,110 $) |

Хвосты запросов:
- face — дословно 6.3 №1.
- 34 — «Head-and-shoulders portrait in three-quarter view, her head turned so her left cheek faces the camera, dark green beret, collar of the mustard coat visible, calm neutral expression, eyes toward the camera. Soft even studio light 5600K, plain neutral mid-grey background, 85mm lens, natural skin texture, subtle 35mm film grain, realistic, unretouched.»
- full — блок костюма 6.2 + «Full body, head to boots fully in frame, relaxed neutral standing pose, weight on one leg, arms along the body, notebook in her right hand. Even soft studio lighting 5600K, seamless neutral mid-grey background, photorealistic, natural proportions, modest 1930s clothing, high detail wool and leather textures, cinematic 35mm.»

Параметры dev: steps 28, guidance 3.0. Параметры pro: safety_tolerance 2. 1 картинка на запрос.

## Запросы

| # | Время (UTC) | Модель | Вид | Seed | Параметры | ≈ $ | Итого ≈ $ | Файл |
|---|---|---|---|---|---|---|---|---|
| 1 | 12-01 01:40 | `fal-ai/flux/dev` | face | 3101 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.050 | game/art_src/characters/clara/candidates/clara_cand_01_dev_s3101.png |
| 2 | 12-01 01:40 | `fal-ai/flux/dev` | face | 3102 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.100 | game/art_src/characters/clara/candidates/clara_cand_02_dev_s3102.png |
| 3 | 12-01 01:40 | `fal-ai/flux/dev` | face | 3103 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.150 | game/art_src/characters/clara/candidates/clara_cand_03_dev_s3103.png |
| 4 | 12-01 01:40 | `fal-ai/flux/dev` | face | 3104 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.200 | game/art_src/characters/clara/candidates/clara_cand_04_dev_s3104.png |
| 5 | 12-01 01:40 | `fal-ai/flux/dev` | face | 3105 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.250 | game/art_src/characters/clara/candidates/clara_cand_05_dev_s3105.png |
| 6 | 12-01 01:41 | `fal-ai/flux/dev` | face | 3106 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.300 | game/art_src/characters/clara/candidates/clara_cand_06_dev_s3106.png |
| 7 | 12-01 01:41 | `fal-ai/flux/dev` | face | 3107 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.350 | game/art_src/characters/clara/candidates/clara_cand_07_dev_s3107.png |
| 8 | 12-01 01:41 | `fal-ai/flux/dev` | face | 3108 | 1024×1536, steps 28, guidance 3.0 | 0.050 | 0.400 | game/art_src/characters/clara/candidates/clara_cand_08_dev_s3108.png |
| 9 | 12-01 01:41 | `fal-ai/flux-pro/v1.1` | face | 4101 | 1024×1536, safety_tolerance 2 | 0.110 | 0.510 | game/art_src/characters/clara/candidates/clara_cand_09_pro_s4101.png |
| 10 | 12-01 01:41 | `fal-ai/flux-pro/v1.1` | face | 4102 | 1024×1536, safety_tolerance 2 | 0.110 | 0.620 | game/art_src/characters/clara/candidates/clara_cand_10_pro_s4102.png |
| 11 | 12-01 01:41 | `fal-ai/flux-pro/v1.1` | face | 4103 | 1024×1536, safety_tolerance 2 | 0.110 | 0.730 | game/art_src/characters/clara/candidates/clara_cand_11_pro_s4103.png |
| 12 | 12-01 01:41 | `fal-ai/flux-pro/v1.1` | face | 4104 | 1024×1536, safety_tolerance 2 | 0.110 | 0.840 | game/art_src/characters/clara/candidates/clara_cand_12_pro_s4104.png |
| 13 | 12-01 01:41 | `fal-ai/flux-pro/v1.1` | face | 4105 | 1024×1536, safety_tolerance 2 | 0.110 | 0.950 | game/art_src/characters/clara/candidates/clara_cand_13_pro_s4105.png |
| 14 | 12-01 01:42 | `fal-ai/flux-pro/v1.1` | face | 4106 | 1024×1536, safety_tolerance 2 | 0.110 | 1.060 | game/art_src/characters/clara/candidates/clara_cand_14_pro_s4106.png |
| 15 | 12-01 01:42 | `fal-ai/flux-pro/v1.1` | face | 4107 | 1024×1536, safety_tolerance 2 | 0.110 | 1.170 | game/art_src/characters/clara/candidates/clara_cand_15_pro_s4107.png |
| 16 | 12-01 01:42 | `fal-ai/flux-pro/v1.1` | face | 4108 | 1024×1536, safety_tolerance 2 | 0.110 | 1.280 | game/art_src/characters/clara/candidates/clara_cand_16_pro_s4108.png |
| 17 | 12-01 01:43 | `fal-ai/flux-pro/kontext` | k34 | 5100 | вход clara_cand_06_dev_s3106.png, 2:3, guidance 3.5 | 0.040 | 1.320 | game/art_src/characters/clara/candidates/clara_cand_06_34.png |
| 18 | 12-01 01:43 | `fal-ai/flux-pro/kontext` | kfull | 5100 | вход clara_cand_06_dev_s3106.png, 2:3, guidance 3.5 | 0.040 | 1.360 | game/art_src/characters/clara/candidates/clara_cand_06_full.png |
| 19 | 12-01 01:43 | `fal-ai/flux-pro/kontext` | k34 | 5100 | вход clara_cand_04_dev_s3104.png, 2:3, guidance 3.5 | 0.040 | 1.400 | game/art_src/characters/clara/candidates/clara_cand_04_34.png |
| 20 | 12-01 01:43 | `fal-ai/flux-pro/kontext` | kfull | 5100 | вход clara_cand_04_dev_s3104.png, 2:3, guidance 3.5 | 0.040 | 1.440 | game/art_src/characters/clara/candidates/clara_cand_04_full.png |
| 21 | 12-01 01:43 | `fal-ai/flux-pro/kontext` | k34 | 5100 | вход clara_cand_03_dev_s3103.png, 2:3, guidance 3.5 | 0.040 | 1.480 | game/art_src/characters/clara/candidates/clara_cand_03_34.png |
| 22 | 12-01 01:44 | `fal-ai/flux-pro/kontext` | kfull | 5100 | вход clara_cand_03_dev_s3103.png, 2:3, guidance 3.5 | 0.040 | 1.520 | game/art_src/characters/clara/candidates/clara_cand_03_full_blocked.png (фильтр fal дал ложное срабатывание — чёрный кадр; повтор № 25) |
| 23 | 12-01 01:44 | `fal-ai/flux-pro/kontext` | k34 | 5100 | вход clara_cand_13_pro_s4105.png, 2:3, guidance 3.5 | 0.040 | 1.560 | game/art_src/characters/clara/candidates/clara_cand_13_34.png |
| 24 | 12-01 01:44 | `fal-ai/flux-pro/kontext` | kfull | 5100 | вход clara_cand_13_pro_s4105.png, 2:3, guidance 3.5 | 0.040 | 1.600 | game/art_src/characters/clara/candidates/clara_cand_13_full.png |
| 25 | 12-01 01:44 | `fal-ai/flux-pro/kontext` | kfull | 5101 | вход clara_cand_03_dev_s3103.png, 2:3, guidance 3.5 | 0.040 | 1.640 | game/art_src/characters/clara/candidates/clara_cand_03_full.png |

**Итого этапа A: 25 запросов, ≈ 1,64 $ из потолка 3 $** (16 портретов: 8 dev + 8 pro v1.1; 9 Kontext: 3/4 и полный рост для четырёх лучших, один повтор из-за ложного срабатывания фильтра). Листы: `builds/clara/candidates_sheet.png`, `builds/clara/top4_sheet.png` (локально, не в git). LoRA не обучалась.

## Самопроверка по чек-листу 6.5 (её лево/право)

| № | Модель | Возраст | Брови | Родинка на левой скуле | Пряди у правого виска / узел | Берет вправо | Запрещённое (разд. 5) | Итог |
|---|---|---|---|---|---|---|---|---|
| 01 | dev | ~30 | прямые | нет (родинка на лбу) | нет, каре, прямой пробор | по центру | — | отклонить |
| 02 | dev | 32–35 | прямые | нет (точка на крыле носа) | валики по бокам, узла нет | по центру | — | запас |
| 03 | dev | 32–35 | прямые, густые | нет (точка на лбу) | волна, узла нет | чуть вправо | — | **топ-4** |
| 04 | dev | 33–36, «гусиные лапки» | прямые | нет | волна, узла нет | **влево** (ошибка) | — | **топ-4** |
| 05 | dev | ~30 | прямые | нет (точка над её правым глазом) | волосы темнее канона | по центру | — | отклонить |
| 06 | dev | 32–35 | прямые | нет | боковой пробор, локоны, узла нет | **вправо** ✓ | — | **топ-4, лучший** |
| 07 | dev | ~32 | прямые | нет | прямой пробор | по центру | — | запас |
| 08 | dev | 33–36 | прямые | нет | прямой пробор, валики | по центру | — | запас |
| 09–12, 14–16 | pro | 23–28 | выщипанные дуги | нет | частично узел | разное | макияж, яркие губы, «модельный» вид; 14 — кепка, не берет; 16 — серьги | отклонить |
| 13 | pro | ~30 | прямые | нет | узел + выбившиеся пряди с обеих сторон | по центру | — | **топ-4** (лучший из pro) |

Общие расхождения (у всех): родинки на левой скуле нет ни у кого; «низкий узел + две пряди справа» FLUX почти не держит (чаще каре/валики); в полный рост пальто до колена, а не до середины икры, под пальто тёмно-зелёный свитер/рубашка вместо слоновой кости и твида, блокнот в **левой** руке вместо правой; сова в левом кармане видна только у 06. Это правится на этапе C через Kontext с мастер-лицом (точечная правка «добавить родинку», «блокнот в правую руку»), а не перебором сидов. Вывод по модели: `flux/dev` даёт живую кожу и правильный возраст; `flux-pro v1.1` при том же запросе — «глянец» и макияж, для поиска лица не годится.

---

# Этап C — доводка мастер-лица 06, поворот, 3D (решения владельца № 39, 40)

Владелец выбрал лицо **06** (решение 40). По решению 39 финальная Клара идёт тем же конвейером, что Марта/Вероника/Феликс (`pilot-02-log.md`): концепт → виды Kontext → Rodin по нескольким видам → `game/tools/model_clean.py` → рендер тем же светом. Потолок этапа **6 USD** (указание директора), счёт ниже начинается с нуля. Цены (страницы fal, 02.12): `fal-ai/flux-pro/kontext` 0,04 $ / изображение; `fal-ai/hyper3d/rodin` 0,40 $ / генерация (Regular, medium; HighPack ×3 — не используем). Запросы Kontext — точечные правки, текст каждой правки — в таблице «Тексты правок» ниже. Входы — только наши генерации.

## Запросы (этап C)

| # | Время (UTC) | Модель | Что | Seed | Параметры | ≈ $ | Итого этапа ≈ $ | Файл |
|---|---|---|---|---|---|---|---|---|
| 35 | 12-02 10:53 | `fal-ai/flux-pro/kontext` | C1 мастер-лицо: родинка+узел+блузка/жакет | 6001 | вход clara_cand_06_dev_s3106.png; 2:3, guidance 3.5 | 0.040 | 0.040 | game/art_src/characters/clara/candidates/stage_c/c01_face_edit_s6001.png |
| 36 | 12-02 10:54 | `fal-ai/flux-pro/kontext` | C2 мастер-лицо: только родинка | 6002 | вход clara_cand_06_dev_s3106.png; 2:3, guidance 3.5 | 0.040 | 0.080 | game/art_src/characters/clara/candidates/stage_c/c02_mole_s6002.png |
| 37 | 12-02 10:54 | `fal-ai/flux-pro/kontext` | C3 мастер-лицо: узел + 2 пряди справа | 6003 | вход c02_mole_s6002.png; 2:3, guidance 3.5 | 0.040 | 0.120 | game/art_src/characters/clara/candidates/stage_c/c03_hair_s6003.png |
| 38 | 12-02 10:54 | `fal-ai/flux-pro/kontext` | C4 мастер-лицо: блузка + твид под пальто | 6004 | вход c03_hair_s6003.png; 2:3, guidance 3.5 | 0.040 | 0.160 | game/art_src/characters/clara/candidates/stage_c/c04_blouse_s6004.png |
| 39 | 12-02 10:55 | `fal-ai/flux-pro/kontext` | C5 мастер-лицо: воротник блузки (повтор C4) | 6005 | вход c03_hair_s6003.png; 2:3, guidance 3.5 | 0.040 | 0.200 | game/art_src/characters/clara/candidates/stage_c/c05_collar_s6005.png |
| 40 | 12-02 10:55 | `fal-ai/flux-pro/kontext` | C6 полный рост спереди (из C3) | 6006 | вход c03_hair_s6003.png; 2:3, guidance 3.5 | 0.040 | 0.240 | game/art_src/characters/clara/candidates/stage_c/c06_full_front_s6006_blocked.png — чёрный кадр (фильтр: [True]) |
| 41 | 12-02 10:55 | `fal-ai/flux-pro/kontext` | C7 полный рост спереди (повтор C6) | 6106 | вход c03_hair_s6003.png; 2:3, guidance 3.5 | 0.040 | 0.280 | game/art_src/characters/clara/candidates/stage_c/c07_full_front_s6106.png |
| 42 | 12-02 10:56 | `fal-ai/flux-pro/kontext` | C8 полный рост (из 06_full): пальто до середины икры + блокнот в правую | 6008 | вход clara_cand_06_full.png; 2:3, guidance 3.5 | 0.040 | 0.320 | game/art_src/characters/clara/candidates/stage_c/c08_full_coat_s6008.png |
| 43 | 12-02 10:56 | `fal-ai/flux-pro/kontext` | C9 полный рост: только длина пальто | 6009 | вход clara_cand_06_full.png; 2:3, guidance 3.5 | 0.040 | 0.360 | game/art_src/characters/clara/candidates/stage_c/c09_full_long_s6009.png |
| 44 | 12-02 10:56 | `fal-ai/flux-pro/kontext` | C10 полный рост: блокнот в её правую руку | 6010 | вход c09_full_long_s6009.png; 2:3, guidance 3.5 | 0.040 | 0.400 | game/art_src/characters/clara/candidates/stage_c/c10_full_nb_s6010.png |
| 45 | 12-02 10:57 | `fal-ai/flux-pro/kontext` | C11 полный рост: убрать блокнот | 6011 | вход c09_full_long_s6009.png; 2:3, guidance 3.5 | 0.040 | 0.440 | game/art_src/characters/clara/candidates/stage_c/c11_full_nonb_s6011_blocked.png — чёрный кадр (фильтр: [True]) |
| 46 | 12-02 10:57 | `fal-ai/flux-pro/kontext` | C12 полный рост: убрать блокнот (повтор C11) | 6111 | вход c09_full_long_s6009.png; 2:3, guidance 3.5 | 0.040 | 0.480 | game/art_src/characters/clara/candidates/stage_c/c12_full_nonb_s6111.png |
| 47 | 12-02 10:57 | `fal-ai/flux-pro/kontext` | C13 полный рост: блокнот в её правой руке | 6013 | вход c12_full_nonb_s6111.png; 2:3, guidance 3.5 | 0.040 | 0.520 | game/art_src/characters/clara/candidates/stage_c/c13_full_nbR_s6013.png |
| 48 | 12-02 10:58 | `fal-ai/flux-pro/kontext` | C14 полный рост: блузка+твид, узел | 6014 | вход c12_full_nonb_s6111.png; 2:3, guidance 3.5 | 0.040 | 0.560 | game/art_src/characters/clara/candidates/stage_c/c14_full_blouse_s6014.png |
| 49 | 12-02 10:58 | `fal-ai/flux-pro/kontext` | C15 полный рост: воротник блузки, узел (без твида) | 6015 | вход c12_full_nonb_s6111.png; 2:3, guidance 3.5 | 0.040 | 0.600 | game/art_src/characters/clara/candidates/stage_c/c15_full_collar_s6015.png |
| 50 | 12-02 10:58 | `fal-ai/flux-pro/kontext` | C16 полный рост: только блузка | 6016 | вход c12_full_nonb_s6111.png; 2:3, guidance 3.5 | 0.040 | 0.640 | game/art_src/characters/clara/candidates/stage_c/c16_full_blouse_s6016.png |
| 51 | 12-02 10:59 | `fal-ai/flux-pro/kontext` | C17 полный рост за один шаг из 06_full: без блокнота, длинное пальто, блузка | 6017 | вход clara_cand_06_full.png; 2:3, guidance 3.5 | 0.040 | 0.680 | game/art_src/characters/clara/candidates/stage_c/c17_full_onestep_s6017.png |
| 52 | 12-02 10:59 | `fal-ai/flux-pro/kontext` | C17 полный рост за один шаг из 06_full: без блокнота, длинное пальто, блузка | 6117 | вход clara_cand_06_full.png; 2:3, guidance 3.5 | 0.040 | 0.720 | game/art_src/characters/clara/candidates/stage_c/c17_full_onestep_s6117.png |
| 53 | 12-02 10:59 | `fal-ai/flux-pro/kontext` | C18 поворот: 3/4 (её левая сторона) | 6018 | вход c17_full_onestep_s6117.png; 2:3, guidance 3.5 | 0.040 | 0.760 | game/art_src/characters/clara/candidates/stage_c/c18_turn_34l_s6018.png |
| 54 | 12-02 11:00 | `fal-ai/flux-pro/kontext` | C19 поворот: профиль левый | 6019 | вход c17_full_onestep_s6117.png; 2:3, guidance 3.5 | 0.040 | 0.800 | game/art_src/characters/clara/candidates/stage_c/c19_turn_side_l_s6019.png |
| 55 | 12-02 11:00 | `fal-ai/flux-pro/kontext` | C20 поворот: сзади | 6020 | вход c17_full_onestep_s6117.png; 2:3, guidance 3.5 | 0.040 | 0.840 | game/art_src/characters/clara/candidates/stage_c/c20_turn_back_s6020_blocked.png — чёрный кадр (ложное срабатывание фильтра) |
| 56 | 12-02 11:00 | `fal-ai/flux-pro/kontext` | C21 поворот: сзади (повтор C20, другая формулировка) | 6121 | вход c17_full_onestep_s6117.png; 2:3, guidance 3.5 | 0.040 | 0.880 | game/art_src/characters/clara/candidates/stage_c/c21_turn_back_s6121.png |
| 57 | 12-02 11:00 | `fal-ai/flux-pro/kontext` | C22 поворот: строгий левый профиль (повтор C19) | 6022 | вход c17_full_onestep_s6117.png; 2:3, guidance 3.5 | 0.040 | 0.920 | game/art_src/characters/clara/candidates/stage_c/c22_turn_side_l_s6022.png |
| 58 | 12-02 11:01 | `fal-ai/flux-pro/kontext` | C23 поворот: 3/4 на 45° (повтор C18) | 6023 | вход c17_full_onestep_s6117.png; 2:3, guidance 3.5 | 0.040 | 0.960 | game/art_src/characters/clara/candidates/stage_c/c23_turn_34l_s6023.png |
| 59 | 12-02 11:02 | `fal-ai/hyper3d/rodin` | C24 3D: Rodin medium, спереди+сзади (как у Марты/Вероники) | 6024 | вход c17_full_onestep_s6117.png, c21_turn_back_s6121.png; concat, medium, PBR, glb | 0.400 | 1.360 | game/art_src/characters/clara/3d/clara_rodin_src_v01.glb |
| 60 | 12-02 11:04 | `fal-ai/hyper3d/rodin` | C25 3D: Rodin medium, 3 вида спереди+профиль+сзади (сравнение с C24) | 6025 | вход c17_full_onestep_s6117.png, c22_turn_side_l_s6022.png, c21_turn_back_s6121.png; concat, medium, PBR, glb | 0.400 | 1.760 | game/art_src/characters/clara/3d/clara_rodin_src_v02.glb |
