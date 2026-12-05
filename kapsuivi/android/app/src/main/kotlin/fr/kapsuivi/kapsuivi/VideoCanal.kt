package fr.kapsuivi.kapsuivi

import android.content.Context
import android.graphics.Bitmap
import android.graphics.Matrix
import android.media.MediaMetadataRetriever
import android.net.Uri
import android.os.Handler
import android.os.Looper
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

/**
 * Images extraites d'une vidéo de l'appareil (« Depuis une vidéo » dans les
 * photos d'un bilan et l'avatar). Rien n'est copié ni enregistré : la vidéo
 * reste dans la galerie, lue par son URI `content://` ; seules les images
 * retenues par l'utilisateur sont ensuite chiffrées comme les autres photos.
 *
 * Canal `fr.kapsuivi/video` :
 *  - `choisir` : ouvre le sélecteur de vidéos du système (sans permission) ;
 *    résultat : l'URI choisi (String), ou null si annulé ;
 *  - `instantane` : image de la vidéo à une position.
 *    Arguments : `uri` (String), `positionUs` (Long, microsecondes),
 *    `maxCote` (Int, côté maximal en pixels), `qualite` (Int, JPEG 1-100) ;
 *    résultat : octets JPEG.
 */
object VideoCanal {
    private const val NOM = "fr.kapsuivi/video"

    private val executeur = Executors.newSingleThreadExecutor()
    private val principal = Handler(Looper.getMainLooper())

    /**
     * [lancerSelecteur] ouvre le sélecteur de vidéos et répond au canal avec
     * l'URI choisi (voir `MainActivity`).
     */
    fun installer(
        messager: BinaryMessenger,
        contexte: Context,
        lancerSelecteur: (MethodChannel.Result) -> Unit,
    ) {
        MethodChannel(messager, NOM).setMethodCallHandler { appel, resultat ->
            when (appel.method) {
                "choisir" -> lancerSelecteur(resultat)
                "instantane" -> {
                    val uri = appel.argument<String>("uri")
                    val positionUs = appel.argument<Number>("positionUs")?.toLong()
                    val maxCote = appel.argument<Int>("maxCote") ?: 1600
                    val qualite = appel.argument<Int>("qualite") ?: 88
                    if (uri == null || positionUs == null || positionUs < 0 ||
                        maxCote < 1 || qualite !in 1..100
                    ) {
                        resultat.error("ARGUMENTS", "Arguments invalides.", null)
                        return@setMethodCallHandler
                    }
                    executeur.execute {
                        try {
                            val octets = extraire(
                                contexte, Uri.parse(uri), positionUs, maxCote, qualite,
                            )
                            principal.post { resultat.success(octets) }
                        } catch (e: Exception) {
                            principal.post {
                                resultat.error("INSTANTANE", e.message, null)
                            }
                        }
                    }
                }
                else -> resultat.notImplemented()
            }
        }
    }

    private fun extraire(
        contexte: Context,
        uri: Uri,
        positionUs: Long,
        maxCote: Int,
        qualite: Int,
    ): ByteArray {
        val lecteur = MediaMetadataRetriever()
        try {
            lecteur.setDataSource(contexte, uri)
            var image = lecteur.getFrameAtTime(
                positionUs,
                MediaMetadataRetriever.OPTION_CLOSEST,
            ) ?: throw IllegalStateException("Aucune image à cette position.")

            // Vidéo tournée (portrait filmé en paysage) : si l'image rendue a
            // encore les dimensions stockées, on applique la rotation.
            val rotation = lecteur
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_ROTATION)
                ?.toIntOrNull() ?: 0
            val largeur = lecteur
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_WIDTH)
                ?.toIntOrNull()
            val hauteur = lecteur
                .extractMetadata(MediaMetadataRetriever.METADATA_KEY_VIDEO_HEIGHT)
                ?.toIntOrNull()
            if ((rotation == 90 || rotation == 270) &&
                largeur != null && hauteur != null && largeur != hauteur &&
                image.width == largeur && image.height == hauteur
            ) {
                val matrice = Matrix().apply { postRotate(rotation.toFloat()) }
                val tournee = Bitmap.createBitmap(
                    image, 0, 0, image.width, image.height, matrice, true,
                )
                if (tournee !== image) image.recycle()
                image = tournee
            }

            // Côté le plus long ramené à [maxCote] (jamais agrandi).
            val plusLong = maxOf(image.width, image.height)
            if (plusLong > maxCote) {
                val echelle = maxCote.toFloat() / plusLong
                val reduite = Bitmap.createScaledBitmap(
                    image,
                    maxOf(1, Math.round(image.width * echelle)),
                    maxOf(1, Math.round(image.height * echelle)),
                    true,
                )
                if (reduite !== image) image.recycle()
                image = reduite
            }

            val sortie = ByteArrayOutputStream()
            image.compress(Bitmap.CompressFormat.JPEG, qualite, sortie)
            image.recycle()
            return sortie.toByteArray()
        } finally {
            lecteur.release()
        }
    }
}
