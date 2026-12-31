package app.icheckmate

import android.app.Activity
import android.content.ContentResolver
import android.content.Intent
import android.net.Uri
import android.os.Handler
import android.os.Looper
import android.provider.OpenableColumns
import io.flutter.plugin.common.BinaryMessenger
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.io.IOException
import java.io.OutputStream
import kotlin.concurrent.thread

/**
 * As telas "Abrir" e "Salvar" do Android (P01c, P04). O lado Dart fica em
 * lib/app/arquivos_do_aparelho.dart.
 *
 * Um pedido por vez. Lê e grava fora da thread principal. Todo erro volta só
 * com um código curto: o nome do arquivo, o endereço e a mensagem do sistema
 * nunca saem daqui, nem para o log. Nenhuma exceção pode escapar do canal,
 * porque o Flutter escreve no log a mensagem das que escapam.
 */
class CanalDeArquivos(private val activity: Activity, mensageiro: BinaryMessenger) :
    MethodChannel.MethodCallHandler {

    /** [aoVoltar]: a resposta de quem volta do seletor sem escolher. */
    private class Pedido(
        val resposta: MethodChannel.Result,
        val codigoDaFalha: String,
        val aoVoltar: Any?,
        val trabalho: (Uri) -> Any,
    ) {
        /** O seletor já respondeu: falta ler ou gravar. */
        var trabalhando = false
    }

    private class PassouDoLimite : IOException()

    private val resolvedor: ContentResolver = activity.applicationContext.contentResolver
    private val principal = Handler(Looper.getMainLooper())

    /** Só na thread principal. */
    private var pendente: Pedido? = null

    /** O seletor está aberto, ou o arquivo ainda não acabou: o app não pode fechar. */
    val ocupado get() = pendente != null

    init {
        MethodChannel(mensageiro, CANAL).setMethodCallHandler(this)
    }

    override fun onMethodCall(call: MethodCall, result: MethodChannel.Result) {
        if (pendente != null) {
            result.error(OCUPADO, null, null)
            return
        }
        val limite = call.argument<Int>("limite") ?: 0
        val bytes = call.argument<ByteArray>("bytes") ?: ByteArray(0)
        val leitura = Pedido(result, NAO_ABRIU, null) { ler(it, limite) }
        val gravacao = Pedido(result, NAO_GRAVOU, false) { gravar(it, bytes) }
        when (call.method) {
            "abrir" -> abrirSeletor(
                leitura,
                PEDIDO_DE_ABRIR,
                // Todos os arquivos: o Android não conhece o .pgn.
                Intent(Intent.ACTION_OPEN_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("*/*"),
            )
            "salvar" -> abrirSeletor(
                gravacao,
                PEDIDO_DE_SALVAR,
                // Com text/plain, alguns aparelhos acrescentam ".txt" ao nome.
                Intent(Intent.ACTION_CREATE_DOCUMENT)
                    .addCategory(Intent.CATEGORY_OPENABLE)
                    .setType("application/x-chess-pgn")
                    .putExtra(Intent.EXTRA_TITLE, call.argument<String>("nome")),
            )
            // Sem o seletor, para o cenário arquivos_reais do emulador.
            "lerDoEndereco" -> comecar(leitura, call.argument<String>("endereco"))
            "gravarNoEndereco" -> comecar(gravacao, call.argument<String>("endereco"))
            else -> result.notImplemented()
        }
    }

    private fun abrirSeletor(pedido: Pedido, codigo: Int, intencao: Intent) {
        pendente = pedido
        try {
            activity.startActivityForResult(intencao, codigo)
        } catch (_: Exception) {
            falhar(pedido, pedido.codigoDaFalha)
        }
    }

    private fun comecar(pedido: Pedido, endereco: String?) {
        pendente = pedido
        trabalhar(pedido, Uri.parse(endereco.orEmpty()))
    }

    /** Verdadeiro se o resultado era de um pedido deste canal. */
    fun aoVoltarDoSeletor(codigo: Int, resultado: Int, dados: Intent?): Boolean {
        if (codigo != PEDIDO_DE_ABRIR && codigo != PEDIDO_DE_SALVAR) return false
        // Sem pedido: o Android refez a tela com o seletor aberto.
        val pedido = pendente ?: return true
        val endereco = if (resultado == Activity.RESULT_OK) dados?.data else null
        if (endereco == null) {
            responder(pedido) { success(pedido.aoVoltar) }
        } else {
            trabalhar(pedido, endereco)
        }
        return true
    }

    /**
     * A tela vai ser destruída: o pedido não fica sem resposta. No seletor,
     * como quem voltou sem escolher; lendo ou gravando, um erro.
     */
    fun encerrar() {
        val pedido = pendente ?: return
        if (pedido.trabalhando) {
            falhar(pedido, INTERROMPIDO)
        } else {
            responder(pedido) { success(pedido.aoVoltar) }
        }
    }

    private fun trabalhar(pedido: Pedido, endereco: Uri) {
        pedido.trabalhando = true
        thread(name = "arquivos") {
            try {
                val valor = pedido.trabalho(endereco)
                principal.post { responder(pedido) { success(valor) } }
            } catch (_: PassouDoLimite) {
                principal.post { falhar(pedido, PASSOU_DO_LIMITE) }
            } catch (_: Exception) {
                principal.post { falhar(pedido, pedido.codigoDaFalha) }
            }
        }
    }

    private fun falhar(pedido: Pedido, codigo: String) =
        responder(pedido) { error(codigo, null, null) }

    /** Uma resposta por pedido: depois do [encerrar], a da thread se perde. */
    private fun responder(pedido: Pedido, resposta: MethodChannel.Result.() -> Unit) {
        if (pendente !== pedido) return
        pendente = null
        pedido.resposta.resposta()
    }

    /** O nome e os bytes; para no 1º byte depois de [limite]. */
    private fun ler(endereco: Uri, limite: Int): Any {
        val lidos = ByteArrayOutputStream()
        val entrada = resolvedor.openInputStream(endereco) ?: throw IOException()
        entrada.use {
            val pedaco = ByteArray(64 * 1024)
            while (true) {
                val falta = limite + 1 - lidos.size()
                val quantos = it.read(pedaco, 0, minOf(pedaco.size, falta))
                if (quantos < 0) break
                lidos.write(pedaco, 0, quantos)
                if (lidos.size() > limite) throw PassouDoLimite()
            }
        }
        return mapOf("nome" to nomeDe(endereco), "bytes" to lidos.toByteArray())
    }

    /** Vazio se o provedor não disser: o arquivo serve sem o nome. */
    private fun nomeDe(endereco: Uri): String {
        if (endereco.scheme == ContentResolver.SCHEME_FILE) {
            return endereco.lastPathSegment.orEmpty()
        }
        return try {
            val coluna = arrayOf(OpenableColumns.DISPLAY_NAME)
            resolvedor.query(endereco, coluna, null, null, null)?.use {
                if (it.moveToFirst()) it.getString(0) else null
            }.orEmpty()
        } catch (_: Exception) {
            ""
        }
    }

    private fun gravar(endereco: Uri, bytes: ByteArray): Any {
        abrirParaGravar(endereco).use { it.write(bytes) }
        return true
    }

    /**
     * "wt" apaga o conteúdo anterior de um arquivo que a pessoa escolheu
     * substituir. Provedor que recusa esse modo: "w" (o arquivo do "Salvar" é
     * novo).
     */
    private fun abrirParaGravar(endereco: Uri): OutputStream {
        val comCorte = try {
            resolvedor.openOutputStream(endereco, "wt")
        } catch (_: Exception) {
            null
        }
        return comCorte ?: resolvedor.openOutputStream(endereco, "w") ?: throw IOException()
    }

    private companion object {
        const val CANAL = "app.icheckmate/arquivos"
        const val PEDIDO_DE_ABRIR = 4101
        const val PEDIDO_DE_SALVAR = 4102

        const val NAO_ABRIU = "nao_abriu"
        const val NAO_GRAVOU = "nao_gravou"
        const val OCUPADO = "ocupado"
        const val INTERROMPIDO = "interrompido"
        const val PASSOU_DO_LIMITE = "passou_do_limite"
    }
}
