// Banc d'essai de la dérivation du PIN (spec securite-cles, tâche 2.1).
//
// À lancer EN MODE RELEASE sur l'appareil (jamais en debug : les mesures n'ont
// alors aucun sens) :
//
//   flutter devices
//   flutter run --release -t tool/bench_pbkdf2.dart -d <identifiant>
//
// Mesure PBKDF2-HMAC-SHA256 natif (Android : javax.crypto, canal
// `fr.kapsuivi/kdf`) à plusieurs nombres d'itérations, et le Dart pur
// (`pointycastle`, dans un isolate) en comparaison. Retenu pour l'application :
// 250 000 itérations, fixes (voir la spec) ; cet outil sert à contrôler la durée
// sur un appareil donné. Sans effet sur les données de l'application : cet écran
// n'ouvre ni la base ni le coffre.
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pointycastle/export.dart'
    show HMac, PBKDF2KeyDerivator, Pbkdf2Parameters, SHA256Digest;

import 'bench_pbkdf2_logique.dart';

const _canal = MethodChannel('fr.kapsuivi/kdf');

void main() => runApp(const _BancEssai());

class _BancEssai extends StatelessWidget {
  const _BancEssai();

  @override
  Widget build(BuildContext context) => const MaterialApp(
        debugShowCheckedModeBanner: false,
        home: _Ecran(),
      );
}

class _Ecran extends StatefulWidget {
  const _Ecran();

  @override
  State<_Ecran> createState() => _EcranState();
}

class _EcranState extends State<_Ecran> {
  final _lignes = <String>[];
  bool _enCours = false;

  void _ecrire(String ligne) {
    debugPrint('BENCH $ligne');
    if (mounted) setState(() => _lignes.add(ligne));
  }

  static Uint8List _sel() =>
      Uint8List.fromList(List<int>.generate(32, (i) => (i * 7 + 3) & 0xFF));

  /// Natif : {cle, durée, fournisseur}, ou null si le canal n'existe pas.
  Future<({Uint8List cle, double ms, String fournisseur})?> _natif(
      int iterations) async {
    try {
      final r = await _canal.invokeMapMethod<String, Object?>('pbkdf2', {
        'pin': Uint8List.fromList(utf8.encode('12345678')),
        'sel': _sel(),
        'iterations': iterations,
        'longueur': 32,
      });
      return (
        cle: Uint8List.fromList((r!['cle'] as List).cast<int>()),
        ms: (r['dureeMs'] as num).toDouble(),
        fournisseur: '${r['fournisseur']}',
      );
    } on MissingPluginException {
      return null;
    }
  }

  Future<void> _lancer() async {
    setState(() {
      _enCours = true;
      _lignes.clear();
    });
    try {
      _ecrire('Mode : ${kReleaseMode ? 'RELEASE' : kProfileMode ? 'profile' : 'DEBUG (mesures non représentatives)'}');
      _ecrire('Système : ${Platform.operatingSystem} ${Platform.operatingSystemVersion}');
      _ecrire('Processeurs : ${Platform.numberOfProcessors}');
      _ecrire('');

      final mesures = <MesureKdf>[];
      Uint8List? cleNative100k;
      var fournisseur = '?';
      for (final it in const [100000, 250000, 600000, 1000000]) {
        final durees = <double>[];
        for (var i = 0; i < 3; i++) {
          final r = await _natif(it);
          if (r == null) {
            _ecrire('Natif indisponible sur cette plateforme.');
            durees.clear();
            break;
          }
          fournisseur = r.fournisseur;
          durees.add(r.ms);
          if (it == 100000 && i == 0) cleNative100k = r.cle;
        }
        if (durees.isEmpty) break;
        final m = mediane(durees);
        mesures.add(MesureKdf(it, m));
        _ecrire('Natif [$fournisseur] $it itérations : médiane '
            '${m.toStringAsFixed(0)} ms '
            '(${durees.map((d) => d.toStringAsFixed(0)).join(' / ')} ms)');
      }

      _ecrire('');
      for (final it in const [100000, 250000]) {
        final sw = Stopwatch()..start();
        final cle = await Isolate.run(() => _pbkdf2Dart('12345678', _sel(), it));
        sw.stop();
        _ecrire('Dart pur $it itérations : ${sw.elapsedMilliseconds} ms');
        if (it == 100000 && cleNative100k != null) {
          final pareil = base64Encode(cle) == base64Encode(cleNative100k);
          _ecrire('  même résultat que le natif : ${pareil ? 'oui' : 'NON (anomalie)'}');
        }
      }

      _ecrire('');
      if (mesures.isEmpty) {
        _ecrire('Aucune mesure native : rien à contrôler sur cette plateforme.');
      } else {
        _ecrire(verdict(mesures));
      }
    } catch (e) {
      _ecrire('Erreur : $e');
    } finally {
      if (mounted) setState(() => _enCours = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Banc d\'essai PBKDF2')),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FilledButton(
                onPressed: _enCours ? null : _lancer,
                child: Text(_enCours ? 'Mesure en cours…' : 'Lancer le banc d\'essai'),
              ),
              if (_enCours)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: LinearProgressIndicator(),
                ),
              const SizedBox(height: 12),
              Expanded(
                child: SingleChildScrollView(
                  child: SelectableText(
                    _lignes.join('\n'),
                    style: const TextStyle(fontFamily: 'monospace', fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// PBKDF2-HMAC-SHA256 en Dart pur, comme `EncryptionService._pbkdf2`.
Uint8List _pbkdf2Dart(String motDePasse, Uint8List sel, int iterations) {
  final derivateur = PBKDF2KeyDerivator(HMac(SHA256Digest(), 64))
    ..init(Pbkdf2Parameters(sel, iterations, 32));
  return derivateur.process(Uint8List.fromList(utf8.encode(motDePasse)));
}
