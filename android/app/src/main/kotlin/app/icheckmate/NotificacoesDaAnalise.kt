package app.icheckmate

import android.app.Notification
import android.app.NotificationChannel
import android.app.NotificationManager
import android.app.PendingIntent
import android.content.Context
import android.content.Intent
import android.graphics.drawable.Icon
import android.os.Build

/** Uma notificação que não é a do andamento: "pronta" ou "parou". */
class AvisoDaAnalise(val titulo: String, val texto: String)

/** O que o Dart manda a cada partida vista. */
class AndamentoDaAnalise(
    val titulo: String,
    val texto: String,
    val vistas: Int,
    val total: Int,
    val parar: String,
    /** A que aparece se a análise parar sem o Dart. */
    val parou: AvisoDaAnalise,
    val canais: NomesDosCanais,
)

/** Como os canais aparecem nas configurações do Android. */
class NomesDosCanais(val andamento: String, val pronta: String)

/**
 * As notificações da análise das partidas (C02b3). Os textos vêm todos do Dart
 * (lib/telas/analise_avisos.dart).
 */
class NotificacoesDaAnalise(private val contexto: Context) {
    private val gerente =
        contexto.getSystemService(Context.NOTIFICATION_SERVICE) as NotificationManager

    fun doAndamento(andamento: AndamentoDaAnalise): Notification {
        val parar = Notification.Action.Builder(
            Icon.createWithResource(contexto, R.drawable.notificacao_da_analise),
            andamento.parar,
            aoServico(ServicoDaAnalise.PARAR),
        ).build()
        val notificacao = construtor(CANAL_DO_ANDAMENTO, andamento.canais)
            .setContentTitle(andamento.titulo)
            .setContentText(andamento.texto)
            .setProgress(andamento.total, andamento.vistas, false)
            .setCategory(Notification.CATEGORY_PROGRESS)
            .setOngoing(true)
            .setOnlyAlertOnce(true)
            .setShowWhen(false)
            // Do Android 14 em diante, a pessoa pode arrastá-la.
            .setDeleteIntent(aoServico(ServicoDaAnalise.ARRASTADA))
            .addAction(parar)
        // Sem isto, ela pode demorar 10 s para aparecer.
        if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.S) {
            notificacao.setForegroundServiceBehavior(Notification.FOREGROUND_SERVICE_IMMEDIATE)
        }
        return notificacao.build()
    }

    fun atualizar(andamento: AndamentoDaAnalise) =
        gerente.notify(ID_DO_ANDAMENTO, doAndamento(andamento))

    fun tirarAndamento() = gerente.cancel(ID_DO_ANDAMENTO)

    /** Com o som padrão. */
    fun mostrarPronta(aviso: AvisoDaAnalise, canais: NomesDosCanais) =
        mostrar(aviso, CANAL_DA_PRONTA, canais)

    /** Sem som. */
    fun mostrarParou(aviso: AvisoDaAnalise, canais: NomesDosCanais) =
        mostrar(aviso, CANAL_DO_ANDAMENTO, canais)

    fun tirarAviso() = gerente.cancel(ID_DO_AVISO)

    private fun mostrar(aviso: AvisoDaAnalise, canal: String, canais: NomesDosCanais) =
        gerente.notify(
            ID_DO_AVISO,
            construtor(canal, canais)
                .setContentTitle(aviso.titulo)
                .setContentText(aviso.texto)
                .setStyle(Notification.BigTextStyle().bigText(aviso.texto))
                .setAutoCancel(true)
                .build(),
        )

    private fun construtor(canal: String, canais: NomesDosCanais): Notification.Builder {
        val notificacao = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.O) {
            criarCanais(canais)
            Notification.Builder(contexto, canal)
        } else {
            semCanal(canal)
        }
        return notificacao
            .setSmallIcon(R.drawable.notificacao_da_analise)
            .setContentIntent(abrirAnalise())
    }

    /** Antes do Android 8, a importância e o som vão na própria notificação. */
    @Suppress("DEPRECATION")
    private fun semCanal(canal: String): Notification.Builder {
        val notificacao = Notification.Builder(contexto)
        return if (canal == CANAL_DA_PRONTA) {
            notificacao.setDefaults(Notification.DEFAULT_SOUND)
        } else {
            notificacao.setPriority(Notification.PRIORITY_LOW)
        }
    }

    /** Criar de novo só troca o nome: o que a pessoa escolheu fica. */
    private fun criarCanais(nomes: NomesDosCanais) {
        if (Build.VERSION.SDK_INT < Build.VERSION_CODES.O) return
        gerente.createNotificationChannels(
            listOf(
                NotificationChannel(
                    CANAL_DO_ANDAMENTO,
                    nomes.andamento,
                    NotificationManager.IMPORTANCE_LOW,
                ),
                NotificationChannel(
                    CANAL_DA_PRONTA,
                    nomes.pronta,
                    NotificationManager.IMPORTANCE_DEFAULT,
                ),
            ),
        )
    }

    /**
     * Igual à do ícone do app (MAIN e LAUNCHER): se ela for a que cria a tarefa,
     * o ícone volta para a mesma tela em vez de abrir outra por cima. Sem
     * CLEAR_TOP, com o seletor de arquivos por cima, o Android só traria o app
     * para a frente, e o toque se perderia.
     */
    private fun abrirAnalise(): PendingIntent = PendingIntent.getActivity(
        contexto,
        0,
        Intent(contexto, MainActivity::class.java)
            .setAction(Intent.ACTION_MAIN)
            .addCategory(Intent.CATEGORY_LAUNCHER)
            .putExtra(MainActivity.ABRIR_ANALISE, true)
            .addFlags(
                Intent.FLAG_ACTIVITY_NEW_TASK or
                    Intent.FLAG_ACTIVITY_CLEAR_TOP or
                    Intent.FLAG_ACTIVITY_SINGLE_TOP,
            ),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    private fun aoServico(acao: String): PendingIntent = PendingIntent.getService(
        contexto,
        0,
        Intent(contexto, ServicoDaAnalise::class.java).setAction(acao),
        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
    )

    companion object {
        const val ID_DO_ANDAMENTO = 1

        /** Um só para os dois avisos: o novo entra no lugar do anterior. */
        private const val ID_DO_AVISO = 2

        private const val CANAL_DO_ANDAMENTO = "analise_andamento"
        private const val CANAL_DA_PRONTA = "analise_pronta"
    }
}
