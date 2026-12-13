package app.fluenough

import android.app.PendingIntent
import android.appwidget.AppWidgetManager
import android.content.Context
import android.content.SharedPreferences
import android.net.Uri
import android.view.View
import android.widget.RemoteViews
import es.antonborri.home_widget.HomeWidgetLaunchIntent
import es.antonborri.home_widget.HomeWidgetProvider
import java.util.Calendar
import java.util.Locale

// Written by tools/brand_android.py from tools/android_templates/widget/:
// the medium (2 by 2) home-screen widget (#108). Like DueWidgetProvider it
// draws the text the app stored with the home_widget plugin
// (lib/core/widget/home_widget_summary.dart names the keys) and runs none of
// the app's code, and it polls nothing.
//
// It lists up to three languages with their cards due, for the day the app
// stored them for or the day after (drawn later than that, it only asks to
// open the app), and has a Start button. Start opens MainActivity with the
// address fluenough://widget/start, which the app reads (HomeWidgetKeys.isStart)
// to open Today, where the due session is. A tap anywhere else only opens the
// app. The colours follow the phone's light or dark mode (res/values-night).
class DueMediumWidgetProvider : HomeWidgetProvider() {
    override fun onUpdate(
        context: Context,
        appWidgetManager: AppWidgetManager,
        appWidgetIds: IntArray,
        widgetData: SharedPreferences,
    ) {
        val stored = widgetData.getString("hw_day", null)
        val lines: List<String>
        when (stored) {
            null -> lines = listOf(context.getString(R.string.due_medium_widget_description))
            dayKey(0) -> lines = split(widgetData.getString("hw_langs_today", ""))
            dayKey(-1) -> lines = split(widgetData.getString("hw_langs_next", ""))
            else -> lines = listOf(widgetData.getString("hw_open", "") ?: "")
        }
        // Nothing due: say so, once, on the first row.
        val rows = if (lines.isEmpty()) {
            listOf(widgetData.getString("hw_all_done", "") ?: "")
        } else {
            lines
        }
        val start = widgetData.getString("hw_start", null)
            ?: context.getString(R.string.due_medium_widget_start)
        // One sentence for the screen reader: the same lines as on the widget.
        val spoken = rows.filter { it.isNotEmpty() }.joinToString(", ")
        val rowIds = intArrayOf(
            R.id.due_medium_row1,
            R.id.due_medium_row2,
            R.id.due_medium_row3,
        )
        val open = context.packageManager.getLaunchIntentForPackage(context.packageName)
        for (id in appWidgetIds) {
            val views = RemoteViews(context.packageName, R.layout.due_medium_widget)
            for ((i, rowId) in rowIds.withIndex()) {
                val text = rows.getOrElse(i) { "" }
                views.setTextViewText(rowId, text)
                views.setViewVisibility(rowId, if (text.isEmpty()) View.GONE else View.VISIBLE)
            }
            views.setTextViewText(R.id.due_medium_start, start)
            views.setContentDescription(R.id.due_medium_rows, spoken)
            // The sentence for the button says what it does, not only its label.
            views.setContentDescription(
                R.id.due_medium_start,
                if (spoken.isEmpty()) start else "$start, $spoken",
            )
            if (open != null) {
                views.setOnClickPendingIntent(
                    R.id.due_medium_root,
                    PendingIntent.getActivity(
                        context,
                        0,
                        open,
                        PendingIntent.FLAG_UPDATE_CURRENT or PendingIntent.FLAG_IMMUTABLE,
                    ),
                )
            }
            views.setOnClickPendingIntent(
                R.id.due_medium_start,
                HomeWidgetLaunchIntent.getActivity(
                    context,
                    MainActivity::class.java,
                    Uri.parse("fluenough://widget/start"),
                ),
            )
            appWidgetManager.updateAppWidget(id, views)
        }
    }

    private fun split(text: String?): List<String> =
        (text ?: "").split("\n").filter { it.isNotEmpty() }

    // The local calendar day [offset] days from today, as yyyy-mm-dd.
    private fun dayKey(offset: Int): String {
        val day = Calendar.getInstance()
        day.add(Calendar.DAY_OF_MONTH, offset)
        // Locale.ROOT: the app stored Western digits, whatever the phone's locale.
        return String.format(
            Locale.ROOT,
            "%04d-%02d-%02d",
            day.get(Calendar.YEAR),
            day.get(Calendar.MONTH) + 1,
            day.get(Calendar.DAY_OF_MONTH),
        )
    }
}
