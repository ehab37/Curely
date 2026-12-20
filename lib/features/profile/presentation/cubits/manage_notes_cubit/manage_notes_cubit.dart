import 'package:curely/core/global_cubits/active_profile_cubit/active_dependent_cubit.dart';
import 'package:curely/features/profile/domain/entities/note_entity.dart';
import 'package:curely/features/profile/domain/repos/notes_repo.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

part 'manage_notes_state.dart';

class ManageNotesCubit extends Cubit<ManageNotesState> {
  ManageNotesCubit({
    required this.notesRepo,
    required this.activeDependentCubit,
  }) : super(ManageNotesInitial());
  final NotesRepo notesRepo;
  final ActiveDependentCubit activeDependentCubit;

  String get dependentId => activeDependentCubit.activeDependentId;

  Future<void> addNote({required NoteEntity note}) async {
    emit(ManageNotesLoading());
    var result = await notesRepo.addNote(note: note, dependentId: dependentId);
    result.fold(
      (failure) {
        emit(AddNoteFailure(failure.errMessage));
        getNotes();
      },
      (success) {
        emit(AddNoteSuccess());
        getNotes();
      },
    );
  }

  Future<void> getNotes({
    String? searchText,
    bool isFavoriteView = false,
  }) async {
    emit(ManageNotesLoading());
    var result = isFavoriteView
        ? await notesRepo.getFavoriteNotes(dependentId: dependentId)
        : await notesRepo.getNotes(
            searchText: searchText,
            dependentId: dependentId,
          );
    result.fold(
      (failure) {
        emit(GetNotesFailure(failure.errMessage));
      },
      (notes) {
        emit(GetNotesSuccess(notes));
      },
    );
  }

  Future<void> updateNote({required NoteEntity note}) async {
    emit(ManageNotesLoading());
    var result = await notesRepo.updateNote(
      note: note,
      dependentId: dependentId,
    );
    result.fold(
      (failure) {
        emit(UpdateNoteFailure(failure.errMessage));
        getNotes();
      },
      (success) {
        emit(UpdateNoteSuccess());
        getNotes();
      },
    );
  }

  Future<void> deleteNote({required String docId}) async {
    emit(ManageNotesLoading());
    var result = await notesRepo.deleteNote(
      docId: docId,
      dependentId: dependentId,
    );
    result.fold(
      (failure) {
        emit(DeleteNoteFailure(failure.errMessage));
        getNotes();
      },
      (success) {
        emit(DeleteNoteSuccess());
        getNotes();
      },
    );
  }
}
