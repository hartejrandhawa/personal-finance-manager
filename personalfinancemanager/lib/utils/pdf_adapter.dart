import 'dart:io';
import 'package:syncfusion_flutter_pdf/pdf.dart';
import 'dart:typed_data';


class PdfAdapter {
    String getPdfText(String filePath) {
      PdfDocument document = PdfDocument(inputBytes: File(filePath).readAsBytesSync());
      String text = PdfTextExtractor(document).extractText();
      document.dispose();
      return text;

    }
}