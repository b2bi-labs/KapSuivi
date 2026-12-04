package fr.kapsuivi.kapsuivi

import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.util.concurrent.Executors
import javax.crypto.SecretKeyFactory
import javax.crypto.spec.PBEKeySpec

/**
 * Dérivation de clé PBKDF2-HMAC-SHA256 **native** (spec `securite-cles`,
 * tâches 2.1 et 3.1). Le Dart pur est trop lent sur une tablette (de l'ordre de
 * 10 à 20 fois plus lent) : le calcul se fait ici, hors du fil de l'interface,
 * par `SecretKeyFactory("PBKDF2WithHmacSHA256")`.
 *
 * Mesures sur la Galaxy Tab S5e SM-T720 (Android, mode release) : environ
 * 3,9 µs par itération, soit 250 000 itérations en environ 1 s. Une boucle sur
 * `Mac("HmacSHA256")` (fournisseur natif) est plus lente, à cause des appels JNI
 * à chaque itération : elle n'est pas retenue.
 *
 * Canal `fr.kapsuivi/kdf`, méthode `pbkdf2` :
 *  - arguments : `pin` (octets : les chiffres en ASCII, jamais une String côté
 *    Dart), `sel` (octets), `iterations` (Int), `longueur` (octets, 32 par
 *    défaut) ;
 *  - résultat : `{ "cle": octets, "dureeMs": Double, "fournisseur": String }`.
 */
object Pbkdf2Canal {
    private const val NOM = "fr.kapsuivi/kdf"

    private val executeur = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())

    fun installer(messager: BinaryMessenger) {
        MethodChannel(messager, NOM).setMethodCallHandler { appel, resultat ->
            if (appel.method != "pbkdf2") {
                resultat.notImplemented()
                return@setMethodCallHandler
            }
            val pin = appel.argument<ByteArray>("pin")
            val sel = appel.argument<ByteArray>("sel")
            val iterations = appel.argument<Int>("iterations")
            val longueur = appel.argument<Int>("longueur") ?: 32
            if (pin == null || sel == null || iterations == null ||
                iterations < 1 || longueur < 1
            ) {
                resultat.error("ARGUMENTS", "Arguments PBKDF2 invalides.", null)
                return@setMethodCallHandler
            }
            executeur.execute {
                try {
                    val debut = System.nanoTime()
                    // Les chiffres du PIN sont de l'ASCII : un octet = un caractère.
                    val caracteres = CharArray(pin.size) {
                        (pin[it].toInt() and 0xFF).toChar()
                    }
                    val spec = PBEKeySpec(caracteres, sel, iterations, longueur * 8)
                    val usine = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256")
                    val cle = try {
                        usine.generateSecret(spec).encoded
                    } finally {
                        spec.clearPassword()
                        caracteres.fill('\u0000')
                        pin.fill(0)
                    }
                    val dureeMs = (System.nanoTime() - debut) / 1_000_000.0
                    principal.post {
                        resultat.success(
                            mapOf(
                                "cle" to cle,
                                "dureeMs" to dureeMs,
                                "fournisseur" to usine.provider.name,
                            ),
                        )
                    }
                } catch (e: Exception) {
                    principal.post { resultat.error("KDF", e.message, null) }
                }
            }
        }
    }
}
