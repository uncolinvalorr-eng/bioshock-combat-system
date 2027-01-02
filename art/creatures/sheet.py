"""Puts the rendered pictures into one sheet: python sheet.py <build folder> <sheet.jpg>"""
import sys

from PIL import Image, ImageDraw

names = ["Bear", "GoldenBear", "Imp", "Spitter", "Brute", "Bomber"]
views = ["front", "side", "game"]
SIZE = 400
sheet = Image.new("RGB", (SIZE * len(names), SIZE * len(views)))
for column, name in enumerate(names):
    for row, view in enumerate(views):
        picture = Image.open(f"{sys.argv[1]}/{name}_{view}.png").convert("RGB").resize((SIZE, SIZE))
        sheet.paste(picture, (column * SIZE, row * SIZE))
    ImageDraw.Draw(sheet).text((column * SIZE + 12, 10), name, fill="white", font_size=26)
sheet.save(sys.argv[2], quality=88)
