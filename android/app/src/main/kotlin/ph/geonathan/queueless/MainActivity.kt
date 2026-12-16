package ph.geonathan.queueless

import android.app.NotificationChannel
import android.app.NotificationManager
import android.os.Build
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity

class MainActivity : FlutterActivity() {
    override fun onCreate(savedInstanceState: Bundle?) {
        super.onCreate(savedInstanceState)
        createQueueChannel()
    }

    // High-importance channel so "your turn" pushes pop up and make a sound,
    // even when the app is closed. The server sends to this channel id.
    private fun createQueueChannel() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        val channel = NotificationChannel(
            "queue_updates",
            "Queue updates",
            NotificationManager.IMPORTANCE_HIGH,
        ).apply {
            description = "Your turn, almost your turn, and business application updates"
            enableVibration(true)
        }
        getSystemService(NotificationManager::class.java)
            ?.createNotificationChannel(channel)
    }
}
