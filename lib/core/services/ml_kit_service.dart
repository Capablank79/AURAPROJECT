import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:google_mlkit_translation/google_mlkit_translation.dart';

import '../utils/tcg_text_translator.dart';

/// Raw OCR text line with bounding box normalized to [0.0, 1.0] relative
/// to the logical frame size.
class RecognizedTextLine {
  const RecognizedTextLine({
    required this.text,
    required this.left,
    required this.top,
    required this.width,
    required this.height,
  });

  final String text;
  final double left;
  final double top;
  final double width;
  final double height;
}

abstract interface class MlKitService {
  bool get isSupportedOnDevice;
  String? get lastError;

  Future<List<RecognizedTextLine>> extractTextLinesFromInputImage(
    InputImage inputImage, {
    required Size logicalFrameSize,
    String? languageCode,
  });

  Future<List<RecognizedTextLine>> extractTextLinesFromImage(
    String imagePath, {
    String? languageCode,
  });

  Future<String?> extractSuggestedTitle(String imagePath);

  Future<String> translateTextOffline(String text, String targetLangCode);

  Future<void> dispose();
}

class DeviceMlKitService implements MlKitService {
  TextRecognizer? _latinRecognizer;
  TextRecognizer? _japaneseRecognizer;
  String? _lastError;

  @override
  String? get lastError => _lastError;

  @override
  bool get isSupportedOnDevice =>
      !kIsWeb &&
      (defaultTargetPlatform == TargetPlatform.android ||
          defaultTargetPlatform == TargetPlatform.iOS);

  @override
  Future<List<RecognizedTextLine>> extractTextLinesFromImage(
    String imagePath, {
    String? languageCode,
  }) async {
    if (!isSupportedOnDevice || imagePath.trim().isEmpty) {
      return const [];
    }
    return extractTextLinesFromInputImage(
      InputImage.fromFilePath(imagePath),
      logicalFrameSize: Size.zero,
      languageCode: languageCode,
    );
  }

  @override
  Future<List<RecognizedTextLine>> extractTextLinesFromInputImage(
    InputImage inputImage, {
    required Size logicalFrameSize,
    String? languageCode,
  }) async {
    if (!isSupportedOnDevice) {
      return const [];
    }
    _lastError = null;
    try {
      final recognizer = _recognizerFor(languageCode);
      final recognized = await recognizer.processImage(inputImage);
      return normalizeRecognizedText(recognized, frameSize: logicalFrameSize);
    } on MissingPluginException catch (error) {
      _lastError = 'MissingPlugin: ${error.message ?? error}';
      if (kDebugMode) {
        debugPrint('MlKitService MissingPluginException: $error');
      }
      return const [];
    } on PlatformException catch (error) {
      _lastError = 'Platform(${error.code}): ${error.message ?? ''}';
      if (kDebugMode) {
        debugPrint('MlKitService PlatformException: $error');
      }
      return const [];
    } catch (error) {
      _lastError = 'Error: $error';
      if (kDebugMode) {
        debugPrint('MlKitService OCR error: $error');
      }
      return const [];
    }
  }

  @override
  Future<String?> extractSuggestedTitle(String imagePath) async {
    final lines = await extractTextLinesFromImage(imagePath);
    for (final line in lines) {
      final cleaned = line.text.trim().replaceAll(RegExp(r'\s+'), ' ');
      if (cleaned.length >= 2 && !RegExp(r'^[0-9/#.-]+$').hasMatch(cleaned)) {
        return cleaned.length > 60 ? cleaned.substring(0, 60) : cleaned;
      }
    }
    return null;
  }

  TextRecognizer _recognizerFor(String? languageCode) {
    if (languageCode == 'ja') {
      return _japaneseRecognizer ??= TextRecognizer(
        script: TextRecognitionScript.japanese,
      );
    }
    return _latinRecognizer ??= TextRecognizer(
      script: TextRecognitionScript.latin,
    );
  }

  static List<RecognizedTextLine> normalizeRecognizedText(
    RecognizedText recognized, {
    Size frameSize = Size.zero,
  }) {
    var frameWidth = frameSize.width;
    var frameHeight = frameSize.height;

    if (frameWidth <= 0 || frameHeight <= 0) {
      var maxRight = 1.0;
      var maxBottom = 1.0;
      for (final block in recognized.blocks) {
        for (final line in block.lines) {
          if (line.boundingBox.right > maxRight) {
            maxRight = line.boundingBox.right;
          }
          if (line.boundingBox.bottom > maxBottom) {
            maxBottom = line.boundingBox.bottom;
          }
        }
      }
      frameWidth = maxRight;
      frameHeight = maxBottom;
    }

    final result = <RecognizedTextLine>[];
    for (final block in recognized.blocks) {
      for (final line in block.lines) {
        final cleaned = line.text.trim().replaceAll(RegExp(r'\s+'), ' ');
        if (cleaned.isEmpty) continue;
        final box = line.boundingBox;
        result.add(
          RecognizedTextLine(
            text: cleaned,
            left: (box.left / frameWidth).clamp(0.0, 1.0),
            top: (box.top / frameHeight).clamp(0.0, 1.0),
            width: (box.width / frameWidth).clamp(0.0, 1.0),
            height: (box.height / frameHeight).clamp(0.0, 1.0),
          ),
        );
      }
    }
    return result;
  }

