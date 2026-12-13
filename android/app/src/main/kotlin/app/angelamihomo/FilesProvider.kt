package app.angelamihomo

import android.database.Cursor
import android.database.MatrixCursor
import android.os.CancellationSignal
import android.os.ParcelFileDescriptor
import android.provider.DocumentsContract.Document
import android.provider.DocumentsContract.Root
import android.provider.DocumentsProvider
import java.io.File
import java.io.FileNotFoundException

/**
 * SAF root for the system file picker.
 *
 * Scope is deliberately narrow: only the `exports` directory inside
 * the app's private files dir, read-only. The whole files dir holds
 * subscription profiles, credentials and settings, and must never be
 * browsable through the picker. In-app document export/import does
 * not depend on this provider — it goes through the system
 * create/open-document intents (file_picker), which hand the app a
 * single user-chosen URI. This root exists so files the app places
 * in `exports` can be picked up from the system Files app.
 */
class FilesProvider : DocumentsProvider() {

    companion object {
        private const val DEFAULT_ROOT_ID = "0"
        private const val EXPORTS_DIR_NAME = "exports"

        private val DEFAULT_DOCUMENT_COLUMNS = arrayOf(
            Document.COLUMN_DOCUMENT_ID,
            Document.COLUMN_DISPLAY_NAME,
            Document.COLUMN_MIME_TYPE,
            Document.COLUMN_FLAGS,
            Document.COLUMN_SIZE,
        )
        private val DEFAULT_ROOT_COLUMNS = arrayOf(
            Root.COLUMN_ROOT_ID,
            Root.COLUMN_FLAGS,
            Root.COLUMN_ICON,
            Root.COLUMN_TITLE,
            Root.COLUMN_SUMMARY,
            Root.COLUMN_DOCUMENT_ID
        )
    }

    override fun onCreate(): Boolean = true

    override fun queryRoots(projection: Array<String>?): Cursor = MatrixCursor(projection ?: DEFAULT_ROOT_COLUMNS).apply {
        newRow().apply {
            add(Root.COLUMN_ROOT_ID, DEFAULT_ROOT_ID)
            add(Root.COLUMN_FLAGS, Root.FLAG_LOCAL_ONLY)
            add(Root.COLUMN_ICON, R.mipmap.ic_launcher)
            add(Root.COLUMN_TITLE, context!!.getString(R.string.angela_mihomo))
            add(Root.COLUMN_SUMMARY, "Exports")
            add(Root.COLUMN_DOCUMENT_ID, "/")
        }
    }

    override fun queryChildDocuments(
        parentDocumentId: String,
        projection: Array<String>?,
        sortOrder: String?
    ): Cursor {
        val result = MatrixCursor(resolveDocumentProjection(projection))
        val parentFile = resolveSafeFile(parentDocumentId)
        parentFile.listFiles()?.forEach { includeFile(result, it) }
        return result
    }

    override fun queryDocument(documentId: String, projection: Array<String>?): Cursor =
        MatrixCursor(resolveDocumentProjection(projection)).apply { includeFile(this, resolveSafeFile(documentId)) }

    override fun openDocument(
        documentId: String,
        mode: String,
        signal: CancellationSignal?
    ): ParcelFileDescriptor {
        // Read-only root: never honour a write mode, even if a
        // client asks for one.
        if (mode.contains('w') || mode.contains('a') || mode.contains('t')) {
            throw SecurityException("Exports root is read-only")
        }
        return ParcelFileDescriptor.open(
            resolveSafeFile(documentId),
            ParcelFileDescriptor.MODE_READ_ONLY
        )
    }

    private fun exportsRoot(): File {
        val filesDir = context?.filesDir?.canonicalFile
            ?: throw FileNotFoundException(EXPORTS_DIR_NAME)
        val root = File(filesDir, EXPORTS_DIR_NAME)
        if (!root.exists()) root.mkdirs()
        return root.canonicalFile
    }

    private fun resolveSafeFile(documentId: String): File {
        val root = exportsRoot()
        if (documentId == "/") return root
        val file = File(documentId).canonicalFile
        if (!file.startsWith(root)) throw FileNotFoundException(documentId)
        return file
    }

    private fun includeFile(result: MatrixCursor, file: File) {
        result.newRow().apply {
            add(Document.COLUMN_DOCUMENT_ID, file.absolutePath)
            add(Document.COLUMN_DISPLAY_NAME, file.name)
            add(Document.COLUMN_SIZE, file.length())
            // No write/delete support flags: the root is
            // read-only and deleteDocument is not offered.
            add(Document.COLUMN_FLAGS, 0)
            add(Document.COLUMN_MIME_TYPE, getDocumentType(file))
        }
    }

    private fun getDocumentType(file: File): String =
        if (file.isDirectory) Document.MIME_TYPE_DIR else "application/octet-stream"

    private fun resolveDocumentProjection(projection: Array<String>?): Array<String> = projection ?: DEFAULT_DOCUMENT_COLUMNS
}
