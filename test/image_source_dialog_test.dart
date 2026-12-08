import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recipedia/utils/image_picker_utils.dart';

void main() {
  late File? result;
  var finished = false;

  Future<void> open(
    WidgetTester tester, {
    Future<File?> Function()? camera,
    Future<File?> Function()? gallery,
    Future<File?> Function(File)? crop,
  }) async {
    result = null;
    finished = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => Scaffold(
            body: TextButton(
              onPressed: () async {
                result = await ImagePickerUtils.showImageSourceDialog(
                  context,
                  pickFromCamera: camera ?? () async => null,
                  pickFromGallery: gallery ?? () async => null,
                  crop: crop ?? (file) async => file,
                );
                finished = true;
              },
              child: const Text('open'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('open'));
    await tester.pumpAndSettle();
  }

  testWidgets('returns the cropped camera image', (tester) async {
    final picked = File('picked.jpg');
    final cropped = File('cropped.jpg');
    File? cropInput;
    await open(
      tester,
      camera: () async => picked,
      crop: (file) async {
        cropInput = file;
        return cropped;
      },
    );
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(finished, true);
    expect(result, cropped);
    expect(cropInput, picked);
    expect(find.text('Select Image Source'), findsNothing);
  });

  testWidgets('returns the cropped gallery image', (tester) async {
    final cropped = File('cropped.jpg');
    await open(
      tester,
      gallery: () async => File('picked.jpg'),
      crop: (file) async => cropped,
    );
    await tester.tap(find.text('Gallery'));
    await tester.pumpAndSettle();
    expect(result, cropped);
  });

  testWidgets('keeps the dialog open when nothing is picked', (tester) async {
    await open(tester);
    await tester.tap(find.text('Camera'));
    await tester.pumpAndSettle();
    expect(finished, false);
    expect(find.text('Select Image Source'), findsOneWidget);
  });

  testWidgets('returns null when the dialog is dismissed', (tester) async {
    await open(tester);
    await tester.tapAt(const Offset(5, 5));
    await tester.pumpAndSettle();
    expect(finished, true);
    expect(result, isNull);
  });
}
