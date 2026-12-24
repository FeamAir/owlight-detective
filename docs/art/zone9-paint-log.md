# Зона 9 — журнал росписи

План и оценка: `docs/art/zone9-paint-plan.md`. Запросы fal идут только через прокси `queue.fal.run` (ключ подставляет прокси).
В промптах нет названий игры, компании и персонажей. Каждый запрос, и неудачный, — строка таблицы своего раздела.
Цена в таблице — оценка до запроса (с запасом), в последнем столбце — `X-Fal-Billable-Units` из ответа.
Каждый художник пишет только в свой раздел.

## Художник 1: панорамы, кадры «Ночь 2», спрайты

(раздел художника 1)

## Художник 2: крупные планы, иконка, слои, слои по values (лимит $5)

### Траты

<!-- second artist fal rows -->
| # | Время (UTC) | Модель | Что | Шт. | $ | Итого $ | Итог |
|---|---|---|---|---|---|---|---|
| 1 | 12-24 03:49 | `fal-ai/flux-pro/kontext` | cu_nurs_chest: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.040 | ok → cu_nurs_chest_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 2 | 12-24 03:49 | `fal-ai/flux-pro/kontext` | cu_nurs_drawing: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.080 | ok → cu_nurs_drawing_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 3 | 12-24 03:49 | `fal-ai/flux-pro/kontext` | cu_nurs_train: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.120 | ok → cu_nurs_train_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 4 | 12-24 03:49 | `fal-ai/flux-pro/kontext` | cu_nurs_frieze: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.160 | ok → cu_nurs_frieze_k/ (1 файл.) [X-Fal-Billable-Units=1] |
| 5 | 12-24 03:51 | `fal-ai/flux-general/image-to-image` | cu_nurs_train: i2i+canny | 1 | 0.086 | 0.246 | ok → cu_nurs_train_i1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 6 | 12-24 03:51 | `fal-ai/flux-general/image-to-image` | cu_nurs_chest: i2i+canny | 1 | 0.086 | 0.332 | ok → cu_nurs_chest_i1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 7 | 12-24 03:52 | `fal-ai/flux-pro/kontext` | cu_nurs_train: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.372 | ok → cu_nurs_train_k2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 8 | 12-24 03:52 | `fal-ai/flux-pro/kontext` | cu_nurs_frieze: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.412 | ok → cu_nurs_frieze_k2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 9 | 12-24 03:52 | `fal-ai/flux-pro/kontext` | cu_nurs_chest: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.452 | ok → cu_nurs_chest_k2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 10 | 12-24 03:52 | `fal-ai/flux-pro/kontext` | cu_nurs_drawing: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.492 | ok → cu_nurs_drawing_k2/ (1 файл.) [X-Fal-Billable-Units=1] |
| 11 | 12-24 03:52 | `fal-ai/flux-general/image-to-image` | cu_nurs_train: i2i+canny 0.88 | 1 | 0.086 | 0.578 | ok → cu_nurs_train_i2/ (1 файл.) [X-Fal-Billable-Units=2] |
| 12 | 12-24 03:53 | `fal-ai/flux-pro/kontext` | cu_nurs_train: крупный план (Kontext по каркасу) | 1 | 0.040 | 0.618 | ok → cu_nurs_train_k3/ (1 файл.) [X-Fal-Billable-Units=1] |
| 13 | 12-24 03:53 | `fal-ai/flux-pro/kontext/multi` | cu_nurs_train: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.658 | ok → cu_nurs_train_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 14 | 12-24 03:53 | `fal-ai/flux-pro/kontext/multi` | cu_nurs_frieze: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.698 | ok → cu_nurs_frieze_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 15 | 12-24 03:53 | `fal-ai/flux-pro/kontext/multi` | cu_nurs_drawing: крупный план (Kontext multi, каркас + образец) | 1 | 0.040 | 0.738 | ok → cu_nurs_drawing_m1/ (1 файл.) [X-Fal-Billable-Units=1] |
| 16 | 12-24 03:56 | `fal-ai/flux-general/image-to-image` | cu_nurs_frieze: i2i over the procedural frieze | 1 | 0.086 | 0.824 | ok → frieze_i1/ (1 файл.) [X-Fal-Billable-Units=2] |
| 17 | 12-24 04:02 | `fal-ai/flux-pro/kontext` | cu_nurs_drawing: Kontext материалы, квадрат x0=440 | 1 | 0.040 | 0.864 | ok → cu_nurs_drawing_s1/ (1 файл.) [X-Fal-Billable-Units=1] |

### Пробы методов на крупных планах детской — 24.12 (ничего не установлено)

Каркасы детской плоские, почти без деталей. Модели на них ведут себя плохо:
- **Kontext по всему кадру (строки 1–4, 7–10, 12).** Камера уходит: модель отъезжает, ставит в кадр фонарь, переставляет поезд, из розы знаков делает часы с 12 точками. Ближе всех к каркасу сундук (k2), но и он снят ближе. Если подогнать его перспективой, ~45 % кадра остаётся пустым.
- **flux i2i + canny (строки 5–6, 11).** Геометрия держится, но при силе 0,7–0,88 картинка остаётся каркасной.
- **Kontext multi со ссылкой на сундук (строки 13–15).** Раскладка держится, но вид остаётся «CG», а цвета точек розы неверные.
- **Kontext на квадратном окне (строка 17).** Модель тоже отъезжает.
- **i2i поверх процедурной розы (строка 16).** Плоско, узор обоев пропал.

Вывод. Для этих картинок нужен метод художника 1 для панорам: квадратные виды Kontext «только материалы», подгонка обратно (масштаб, сдвиг и локальный поток) и низкие частоты основы (`z8/kview8.py`).
Для крупного плана его нужно переделать под один кадр. Это следующий шаг. Роза знаков (`frieze.py`) и рисунок мелками проще сделать процедурно, с точными цветами `signs.yaml`, но до стандарта владельца их ещё нужно довести.
Потрачено на пробы $0,86 из $5.
