#!/usr/bin/env python3
"""Іконки монетизації (V-001, Агент V, 10.12.2026). Той самий стиль і рендер, що в make_icons.py.
Запуск: python3 assets/icons_src/make_icons_mon.py   (потрібен playwright з chromium).
Усе важливе всередині кола r≈236 від центру: Roblox обрізає кути іконки продукту в промпті покупки."""
import os, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import make_icons as base
from make_icons import S, hl, OL, STEEL, STEEL_D, STEEL_L, BROWN, WOOD, ORANGE, RED, YELLOW, CYAN, BLUE, PURPLE, GREEN

GOLD, GOLD_D, GOLD_L = "#ffc93a", "#e8a21c", "#fff0a8"
PINK, PINK_D = "#ff8fb4", "#e8648f"
KHAKI, OLIVE, LEATHER, BRASS = "#d8c088", "#6e6a42", "#7a4a26", "#d9a441"
RAINBOW = ["#ff5a5a", "#ffa63a", "#ffd23f", "#5ed36a", "#4aa3ff", "#a35bff"]

NEW = {}

# ---------- спільні шматки ----------
def coin(cx, cy, r):
    sw = max(8, round(r * 0.16))
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}" {S(GOLD, sw)}/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r*0.66:.1f}" fill="{GOLD_D}"/>'
            f'<path d="M{cx} {cy - r*0.38:.1f} V{cy + r*0.38:.1f}" stroke="{GOLD_L}" stroke-width="{max(5, round(r*0.16))}" stroke-linecap="round"/>'
            f'<path d="M{cx - r*0.62:.1f} {cy - r*0.2:.1f} Q{cx - r*0.55:.1f} {cy - r*0.6:.1f} {cx - r*0.15:.1f} {cy - r*0.68:.1f}" fill="none" stroke="#ffffff" stroke-opacity="0.7" stroke-width="{max(4, round(r*0.12))}" stroke-linecap="round"/>')

def sparkle(cx, cy, r, fill="#ffffff"):
    k = r * 0.28
    return (f'<path d="M{cx} {cy-r} Q{cx+k} {cy-k} {cx+r} {cy} Q{cx+k} {cy+k} {cx} {cy+r} Q{cx-k} {cy+k} {cx-r} {cy} Q{cx-k} {cy-k} {cx} {cy-r} Z" '
            f'fill="{fill}" stroke="{OL}" stroke-width="{max(5, round(r*0.18))}" stroke-linejoin="round"/>')

def gem(cx, cy, r, fill):
    return (f'<path d="M{cx-r} {cy-r*0.3} L{cx-r*0.5} {cy-r} L{cx+r*0.5} {cy-r} L{cx+r} {cy-r*0.3} L{cx} {cy+r} Z" {S(fill, 10)}/>'
            f'<path d="M{cx-r*0.45} {cy-r*0.55} L{cx-r*0.1} {cy-r*0.55}" stroke="#ffffff" stroke-opacity="0.75" stroke-width="7" stroke-linecap="round"/>')

def rays(color=GOLD, n=12, r0=120, r1=250, op=0.35):
    import math
    out = []
    for i in range(n):
        a = i * 2 * math.pi / n
        b = a + math.pi / n * 0.55
        p = [(256 + r0*math.cos(a), 256 + r0*math.sin(a)), (256 + r1*math.cos(a), 256 + r1*math.sin(a)), (256 + r1*math.cos(b), 256 + r1*math.sin(b))]
        out.append(f'<path d="M{p[0][0]:.0f} {p[0][1]:.0f} L{p[1][0]:.0f} {p[1][1]:.0f} L{p[2][0]:.0f} {p[2][1]:.0f} Z" fill="{color}" opacity="{op}"/>')
    return "".join(out)

def chest(open_extra=""):
    # відкрита скриня: кришка позаду, купа монет, передня стінка
    return (f'<path d="M100 236 L124 96 Q256 60 388 96 L412 236 Z" {S(LEATHER)}/>'
            f'<path d="M150 230 L166 120 M362 230 L346 120" stroke="{STEEL_D}" stroke-width="16" stroke-linecap="round"/>'
            + open_extra +
            f'<rect x="84" y="226" width="344" height="206" rx="24" {S(WOOD)}/>'
            f'<rect x="84" y="226" width="344" height="50" rx="16" {S(BROWN)}/>'
            f'<rect x="138" y="226" width="34" height="206" {S(STEEL_D, 10)}/><rect x="340" y="226" width="34" height="206" {S(STEEL_D, 10)}/>'
            f'<rect x="222" y="262" width="68" height="76" rx="12" {S(GOLD, 12)}/><circle cx="256" cy="294" r="11" fill="{OL}"/><path d="M256 300 V322" stroke="{OL}" stroke-width="9" stroke-linecap="round"/>'
            + hl("M112 300 V404", 9))

