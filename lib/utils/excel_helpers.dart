import 'dart:io';
import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:open_file/open_file.dart';

class ExcelHelper {
  static Future<String?> exportToExcel(List<dynamic> data) async {
    // Create a new Excel document
    var excel = Excel.createExcel();

    // Create a sheet
    String sheetName = "Sheet1";
    Sheet sheetObject = excel[sheetName];

    // Add column names (first row)
    List<dynamic> columnNames = data[0];
    List<TextCellValue> textColumnNames = columnNames
        .map((e) => TextCellValue(e.toString()))
        .toList();
    sheetObject.insertRowIterables(textColumnNames, 0);

    // Add rows of data (subsequent rows)
    List<dynamic> rows = data[1];
    for (int i = 0; i < rows.length; i++) {
      List<TextCellValue> row = [];
      for (int j = 0; j < rows[i].length; j++) {
        row.add(TextCellValue(rows[i][j].toString()));
      }
      sheetObject.insertRowIterables(row, i + 1);
    }

    // Save the file
    var fileBytes = excel.save();
    if (fileBytes != null) {
      // Save the file in the application's external storage (Downloads directory)
      Directory? directory = await getExternalStorageDirectory();
      String filePath = "${directory?.path}/output.xlsx";
      File(filePath)
        ..createSync(recursive: true)
        ..writeAsBytesSync(fileBytes);

      // Open the file
      OpenFile.open(filePath,linuxUseGio: false, linuxByProcess: true);

      return filePath;
    }
    return null;
  }
}