  @override
  Future<String> translateTextOffline(
    String text,
    String targetLangCode,
  ) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) {
      return text;
    }
    final targetLanguage = _mapLanguage(targetLangCode);
    if (targetLanguage == TranslateLanguage.english) {
      return text;
    }
    if (!isSupportedOnDevice) {
      return TcgTextTranslator.fallbackTranslate(trimmed, targetLangCode) ??
          text;
    }

    OnDeviceTranslator? translator;
    try {
      final manager = OnDeviceTranslatorModelManager();
      for (final lang in [TranslateLanguage.english, targetLanguage]) {
        final downloaded = await manager.isModelDownloaded(lang.bcpCode);
        if (!downloaded) {
          final ok = await manager.downloadModel(lang.bcpCode);
          if (!ok) {
            return TcgTextTranslator.fallbackTranslate(
                  trimmed,
                  targetLangCode,
                ) ??
                text;
          }
        }
      }

      translator = OnDeviceTranslator(
        sourceLanguage: TranslateLanguage.english,
        targetLanguage: targetLanguage,
      );

      final lines = trimmed.split('\n');
      final translatedLines = <String>[];
      for (final line in lines) {
        final lineTrimmed = line.trim();
        if (lineTrimmed.isEmpty) {
          translatedLines.add('');
          continue;
        }
        final masked = TcgTextTranslator.maskTokens(lineTrimmed);
        final rawTranslated = await translator.translateText(masked.masked);
        final unmasked = TcgTextTranslator.unmaskTokens(
          rawTranslated,
          masked.tokens,
        );
        final normalized = TcgTextTranslator.postProcess(
          unmasked,
          targetLangCode,
        );
        translatedLines.add(
          normalized.trim().isEmpty ? lineTrimmed : normalized.trim(),
        );
      }

      final joined = translatedLines.join('\n').trim();
      if (joined.isEmpty) {
        return TcgTextTranslator.fallbackTranslate(trimmed, targetLangCode) ??
            text;
      }
      return joined;
    } on MissingPluginException {
      return TcgTextTranslator.fallbackTranslate(trimmed, targetLangCode) ??
          text;
    } on PlatformException {
      return TcgTextTranslator.fallbackTranslate(trimmed, targetLangCode) ??
          text;
    } catch (error) {
      if (kDebugMode) {
        debugPrint('MlKitService translation error: $error');
      }
      return TcgTextTranslator.fallbackTranslate(trimmed, targetLangCode) ??
          text;
    } finally {
      await translator?.close();
    }
  }

  TranslateLanguage _mapLanguage(String code) {
    return switch (code) {
      'es' => TranslateLanguage.spanish,
      'pt' => TranslateLanguage.portuguese,
      'ja' => TranslateLanguage.japanese,
      _ => TranslateLanguage.english,
    };
  }

  @override
  Future<void> dispose() async {
    await _latinRecognizer?.close();
    await _japaneseRecognizer?.close();
    _latinRecognizer = null;
    _japaneseRecognizer = null;
  }
}

class MockMlKitService implements MlKitService {
  const MockMlKitService({
    this.stubbedLines = const [],
    this.stubbedTitle,
    this.supported = false,
    this.stubbedTranslationPrefix = '[ES]',
  });

  final List<RecognizedTextLine> stubbedLines;
  final String? stubbedTitle;
  final bool supported;
  final String stubbedTranslationPrefix;

  @override
  bool get isSupportedOnDevice => supported;

  @override
  String? get lastError => null;

  @override
  Future<List<RecognizedTextLine>> extractTextLinesFromImage(
    String imagePath, {
    String? languageCode,
  }) async => stubbedLines;

  @override
  Future<List<RecognizedTextLine>> extractTextLinesFromInputImage(
    InputImage inputImage, {
    required Size logicalFrameSize,
    String? languageCode,
  }) async => stubbedLines;

  @override
  Future<String?> extractSuggestedTitle(String imagePath) async => stubbedTitle;

  @override
  Future<String> translateTextOffline(
    String text,
    String targetLangCode,
  ) async {
    if (text.trim().isEmpty) {
      return text;
    }
    return '$stubbedTranslationPrefix $text';
  }

  @override
  Future<void> dispose() async {}
}
