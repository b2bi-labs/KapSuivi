import 'dart:async';
import 'dart:isolate';

import 'hunspell_natif.dart';
import 'verificateur_texte.dart';

/// Correcteur orthographique exécuté dans un isolate dédié : Hunspell y
/// calcule les suggestions sans jamais bloquer l'interface.
class MoteurOrthographe {
  MoteurOrthographe._(this._isolate, this._envoi, this._reception);

  final Isolate _isolate;
  final SendPort _envoi;
  final ReceivePort _reception;
  final Map<int, Completer<List<MotErrone>?>> _attente = {};
  final Map<Object, int> _demandeParSource = Map<Object, int>.identity();
  int _numero = 0;
  bool _ferme = false;

  /// Démarre le moteur. [aff] et [dic] sont les chemins des fichiers du
  /// dictionnaire ; [termesAppoint] est le contenu de la liste de termes
  /// d'appoint (voir [chargerTermesAppoint]).
  ///
  /// Lève une [StateError] si Hunspell ne peut pas charger le dictionnaire.
  static Future<MoteurOrthographe> demarrer({
    required String aff,
    required String dic,
    String termesAppoint = '',
  }) async {
    final accueil = ReceivePort();
    final isolate = await Isolate.spawn(
      _travailleur,
      _Demarrage(accueil.sendPort, aff, dic, termesAppoint),
      errorsAreFatal: false,
    );
    final premier = await accueil.first;
    if (premier is! SendPort) {
      isolate.kill(priority: Isolate.immediate);
      throw StateError('Correcteur orthographique indisponible : $premier');
    }
    final reception = ReceivePort();
    premier.send(reception.sendPort);
    final moteur = MoteurOrthographe._(isolate, premier, reception);
    reception.listen(moteur._surReponse);
    return moteur;
  }

  /// Mots erronés de [texte]. Renvoie `null` si une demande plus récente de la
  /// même [source] a pris le relais (le résultat est alors périmé) ou si le
  /// moteur est arrêté.
  ///
  /// [source] identifie l'appelant (en pratique, un champ de saisie) : seule sa
  /// propre demande précédente est abandonnée. Sans cela, plusieurs champs qui
  /// se vérifient en même temps (ouverture d'un formulaire) s'annuleraient
  /// mutuellement et un seul serait corrigé.
  Future<List<MotErrone>?> verifier(String texte, {Object? source}) {
    if (_ferme) return Future.value(null);
    if (source != null) {
      final precedente = _demandeParSource.remove(source);
      if (precedente != null) {
        final c = _attente.remove(precedente);
        if (c != null && !c.isCompleted) c.complete(null);
      }
    }
    final id = ++_numero;
    final c = Completer<List<MotErrone>?>();
    _attente[id] = c;
    if (source != null) _demandeParSource[source] = id;
    _envoi.send(<Object>[id, texte]);
    return c.future;
  }

  void _surReponse(dynamic m) {
    if (m is! List || m.isEmpty) return;
    final id = m[0] as int;
    _demandeParSource.removeWhere((_, numero) => numero == id);
    final c = _attente.remove(id);
    if (c == null || c.isCompleted) return;
    final donnees = m.length > 1 ? m[1] : null;
    if (donnees is! List) {
      c.complete(const []);
      return;
    }
    c.complete([
      for (final e in donnees)
        MotErrone(
          (e as List)[0] as int,
          e[1] as int,
          List<String>.from(e[2] as List),
        ),
    ]);
  }

  /// Arrête le moteur et libère Hunspell.
  void fermer() {
    if (_ferme) return;
    _ferme = true;
    _envoi.send('fin');
    for (final c in _attente.values) {
      if (!c.isCompleted) c.complete(null);
    }
    _attente.clear();
    _demandeParSource.clear();
    _reception.close();
    // Laisse l'isolate libérer Hunspell avant de l'arrêter.
    Future<void>.delayed(const Duration(seconds: 1),
        () => _isolate.kill(priority: Isolate.beforeNextEvent));
  }
}

class _Demarrage {
  const _Demarrage(this.reponse, this.aff, this.dic, this.appoint);

  final SendPort reponse;
  final String aff;
  final String dic;
  final String appoint;
}

Future<void> _travailleur(_Demarrage d) async {
  final HunspellNatif? hunspell;
  try {
    hunspell = HunspellNatif.ouvrir(aff: d.aff, dic: d.dic);
  } catch (e) {
    d.reponse.send('chargement de la bibliothèque impossible ($e)');
    return;
  }
  if (hunspell == null) {
    d.reponse.send('dictionnaire illisible');
    return;
  }
  try {
    chargerTermesAppoint(hunspell, d.appoint);
  } catch (_) {
    // Les termes d'appoint sont facultatifs.
  }
  final verificateur = VerificateurTexte(
    hunspell,
    formesCombinantes: lireFormesCombinantes(d.appoint),
  );

  final commandes = ReceivePort();
  d.reponse.send(commandes.sendPort);

  SendPort? retour;
  // Numéro de la dernière demande : arrête le calcul différé des suggestions
  // dès qu'un nouveau texte arrive.
  var generation = 0;

  await for (final m in commandes) {
    if (m is SendPort) {
      retour = m;
    } else if (m == 'fin') {
      hunspell.fermer();
      commandes.close();
    } else if (m is List && m.length == 2) {
      final id = m[0] as int;
      generation++;
      List<List<Object>>? donnees;
      try {
        donnees = [
          for (final e in verificateur.verifier(m[1] as String))
            <Object>[e.debut, e.fin, e.suggestions],
        ];
      } catch (_) {
        donnees = null;
      }
      retour?.send(<Object?>[id, donnees]);
      unawaited(_completer(verificateur, () => generation, generation));
    }
  }
}

/// Calcule, mot par mot, les suggestions que le budget de temps a écartées, en
/// rendant la main entre deux mots pour ne pas retarder une nouvelle demande.
Future<void> _completer(
  VerificateurTexte v,
  int Function() generationCourante,
  int generation,
) async {
  while (v.enAttente > 0 && generationCourante() == generation) {
    await Future<void>.delayed(Duration.zero);
    if (generationCourante() != generation) return;
    v.completerUnMot();
  }
}
