---
name: owlight-build
description: Build, test and screenshot the Owlight Godot game correctly — data_build, unit/smoke tests, APK export, zone screenshots, one Godot run at a time. Use before running any test, build, render or Godot command in this repo.
---

# Сборка и проверка Owlight

Всё запускать из корня репозитория. Godot 4.7.2 (`godot` в PATH), xvfb для оконных прогонов.

## Быстрые проверки (без Godot)
- Данные: `python3 game/tools/data_build.py` — должен закончиться `wrote game/content/game_data.json`, без `error`. Предупреждения читать и передавать владельцу темы (левел-дизайнер, звук, А/Б).
- Тексты зоны из spec: `python3 game/tools/sync_lines_from_spec.py --dry-run`, затем без `--dry-run`.
- Контраст панорам/крупных планов: `python3 game/tools/contrast_check.py`.

## Полные тесты
`bash game/tools/run_tests.sh` → ожидаемо `ALL TESTS PASSED` (data, import, unit, smoke, smoke2).
Новый тест-файл подключать в `TEST_FILES` в `game/tests/run_tests.gd`.

## APK
`bash game/tools/build_apk.sh` (рендеры если устарели → данные → тесты → экспорт → подпись v2/v3).
Результат: `builds/owlight-slice01-debug.apk`. Для владельца копировать в `builds/owlight-zoneN-vXY.apk`
и проверять время файла — APK должен быть новее последних правок.
Флаги: `--skip-tests` (только если тесты только что прошли на этом же дереве), `--force-art`, `--armv7`.

## Скриншоты
- Зона 1: `xvfb-run -a flock /tmp/owlight-godot.lock godot --path game --rendering-driver opengl3 -s res://tests/smoke_ui.gd -- --shots=/abs/dir`
- Зона 2: то же с `res://tests/smoke_zone2.gd`. Общая папка: `builds/zone2-shots/`.
- Смотреть снимки через Read (изображения). Скриншоты для себя — масштаб 1.

## Правила
- **Один прогон Godot за раз.** Скрипты ждут `/tmp/owlight-godot.lock`; ручные запуски — через `flock /tmp/owlight-godot.lock …`. Параллельные прогоны портят `user://save_slot1.json` и дают ложные падения.
- **Блокировка выдаётся не по очереди.** При нескольких агентах один прогон ждёт её 15–80 мин, полный `run_tests.sh` — до 2 ч. Объединяй уровни в один запуск (`--levels=easy,hard`), полный `run_tests.sh` — один раз перед пушем, между ним — точечные прогоны.
- Если прогон упал — прочитать лог, найти причину; не отключать тесты и проверки.
- Не коммитить `builds/`, APK, keystore.
