import UIKit
import Flutter
import PDFKit

@main
@objc class AppDelegate: FlutterAppDelegate {
    override func application(
        _ application: UIApplication,
        didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
    ) -> Bool {
        GeneratedPluginRegistrant.register(with: self) 
        let controller : FlutterViewController = window?.rootViewController as! FlutterViewController
        let channel = FlutterMethodChannel(name: "pdf_channel", binaryMessenger: controller.binaryMessenger)
        
        channel.setMethodCallHandler({
            (call: FlutterMethodCall, result: FlutterResult) -> Void in
            if call.method == "generatePdf" {
                if let path = self.generatePdf() {
                    result(path)
                } else {
                    result(FlutterError(code: "PDF_ERROR", message: "Failed to generate PDF", details: nil))
                }
            }
        })

        return super.application(application, didFinishLaunchingWithOptions: launchOptions)
    }


    private func generatePdf() -> String? {
        let fileName = "sample.pdf"
        let tempDir = NSTemporaryDirectory()
        let filePath = (tempDir as NSString).appendingPathComponent(fileName)

        let pageWidth: CGFloat = 595
        let pageHeight: CGFloat = 842
        let itemsPerPage = 40

        let data = (1...100).map { "Item #\($0) - こんにちは世界" }
        let attrs: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14)
        ]

        let pageRect = CGRect(x: 0, y: 0, width: 595, height: 842) // A4 size
        let renderer = UIGraphicsPDFRenderer(bounds: pageRect)

       do {
        try renderer.writePDF(to: URL(fileURLWithPath: filePath)) { context in
            var itemCount = 0
            var yPos: CGFloat = 50

            for (index, item) in data.enumerated() {
                if itemCount % itemsPerPage == 0 {
                    if index != 0 {
                        // finish previous page
                    }
                    context.beginPage()
                    yPos = 50
                }

                item.draw(at: CGPoint(x: 50, y: yPos), withAttributes: attrs)
                yPos += 20
                itemCount += 1
            }
        }
        return filePath
    } catch {
        print("Error generating multipage PDF: \(error)")
        return nil
    }
}
}
            // "Hello PDF - English".draw(at: CGPoint(x: 50, y: 50), withAttributes: attrs)
            //     "नमस्ते दुनिया - Hindi".draw(at: CGPoint(x: 50, y: 100), withAttributes: attrs)
            //     "こんにちは世界 - Japanese".draw(at: CGPoint(x: 50, y: 150), withAttributes: attrs)
            //     "你好世界 - Chinese".draw(at: CGPoint(x: 50, y: 200), withAttributes: attrs)
            //     "안녕하세요 세계 - Korean".draw(at: CGPoint(x: 50, y: 250), withAttributes: attrs)