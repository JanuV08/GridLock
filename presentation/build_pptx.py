# -*- coding: utf-8 -*-
"""Generuje prezentaci Gridlock.pptx (python-pptx). Spusteni: python build_pptx.py"""
import os
from pptx import Presentation
from pptx.util import Inches, Pt, Emu
from pptx.dml.color import RGBColor
from pptx.enum.shapes import MSO_SHAPE
from pptx.enum.text import PP_ALIGN, MSO_ANCHOR

HERE = os.path.dirname(os.path.abspath(__file__))
IMG = os.path.join(HERE, "img")
OUT = os.path.join(HERE, "Gridlock_prezentace.pptx")

# ---- paleta (z menu hry: tmava + cyan + magenta) ----
BG = RGBColor(0x0A, 0x0F, 0x1F)
PANEL = RGBColor(0x13, 0x1A, 0x33)
PANEL_LINE = RGBColor(0x2A, 0x36, 0x66)
CYAN = RGBColor(0x2F, 0xE0, 0xF0)
MAG = RGBColor(0xFF, 0x2D, 0x8A)
TEXT = RGBColor(0xE8, 0xEC, 0xF7)
MUTED = RGBColor(0x8F, 0xA0, 0xC8)
GOLD = RGBColor(0xFF, 0xC8, 0x3D)
DARK = RGBColor(0x14, 0x10, 0x05)
GRID = RGBColor(0x14, 0x1C, 0x3A)

HEAD = "Bahnschrift"
BODY = "Segoe UI"
MONO = "Consolas"

PLACEHOLDER = "Sem doplň text, nebo te sní mladá sýkora!"

prs = Presentation()
prs.slide_width = Inches(13.333)
prs.slide_height = Inches(7.5)
W, H = 13.333, 7.5
LAYOUT = prs.slide_layouts[5]  # Title Only
page = {"n": 0}


# ---------------------------------------------------------------- helpers
def style_runs(p, size, color, bold=False, font=BODY, italic=False):
    for r in p.runs:
        r.font.size = Pt(size)
        r.font.color.rgb = color
        r.font.bold = bold
        r.font.name = font
        r.font.italic = italic


def tb(slide, x, y, w, h, text="", size=18, color=TEXT, bold=False, font=BODY,
       align=PP_ALIGN.LEFT, anchor=MSO_ANCHOR.TOP, italic=False, line_spacing=1.05):
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = Inches(0.05)
    tf.margin_top = tf.margin_bottom = Inches(0.03)
    tf.vertical_anchor = anchor
    lines = text if isinstance(text, list) else [text]
    for i, line in enumerate(lines):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.text = line
        p.alignment = align
        p.line_spacing = line_spacing
        style_runs(p, size, color, bold, font, italic)
    return box


def rich(slide, x, y, w, h, paras, anchor=MSO_ANCHOR.TOP, align=PP_ALIGN.LEFT, space=4):
    """paras = [ [(text, size, color, bold, font), ...], ... ]  (kazdy odstavec = seznam runu)"""
    box = slide.shapes.add_textbox(Inches(x), Inches(y), Inches(w), Inches(h))
    tf = box.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = Inches(0.05)
    tf.margin_top = tf.margin_bottom = Inches(0.03)
    tf.vertical_anchor = anchor
    for i, runs in enumerate(paras):
        p = tf.paragraphs[0] if i == 0 else tf.add_paragraph()
        p.alignment = align
        p.space_after = Pt(space)
        for (t, size, color, bold, font) in runs:
            r = p.add_run()
            r.text = t
            r.font.size = Pt(size)
            r.font.color.rgb = color
            r.font.bold = bold
            r.font.name = font
    return box


def rect(slide, x, y, w, h, fill=PANEL, line=PANEL_LINE, shape=MSO_SHAPE.ROUNDED_RECTANGLE,
         radius=0.08, lw=1.0):
    s = slide.shapes.add_shape(shape, Inches(x), Inches(y), Inches(w), Inches(h))
    if shape == MSO_SHAPE.ROUNDED_RECTANGLE:
        s.adjustments[0] = min(0.5, radius / min(w, h))
    if fill is None:
        s.fill.background()
    else:
        s.fill.solid()
        s.fill.fore_color.rgb = fill
    if line is None:
        s.line.fill.background()
    else:
        s.line.color.rgb = line
        s.line.width = Pt(lw)
    s.shadow.inherit = False
    return s


def panel(slide, x, y, w, h, accent=None):
    s = rect(slide, x, y, w, h)
    if accent is not None:
        rect(slide, x, y + 0.12, 0.07, h - 0.24, fill=accent, line=None, shape=MSO_SHAPE.RECTANGLE)
    return s


