package dev.diachkow.chill;

import android.app.Activity;
import android.content.BroadcastReceiver;
import android.content.Context;
import android.content.Intent;
import android.content.IntentFilter;
import android.content.res.Configuration;
import android.graphics.Color;
import android.graphics.Rect;
import android.graphics.Region;
import android.os.Build;
import android.os.Bundle;
import android.view.View;
import android.view.Window;
import android.widget.FrameLayout;
import java.nio.ByteBuffer;
import java.nio.ByteOrder;
import java.util.List;
import org.bloodlang.ui.BloodView;

/** Shows the view that Blood draws, and tells it what happens around it. */
public final class MainActivity extends Activity {
    // As in apps/android/main.blood.
    private static final int LOOK = 1, OPEN = 2;
    private BloodView view;

    private final BroadcastReceiver minute = new BroadcastReceiver() {
        @Override public void onReceive(Context context, Intent intent) { look(); }
    };

    @Override protected void onCreate(Bundle state) {
        super.onCreate(state);
        Window window = getWindow();
        window.setStatusBarColor(Color.TRANSPARENT);
        window.setNavigationBarColor(Color.TRANSPARENT);
        if (Build.VERSION.SDK_INT >= 29) window.setNavigationBarContrastEnforced(false);
        if (Build.VERSION.SDK_INT >= 30) window.setDecorFitsSystemWindows(false);
        else window.getDecorView().setSystemUiVisibility(View.SYSTEM_UI_FLAG_LAYOUT_STABLE
            | View.SYSTEM_UI_FLAG_LAYOUT_FULLSCREEN | View.SYSTEM_UI_FLAG_LAYOUT_HIDE_NAVIGATION);
        view = new BloodView(this);
        view.setId(1); // the same each time, so that Android gives the view its state back
        view.setDefaultFocusHighlightEnabled(false); // with a keyboard, it would darken the whole screen
        // Android doesn't draw the parts of a window that a SurfaceView fills, and doesn't notice when BloodView moves its text
        // field over one, so you couldn't see what is in the field. This says that there are no such parts.
        FrameLayout whole = new FrameLayout(this) {
            @Override public boolean gatherTransparentRegion(Region region) {
                region.setEmpty();
                return false;
            }
        };
        whole.addView(view);
        setContentView(whole);
        paintBars();
        if (state == null) open(getIntent());
    }

    /** The symbols in Android's own bars have to stand out from our ground. */
    private void paintBars() {
        view.setDarkStatusBarIcons(!Phone.isDark());
        View decor = getWindow().getDecorView();
        int flags = decor.getSystemUiVisibility(), dark = View.SYSTEM_UI_FLAG_LIGHT_NAVIGATION_BAR;
        decor.setSystemUiVisibility(Phone.isDark() ? flags & ~dark : flags | dark);
    }

    @Override protected void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        open(intent);
    }

    private void open(Intent intent) {
        long item = intent.getLongExtra(Phone.ITEM, 0);
        if (item == 0) return;
        byte[] data = ByteBuffer.allocate(8).order(ByteOrder.LITTLE_ENDIAN).putLong(item).array();
        view.post(() -> view.postEvent(OPEN, data)); // waits until the view is there
    }

    void reserveEdges(int top, int bottom) {
        if (Build.VERSION.SDK_INT < 29) return; // Back was a button until then
        float density = getResources().getDisplayMetrics().density;
        view.setSystemGestureExclusionRects(top == bottom ? List.of()
            : List.of(new Rect(0, Math.round(top * density), view.getWidth(), Math.round(bottom * density))));
    }

    void look() { view.postEvent(LOOK, null); }

    @Override protected void onStart() {
        super.onStart();
        Phone.window = this;
        registerReceiver(minute, new IntentFilter(Intent.ACTION_TIME_TICK));
        look();
    }

    @Override protected void onStop() {
        unregisterReceiver(minute);
        Phone.window = null;
        super.onStop();
    }

    @Override public void onRequestPermissionsResult(int code, String[] permissions, int[] results) { look(); }

    @Override public void onConfigurationChanged(Configuration now) {
        super.onConfigurationChanged(now);
        paintBars();
        look();
    }
}
