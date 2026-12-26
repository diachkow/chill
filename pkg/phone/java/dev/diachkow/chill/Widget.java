package dev.diachkow.chill;

import android.appwidget.AppWidgetManager;
import android.appwidget.AppWidgetProvider;
import android.content.Context;

/** The front card on the home screen. */
public final class Widget extends AppWidgetProvider {
    /** One was added, or the phone restarted. */
    @Override public void onUpdate(Context context, AppWidgetManager widgets, int[] ids) { Phone.look(); }
}
