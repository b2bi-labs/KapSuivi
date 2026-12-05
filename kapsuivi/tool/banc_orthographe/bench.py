"""Banc d'essai : Hunspell + dictionnaire Dicollecte sur du vocabulaire de kinésithérapie.

Moteur : Hunspell natif (bibliothèque C++) via `cyhunspell`. Les durées incluent un
léger surcoût d'appel Python ; la mémoire est celle du processus entier.
(Le portage Python pur `spylls` a été écarté : 200 s pour une seule suggestion.)

Usage : .venv\\Scripts\\python.exe bench.py [--dico dico/fr-classique] [--sortie resultats]
"""
from __future__ import annotations

import argparse
import re
import statistics
import sys
import time
from collections import defaultdict
from itertools import islice
from pathlib import Path

import psutil
from hunspell import Hunspell

ICI = Path(__file__).resolve().parent
JETON = re.compile(r"[^\W\d_]+(?:['’\-][^\W\d_]+)*", re.UNICODE)


def lire_tsv(chemin: Path, colonnes: int) -> list[list[str]]:
    lignes = []
    for brut in chemin.read_text(encoding="utf-8").splitlines():
        if not brut.strip() or brut.startswith("#"):
            continue
        parts = brut.split("\t")
        if len(parts) == colonnes:
            lignes.append([p.strip() for p in parts])
    return lignes


def jetons(texte: str) -> list[str]:
    return JETON.findall(texte)


def pct(n: int, d: int) -> str:
    return f"{100 * n / d:.1f} %" if d else "n/a"


