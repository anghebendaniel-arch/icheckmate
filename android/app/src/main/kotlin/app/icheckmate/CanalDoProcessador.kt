package app.icheckmate

import android.app.Activity
import android.content.Context
import android.os.Build
import android.os.PowerManager
import android.os.Process
import android.os.SystemClock
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * O processador que o app usa e o calor do celular (TEC-10). O lado Dart fica em
 * lib/app/canal_do_processador.dart.
 *
 * O tempo de processador é o do processo inteiro, com o Stockfish, que roda nele.
 * O calor só existe do Android 10 em diante. Nada disso pede permissão. Erro só
 * com um código curto, sem a mensagem do sistema.
 *
 * [podeEncerrar]: o app está fora da tela, sem a tela "Abrir" ou "Salvar" do
 * Android por cima e sem o serviço da análise. Só este lado sabe.
 */
class CanalDoProcessador(
    private val activity: Activity,
    mensageiro: BinaryMessenger,
    private val podeEncerrar: () -> Boolean,
) : MethodChannel.MethodCallHandler {

    private val canal = MethodChannel(mensageiro, CANAL).also { it.setMethodCallHandler(this) }
    private val energia = activity.getSystemService(Context.POWER_SERVICE) as PowerManager

    /** Um OnThermalStatusChangedListener, que não existe antes do Android 10. */
    private var escuta: Any? = null

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        val valor: Any? = try {
            when (call.method) {
                "medir" -> mapOf(
                    "usado" to Process.getElapsedCpuTime(),
                    "relogio" to SystemClock.elapsedRealtime(),
                )
                "calor" -> calor()
                "encerrar" -> encerrar()
                else -> {
                    result.notImplemented()
                    return
                }
            }
        } catch (_: Exception) {
            result.error(if (call.method == "calor") SEM_CALOR else NAO_MEDIU, null, null)
            return
        }
        result.success(valor)
    }

    /** O de agora; da 1ª vez em diante, avisa quando muda. Nulo: não há. */
    private fun calor(): Int? {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return null
        if (escuta == null) {
            val nova = PowerManager.OnThermalStatusChangedListener {
                canal.invokeMethod("calor", it)
            }
            energia.addThermalStatusListener(activity.mainExecutor, nova)
            escuta = nova
        }
        return energia.currentThermalStatus
    }

    /**
     * Falso: agora não pode. Se pode, não volta: o processo acaba, e com ele a
     * linha do Stockfish que não saiu.
     */
    private fun encerrar(): Boolean {
        if (!podeEncerrar()) return false
        Process.killProcess(Process.myPid())
        return true
    }

    /** A tela vai ser destruída, e o Dart com ela. */
    fun soltar() {
        canal.setMethodCallHandler(null)
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q) return
        val antiga = escuta as? PowerManager.OnThermalStatusChangedListener ?: return
        escuta = null
        try {
            energia.removeThermalStatusListener(antiga)
        } catch (_: Exception) {
            // Já não estava lá.
        }
    }

    private companion object {
        const val CANAL = "app.icheckmate/processador"

        const val NAO_MEDIU = "nao_mediu"
        const val SEM_CALOR = "sem_calor"
    }
}