def placeholder(slide, x, y, w, h, hint=None, size=15):
    """Zluty stitek 'Sem doplň text...' (+ napoveda co tam napsat)."""
    s = rect(slide, x, y, w, h, fill=GOLD, line=RGBColor(0xFF, 0xE0, 0x8A), radius=0.12, lw=1.5)
    tf = s.text_frame
    tf.word_wrap = True
    tf.margin_left = tf.margin_right = Inches(0.15)
    tf.margin_top = tf.margin_bottom = Inches(0.06)
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    p = tf.paragraphs[0]
    p.text = "✎  " + PLACEHOLDER
    p.alignment = PP_ALIGN.LEFT
    style_runs(p, size, DARK, True, BODY)
    if hint:
        p2 = tf.add_paragraph()
        p2.text = hint
        p2.alignment = PP_ALIGN.LEFT
        p2.space_before = Pt(3)
        style_runs(p2, max(11, size - 4), RGBColor(0x4A, 0x3A, 0x10), False, BODY, italic=True)
    return s


def new_slide(title, kicker=None, notes=""):
    s = prs.slides.add_slide(LAYOUT)
    page["n"] += 1
    s.background.fill.solid()
    s.background.fill.fore_color.rgb = BG
    t = s.shapes.title
    t.left, t.top, t.width, t.height = Inches(0.7), Inches(0.5), Inches(11.9), Inches(0.9)
    tf = t.text_frame
    tf.word_wrap = True
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    tf.margin_left = Inches(0.05)
    tf.text = title
    p = tf.paragraphs[0]
    p.alignment = PP_ALIGN.LEFT
    style_runs(p, 36, TEXT, True, HEAD)
    # akcent nad nadpisem
    rect(s, 0.75, 0.42, 0.9, 0.07, fill=MAG, line=None, shape=MSO_SHAPE.RECTANGLE)
    rect(s, 1.7, 0.42, 0.35, 0.07, fill=CYAN, line=None, shape=MSO_SHAPE.RECTANGLE)
    if kicker:
        tb(s, 0.7, 1.32, 11.9, 0.4, kicker, size=16, color=MUTED)
    # paticka
    tb(s, 0.7, 7.02, 6, 0.3, "GRIDLOCK  ·  Bahňáci 713", size=11, color=MUTED, font=MONO)
    tb(s, 11.6, 7.02, 1.05, 0.3, f"{page['n']:02d}", size=11, color=MUTED, font=MONO, align=PP_ALIGN.RIGHT)
    s.notes_slide.notes_text_frame.text = notes
    return s


def pic(slide, name, x, y, w=None, h=None):
    kw = {}
    if w:
        kw["width"] = Inches(w)
    if h:
        kw["height"] = Inches(h)
    return slide.shapes.add_picture(os.path.join(IMG, name), Inches(x), Inches(y), **kw)


def bullets(slide, x, y, w, items, size=18, gap=8, color=TEXT, dot=CYAN):
    paras = []
    for it in items:
        paras.append([("▪  ", size, dot, True, BODY), (it, size, color, False, BODY)])
    return rich(slide, x, y, w, 0.5 * len(items) + 1, paras, space=gap)


# ================================================================ 1. TITUL
s = prs.slides.add_slide(LAYOUT)
page["n"] += 1
s.background.fill.solid()
s.background.fill.fore_color.rgb = BG
# jemna mrizka na pozadi
for i in range(0, 14):
    ln = rect(s, i, 0, 0.012, H, fill=GRID, line=None, shape=MSO_SHAPE.RECTANGLE)
for j in range(0, 8):
    rect(s, 0, j, W, 0.012, fill=GRID, line=None, shape=MSO_SHAPE.RECTANGLE)
pic(s, "logo.png", 8.35, 1.25, h=5.0)
t = s.shapes.title
t.left, t.top, t.width, t.height = Inches(0.7), Inches(1.7), Inches(7.6), Inches(1.5)
t.text_frame.text = "GRIDLOCK"
t.text_frame.vertical_anchor = MSO_ANCHOR.MIDDLE
t.text_frame.paragraphs[0].alignment = PP_ALIGN.LEFT
style_runs(t.text_frame.paragraphs[0], 88, CYAN, True, HEAD)
rect(s, 0.8, 1.6, 1.6, 0.09, fill=MAG, line=None, shape=MSO_SHAPE.RECTANGLE)
tb(s, 0.75, 3.25, 7.4, 0.6, "Tower defense v neonovém sci-fi světě", size=26, color=TEXT, bold=True, font=HEAD)
tb(s, 0.75, 3.85, 7.4, 0.5, "Školní projekt  ·  Godot 4  ·  2D pixel art", size=18, color=MUTED)
rect(s, 0.8, 4.55, 7.2, 1.35, fill=PANEL, line=PANEL_LINE)
rich(s, 1.0, 4.62, 6.9, 1.2, [
    [("Tým  ", 14, MUTED, False, MONO), ("Bahňáci 713", 20, MAG, True, HEAD)],
    [("Jména, třída, předmět, datum:", 14, MUTED, False, BODY)],
], space=2)
placeholder(s, 1.0, 5.3, 6.9, 0.5, size=13)
s.notes_slide.notes_text_frame.text = (
    "⏱ ~0:30\n"
    "Představení: jak se jmenujeme, název hry Gridlock a jedna věta o čem je. "
    "Pak rovnou k osnově.\n"
    "→ Doplňte jména týmu, třídu a datum v žlutém štítku.")

