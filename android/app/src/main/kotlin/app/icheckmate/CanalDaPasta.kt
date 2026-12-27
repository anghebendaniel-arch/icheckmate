package app.icheckmate

import android.content.Context
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * Diz onde fica a pasta do app que o Android deixa fora do backup e da troca de
 * celular (C02a): as partidas online ficam nela. O lado Dart fica em
 * lib/app/pasta_sem_backup.dart.
 *
 * Erro só com um código curto, sem a mensagem do sistema.
 */
class CanalDaPasta(private val contexto: Context, mensageiro: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    init {
        MethodChannel(mensageiro, CANAL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        when (call.method) {
            "semBackup" -> semBackup(result)
            else -> result.notImplemented()
        }
    }

    private fun semBackup(resposta: MethodChannel.Result) {
        val caminho = try {
            contexto.noBackupFilesDir.absolutePath
        } catch (_: Exception) {
            resposta.error(SEM_PASTA, null, null)
            return
        }
        resposta.success(caminho)
    }

    private companion object {
        const val CANAL = "app.icheckmate/pasta"

        const val SEM_PASTA = "sem_pasta"
    }
}
