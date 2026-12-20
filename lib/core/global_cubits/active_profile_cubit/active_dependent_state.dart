part of 'active_dependent_cubit.dart';

@immutable
sealed class ActiveDependentState {
  final String dependentId;
  final String dependentName;

  const ActiveDependentState({
    required this.dependentId,
    required this.dependentName,
  });
}

final class ActiveDependentInitial extends ActiveDependentState {
  const ActiveDependentInitial({
    required super.dependentId,
    required super.dependentName,
  });
}

final class ActiveDependentChanged extends ActiveDependentState {
  const ActiveDependentChanged({
    required super.dependentId,
    required super.dependentName,
  });
}
