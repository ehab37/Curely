import 'package:curely/core/helpers/extensions.dart';
import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/core/repos/images_repo/images_repo.dart';
import 'package:curely/features/records/domain/entities/analysis_entity.dart';
import 'package:curely/features/records/domain/repos/analysis_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'manage_analysis_state.dart';

class ManageAnalysisCubit extends Cubit<ManageAnalysisState> {
  ManageAnalysisCubit({
    required this.analysisRepo,
    required this.imagesRepo,
    required this.activeDependentCubit,
  }) : super(ManageAnalysisInitial());
  final AnalysisRepo analysisRepo;
  final ImagesRepo imagesRepo;
  final ActiveDependentCubit activeDependentCubit;

  String get dependentId => activeDependentCubit.activeDependentId;

  Future<void> getAnalysis({
    String? searchText,
    bool isFavoriteView = false,
  }) async {
    emit(ManageAnalysisLoading());
    var result = isFavoriteView
        ? await analysisRepo.getFavoriteAnalysis(dependentId: dependentId)
        : await analysisRepo.getAnalysis(
            searchText: searchText,
            dependentId: dependentId,
          );
    result.fold(
      (failure) {
        emit(GetAnalysisFailure(failure.errMessage));
      },
      (analysis) {
        emit(GetAnalysisSuccess(analysis));
      },
    );
  }

  Future<void> updateAnalysis({required AnalysisEntity analysis}) async {
    emit(ManageAnalysisLoading());
    var result = await analysisRepo.updateAnalysis(
      analysis: analysis,
      dependentId: dependentId,
    );
    result.fold(
      (failure) {
        emit(UpdateAnalysisFailure(failure.errMessage));
        getAnalysis();
      },
      (success) {
        emit(UpdateAnalysisSuccess());
        getAnalysis();
      },
    );
  }

  Future<void> deleteAnalysis({required AnalysisEntity analysis}) async {
    emit(ManageAnalysisLoading());
    var result = await analysisRepo.deleteAnalysis(
      analysis: analysis,
      dependentId: dependentId,
    );
    result.fold(
      (failure) {
        emit(DeleteAnalysisFailure(failure.errMessage));
        getAnalysis();
      },
      (success) async {
        if (analysis.imageUrls.isNotNullOrEmpty) {
          await imagesRepo.deleteImages(urls: analysis.imageUrls!);
        }
        emit(DeleteAnalysisSuccess());
        getAnalysis();
      },
    );
  }
}
