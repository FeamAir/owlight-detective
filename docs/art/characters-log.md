# Персонажи — журнал (художник 2)

ТЗ: `docs/art/characters-brief.md`. Пилот (28.12): Марта (`martha_kit@VP-KIT-1`) и доктор Корд (`cord_liv@VP-LIV-1`).

## Запросы к fal (через прокси queue.fal.run, ключ-заглушка; потолок $5)

| # | время UTC | модель | что | $ | итого $ | результат |
|---|---|---|---|---|---|---|
| 1 | 2026-12-28 18:11 | fal-ai/flux-pro/kontext/text-to-image | эталон: доктор, 4 вида | 0.040 | 0.040 | ok, 1 img → sheet_c1 |
| 2 | 2026-12-28 18:11 | fal-ai/flux-pro/kontext/text-to-image | эталон: экономка, 4 вида | 0.040 | 0.080 | ok, 1 img → sheet_m1 |
| 3 | 2026-12-28 18:11 | fal-ai/flux-pro/kontext | эталон экономки: ключи на поясе | 0.040 | 0.120 | ok, 1 img → sheet_m2 |
| 4 | 2026-12-28 18:12 | fal-ai/flux-pro/kontext | эталон доктора: бакенбарды, пенсне на ленте | 0.040 | 0.160 | ok, 1 img → sheet_c2 |
| 5 | 2026-12-28 18:12 | fal-ai/flux-pro/kontext/text-to-image | эталон экономки, 2 варианта (ключи) | 0.080 | 0.240 | ok, 2 img → sheet_m3 |
| 6 | 2026-12-28 18:12 | fal-ai/flux-pro/kontext/text-to-image | эталон доктора, 2 варианта (бакенбарды, пенсне) | 0.080 | 0.320 | ok, 2 img → sheet_c3 |
| 7 | 2026-12-28 18:14 | fal-ai/flux-pro/kontext/multi | спрайт экономки на кухне по кадру каркаса + эталон, 2 варианта | 0.080 | 0.400 | ok, 2 img → spr_m1 |
| 8 | 2026-12-28 18:14 | fal-ai/flux-pro/kontext/multi | сидящий доктор в кресле по кадру каркаса + эталон, 2 варианта | 0.080 | 0.480 | ok, 2 img → spr_c1 |
| 9 | 2026-12-28 18:14 | fal-ai/birefnet/v2 | вырезка фона: экономка | 0.010 | 0.490 | ok, 1 img → cut_m |
| 10 | 2026-12-28 18:14 | fal-ai/birefnet/v2 | вырезка фона: доктор в кресле | 0.010 | 0.500 | ok, 1 img → cut_c |
| 11 | 2026-12-28 18:15 | fal-ai/flux-pro/kontext | доктор: пенсне на ленте вместо очков | 0.040 | 0.540 | ok, 1 img → spr_c2 |
| 12 | 2026-12-28 18:15 | fal-ai/birefnet/v2 | вырезка фона: доктор (пенсне дорисовано вручную) | 0.010 | 0.550 | ok, 1 img → cut_c2 |
| 13 | 2026-12-28 18:19 | fal-ai/flux-pro/kontext | экономка: ключи выше, у пояса (над краем стола) | 0.040 | 0.590 | ok, 1 img → spr_m2 |
| 14 | 2026-12-28 18:19 | fal-ai/birefnet/v2 | вырезка фона: экономка v2 | 0.010 | 0.600 | ok, 1 img → cut_m2 |
| 15 | 2026-12-28 23:26 | fal-ai/flux-pro/kontext/text-to-image | эталон: дочь (день), 4 вида | 0.040 | 0.640 | ok, 1 img → sheet |
| 16 | 2026-12-28 23:26 | fal-ai/flux-pro/kontext | эталон: дочь (вечер), правка одежды | 0.040 | 0.680 | ok, 1 img → sheet_eve |
| 17 | 2026-12-28 23:26 | fal-ai/flux-pro/kontext | эталон дочери: волна до подбородка, жемчуг | 0.040 | 0.720 | ok, 1 img → sheet2 |
| 18 | 2026-12-28 23:26 | fal-ai/flux-pro/kontext | эталон дочери (вечер) по новому листу | 0.040 | 0.760 | ok, 1 img → sheet_eve2 |
| 19 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_fount@VP-ALLEY-1 | 0.040 | 0.800 | ok, 1 img → gen |
| 20 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_stairs@VP-HALL-1 | 0.040 | 0.840 | ok, 1 img → gen |
| 21 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза ver_boud@VP-BOUD-1 | 0.040 | 0.880 | ok, 1 img → gen |
| 22 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_phone@VP-HALL-1 | 0.040 | 0.920 | ok, 1 img → gen |
| 23 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_fount@VP-ALLEY-2 | 0.040 | 0.960 | ok, 1 img → gen |
| 24 | 2026-12-28 23:27 | fal-ai/birefnet/v2 | вырезка veronica_fount@VP-ALLEY-1 | 0.010 | 0.970 | ok, 1 img → cut0 |
| 25 | 2026-12-28 23:27 | fal-ai/birefnet/v2 | вырезка veronica_stairs@VP-HALL-1 | 0.010 | 0.980 | ok, 1 img → cut0 |
| 26 | 2026-12-28 23:27 | fal-ai/birefnet/v2 | вырезка ver_boud@VP-BOUD-1 | 0.010 | 0.990 | ok, 1 img → cut0 |
| 27 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_liv@VP-LIV-1 | 0.040 | 1.030 | ok, 1 img → gen |
| 28 | 2026-12-28 23:27 | fal-ai/birefnet/v2 | вырезка veronica_phone@VP-HALL-1 | 0.010 | 1.040 | ok, 1 img → cut0 |
| 29 | 2026-12-28 23:27 | fal-ai/birefnet/v2 | вырезка veronica_fount@VP-ALLEY-2 | 0.010 | 1.050 | ok, 1 img → cut0 |
| 30 | 2026-12-28 23:27 | fal-ai/birefnet/v2 | вырезка veronica_liv@VP-LIV-1 | 0.010 | 1.060 | ok, 1 img → cut0 |
| 31 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_stairs@VP-HALL-1 | 0.040 | 1.100 | ok, 1 img → gen |
| 32 | 2026-12-28 23:27 | fal-ai/flux-pro/kontext/multi | поза veronica_fount@VP-ALLEY-2 | 0.040 | 1.140 | ok, 1 img → gen |
| 33 | 2026-12-28 23:28 | fal-ai/birefnet/v2 | вырезка veronica_stairs@VP-HALL-1 | 0.010 | 1.150 | ok, 1 img → cut0 |
| 34 | 2026-12-28 23:28 | fal-ai/birefnet/v2 | вырезка veronica_fount@VP-ALLEY-2 | 0.010 | 1.160 | ok, 1 img → cut0 |
| 35 | 2026-12-28 23:30 | fal-ai/flux-pro/kontext/text-to-image | эталон: секретарь, 4 вида | 0.040 | 1.200 | ok, 1 img → sheet |
| 36 | 2026-12-28 23:31 | fal-ai/flux-pro/kontext/multi | поза felix_corr@VP-CORR-1 | 0.040 | 1.240 | ok, 1 img → gen |
| 37 | 2026-12-28 23:31 | fal-ai/flux-pro/kontext/multi | поза felix_fount@VP-ALLEY-1 | 0.040 | 1.280 | ok, 1 img → gen |
| 38 | 2026-12-28 23:31 | fal-ai/flux-pro/kontext/multi | поза felix_study@VP-STUDY-1 | 0.040 | 1.320 | ok, 1 img → gen |
| 39 | 2026-12-28 23:31 | fal-ai/flux-pro/kontext/multi | поза felix_fount@VP-ALLEY-2 | 0.040 | 1.360 | ok, 1 img → gen |
| 40 | 2026-12-28 23:31 | fal-ai/birefnet/v2 | вырезка felix_study@VP-STUDY-2 | 0.010 | 1.370 | ok, 1 img → cut0 |
| 41 | 2026-12-28 23:31 | fal-ai/birefnet/v2 | вырезка felix_fount@VP-ALLEY-1 | 0.010 | 1.380 | ok, 1 img → cut0 |
| 42 | 2026-12-28 23:31 | fal-ai/birefnet/v2 | вырезка felix_study@VP-STUDY-1 | 0.010 | 1.390 | ok, 1 img → cut0 |
| 43 | 2026-12-28 23:31 | fal-ai/birefnet/v2 | вырезка felix_fount@VP-ALLEY-2 | 0.010 | 1.400 | ok, 1 img → cut0 |
| 44 | 2026-12-28 23:33 | fal-ai/flux-pro/kontext/multi | поза felix_study@VP-STUDY-2 | 0.040 | 1.440 | ok, 1 img → gen |
| 45 | 2026-12-28 23:33 | fal-ai/flux-pro/kontext/multi | поза felix_study@VP-STUDY-1 | 0.040 | 1.480 | ok, 1 img → gen |
| 46 | 2026-12-28 23:33 | fal-ai/birefnet/v2 | вырезка felix_study@VP-STUDY-1 | 0.010 | 1.490 | ok, 1 img → cut0 |
| 47 | 2026-12-28 23:33 | fal-ai/birefnet/v2 | вырезка felix_study@VP-STUDY-2 | 0.010 | 1.500 | ok, 1 img → cut0 |
| 48 | 2026-12-28 23:36 | fal-ai/flux-pro/kontext/text-to-image | эталон: племянник, 4 вида | 0.040 | 1.540 | ok, 1 img → sheet |
| 49 | 2026-12-28 23:36 | fal-ai/flux-pro/kontext/text-to-image | эталон: каталогизатор, 4 вида | 0.040 | 1.580 | ok, 1 img → sheet |
| 50 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext | эталон племянника: развязанная бабочка | 0.040 | 1.620 | ok, 1 img → sheet2 |
| 51 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext/multi | поза julian_gal@VP-GAL-1 | 0.040 | 1.660 | ok, 1 img → gen |
| 52 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext/multi | поза ida_room@VP-IDA-1 | 0.040 | 1.700 | ok, 1 img → gen |
| 53 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext/multi | поза ida_lib@VP-LIB-1 | 0.040 | 1.740 | ok, 1 img → gen |
| 54 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext/multi | поза ida_door_lantern@VP-GAL-1 | 0.040 | 1.780 | ok, 1 img → gen |
| 55 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext/multi | поза ida_maze@VP-MAZE-C | 0.040 | 1.820 | ok, 1 img → gen |
| 56 | 2026-12-28 23:37 | fal-ai/flux-pro/kontext/multi | поза julian_bil@VP-BIL-1 | 0.040 | 1.860 | ok, 1 img → gen |
| 57 | 2026-12-28 23:37 | fal-ai/birefnet/v2 | вырезка ida_door_lantern@VP-GAL-1 | 0.010 | 1.870 | ok, 1 img → cut0 |
| 58 | 2026-12-28 23:37 | fal-ai/birefnet/v2 | вырезка julian_bil@VP-BIL-1 | 0.010 | 1.880 | ok, 1 img → cut0 |
| 59 | 2026-12-28 23:37 | fal-ai/birefnet/v2 | вырезка ida_lib@VP-LIB-1 | 0.010 | 1.890 | ok, 1 img → cut0 |
| 60 | 2026-12-28 23:37 | fal-ai/birefnet/v2 | вырезка ida_room@VP-IDA-1 | 0.010 | 1.900 | ok, 1 img → cut0 |
| 61 | 2026-12-28 23:37 | fal-ai/birefnet/v2 | вырезка ida_maze@VP-MAZE-C | 0.010 | 1.910 | ok, 1 img → cut0 |
| 62 | 2026-12-28 23:37 | fal-ai/birefnet/v2 | вырезка julian_gal@VP-GAL-1 | 0.010 | 1.920 | ok, 1 img → cut0 |
| 63 | 2026-12-28 23:38 | fal-ai/flux-pro/kontext | Ида в лабиринте: ладонь прикрывает брошь | 0.040 | 1.960 | ok, 1 img → maze2 |
| 64 | 2026-12-28 23:38 | fal-ai/birefnet/v2 | вырезка ida_maze@VP-MAZE-C | 0.010 | 1.970 | ok, 1 img → cut0 |
| 65 | 2026-12-28 23:39 | fal-ai/flux-pro/kontext/text-to-image | эталон: хозяин (в камере), 4 вида | 0.040 | 2.010 | ok, 1 img → sheet |
| 66 | 2026-12-28 23:39 | fal-ai/flux-pro/kontext/multi | поза tarn_quiet@VP-QUIET-1 | 0.040 | 2.050 | ok, 1 img → gen |
| 67 | 2026-12-28 23:39 | fal-ai/birefnet/v2 | вырезка tarn_quiet@VP-QUIET-1 | 0.010 | 2.060 | ok, 1 img → cut0 |
| 68 | 2026-12-28 23:40 | fal-ai/flux-pro/kontext/multi | поза tarn_quiet@VP-QUIET-1 | 0.040 | 2.100 | ok, 1 img → gen |
| 69 | 2026-12-28 23:40 | fal-ai/birefnet/v2 | вырезка tarn_quiet@VP-QUIET-1 | 0.010 | 2.110 | ok, 1 img → cut0 |
| 70 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет veronica | 0.040 | 2.150 | error: HTTP Error 422: Unprocessable Entity |
| 71 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет martha | 0.040 | 2.190 | error: HTTP Error 422: Unprocessable Entity |
| 72 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет felix | 0.040 | 2.230 | error: HTTP Error 422: Unprocessable Entity |
| 73 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет julian | 0.040 | 2.270 | error: HTTP Error 422: Unprocessable Entity |
| 74 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет cord | 0.040 | 2.310 | error: HTTP Error 422: Unprocessable Entity |
| 75 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет ida | 0.040 | 2.350 | error: HTTP Error 422: Unprocessable Entity |
| 76 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет veronica | 0.040 | 2.390 | ok, 1 img → gen |
| 77 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет cord | 0.040 | 2.430 | ok, 1 img → gen |
| 78 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет ida | 0.040 | 2.470 | ok, 1 img → gen |
| 79 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет julian | 0.040 | 2.510 | ok, 1 img → gen |
| 80 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет felix | 0.040 | 2.550 | ok, 1 img → gen |
| 81 | 2026-12-28 23:53 | fal-ai/flux-pro/kontext | портрет martha | 0.040 | 2.590 | ok, 1 img → gen |
| 82 | 2026-12-28 23:53 | fal-ai/birefnet/v2 | вырезка портрета ida | 0.010 | 2.600 | ok, 1 img → cut |
| 83 | 2026-12-28 23:53 | fal-ai/birefnet/v2 | вырезка портрета cord | 0.010 | 2.610 | ok, 1 img → cut |
| 84 | 2026-12-28 23:53 | fal-ai/birefnet/v2 | вырезка портрета felix | 0.010 | 2.620 | ok, 1 img → cut |
| 85 | 2026-12-28 23:53 | fal-ai/birefnet/v2 | вырезка портрета veronica | 0.010 | 2.630 | ok, 1 img → cut |
| 86 | 2026-12-28 23:53 | fal-ai/birefnet/v2 | вырезка портрета julian | 0.010 | 2.640 | ok, 1 img → cut |
| 87 | 2026-12-28 23:53 | fal-ai/birefnet/v2 | вырезка портрета martha | 0.010 | 2.650 | ok, 1 img → cut |
| 88 | 2026-12-28 23:54 | fal-ai/flux-pro/kontext | портрет cord | 0.040 | 2.690 | ok, 1 img → gen |
| 89 | 2026-12-28 23:54 | fal-ai/birefnet/v2 | вырезка портрета cord | 0.010 | 2.700 | ok, 1 img → cut |
| 90 | 2026-12-29 00:02 | fal-ai/flux-pro/kontext/text-to-image | эталон: инспектор | 0.040 | 2.740 | ok, 1 img → hald_ref |
| 91 | 2026-12-29 00:02 | fal-ai/flux-pro/kontext | портрет clara | 0.040 | 2.780 | ok, 1 img → gen |
| 92 | 2026-12-29 00:02 | fal-ai/flux-pro/kontext | портрет hald | 0.040 | 2.820 | ok, 1 img → gen |
| 93 | 2026-12-29 00:02 | fal-ai/flux-pro/kontext | портрет tarn | 0.040 | 2.860 | ok, 1 img → gen |
| 94 | 2026-12-29 00:02 | fal-ai/birefnet/v2 | вырезка портрета clara | 0.010 | 2.870 | ok, 1 img → cut |
| 95 | 2026-12-29 00:02 | fal-ai/birefnet/v2 | вырезка портрета hald | 0.010 | 2.880 | ok, 1 img → cut |
| 96 | 2026-12-29 00:02 | fal-ai/birefnet/v2 | вырезка портрета tarn | 0.010 | 2.890 | ok, 1 img → cut |
| 97 | 2026-12-29 00:03 | fal-ai/flux-pro/kontext | хозяин: очки-лупы на лоб | 0.040 | 2.930 | ok, 1 img → gl |
| 98 | 2026-12-29 00:03 | fal-ai/flux-pro/kontext | хозяин: очки-лупы на лоб | 0.040 | 2.970 | ok, 1 img → gl |
| 99 | 2026-12-29 00:03 | fal-ai/birefnet/v2 | вырезка tarn_quiet@VP-QUIET-1 | 0.010 | 2.980 | ok, 1 img → cut0 |
| 100 | 2026-12-29 00:03 | fal-ai/birefnet/v2 | вырезка портрета tarn | 0.010 | 2.990 | ok, 1 img → cut |
| 101 | 2026-12-29 00:15 | fal-ai/flux-pro/kontext/multi | поза tarn_quiet@VP-QUIET-1 | 0.040 | 3.030 | ok, 1 img → gen |
| 102 | 2026-12-29 00:15 | fal-ai/birefnet/v2 | вырезка tarn_quiet@VP-QUIET-1 | 0.010 | 3.040 | ok, 1 img → cut0 |
| 103 | 2026-12-29 00:17 | fal-ai/flux-pro/kontext | Ида в лабиринте: ладонь на броши (в полный рост) | 0.040 | 3.080 | ok, 1 img → maze4 |
| 104 | 2026-12-29 00:18 | fal-ai/birefnet/v2 | вырезка ida_maze@VP-MAZE-C | 0.010 | 3.090 | ok, 1 img → cut0 |
| 105 | 2026-12-29 02:47 | fal-ai/flux-pro/kontext/multi | поза martha_gal@VP-GAL-1 | 0.040 | 3.130 | ok, 1 img → gen |
| 106 | 2026-12-29 02:47 | fal-ai/flux-pro/kontext/multi | поза martha_corr@VP-CORR-1 | 0.040 | 3.170 | ok, 1 img → gen |
| 107 | 2026-12-29 02:47 | fal-ai/flux-pro/kontext/multi | поза martha_gal_bell@VP-GAL-1 | 0.040 | 3.210 | ok, 1 img → gen |
| 108 | 2026-12-29 02:47 | fal-ai/flux-pro/kontext/multi | поза martha_hall_keys@VP-HALL-1 | 0.040 | 3.250 | ok, 1 img → gen |
| 109 | 2026-12-29 02:47 | fal-ai/flux-pro/kontext/multi | поза martha_ida@VP-IDA-1 | 0.040 | 3.290 | ok, 1 img → gen |
| 110 | 2026-12-29 02:47 | fal-ai/flux-pro/kontext/multi | поза martha_hall@VP-HALL-1 | 0.040 | 3.330 | ok, 1 img → gen |
| 111 | 2026-12-29 02:47 | fal-ai/birefnet/v2 | вырезка martha_gal@VP-GAL-1 | 0.010 | 3.340 | ok, 1 img → cut0 |
| 112 | 2026-12-29 02:47 | fal-ai/birefnet/v2 | вырезка martha_hall_keys@VP-HALL-1 | 0.010 | 3.350 | ok, 1 img → cut0 |
| 113 | 2026-12-29 02:47 | fal-ai/birefnet/v2 | вырезка martha_corr@VP-CORR-1 | 0.010 | 3.360 | ok, 1 img → cut0 |
| 114 | 2026-12-29 02:47 | fal-ai/birefnet/v2 | вырезка martha_ida@VP-IDA-1 | 0.010 | 3.370 | ok, 1 img → cut0 |
| 115 | 2026-12-29 02:47 | fal-ai/birefnet/v2 | вырезка martha_hall@VP-HALL-1 | 0.010 | 3.380 | ok, 1 img → cut0 |
| 116 | 2026-12-29 02:47 | fal-ai/birefnet/v2 | вырезка martha_gal_bell@VP-GAL-1 | 0.010 | 3.390 | ok, 1 img → cut0 |
| 117 | 2026-12-29 02:50 | fal-ai/flux-pro/kontext | портрет julian: эмоция upset | 0.040 | 3.430 | ok, 1 img → gen |
| 118 | 2026-12-29 02:50 | fal-ai/flux-pro/kontext | портрет cord: эмоция guarded | 0.040 | 3.470 | ok, 1 img → gen |
| 119 | 2026-12-29 02:50 | fal-ai/flux-pro/kontext | портрет felix: эмоция guarded | 0.040 | 3.510 | ok, 1 img → gen |
| 120 | 2026-12-29 02:50 | fal-ai/flux-pro/kontext | портрет martha: эмоция upset | 0.040 | 3.550 | ok, 1 img → gen |
| 121 | 2026-12-29 02:50 | fal-ai/birefnet/v2 | вырезка портрета veronica_upset | 0.010 | 3.560 | ok, 1 img → cut |
| 122 | 2026-12-29 02:50 | fal-ai/birefnet/v2 | вырезка портрета felix_guarded | 0.010 | 3.570 | ok, 1 img → cut |
| 123 | 2026-12-29 02:50 | fal-ai/birefnet/v2 | вырезка портрета martha_upset | 0.010 | 3.580 | ok, 1 img → cut |
| 124 | 2026-12-29 02:50 | fal-ai/birefnet/v2 | вырезка портрета ida_sad | 0.010 | 3.590 | ok, 1 img → cut |
| 125 | 2026-12-29 02:50 | fal-ai/birefnet/v2 | вырезка портрета cord_guarded | 0.010 | 3.600 | ok, 1 img → cut |
| 126 | 2026-12-29 02:50 | fal-ai/birefnet/v2 | вырезка портрета julian_upset | 0.010 | 3.610 | ok, 1 img → cut |
| 127 | 2026-12-29 02:50 | fal-ai/flux-pro/kontext | портрет felix: эмоция guarded | 0.040 | 3.650 | ok, 1 img → gen |
| 128 | 2026-12-29 02:51 | fal-ai/birefnet/v2 | вырезка портрета felix_guarded | 0.010 | 3.660 | ok, 1 img → cut |
| 129 | 2026-12-29 02:51 | fal-ai/flux-pro/kontext | портрет julian: эмоция upset | 0.040 | 3.700 | ok, 1 img → gen |
| 130 | 2026-12-29 02:51 | fal-ai/birefnet/v2 | вырезка портрета julian_upset | 0.010 | 3.710 | ok, 1 img → cut |
| 131 | 2026-12-29 02:51 | fal-ai/flux-pro/kontext | портрет veronica: эмоция upset | 0.040 | 3.750 | ok, 1 img → gen |
| 132 | 2026-12-29 02:51 | fal-ai/birefnet/v2 | вырезка портрета veronica_upset | 0.010 | 3.760 | ok, 1 img → cut |

