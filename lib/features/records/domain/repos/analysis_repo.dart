import 'package:curely/core/error/failures.dart';
import 'package:curely/features/records/domain/entities/analysis_entity.dart';
import 'package:dartz/dartz.dart';

abstract class AnalysisRepo {
  Future<Either<Failure, void>> addAnalysis({
    required AnalysisEntity analysis,
    required String dependentId,
  });

  Future<Either<Failure, List<AnalysisEntity>>> getAnalysis({
    String? searchText,
    required String dependentId,
  });

  Future<Either<Failure, List<AnalysisEntity>>> getFavoriteAnalysis({
    required String dependentId,
  });

  Future<Either<Failure, void>> deleteAnalysis({
    required AnalysisEntity analysis,
    required String dependentId,
  });

  Future<Either<Failure, void>> updateAnalysis({
    required AnalysisEntity analysis,
    required String dependentId,
  });
}
