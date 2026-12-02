# Profile Data

## Overview
Provides the data-layer repository contract and in-memory mock implementation for creating, retrieving, and updating moderation reports within the profile feature.

## Interface
- `ReportRepository` (`report_repository.dart:ReportRepository`): Abstract interface class exposing `createReport({required String itemId, required String reporterId, required String reason})`, `getReports()`, and `updateReportStatus({required String reportId, required String status})`.
- `MockReportRepository` (`report_repository.dart:MockReportRepository`): In-memory implementation of `ReportRepository`.

## Invariants
- `MockReportRepository.createReport` (`report_repository.dart:MockReportRepository.createReport`) always assigns `id` as `'report-${_reports.length + 1}'`, `status` as `'pending'`, and `createdAt` as `DateTime.now().toUtc()`.
- `MockReportRepository.getReports` (`report_repository.dart:MockReportRepository.getReports`) returns `List.unmodifiable(_reports)`.
- `MockReportRepository.updateReportStatus` (`report_repository.dart:MockReportRepository.updateReportStatus`) requires `reportId` to exist in `_reports` and throws `StateError('Report $reportId not found.')` when not found.

## Side Effects
- `MockReportRepository.createReport` (`report_repository.dart:MockReportRepository.createReport`) mutates the internal `_reports` list by appending the new `ReportModel` and reads `DateTime.now().toUtc()`.
- `MockReportRepository.updateReportStatus` (`report_repository.dart:MockReportRepository.updateReportStatus`) mutates the internal `_reports` list in place at the matching index using `copyWith(status: status)`.

## Verification
- Run: `flutter test`
