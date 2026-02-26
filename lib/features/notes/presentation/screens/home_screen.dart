import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:note_app/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:note_app/features/auth/presentation/cubit/auth_state.dart';
import 'package:note_app/features/notes/data/services/notes_services.dart';
import 'package:note_app/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:note_app/features/notes/presentation/cubit/notes_state.dart';

import 'add_edit_note_screen.dart';

/// Home screen — shows list of notes with Firestore CRUD.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authState = context.read<AuthCubit>().state as AuthAuthenticated;
    return BlocProvider(
      create: (_) =>
          NotesCubit(notesService: NotesServices(), uid: authState.uid)
            ..loadNotes(),
      child: const _HomeBody(),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Notes'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => context.read<AuthCubit>().signOut(),
          ),
        ],
      ),

      // FAB to add note
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Navigate to add note screen
          _goToAddEdit(context);
        },
        child: const Icon(Icons.add),
      ),

      body: BlocConsumer<NotesCubit, NotesState>(
        listener: (context, state) {
          if (state is NotesError) {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(SnackBar(content: Text(state.message)));
          }
        },
        builder: (context, state) {
          // Loading
          if (state is NotesLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          // Loaded
          if (state is NotesLoaded) {
            if (state.notes.isEmpty) {
              return const Center(
                child: Text('No notes yet. Tap + to add one.'),
              );
            }

            return ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: state.notes.length,
              itemBuilder: (context, index) {
                final note = state.notes[index];
                return Dismissible(
                  key: ValueKey(note.id),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    color: Colors.red,
                    child: const Icon(Icons.delete, color: Colors.white),
                  ),
                  onDismissed: (_) {
                    // delete note
                  },
                  child: Card(
                    child: ListTile(
                      title: Text(note.title),
                      subtitle: Text(
                        note.content,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      onTap: () {
                        // Navigate to edit note screen
                        _goToAddEdit(context, note: note);
                      },
                    ),
                  ),
                );
              },
            );
          }

          return const SizedBox.shrink();
        },
      ),
    );
  }

  void _goToAddEdit(BuildContext context, {dynamic note}) async {
    final cubit = context.read<NotesCubit>();
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlocProvider.value(
          value: cubit,
          child: AddEditNoteScreen(note: note),
        ),
      ),
    );
    if (result == true) {
      cubit.loadNotes();
    }
  }
}