# ---------- пакети софту S → XL ----------
NEW["MD_Icon_Soft_S"] = coin(190, 330, 92) + coin(322, 330, 92) + coin(256, 210, 92) + sparkle(392, 150, 34)

NEW["MD_Icon_Soft_M"] = (
    f'<path d="M206 196 L176 118 Q256 92 336 118 L306 196 Z" {S("#c99a5a")}/>'
    f'<path d="M160 206 Q96 300 112 386 Q128 456 256 456 Q384 456 400 386 Q416 300 352 206 Z" {S("#d8aa66")}/>'
    f'<rect x="178" y="184" width="156" height="34" rx="14" {S(RED, 12)}/>'
    + coin(256, 336, 66)
    + hl("M150 280 Q132 330 142 390", 10)
    + coin(130, 404, 44) + coin(384, 408, 44) + sparkle(392, 140, 30))

NEW["MD_Icon_Soft_L"] = chest(coin(176, 214, 52) + coin(256, 196, 58) + coin(336, 214, 52) + coin(216, 168, 44) + coin(298, 170, 44)) + sparkle(420, 120, 30)

NEW["MD_Icon_Soft_XL"] = (
    rays(GOLD, 14, 110, 236, 0.4)
    + f'<g transform="translate(256 268) scale(0.92) translate(-256 -256)">'
    + chest(coin(150, 214, 52) + coin(362, 214, 52) + coin(206, 186, 54) + coin(306, 186, 54) + coin(256, 150, 58)
            + coin(196, 124, 44) + coin(316, 126, 44) + gem(150, 160, 34, RED) + gem(368, 158, 34, CYAN))
    + '</g>'
    + coin(86, 420, 44) + coin(430, 412, 40) + gem(118, 470, 24, GREEN)
    + sparkle(96, 120, 30) + sparkle(420, 100, 34) + sparkle(452, 260, 22))

# ---------- набори й VIP ----------
# Рюкзак новачка: з нього визирає вміст набору (софт, бустери, ефект). Не подарунок: подарунок читається як «безкоштовно».
def _starter():
    BAG, BAG_D, FLAP = "#e8823a", "#c4622a", "#f2a052"
    return (
        # що визирає зверху: банка віспів, ріг, монети, райдужна зірка
        f'<g transform="translate(178 112) scale(0.34) translate(-256 -256)">{JAR}</g>'
        f'<g transform="translate(330 120) scale(0.36) rotate(-20 256 256) translate(-256 -256)">{HORN}</g>'
        + coin(250, 150, 44) + coin(300, 176, 36)
        + sparkle(406, 92, 40, YELLOW)
        # лямки ззаду
        + f'<path d="M150 210 Q110 300 132 400" fill="none" stroke="{OL}" stroke-width="34" stroke-linecap="round"/>'
        f'<path d="M150 210 Q110 300 132 400" fill="none" stroke="{BAG_D}" stroke-width="18" stroke-linecap="round"/>'
        # корпус
        f'<path d="M112 200 Q112 170 150 170 H362 Q400 170 400 200 V430 Q400 462 368 462 H144 Q112 462 112 430 Z" {S(BAG)}/>'
        # клапан
        f'<path d="M112 200 Q112 166 150 166 H362 Q400 166 400 200 V262 Q256 300 112 262 Z" {S(FLAP)}/>'
        f'<rect x="236" y="256" width="40" height="52" rx="8" {S(GOLD, 10)}/>'
        # передня кишеня з райдужною нашивкою
        f'<rect x="166" y="330" width="180" height="104" rx="22" {S(BAG_D)}/>'
        f'<path d="M210 392 A46 46 0 0 1 302 392" fill="none" stroke="#ff5a5a" stroke-width="10" stroke-linecap="round"/>'
        f'<path d="M222 392 A34 34 0 0 1 290 392" fill="none" stroke="#ffd23f" stroke-width="10" stroke-linecap="round"/>'
        f'<path d="M234 392 A22 22 0 0 1 278 392" fill="none" stroke="#4aa3ff" stroke-width="10" stroke-linecap="round"/>'
        + hl("M138 296 V420", 9))

