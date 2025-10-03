// ignore_for_file: use_build_context_synchronously

import 'dart:io';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:webview_flutter/webview_flutter.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class NativePdfGenerator {
  static const platform = MethodChannel('pdf_channel');

  static Future<String?> generatePdf() async {
    try {
      final String? path = await platform.invokeMethod('generatePdf');
      return path; // returns file path to the generated PDF
    } on PlatformException catch (e) {
      print("Failed to generate PDF: '${e.message}'.");
      return null;
    }
  }
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Multilingual PDF Demo',
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const PdfHomePage(),
    );
  }
}

class PdfHomePage extends StatefulWidget {
  const PdfHomePage({super.key});

  @override
  State<PdfHomePage> createState() => _PdfHomePageState();
}

class _PdfHomePageState extends State<PdfHomePage> {
  late final WebViewController _controller;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _controller = WebViewController()
      ..setJavaScriptMode(JavaScriptMode.unrestricted)
      ..addJavaScriptChannel(
        'Callback',
        onMessageReceived: (message) {
          _processPdfData(message.message);
        },
      )
      ..loadFlutterAsset("assets/pdf_engine/index.html");
  }

  Future<void> _processPdfData(String base64Pdf) async {
    try {
      final bytes = base64Decode(base64Pdf);
      final dir = await getTemporaryDirectory();
      final file = File('${dir.path}/document.pdf');
      await file.writeAsBytes(bytes);
      await SharePlus.instance.share(ShareParams(files: [XFile(file.path)]));
    } catch (e) {
      debugPrint('PDF Processing Error: $e');
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('PDF Processing Failed: $e')));
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _generatePdf() async {
    setState(() {
      _isLoading = true;
    });

    // generate sample table data with 100 items
    final tableData = List.generate(100, (i) {
      return {
        "ID": i + 1,
        "Name": "Items ${i + 1}", //वस्तु
        "Price": (20 + i * 1.5).toStringAsFixed(2),
        "Stock": (i % 25).toString(),
      };
    });

    final dataJson = jsonEncode(tableData).replaceAll("'", "\\'");

    final js =
        "generatePDF('Product Catalog', 'This is a sample PDF with 100 table items.', $dataJson)";
    debugPrint('Executing JS: $js');
    await _controller.runJavaScript(js);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PDF Generator')),
      body: Stack(
        children: [
          Column(
            children: [
              Expanded(child: WebViewWidget(controller: _controller)),
              ElevatedButton(
                onPressed: _isLoading ? null : _generatePdf,
                child: const Text('Generate PDF with 100 Table Rows'),
              ),
              ElevatedButton(
                onPressed: () async {
                  final pdfPath = await NativePdfGenerator.generatePdf();
                  if (pdfPath != null) {
                    print("PDF generated at: $pdfPath");
                    try {
                      final bytes = await File(pdfPath).readAsBytes();
                      final dir = await getTemporaryDirectory();
                      final file = File('${dir.path}/native_file.pdf');
                      await file.writeAsBytes(bytes);
                      await SharePlus.instance.share(
                        ShareParams(files: [XFile(file.path)]),
                      );
                    } catch (e) {
                      debugPrint('PDF Processing Error: $e');
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('PDF Processing Failed: $e')),
                      );
                    } finally {
                      if (mounted) setState(() => _isLoading = false);
                    }
                  }
                },
                child: Text("Generate Native PDF"),
              ),
            ],
          ),
          if (_isLoading)
            Container(
              color: Colors.black26,
              child: const Center(child: CircularProgressIndicator()),
            ),
        ],
      ),
    );
  }
}
