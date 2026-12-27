package io.github.dadosdude.soarr;

import android.content.Intent;
import android.database.Cursor;
import android.net.Uri;
import android.os.Bundle;
import android.provider.OpenableColumns;

import org.qtproject.qt.android.bindings.QtActivity;

import java.io.File;
import java.io.FileOutputStream;
import java.io.InputStream;
import java.io.OutputStream;
import java.util.ArrayList;

// Soarr's activity: links handed over by other apps (a magnet link tapped in the browser, a .torrent / .nzb file
// opened or shared) go to Soarr's LinkHandler, as the link helper and D-Bus do on Sailfish. A file comes as a
// content:// address: it is copied to Soarr's cache under its own name, so Soarr gets a .torrent / .nzb path.
public class SoarrActivity extends QtActivity {
    private static final ArrayList<String> pending = new ArrayList<>();
    private static boolean ready = false;

    private static native void linkReceived(String link);

    // Soarr (C++) is ready for links: those that came first, and from now on directly
    public static synchronized String[] takePending() {
        ready = true;
        String[] out = pending.toArray(new String[0]);
        pending.clear();
        return out;
    }

    private static synchronized void deliver(String link) {
        if (link == null || link.isEmpty()) return;
        if (ready) linkReceived(link);
        else pending.add(link);
    }

    @Override
    public void onCreate(Bundle saved) {
        super.onCreate(saved);
        // copies of handed-over files older than a day: long since sent to the downloader
        File[] old = new File(getCacheDir(), "links").listFiles();
        if (old != null)
            for (File f : old) if (System.currentTimeMillis() - f.lastModified() > 24L * 3600 * 1000) f.delete();
        if (saved == null) handle(getIntent());
    }

    @Override
    public void onNewIntent(Intent intent) {
        super.onNewIntent(intent);
        setIntent(intent);
        handle(intent);
    }

    private void handle(Intent intent) {
        if (intent == null) return;
        String action = intent.getAction();
        if (Intent.ACTION_VIEW.equals(action)) {
            take(intent.getData(), intent.getType());
        } else if (Intent.ACTION_SEND.equals(action)) {
            String text = intent.getStringExtra(Intent.EXTRA_TEXT);
            if (text != null && text.trim().toLowerCase().startsWith("magnet:")) deliver(text.trim());
            Uri stream = intent.getParcelableExtra(Intent.EXTRA_STREAM);
            if (stream != null) take(stream, intent.getType());
        }
    }

    private void take(Uri uri, String type) {
        if (uri == null) return;
        String scheme = uri.getScheme() == null ? "" : uri.getScheme().toLowerCase();
        if (scheme.equals("magnet")) { deliver(uri.toString()); return; }
        if (!scheme.equals("content") && !scheme.equals("file")) return;
        String path = copy(uri, type);
        if (path != null) deliver(path);
    }

    // The file into the cache (links/), named as it was, with .torrent / .nzb by its type when the name has none
    private String copy(Uri uri, String type) {
        String name = null;
        try (Cursor c = getContentResolver().query(uri, new String[] { OpenableColumns.DISPLAY_NAME }, null, null, null)) {
            if (c != null && c.moveToFirst()) name = c.getString(0);
        } catch (Exception e) { }
        if (name == null) name = uri.getLastPathSegment();
        if (name == null || name.isEmpty()) name = "link";
        name = name.replaceAll("[/\\\\]", "_");
        String lower = name.toLowerCase();
        if (!lower.endsWith(".torrent") && !lower.endsWith(".nzb")) {
            if (type != null && type.contains("bittorrent")) name += ".torrent";
            else if (type != null && type.contains("nzb")) name += ".nzb";
            else return null;
        }
        File dir = new File(getCacheDir(), "links");
        dir.mkdirs();
        File out = new File(dir, name);
        try (InputStream in = getContentResolver().openInputStream(uri); OutputStream os = new FileOutputStream(out)) {
            if (in == null) return null;
            byte[] buf = new byte[65536];
            long total = 0;
            int n;
            while ((n = in.read(buf)) > 0) {
                total += n;
                if (total > 50L * 1024 * 1024) return null;       // a .torrent / .nzb is never that big
                os.write(buf, 0, n);
            }
        } catch (Exception e) {
            return null;
        }
        return out.getAbsolutePath();
    }
}
