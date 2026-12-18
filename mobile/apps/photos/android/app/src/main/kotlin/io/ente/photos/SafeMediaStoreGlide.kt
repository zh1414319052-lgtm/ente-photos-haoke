package io.ente.photos

import android.content.ContentResolver
import android.content.Context
import android.net.Uri
import android.os.Build
import android.os.ParcelFileDescriptor
import android.provider.MediaStore
import android.util.Log
import com.bumptech.glide.Glide
import com.bumptech.glide.Priority
import com.bumptech.glide.load.DataSource
import com.bumptech.glide.load.Options
import com.bumptech.glide.load.data.DataFetcher
import com.bumptech.glide.load.model.ModelLoader
import com.bumptech.glide.load.model.ModelLoaderFactory
import com.bumptech.glide.load.model.MultiModelLoaderFactory
import com.bumptech.glide.signature.ObjectKey
import java.io.Closeable
import java.io.FileNotFoundException
import java.io.InputStream

/**
 * Workaround for Glide 4.15.1 `QMediaStoreUriLoader` on Android 10+ OEM ROMs
 * (notably MIUI / HyperOS): when a user grants "while using the app" media access
 * or restricts location metadata, the system can mark `ACCESS_MEDIA_LOCATION` as
 * `granted=true` with `REVOKED_COMPAT` while setting its AppOp to `ignore`.
 * Glide's `context.checkSelfPermission(...)` still returns `PERMISSION_GRANTED`
 * and appends `MediaStore.setRequireOriginal(uri)`, causing `MediaProvider` to
 * throw `UnsupportedOperationException` and leaving all thumbnails blank.
 *
 * Prepending this loader for `content://media/...` URIs opens the standard
 * MediaStore stream/FD without `requireOriginal` (thumbnails do not need GPS EXIF
 * coordinates, and Android preserves EXIF orientation).
 */
internal object SafeMediaStoreGlide {
  private const val TAG = "SafeMediaStoreGlide"

  @Volatile private var installed = false

  fun install(context: Context) {
    if (Build.VERSION.SDK_INT < Build.VERSION_CODES.Q || installed) return
    val appContext = context.applicationContext
    try {
      val registry = Glide.get(appContext).registry
      registry.prepend(
        Uri::class.java,
        InputStream::class.java,
        Factory(appContext.contentResolver, InputStream::class.java) { cr, uri ->
          cr.openInputStream(uri)
        },
      )
      registry.prepend(
        Uri::class.java,
        ParcelFileDescriptor::class.java,
        Factory(appContext.contentResolver, ParcelFileDescriptor::class.java) { cr, uri ->
          cr.openFileDescriptor(uri, "r")
        },
      )
      installed = true
    } catch (t: Throwable) {
      Log.w(TAG, "Failed to install SafeMediaStoreGlide loader", t)
    }
  }

  private fun isMediaStoreUri(uri: Uri): Boolean =
    ContentResolver.SCHEME_CONTENT == uri.scheme && MediaStore.AUTHORITY == uri.authority

  private fun stripRequireOriginal(uri: Uri): Uri {
    if (uri.getQueryParameter("requireOriginal") == null) return uri
    val builder = uri.buildUpon().clearQuery()
    for (name in uri.queryParameterNames) {
      if (name == "requireOriginal") continue
      for (value in uri.getQueryParameters(name)) {
        builder.appendQueryParameter(name, value)
      }
    }
    return builder.build()
  }

  private class Factory<DataT : Closeable>(
    private val contentResolver: ContentResolver,
    private val dataClass: Class<DataT>,
    private val opener: (ContentResolver, Uri) -> DataT?,
  ) : ModelLoaderFactory<Uri, DataT> {
    override fun build(multiFactory: MultiModelLoaderFactory): ModelLoader<Uri, DataT> =
      Loader(contentResolver, dataClass, opener)

    override fun teardown() = Unit
  }

  private class Loader<DataT : Closeable>(
    private val contentResolver: ContentResolver,
    private val dataClass: Class<DataT>,
    private val opener: (ContentResolver, Uri) -> DataT?,
  ) : ModelLoader<Uri, DataT> {
    override fun handles(model: Uri): Boolean = isMediaStoreUri(model)

    override fun buildLoadData(
      model: Uri,
      width: Int,
      height: Int,
      options: Options,
    ): ModelLoader.LoadData<DataT> =
      ModelLoader.LoadData(
        ObjectKey(model),
        Fetcher(contentResolver, stripRequireOriginal(model), dataClass, opener),
      )
  }

  private class Fetcher<DataT : Closeable>(
    private val contentResolver: ContentResolver,
    private val uri: Uri,
    private val dataClass: Class<DataT>,
    private val opener: (ContentResolver, Uri) -> DataT?,
  ) : DataFetcher<DataT> {
    @Volatile private var resource: DataT? = null

    override fun loadData(priority: Priority, callback: DataFetcher.DataCallback<in DataT>) {
      try {
        val opened =
          opener(contentResolver, uri)
            ?: throw FileNotFoundException("ContentResolver returned null for $uri")
        resource = opened
        callback.onDataReady(opened)
      } catch (e: Exception) {
        callback.onLoadFailed(e)
      }
    }

    override fun cleanup() {
      val current = resource ?: return
      resource = null
      runCatching { current.close() }
    }

    override fun cancel() = Unit

    override fun getDataClass(): Class<DataT> = dataClass

    override fun getDataSource(): DataSource = DataSource.LOCAL
  }
}
