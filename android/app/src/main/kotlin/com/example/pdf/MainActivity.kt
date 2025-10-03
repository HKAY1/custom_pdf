package com.example.pdf
import io.flutter.embedding.android.FlutterFragmentActivity

import android.content.Context
import android.graphics.Paint
import android.graphics.Typeface
import android.graphics.pdf.PdfDocument
import android.os.Environment
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import java.io.File
import java.io.FileOutputStream

class MainActivity: FlutterFragmentActivity() {
    private val CHANNEL = "pdf_channel"

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler {
                call, result ->
            if (call.method == "generatePdf") {
                val path = generatePdf(this)
                result.success(path)
            } else {
                result.notImplemented()
            }
        }
    }

private fun generatePdf(context: Context): String {
    val pdfDocument = PdfDocument()
    val paint = Paint()
    paint.typeface = Typeface.create("sans-serif", Typeface.NORMAL)
    paint.textSize = 16f

    val pageWidth = 595
    val pageHeight = 842
    val itemsPerPage = 40 // adjust based on font size

    val data = (1..100).map { "Item #$it - नमस्ते दुनिया" } // sample data
    var pageNumber = 1
    var yPos = 50f
    var itemCount = 0

    fun newPage(): PdfDocument.Page {
        val pageInfo = PdfDocument.PageInfo.Builder(pageWidth, pageHeight, pageNumber).create()
        val page = pdfDocument.startPage(pageInfo)
        yPos = 50f
        return page
    }

    var page = newPage()
    val canvas = page.canvas

    for (item in data) {
        if (itemCount % itemsPerPage == 0 && itemCount > 0) {
            pdfDocument.finishPage(page)
            pageNumber++
            page = newPage()
        }
        page.canvas.drawText(item, 50f, yPos, paint)
        yPos += 20f
        itemCount++
    }

    pdfDocument.finishPage(page)

    val file = File(context.getExternalFilesDir(Environment.DIRECTORY_DOCUMENTS), "multipage.pdf")
    pdfDocument.writeTo(FileOutputStream(file))
    pdfDocument.close()

    return file.absolutePath
}
}

