package com.example.codm_stats

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.appwidget.AppWidgetProvider
import android.content.Context
import android.content.Intent
import android.graphics.Color
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetPlugin

class RivalHomeWidgetProvider : AppWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
    ) {
        val data = HomeWidgetPlugin.getData(context)
        for (appWidgetId in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.rival_home_widget)
            views.setTextViewText(
                R.id.rival_widget_title,
                data.getString("rival_widget_title", "ÚLTIMAS 5 PARTIDAS"),
            )
            views.setTextViewText(R.id.rival_widget_kd, data.getString("rival_widget_kd", "—"))
            views.setTextViewText(R.id.rival_widget_delta, data.getString("rival_widget_delta", "—"))

            val resultIds = intArrayOf(
                R.id.rival_result_0, R.id.rival_result_1, R.id.rival_result_2,
                R.id.rival_result_3, R.id.rival_result_4,
            )
            for (index in resultIds.indices) {
                val result = data.getString("rival_widget_result_$index", "—") ?: "—"
                val state = data.getString("rival_widget_result_state_$index", "empty")
                val color = when (state) {
                    "win" -> Color.rgb(0, 151, 57) // verde-bandeira
                    "loss" -> Color.rgb(183, 28, 28) // vermelho-sangue
                    else -> Color.rgb(155, 184, 200)
                }
                views.setTextViewText(resultIds[index], result)
                views.setTextColor(resultIds[index], color)
            }

            val delta = data.getString("rival_widget_delta", "—") ?: "—"
            val deltaColor = when {
                delta == "—" || delta == "0.00" || delta == "+0.00" ->
                    Color.rgb(239, 250, 255)
                delta.startsWith("+") -> Color.rgb(0, 151, 57)
                delta.startsWith("-") -> Color.rgb(183, 28, 28)
                else -> Color.rgb(239, 250, 255)
            }
            views.setTextColor(R.id.rival_widget_delta, deltaColor)

            val launchIntent = context.packageManager.getLaunchIntentForPackage(context.packageName)
            if (launchIntent != null) {
                val pendingIntent = PendingIntent.getActivity(
                    context, 0, launchIntent,
                    PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                )
                views.setOnClickPendingIntent(R.id.rival_widget_container, pendingIntent)
            }
            appWidgetManager.updateAppWidget(appWidgetId, views)
        }
    }
}