Итого: $0.60 из $5.

## Способ (одно лицо от позы к позе)

1. **Эталон**: `flux-pro/kontext/text-to-image` — лист «4 вида» (анфас, 3/4, профиль, спина) по описанию из ТЗ, без
   имён в промпте. Отбор глазами по приметам ТЗ.
2. **Поза**: `flux-pro/kontext/multi` — две картинки: эталон (лицо, одежда) + кадр каркаса этой позы
   (`masks/<sprite>.raw.png` на сером, 832×1248) — «перерисуй манекен как человека с первой картинки, та же поза,
   размер, контур». Лицо держит эталон; позу и ракурс — каркас. Для следующих поз тот же эталон: лицо не плывёт.
   Если позы пойдут массово и лицо всё же поплывёт — следующий шаг: LoRA по 8–10 кадрам эталона (`flux-lora-fast-training`).
3. **Правка детали**: `flux-pro/kontext` одной фразой (ключи выше, у пояса).
4. **Вырезка**: `birefnet/v2`; для доктора кресло и саквояж она сочла фоном → маска `grabCut` по серому фону
   поверх неё (`chars/cord_cut.png`).
5. **Ручная доводка** того, что генератор портит (ТЗ, риск 2):
   - ключи Марты — связка из трёх ключей на кольце у пояса, над краем стола (`chars/keys_martha.py`);
   - пенсне доктора на ленте (генератор либо делал очки с дужками, либо убирал их) — `pilot_install.py --pincenez`.
