package app.icheckmate

import android.app.Activity
import android.view.WindowManager
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Impede a tela de apagar sozinha enquanto o Stockfish confere um repertório
 * (E06). O lado Dart fica em lib/app/tela_acesa.dart.
 *
 * Só marca a janela do app (FLAG_KEEP_SCREEN_ON): não pede permissão e não vale
 * com o app em segundo plano. Erro só com um código curto, sem a mensagem do
 * sistema.
 */
class CanalDaTela(private val activity: Activity, mensageiro: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    init {
        MethodChannel(mensageiro, CANAL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "manterAcesa" -> manterAcesa(call.argument<Boolean>("acesa"), result)
            else -> result.notImplemented()
        }
    }

    private fun manterAcesa(acesa: Boolean?, resposta: MethodChannel.Result) {
        if (acesa == null) {
            resposta.error(SEM_VALOR, null, null)
            return
        }
        try {
            if (acesa) {
                activity.window.addFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            } else {
                activity.window.clearFlags(WindowManager.LayoutParams.FLAG_KEEP_SCREEN_ON)
            }
        } catch (_: Exception) {
            resposta.error(NAO_MUDOU, null, null)
            return
        }
        resposta.success(null)
    }

    private companion object {
        const val CANAL = "app.icheckmate/tela"

        const val SEM_VALOR = "sem_valor"
        const val NAO_MUDOU = "nao_mudou"
    }
}
