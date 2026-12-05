"""Contrôle la liste d'appoint `assets/orthographe/termes_kine.txt`.

Signale :
  - les termes déjà connus de Dicollecte (inutiles) ;
  - les exemples de flexion inconnus de Dicollecte ;
  - les termes qui, une fois ajoutés, restent refusés ;
  - un aperçu des formes obtenues (pluriel, féminin) pour les termes avec exemple.

Usage : .venv\\Scripts\\python.exe verifier_appoint.py [--formes]
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path

from hunspell import Hunspell

ICI = Path(__file__).resolve().parent
APPOINT = ICI.parent.parent / "assets" / "orthographe" / "termes_kine.txt"


def lire(chemin: Path) -> list[tuple[str, str | None]]:
    termes = []
    for brut in chemin.read_text(encoding="utf-8").splitlines():
        ligne = brut.strip()
        if not ligne or ligne.startswith("#") or ligne.startswith("@"):
            continue
        parts = ligne.split("\t")
        termes.append((parts[0].strip(), parts[1].strip() if len(parts) > 1 and parts[1].strip() else None))
    return termes


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--formes", action="store_true", help="affiche pluriel et féminin obtenus")
    ap.add_argument("--nettoyer", action="store_true", help="retire de la liste les termes déjà connus de Dicollecte")
    args = ap.parse_args()
    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")

    termes = lire(APPOINT)
    seul = Hunspell("fr-classique", hunspell_data_dir=str(ICI / "dico"))
    h = Hunspell("fr-classique", hunspell_data_dir=str(ICI / "dico"))

    redondants, exemples_inconnus, refuses = [], [], []
    for terme, exemple in termes:
        if seul.spell(terme):
            redondants.append(terme)
        if exemple and not seul.spell(exemple):
            exemples_inconnus.append((terme, exemple))
        if exemple:
            h.add_with_affix(terme, exemple)
        else:
            h.add(terme)
    for terme, _ in termes:
        if not h.spell(terme):
            refuses.append(terme)

    print(f"{len(termes)} termes dans la liste")
    print(f"\nDéjà connus de Dicollecte (à retirer) : {len(redondants)}")
    print("  " + ", ".join(redondants))
    print(f"\nExemples inconnus : {len(exemples_inconnus)}")
    for t, e in exemples_inconnus:
        print(f"  {t} -> {e}")
    print(f"\nRefusés après ajout : {len(refuses)}")
    print("  " + ", ".join(refuses))

    if args.nettoyer and redondants:
        inutiles = set(redondants)
        gardees = []
        for brut in APPOINT.read_text(encoding="utf-8").splitlines():
            premier = brut.split("\t")[0].strip()
            if brut.strip() and not brut.startswith("#") and premier in inutiles:
                continue
            gardees.append(brut)
        APPOINT.write_text("\n".join(gardees) + "\n", encoding="utf-8")
        print(f"\n{len(redondants)} termes retirés de {APPOINT.name}")

    if args.formes:
        print("\nFormes obtenues (terme : pluriel / féminin / féminin pluriel) :")
        for terme, exemple in termes:
            if not exemple:
                continue
            candidats = [terme + "s", terme + "e", terme + "es", terme[:-1] + "ux" if terme.endswith("l") else None,
                         terme + "ne", terme + "nes"]
            acceptes = [c for c in candidats if c and h.spell(c)]
            print(f"  {terme} ({exemple}) : {', '.join(acceptes) or '-'}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
