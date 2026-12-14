# V-009 · Календар: віхи 6 / 15 / 30 — набір бустерів + монети однією плашкою — для J

14.12.2026, Агент V, запит E (бриф монетизації §7), погоджено Женею: **варіант B «скриня»**. Макет: полотно «MustDie — макети монетизації», артборд **§3.7 Календар: віхи**.

## Іконка
`assets/icons/MD_Icon_Booster_Set.png` (512×512, SVG і генератор у `assets/icons_src/make_icons_mon.py`). Три жетони бустерів (рожевий / фіолетовий / золотий обідок); читається до 18 px. Кількість у картинку не вшита — її малює UI. Завантажити в Roblox (Decal/Image) і підставити asset id — J. Для Dashboard не потрібна (не продукт).

## Над віхою (`LobbyClient`, `DailyClient.setDecorator`, гілка `kind ~= "card"`)
Замість трьох іконок по 18 px — **одна плашка** по центру над віхою (там, де зараз `BoosterBadge`):
- фон `#101114`, `UICorner` 18 (пігулка), padding 3 / 10 / 3 / 6;
- зліва іконка монети 24 px + число софту віхи з `daily_rewards.milestones[].reward.amount` (з розділювачем тисяч, BuilderSans Bold 14, білий);
- gap 4, далі `MD_Icon_Booster_Set` 30 px + `×N` (N = amount бустерів віхи з `calendar_boosters.milestones`, BuilderSans Heavy 14, `#FFD84A`);
- якщо в віхи немає бустерів — лише монета з числом; якщо немає софту — лише набір;
- висота плашки ≈ 36, на телефоні не менше 30 (як у решти вікна після `autoScale`).
Звичайні дні 2 / 4 / 6 — без змін (одна іконка бустера в куті картки).

## Підказка (тап на віху, наведення на ПК)
Темна плашка `#101114`, радіус 10, padding 12/14, BuilderSans 16:
1. `lobby.daily.milestone` {n = days} — жирним;
2. `lobby.daily.coins` {n = софт};
3. `lobby.daily.boosters_each` {n = N, list = назви `mon.booster.econ`, `mon.booster.wisps`, `mon.booster.team` через «, »}.
Закривається тапом поза нею. На геймпаді — по фокусу на віху.

## Екран нагороди після отримання віхи
Зараз `MonGift` → окремий `RewardPopupClient.show` на кожен тип бустера (3 вікна поспіль). Якщо всі три типи з однаковою кількістю — **одне вікно**: іконка `MD_Icon_Booster_Set`, заголовок `mon.gift.boosters_each` {n}. Порядок як був: спершу картка дня (монети), потім віха. Інакше (різні кількості) — старий шлях.

## Локалізація
+3 ключі в [MD]Localization (441 рядок): `lobby.daily.milestone`, `lobby.daily.boosters_each`, `mon.gift.boosters_each`. **J** вставляє оновлений `localization/LocFallback.lua` у `Core.Shared.LocFallback` і публікує Core.
