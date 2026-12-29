package app.icheckmate

import android.app.ActivityManager
import android.app.Service
import android.content.Context
import android.content.Intent
import android.content.pm.ServiceInfo
import android.os.Build
import android.os.IBinder
import android.os.PowerManager

/**
 * O app continua acordado, fora da tela e com ela apagada, enquanto as partidas
 * são analisadas (C02b3). A conta não é daqui: é do Dart, no mesmo processo. O
 * serviço só impede o Android de congelar o processo (primeiro plano) e segura o
 * processador (a trava). Quem o liga e desliga é o [CanalDaAnalise].
 *
 * Tudo na thread principal.
 */
class ServicoDaAnalise : Service() {
    /** Sem contagem de referências: cada uso recomeça o prazo. */
    private val trava by lazy {
        (getSystemService(Context.POWER_SERVICE) as PowerManager)
            .newWakeLock(PowerManager.PARTIAL_WAKE_LOCK, "icheckmate:analise")
            .apply { setReferenceCounted(false) }
    }
    private val notificacoes by lazy { NotificacoesDaAnalise(this) }

    /** A pessoa arrastou a notificação: só volta ao ligar de novo. */
    private var arrastada = false

    override fun onBind(intent: Intent?): IBinder? = null

    override fun onStartCommand(intent: Intent?, flags: Int, startId: Int): Int {
        when (intent?.action) {
            LIGAR -> when {
                pedido != null -> entrar()
                // Desligado antes de chegar aqui.
                atual == null -> stopSelf(startId)
            }
            PARAR -> if (atual === this) pararSozinho(comAviso = false) else stopSelf(startId)
            ARRASTADA -> if (atual === this) arrastada = true else stopSelf(startId)
            else -> stopSelf(startId)
        }
        return START_NOT_STICKY
    }

