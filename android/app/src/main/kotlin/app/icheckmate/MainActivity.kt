package app.icheckmate

import android.content.Intent
import android.os.Bundle
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine

class MainActivity : FlutterActivity() {
    private var canalDeArquivos: CanalDeArquivos? = null
    private var canalDaAnalise: CanalDaAnalise? = null
    private var canalDoProcessador: CanalDoProcessador? = null

    /** Entre o onStart e o onStop. */
    private var naTela = false

    /** A pessoa tocou numa notificação da análise, e o Dart ainda não soube. */
    private var toqueNaAnalise = false

    override fun onCreate(savedInstanceState: Bundle?) {
        // Refeita pelo Android, a tela traz a Intent de antes: não é um toque.
        if (savedInstanceState == null) guardarToque(intent)
        super.onCreate(savedInstanceState)
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        canalDeArquivos = CanalDeArquivos(this, flutterEngine.dartExecutor.binaryMessenger)
        CanalDePaginas(this, flutterEngine.dartExecutor.binaryMessenger)
        CanalDaTela(this, flutterEngine.dartExecutor.binaryMessenger)
        CanalDaPasta(applicationContext, flutterEngine.dartExecutor.binaryMessenger)
        canalDaAnalise = CanalDaAnalise(this, flutterEngine.dartExecutor.binaryMessenger) {
            toqueNaAnalise.also { toqueNaAnalise = false }
        }
        canalDoProcessador = CanalDoProcessador(this, flutterEngine.dartExecutor.binaryMessenger) {
            !naTela && canalDeArquivos?.ocupado != true && !ServicoDaAnalise.ligado
        }
    }

    override fun onNewIntent(intent: Intent) {
        super.onNewIntent(intent)
        if (guardarToque(intent)) canalDaAnalise?.avisarDoToque()
    }

    /** Reaberto pelos recentes, o app recebe a mesma Intent: o toque não se repete. */
    private fun guardarToque(intent: Intent?): Boolean {
        val daHistoria = Intent.FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY
        val tocou = try {
            intent != null &&
                (intent.flags and daHistoria) == 0 &&
                intent.getBooleanExtra(ABRIR_ANALISE, false)
        } catch (_: Exception) {
            // Extras que não se leem, de outro app.
            false
        }
        if (tocou) toqueNaAnalise = true
        return tocou
    }

    /**
     * O "voltar" na tela inicial. Com a análise rodando, o app só sai da frente:
     * fechar a tela acabaria com o Dart (C02b3).
     */
    override fun popSystemNavigator(): Boolean {
        if (ServicoDaAnalise.ligado && moveTaskToBack(true)) return true
        return super.popSystemNavigator()
    }

    override fun onStart() {
        naTela = true
        super.onStart()
    }

    override fun onStop() {
        naTela = false
        super.onStop()
        ServicoDaAnalise.renovarTrava()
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
        // O Dart acaba com a tela. Fechada pela pessoa, sem aviso; pelo Android, com.
        canalDaAnalise?.encerrar(comAviso = !isFinishing)
        canalDaAnalise = null
        canalDoProcessador?.soltar()
        canalDoProcessador = null
        super.onDestroy()
    }

    companion object {
        const val ABRIR_ANALISE = "app.icheckmate.ABRIR_ANALISE"
    }
}
