package dev.diachkow.chill;

import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;

/** The alarm, Done on a notification, and whatever makes Android forget the alarm: a restart, an update, another time zone. */
public final class Wake extends BroadcastReceiver {
    @Override public void onReceive(Context context, Intent intent) {
        long item = intent.getLongExtra(Phone.ITEM, 0);
        if (item > 0) Phone.finish(item);
        else Phone.look();
    }
}