6. **В игру**: `chars/pilot_install.py <sprite> <cut>` вписывает фигуру в рамку каркаса (та же высота ног, по центру
   фигуры каркаса), кладёт её в `masks/<sprite>.raw/.occ/.S.png` (каркас сохранён как `masks/<sprite>.blockout.*`,
   это «заготовка» и путь назад). Свет, цвет, тень у ног, зерно и мягкость — `sprite_match.py people`
   (сами фигуры нарисованы при ровном свете, без теней).
7. **Перекрытие росписью**: Марта стоит за столом росписи — край скатерти прописан в `VP-KIT-1_occluders.json` (hide).

## Пилот 28.12

- **Марта (martha_kit@VP-KIT-1)**: седой пучок, румянец, тёмно-синее платье, кремовый фартук, серая шаль, ключи у пояса.
  Фигура вписана по ширине кадра (145 px) — на ~10 % ниже каркаса. Карандаш в пучке на эталоне есть, в позе мелко.
- **Доктор (cord_liv@VP-LIV-1)**: сидит в кожаном кресле-«ушах» (в росписи гостиной кресла на этом месте нет — оно часть
  спрайта, как в каркасе), саквояж у кресла, лысина, седые бакенбарды с усами, пенсне на ленте, часы на цепочке.
  Кресло в тон кожаного дивана росписи; вписан по ширине (300 px) — фигура с креслом на ~15 % ниже каркаса.
