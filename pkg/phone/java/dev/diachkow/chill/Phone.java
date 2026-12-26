package dev.diachkow.chill;

import android.Manifest;
import android.app.AlarmManager;
import android.app.Application;
import android.app.Notification;
import android.app.NotificationChannel;
import android.app.NotificationManager;
import android.app.PendingIntent;
import android.appwidget.AppWidgetManager;
import android.content.ComponentName;
import android.content.Intent;
import android.content.res.Configuration;
import android.net.Uri;
import android.os.Build;
import android.provider.Settings;
import android.service.notification.StatusBarNotification;
import android.view.View;
import android.widget.RemoteViews;

import java.nio.charset.StandardCharsets;
import java.time.LocalDate;
import java.time.ZoneId;
import java.util.Arrays;

/** What Blood asks of Android, called by phone.c, and what Android tells Blood. Decides nothing. */
public final class Phone extends Application {
    private static final String REMINDERS = "reminders";
    static final String ITEM = "item";
    static Phone app;
    /** The open app, or null. Only for the main thread. */
    static MainActivity window;

    /** Reminds you of what is due, and sets the alarm for what comes next. */
    static native void look();
    static native void finish(long item);

    @Override public void onCreate() {
        super.onCreate();
        app = this;
        System.loadLibrary("chill");
        NotificationChannel channel =
            new NotificationChannel(REMINDERS, getString(R.string.reminders), NotificationManager.IMPORTANCE_HIGH);
        notifications().createNotificationChannel(channel);
    }

    private static NotificationManager notifications() { return app.getSystemService(NotificationManager.class); }

    static byte[] folder() { return app.getFilesDir().getPath().getBytes(StandardCharsets.UTF_8); }

    static boolean isDark() {
        int mode = app.getResources().getConfiguration().uiMode & Configuration.UI_MODE_NIGHT_MASK;
        return mode == Configuration.UI_MODE_NIGHT_YES;
    }

    static boolean mayNotify() {
        NotificationChannel channel = notifications().getNotificationChannel(REMINDERS);
        return notifications().areNotificationsEnabled() && channel.getImportance() != NotificationManager.IMPORTANCE_NONE;
    }

    static void askToNotify() {
        if (Build.VERSION.SDK_INT < 33) return;
        onScreen(activity -> activity.requestPermissions(new String[] { Manifest.permission.POST_NOTIFICATIONS }, 0));
    }

    static void openNotificationSettings() {
        onScreen(activity -> activity.startActivity(new Intent(Settings.ACTION_APP_NOTIFICATION_SETTINGS)
            .putExtra(Settings.EXTRA_APP_PACKAGE, activity.getPackageName())));
    }

    static void changed() { onScreen(MainActivity::look); }

    static void reserveEdges(int top, int bottom) { onScreen(activity -> activity.reserveEdges(top, bottom)); }

    private interface Deed { void on(MainActivity activity); }

    private static void onScreen(Deed deed) {
        app.getMainExecutor().execute(() -> {
            if (window != null) deed.on(window);
        });
    }

    static void show(long item, byte[] text) {
        String words = new String(text, StandardCharsets.UTF_8);
        // The address tells one item's intents from another's: Android ignores extras when it compares them.
        Uri address = Uri.parse("chill://item/" + item);
        int flags = PendingIntent.FLAG_IMMUTABLE | PendingIntent.FLAG_UPDATE_CURRENT;
        PendingIntent open = PendingIntent.getActivity(app, 0,
            new Intent(app, MainActivity.class).setData(address).putExtra(ITEM, item), flags);
        PendingIntent done = PendingIntent.getBroadcast(app, 0,
            // Once, or a second tap on Done would finish the next day of an item that repeats.
            new Intent(app, Wake.class).setData(address).putExtra(ITEM, item), flags | PendingIntent.FLAG_ONE_SHOT);
        Notification notice = new Notification.Builder(app, REMINDERS)
            .setSmallIcon(R.drawable.tray)
            .setColor(app.getColor(R.color.accent))
            .setContentTitle(words)
            .setStyle(new Notification.BigTextStyle().setBigContentTitle(words))
            .setCategory(Notification.CATEGORY_REMINDER)
            .setContentIntent(open)
            .addAction(new Notification.Action.Builder(null, app.getString(R.string.done), done).build())
            .build();
        notifications().notify(Long.toString(item), 0, notice);
    }

    /** Takes away the notifications of every other item. */
    static void keepOnly(long[] items) {
        Arrays.sort(items);
        for (StatusBarNotification notice : notifications().getActiveNotifications()) {
            // Android adds one of its own when it groups them, and takes it away again.
            if ((notice.getNotification().flags & Notification.FLAG_GROUP_SUMMARY) != 0) continue;
            String tag = notice.getTag();
            if (Arrays.binarySearch(items, Long.parseLong(tag)) < 0) notifications().cancel(tag, notice.getId());
        }
    }

    private static int[] widgets() {
        return AppWidgetManager.getInstance(app).getAppWidgetIds(new ComponentName(app, Widget.class));
    }

    static boolean hasWidget() { return widgets().length > 0; }

    /** `kind` is 2 for an item that is due, 1 for one that can wait, and 0 if there is none. */
    static void showWidget(byte[] text, byte[] when, int kind) {
        int card = kind == 2 ? R.drawable.widget_due : kind == 1 ? R.drawable.widget_waits : R.drawable.widget_sheet;
        int ink = kind == 2 ? R.color.due_ink : kind == 1 ? R.color.waits_ink : R.color.sheet_ink;
        RemoteViews views = new RemoteViews(app.getPackageName(), R.layout.widget);
        views.setInt(android.R.id.background, "setBackgroundResource", card);
        views.setTextViewText(R.id.text, new String(text, StandardCharsets.UTF_8));
        views.setTextViewText(R.id.when, new String(when, StandardCharsets.UTF_8));
        views.setViewVisibility(R.id.when, when.length > 0 ? View.VISIBLE : View.GONE);
        for (int id : new int[] { R.id.text, R.id.when }) {
            // By name, it follows day and night. Before Android 12 it can't, and the widget looks the same by night.
            if (Build.VERSION.SDK_INT >= 31) views.setColor(id, "setTextColor", ink);
            else views.setTextColor(id, app.getColor(ink));
        }
        Intent open = app.getPackageManager().getLaunchIntentForPackage(app.getPackageName());
        views.setOnClickPendingIntent(android.R.id.background, PendingIntent.getActivity(app, 0, open, PendingIntent.FLAG_IMMUTABLE));
        AppWidgetManager.getInstance(app).updateAppWidget(widgets(), views);
    }

    /** `day` counts from 1970 and `minute` from midnight, where the phone is. Without a minute there is no alarm. */
    static void wakeAt(long day, int minute) {
        AlarmManager alarms = app.getSystemService(AlarmManager.class);
        PendingIntent wake = PendingIntent.getBroadcast(app, 0, new Intent(app, Wake.class), PendingIntent.FLAG_IMMUTABLE);
        if (minute < 0) {
            alarms.cancel(wake);
            return;
        }
        long at = LocalDate.ofEpochDay(day).atTime(minute / 60, minute % 60).atZone(ZoneId.systemDefault()).toInstant().toEpochMilli();
        if (Build.VERSION.SDK_INT < 31 || alarms.canScheduleExactAlarms()) {
            alarms.setExactAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, wake);
        } else {
            alarms.setAndAllowWhileIdle(AlarmManager.RTC_WAKEUP, at, wake); // some minutes late, but it comes
        }
    }
}
