package ma.rtsjob.malem

import android.app.NotificationManager
import android.content.Context
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    // Quand l'application est ouverte (ou revient à l'écran), les
    // notifications Hand de la barre de notifications sont effacées :
    // l'utilisateur voit déjà tout dans l'application.
    override fun onResume() {
        super.onResume()
        try {
            (getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager).cancelAll()
        } catch (_: Exception) {
        }
    }
}
