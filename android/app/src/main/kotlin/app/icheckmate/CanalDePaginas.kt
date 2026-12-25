package app.icheckmate

import android.app.Activity
import android.content.ActivityNotFoundException
import android.content.Intent
import android.net.Uri
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Abre uma página no navegador do aparelho (POL-04). O lado Dart fica em
 * lib/app/pagina_no_navegador.dart.
 *
 * Só https. Erro só com um código curto, sem a mensagem do sistema. Não
 * consulta antes se há navegador: isso pediria uma entrada em <queries>.
 */
class CanalDePaginas(private val activity: Activity, mensageiro: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    init {
        MethodChannel(mensageiro, CANAL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "abrir" -> abrir(call.argument<String>("endereco"), result)
            else -> result.notImplemented()
        }
    }

    private fun abrir(texto: String?, resposta: MethodChannel.Result) {
        val endereco = Uri.parse(texto.orEmpty())
        if (endereco.scheme != "https") {
            resposta.error(ENDERECO_RECUSADO, null, null)
            return
        }
        try {
            activity.startActivity(
                Intent(Intent.ACTION_VIEW, endereco).addCategory(Intent.CATEGORY_BROWSABLE),
            )
        } catch (_: ActivityNotFoundException) {
            resposta.error(SEM_NAVEGADOR, null, null)
            return
        } catch (_: Exception) {
            resposta.error(NAO_ABRIU, null, null)
            return
        }
        resposta.success(null)
    }

    private companion object {
        const val CANAL = "app.icheckmate/paginas"

        const val ENDERECO_RECUSADO = "endereco_recusado"
        const val SEM_NAVEGADOR = "sem_navegador"
        const val NAO_ABRIU = "nao_abriu"
    }
}