NEW["MD_Icon_Offer_Explorer"] = (
    f'<g transform="rotate(-10 256 330)"><path d="M70 270 L442 270 L442 440 L70 440 Z" {S("#f1e2b8")}/>'
    f'<path d="M194 270 V440 M318 270 V440" stroke="#d6c48e" stroke-width="10"/>'
    f'<path d="M110 410 Q170 330 236 380 Q300 420 360 330" fill="none" stroke="{RED}" stroke-width="10" stroke-dasharray="18 16" stroke-linecap="round"/>'
    f'<path d="M352 300 L392 340 M392 300 L352 340" stroke="{RED}" stroke-width="16" stroke-linecap="round"/></g>'
    f'<ellipse cx="256" cy="226" rx="200" ry="50" {S("#c9ab6c")}/>'
    f'<path d="M120 224 Q120 70 256 70 Q392 70 392 224 Z" {S(KHAKI)}/>'
    f'<path d="M122 196 Q256 228 390 196 L392 224 Q256 256 120 224 Z" {S(LEATHER, 10)}/>'
    f'<circle cx="256" cy="66" r="16" {S(KHAKI, 10)}/>'
    + hl("M168 176 Q170 116 226 98", 10))

NEW["MD_Icon_Pass_VIP"] = (
    rays(GOLD, 12, 120, 230, 0.3)
    + f'<path d="M86 380 L66 150 L170 250 L256 106 L342 250 L446 150 L426 380 Z" {S(GOLD)}/>'
    f'<rect x="82" y="364" width="348" height="70" rx="18" {S(GOLD_D)}/>'
    f'<circle cx="66" cy="146" r="24" {S(GOLD, 10)}/><circle cx="256" cy="98" r="26" {S(GOLD, 10)}/><circle cx="446" cy="146" r="24" {S(GOLD, 10)}/>'
    + gem(256, 296, 46, RED) + gem(156, 310, 28, CYAN) + gem(356, 310, 28, CYAN)
    + f'<circle cx="150" cy="399" r="12" fill="{GOLD_L}"/><circle cx="256" cy="399" r="12" fill="{GOLD_L}"/><circle cx="362" cy="399" r="12" fill="{GOLD_L}"/>'
    + hl("M110 340 L98 200", 9) + sparkle(420, 70, 26))

# ---------- бустери ----------
PIG = (
    f'<path d="M150 360 L142 430 Q140 446 156 446 L186 446 Q200 446 200 430 L204 370 Z" {S(PINK_D)}/>'
    f'<path d="M312 370 L316 430 Q316 446 330 446 L360 446 Q376 446 372 430 L364 360 Z" {S(PINK_D)}/>'
    f'<path d="M150 200 L132 128 L210 170 Z" {S(PINK_D)}/>'
    f'<ellipse cx="262" cy="292" rx="186" ry="146" {S(PINK)}/>'
    f'<ellipse cx="96" cy="300" rx="42" ry="48" {S(PINK_D)}/><circle cx="84" cy="290" r="8" fill="{OL}"/><circle cx="100" cy="314" r="8" fill="{OL}"/>'
    f'<circle cx="164" cy="250" r="14" fill="{OL}"/>'
    f'<path d="M448 280 Q486 270 470 240 Q456 222 446 246" fill="none" stroke="{OL}" stroke-width="12" stroke-linecap="round"/>'
    f'<rect x="226" y="160" width="96" height="22" rx="11" fill="{OL}"/>'
    + hl("M200 196 Q250 168 320 176", 10))
NEW["MD_Icon_Booster_Econ"] = PIG + coin(274, 96, 62) + coin(378, 132, 44)