- Листы: `art_src/painted/chars/ref_sheet_{martha,cord}.jpg` (эталон + фигура + деталь + силуэт 64 px),
  `before_after_{martha,cord}.jpg` (каркас / новая фигура на панораме, примерный срез).
- Не сделано: эталон анфас/профиль на одной фигуре из одной генерации немного расходится с лицом позы
  (поза — по эталону, но не копия); остальные 27 спрайтов — после решения владельца.

## Раунд 2 (28.12, после одобрения стиля)

Конвейер: `chars/pose.py` (кадр каркаса → Kontext multi с эталоном → BiRefNet, для мебели в спрайте + grabCut) →
`chars/place.sh` (`pilot_install.py` + `sprite_match.py people --only`; его побочные правки people_sprites.yaml и
sprite_base.json откатываются) → `chars/ba.py` (лист «заготовка / новая фигура») и `chars/refsheet.py` (эталонный лист).
- Фигуры вписываются **по высоте фигуры каркаса** (замечание директора: были на 10–15 % меньше); что шире кадра —
  обрезается по краям. Доктору саквояж придвинут к креслу (`--move`), чтобы не срезался.
- Марта на кухне светлее и теплее: её фигура идёт через «relit» (`--relit 0.67`, тёплый свет люстры), sprite_match
  лишь подправляет яркость (было: притемнение 0.50 по полу под столом).
