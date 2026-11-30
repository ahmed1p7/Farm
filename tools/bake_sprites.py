#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""يولّد كل رسومات لعبة Farm من الكود (بكسل آرت 32 لونًا) ويكتب tileset.tres.

الاستخدام:  python3 tools/bake_sprites.py
الخرائط الناتجة:
  assets/sprites/tiles_16.png   (4×3 خلايا 16×16)
  assets/sprites/props.png      (4 خلايا 16×32)
  assets/sprites/player.png     (4 إطارات × 3 اتجاهات، خلية 16×24)
  assets/ui/button_a.png        (32×32)
  assets/ui/icon.png            (128×128)
"""
import json
import os
import random

from PIL import Image

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
SPRITES_DIR = os.path.join(ROOT, "assets", "sprites")
UI_DIR = os.path.join(ROOT, "assets", "ui")
TILESET_DIR = os.path.join(ROOT, "assets", "tileset")

with open(os.path.join(ROOT, "palette.json"), "r", encoding="utf-8") as fh:
    RAW = json.load(fh)["colors"]
C = {name: tuple(int(h[i:i + 2], 16) for i in (1, 3, 5)) for name, h in RAW.items()}


def img(w, h):
    return Image.new("RGBA", (w, h), (0, 0, 0, 0))


def px(im, x, y, color):
    """يكتب بكسلًا واحدًا؛ اللون اسم من اللوحة أو tuple RGBA."""
    if 0 <= x < im.width and 0 <= y < im.height:
        c = C[color] if isinstance(color, str) else color
        im.putpixel((x, y), c)


def rect(im, x0, y0, x1, y1, color):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(im, x, y, color)


def ellipse(im, cx, cy, rx, ry, color):
    for y in range(int(cy - ry), int(cy + ry) + 1):
        for x in range(int(cx - rx), int(cx + rx) + 1):
            dx = (x + 0.5 - cx) / rx
            dy = (y + 0.5 - cy) / ry
            if dx * dx + dy * dy <= 1.0:
                px(im, x, y, color)


def outline(im, color="ink"):
    """حدود انتقائية: يملأ البكسلات الشفافة الملاصقة للرسم."""
    data = im.load()
    marks = []
    for y in range(im.height):
        for x in range(im.width):
            if data[x, y][3] == 0:
                for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < im.width and 0 <= ny < im.height and data[nx, ny][3] != 0:
                        marks.append((x, y))
                        break
    for x, y in marks:
        data[x, y] = C[color] + (255,)


def speckle(im, colors, n, seed):
    rng = random.Random(seed)
    for _ in range(n):
        x = rng.randrange(im.width)
        y = rng.randrange(im.height)
        px(im, x, y, rng.choice(colors))


# ---------------------------------------------------------------- الأرضيات
def tile_grass(variant):
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "grass")
    speckle(im, ["grass_dark"], 22, 100 + variant)
    speckle(im, ["grass_light"], 10, 200 + variant)
    if variant == 1:
        for (x, y) in [(3, 5), (11, 9), (6, 12)]:
            px(im, x, y, "leaf_dark")
            px(im, x, y - 1, "leaf")
    if variant == 2:
        px(im, 4, 6, "gold")
        px(im, 10, 11, "red")
        px(im, 4, 7, "leaf")
        px(im, 10, 12, "leaf")
    if variant == 3:
        for (x, y) in [(2, 4), (3, 4), (9, 7), (10, 7), (5, 13), (6, 13)]:
            px(im, x, y, "leaf_dark")
            px(im, x, y - 1, "grass_dark")
    return im


def tile_path(seed):
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "soil")
    speckle(im, ["sand"], 30, seed)
    speckle(im, ["soil_dark"], 12, seed + 1)
    rng = random.Random(seed)
    for x in range(16):
        if rng.random() < 0.5:
            px(im, x, 0, "soil_dark")
        if rng.random() < 0.5:
            px(im, x, 15, "soil_dark")
    return im


def tile_sand(seed):
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "sand")
    speckle(im, ["sand_dark"], 20, seed)
    speckle(im, ["paper"], 6, seed + 7)
    return im


def tile_soil():
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "soil_dark")
    for y in (2, 5, 8, 11, 14):
        rect(im, 0, y, 15, y + 1, "soil")
    speckle(im, ["bark_dark"], 8, 42)
    return im


def tile_water(frame):
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "navy")
    off = 0 if frame == 0 else 2
    for y in (3, 8, 13):
        for x in range((y + off) % 4, 16, 4):
            px(im, x, y, "blue")
            if (x + y) % 3 == 0:
                px(im, x + 1, y, "sky")
    speckle(im, ["foam"], 3, 50 + frame)
    return im


def tile_stone():
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "mist")
    for y in (7, 15):
        rect(im, 0, y, 15, y, "slate")
    rect(im, 7, 0, 7, 7, "slate")
    rect(im, 3, 8, 3, 15, "slate")
    rect(im, 11, 8, 11, 15, "slate")
    speckle(im, ["paper"], 6, 9)
    return im


def tile_wood():
    im = img(16, 16)
    rect(im, 0, 0, 15, 15, "plank")
    for y in (0, 5, 10, 15):
        rect(im, 0, y, 15, y, "bark_dark")
    for x in (4, 12):
        px(im, x, 2, "bark_dark")
        px(im, x + 3, 7, "bark_dark")
    speckle(im, ["soil"], 6, 3)
    return im


def bake_tiles():
    atlas = img(64, 48)
    for i in range(4):
        atlas.alpha_composite(tile_grass(i), (i * 16, 0))
    atlas.alpha_composite(tile_path(11), (0, 16))
    atlas.alpha_composite(tile_path(77), (16, 16))
    atlas.alpha_composite(tile_sand(31), (32, 16))
    atlas.alpha_composite(tile_soil(), (48, 16))
    atlas.alpha_composite(tile_water(0), (0, 32))
    atlas.alpha_composite(tile_water(1), (16, 32))
    atlas.alpha_composite(tile_stone(), (32, 32))
    atlas.alpha_composite(tile_wood(), (48, 32))
    return atlas


# ---------------------------------------------------------------- العناصر
def prop_tree():
    im = img(16, 32)
    # الجذع
    rect(im, 6, 20, 9, 30, "bark")
    rect(im, 8, 20, 9, 30, "bark_dark")
    rect(im, 5, 30, 6, 31, "bark_dark")
    rect(im, 9, 31, 10, 31, "bark_dark")
    # التاج
    ellipse(im, 8, 12, 6, 9, "leaf_dark")
    ellipse(im, 8, 10, 5, 7, "leaf")
    ellipse(im, 6, 7, 3, 4, "leaf_light")
    ellipse(im, 10, 15, 3, 4, "leaf_dark")
    outline(im, "ink")
    return im


def prop_rock():
    im = img(16, 32)
    ellipse(im, 8, 26, 5, 4, "slate")
    ellipse(im, 7, 25, 4, 3, "mist")
    px(im, 5, 23, "paper")
    px(im, 6, 23, "paper")
    px(im, 5, 24, "paper")
    ellipse(im, 11, 27, 3, 2, "shadow")
    outline(im, "ink")
    return im


def prop_bush():
    im = img(16, 32)
    ellipse(im, 8, 26, 6, 4, "leaf_dark")
    ellipse(im, 7, 25, 5, 3, "leaf")
    ellipse(im, 6, 24, 2, 2, "leaf_light")
    px(im, 10, 25, "red")
    px(im, 6, 27, "red")
    outline(im, "ink")
    return im


def prop_flower():
    im = img(16, 32)
    for (cx, cy, petal, center) in [(6, 28, "gold", "orange"), (10, 29, "red", "paper")]:
        px(im, cx, cy - 1, petal)
        px(im, cx, cy + 1, petal)
        px(im, cx - 1, cy, petal)
        px(im, cx + 1, cy, petal)
        px(im, cx, cy, center)
        px(im, cx, cy + 2, "leaf")
    return im


def bake_props():
    atlas = img(64, 32)
    atlas.alpha_composite(prop_tree(), (0, 0))
    atlas.alpha_composite(prop_rock(), (16, 0))
    atlas.alpha_composite(prop_bush(), (32, 0))
    atlas.alpha_composite(prop_flower(), (48, 0))
    return atlas


# ---------------------------------------------------------------- اللاعب
LEG_LIFT_L = [0, 1, 0, 0]
LEG_LIFT_R = [0, 0, 1, 0]


def player_frame(direction, s):
    """direction: down / side / up — s: 0 وقوف، 1-3 مشي."""
    im = img(16, 24)
    lift_l = LEG_LIFT_L[s]
    lift_r = LEG_LIFT_R[s]

    if direction == "down":
        # الرأس
        rect(im, 4, 0, 11, 1, "hair")
        rect(im, 4, 1, 11, 2, "hair")
        rect(im, 4, 3, 11, 8, "skin")
        px(im, 4, 3, "hair")
        px(im, 11, 3, "hair")
        px(im, 6, 5, "ink")
        px(im, 9, 5, "ink")
        px(im, 5, 7, "skin_dark")
        px(im, 10, 7, "skin_dark")
        # البدن
        rect(im, 4, 9, 11, 15, "blue")
        rect(im, 3, 10, 3, 14, "blue")
        rect(im, 12, 10, 12, 14, "blue")
        px(im, 3, 15, "skin")
        px(im, 12, 15, "skin")
        rect(im, 4, 15, 11, 15, "ink")
        # الأرجل
        rect(im, 4, 16, 6, 20 + lift_l, "shadow")
        rect(im, 9, 16, 11, 20 + lift_r, "shadow")
        rect(im, 4, 21 + lift_l, 6, 22 + lift_l, "bark_dark")
        rect(im, 9, 21 + lift_r, 11, 22 + lift_r, "bark_dark")
    elif direction == "side":
        # الرأس (نظرة لليمين)
        rect(im, 4, 0, 11, 2, "hair")
        rect(im, 4, 3, 6, 7, "hair")
        rect(im, 7, 3, 11, 8, "skin")
        px(im, 10, 5, "ink")
        px(im, 11, 6, "skin_dark")
        # البدن
        rect(im, 5, 9, 11, 15, "blue")
        rect(im, 6, 10, 7, 12, "blue")
        swing = [0, -1, 0, 1][s]
        px(im, 8, 14 + swing, "skin")
        rect(im, 5, 15, 11, 15, "ink")
        # الأرجل: وقوف أو خطوة
        if s in (0, 2):
            rect(im, 6, 16, 8, 20, "shadow")
            rect(im, 9, 16, 11, 20, "shadow")
            rect(im, 6, 21, 8, 22, "bark_dark")
            rect(im, 9, 21, 11, 22, "bark_dark")
        elif s == 1:
            rect(im, 4, 16, 6, 20, "shadow")
            rect(im, 9, 16, 11, 20, "shadow")
            rect(im, 4, 21, 6, 22, "bark_dark")
            rect(im, 9, 20, 11, 22, "bark_dark")
        else:
            rect(im, 6, 16, 8, 20, "shadow")
            rect(im, 10, 16, 12, 20, "shadow")
            rect(im, 6, 21, 8, 22, "bark_dark")
            rect(im, 10, 21, 12, 22, "bark_dark")
    else:  # up
        # مؤخرة الرأس كلها شعر
        rect(im, 4, 0, 11, 1, "hair")
        rect(im, 4, 1, 11, 8, "hair")
        rect(im, 5, 1, 8, 2, "shadow")
        # البدن مع حقيبة ظهر
        rect(im, 4, 9, 11, 15, "blue")
        rect(im, 3, 10, 3, 14, "blue")
        rect(im, 12, 10, 12, 14, "blue")
        px(im, 3, 15, "skin")
        px(im, 12, 15, "skin")
        rect(im, 6, 10, 9, 13, "bark")
        px(im, 6, 9, "ink")
        px(im, 9, 9, "ink")
        rect(im, 4, 15, 11, 15, "ink")
        # الأرجل
        rect(im, 4, 16, 6, 20 + lift_l, "shadow")
        rect(im, 9, 16, 11, 20 + lift_r, "shadow")
        rect(im, 4, 21 + lift_l, 6, 22 + lift_l, "bark_dark")
        rect(im, 9, 21 + lift_r, 11, 22 + lift_r, "bark_dark")
    return im


def bake_player():
    atlas = img(64, 72)
    rows = {"down": 0, "side": 1, "up": 2}
    for direction, row in rows.items():
        for s in range(4):
            atlas.alpha_composite(player_frame(direction, s), (s * 16, row * 24))
    return atlas


# ---------------------------------------------------------------- الواجهة
LETTER_A = ["01110", "10001", "10001", "11111", "10001", "10001", "10001"]


def make_button():
    im = img(32, 32)
    ellipse(im, 16, 16, 13, 13, (26, 28, 44, 190))
    ellipse(im, 16, 16, 10, 10, (51, 60, 87, 170))
    ox, oy = 13, 12
    for ry, row in enumerate(LETTER_A):
        for rx, ch in enumerate(row):
            if ch == "1":
                px(im, ox + rx, oy + ry, (244, 244, 244, 230))
    return im


def make_icon():
    im = img(128, 128)
    rect(im, 0, 0, 127, 127, "grass")
    speckle(im, ["grass_dark"], 160, 5)
    # شمس
    ellipse(im, 102, 26, 12, 12, "gold")
    ellipse(im, 102, 26, 8, 8, "paper")
    # إطار داكن
    rect(im, 0, 0, 127, 3, "ink")
    rect(im, 0, 124, 127, 127, "ink")
    rect(im, 0, 0, 3, 127, "ink")
    rect(im, 124, 0, 127, 127, "ink")
    # شجرة كبيرة ×3
    tree = prop_tree().resize((48, 96), Image.NEAREST)
    im.alpha_composite(tree, (40, 28))
    bush = prop_bush().resize((32, 64), Image.NEAREST)
    im.alpha_composite(bush, (8, 62))
    flower = prop_flower().resize((32, 64), Image.NEAREST)
    im.alpha_composite(flower, (86, 62))
    return im


# ---------------------------------------------------------------- TileSet
def write_tileset():
    lines = [
        '[gd_resource type="TileSet" load_steps=3 format=3]',
        "",
        '[ext_resource type="Texture2D" path="res://assets/sprites/tiles_16.png" id="1_tiles"]',
        "",
        '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_main"]',
        'texture = ExtResource("1_tiles")',
        "texture_region_size = Vector2i(16, 16)",
    ]
    for y in range(3):
        for x in range(4):
            lines.append("%d:%d/0 = 0" % (x, y))
    lines += [
        "",
        "[resource]",
        "tile_size = Vector2i(16, 16)",
        'sources/0 = SubResource("TileSetAtlasSource_main")',
        "",
    ]
    os.makedirs(TILESET_DIR, exist_ok=True)
    with open(os.path.join(TILESET_DIR, "tileset.tres"), "w", encoding="utf-8") as fh:
        fh.write("\n".join(lines))


def main():
    os.makedirs(SPRITES_DIR, exist_ok=True)
    os.makedirs(UI_DIR, exist_ok=True)

    outputs = {
        os.path.join(SPRITES_DIR, "tiles_16.png"): bake_tiles(),
        os.path.join(SPRITES_DIR, "props.png"): bake_props(),
        os.path.join(SPRITES_DIR, "player.png"): bake_player(),
        os.path.join(UI_DIR, "button_a.png"): make_button(),
        os.path.join(UI_DIR, "icon.png"): make_icon(),
    }
    for path, image in outputs.items():
        image.save(path)
        print("saved %s (%dx%d)" % (os.path.relpath(path, ROOT), image.width, image.height))

    write_tileset()
    print("saved assets/tileset/tileset.tres")

    # ورقة معاينة للفحص البصري (خارج المستودع)
    sheet = img(256, 700)
    sheet.alpha_composite(bake_tiles().resize((256, 192), Image.NEAREST), (0, 10))
    sheet.alpha_composite(bake_props().resize((256, 128), Image.NEAREST), (0, 220))
    sheet.alpha_composite(bake_player().resize((256, 288), Image.NEAREST), (0, 360))
    bg = Image.new("RGBA", sheet.size, (40, 44, 66, 255))
    bg.alpha_composite(sheet)
    out = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "..", "scripts", "_contact_sheet.png")
    out = os.path.normpath(out)
    bg.save(out)
    print("preview sheet ->", out)


if __name__ == "__main__":
    main()