# ================================================================ 2. OSNOVA
s = new_slide("Co si dnes ukážeme", notes=(
    "⏱ ~0:15\nJen letmo projděte osnovu – ať učitel vidí, že pokrýváme všechny body zadání."))
items = [
    ("01", "Projekt", "o čem hra je a co v ní aktuálně je", CYAN),
    ("02", "Tým", "kdo co dělal a jestli jsme se drželi plánu", MAG),
    ("03", "Vývoj", "jak probíhal, co šlo, co nešlo", CYAN),
    ("04", "Komunikace a vodopád", "co ponechat a co zlepšit", MAG),
    ("05", "Ukázka hry", "živě na notebooku", CYAN),
]
y = 1.75
for num, head, sub, col in items:
    rect(s, 0.75, y, 11.8, 0.82, fill=PANEL, line=PANEL_LINE)
    rect(s, 0.75, y, 0.09, 0.82, fill=col, line=None, shape=MSO_SHAPE.RECTANGLE)
    tb(s, 1.0, y + 0.1, 0.9, 0.6, num, size=28, color=col, bold=True, font=HEAD, anchor=MSO_ANCHOR.MIDDLE)
    rich(s, 2.0, y + 0.08, 10.3, 0.7, [[(head, 22, TEXT, True, HEAD), ("   " + sub, 17, MUTED, False, BODY)]],
         anchor=MSO_ANCHOR.MIDDLE)
    y += 0.97

# ================================================================ 3. O CEM HRA JE
s = new_slide("O čem hra je", notes=(
    "⏱ ~1:00\n"
    "Gridlock je klasický tower defense: roboti jdou po cestě, hráč staví věže.\n"
    "Smyčka: postavit věž → spustit vlnu → zlato za zabité nepřátele → vylepšení → další vlna.\n"
    "Prohra: základna má 5 životů; s každým životem exploduje jedna budova.\n"
    "Obrázek vpravo je původní návrh mapy z assets/Map/navrh.png.\n"
    "→ Doplňte, proč jste zvolili právě tower defense."))
tb(s, 0.7, 1.45, 5.9, 1.2,
   "Nepřátelští roboti míří po cestě k tvé základně. Ty je zastavíš věžemi.",
   size=21, color=TEXT, bold=True, font=HEAD)
steps = [
    ("1", "Postav věž", "na volné bloky u cesty"),
    ("2", "Spusť vlnu", "roboti vyrazí k základně"),
    ("3", "Vydělej zlato", "za každého zničeného robota"),
    ("4", "Vylepši a přežij", "všechny vlny levelu"),
]
y = 2.75
for n, h1, h2 in steps:
    rect(s, 0.75, y, 5.8, 0.72, fill=PANEL, line=PANEL_LINE)
    tb(s, 0.85, y + 0.06, 0.6, 0.6, n, size=26, color=MAG, bold=True, font=HEAD, anchor=MSO_ANCHOR.MIDDLE,
       align=PP_ALIGN.CENTER)
    rich(s, 1.5, y + 0.04, 4.95, 0.65, [[(h1 + "  ", 18, TEXT, True, BODY), (h2, 15, MUTED, False, BODY)]],
         anchor=MSO_ANCHOR.MIDDLE)
    y += 0.82
rich(s, 0.75, 6.1, 5.9, 0.7, [[("Prohra: ", 16, MAG, True, BODY),
                               ("základna má 5 životů, s každým ztraceným vybuchne jedna budova.", 16, TEXT, False, BODY)]])
pic(s, "map.png", 6.95, 1.5, w=5.7)
tb(s, 6.95, 4.8, 5.7, 0.3, "Původní návrh herní mapy (navrh.png)", size=12, color=MUTED, italic=True)
placeholder(s, 6.95, 5.3, 5.7, 1.2, hint="Proč tower defense? Čím nás to bavilo / inspirace (jiné hry).")

# ================================================================ 4. CO V NI JE
s = new_slide("Co v ní aktuálně je", notes=(
    "⏱ ~1:00\n"
    "Přehled hotového obsahu – vše je opravdu ve hře (ověřeno z projektu):\n"
    "• 10 levelů s postupným odemykáním a hodnocením hvězdami,\n"
    "• 3 typy věží, 3 typy nepřátel,\n"
    "• upgrade menu (poškození a rychlost, 3 stupně),\n"
    "• endless režim s uloženým rekordem,\n"
    "• ukládání postupu (user://save.cfg), hlasitost,\n"
    "• hudba reaguje na zdraví základny, spousta zvukových efektů.\n"
    "Hra je exportovaná na Windows (Gridlock.exe)."))