- Спрайты зоны 1 имели «relit» от IC-Light (раскраска фигуры каркаса) — он отложен как `masks/<sprite>.blockout.relit.png`,
  иначе sprite_match красил бы новую фигуру старыми цветами.
- Спрайты без кадра рендера (сцены каркаса рисуют их сразу в assets/people: `veronica_liv`, `ver_boud` …) — кадром
  служит сам спрайт каркаса; их строки `!…` в protected.txt сняты, новые — внесены.

### Вероника — 6 спрайтов
Эталон «день» (костюм графит, блуза с бантом, жемчуг) — генерация + правка (волна волос до подбородка, жемчуг);
«вечер» — правка того же листа (тёмно-сливовое платье, тот же жемчуг): одно лицо. Позы: фонтан ×2, холл у лестницы,
холл у телефона, гостиная (сидит в кресле — кресло часть спрайта, как в каркасе), будуар у двери.
Ручка в пальцах видна на фонтане и у телефона; у лестницы — мелко. Под фигурой в будуаре тёмный круг — он в самой
росписи будуара (на месте конуса каркаса), не в спрайте.

### Феликс (5 спрайтов) — 28.12
Эталон: `chars/felix_ref_gen.png` (4 вида: серый костюм-тройка в полоску, круглые очки, тонкие усы, платок в руке,
руки чистые). Позы: фонтан ×2 и коридор — стоит, платок в левой руке (руки опущены, а не «перед собой», как в брифе:
так ближе к каркасу и платок читается); кабинет ×2 — сидит на стуле, бумаги на коленях. В STUDY-2 он сидит за
кроватью: новый ключ `pilot_install.py --hide-from-row 282` прячет всё ниже края кровати по всей ширине (новая фигура
шире каркаса, его маска окклюзии её не закрывала). Зональный relit фонтана отложен (`*.blockout.relit.png`).
Вырезка мебели (`pose.py --furniture`) теперь не берёт бледный пол/стену, которые генератор рисует под стулом.
Листы: `chars/ref_sheet_felix.jpg`, `chars/before_after_felix.jpg`.

