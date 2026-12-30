/// Mimo — Drawing controller (koyu tema, normalize koordinatlar).
/// Stroke yönetimi, undo/redo, temizleme ve PNG export.
/// Noktaları 0–1 aralığında normalize saklar, böylece klavye açılıp tuval
/// küçülünce çizim bozulmaz.
import 'dart:typed_data';
import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:mimo/core/constants/app_constants.dart';
import 'package:mimo/features/drawing/drawing_models.dart';

class DrawingController extends ChangeNotifier {
  final List<DrawingStroke> _strokes = [];
  final List<List<DrawingStroke>> _undoStack = [];
  final List<List<DrawingStroke>> _redoStack = [];

  DrawingStroke? _currentStroke;

  /// Mevcut çizim çizgilerinin listesi.
  List<DrawingStroke> get strokes => List.unmodifiable([
    ..._strokes,
    if (_currentStroke != null) _currentStroke!,
  ]);

  /// Çizim boş mu?
  bool get isEmpty => _strokes.isEmpty;

  /// Seçili kalem rengi.
  Color selectedColor = AppColors.primary;

  /// Seçili kalınlık.
  double selectedWidth = 6.0;

  /// Silgi modu açık mı?
  bool isEraserMode = false;

  /// Yeni bir stroke başlatır.
  /// [offset] 0–1 aralığında normalize edilmiş koordinat.
  void startStroke(Offset offset, double pressure) {
    _redoStack.clear();

    _currentStroke = DrawingStroke(
      points: [DrawingPoint(offset: offset, pressure: pressure)],
      color: isEraserMode ? AppColors.surfaceRaised : selectedColor,
      strokeWidth: selectedWidth,
      isEraser: isEraserMode,
    );
  }

  /// Mevcut stroke'a nokta ekler.
  /// [offset] 0–1 aralığında normalize edilmiş koordinat.
  void addPoint(Offset offset, double pressure) {
    if (_currentStroke == null) return;
    // Append in place instead of copying every previous point for each touch
    // event. Copying made long strokes progressively more expensive.
    _currentStroke!.points.add(
      DrawingPoint(offset: offset, pressure: pressure),
    );
    notifyListeners();
  }

  /// Mevcut stroke'ı bitirir ve listesine ekler.
  void endStroke() {
    if (_currentStroke == null) return;

    // Undo stack'e önceki state'i kaydet
    _undoStack.add(List.unmodifiable(_strokes));
    _redoStack.clear();

    _strokes.add(_currentStroke!);
    _currentStroke = null;
    notifyListeners();
  }

  /// Geri al (undo).
  void undo() {
    if (_undoStack.isEmpty) return;

    final previous = _undoStack.removeLast();
    _redoStack.add(List.unmodifiable(_strokes));
    _strokes.clear();
    _strokes.addAll(previous);
    notifyListeners();
  }

  /// İleri al (redo).
  void redo() {
    if (_redoStack.isEmpty) return;

    final next = _redoStack.removeLast();
    _undoStack.add(List.unmodifiable(_strokes));
    _strokes.clear();
    _strokes.addAll(next);
    notifyListeners();
  }

  /// Tüm çizimi temizler.
  void clear() {
    if (_strokes.isEmpty && _currentStroke == null) return;

    _undoStack.add(List.unmodifiable(_strokes));
    _redoStack.clear();
    _strokes.clear();
    _currentStroke = null;
    notifyListeners();
  }

  /// Şeffaf PNG export eder (strokes ile boyanmış, arkaplan şeffaf).
  /// [width] ve [height] piksel cinsinden çıktı boyutu (ör. 1024×1024).
  Future<Uint8List> exportPNG({
    required int width,
    required int height,
    Color backgroundColor = AppColors.paper,
  }) async {
    final recorder = PictureRecorder();
    final canvas = Canvas(recorder);
    canvas.drawRect(
      Rect.fromLTWH(0, 0, width.toDouble(), height.toDouble()),
      Paint()..color = backgroundColor,
    );

    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color
        ..strokeWidth = stroke.strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..blendMode = stroke.isEraser ? BlendMode.clear : BlendMode.srcOver;

      for (int i = 0; i < stroke.points.length - 1; i++) {
        // Normalize koordinatları piksele çevir
        final p1 = Offset(
          stroke.points[i].offset.dx * width,
          stroke.points[i].offset.dy * height,
        );
        final p2 = Offset(
          stroke.points[i + 1].offset.dx * width,
          stroke.points[i + 1].offset.dy * height,
        );
        canvas.drawLine(p1, p2, paint);
      }
      if (stroke.points.length == 1) {
        final point = stroke.points.single.offset;
        canvas.drawCircle(
          Offset(point.dx * width, point.dy * height),
          stroke.strokeWidth / 2,
          paint..style = PaintingStyle.fill,
        );
      }
    }

    final picture = recorder.endRecording();
    final rendered = await picture.toImage(width, height);
    final byteData = await rendered.toByteData(format: ImageByteFormat.png);
    return byteData!.buffer.asUint8List();
  }

  @override
  void dispose() {
    _strokes.clear();
    _undoStack.clear();
    _redoStack.clear();
    _currentStroke = null;
    super.dispose();
  }
}
