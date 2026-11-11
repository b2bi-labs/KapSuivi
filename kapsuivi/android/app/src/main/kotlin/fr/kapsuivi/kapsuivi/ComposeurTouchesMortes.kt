package fr.kapsuivi.kapsuivi

import android.view.KeyCharacterMap
import android.view.KeyEvent

/**
 * Compose les **touches mortes** du clavier physique (^, ¨, `, ´, ~…).
 *
 * Le moteur Flutter insère le texte d'une touche physique avec
 * `(char) event.getUnicodeChar()` : le drapeau « accent combinant » d'une
 * touche morte est perdu, l'accent est inséré seul puis la lettre suit. Ici,
 * la touche morte est mémorisée et combinée à la touche suivante avec
 * [KeyCharacterMap.getDeadChar], comme le fait le système pour les autres
 * applications.
 *
 * État : l'accent en attente (`0` si aucun). Le comportement imite celui des
 * claviers courants : accent + espace donne l'accent seul, une combinaison
 * impossible donne l'accent puis la lettre, Retour arrière ou Échap annule la
 * touche morte, Ctrl / Méta l'oublient.
 */
class ComposeurTouchesMortes {

    /** Ce que l'activité doit faire de l'événement clavier examiné. */
    sealed interface Decision {
        /** Laisser Flutter traiter l'événement tel quel. */
        object Laisser : Decision

        /** Consommer l'événement sans rien insérer (touche morte mémorisée). */
        object Absorber : Decision

        /** Consommer l'événement et insérer [texte]. */
        class Inserer(val texte: String) : Decision

        /** Insérer [texte], puis laisser Flutter traiter l'événement. */
        class InsererPuisLaisser(val texte: String) : Decision
    }

    /** Accent en attente (caractère « simple », sans le drapeau), ou 0. */
    private var accent = 0

    /**
     * Examine une touche enfoncée.
     *
     * @param unicode `KeyEvent.getUnicodeChar()` (drapeau combinant inclus).
     * @param keyCode code de la touche.
     * @param ctrlOuMeta Ctrl ou Méta enfoncé (raccourci clavier).
     */
    fun traiter(unicode: Int, keyCode: Int, ctrlOuMeta: Boolean): Decision {
        if (ctrlOuMeta) {
            accent = 0
            return Decision.Laisser
        }

        val combinant = (unicode and KeyCharacterMap.COMBINING_ACCENT) != 0
        if (combinant) {
            val nouveau = unicode and KeyCharacterMap.COMBINING_ACCENT_MASK
            if (accent == 0) {
                accent = nouveau
                return Decision.Absorber
            }
            // Deux touches mortes de suite : combinaison si elle existe (par
            // exemple ^ ^ donne ^), sinon la première est insérée seule.
            val combine = KeyCharacterMap.getDeadChar(accent, nouveau)
            return if (combine > 0) {
                accent = 0
                Decision.Inserer(texte(combine))
            } else {
                val premier = accent
                accent = nouveau
                Decision.Inserer(texte(premier))
            }
        }

        if (accent == 0) return Decision.Laisser
        // Modificateur, flèche… : la touche morte reste en attente.
        if (unicode == 0 && keyCode != KeyEvent.KEYCODE_DEL &&
            keyCode != KeyEvent.KEYCODE_FORWARD_DEL &&
            keyCode != KeyEvent.KEYCODE_ESCAPE
        ) {
            return Decision.Laisser
        }

        val enAttente = accent
        accent = 0
        return when {
            // Retour arrière / Suppr / Échap : annule la touche morte seulement.
            keyCode == KeyEvent.KEYCODE_DEL ||
                keyCode == KeyEvent.KEYCODE_FORWARD_DEL ||
                keyCode == KeyEvent.KEYCODE_ESCAPE -> Decision.Absorber
            // Espace : l'accent seul.
            unicode == ' '.code -> Decision.Inserer(texte(enAttente))
            // Entrée, Tab… : l'accent, puis l'action de la touche.
            unicode < ' '.code || unicode == 127 ->
                Decision.InsererPuisLaisser(texte(enAttente))
            else -> {
                val combine = KeyCharacterMap.getDeadChar(enAttente, unicode)
                if (combine > 0) {
                    Decision.Inserer(texte(combine))
                } else {
                    // Combinaison impossible (^ puis k) : l'accent, puis la lettre.
                    Decision.Inserer(texte(enAttente) + texte(unicode))
                }
            }
        }
    }

    private fun texte(pointDeCode: Int): String =
        String(Character.toChars(pointDeCode))
}
