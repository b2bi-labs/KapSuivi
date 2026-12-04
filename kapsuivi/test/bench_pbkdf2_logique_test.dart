// Logique du banc d'essai de la dérivation du PIN (règle de décision de la spec
// securite-cles, tâche 2.1).
import 'package:flutter_test/flutter_test.dart';

import '../tool/bench_pbkdf2_logique.dart';

void main() {
  test('médiane : impair, pair, un seul, ordre indifférent', () {
    expect(mediane([300, 100, 200]), 200);
    expect(mediane([100, 400, 200, 300]), 250);
    expect(mediane([42]), 42);
    expect(() => mediane([]), throwsArgumentError);
  });

  test('retient le plus grand nombre d\'itérations sous le seuil', () {
    final m = [
      const MesureKdf(100000, 80),
      const MesureKdf(600000, 480),
      const MesureKdf(1000000, 950),
      const MesureKdf(2000000, 1900),
    ];
    expect(iterationsRetenues(m), 1000000);
    expect(iterationsRetenues(m, seuilMs: 500), 600000);
    expect(iterationsRetenues(m, seuilMs: 10), isNull);
  });

  test('la limite est incluse', () {
    expect(iterationsRetenues([const MesureKdf(600000, 1000)]), 600000);
    expect(iterationsRetenues([const MesureKdf(600000, 1000.1)]), isNull);
  });

  test('250 000 itérations : valeur retenue pour l\'application', () {
    expect(iterationsRetenuesApplication, 250000);
  });

  test('verdict : OK quand les 250 000 itérations tiennent', () {
    final v = verdict([
      const MesureKdf(100000, 391),
      const MesureKdf(250000, 980),
      const MesureKdf(600000, 2326),
    ]);
    expect(v, startsWith('OK'));
    expect(v, contains('250000'));
  });

  test('verdict : À REVOIR quand les 250 000 itérations ne tiennent pas', () {
    final lent = verdict([
      const MesureKdf(100000, 700),
      const MesureKdf(250000, 1750),
    ]);
    expect(lent, startsWith('À REVOIR'));
    expect(verdict([]), startsWith('À REVOIR'));
  });
}