cards = [
    ("10", "levelů", "odemykají se postupně, hodnocení hvězdami", CYAN),
    ("3", "typy věží", "Kanón, Tesla a Railgun", MAG),
    ("3", "typy nepřátel", "dron, robot a těžký mech", CYAN),
    ("∞", "endless režim", "vlny bez konce, ukládá se rekord", MAG),
    ("3×", "vylepšení", "poškození a rychlost střelby u každé věže", MAG),
    ("5", "životů základny", "při zásahu exploduje budova", CYAN),
    ("♪", "hudba a zvuky", "hudba mění intenzitu podle zdraví základny", MAG),
    ("SAVE", "ukládání", "postup, hvězdy, rekord i hlasitost", CYAN),
]
cw, ch = 2.8, 2.25
for i, (big, h1, h2, col) in enumerate(cards):
    cx = 0.75 + (i % 4) * (cw + 0.2)
    cy = 1.55 + (i // 4) * (ch + 0.2)
    rect(s, cx, cy, cw, ch, fill=PANEL, line=PANEL_LINE)
    rect(s, cx + 0.2, cy, 0.8, 0.06, fill=col, line=None, shape=MSO_SHAPE.RECTANGLE)
    tb(s, cx + 0.15, cy + 0.15, cw - 0.3, 0.9, big, size=44 if len(big) < 3 else (36 if len(big) < 4 else 30), color=col, bold=True, font=HEAD,
       anchor=MSO_ANCHOR.MIDDLE)
    tb(s, cx + 0.15, cy + 1.05, cw - 0.3, 0.4, h1, size=20, color=TEXT, bold=True, font=HEAD)
    tb(s, cx + 0.15, cy + 1.48, cw - 0.3, 0.8, h2, size=14, color=MUTED)
tb(s, 0.75, 6.4, 11.8, 0.35, "Godot 4  ·  GDScript  ·  export pro Windows (Gridlock.exe)", size=14, color=MUTED, font=MONO)

# ================================================================ 5. VEZE A NEPRATELE
s = new_slide("Věže a nepřátelé", notes=(
    "⏱ ~1:00\n"
    "Věže (hodnoty ze hry, základní stupeň):\n"
    "• Kanón – 100 zlata, 14 poškození, výstřel po 0,95 s – levný univerzál.\n"
    "• Tesla – 220 zlata, 4 poškození po 0,7 s, ale zasahuje VŠECHNY nepřátele v dosahu.\n"
    "• Railgun – 500 zlata, 100 poškození, ale jen jednou za 2,6 s – na silné cíle.\n"
    "Nepřátelé: dron 40 HP / rychlý / bere 1 život; robot 190 HP / 2 životy; mech 750 HP / pomalý / 3 životy.\n"
    "S každým levelem roste HP nepřátel o 13 % a jejich počet o 10 %; level má 3–8 vln."))
tb(s, 0.7, 1.4, 4, 0.35, "VĚŽE", size=14, color=CYAN, bold=True, font=MONO)
turrets = [
    ("canon.png", "Kanón", "100 zlata", "14 dmg  ·  0,95 s", "levný univerzál"),
    ("tesla.png", "Tesla", "220 zlata", "4 dmg  ·  0,70 s", "zasáhne všechny v dosahu"),
    ("railgun.png", "Railgun", "500 zlata", "100 dmg  ·  2,60 s", "pomalý, ničí silné cíle"),
]
for i, (img, name, cost, st, desc) in enumerate(turrets):
    x = 0.75 + i * 4.0
    rect(s, x, 1.75, 3.8, 2.1, fill=PANEL, line=PANEL_LINE)
    pic(s, img, x + 0.12, 1.92, w=1.76)
    tb(s, x + 1.95, 1.9, 1.8, 0.45, name, size=22, color=TEXT, bold=True, font=HEAD)
    tb(s, x + 1.95, 2.37, 1.8, 0.35, cost, size=15, color=GOLD, bold=True, font=MONO)
    tb(s, x + 1.95, 2.72, 1.8, 0.35, st, size=11, color=CYAN, font=MONO)
    tb(s, x + 1.95, 3.07, 1.8, 0.7, desc, size=13, color=MUTED)
tb(s, 0.7, 4.0, 4, 0.35, "NEPŘÁTELÉ", size=14, color=MAG, bold=True, font=MONO)
enemies = [
    ("drone_r1.png", "Dron", "40 HP  ·  rychlost 105", "−1 život  ·  +15 zlata"),
    ("basic_r0.png", "Robot", "190 HP  ·  rychlost 75", "−2 životy  ·  +30 zlata"),
    ("mid_r0.png", "Těžký mech", "750 HP  ·  rychlost 48", "−3 životy  ·  +65 zlata"),
]
for i, (img, name, a, b) in enumerate(enemies):
    x = 0.75 + i * 4.0
    rect(s, x, 4.35, 3.8, 1.85, fill=PANEL, line=PANEL_LINE)
    pic(s, img, x + 0.15, 4.45, h=1.65)
    tb(s, x + 1.95, 4.45, 1.8, 0.45, name, size=20, color=TEXT, bold=True, font=HEAD)
    tb(s, x + 1.95, 4.92, 1.8, 0.6, a.split('  ·  '), size=12, color=CYAN, font=MONO, line_spacing=1.0)
    tb(s, x + 1.95, 5.5, 1.8, 0.6, b.split('  ·  '), size=12, color=MUTED, font=MONO, line_spacing=1.0)
tb(s, 0.75, 6.4, 11.8, 0.5,
   "Každý další level: nepřátelé mají o 13 % víc HP a je jich o 10 % víc  ·  level má 3 až 8 vln",
   size=15, color=TEXT)

# ================================================================ 6. BUDOUCNOST
s = new_slide("Chceme ho dál rozšiřovat?", notes=(
    "⏱ ~0:30\n"
    "Řekněte upřímně, jestli budete pokračovat, nebo je to uzavřený školní projekt.\n"
    "Pravá strana jsou jen náměty – škrtněte, co nechcete slibovat."))
panel(s, 0.75, 1.65, 5.8, 4.1, accent=GOLD)
tb(s, 1.05, 1.8, 5.3, 0.4, "NÁŠ PLÁN", size=14, color=GOLD, bold=True, font=MONO)
placeholder(s, 1.05, 2.3, 5.3, 2.0, hint="Ano / ne? Co bychom chtěli přidat jako první a proč?")
tb(s, 1.05, 4.5, 5.3, 1.1,
   "Pokud bychom pokračovali, stačí vybrat 1–2 věci z nápadů vpravo a říct, proč zrovna ty.",
   size=15, color=MUTED, italic=True)
tb(s, 7.0, 1.65, 5.5, 0.4, "NÁMĚTY K ROZŠÍŘENÍ", size=14, color=CYAN, bold=True, font=MONO)
ideas = ["Další typy věží a nepřátel (bossové)", "Více map, ne jen jedna cesta",
         "Vylepšování věží přímo na mapě", "Online žebříček rekordů v endless režimu",
         "Export na web / Android", "Lepší vyvážení obtížnosti podle testerů"]
bullets(s, 7.0, 2.15, 5.5, ideas, size=19, gap=14)

# ================================================================ 7. TYM
s = new_slide("Tým: kdo co dělal", notes=(
    "⏱ ~1:00\n"
    "Každý řekne jednu větu o svém díle. Pak: drželi jsme se plánu z úvodu? Proč ano / proč ne?\n"
    "Nápověda z Gitu – větve v repozitáři: enemy, Turrety, mapa, UI, balanc, endless, dopamin (game feel). "
    "Můžou pomoct připomenout, kdo co dělal."))
cols = [("Jméno", 2.6), ("Co nakonec dělal(a)", 6.0), ("Podle plánu?", 3.2)]
x0, y0 = 0.75, 1.6
x = x0
for name, w in cols:
    rect(s, x, y0, w - 0.06, 0.45, fill=PANEL_LINE, line=None)
    tb(s, x + 0.08, y0 + 0.02, w - 0.2, 0.4, name, size=14, color=CYAN, bold=True, font=MONO,
       anchor=MSO_ANCHOR.MIDDLE)
    x += w
for r in range(4):
    yy = y0 + 0.55 + r * 0.78
    placeholder(s, x0, yy, 2.54, 0.7, size=12)
    placeholder(s, x0 + 2.6, yy, 5.94, 0.7, size=12)
    placeholder(s, x0 + 8.6, yy, 3.14, 0.7, size=12)
rect(s, 0.75, 5.35, 11.8, 1.3, fill=PANEL, line=PANEL_LINE)
rect(s, 0.75, 5.35, 0.09, 1.3, fill=MAG, line=None, shape=MSO_SHAPE.RECTANGLE)
rich(s, 1.05, 5.4, 11.4, 0.5, [[("Drželi jsme se plánu z úvodu?  ", 17, TEXT, True, HEAD),
                                 ("Proč ano / proč ne:", 15, MUTED, False, BODY)]])
placeholder(s, 1.05, 5.9, 11.3, 0.62, size=13)
tb(s, 0.75, 6.7, 11.8, 0.25, "(řádky přidej nebo smaž podle počtu členů týmu)", size=11, color=MUTED, italic=True)

# ================================================================ 8. PRUBEH
s = new_slide("Jak vývoj probíhal", notes=(
    "⏱ ~1:00\n"
    "Časová osa je z historie Gitu (25. 10. – 9. 12. 2026, zhruba 6,5 týdne):\n"
    "• 25. 10. start repozitáře, první cesta pro nepřátele,\n"
    "• konec října – začátek listopadu: cesta a pozadí mapy,\n"
    "• 12. 11. bloky na mapu, budovy, větve Turrety a mapa,\n"
    "• 13.–27. 11. zvuky a hudba (několik přepracování),\n"
    "• 2.–3. 12. zvuk chyby, zničení robota, poškození při dopadu projektilu,\n"
    "• 3.–9. 12. větev „dopamin“ (game feel), balanc, UI vln, endless.\n"
    "→ Doplňte, kolik času jste tomu věnovali a jak vypadala práce v týdnu."))
tl = [
    ("25. 10.", "Start", "repozitář, první cesta pro nepřátele"),
    ("28. 10.–4. 11.", "Cesta a pozadí", "úpravy trasy, dlaždice mapy"),
    ("12. 11.", "Mapa a věže", "bloky na mapu, budovy, větve Turrety a mapa"),
    ("13.–27. 11.", "Zvuky", "efekty a hudba, několik přepracování"),
    ("2.–3. 12.", "Souboje", "zničení robota, zásah při dopadu střely"),
    ("3.–9. 12.", "Dopamin a balanc", "game feel, HUD vln, UI, endless, vyvážení"),
]
n = len(tl)
lx0, lx1, ly = 1.5, 11.85, 2.6
rect(s, lx0, ly - 0.02, lx1 - lx0, 0.05, fill=PANEL_LINE, line=None, shape=MSO_SHAPE.RECTANGLE)
step = (lx1 - lx0) / (n - 1)
for i, (d, h1, h2) in enumerate(tl):
    cx = lx0 + i * step
    col = CYAN if i % 2 == 0 else MAG
    dot = rect(s, cx - 0.14, ly - 0.14, 0.28, 0.28, fill=BG, line=col, shape=MSO_SHAPE.OVAL, lw=3)
    tb(s, cx - 1.0, 1.9, 2.0, 0.4, d, size=15, color=col, bold=True, font=MONO, align=PP_ALIGN.CENTER)
    bx = cx - 0.95
    rect(s, bx, 3.1, 1.9, 1.75, fill=PANEL, line=PANEL_LINE)
    tb(s, bx + 0.05, 3.17, 1.8, 0.65, h1, size=15, color=TEXT, bold=True, font=HEAD, align=PP_ALIGN.CENTER,
       anchor=MSO_ANCHOR.MIDDLE)
    tb(s, bx + 0.08, 3.85, 1.74, 1.0, h2, size=12, color=MUTED, align=PP_ALIGN.CENTER)
rich(s, 0.75, 5.1, 6.0, 0.8, [[("≈ 6,5 týdne  ", 24, GOLD, True, HEAD), ("od prvního commitu po poslední úpravy", 14, MUTED, False, BODY)]])
placeholder(s, 0.75, 5.85, 11.8, 0.9, hint="Kolik času jsme tomu věnovali celkem / týdně? Kde se nám plán posunul?", size=14)

# ================================================================ 9. SLO / NESLO
s = new_slide("Co šlo, co ne a co zlepšíme", notes=(
    "⏱ ~1:15\n"
    "Tři sloupce: co se povedlo, co nešlo, co uděláme příště jinak.\n"
    "Nápověda: v Gitu je vidět práce ve větvích (enemy, Turrety, mapa, UI, balanc, endless, dopamin) – "
    "to je dobrý příklad toho, co šlo. Ke každému sloupci řekněte 2–3 konkrétní věci, ne obecné fráze."))
colspec = [
    ("Co nám šlo", CYAN, "Konkrétně: co jsme zvládli líp, než jsme čekali?",
     "Z Gitu: práce ve větvích (enemy, Turrety, mapa, UI, balanc, endless …)."),
    ("Co nešlo", MAG, "Konkrétně: kde jsme narazili? Termíny, chyby, domluva, Godot …",
     None),
    ("Co zlepšíme", GOLD, "Konkrétně: 2–3 věci, které uděláme příště jinak.",
     None),
]
for i, (head, col, hint, fact) in enumerate(colspec):
    x = 0.75 + i * 4.0
    rect(s, x, 1.6, 3.8, 5.15, fill=PANEL, line=PANEL_LINE)
    rect(s, x, 1.6, 3.8, 0.08, fill=col, line=None, shape=MSO_SHAPE.RECTANGLE)
    tb(s, x + 0.2, 1.8, 3.4, 0.5, head, size=22, color=col, bold=True, font=HEAD)
    yy = 2.5
    if fact:
        tb(s, x + 0.2, yy, 3.4, 0.8, fact, size=14, color=TEXT)
        yy = 3.4
    h1 = 1.7 if not fact else 1.5
    placeholder(s, x + 0.2, yy, 3.4, h1, hint=hint, size=14)
    placeholder(s, x + 0.2, yy + h1 + 0.15, 3.4, 1.4 if not fact else 1.2, size=14)

# ================================================================ 10. KOMUNIKACE
s = new_slide("Komunikace v týmu", notes=(
    "⏱ ~0:45\n"
    "Jak jsme si předávali práci: GitHub (větve, pull a merge) + doplňte chat / osobně ve škole.\n"
    "Pak 1–2 věci, které ponecháte, a 1–2 věci, které zlepšíte."))
panel(s, 0.75, 1.6, 11.8, 1.9, accent=CYAN)
tb(s, 1.05, 1.7, 5, 0.4, "JAK PROBÍHALA", size=14, color=CYAN, bold=True, font=MONO)
rich(s, 1.05, 2.1, 5.2, 1.3, [
    [("▪  ", 18, CYAN, True, BODY), ("Kód a assety přes GitHub (větve, pull, merge)", 18, TEXT, False, BODY)],
    [("▪  ", 18, CYAN, True, BODY), ("Další kanál (chat, škola, hovory):", 18, TEXT, False, BODY)],
], space=8)
placeholder(s, 6.5, 2.0, 5.8, 1.3, hint="Čím jsme si psali? Jak často jsme se scházeli?", size=14)
for i, (head, col, hint) in enumerate([("Ponechat", CYAN, "Co fungovalo a děláme dál?"),
                                       ("Zlepšit", MAG, "Co drhlo a změníme to?")]):
    x = 0.75 + i * 6.0
    rect(s, x, 3.75, 5.8, 3.0, fill=PANEL, line=PANEL_LINE)
    rect(s, x, 3.75, 5.8, 0.08, fill=col, line=None, shape=MSO_SHAPE.RECTANGLE)
    tb(s, x + 0.25, 3.95, 5.2, 0.5, head, size=22, color=col, bold=True, font=HEAD)
    placeholder(s, x + 0.25, 4.6, 5.3, 1.0, hint=hint, size=14)
    placeholder(s, x + 0.25, 5.75, 5.3, 0.8, size=14)

# ================================================================ 11. VODOPAD
s = new_slide("Vodopádový styl vývoje", notes=(
    "⏱ ~1:00\n"
    "Vodopád = fáze jdou za sebou: požadavky → návrh → implementace → testování → předání. Návrat zpět je drahý.\n"
    "Postřeh z historie projektu: návrh mapy a cesta vznikly hned na začátku, ale ladění obtížnosti a pocitu ze hry "
    "(balanc, „dopamin“) až v posledním týdnu. Ověřte, jestli to tak opravdu cítíte.\n"
    "→ Odpovězte: byl pro nás vhodný, proč ano / ne?"))
phases = ["Požadavky", "Návrh", "Implementace", "Testování", "Předání"]
pw = 2.4
for i, ph in enumerate(phases):
    x = 0.75 + i * (pw - 0.05)
    shp = s.shapes.add_shape(MSO_SHAPE.CHEVRON if i else MSO_SHAPE.PENTAGON,
                             Inches(x), Inches(1.65), Inches(pw), Inches(0.95))
    shp.fill.solid()
    shp.fill.fore_color.rgb = CYAN if i % 2 == 0 else MAG
    shp.line.fill.background()
    shp.shadow.inherit = False
    tf = shp.text_frame
    tf.word_wrap = False
    tf.margin_left = Inches(0.3 if i else 0.1)
    tf.margin_right = Inches(0.2)
    tf.vertical_anchor = MSO_ANCHOR.MIDDLE
    tf.text = ph
    tf.paragraphs[0].alignment = PP_ALIGN.CENTER
    style_runs(tf.paragraphs[0], 15, DARK, True, HEAD)
panel(s, 0.75, 2.95, 5.8, 3.8, accent=GOLD)
tb(s, 1.05, 3.05, 5.2, 0.5, "Byl pro nás vhodný?", size=22, color=GOLD, bold=True, font=HEAD)
placeholder(s, 1.05, 3.65, 5.2, 1.5, hint="Ano / ne a proč. Kdy nám vodopád pomohl a kdy překážel?", size=14)
placeholder(s, 1.05, 5.3, 5.2, 1.2, hint="Co bychom dělali jinak (např. iterace, častější testy)?", size=14)
panel(s, 6.8, 2.95, 5.75, 3.8, accent=CYAN)
tb(s, 7.1, 3.05, 5.2, 0.5, "Postřeh z historie projektu", size=22, color=CYAN, bold=True, font=HEAD)
bullets(s, 7.1, 3.7, 5.2, [
    "Mapa a cesta vznikly hned na začátku (návrh).",
    "Ladění obtížnosti a „game feel“ až v posledním týdnu.",
    "Testování nás vracelo zpět k implementaci.",
], size=16, gap=10)
tb(s, 7.1, 5.95, 5.2, 0.7, "Ověřte, jestli to sedí s vaší zkušeností, případně přepište.", size=12,
   color=MUTED, italic=True)

# ================================================================ 12. UKAZKA
s = new_slide("Živá ukázka hry", notes=(
    "⏱ ~2:00 (živá hra)\n"
    "Scénář: hlavní menu → výběr levelu → postavit Kanón (100 zlata) → spustit vlnu → ukázat zlato a životy základny → "
    "otevřít upgrade menu a vylepšit věž → postavit Teslu / Railgun → ukázat endless režim a rekord.\n"
    "Před prezentací: notebook, nabíječka, hra zkompilovaná (Project → Export → Windows Desktop = Gridlock.exe) "
    "a vyzkoušená na jiném PC, záložní video."))
tb(s, 0.75, 1.5, 6, 0.4, "SCÉNÁŘ UKÁZKY", size=14, color=CYAN, bold=True, font=MONO)
demo = ["Hlavní menu a výběr levelu", "Postavit Kanón na blok u cesty (100 zlata)",
        "Spustit vlnu, sledovat zlato a životy základny", "Upgrade menu: vylepšit poškození / rychlost",
        "Přikoupit Teslu nebo Railgun proti těžšímu nepříteli", "Endless režim a uložený rekord"]
y = 1.95
for i, d in enumerate(demo):
    rect(s, 0.75, y, 6.5, 0.68, fill=PANEL, line=PANEL_LINE)
    tb(s, 0.85, y + 0.04, 0.6, 0.6, str(i + 1), size=22, color=MAG, bold=True, font=HEAD,
       anchor=MSO_ANCHOR.MIDDLE, align=PP_ALIGN.CENTER)
    tb(s, 1.5, y + 0.04, 5.65, 0.6, d, size=16, color=TEXT, anchor=MSO_ANCHOR.MIDDLE)
    y += 0.78
tb(s, 7.7, 1.5, 5, 0.4, "PŘED PREZENTACÍ", size=14, color=GOLD, bold=True, font=MONO)
panel(s, 7.7, 1.95, 4.85, 3.05, accent=GOLD)
chk = ["Notebook nabitý, zvuk zapnutý", "Gridlock.exe z exportu (Windows Desktop)",
       "Hra vyzkoušená na jiném PC", "Záložní video, kdyby něco selhalo", "Rozlišení 1920×1080"]
rich(s, 8.0, 2.05, 4.4, 2.9, [[("☐  ", 17, GOLD, True, BODY), (c, 16, TEXT, False, BODY)] for c in chk], space=9)
placeholder(s, 7.7, 5.2, 4.85, 1.5, hint="Kdo hraje a kdo komentuje? Z čeho hra poběží?", size=14)

# ================================================================ 13. ZAVER
s = prs.slides.add_slide(LAYOUT)
page["n"] += 1
s.background.fill.solid()
s.background.fill.fore_color.rgb = BG
for i in range(0, 14):
    rect(s, i, 0, 0.012, H, fill=GRID, line=None, shape=MSO_SHAPE.RECTANGLE)
for j in range(0, 8):
    rect(s, 0, j, W, 0.012, fill=GRID, line=None, shape=MSO_SHAPE.RECTANGLE)
t = s.shapes.title
t.left, t.top, t.width, t.height = Inches(0.7), Inches(0.9), Inches(8), Inches(1.2)
t.text_frame.text = "Díky za pozornost"
t.text_frame.vertical_anchor = MSO_ANCHOR.MIDDLE
t.text_frame.paragraphs[0].alignment = PP_ALIGN.LEFT
style_runs(t.text_frame.paragraphs[0], 54, CYAN, True, HEAD)
rect(s, 0.8, 0.8, 1.6, 0.09, fill=MAG, line=None, shape=MSO_SHAPE.RECTANGLE)
tb(s, 0.75, 2.1, 8, 0.6, "Otázky?", size=30, color=MAG, bold=True, font=HEAD)
tb(s, 0.75, 3.05, 7.5, 0.4, "TŘI VĚCI, KTERÉ SI ODNÁŠÍME", size=14, color=GOLD, bold=True, font=MONO)
placeholder(s, 0.75, 3.5, 7.5, 1.0, hint="1. největší poučení z projektu", size=14)
placeholder(s, 0.75, 4.6, 7.5, 0.8, hint="2.", size=14)
placeholder(s, 0.75, 5.5, 7.5, 0.8, hint="3.", size=14)
pic(s, "logo.png", 8.9, 0.9, h=3.6)
rect(s, 8.9, 4.75, 3.7, 1.0, fill=PANEL, line=PANEL_LINE)
rich(s, 9.05, 4.8, 3.45, 0.95, [[("Repozitář", 12, MUTED, False, MONO)],
                                [("github.com/JanuV08/GridLock", 14, CYAN, True, BODY)],
                                [("Tým Bahňáci 713", 12, MAG, False, MONO)]], space=1)
s.notes_slide.notes_text_frame.text = (
    "⏱ ~0:30\nShrnutí v jedné větě, 3 hlavní poučení a otázky od učitele.")

prs.save(OUT)
print("saved", OUT, "slides:", len(prs.slides))
