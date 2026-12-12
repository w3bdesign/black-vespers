"""Regenerate combat sheets from the original pixel sprites with Python and Pillow."""
from pathlib import Path
from PIL import Image, ImageDraw

ART = Path(__file__).resolve().parents[1] / "art"
INK, GOLD, WHITE = "#130f20", "#d49848", "#fff4ce"
COLORS = ["#a3dfff", "#abf58e", "#ffe471", "#ff7751", "#e2ceff", "#64f5c9"]


def pose(kind, index):
    actor = Image.open(ART / f"{min(3 + kind, 6) if kind < 5 else 7}.png").convert("RGBA")
    # Cut the old staff and hands away from the robe.
    actor.paste((0, 0, 0, 0), (5, 8, 15, 27))
    actor.paste((0, 0, 0, 0), (8, 24, 12, 67))
    actor.paste((0, 0, 0, 0), (4, 40, 15, 55))
    actor.paste((0, 0, 0, 0), (49, 40, 60, 55))
    image = Image.new("RGBA", (96, 96))
    d = ImageDraw.Draw(image)
    color = COLORS[kind]
    dx = [0, -2, 2, -4, 3, 6, 2][index]
    dy = [0, -2, -2, 2, -3, 4, 2][index]
    image.alpha_composite(actor.crop((0, 55, 64, 80)), (16, 71))
    for side in [-1, 1]:
        foot = 47 + side * 12
        lift = 4 if (index == 1 and side == 1) or (index == 2 and side == -1) else 0
        d.rectangle((foot - 5, 83 - lift, foot + 6, 91 - lift), INK)
        d.line((foot - 4, 88 - lift, foot + 4, 88 - lift), GOLD)
    image.alpha_composite(actor.crop((0, 0, 64, 59)), (16 + dx, 16 + dy))
    for side in [-1, 1]:
        x, y = 47 + 20 * side + dx, 64 + dy
        if side == -1:
            x, y = [(26, 63), (30, 60), (22, 65), (17, 40), (26, 30), (59, 54), (48, 69)][index]
        if kind in (1, 2, 3) and index >= 3:
            x = 47 + side * [31, 17, 7, 16][index - 3]
            y = [40, 23, 55, 62][index - 3]
        shoulder = (47 + side * 16 + dx, 49 + dy)
        for width, stroke in [(13, INK), (9, "#524559"), (3, GOLD)]:
            d.line([shoulder, (x, y)], stroke, width)
        if side == -1 and kind not in (1, 2, 3):
            end = [(18, 32), (22, 28), (15, 33), (3, 12), (46, 2), (90, 36), (80, 72)][index]
            for width, stroke in [(8, INK), (5, color), (2, WHITE)]:
                d.line([(x, y), end], stroke, width)
            if index == 5:
                d.arc((4, 0, 92, 64), 0, 153, color, 5)
                d.arc((5, 1, 91, 63), 0, 140, WHITE, 2)
        d.rectangle((x - 5, y - 5, x + 5, y + 5), INK, GOLD)
        d.rectangle((x - 2, y - 3, x + 2, y + 2), color)
    if kind in (1, 2, 3) and index in (3, 4, 5):
        y = [38, 16, 53][index - 3]
        size = [6, 14, 11][index - 3]
        d.ellipse((47 - size, y - size, 47 + size, y + size), INK, color, 2)
        d.polygon([(47, y - size), (55, y), (47, y + size), (39, y)], color)
        d.line((47, y - 4, 47, y + 4), WHITE, 3)
    return image


for kind, color in enumerate(COLORS):
    sheet = Image.new("RGBA", (96 * 7, 96))
    for i in range(7):
        sheet.alpha_composite(pose(kind, i), (96 * i, 0))
    sheet.save(ART / f"combat{kind}.png")
    if kind in (1, 2, 3):
        bolt = Image.new("RGBA", (24, 24))
        draw = ImageDraw.Draw(bolt)
        draw.ellipse((2, 2, 21, 21), INK, color, 2)
        draw.polygon([(12, 0), (17, 12), (12, 23), (7, 12)], color)
        draw.ellipse((9, 9, 15, 15), WHITE)
        bolt.save(ART / f"bolt{kind}.png")
