package app.icheckmate

import android.Manifest
import android.app.Activity
import android.content.pm.PackageManager
import android.os.Build
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel

/**
 * A análise das partidas com o app fora da tela (C02b3): o [ServicoDaAnalise],
 * as notificações, a permissão delas e o toque numa. O lado Dart fica em
 * lib/app/servico_da_analise.dart.
 *
 * Erro só com um código curto, sem a mensagem do sistema. [usarToque]: se a
 * pessoa tocou numa notificação; responde verdadeiro uma vez por toque.
 */
class CanalDaAnalise(
    private val activity: Activity,
    mensageiro: BinaryMessenger,
    private val usarToque: () -> Boolean,
) : MethodChannel.MethodCallHandler {

    private val contexto = activity.applicationContext
    private val notificacoes = NotificacoesDaAnalise(contexto)
    private val canal = MethodChannel(mensageiro, CANAL).also { it.setMethodCallHandler(this) }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (call.method == "ligar") {
            ligar(call, result)
            return
        }
        val valor: Any? = try {
            when (call.method) {
                "atualizar" -> semValor { ServicoDaAnalise.atualizar(andamentoDe(call)) }
                "desligar" -> semValor { ServicoDaAnalise.desligar() }
                "mostrarPronta" -> semValor {
                    notificacoes.mostrarPronta(avisoDe(call), canaisDe(call))
                }
                "mostrarParou" -> semValor {
                    notificacoes.mostrarParou(avisoDe(call), canaisDe(call))
                }
                "tirarAvisos" -> semValor { notificacoes.tirarAviso() }
                "pedirPermissao" -> semValor { pedirPermissao() }
                "usarToque" -> usarToque()
                "situacao" -> ServicoDaAnalise.situacao(contexto)
                else -> {
                    result.notImplemented()
                    return
                }
            }
        } catch (_: SemTexto) {
            result.error(SEM_VALOR, null, null)
            return
        } catch (_: Exception) {
            result.error(NAO_DEU, null, null)
            return
        }
        result.success(valor)
    }

    private fun ligar(call: MethodCall, resposta: MethodChannel.Result) {
        val andamento = try {
            andamentoDe(call)
        } catch (_: Exception) {
            resposta.error(SEM_VALOR, null, null)
            return
        }
        ServicoDaAnalise.ligar(this, contexto, andamento) {
            when (it) {
                ServicoDaAnalise.Resposta.LIGOU -> resposta.success(true)
                ServicoDaAnalise.Resposta.DESLIGADO_ANTES -> resposta.success(false)
                ServicoDaAnalise.Resposta.FALHOU -> resposta.error(NAO_LIGOU, null, null)
            }
        }
    }

    /**
     * Do Android 13 em diante, se ainda não foi dada. Depois de um "não", o
     * Android responde que o app deveria se explicar: aí não insiste.
     */
    private fun pedirPermissao() {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.TIRAMISU) return
        val permissao = Manifest.permission.POST_NOTIFICATIONS
        if (activity.checkSelfPermission(permissao) == PackageManager.PERMISSION_GRANTED) return
        if (activity.shouldShowRequestPermissionRationale(permissao)) return
        activity.requestPermissions(arrayOf(permissao), PEDIDO_DA_PERMISSAO)
    }

    /** O serviço parou sem o Dart ter pedido. */
    fun avisarQueParou() = canal.invokeMethod("parar", null)

    /** Há um toque: o Dart o busca com "usarToque". */
    fun avisarDoToque() = canal.invokeMethod("tocou", null)

    /** A tela vai ser destruída, e o Dart com ela. */
    fun encerrar(comAviso: Boolean) =
        ServicoDaAnalise.desligarComATela(this, contexto, comAviso)

    private class SemTexto : Exception()

    private inline fun semValor(fazer: () -> Unit): Any? {
        fazer()
        return null
    }

    private fun MethodCall.texto(nome: String) = argument<String>(nome) ?: throw SemTexto()
    private fun MethodCall.numero(nome: String) = argument<Int>(nome) ?: throw SemTexto()

    private fun andamentoDe(call: MethodCall) = AndamentoDaAnalise(
        titulo = call.texto("titulo"),
        texto = call.texto("texto"),
        vistas = call.numero("vistas"),
        total = call.numero("total"),
        parar = call.texto("parar"),
        parou = AvisoDaAnalise(call.texto("parouTitulo"), call.texto("parouTexto")),
        canais = canaisDe(call),
    )

    private fun avisoDe(call: MethodCall) =
        AvisoDaAnalise(call.texto("titulo"), call.texto("texto"))

    private fun canaisDe(call: MethodCall) =
        NomesDosCanais(call.texto("canalDoAndamento"), call.texto("canalDaPronta"))

    private companion object {
        const val CANAL = "app.icheckmate/analise"
        const val PEDIDO_DA_PERMISSAO = 4201

        const val SEM_VALOR = "sem_valor"
        const val NAO_LIGOU = "nao_ligou"
        const val NAO_DEU = "nao_deu"
    }
}