def mediane_p95(valeurs_ms: list[float]) -> tuple[float, float]:
    if not valeurs_ms:
        return 0.0, 0.0
    ordre = sorted(valeurs_ms)
    return statistics.median(ordre), ordre[min(len(ordre) - 1, int(len(ordre) * 0.95))]


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--dico", default=str(ICI / "dico" / "fr-classique"))
    ap.add_argument("--sortie", default=str(ICI / "resultats"))
    ap.add_argument("--termes", default=str(ICI / "corpus" / "termes.tsv"),
                    help="fichier des termes à tester (défaut : corpus/termes.tsv)")
    ap.add_argument("--appoint", action="store_true",
                    help="charge aussi assets/orthographe/termes_kine.txt (comme l'application)")
    args = ap.parse_args()

    if hasattr(sys.stdout, "reconfigure"):
        sys.stdout.reconfigure(encoding="utf-8")
    sortie = Path(args.sortie)
    sortie.mkdir(parents=True, exist_ok=True)

    # --- Chargement -------------------------------------------------------
    proc = psutil.Process()
    rss_avant = proc.memory_info().rss
    t0 = time.perf_counter()
    chemin = Path(args.dico)
    dico = Hunspell(chemin.name, hunspell_data_dir=str(chemin.parent))
    nb_appoint = 0
    combinantes: set[str] = set()
    if args.appoint:
        fichier = ICI.parent.parent / "assets" / "orthographe" / "termes_kine.txt"
        for brut in fichier.read_text(encoding="utf-8").splitlines():
            ligne = brut.strip()
            if ligne.startswith("@combinantes"):
                combinantes.update(f.lower() for f in ligne.split()[1:])
                continue
            if not ligne or ligne.startswith("#"):
                continue
            parts = ligne.split("\t")
            exemple = parts[1].strip() if len(parts) > 1 else ""
            if exemple:
                dico.add_with_affix(parts[0].strip(), exemple)
            else:
                dico.add(parts[0].strip())
            nb_appoint += 1
    duree_chargement = time.perf_counter() - t0
    rss_apres = proc.memory_info().rss

    def ok(mot: str) -> bool:
        if dico.spell(mot):
            return True
        # Même règle que VerificateurTexte._composeAdmis (application).
        parts = mot.split("-")
        return (len(parts) > 1 and all(p.lower() in combinantes for p in parts[:-1])
                and bool(parts[-1]) and dico.spell(parts[-1]))

    # --- 1. Termes techniques (faux positifs) -----------------------------
    termes = lire_tsv(Path(args.termes), 2)
    par_cat: dict[str, dict[str, bool]] = defaultdict(dict)
    chrono_lookup: list[float] = []
    for cat, terme in termes:
        for j in jetons(terme):
            if j in par_cat[cat]:
                continue
            t = time.perf_counter_ns()
            valide = ok(j)
            chrono_lookup.append((time.perf_counter_ns() - t) / 1000.0)  # µs
            par_cat[cat][j] = valide

    # --- 2. Phrases réalistes (faux positifs en contexte) ------------------
    phrases = (ICI / "corpus" / "phrases.txt").read_text(encoding="utf-8").splitlines()
    rejets_phrases: dict[str, int] = defaultdict(int)
    total_jetons = 0
    for p in phrases:
        for j in jetons(p):
            total_jetons += 1
            if not ok(j):
                rejets_phrases[j] += 1
    nb_rejets_phrases = sum(rejets_phrases.values())

    # --- 3. Fautes : détection et suggestions ------------------------------
    fautes = lire_tsv(ICI / "corpus" / "fautes.tsv", 3)
    detail_fautes = []
    chrono_suggest: list[float] = []
    stats = defaultdict(lambda: defaultdict(int))
    for cat, faute, attendu in fautes:
        stats[cat]["n"] += 1
        stats["TOTAL"]["n"] += 1
        if ok(faute):
            detail_fautes.append((cat, faute, attendu, "NON DÉTECTÉE (mot valide)", ""))
            continue
        stats[cat]["detectees"] += 1
        stats["TOTAL"]["detectees"] += 1
        t = time.perf_counter()
        sugg = list(islice(dico.suggest(faute), 10))
        chrono_suggest.append((time.perf_counter() - t) * 1000.0)  # ms
        rang = next((i + 1 for i, s in enumerate(sugg) if s.lower() == attendu.lower()), None)
        for k in (1, 3, 5, 10):
            if rang is not None and rang <= k:
                stats[cat][f"top{k}"] += 1
                stats["TOTAL"][f"top{k}"] += 1
        detail_fautes.append((cat, faute, attendu, f"rang {rang}" if rang else "absent", " | ".join(sugg[:5])))

    # --- Rapport -------------------------------------------------------------
    L: list[str] = []
    L.append("# Banc d'essai orthographe : Hunspell + Dicollecte (fr-classique)\n")
    L.append(f"Moteur : Hunspell natif (cyhunspell). Dictionnaire : `{Path(args.dico).name}`"
             + (f" + {nb_appoint} termes d'appoint.\n" if args.appoint else " seul.\n"))
    L.append("> Durées mesurées sur ce PC avec un appel depuis Python (léger surcoût) ; la tablette Android sera plus lente.\n")
    L.append("## Chargement\n")
    L.append(f"- Durée : {duree_chargement:.2f} s")
    L.append(f"- Mémoire ajoutée : {(rss_apres - rss_avant) / 1e6:.0f} Mo\n")

    L.append("## 1. Termes techniques rejetés à tort (faux positifs)\n")
    L.append("| Catégorie | Mots testés | Rejetés | Taux de rejet |")
    L.append("|---|---:|---:|---:|")
    tot_n = tot_r = 0
    tot_n_hors_abrev = tot_r_hors_abrev = 0
    for cat, mots in par_cat.items():
        n = len(mots)
        r = sum(1 for v in mots.values() if not v)
        tot_n += n
        tot_r += r
        if cat not in ("abreviation", "nom_propre"):
            tot_n_hors_abrev += n
            tot_r_hors_abrev += r
        L.append(f"| {cat} | {n} | {r} | {pct(r, n)} |")
    L.append(f"| **Total** | {tot_n} | {tot_r} | {pct(tot_r, tot_n)} |")
    L.append(f"| **Total hors abréviations et noms propres** | {tot_n_hors_abrev} | {tot_r_hors_abrev} | {pct(tot_r_hors_abrev, tot_n_hors_abrev)} |\n")

    L.append("## 2. Phrases cliniques (jetons rejetés en contexte)\n")
    L.append(f"- Phrases : {len(phrases)}, jetons : {total_jetons}, rejetés : {nb_rejets_phrases} "
             f"({pct(nb_rejets_phrases, total_jetons)})")
    if rejets_phrases:
        L.append("- Rejetés : " + ", ".join(f"`{m}`" + (f" ×{c}" if c > 1 else "") for m, c in sorted(rejets_phrases.items())))
    L.append("")

    L.append("## 3. Fautes de frappe : détection et suggestions\n")
    L.append("| Type | Fautes | Détectées | Bonne correction en 1er | Top 3 | Top 5 | Top 10 |")
    L.append("|---|---:|---:|---:|---:|---:|---:|")
    for cat, s in stats.items():
        n, d = s["n"], s["detectees"]
        L.append(f"| {cat} | {n} | {pct(d, n)} | {pct(s['top1'], d)} | {pct(s['top3'], d)} | "
                 f"{pct(s['top5'], d)} | {pct(s['top10'], d)} |")
    L.append("\n(Les pourcentages de suggestion sont calculés sur les fautes détectées.)\n")

    L.append("## 4. Durées (ce PC, indicatif)\n")
    m, p95 = mediane_p95(chrono_lookup)
    L.append(f"- Vérification d'un mot : médiane {m:.0f} µs, p95 {p95:.0f} µs")
    m, p95 = mediane_p95(chrono_suggest)
    L.append(f"- Génération des suggestions : médiane {m:.0f} ms, p95 {p95:.0f} ms\n")

    (sortie / "rapport.md").write_text("\n".join(L), encoding="utf-8")

    with (sortie / "rejets_termes.tsv").open("w", encoding="utf-8") as f:
        f.write("categorie\tmot\n")
        for cat, mots in par_cat.items():
            for mot, valide in mots.items():
                if not valide:
                    f.write(f"{cat}\t{mot}\n")
    with (sortie / "fautes_detail.tsv").open("w", encoding="utf-8") as f:
        f.write("type\tfaute\tattendu\tresultat\tsuggestions\n")
        for ligne in detail_fautes:
            f.write("\t".join(ligne) + "\n")

    print("\n".join(L))
    print(f"\nFichiers écrits dans {sortie}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