JAR = (
    f'<rect x="186" y="58" width="140" height="58" rx="14" {S(WOOD)}/>'
    f'<path d="M176 116 H336 V150 Q420 186 420 300 V400 Q420 456 360 456 H152 Q92 456 92 400 V300 Q92 186 176 150 Z" fill="#bfe6f7" fill-opacity="0.92" stroke="{OL}" stroke-width="14" stroke-linejoin="round"/>'
    f'<circle cx="190" cy="370" r="58" fill="{PURPLE}" opacity="0.35"/><circle cx="190" cy="370" r="42" {S(PURPLE, 10)}/><circle cx="182" cy="360" r="16" fill="#e4ccff"/>'
    f'<circle cx="320" cy="376" r="54" fill="{PURPLE}" opacity="0.35"/><circle cx="320" cy="376" r="38" {S(PURPLE, 10)}/><circle cx="312" cy="366" r="14" fill="#e4ccff"/>'
    f'<circle cx="256" cy="262" r="62" fill="{PURPLE}" opacity="0.35"/><circle cx="256" cy="262" r="46" {S(PURPLE, 10)}/><circle cx="246" cy="250" r="17" fill="#e4ccff"/>'
    + hl("M128 300 V400", 10) + hl("M300 140 L326 150", 7))
NEW["MD_Icon_Booster_Wisps"] = JAR + sparkle(424, 120, 30, "#e4ccff")

HORN_PATH = "M74 262 Q120 120 386 60 L420 252 Q240 196 98 286 Q70 290 74 262 Z"
HORN = (
    f'<defs><clipPath id="hornclip"><path d="{HORN_PATH}"/></clipPath></defs>'
    f'<path d="{HORN_PATH}" {S("#f1e6c8")}/>'
    f'<g clip-path="url(#hornclip)"><path d="M70 300 Q200 180 420 220 L420 300 Z" fill="#d8c79c"/>'
    f'<path d="M196 60 L236 300 M296 40 L330 300" stroke="{OL}" stroke-width="40"/>'
    f'<path d="M196 60 L236 300 M296 40 L330 300" stroke="{GOLD}" stroke-width="24"/></g>'
    f'<path d="{HORN_PATH}" fill="none" stroke="{OL}" stroke-width="14" stroke-linejoin="round"/>'
    f'<ellipse cx="402" cy="156" rx="40" ry="104" transform="rotate(-10 402 156)" {S(GOLD, 14)}/>'
    f'<ellipse cx="404" cy="156" rx="24" ry="80" transform="rotate(-10 404 156)" fill="#3a2414"/>'
    f'<path d="M58 250 L96 236 L110 278 L72 292 Z" {S(GOLD, 12)}/>'
    f'<path d="M462 92 Q488 156 466 220 M492 70 Q522 156 496 242" fill="none" stroke="{OL}" stroke-width="22" stroke-linecap="round"/>'
    f'<path d="M462 92 Q488 156 466 220 M492 70 Q522 156 496 242" fill="none" stroke="{YELLOW}" stroke-width="10" stroke-linecap="round"/>'
    + hl("M120 232 Q170 150 270 110", 9))
def buddy(cx, color):
    return (f'<path d="M{cx-52} 470 Q{cx-52} 392 {cx} 392 Q{cx+52} 392 {cx+52} 470 Z" {S(color, 12)}/>'
            f'<circle cx="{cx}" cy="356" r="40" {S(color, 12)}/>')
NEW["MD_Icon_Booster_Team"] = HORN + buddy(150, GREEN) + buddy(256, BLUE) + buddy(362, ORANGE)

NEW["MD_Icon_Offer_Starter"] = _starter()

def mini(body, tx, ty, sc):
    return f'<g transform="translate({tx} {ty}) scale({sc}) translate(-256 -256)">{body}</g>'
NEW["MD_Icon_Booster_Mix"] = (
    f'<circle cx="256" cy="256" r="226" fill="#2b2f48" opacity="0.18"/>'
    + mini(JAR, 356, 176, 0.5) + mini(PIG, 160, 178, 0.5) + mini(HORN + buddy(150, GREEN) + buddy(256, BLUE) + buddy(362, ORANGE), 256, 350, 0.52))


# ---------- набір бустерів для віх календаря (V-009, 14.12) ----------
def token(body, cx, cy, r, ring, sc, ox=0, oy=0):
    return (f'<circle cx="{cx}" cy="{cy}" r="{r}" fill="#ffffff" stroke="{OL}" stroke-width="14"/>'
            f'<circle cx="{cx}" cy="{cy}" r="{r-14}" fill="none" stroke="{ring}" stroke-width="20"/>'
            f'<g clip-path="url(#tk{cx}{cy})">' 
            + mini(body, cx + ox, cy + oy, sc) + '</g>'
            f'<defs><clipPath id="tk{cx}{cy}"><circle cx="{cx}" cy="{cy}" r="{r-24}"/></clipPath></defs>')
