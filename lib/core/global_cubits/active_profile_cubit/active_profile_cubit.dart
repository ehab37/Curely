import 'package:curely/core/constants/cache_constants.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/cache_helper.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'active_profile_state.dart';

class ActiveProfileCubit extends Cubit<ActiveProfileState> {
  final UserDataRepo userDataRepo;

  ActiveProfileCubit({required this.userDataRepo})
    : super(_getInitialState(userDataRepo));

  static ActiveProfileState _getInitialState(UserDataRepo userDataRepo) {
    final owner = userDataRepo.getUserDataLocally();
    final cachedId = CacheHelper.getData(key: CacheConstants.activeProfileId);
    final cachedName = CacheHelper.getData(
      key: CacheConstants.activeProfileName,
    );

    if (cachedId is String &&
        cachedName is String &&
        !cachedId.isNullOrEmpty &&
        !cachedName.isNullOrEmpty &&
        cachedId != "false" &&
        cachedName != "false") {
      if (cachedId == owner.uId) {
        return ActiveProfileInitial(
          profileId: owner.uId,
          profileName: owner.name,
        );
      } else {
        return ActiveProfileChanged(
          profileId: cachedId,
          profileName: cachedName,
        );
      }
    } else {
      return ActiveProfileInitial(
        profileId: owner.uId,
        profileName: owner.name,
      );
    }
  }

  String get activeProfileId => state.profileId;

  bool get isOwnerActive =>
      activeProfileId == userDataRepo.getUserDataLocally().uId;

  void switchProfile({required String id, required String name}) async {
    await CacheHelper.saveData(key: CacheConstants.activeProfileId, value: id);
    await CacheHelper.saveData(
      key: CacheConstants.activeProfileName,
      value: name,
    );
    emit(ActiveProfileChanged(profileId: id, profileName: name));
  }

  void resetToOwner() async {
    final owner = userDataRepo.getUserDataLocally();
    await CacheHelper.saveData(
      key: CacheConstants.activeProfileId,
      value: owner.uId,
    );
    await CacheHelper.saveData(
      key: CacheConstants.activeProfileName,
      value: owner.name,
    );
    emit(ActiveProfileInitial(profileId: owner.uId, profileName: owner.name));
  }
}
