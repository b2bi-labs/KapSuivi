"""Assemble le diaporama GIF de la page d'accueil du guide à partir des captures.

Usage, depuis la racine du dépôt (Pillow requis : pip install pillow) :

    python kapsuivi/tool/captures_guide/creer_diaporama.py

Les images viennent de docs/assets/captures/ (voir README.md de ce dossier).
Le GIF est écrit dans docs/assets/img/apercu-kapsuivi.gif.
"""

from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

RACINE = Path(__file__).resolve().parents[3]
CAPTURES = RACINE / "docs" / "assets" / "captures"
SORTIE = RACINE / "docs" / "assets" / "img" / "apercu-kapsuivi.gif"
POLICE = RACINE / "kapsuivi" / "assets" / "fonts" / "Roboto-Bold.ttf"

# Cinq écrans maximum : (capture, légende).
ECRANS = [
    ("patients-liste", "Vos patients, à portée de main"),
    ("traitement-memo", "Un tableau de bord pour chaque traitement"),
    ("bilan-realisation", "Des bilans remplis au fil des séances"),
    ("documents", "Les bilans à finaliser ou à envoyer, en un coup d'œil"),
    ("editeur-modele", "Vos propres modèles de bilan"),
]

LARGEUR = 960
BANDEAU = 64
COULEUR_BANDEAU = (0, 95, 115)  # primary #005F73
DUREE_MS = 3200


def image(nom: str, legende: str) -> Image.Image:
    capture = Image.open(CAPTURES / f"{nom}.png").convert("RGB")
    hauteur = round(capture.height * LARGEUR / capture.width)
    capture = capture.resize((LARGEUR, hauteur), Image.LANCZOS)
    cadre = Image.new("RGB", (LARGEUR, hauteur + BANDEAU), COULEUR_BANDEAU)
    cadre.paste(capture, (0, 0))
    dessin = ImageDraw.Draw(cadre)
    police = ImageFont.truetype(str(POLICE), 26)
    boite = dessin.textbbox((0, 0), legende, font=police)
    x = (LARGEUR - (boite[2] - boite[0])) // 2
    y = hauteur + (BANDEAU - (boite[3] - boite[1])) // 2 - boite[1]
    dessin.text((x, y), legende, font=police, fill=(255, 255, 255))
    # Palette propre à chaque image, sans tramage (garde les petits points de couleur).
    return cadre.quantize(colors=256, method=Image.MEDIANCUT, dither=Image.NONE)


def main() -> None:
    cadres = [image(nom, legende) for nom, legende in ECRANS]
    SORTIE.parent.mkdir(parents=True, exist_ok=True)
    cadres[0].save(
        SORTIE,
        save_all=True,
        append_images=cadres[1:],
        duration=DUREE_MS,
        loop=0,
        optimize=True,
        disposal=1,
    )
    print(f"{SORTIE} : {SORTIE.stat().st_size / 1024:.0f} Ko, {len(cadres)} images")


if __name__ == "__main__":
    main()
