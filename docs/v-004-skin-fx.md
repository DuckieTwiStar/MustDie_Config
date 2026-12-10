# V-004 · Ефекти косметики: «Золотий слід» і «Райдужне влучання» (10.12.2026, Агент V)

Модуль: `assets/fx/SkinFx.lua`. Копія в Studio: місце **MustDie - Packages** → `ReplicatedStorage._V_SkinFx.SkinFx` (поза пакетами, пакети не змінено).
Місце для J: **`TowerDefense.Client.SkinFx`** (поруч `FxPool`, `Quality`; модуль робить `require(script.Parent.FxPool / Quality)`).

## Що робить
| SKU | Ефект | Кому видно |
|---|---|---|
| `fx_trail_gold` (VIP, атрибут `VIP` або `Skin_fx_trail_gold`) | трасер / дробини / Trail снаряда золоті (255,170,30 → 255,236,150) + 1–2 райдужні іскри вздовж пострілу (0.3 с) | усім; чужим 1 іскра, ліміт 4/с; на Low іскор нема |
| `fx_hit_first_blood` (стартовий набір, `Skin_fx_hit_first_blood`) | у точці влучання: біле ядро 0.12 с + кільце з 6 райдужних іскор (0.25 с), площина до камери; **замість** звичайного спалаху | усім; чужим і на Low 3 іскри; ліміт 14/с свої, 5/с чужі |

Без крові (рішення Жені), без Light/ParticleEmitter, лише пул `skinDot` у FxPool.

## API
- `SkinFx.has(shooterId, skinId) -> boolean`
- `SkinFx.tracerColor(shooterId, default: Color3) -> Color3`
- `SkinFx.trailColor(shooterId, default: ColorSequence) -> ColorSequence`
- `SkinFx.sparkle(from, to, shooterId)`
- `SkinFx.hit(pos, shooterId) -> boolean` — true: намальовано, звичайний спалах у точці не малювати.

## Що підключити в `TowerDefense.Client.PlayerController` (J)
1. `tracerFx(origin, target, shooterId, id)`: колір лінії `SkinFx.tracerColor(shooterId, <поточний>)`; після лінії `SkinFx.sparkle(origin, target, shooterId)`; спалах у target: `if not SkinFx.hit(target, shooterId) then <поточний спалах> end`.
2. `shotgunFx`: колір дробин `tracerColor`; іскра в точці кожної дробини → `SkinFx.hit` (ліміт частоти сам зріже кількість), `sparkle` один раз на залп (центральна дробина).
3. Снаряди (`shotStart` / `shotPart`, kinds arrow/bolt/pebble): **у події `TD_Fx` "shot" зараз немає shooterId** — додати на сервері (той, хто стріляв, `player.UserId`) і передати в `shotStart`. Тоді `trail.Color = SkinFx.trailColor(shooterId, trail.Color)`; у `shotEnd` у точці зупинки — `SkinFx.hit(pos, shooterId)`.
4. `beamFx` / `plasmaShotFx`: кінець променя/кулі → `SkinFx.hit`; колір не міняємо (у цих зброй свій стиль).
5. Кулаки / вуду (`curseFx`): поки без змін. Якщо Женя захоче — для вуду `SkinFx.hit` у точці прокляття.

## Перевірка
Кадр-превʼю в Play (Packages): ефекти читаються, не перекривають ворога. Фінальне налаштування яскравості — по скрінах із девайсу після інтеграції.
