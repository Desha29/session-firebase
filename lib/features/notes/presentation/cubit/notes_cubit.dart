import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:note_app/features/notes/data/models/note_model.dart';

import 'package:note_app/features/notes/presentation/cubit/notes_state.dart';

import '../../data/services/notes_services.dart';

class NotesCubit extends Cubit<NotesState> {
  final NotesServices _notesServices;
  final String uid;

  NotesCubit({required NotesServices notesService, required this.uid})
    : _notesServices = notesService,
      super(NotesInitial());

  @override
  void emit(NotesState state) {
    if (!isClosed) super.emit(state);
  }

  /// Load all notes.
  Future<void> loadNotes() async {
    emit(NotesLoading());
    try {
      final notes = await _notesServices.getNotes(uid);
      emit(NotesLoaded(notes: notes));
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  /// Add a note then reload.
  Future<void> addNote({required String title, required String content}) async {
    try {
      await _notesServices.addNote(uid: uid, title: title, content: content);
      await loadNotes();
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  /// Update a note then reload.
  Future<void> updateNote(NoteModel note) async {
    try {
      await _notesServices.updateNote(uid: uid, note: note);
      await loadNotes();
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }

  /// Delete a note then reload.
  Future<void> deleteNote(String noteId) async {
    try {
      await _notesServices.deleteNote(uid: uid, noteId: noteId);
      await loadNotes();
    } catch (e) {
      emit(NotesError(message: e.toString()));
    }
  }
}