### Юлиан (2 спрайта) — 28.12
Эталон `chars/julian_ref_gen.png` (4 вида; бабочка развязана правкой Kontext). Обе позы — стоит, колода в руках.
По брифу в галерее он **сидит** на скамье, но каркас `julian_gal` — стоящая фигура: подгонка по высоте каркаса
сделала бы сидящего великаном, поэтому оставлен стоящим (сидячую позу — с новым каркасом, когда его поправят).
В бильярдной без кия (колода в руке). Листы: `chars/ref_sheet_julian.jpg`, `chars/before_after_julian.jpg`.

### Ида (4 спрайта) — 28.12
Эталон `chars/ida_ref_gen.png`: охристый кардиган, брошь «маятник в квадрате», карандаш за ухом. Библиотека — сидит
за столом с каталогом (стол — часть спрайта, как в каркасе); своя комната — сидит на стуле, отвернувшись к столу;
порог гостевой — фонарь в руке; лабиринт — ладонь на груди, астры. В лабиринте генератор дважды оставлял брошь видной
рядом с ладонью — брошь закрашена вручную вязкой кардигана. Для каркасов без исходника (`ida_maze`,
`ida_door_lantern`) мягкое свечение каркаса больше не переносится — `pilot_install.py` берёт только тень у ног
(нижние 10% фигуры). Листы: `chars/ref_sheet_ida.jpg`, `chars/before_after_ida.jpg`.