    private fun entrar() {
        val andamento = ultimo
        try {
            val notificacao = notificacoes.doAndamento(andamento!!)
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                startForeground(
                    NotificacoesDaAnalise.ID_DO_ANDAMENTO,
                    notificacao,
                    ServiceInfo.FOREGROUND_SERVICE_TYPE_DATA_SYNC,
                )
            } else {
                startForeground(NotificacoesDaAnalise.ID_DO_ANDAMENTO, notificacao)
            }
            segurarTrava()
        } catch (_: Exception) {
            // Também o limite de 6 h por dia do Android 15 em diante.
            atual = this
            sair()
            responder(Resposta.FALHOU)
            return
        }
        atual = this
        arrastada = false
        responder(Resposta.LIGOU)
    }

    private fun mostrar(andamento: AndamentoDaAnalise) {
        segurarTrava()
        if (!arrastada) notificacoes.atualizar(andamento)
    }

    private fun segurarTrava() = trava.acquire(PRAZO_DA_TRAVA)

    /** Só a notificação do andamento sai: a de "parou" pode ter acabado de entrar. */
    private fun sair() {
        if (atual !== this) return
        atual = null
        soltarTrava()
        try {
            stopForeground(STOP_FOREGROUND_REMOVE)
            notificacoes.tirarAndamento()
        } catch (_: Exception) {
            // O stopSelf abaixo também a tira.
        }
        stopSelf()
    }

    private fun soltarTrava() {
        try {
            if (trava.isHeld) trava.release()
        } catch (_: RuntimeException) {
            // O prazo dela venceu entre uma linha e outra.
        }
    }

    /** Para sem o Dart ter pedido, e o avisa: ele para e guarda. */
    private fun pararSozinho(comAviso: Boolean) {
        if (atual !== this) return
        val andamento = ultimo
        val quem = dono
        sair()
        if (comAviso && andamento != null) mostrarParou(this, andamento)
        quem?.avisarQueParou()
    }

    /** Do Android 15 em diante, dataSync tem 6 h por dia, e poucos segundos para sair. */
    override fun onTimeout(startId: Int, fgsType: Int) = pararSozinho(comAviso = true)

    /** O app saiu da lista de recentes. */
    override fun onTaskRemoved(rootIntent: Intent?) {
        responder(Resposta.DESLIGADO_ANTES)
        pararSozinho(comAviso = false)
        try {
            notificacoes.tirarAviso()
        } catch (_: Exception) {
            // Sem o aviso na tela, nada a tirar.
        }
        stopSelf()
    }

    override fun onDestroy() {
        pararSozinho(comAviso = false)
        super.onDestroy()
    }

    enum class Resposta { LIGOU, FALHOU, DESLIGADO_ANTES }

    companion object {
        const val PARAR = "app.icheckmate.PARAR_ANALISE"
        const val ARRASTADA = "app.icheckmate.NOTIFICACAO_ARRASTADA"
        private const val LIGAR = "app.icheckmate.LIGAR_ANALISE"

        /** Se o Dart travar, a trava se solta sozinha. */
        private const val PRAZO_DA_TRAVA = 10 * 60 * 1000L

        /** O que está em primeiro plano. */
        private var atual: ServicoDaAnalise? = null

        /** Quem espera o serviço ligar. */
        private var pedido: ((Resposta) -> Unit)? = null

        /** O canal do Dart que o ligou. */
        private var dono: CanalDaAnalise? = null

        /** O último andamento mandado, com os textos de "parou". */
        private var ultimo: AndamentoDaAnalise? = null

        /** Também à espera do Android. */
        val ligado get() = atual != null || pedido != null

        /**
         * A resposta só vem depois do startForeground, no onStartCommand, ou do
         * [desligar]. startService, e não startForegroundService: a análise
         * começa com o app na tela, e assim parar logo em seguida não derruba o
         * app por falta do startForeground.
         */
        fun ligar(
            canal: CanalDaAnalise,
            contexto: Context,
            andamento: AndamentoDaAnalise,
            aoResponder: (Resposta) -> Unit,
        ) {
            responder(Resposta.DESLIGADO_ANTES)
            dono = canal
            ultimo = andamento
            pedido = aoResponder
            atual?.let {
                it.arrastada = false
                it.mostrar(andamento)
                responder(Resposta.LIGOU)
                return
            }
            val servico = try {
                contexto.startService(
                    Intent(contexto, ServicoDaAnalise::class.java).setAction(LIGAR),
                )
            } catch (_: Exception) {
                null
            }
            if (servico == null) responder(Resposta.FALHOU)
        }

        /** Depois de o serviço parar, não faz nada: nenhuma notificação volta. */
        fun atualizar(andamento: AndamentoDaAnalise) {
            if (!ligado) return
            ultimo = andamento
            atual?.mostrar(andamento)
        }

        /** O app saiu da tela: o prazo da trava recomeça. */
        fun renovarTrava() {
            atual?.segurarTrava()
        }

        fun desligar() {
            responder(Resposta.DESLIGADO_ANTES)
            atual?.sair()
        }

        /** O Dart de [canal] vai acabar com a tela dele. */
        fun desligarComATela(canal: CanalDaAnalise, contexto: Context, comAviso: Boolean) {
            if (dono !== canal) return
            val rodando = ligado
            desligar()
            dono = null
            val andamento = ultimo
            if (rodando && comAviso && andamento != null) mostrarParou(contexto, andamento)
        }

        /** Para o cenário servico_de_verdade: o que o Android diz, e não o que se guardou. */
        @Suppress("DEPRECATION")
        fun situacao(contexto: Context): String {
            val gerente =
                contexto.getSystemService(Context.ACTIVITY_SERVICE) as ActivityManager
            // Do Android 8 em diante, só traz os do próprio app.
            val servico = gerente.getRunningServices(Int.MAX_VALUE).firstOrNull {
                it.service.className == ServicoDaAnalise::class.java.name
            }
            return when {
                servico == null -> "parado"
                servico.foreground -> "em_primeiro_plano"
                else -> "ligado"
            }
        }

        private fun mostrarParou(contexto: Context, andamento: AndamentoDaAnalise) {
            try {
                NotificacoesDaAnalise(contexto).mostrarParou(andamento.parou, andamento.canais)
            } catch (_: Exception) {
                // Sem o aviso, o app diz "Parado em…" ao abrir.
            }
        }

        /** Uma resposta por pedido. */
        private fun responder(resposta: Resposta) {
            val quem = pedido ?: return
            pedido = null
            quem(resposta)
        }
    }
}
