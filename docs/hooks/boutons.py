"""Images générées par l'application dans le guide : boutons et champs.

1. Remplace les boutons du guide par de vraies images de ces boutons. Dans le
   Markdown, un bouton s'écrit :

       <span class="bouton bouton-plein"><span class="mi">check</span> Créer</span>

   L'icône est en tête ; pour une icône après le libellé, on l'écrit après :

       <span class="bouton bouton-texte">Suivant <span class="mi">chevron_right</span></span>

   Les images sont générées par la vraie application (outil
   kapsuivi/tool/captures_guide, test boutons_test.dart) dans docs/assets/boutons/.
   Si l'image d'un bouton n'existe pas encore, le texte d'origine est conservé
   et le CSS (assets/css/style.css) en dessine une imitation.

2. Fixe la largeur des captures de champs (docs/assets/champs/, rendues à 2
   pixels par pixel logique) : ![alt](chemin/champ-x.png){ .champ-img } devient
   { .champ-img width="N" }, N étant la moitié de la largeur de l'image.

Ce module sert aussi à l'outil de génération (extraire_boutons.py) : les
identifiants d'images doivent rester identiques des deux côtés.
"""

import hashlib
import os
import re
import struct
import unicodedata

# <span class="bouton bouton-xxx">[<span class="mi">icone</span>] Libellé [<span class="mi">icone</span>]</span>
MOTIF = re.compile(
    r'<span class="(?P<cls>bouton[^"]*|onglet)">'
    r'(?:<span class="mi">(?P<icone>[^<]*)</span>)?'
    r"\s*(?P<libelle>[^<]*?)\s*"
    r'(?:<span class="mi">(?P<icone_fin>[^<]*)</span>\s*)?'
    r"</span>"
)

# Les images sont rendues à 3 pixels par pixel logique, affichées à 90 %.
RATIO_RENDU = 3
ECHELLE = 0.9

ALT_ICONES = {
    "more_vert": "Menu ⋮",
    "star_border": "Étoile",
    "edit": "Modifier",
    "content_copy": "Dupliquer",
    "delete": "Supprimer",
    "delete_outline": "Supprimer",
    "send": "Envoyer",
    "add": "Ajouter",
    "add_circle_outline": "Ajouter",
    "assignment_ind": "Fiche patient",
    "push_pin": "Épingle",
    "arrow_downward": "Inverser l'ordre",
    "arrow_upward": "Inverser l'ordre",
}


def variante(cls: str) -> str:
    """Nom court de la variante : plein, action, contour, texte, fab, icone,
    segment, segment-actif, menu, onglet ou tonal (bouton sans variante)."""
    mots = cls.split()
    if mots == ["onglet"]:
        return "onglet"
    autres = [m.removeprefix("bouton-") for m in mots if m != "bouton"]
    return "-".join(autres) if autres else "tonal"


def _slug(texte: str) -> str:
    texte = unicodedata.normalize("NFKD", texte).encode("ascii", "ignore").decode()
    return re.sub(r"[^a-z0-9]+", "-", texte.lower()).strip("-")[:36]


def identifiant(cls: str, icone: str, libelle: str, fin: bool = False) -> str:
    v = variante(cls)
    cle = f"{v}|{icone or ''}|{libelle}" + ("|fin" if fin else "")
    court = hashlib.sha1(cle.encode("utf-8")).hexdigest()[:6]
    parties = [v, _slug(icone or ""), _slug(libelle), "fin" if fin else "", court]
    return "-".join(p for p in parties if p)


def _lire(m):
    """(cls, icone, libelle, icone_en_fin) d'une correspondance du motif."""
    fin = bool(m.group("icone_fin"))
    icone = m.group("icone_fin") if fin else (m.group("icone") or "")
    return m.group("cls"), icone, m.group("libelle"), fin


def boutons_de(markdown: str):
    """Itère (cls, icone, libelle, icone_en_fin) pour chaque bouton du texte."""
    for m in MOTIF.finditer(markdown):
        yield _lire(m)


def _taille_png(chemin: str):
    with open(chemin, "rb") as f:
        entete = f.read(24)
    if entete[:8] != b"\x89PNG\r\n\x1a\n":
        return None
    return struct.unpack(">II", entete[16:24])


def _html(markdown: str, page, docs_dir: str) -> str:
    # L'URL de la page (et non son fichier source) fixe le préfixe : avec des URL
    # en dossiers, utilisation/patients.md est servi sous utilisation/patients/.
    segments = [s for s in page.url.split("/") if s]
    en_dossier = page.url == "" or page.url.endswith("/")
    prefixe = "../" * (len(segments) if en_dossier else len(segments) - 1)

    def remplace(m):
        cls, icone, libelle, fin = _lire(m)
        ident = identifiant(cls, icone, libelle, fin)
        relatif = f"assets/boutons/{ident}.png"
        chemin = os.path.join(docs_dir, *relatif.split("/"))
        taille = _taille_png(chemin) if os.path.exists(chemin) else None
        if taille is None:
            return m.group(0)
        largeur = round(taille[0] / RATIO_RENDU * ECHELLE)
        hauteur = round(taille[1] / RATIO_RENDU * ECHELLE)
        alt = libelle or ALT_ICONES.get(icone, icone.replace("_", " "))
        alt = alt.replace('"', "&quot;")
        return (
            f'<img class="btn btn-{variante(cls)}" src="{prefixe}{relatif}" '
            f'alt="{alt}" width="{largeur}" height="{hauteur}">'
        )

    return MOTIF.sub(remplace, markdown)


CHAMP = re.compile(
    r"(!\[[^\]]*\]\([^)]*assets/champs/(?P<nom>[\w-]+)\.png\))\{ \.champ-img \}"
)
RATIO_CHAMPS = 2


def _champs(markdown: str, docs_dir: str) -> str:
    def remplace(m):
        chemin = os.path.join(docs_dir, "assets", "champs", m.group("nom") + ".png")
        taille = _taille_png(chemin) if os.path.exists(chemin) else None
        if taille is None:
            return m.group(0)
        return f'{m.group(1)}{{ .champ-img width="{round(taille[0] / RATIO_CHAMPS)}" }}'

    return CHAMP.sub(remplace, markdown)


def on_page_markdown(markdown, page, config, files):
    return _champs(_html(markdown, page, config["docs_dir"]), config["docs_dir"])