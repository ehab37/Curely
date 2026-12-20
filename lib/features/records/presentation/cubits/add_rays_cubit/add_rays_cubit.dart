import 'package:curely/core/constants/database_constants.dart';
import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/core/repos/images_repo/images_repo.dart';
import 'package:curely/features/records/domain/entities/rays_entity.dart';
import 'package:curely/features/records/domain/repos/rays_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'add_rays_state.dart';

class AddRaysCubit extends Cubit<AddRaysState> {
  AddRaysCubit({
    required this.imagesRepo,
    required this.raysRepo,
    required this.activeDependentCubit,
  }) : super(AddRaysInitial());
  final ImagesRepo imagesRepo;
  final RaysRepo raysRepo;
  final ActiveDependentCubit activeDependentCubit;

  String get dependentId => activeDependentCubit.activeDependentId;

  Future<void> addRays({required RaysEntity rays}) async {
    emit(AddRaysLoading());
    var result = await imagesRepo.uploadImages(
      imageFiles: rays.images!,
      path: '${DatabaseConstants.recordsPath}/${DatabaseConstants.raysPath}',
    );
    result.fold(
      (failure) {
        emit(UploadImageFailure(failure.errMessage));
      },
      (urls) async {
        rays.imageUrls = urls;
        var result2 = await raysRepo.addRays(
          rays: rays,
          dependentId: dependentId,
        );
        result2.fold(
          (failure) async {
            if (rays.imageUrls.isNotNullOrEmpty) {
              await imagesRepo.deleteImages(urls: rays.imageUrls!);
            }
            emit(AddRaysFailure(failure.errMessage));
          },
          (success) {
            emit(AddRaysSuccess());
          },
        );
      },
    );
  }
}
