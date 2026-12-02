# Découpe une planche d'objets générée avec son fond transparent (Higgsfield, gpt_image_2_6) en photos carrées de 512 px,
# au format de ios/PearlInc/Art/PearlPhotos et FindPhotos (objet centré, 88 % du carré, fond transparent).
# On garde la transparence de la planche (perles translucides comprises) ; si le modèle a rendu un fond noir plein, on le
# retire depuis les bords. On
# repère les objets eux-mêmes (le modèle ne respecte pas la grille au pixel près) : les plus gros, dans l'ordre de lecture.
# usage : python3 -P -E scripts/lagons-planches/decoupe.py planche.png dossier nom1,nom2,nom3,nom4 [lignes]
#         (« - » saute un objet ; lignes = nombre de rangées de la planche, 2 par défaut)
import sys
from PIL import Image, ImageChops, ImageFilter
src, out, names = sys.argv[1], sys.argv[2], sys.argv[3].split(',')
rows = int(sys.argv[4]) if len(sys.argv) > 4 else 2
SIZE, FILL, FLOOR, N = 512, 0.88, 20, 256   # FLOOR : voile presque transparent autour des objets, effacé ; N : grille de repérage
im = Image.open(src).convert('RGBA')
alpha = im.getchannel('A').point(lambda a: 0 if a < FLOOR else min(255, (a - FLOOR) * 255 // (255 - FLOOR)))
if im.getchannel('A').getextrema()[0] > 250:
    # Planche rendue sur fond noir plein : le fond est le noir qu'on atteint depuis le bord ; un objet reste plein
    # (ses parties sombres aussi), sauf ses vrais trous (noir pur enfermé et assez grand : anse, bracelet).
    M, DARK, HOLE = im.width // 2, 14, 0.0015
    r, g, b, _ = im.resize((M, M), Image.BOX).split()
    dark = [v <= DARK for v in ImageChops.lighter(ImageChops.lighter(r, g), b).tobytes()]
    def spread(seeds, seen):
        stack, cells = list(seeds), []
        while stack:
            p = stack.pop(); cells.append(p)
            x, y = p % M, p // M
            for q in (p - 1 if x else -1, p + 1 if x < M - 1 else -1, p - M if y else -1, p + M if y < M - 1 else -1):
                if q >= 0 and dark[q] and not seen[q]:
                    seen[q] = 1; stack.append(q)
        return cells
    seen = bytearray(M * M)
    border = [p for p in range(M * M) if (p % M in (0, M - 1) or p // M in (0, M - 1)) and dark[p]]
    for p in border: seen[p] = 1
    clear = spread(border, seen)
    for p in range(M * M):
        if dark[p] and not seen[p]:
            seen[p] = 1
            hole = spread([p], seen)
            if len(hole) >= HOLE * M * M: clear += hole
    solid = bytearray(b'\xff') * (M * M)
    for p in clear: solid[p] = 0
    alpha = (Image.frombytes('L', (M, M), bytes(solid)).resize(im.size, Image.BILINEAR)
             .filter(ImageFilter.MinFilter(5)).filter(ImageFilter.GaussianBlur(1.2)))   # liseré noir du bord rogné
small = list(alpha.resize((N, N), Image.BOX).point(lambda a: 1 if a > 60 else 0).tobytes())
label, blobs = [0] * (N * N), []
for start in range(N * N):                  # objets = taches d'un seul tenant sur la grille de repérage
    if not small[start] or label[start]: continue
    label[start] = len(blobs) + 1
    stack, cells = [start], []
    while stack:
        p = stack.pop(); cells.append(p)
        x, y = p % N, p // N
        for q in (p - 1 if x else -1, p + 1 if x < N - 1 else -1, p - N if y else -1, p + N if y < N - 1 else -1):
            if q >= 0 and small[q] and not label[q]:
                label[q] = label[start]; stack.append(q)
    blobs.append(cells)
blobs = sorted(blobs, key=len, reverse=True)[:len(names)]
assert len(blobs) == len(names), f'{len(blobs)} objets trouvés, {len(names)} attendus'
centre = lambda cells: (sum(p // N for p in cells) / len(cells), sum(p % N for p in cells) / len(cells))
blobs.sort(key=lambda cells: (int(centre(cells)[0] * rows / N), centre(cells)[1]))   # rangée, puis colonne
k = im.width / N
for name, cells in zip(names, blobs):
    if name == '-': continue
    xs, ys = [p % N for p in cells], [p // N for p in cells]
    assert min(xs) > 0 and min(ys) > 0 and max(xs) < N - 1 and max(ys) < N - 1, f'{name} : l\'objet touche le bord de la planche'
    mask = Image.new('L', (N, N), 0)
    data = [0] * (N * N)
    for p in cells: data[p] = 255
    mask.putdata(data)
    mask = mask.filter(ImageFilter.MaxFilter(5)).resize(im.size, Image.BILINEAR).point(lambda a: 255 if a > 0 else 0)
    obj = im.copy(); obj.putalpha(ImageChops.multiply(alpha, mask))   # sans les voisins ni les points perdus
    obj = obj.crop(obj.getchannel('A').getbbox())
    scale = SIZE * FILL / max(obj.size)
    obj = obj.resize((max(1, round(obj.width * scale)), max(1, round(obj.height * scale))), Image.LANCZOS)
    card = Image.new('RGBA', (SIZE, SIZE), (0, 0, 0, 0))
    card.paste(obj, ((SIZE - obj.width) // 2, (SIZE - obj.height) // 2))
    card.save(f'{out}/{name}.png')
    print(name, obj.size)
