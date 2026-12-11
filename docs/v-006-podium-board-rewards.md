# V-006 · Подіум чемпіонів тижня і підказка нагород на дошці — для J

11.12.2026, Агент V. Продовження V-005 (вікно «Підсумки тижня»). Скріни: `docs/img/v006-podium.jpg`, `docs/img/v006-board-rewards.jpg`.

## Що вже зроблено в лобі (place MustDie, Edit, не опубліковано — Женя зберігає/публікує)
1. **Дошки поміняно місцями:** `LeaderboardWeekly` тепер x = -34 (ближче до магазинів), `LeaderboardAllTime` x = -58. Щоб тижнева дошка стояла поруч із подіумом. Атрибути/BoardId не змінювались.
2. **Модель `Workspace.Lobby.Leaderboards.WeeklyPodium`** (не пекедж), між тижневою дошкою і Merchant, центр (-14, 0, 68), фронт до -Z (як усі префаби):
   - `Base` (PrimaryPart), атрибут `BoardId = "LeaderboardWeekly"`;
   - `Place1` / `Place2` / `Place3`: `Pedestal`, `Cap` (золото / срібло / бронза), `Plate` з SurfaceGui-цифрою, `Avatar` (R15-манекен-«статуя» сірого кольору, заглушка), `Tag` з BillboardGui (TextLabel 1 = ім'я, TextLabel 2 = скор);
   - `Banner` з SurfaceGui «LAST WEEK'S CHAMPIONS», стовпи, дах.
   - Порядок для глядача: 2 | 1 | 3.

## Подіум — логіка (J)
- Сервер лобі: топ-3 **минулого** тижня з `LB_LeaderboardWeekly_W<prev>` (той самий читач, що в `LobbyWeeklyRewards.loadRanks`, — використай його кеш; глибина 3 вже покривається).
- Для кожного місця: `Players:GetHumanoidDescriptionFromUserId(userId)` → `Players:CreateHumanoidModelFromDescription(desc, R15)` (у `pcall`), `ScaleTo(1.4)`, усі частини Anchored, `DisplayDistanceType = None`, поставити ногами на `Cap` (як заглушку: `PivotTo` на верх Cap, обличчям до -Z), стару `Avatar` замінити.
- Ім'я: `Players:GetNameFromUserIdAsync` / DisplayName через `UserService:GetUserInfosByUserIdsAsync` (pcall); скор — із розділювачем тисяч.
- Немає гравця на місці (мало учасників) → `Avatar` прибрати, на Tag «—», п'єдестал лишається.
- Оновлення: при старті сервера і раз на годину (тиждень змінюється в пн 00:00 UTC). Модель серверна → реплікується всім, клієнтського коду не треба.
- Можна (не обов'язково): простий idle-анімаційний трек або поза «перемога» (Animator у Humanoid); без анімації теж ок.
- Тексти: `lobby.podium.title` (банер). Банер локалізувати на клієнті (SurfaceGui з Loc) або лишити англ. на сервері — як у інших підписах лобі.

## Підказка нагород на тижневій дошці (пакет Leaderboard, J у Packages)
Тільки для дошки з `period = Weekly`. Знизу `Root` (канвас 600×800) смуга, ряди дошки зменшити: `Rows.Size = UDim2.new(1, 0, 1, -94 - 124)` (10 рядів × 57 = 570 ≤ 582 — влазить).
- `RewardStrip`: AnchorPoint (0.5, 1), Position (0.5, 0, 1, -12), Size (1, -32, 0, 112), фон `#222634`, UICorner 10, UIStroke 2 px `#FFC846` (Transparency 0.3).
- Рядок 1 (y 6, висота 44, по центру, UIListLayout горизонтально): 3 іконки бустерів 44×44 (econ, wisps, team; ті самі, що в Крамниці, з `MonClient.icon`), далі текст `lobby.leaderboard.rewards` (GothamSSm Heavy, 32, `#FFC846`).
- Рядок 2 (y 56, висота 46): 3 чипи по ~168 px, gap 8, фон `#181A22`, UICorner 8, UIStroke 2 px: топ-10 — золото `#FFC846`, інші — бірюза `#3FC6C0`. Текст RichText: `lobby.leaderboard.tier` біла + ` ×N` кольором обвідки, Heavy 30.
- Рівні й кількості **з конфігу** `monetization.leaderboard_rewards.tiers` (top, і amount бустера; якщо в рівні різні кількості — показувати мінімальну або перший grant). Якщо секції нема — смугу не показувати й рядам повернути повний розмір.
- Таймер у шапці вже є, не дублюємо.

## Помічено (не блокує)
- Рядки дошки дрібні: ім'я в рядку ледь читається з 15 studs. Варто збільшити `NameLabel`/`ScoreLabel` TextSize (≈ +30%) — окреме завдання, якщо Женя погодить.
- Назва «Coins» над Merchant — BillboardGui з фіксованим розміром у пікселях, здалеку накладається на банер подіуму. Якщо заважатиме — дати йому `MaxDistance` ≈ 60.

## Локалізація
+3 ключі в [MD]Localization (435 рядків): `lobby.leaderboard.rewards`, `lobby.leaderboard.tier`, `lobby.podium.title`. `LocFallback.lua` оновлено — вставити в `Core.Shared.LocFallback` разом з V-005.
