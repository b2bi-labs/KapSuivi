package fr.kapsuivi.kapsuivi

import android.content.pm.ApplicationInfo
import android.os.Bundle
import android.view.KeyCharacterMap
import android.view.KeyEvent
import android.view.WindowManager
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import io.flutter.embedding.android.FlutterFragmentActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// FlutterFragmentActivity est requis par local_auth (invite biométrique).
class MainActivity : FlutterFragmentActivity() {

    private var canalClavier: MethodChannel? = null

    /** Réponse en attente du sélecteur de vidéos (une seule à la fois). */
    private var reponseVideo: MethodChannel.Result? = null

    /**
     * Sélecteur de vidéos du système (sans permission) : renvoie un URI
     * `content://` en lecture, jamais une copie. Enregistré à la création de
     * l'activité, avant qu'elle soit démarrée.
     */
    private val selecteurVideo = registerForActivityResult(
        ActivityResultContracts.PickVisualMedia(),
    ) { uri ->
        reponseVideo?.success(uri?.toString())
        reponseVideo = null
    }
    private val composeur = ComposeurTouchesMortes()

    /** Touches dont l'appui a été consommé : leur relâchement l'est aussi. */
    private val touchesAbsorbees = mutableSetOf<Int>()

    /**
     * Données de santé : interdit les captures d'écran et masque l'aperçu dans
     * la liste des applications récentes. Désactivé dans les builds de
     * développement (debuggable) pour permettre les captures de travail.
     */
    override fun onCreate(savedInstanceState: Bundle?) {
        val debuggable =
            (applicationInfo.flags and ApplicationInfo.FLAG_DEBUGGABLE) != 0
        if (!debuggable) {
            window.setFlags(
                WindowManager.LayoutParams.FLAG_SECURE,
                WindowManager.LayoutParams.FLAG_SECURE,
            )
        }
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        canalClavier = MethodChannel(
            flutterEngine.dartExecutor.binaryMessenger,
            "fr.kapsuivi/clavier",
        )
        // Dérivation PBKDF2 native (banc d'essai, puis enveloppe de la clé).
        Pbkdf2Canal.installer(flutterEngine.dartExecutor.binaryMessenger)
        // Images extraites d'une vidéo de l'appareil (photos d'un bilan, avatar).
        VideoCanal.installer(
            flutterEngine.dartExecutor.binaryMessenger,
            applicationContext,
        ) { resultat ->
            if (reponseVideo != null) {
                resultat.error("OCCUPE", "Un choix de vidéo est déjà en cours.", null)
            } else {
                reponseVideo = resultat
                selecteurVideo.launch(
                    PickVisualMediaRequest(
                        ActivityResultContracts.PickVisualMedia.VideoOnly,
                    ),
                )
            }
        }
    }

    /**
     * Touches mortes (^, ¨…) du **clavier physique** : le moteur Flutter insère
     * l'accent seul puis la lettre. On les compose ici (voir
     * [ComposeurTouchesMortes]) et on envoie le caractère obtenu à Dart, qui
     * l'écrit dans le champ actif (`touches_mortes_android.dart`).
     */
    override fun dispatchKeyEvent(event: KeyEvent): Boolean {
        val appareil = event.device
        val physique = appareil != null && !appareil.isVirtual &&
            event.deviceId != KeyCharacterMap.VIRTUAL_KEYBOARD
        if (!physique) return super.dispatchKeyEvent(event)

        when (event.action) {
            KeyEvent.ACTION_UP ->
                if (touchesAbsorbees.remove(event.keyCode)) return true

            KeyEvent.ACTION_DOWN -> {
                if (event.repeatCount > 0) {
                    // Répétition d'une touche consommée : ignorée.
                    if (event.keyCode in touchesAbsorbees) return true
                    return super.dispatchKeyEvent(event)
                }
                val decision = composeur.traiter(
                    event.unicodeChar,
                    event.keyCode,
                    event.isCtrlPressed || event.isMetaPressed,
                )
                when (decision) {
                    is ComposeurTouchesMortes.Decision.Laisser -> Unit
                    is ComposeurTouchesMortes.Decision.Absorber -> {
                        touchesAbsorbees.add(event.keyCode)
                        return true
                    }
                    is ComposeurTouchesMortes.Decision.Inserer -> {
                        touchesAbsorbees.add(event.keyCode)
                        envoyer(decision.texte)
                        return true
                    }
                    is ComposeurTouchesMortes.Decision.InsererPuisLaisser ->
                        envoyer(decision.texte)
                }
            }
        }
        return super.dispatchKeyEvent(event)
    }

    private fun envoyer(texte: String) {
        canalClavier?.invokeMethod("inserer", texte)
    }
}
