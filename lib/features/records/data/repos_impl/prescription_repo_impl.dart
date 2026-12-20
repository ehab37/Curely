import 'dart:developer';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:curely/core/constants/database_constants.dart';
import 'package:curely/core/error/exceptions.dart';
import 'package:curely/core/error/failures.dart';
import 'package:curely/core/repos/user_data_repo/user_data_repo.dart';
import 'package:curely/core/services/database_service.dart';
import 'package:curely/core/services/network_manager.dart';
import 'package:curely/features/records/data/models/prescription_model.dart';
import 'package:curely/features/records/domain/entities/prescription_entity.dart';
import 'package:curely/features/records/domain/repos/prescription_repo.dart';
import 'package:dartz/dartz.dart';
import 'package:easy_localization/easy_localization.dart';

class PrescriptionRepoImpl implements PrescriptionRepo {
  PrescriptionRepoImpl({
    required this.databaseService,
    required this.networkManager,
    required this.userDataRepo,
  });

  final DatabaseService databaseService;
  final NetworkManager networkManager;
  final UserDataRepo userDataRepo;

  @override
  Future<Either<Failure, String>> addPrescription({
    required PrescriptionEntity prescription,
    required String dependentId,
  }) async {
    try {
      if (!await networkManager.isInternetAvailable()) {
        throw CustomException(message: "no_internet_connection".tr());
      }
      String? docId = await databaseService.addData(
        path: userDataRepo.getDependentRootPath(dependentId),
        data: PrescriptionModel.fromEntity(prescription).toMap(),
        docId: dependentId,
        subCollectionPath: DatabaseConstants.prescriptionPath,
      );
      return Right(docId!);
    } on FirebaseException catch (e) {
      return Left(AuthExceptionHandler.fromAuthException(e));
    } on CustomException catch (e) {
      return Left(OtherErrors.fromOtherErrors(e.message));
    } catch (e) {
      log(e.toString());
      return Left(OtherErrors.fromOtherErrors("something_went_wrong".tr()));
    }
  }

  @override
  Future<Either<Failure, List<PrescriptionEntity>>> getPrescriptions({
    String? searchText,
    required String dependentId,
  }) async {
    try {
      if (!await networkManager.isInternetAvailable()) {
        throw CustomException(message: "no_internet_connection".tr());
      }
      var data =
          await databaseService.getData(
                path: userDataRepo.getDependentRootPath(dependentId),
                docId: dependentId,
                subCollectionPath: DatabaseConstants.prescriptionPath,
              )
              as List<Map<String, dynamic>>;
      if (searchText != null) {
        final query = searchText.toLowerCase().trim();
        data = data.where((element) {
          return element.toString().toLowerCase().contains(query);
        }).toList();
      }
      List<PrescriptionEntity> prescriptions = data
          .map((e) => PrescriptionModel.fromJson(e).toEntity())
          .toList();
      return Right(prescriptions);
    } on FirebaseException catch (e) {
      return Left(AuthExceptionHandler.fromAuthException(e));
    } on CustomException catch (e) {
      return Left(OtherErrors.fromOtherErrors(e.message));
    } catch (e) {
      log(e.toString());
      return Left(OtherErrors.fromOtherErrors("something_went_wrong".tr()));
    }
  }

  @override
  Future<Either<Failure, List<PrescriptionEntity>>> getFavoritePrescriptions({
    required String dependentId,
  }) async {
    try {
      if (!await networkManager.isInternetAvailable()) {
        throw CustomException(message: "no_internet_connection".tr());
      }
      var data =
          await databaseService.getData(
                path: userDataRepo.getDependentRootPath(dependentId),
                docId: dependentId,
                subCollectionPath: DatabaseConstants.prescriptionPath,
                query: {"field": "isFavorite", "value": true},
              )
              as List<Map<String, dynamic>>;
      List<PrescriptionEntity> prescriptions = data
          .map((e) => PrescriptionModel.fromJson(e).toEntity())
          .toList();
      return Right(prescriptions);
    } on FirebaseException catch (e) {
      return Left(AuthExceptionHandler.fromAuthException(e));
    } on CustomException catch (e) {
      return Left(OtherErrors.fromOtherErrors(e.message));
    } catch (e) {
      log(e.toString());
      return Left(OtherErrors.fromOtherErrors("something_went_wrong".tr()));
    }
  }

  @override
  Future<Either<Failure, void>> deletePrescription({
    required PrescriptionEntity prescription,
    required String dependentId,
  }) async {
    try {
      if (!await networkManager.isInternetAvailable()) {
        throw CustomException(message: "no_internet_connection".tr());
      }
      await databaseService.deleteData(
        path: userDataRepo.getDependentRootPath(dependentId),
        docId: dependentId,
        subCollectionPath: DatabaseConstants.prescriptionPath,
        subDocId: prescription.docId,
      );
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(AuthExceptionHandler.fromAuthException(e));
    } on CustomException catch (e) {
      return Left(OtherErrors.fromOtherErrors(e.message));
    } catch (e) {
      log(e.toString());
      return Left(OtherErrors.fromOtherErrors("something_went_wrong".tr()));
    }
  }

  @override
  Future<Either<Failure, void>> updatePrescription({
    required PrescriptionEntity prescription,
    required String dependentId,
  }) async {
    try {
      if (!await networkManager.isInternetAvailable()) {
        throw CustomException(message: "no_internet_connection".tr());
      }
      await databaseService.updateData(
        path: userDataRepo.getDependentRootPath(dependentId),
        docId: dependentId,
        subCollectionPath: DatabaseConstants.prescriptionPath,
        subDocId: prescription.docId,
        data: PrescriptionModel.fromEntity(prescription).toMap(),
      );
      return const Right(null);
    } on FirebaseException catch (e) {
      return Left(AuthExceptionHandler.fromAuthException(e));
    } on CustomException catch (e) {
      return Left(OtherErrors.fromOtherErrors(e.message));
    } catch (e) {
      log(e.toString());
      return Left(OtherErrors.fromOtherErrors("something_went_wrong".tr()));
    }
  }
}
