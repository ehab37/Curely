import 'package:curely/core/constants/database_constants.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/core/repos/images_repo/images_repo.dart';
import 'package:curely/features/records/domain/entities/prescription_entity.dart';
import 'package:curely/features/records/domain/repos/prescription_notification_repo.dart';
import 'package:curely/features/records/domain/repos/prescription_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'add_prescription_state.dart';

class AddPrescriptionCubit extends Cubit<AddPrescriptionState> {
  AddPrescriptionCubit({
    required this.imagesRepo,
    required this.prescriptionRepo,
    required this.prescriptionNotificationRepo,
    required this.activeDependentCubit,
  }) : super(AddPrescriptionInitial());
  final ImagesRepo imagesRepo;
  final PrescriptionRepo prescriptionRepo;
  final PrescriptionNotificationRepo prescriptionNotificationRepo;
  final ActiveDependentCubit activeDependentCubit;

  String get dependentId => activeDependentCubit.activeDependentId;

  DateTime? nextAppointmentDate;

  void updateNextAppointmentDate(DateTime? date) {
    nextAppointmentDate = date;
    emit(AddPrescriptionInitial());
  }

  Future<void> addPrescription({
    required PrescriptionEntity prescription,
  }) async {
    emit(AddPrescriptionLoading());
    var result = await imagesRepo.uploadImages(
      imageFiles: prescription.images!,
      path:
          '${DatabaseConstants.recordsPath}/${DatabaseConstants.prescriptionPath}',
    );
    result.fold(
      (failure) {
        emit(UploadImageFailure(failure.errMessage));
      },
      (urls) async {
        prescription.imageUrls = urls;
        var result2 = await prescriptionRepo.addPrescription(
          prescription: prescription,
          dependentId: dependentId,
        );
        result2.fold(
          (failure) async {
            if (prescription.imageUrls.isNotNullOrEmpty) {
              await imagesRepo.deleteImages(urls: prescription.imageUrls!);
            }
            emit(AddPrescriptionFailure(failure.errMessage));
          },
          (docId) async {
            prescription.docId = docId;
            if (prescription.nextAppointmentDate != null) {
              var result3 = await prescriptionNotificationRepo
                  .addPrescriptionNotification(prescription: prescription);
              result3.fold((failure) {
                emit(AddPrescriptionNotificationFailure(failure.errMessage));
              }, (success) {});
            }
            emit(AddPrescriptionSuccess());
          },
        );
      },
    );
  }
}
