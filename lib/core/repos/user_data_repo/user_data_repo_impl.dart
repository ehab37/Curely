import 'dart:convert';
import 'package:curely/core/constants/cache_constants.dart';
import 'package:curely/core/constants/database_constants.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/cache_helper.dart';
import 'package:curely/core/services/database_service.dart';
import 'package:curely/core/models/user_model.dart';
import 'package:curely/core/entities/user_entity.dart';

class UserDataRepoImpl implements UserDataRepo {
  final DatabaseService databaseService;

  const UserDataRepoImpl({required this.databaseService});

  @override
  Future<void> addUserData({required UserEntity user}) async {
    await databaseService.addData(
      path: DatabaseConstants.users,
      data: UserModel.fromUserEntity(user).toMap(),
      docId: user.uId,
    );
  }

  @override
  Future<void> editUserData({required UserEntity user}) async {
    await databaseService.updateData(
      path: DatabaseConstants.users,
      docId: user.uId,
      data: UserModel.fromUserEntity(user).toMap(),
    );
  }

  @override
  Future<UserEntity> getUserData({required String uId}) async {
    Map<String, dynamic> data = await databaseService.getData(
      path: DatabaseConstants.users,
      docId: uId,
    );
    return UserModel.fromJson(data);
  }

  @override
  Future<void> deleteUserData({required String uId}) async {
    await databaseService.deleteData(path: DatabaseConstants.users, docId: uId);
  }

  @override
  Future<void> saveUserDataLocally({required UserEntity user}) async {
    String userData = jsonEncode(UserModel.fromUserEntity(user).toMap());
    await CacheHelper.saveData(key: CacheConstants.user, value: userData);
  }

  @override
  UserEntity getUserDataLocally() {
    var data = CacheHelper.getData(key: CacheConstants.user);
    UserEntity userEntity = UserModel.fromJson(jsonDecode(data));
    return userEntity;
  }

  @override
  Future<void> deleteUserDataLocally() async {
    await CacheHelper.removeData(key: CacheConstants.user);
  }

  @override
  Future<bool> checkIfDataExists({required String docId}) async {
    var value = await databaseService.checkIfDataExists(
      path: DatabaseConstants.users,
      docId: docId,
    );
    return value;
  }

  @override
  String getDependentRootPath(String dependentId) {
    if (dependentId == getUserDataLocally().uId) {
      return DatabaseConstants.users;
    } else {
      return '${DatabaseConstants.users}/${getUserDataLocally().uId}/${DatabaseConstants.dependents}';
    }
  }
}
