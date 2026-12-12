package id.kasin.app

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel

// Menyimpan link kasin://gabung?k=KODE yang membuka aplikasi,
// lalu Flutter mengambilnya lewat saluran "id.kasin.app/tautan" (lihat lib/core/tautan.dart).
class MainActivity : FlutterActivity() {
    private var tautan: String? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        tautan = intent?.data?.toString()
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "id.kasin.app/tautan").setMethodCallHandler { call, result ->
            if (call.method == "ambil") {
                result.success(tautan)
                tautan = null
            } else {
                result.notImplemented()
            }
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        setIntent(intent)
        tautan = intent.data?.toString()
    }
}
