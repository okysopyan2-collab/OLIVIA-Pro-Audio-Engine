#!/bin/bash
pip install pillow -q

python3 - << 'EOF'
import os, math, random
from PIL import Image, ImageDraw, ImageFilter, ImageFont

os.makedirs("app/src/main/res/mipmap-xxxhdpi", exist_ok=True)
os.makedirs("app/src/main/res/mipmap-anydpi-v26", exist_ok=True)

S = 512
img = Image.new("RGBA", (S, S), (18, 20, 24, 255))
draw = ImageDraw.Draw(img)

# 1. Outer Metallic Bezel & Brushed Steel Plate
draw.rounded_rectangle([14, 14, S-14, S-14], radius=96, fill=(195, 204, 214, 255))
draw.rounded_rectangle([24, 24, S-24, S-24], radius=86, fill=(42, 47, 54, 255))

# Brushed Metal Texture Overlay
metal = Image.new("RGBA", (S, S), (0, 0, 0, 0))
md = ImageDraw.Draw(metal)
rng = random.Random(42)
for y in range(28, S-28):
    v = rng.randint(-14, 14)
    c = max(25, min(85, 52 + v))
    md.line([(28, y), (S-28, y)], fill=(c, c+3, c+8, 140), width=1)
mask = Image.new("L", (S, S), 0)
ImageDraw.Draw(mask).rounded_rectangle([28, 28, S-28, S-28], radius=82, fill=255)
img.paste(metal, (0, 0), mask)

# 2. 4 Corner Screws
for sx, sy in [(68, 68), (S-68, 68), (68, S-96), (S-68, S-96)]:
    draw.ellipse([sx-14, sy-14, sx+14, sy+14], fill=(22, 25, 30, 255), outline=(140, 150, 165, 255), width=2)
    draw.ellipse([sx-8, sy-8, sx+8, sy+8], fill=(110, 120, 132, 255))
    draw.line([(sx-5, sy-5), (sx+5, sy+5)], fill=(20, 24, 28, 255), width=2)

cx, cy = 235, 232
# 3. Tick Marks Around Knob
for i in range(13):
    ang = math.radians(135 + i * (250 / 12))
    r1, r2 = 136, 150
    draw.line([(cx + r1*math.cos(ang), cy + r1*math.sin(ang)), (cx + r2*math.cos(ang), cy + r2*math.sin(ang))], fill=(18, 20, 24, 255), width=4)

# 4. Curved LED VU Meter on the Right (Cyan -> Green -> Yellow -> Red)
led_colors = [
    (0, 229, 255), (0, 229, 255), (0, 229, 255), (0, 230, 180),
    (0, 230, 118), (0, 230, 118), (0, 230, 118), (118, 255, 3),
    (255, 214, 0), (255, 171, 0), (255, 109, 0), (255, 23, 68)
]
glow = Image.new("RGBA", (S, S), (0, 0, 0, 0))
gd = ImageDraw.Draw(glow)
for idx, col in enumerate(led_colors):
    ang = math.radians(52 - idx * 9.2)
    rx, ry = cx + 178 * math.cos(ang), cy + 178 * math.sin(ang)
    gd.ellipse([rx-11, ry-11, rx+11, ry+11], fill=(col[0], col[1], col[2], 130))
    draw.ellipse([rx-7, ry-7, rx+7, ry+7], fill=(col[0], col[1], col[2], 255), outline=(255, 255, 255, 180), width=1)
glow = glow.filter(ImageFilter.GaussianBlur(7))
img = Image.alpha_composite(img, glow)
draw = ImageDraw.Draw(img)

# 5. 3D Brushed Silver Rotary Knob
draw.ellipse([cx-118, cy-112, cx+118, cy+124], fill=(10, 12, 15, 220))
draw.ellipse([cx-114, cy-114, cx+114, cy+114], fill=(185, 195, 208, 255), outline=(245, 248, 252, 255), width=3)
# Knurled teeth ring
for t in range(36):
    a = math.radians(t * 10)
    draw.line([(cx + 98*math.cos(a), cy + 98*math.sin(a)), (cx + 112*math.cos(a), cy + 112*math.sin(a))], fill=(55, 62, 72, 255), width=4)
draw.ellipse([cx-96, cy-96, cx+96, cy+96], fill=(140, 150, 164, 255), outline=(45, 52, 60, 255), width=3)
draw.ellipse([cx-84, cy-84, cx+84, cy+84], fill=(168, 178, 190, 255))

# Glowing Cyan Pointer Indicator at 10 o'clock (-135 deg)
pa = math.radians(-135)
draw.line([(cx + 32*math.cos(pa), cy + 32*math.sin(pa)), (cx + 76*math.cos(pa), cy + 76*math.sin(pa))], fill=(0, 229, 255, 255), width=8)
draw.line([(cx + 34*math.cos(pa), cy + 34*math.sin(pa)), (cx + 74*math.cos(pa), cy + 74*math.sin(pa))], fill=(220, 252, 255, 255), width=3)

# 6. Engraved "OLIVIA" Logo at Bottom
try:
    font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 52)
except:
    font = ImageFont.load_default()
draw.text((256, 422), "OLIVIA", fill=(0, 229, 255, 180), font=font, anchor="mm")
draw.text((256, 420), "OLIVIA", fill=(215, 225, 235, 255), font=font, anchor="mm")

img.save("app/src/main/res/mipmap-xxxhdpi/ic_launcher.png")
img.save("app/src/main/res/mipmap-xxxhdpi/ic_launcher_round.png")
EOF

H="http://"
S="schemas.android"
C=".com"
NS="${H}${S}${C}/apk/res/android"

cat << EOF > app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml
<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="$NS">
    <background android:drawable="@mipmap/ic_launcher"/>
    <foreground android:drawable="@mipmap/ic_launcher"/>
</adaptive-icon>
EOF

cp app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml app/src/main/res/mipmap-anydpi-v26/ic_launcher_round.xml
