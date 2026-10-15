import 'package:flutter/foundation.dart';

import '../../../../core/api/generated/export.dart';

/// Search, filters and page of the exercise library. Lives in the URL
/// (`/coach/workouts/exercises?q=squat&muscle=glutes&page=2`) so back, refresh
/// and links keep it. [page] is zero-based; the URL shows it one-based.
@immutable
class ExerciseListQuery {
  const ExerciseListQuery({
    this.search = '',
    this.muscle,
    this.equipment,
    this.scope = ExerciseListScope.all,
    this.page = 0,
  });

  factory ExerciseListQuery.fromUri(Uri uri) {
    final params = uri.queryParameters;
    final page = int.tryParse(params['page'] ?? '');
    return ExerciseListQuery(
      search: params['q'] ?? '',
      muscle: MuscleGroup.$valuesDefined
          .where((m) => m.name == params['muscle'])
          .firstOrNull,
      equipment: Equipment.$valuesDefined
          .where((e) => e.name == params['equipment'])
          .firstOrNull,
      scope:
          ExerciseListScope.$valuesDefined
              .where((s) => s.name == params['scope'])
              .firstOrNull ??
          ExerciseListScope.all,
      page: page != null && page > 1 ? page - 1 : 0,
    );
  }

  static const pageSize = 20;

  final String search;
  final MuscleGroup? muscle;
  final Equipment? equipment;
  final ExerciseListScope scope;
  final int page;

  bool get hasFilters =>
      search.trim().isNotEmpty ||
      muscle != null ||
      equipment != null ||
      scope != ExerciseListScope.all;

  /// The query parameters for the URL; defaults are left out.
  Map<String, String> toQueryParameters() => {
    if (search.isNotEmpty) 'q': search,
    if (muscle != null) 'muscle': muscle!.name,
    if (equipment != null) 'equipment': equipment!.name,
    if (scope != ExerciseListScope.all) 'scope': scope.name,
    if (page > 0) 'page': '${page + 1}',
  };

  /// A new search or filter starts again at the first page.
  ExerciseListQuery withSearch(String value) => ExerciseListQuery(
    search: value,
    muscle: muscle,
    equipment: equipment,
    scope: scope,
  );

  ExerciseListQuery withMuscle(MuscleGroup? value) => ExerciseListQuery(
    search: search,
    muscle: value,
    equipment: equipment,
    scope: scope,
  );

  ExerciseListQuery withEquipment(Equipment? value) => ExerciseListQuery(
    search: search,
    muscle: muscle,
    equipment: value,
    scope: scope,
  );

  ExerciseListQuery withScope(ExerciseListScope value) => ExerciseListQuery(
    search: search,
    muscle: muscle,
    equipment: equipment,
    scope: value,
  );

  ExerciseListQuery withPage(int value) => ExerciseListQuery(
    search: search,
    muscle: muscle,
    equipment: equipment,
    scope: scope,
    page: value,
  );

  @override
  bool operator ==(Object other) =>
      other is ExerciseListQuery &&
      other.search == search &&
      other.muscle == muscle &&
      other.equipment == equipment &&
      other.scope == scope &&
      other.page == page;

  @override
  int get hashCode => Object.hash(search, muscle, equipment, scope, page);

  @override
  String toString() =>
      'ExerciseListQuery($search, $muscle, $equipment, $scope, $page)';
}
