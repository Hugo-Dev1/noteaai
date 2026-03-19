// ============================================================
// [Core Layer] Core Failures Re-export
//
// This file re-exports the domain failures for convenience.
// The canonical definition lives in domain/failures/failures.dart
// to keep it in the correct architectural layer.
//
// Some utilities in the core layer need to reference failure types
// without importing from the domain layer directly — this re-export
// keeps import paths clean.
// ============================================================

// ignore: unused_import — this is an intentional re-export barrel
export '../../domain/failures/failures.dart';
