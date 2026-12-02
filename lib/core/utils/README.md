# Utils

## Overview
The `lib/core/utils` module provides pure regex-based TCG symbol masking and Spanish/Portuguese rules-text translation helpers (`TcgTextTranslator`) and a `FlutterImageCompress`-backed WebP image compression utility with filesystem I/O (`AuraImageCompressor`).

## Interface
- `image_compressor.dart:CompressedImageResult`: Immutable result class holding `bytes` (`Uint8List`), `originalBytes` (`int`), and `compressedBytes` (`int`), plus static `formatSize`.
- `image_compressor.dart:ImageCompressor`: Abstract interface class defining `compressToWebp(String sourcePath)` and `compressToWebpWithStats(String sourcePath)`.
- `image_compressor.dart:AuraImageCompressor`: Concrete `ImageCompressor` implementation with configurable `maxDimension` (default `1080`) and `quality` (default `80`).
- `image_compressor.dart:ImageCompressionException`: Exception class storing a `message` string and overriding `toString`.
- `tcg_text_translator.dart:TcgTextTranslator`: Abstract final class providing static methods `maskTokens`, `unmaskTokens`, `postProcess`, and `fallbackTranslate`.

## Invariants
- `image_compressor.dart:CompressedImageResult.formatSize`: Formats >= 1048576 bytes as MB with 1 decimal place and smaller sizes in KB clamped to a minimum of `1`.
- `image_compressor.dart:AuraImageCompressor`: Defaults `maxDimension` to `1080` and `quality` to `80`.
- `image_compressor.dart:AuraImageCompressor.compressToWebpWithStats`: Always requests `CompressFormat.webp`, throws `ImageCompressionException` if compressed output is `null` or empty, and substitutes `result.length` for `originalBytes` when `originalBytes <= 0`.
- `tcg_text_translator.dart:TcgTextTranslator.maskTokens`: Sequentially indexes tokens matching `\{[^}]+\}|\[[^\]]+\]` as `<<0>>`, `<<1>>`, etc.
- `tcg_text_translator.dart:TcgTextTranslator.unmaskTokens`: Matches placeholders with optional internal whitespace via `<<\s*$i\s*>>` when restoring `tokens[i]`.
- `tcg_text_translator.dart:TcgTextTranslator.postProcess`: Modifies text only when `targetLangCode == 'es'` or `targetLangCode == 'pt'`; returns text unchanged otherwise.
- `tcg_text_translator.dart:TcgTextTranslator.fallbackTranslate`: Returns `null` if `targetLangCode` is neither `'es'` nor `'pt'`, or if no line changed across all fallback rules.

## Side Effects
- `image_compressor.dart:AuraImageCompressor.compressToWebpWithStats`: Reads filesystem metadata/existence at `sourcePath` via `dart:io` `File.exists()` and `File.length()`, and invokes native platform image compression via `FlutterImageCompress.compressWithFile` on `sourcePath`.
- `image_compressor.dart:AuraImageCompressor.compressToWebp`: Triggers the same file inspection and native `FlutterImageCompress` call by delegating to `compressToWebpWithStats`.

## Verification
- Run: `flutter test`