NEW["MD_Icon_Booster_Set"] = (
    token(PIG, 150, 184, 128, PINK, 0.46, 0, 6)
    + token(JAR, 362, 184, 128, "#a35bff", 0.44, 0, 4)
    + token(HORN, 256, 340, 128, "#ffc93a", 0.5, -12, 40))

# ---------- косметика ----------
def burst():
    import math
    pts = []
    for i in range(16):
        a = i * math.pi / 8 - math.pi / 2
        r = 170 if i % 2 == 0 else 86
        pts.append(f"{256 + r*math.cos(a):.0f} {256 + r*math.sin(a):.0f}")
    ring = "".join(
        f'<path d="M{256 + 206*math.cos(a0):.0f} {256 + 206*math.sin(a0):.0f} A206 206 0 0 1 {256 + 206*math.cos(a1):.0f} {256 + 206*math.sin(a1):.0f}" fill="none" stroke="{c}" stroke-width="22" stroke-linecap="round"/>'
        for c, a0, a1 in [(RAINBOW[i], -math.pi/2 + i*math.pi/3 + 0.12, -math.pi/2 + (i+1)*math.pi/3 - 0.12) for i in range(6)])
    ring_ol = "".join(
        f'<path d="M{256 + 206*math.cos(a0):.0f} {256 + 206*math.sin(a0):.0f} A206 206 0 0 1 {256 + 206*math.cos(a1):.0f} {256 + 206*math.sin(a1):.0f}" fill="none" stroke="{OL}" stroke-width="38" stroke-linecap="round"/>'
        for a0, a1 in [(-math.pi/2 + i*math.pi/3 + 0.12, -math.pi/2 + (i+1)*math.pi/3 - 0.12) for i in range(6)])
    return (ring_ol + ring
            + f'<path d="M{" L".join(pts)} Z" {S("#fff4c2")}/>'
            + f'<circle cx="256" cy="256" r="54" {S("#ffffff", 10)}/>'
            + sparkle(256, 256, 30, YELLOW))
NEW["MD_Icon_Skin_HitFirstBlood"] = (burst() + sparkle(108, 96, 26, RAINBOW[4]) + sparkle(410, 410, 24, RAINBOW[5]) + sparkle(416, 100, 20, RAINBOW[3]) + sparkle(96, 404, 20, RAINBOW[1]))

NEW["MD_Icon_Skin_TrailGold"] = (
    f'<g transform="rotate(-38 256 256)">'
    f'<path d="M40 256 Q180 196 300 222 L300 290 Q180 316 40 256 Z" fill="{GOLD}" opacity="0.35"/>'
    f'<path d="M110 256 Q210 214 300 230 L300 282 Q210 298 110 256 Z" fill="{GOLD}" opacity="0.6"/>'
    f'<path d="M190 256 Q250 236 300 240 L300 272 Q250 276 190 256 Z" fill="#fff4c2"/>'
    f'<rect x="290" y="214" width="96" height="84" rx="12" {S(GOLD_D)}/>'
    f'<path d="M380 214 Q470 214 478 256 Q470 298 380 298 Z" {S(GOLD)}/>'
    f'<path d="M312 214 V298" stroke="{OL}" stroke-width="10"/>'
    + hl("M330 232 H440", 8) + '</g>'
    + sparkle(150, 370, 28, RAINBOW[4]) + sparkle(96, 300, 18, RAINBOW[0]) + sparkle(224, 430, 18, RAINBOW[3])
    + sparkle(260, 330, 14, RAINBOW[5]) + sparkle(420, 110, 30, GOLD_L))

def recolor(body, pairs):
    for a, b in pairs:
        body = body.replace(f'fill="{a}"', f'fill="__{b}__"')
    for _, b in pairs:
        body = body.replace(f'fill="__{b}__"', f'fill="{b}"')
    return body
