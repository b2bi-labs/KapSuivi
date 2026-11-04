import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../../core/database/app_database.dart';
import '../../../../../core/theme/app_colors.dart';
import '../../../../../core/utils/text_utils.dart';
import '../../../../../core/widgets/app_search_field.dart';
import '../../../data/models/template_definition.dart';
import '../../../data/repositories/fond_body_chart_repository.dart';

/// Sélecteur de **fond de body chart** (R3.35) : grille de miniatures des
/// fonds non masqués + recherche par nom. Un toucher **choisit immédiatement**
/// (pas d'aperçu). Retourne le `FondBodyChart` choisi, ou null si annulé.
Future<FondBodyChart?> choisirFond(BuildContext context) {
  return showDialog<FondBodyChart>(
    context: context,
    builder: (_) => const Dialog(child: _SelecteurFond()),
  );
}

class _SelecteurFond extends ConsumerStatefulWidget {
  const _SelecteurFond();

  @override
  ConsumerState<_SelecteurFond> createState() => _SelecteurFondState();
}

class _SelecteurFondState extends ConsumerState<_SelecteurFond> {
  String _requete = '';

  @override
  Widget build(BuildContext context) {
    final fondsAsync = ref.watch(fondsBodyChartActifsProvider);
    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640, maxHeight: 640),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 8, 0),
            child: Row(
              children: [
                Expanded(
                  child: Text('Choisir un fond',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w600)),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),
          AppSearchField(
            hint: 'Rechercher un fond',
            onChanged: (v) => setState(() => _requete = v),
          ),
          Flexible(
            child: fondsAsync.when(
              loading: () =>
                  const Center(child: CircularProgressIndicator.adaptive()),
              error: (_, _) =>
                  const Center(child: Text('Erreur de chargement.')),
              data: (fonds) {
                final filtres = [
                  for (final f in fonds)
                    if (TextUtils.correspond(f.nom, _requete)) f,
                ];
                if (fonds.isEmpty) {
                  return const _Vide('Aucun fond dans la librairie.');
                }
                if (filtres.isEmpty) {
                  return _Vide('Aucun résultat pour « $_requete ».');
                }
                return GridView.builder(
                  padding: const EdgeInsets.all(16),
                  shrinkWrap: true,
                  gridDelegate:
                      const SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 160,
                    childAspectRatio: 0.8,
                    crossAxisSpacing: 12,
                    mainAxisSpacing: 12,
                  ),
                  itemCount: filtres.length,
                  itemBuilder: (_, i) => _Miniature(
                    fond: filtres[i],
                    onTap: () => Navigator.pop(context, filtres[i]),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _Miniature extends StatelessWidget {
  const _Miniature({required this.fond, required this.onTap});
  final FondBodyChart fond;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Column(
        children: [
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.grey.shade300),
              ),
              clipBehavior: Clip.antiAlias,
              child: _ImageFond(fond: fond, fit: BoxFit.contain),
            ),
          ),
          const SizedBox(height: 4),
          Text(fond.nom,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: Theme.of(context).textTheme.bodySmall),
        ],
      ),
    );
  }
}

/// Aperçu / rendu de page d'un champ **body chart** (R3.39–R3.40) : libellé,
/// fond entier (ratio conservé, hauteur ≤ 320 px, largeur ≥ 160 px), calque
/// superposé s'il existe et bouton **Annoter**. Dans l'éditeur, bouton inactif
/// et pas de calque.
class BodyChartApercu extends ConsumerWidget {
  const BodyChartApercu({
    super.key,
    required this.champ,
    this.annoterActif = false,
    this.onAnnoter,
  });

  final ChampModele champ;

  /// Actif en réalisation (#7) ; grisé dans l'éditeur (R3.40).
  final bool annoterActif;
  final VoidCallback? onAnnoter;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final uuid = champ.fondUuid;
    if (uuid == null) {
      return const _EtatFond('Aucun fond sélectionné');
    }
    final fondAsync = ref.watch(fondBodyChartByUuidProvider(uuid));
    return fondAsync.when(
      loading: () => const SizedBox(
          height: 160, child: Center(child: CircularProgressIndicator.adaptive())),
      error: (_, _) => const _EtatFond('Fond introuvable', erreur: true),
      data: (fond) {
        if (fond == null) {
          return const _EtatFond('Fond introuvable', erreur: true);
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320, minWidth: 160),
              child: Align(
                alignment: Alignment.centerLeft,
                child: _ImageFond(fond: fond, fit: BoxFit.contain),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerLeft,
              child: OutlinedButton.icon(
                onPressed: annoterActif ? onAnnoter : null,
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Annoter'),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Affiche l'image du fond selon son origine (asset packagé ou fichier
/// importé non chiffré).
class _ImageFond extends StatelessWidget {
  const _ImageFond({required this.fond, required this.fit});
  final FondBodyChart fond;
  final BoxFit fit;

  @override
  Widget build(BuildContext context) {
    final erreur = Container(
      color: Colors.grey.shade100,
      alignment: Alignment.center,
      child: Icon(Icons.broken_image_outlined, color: Colors.grey.shade400),
    );
    return fond.origine == 'predefini'
        ? Image.asset(fond.imagePath,
            fit: fit, errorBuilder: (_, _, _) => erreur)
        : Image.file(File(fond.imagePath),
            fit: fit, errorBuilder: (_, _, _) => erreur);
  }
}

class _EtatFond extends StatelessWidget {
  const _EtatFond(this.texte, {this.erreur = false});
  final String texte;
  final bool erreur;

  @override
  Widget build(BuildContext context) {
    final couleur = erreur ? AppColors.error : Colors.grey.shade600;
    return Container(
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: couleur.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(erreur ? Icons.error_outline : Icons.accessibility_new,
              color: couleur, size: 20),
          const SizedBox(width: 8),
          Text(texte, style: TextStyle(color: couleur)),
        ],
      ),
    );
  }
}

class _Vide extends StatelessWidget {
  const _Vide(this.texte);
  final String texte;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.all(32),
        child: Center(
          child: Text(texte,
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey.shade600)),
        ),
      );
}
