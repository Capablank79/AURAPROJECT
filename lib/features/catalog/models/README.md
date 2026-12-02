# Catalog Models

## Overview
Data models specific to the catalog and card scanning feature.

## Interface
- [`scan_history_entry.dart`:`ScanHistoryEntry`] - Immutable scan history record with `externalId`, `name`, `sourceType`, `collectionCode`, `imageUrl`, `scannedAt`, optional `estimatedPrice`, `oracleText`, and `translatedText`.
- [`scan_history_entry.dart`:`ScanHistoryEntry.fromCatalogResult`] - Factory converting a `CatalogResult` into a `ScanHistoryEntry`, extracting oracle text from metadata keys `oracleText`, `oracle_text`, `effect`, or `description`.
- [`scan_history_entry.dart`:`ScanHistoryEntry.fromJson`] / [`scan_history_entry.dart`:`ScanHistoryEntry.toJson`] - JSON serialization helpers.
- [`scan_history_entry.dart`:`ScanHistoryEntry.copyWith`] / [`scan_history_entry.dart`:`ScanHistoryEntry.toCatalogResult`] - Immutable update and conversion back to `CatalogResult`.

## Invariants
- [`scan_history_entry.dart`:`ScanHistoryEntry.fromCatalogResult`] records `scannedAt` in UTC and normalizes empty oracle strings to `null`.
- [`scan_history_entry.dart`:`ScanHistoryEntry.fromJson`] defaults `sourceType` to `'api_scryfall'`, `collectionCode` to `'magic'`, and falls back to `DateTime.now().toUtc()` if `scanned_at` cannot be parsed.

## Side Effects
- None.

## Verification
- Run: `flutter test`