_tommy = base.ICONS["MD_Icon_Weapon_Tommy"]
TURQ, TURQ_D, JADE, VINE, LEAF = "#2fbfae", "#1f8a80", "#2fae6b", "#3d9a4b", "#5ed36a"
_TG = '<g transform="rotate(-12 256 256)">'
def _fret(x, y):
    d = f"M{x} {y+26} V{y} H{x+26} V{y+18} H{x+10} V{y+10}"
    return (f'<path d="{d}" fill="none" stroke="{OL}" stroke-width="12" stroke-linecap="square"/>'
            f'<path d="{d}" fill="none" stroke="{GOLD}" stroke-width="6" stroke-linecap="square"/>')
def _sun():
    # барабан збоку (диск поперек ствола): бірюзовий з золотими поясами й бічним «сонцем»
    return (f'<rect x="206" y="262" width="62" height="130" rx="16" fill="{TURQ}" stroke="{OL}" stroke-width="12"/>'
            f'<rect x="206" y="288" width="62" height="14" fill="{GOLD}" stroke="{OL}" stroke-width="6"/>'
            f'<rect x="206" y="352" width="62" height="14" fill="{GOLD}" stroke="{OL}" stroke-width="6"/>'
            f'<circle cx="237" cy="327" r="14" fill="{GOLD}" stroke="{OL}" stroke-width="6"/>')
def _vine():
    leaf = lambda x, y, r: f'<ellipse cx="{x}" cy="{y}" rx="17" ry="8" transform="rotate({r} {x} {y})" fill="{LEAF}" stroke="{OL}" stroke-width="5"/>'
    d = "M120 300 Q150 250 190 236 Q240 220 262 250 Q286 282 330 250 Q370 214 420 214"
    return (f'<path d="{d}" fill="none" stroke="{OL}" stroke-width="16" stroke-linecap="round"/>'
            f'<path d="{d}" fill="none" stroke="{VINE}" stroke-width="8" stroke-linecap="round"/>'
            + leaf(150, 262, -40) + leaf(214, 222, 20) + leaf(300, 270, -20) + leaf(372, 222, 30) + leaf(424, 204, -30))
NEW["MD_Icon_Skin_TommyExplorer"] = (
    recolor(_tommy, [(STEEL, GOLD), (STEEL_D, TURQ), (BROWN, LEATHER), (WOOD, "#a8602a")])
    + _TG + _fret(158, 204) + _fret(198, 204) + _fret(238, 204) + _fret(278, 204) + _sun() + _vine() + '</g>'
    + gem(86, 244, 24, JADE) + sparkle(412, 112, 30, GOLD_L) + sparkle(430, 380, 20))

# ---------- вписати в коло обрізання ----------
FIT = {"MD_Icon_Booster_Team": 0.84, "MD_Icon_Soft_M": 0.94, "MD_Icon_Soft_XL": 0.9, "MD_Icon_Pass_VIP": 0.9,
       "MD_Icon_Offer_Explorer": 0.9, "MD_Icon_Offer_Starter": 0.93, "MD_Icon_Skin_TommyExplorer": 0.94}
for k, sc in FIT.items():
    NEW[k] = f'<g transform="translate(256 256) scale({sc}) translate(-256 -256)">{NEW[k]}</g>'
CLIP = '<defs><clipPath id="safe"><circle cx="256" cy="256" r="236"/></clipPath></defs>'
for k in ("MD_Icon_Soft_XL", "MD_Icon_Pass_VIP"):
    NEW[k] = CLIP + f'<g clip-path="url(#safe)">{NEW[k]}</g>'

# ---------- бейджі ×3 / ×10 для Creator Dashboard ----------
def badge(text):
    fs = 60 if len(text) <= 2 else 48
    return (f'<circle cx="370" cy="370" r="64" {S(RED, 14)}/>'
            f'<text x="370" y="{370 + fs*0.35:.0f}" text-anchor="middle" font-family="Arial Black, Arial, sans-serif" font-weight="900" font-size="{fs}" fill="#ffffff">{text}</text>')

for b in ("Econ", "Wisps", "Team"):
    body = NEW[f"MD_Icon_Booster_{b}"]
    shrunk = f'<g transform="translate(236 236) scale(0.86) translate(-256 -256)">{body}</g>'
    NEW[f"MD_Icon_Booster_{b}_x3"] = shrunk + badge("×3")
    NEW[f"MD_Icon_Booster_{b}_x10"] = shrunk + badge("×10")

if __name__ == "__main__":
    base.ICONS.update(NEW)
    only = sys.argv[1:] or list(NEW.keys())
    base.render(only)
    print(f"ok: {len(only)} icons")
