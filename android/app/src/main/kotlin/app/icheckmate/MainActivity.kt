package app.icheckmate

import android.content.Intent
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var canalDeArquivos: CanalDeArquivos? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        canalDeArquivos = CanalDeArquivos(this, flutterEngine.dartExecutor.binaryMessenger)
        CanalDePaginas(this, flutterEngine.dartExecutor.binaryMessenger)
        CanalDaTela(this, flutterEngine.dartExecutor.binaryMessenger)
        CanalDaPasta(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
    }

    // FlutterActivity estende Activity (não ComponentActivity): o resultado do
    // seletor chega por aqui. O que não é do canal segue para os plugins.
    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (canalDeArquivos?.aoVoltarDoSeletor(requestCode, resultCode, data) == true) return
        super.onActivityResult(requestCode, resultCode, data)
    }

    override fun onDestroy() {
        // Antes do super, que solta o motor do Flutter: a resposta ainda chega.
        canalDeArquivos?.encerrar()
        canalDeArquivos = null
        super.onDestroy()
    }
}