### Тарн (1 спрайт) — 28.12
Эталон `chars/tarn_ref_gen.png`; в позе очки-лупа сдвинута на лоб (правка Kontext), плед, перстень на правой руке.
Сидящая фигура в пледе шире каркаса (369 px против 244): холст спрайта расширен до 384 px (по 70 px с боков в
`masks/tarn_quiet@VP-QUIET-1.blockout.*`), в `data/world/people_sprites.yaml` у `tarn_quiet` — только `width_deg`
19.92 → 31.35 и `px` 244 → 384 (центр yaw/pitch, высота и якорь прежние). Сова на перстне при размере спрайта не
читается (перстень ~8 px) — нужна крупная вставка, если он станет уликой. Листы: `chars/ref_sheet_tarn.jpg`,
`chars/before_after_tarn.jpg`.

### Портреты диалога (бриф 2.9) — 28.12
`chars/portrait.py REF NAME "PERSON" ["EXPRESSION"] [CROP]`: Kontext по эталону персонажа → по пояс, 3/4, тёмный
тёплый фон → BiRefNet → 832×1040 RGBA, как прежние портреты. В игру поставлены: martha, veronica, felix (заменили
старые — у тех другая одежда, не как у новых фигур), julian, ida, cord (новые). Клара оставлена прежней (лицо выбрано
владельцем, решение 39); новый вариант — `chars/portrait_clara.png`. Тарн и Хальд нарисованы
(`chars/portrait_tarn.png`, `chars/portrait_hald.png`), но в `speakers.yaml` у них `portrait: null` (Хальд — рамка
звонка) — включать их директору. Эмоции (+1 на персонажа) не рисовались. Лист: `chars/before_after_portraits.jpg`.

## Раунд 3 (29.12): остальные позы Марты, эмоции портретов

### Марта (6 спрайтов)
Из того же эталона (`chars/martha_ref_gen.png`): холл с ключами (ведро и связка), галерея у двери Иды (связка),
комната Иды (тряпка), галерея с колокольчиком, холл (руки перед фартуком), коридор. Связки ключей нарисованы
вручную `keys_martha.py CUT OUT X Y` (генератор даёт мелкое кольцо). В галерее «Т»-образный вырез поперёк фигуры —
окклюзия каркаса (резной край дивана на росписи перед ней), сохранена как была. Все шесть в protected.txt, пометок
каркаса («!») у людей больше нет. Лист: `chars/before_after_martha_r3.jpg`.

