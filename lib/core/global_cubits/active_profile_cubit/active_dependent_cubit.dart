import 'package:curely/core/constants/cache_constants.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/cache_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'active_dependent_state.dart';

class ActiveDependentCubit extends Cubit<ActiveDependentState> {
  final UserDataRepo userDataRepo;
  late String startupDependentId;

  ActiveDependentCubit({required this.userDataRepo})
    : super(
        ActiveDependentInitial(
          dependentId: userDataRepo.getUserDataLocally().uId,
          dependentName: userDataRepo.getUserDataLocally().name,
        ),
      ) {
    startupDependentId = state.dependentId;
    _loadSavedDependent();
  }

  Future<void> _loadSavedDependent() async {
    final cachedId = CacheHelper.getData(key: CacheConstants.activeDependentId);
    final cachedName = CacheHelper.getData(
      key: CacheConstants.activeDependentName,
    );
    final owner = userDataRepo.getUserDataLocally();

    if (cachedId is String &&
        cachedName is String &&
        !cachedId.isNullOrEmpty &&
        !cachedName.isNullOrEmpty &&
        cachedId != owner.uId) {
      startupDependentId = cachedId;
      emit(
        ActiveDependentChanged(
          dependentId: cachedId,
          dependentName: cachedName,
        ),
      );
    }
  }

  String get activeDependentId => state.dependentId;

  bool get isOwnerActive =>
      activeDependentId == userDataRepo.getUserDataLocally().uId;

  void switchDependent({required String id, required String name}) async {
    await CacheHelper.saveData(
      key: CacheConstants.activeDependentId,
      value: id,
    );
    await CacheHelper.saveData(
      key: CacheConstants.activeDependentName,
      value: name,
    );
    emit(ActiveDependentChanged(dependentId: id, dependentName: name));
  }

  void resetToOwner() async {
    final owner = userDataRepo.getUserDataLocally();
    await CacheHelper.saveData(
      key: CacheConstants.activeDependentId,
      value: owner.uId,
    );
    await CacheHelper.saveData(
      key: CacheConstants.activeDependentName,
      value: owner.name,
    );
    emit(
      ActiveDependentChanged(dependentId: owner.uId, dependentName: owner.name),
    );
  }
}
