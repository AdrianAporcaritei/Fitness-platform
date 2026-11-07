import 'package:flutter/foundation.dart';

/// What the workout editor edits: a library workout, a client's booking or a plan's workout copy.
@immutable
sealed class EditorTarget {
  const EditorTarget();

  /// The edited record's id; null for a new library workout.
  String? get id;
}

/// A library workout; [id] null creates a new one.
class LibraryTarget extends EditorTarget {
  const LibraryTarget(this.id);

  @override
  final String? id;

  @override
  bool operator ==(Object other) => other is LibraryTarget && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// A booking (a client's dated copy of a library workout). [back] is the
/// calendar view to return to.
class BookingTarget extends EditorTarget {
  const BookingTarget(this.id, this.back);

  @override
  final String id;
  final Uri back;

  @override
  bool operator ==(Object other) =>
      other is BookingTarget && other.id == id && other.back == back;

  @override
  int get hashCode => Object.hash(id, back);
}

/// A plan's own copy of a workout. Saving returns to the plan page (no unsaved-changes prompt).
class PlanTarget extends EditorTarget {
  const PlanTarget(this.planId, this.id);

  final String planId;
  @override
  final String id;

  @override
  bool operator ==(Object other) =>
      other is PlanTarget && other.planId == planId && other.id == id;

  @override
  int get hashCode => Object.hash(planId, id);
}