### Вторая эмоция портретов (бриф 2.9)
Игра ищет `assets/portraits/<портрет>_<эмоция>.png`, иначе берёт основной. Эмоции выбраны по брифу и по тому, что
реплики реально используют (подсчёт по `data/lines`): Марта `upset` (21 реплика), Вероника `upset` — усталость
(4), Феликс `guarded` (5; основной `smile` — полуулыбка), Юлиан `upset` — испуг (12), Ида `sad` — признание (15;
основной `guarded`), Корд `guarded` (6). Тарн и Хальд — `portrait: null`, Клара — без изменений (решение владельца).
`chars/emo.sh NAME EMO "EXPRESSION" CROP`: правка выражения Kontext на той же картине → BiRefNet → та же раскладка.
Первые варианты Феликса (пропали усы), Юлиана (карикатурный крик) и Вероники (постарела) переделаны мягче.
Две правки (Вероника, Ида, по $0.04) прошли, но строки журнала не записались (одновременная запись) — в итоге
учтены. Лист: `chars/before_after_portraits_emotions.jpg` (сверху основной, снизу эмоция).
«Феликс в приоткрытой двери» не делался: в игре сцена FELIXDOOR — голос за закрытой дверью (кадр двери
`cu_corr_felixdoor` вместо портрета), такого спрайта в данных нет.

### Правка листа Марты (29.12, после замечаний директора)
- **Галерея (у двери Иды и с колокольчиком):** Т-образный вырез был окклюзией каркаса — Марта стояла за резным
  краем дивана. Она переставлена на шаг вперёд и вправо, на свободный пол между диваном и столиком:
  `art_src/painted/VP-GAL-1_sprite_place.json` (dyaw ≈ +5.6°, dpitch −1.7°, scale 1.24 — ближе к камере),
  окклюзия каркаса снята (`VP-GAL-1_occluders.json`, ignore_blockout). В `people_sprites.yaml` и
  `masks/sprite_base.json` — только эти две фигуры; якоря нажатия `NPC-GAL-MARTHA(-BELL)` в `pano_anchors.yaml`
  перенесены туда же (162.1 / −9.5, 23.7°). Логики, привязанной к точному месту, нет (только нажатие на фигуру).
- **Комната Иды:** «прозрачные» ноги — три причины. (1) В росписи `pan_ida_1_day` на полу был призрак каркаса
  (полупрозрачная полоса и пятно у её ног) — закрыт досками пола с того же места ниже, свет подогнан по
  окружению. (2) Холст спрайта кончался ровно на подошвах — тень у ног обрезалась прямой кромкой (тот самый
  «прямоугольник»): холст продлён на 14 px вниз (`height_deg` 21.65 → 22.23, `pitch` −9.37 → −9.66, `px` 519 → 533;
  ноги на том же месте). (3) Мягкий край конуса каркаса больше не переносится как тень (`pilot_install.py --no-shadow`),
  `sprite_match.py` не менялся (он — источник штампа `render_people.sh --if-stale`). fal не тратился.
Лист: `chars/before_after_martha_r3b.jpg`.

## Раунд «вставлена, а не стоит» (29.12, замечание владельца)
`chars/settle/settle.py` — скриптом, без fal, все расписанные фигуры, кроме Клары (29 спрайтов): направление и цвет
света — по яркости росписи вокруг фигуры (свет всегда сверху); подсветка края со стороны лампы, дальняя сторона
темнее; уровни чёрного/белого — к росписи (мягко, лицо не гасится); лёгкий оттенок сцены без смены цвета; мягкость
0.6 px и зерно росписи; контур смягчён ~1 px; мягкая падающая тень на полу от света, у краёв холста гаснет.
Масштаб: Марта в галерее — голова чуть ниже бра (~1,7 м), ноги за подлокотником дивана; в комнате Иды — бедро выше
стола. Оставлены. Листы: `chars/before_after_people_settle.jpg` (галерея и комната Иды первыми),
`chars/before_after_martha_gal_ida_wide.jpg` (в сцене).

## Марта в галерее — масштаб по замеру (29.12, r5)
Глаз камеры в блокауте 1,55 м (`blockout.gd` EYE). Ступни Марты на −22,0° → до них 1,55 / tg 22,0° = 3,84 м.
Было: макушка −3,6° → рост 1,31 м (мала). Для 1,60 м макушка должна быть на +0,75° → ×1,24 (ступни на месте):
martha_gal 10,94×22,82°, pitch −10,63; martha_gal_bell 10,21×22,88°, pitch −10,54; якоря pitch −10,6, size 27,5.
Мебель тем же способом (на глаз по сетке): верх резного подлокотника дивана ≈ −9,5° при основании ≈ −24° →
≈ 0,95 м (высоковат для подлокотника, ~0,65–0,8 обычно, но для резного завитка терпимо); столик ближе к камере,
его основание вне кадра — высоту точно не измерить. Лист `chars/before_after_martha_gal_r5.jpg` (слева r4, справа r5).
