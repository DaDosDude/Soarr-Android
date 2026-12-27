package io.github.dadosdude.soarr;

import android.content.ContentResolver;
import android.content.ContentUris;
import android.content.ContentValues;
import android.content.Context;
import android.database.Cursor;
import android.net.Uri;
import android.os.Environment;
import android.provider.MediaStore;

import java.io.OutputStream;
import java.util.ArrayList;

// Soarr's backups in the phone's Downloads folder, through Android's media store (no storage permission needed).
// Android lets an app list only the files it put there itself; others are picked with the file picker.
public class Backups {
    // Saves data as Downloads/<name>; "" when done, else the error
    public static String save(Context ctx, String name, byte[] data) {
        try {
            ContentResolver r = ctx.getContentResolver();
            ContentValues v = new ContentValues();
            v.put(MediaStore.MediaColumns.DISPLAY_NAME, name);
            v.put(MediaStore.MediaColumns.MIME_TYPE, "application/octet-stream");
            v.put(MediaStore.MediaColumns.RELATIVE_PATH, Environment.DIRECTORY_DOWNLOADS);
            v.put(MediaStore.MediaColumns.IS_PENDING, 1);
            Uri uri = r.insert(MediaStore.Downloads.EXTERNAL_CONTENT_URI, v);
            if (uri == null) return "Downloads refused the file";
            try (OutputStream out = r.openOutputStream(uri)) {
                out.write(data);
            }
            ContentValues done = new ContentValues();
            done.put(MediaStore.MediaColumns.IS_PENDING, 0);
            r.update(uri, done, null, null);
            return "";
        } catch (Exception e) {
            return String.valueOf(e.getMessage());
        }
    }

    // Soarr's own backups in Downloads, newest first: name \t content URI \t date (ms) per entry
    public static String[] list(Context ctx) {
        ArrayList<String> out = new ArrayList<>();
        String[] cols = { MediaStore.MediaColumns._ID, MediaStore.MediaColumns.DISPLAY_NAME,
                          MediaStore.MediaColumns.DATE_MODIFIED };
        try (Cursor c = ctx.getContentResolver().query(MediaStore.Downloads.EXTERNAL_CONTENT_URI, cols,
                MediaStore.MediaColumns.DISPLAY_NAME + " LIKE ?", new String[] { "%.soarr" },
                MediaStore.MediaColumns.DATE_MODIFIED + " DESC")) {
            if (c == null) return new String[0];
            while (c.moveToNext()) {
                Uri uri = ContentUris.withAppendedId(MediaStore.Downloads.EXTERNAL_CONTENT_URI, c.getLong(0));
                out.add(c.getString(1) + "\t" + uri.toString() + "\t" + (c.getLong(2) * 1000L));
            }
        } catch (Exception e) {
            return new String[0];
        }
        return out.toArray(new String[0]);
    }
}
