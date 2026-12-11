"""Liste les boutons cités dans le guide, pour que le test boutons_test.dart en
génère les images (docs/assets/boutons/).

Usage, depuis la racine du dépôt :

    python kapsuivi/tool/captures_guide/extraire_boutons.py
    cd kapsuivi && flutter test tool/captures_guide/boutons_test.dart

L'icône d'un bouton s'écrit dans le guide par son nom Material (add, save…) ;
la variante « contour » (_outlined) est choisie si elle existe, comme dans
l'application.
"""

import json
import re
import sys
from pathlib import Path
from urllib.parse import unquote, urlparse
from urllib.request import url2pathname

RACINE = Path(__file__).resolve().parents[3]
sys.path.insert(0, str(RACINE / "docs" / "hooks"))
import boutons  # noqa: E402  (module partagé avec MkDocs)


def codepoints_material() -> dict:
    config = json.loads(
        (RACINE / "kapsuivi" / ".dart_tool" / "package_config.json").read_text("utf-8")
    )
    flutter = next(p for p in config["packages"] if p["name"] == "flutter")
    racine_flutter = Path(url2pathname(unquote(urlparse(flutter["rootUri"]).path)))
    icons = (racine_flutter / "lib" / "src" / "material" / "icons.dart").read_text("utf-8")
    motif = re.compile(r"static const IconData (\w+) = IconData\(\s*0x([0-9a-fA-F]+)")
    return {m.group(1): int(m.group(2), 16) for m in motif.finditer(icons)}


def main() -> None:
    codes = codepoints_material()
    entrees = {}
    manquantes = set()
    for md in sorted((RACINE / "docs").rglob("*.md")):
        texte = md.read_text("utf-8")
        for cls, icone, libelle, fin in boutons.boutons_de(texte):
            ident = boutons.identifiant(cls, icone, libelle, fin)
            code = None
            if icone:
                code = codes.get(f"{icone}_outlined", codes.get(icone))
                if code is None:
                    manquantes.add(icone)
            entrees[ident] = {
                "id": ident,
                "variante": boutons.variante(cls),
                "icone": icone,
                "codepoint": code,
                "libelle": libelle,
                "iconeEnFin": fin,
            }
    sortie = RACINE / "kapsuivi" / "tool" / "captures_guide" / "boutons.json"
    sortie.write_text(
        json.dumps(list(entrees.values()), ensure_ascii=False, indent=1), "utf-8"
    )
    print(f"{len(entrees)} boutons -> {sortie}")
    if manquantes:
        print("Icônes introuvables (affichées sans icône) :", ", ".join(sorted(manquantes)))


if __name__ == "__main__":
    main()