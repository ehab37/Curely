import 'package:curely/core/constants/database_constants.dart';
import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/core/repos/images_repo/images_repo.dart';
import 'package:curely/features/records/domain/entities/medicine_entity.dart';
import 'package:curely/features/records/domain/repos/medicine_notification_repo.dart';
import 'package:curely/features/records/domain/repos/medicine_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'add_medicine_state.dart';

class AddMedicineCubit extends Cubit<AddMedicineState> {
  AddMedicineCubit({
    required this.imagesRepo,
    required this.medicineRepo,
    required this.medicineNotificationRepo,
    required this.activeDependentCubit,
  }) : super(AddMedicineInitial());
  final ImagesRepo imagesRepo;
  final MedicineRepo medicineRepo;
  final MedicineNotificationRepo medicineNotificationRepo;
  final ActiveDependentCubit activeDependentCubit;
  List<TimeOfDay> remindersList = [];

  String get dependentId => activeDependentCubit.activeDependentId;

  Future<void> addMedicine({required MedicineEntity medicine}) async {
    emit(AddMedicineLoading());
    if (medicine.image != null) {
      var result = await imagesRepo.uploadImage(
        imageFile: medicine.image!,
        path:
            '${DatabaseConstants.recordsPath}/${DatabaseConstants.medicinePath}',
      );
      result.fold(
        (failure) {
          emit(UploadImageFailure(failure.errMessage));
        },
        (url) async {
          medicine.imageUrl = url;
          var result = await medicineRepo.addMedicine(
            medicine: medicine,
            dependentId: dependentId,
          );
          result.fold(
            (failure) async {
              if (medicine.imageUrl != null) {
                await imagesRepo.deleteImage(url: medicine.imageUrl!);
              }
              emit(AddMedicineFailure(failure.errMessage));
            },
            (docId) async {
              medicine.docId = docId;
              await addMedicineNotification(medicine);
              emit(AddMedicineSuccess());
            },
          );
        },
      );
    } else {
      var result = await medicineRepo.addMedicine(
        medicine: medicine,
        dependentId: dependentId,
      );
      result.fold(
        (failure) {
          emit(AddMedicineFailure(failure.errMessage));
        },
        (docId) async {
          medicine.docId = docId;
          await addMedicineNotification(medicine);
          emit(AddMedicineSuccess());
        },
      );
    }
  }

  Future<void> addMedicineNotification(MedicineEntity medicine) async {
    if (medicine.isReminderActive) {
      var result3 = await medicineNotificationRepo.addMedicineNotification(
        medicine: medicine,
        remindersList: remindersList,
      );
      result3.fold((failure) {
        emit(AddMedicineNotificationFailure(failure.errMessage));
      }, (success) {});
    }
  }
}
