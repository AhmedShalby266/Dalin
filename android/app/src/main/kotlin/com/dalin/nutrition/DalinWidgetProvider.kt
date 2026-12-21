package com.dalin.nutrition

import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetProvider

class DalinWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences
    ) {
        appWidgetIds.forEach { widgetId ->
            val views = RemoteViews(context.packageName, R.layout.dalin_widget).apply {
                setTextViewText(R.id.widget_title, widgetData.getString("dalin_title", "دالين"))
                setTextViewText(R.id.widget_weight, widgetData.getString("dalin_weight", "--"))
                setTextViewText(R.id.widget_remaining, widgetData.getString("dalin_remaining", ""))
                setTextViewText(R.id.widget_metrics, widgetData.getString("dalin_metrics", ""))
            }
            appWidgetManager.updateAppWidget(widgetId, views)
        }
    }
}
