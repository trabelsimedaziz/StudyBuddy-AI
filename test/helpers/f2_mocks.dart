import 'package:bloc_test/bloc_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:studybuddy/features/notes/domain/usecases/create_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/delete_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/get_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/update_note.dart';
import 'package:studybuddy/features/notes/domain/usecases/watch_notes.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/note_editor_state.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_cubit.dart';
import 'package:studybuddy/features/notes/presentation/cubit/notes_state.dart';
import 'package:studybuddy/features/subjects/domain/usecases/count_subject_notes.dart';
import 'package:studybuddy/features/subjects/domain/usecases/create_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/delete_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/rename_subject.dart';
import 'package:studybuddy/features/subjects/domain/usecases/watch_subjects.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_cubit.dart';
import 'package:studybuddy/features/subjects/presentation/cubit/subjects_state.dart';

// Use cases.
class MockWatchSubjects extends Mock implements WatchSubjects {}

class MockCreateSubject extends Mock implements CreateSubject {}

class MockRenameSubject extends Mock implements RenameSubject {}

class MockDeleteSubject extends Mock implements DeleteSubject {}

class MockCountSubjectNotes extends Mock implements CountSubjectNotes {}

class MockWatchNotes extends Mock implements WatchNotes {}

class MockGetNote extends Mock implements GetNote {}

class MockCreateNote extends Mock implements CreateNote {}

class MockUpdateNote extends Mock implements UpdateNote {}

class MockDeleteNote extends Mock implements DeleteNote {}

// Cubits.
class MockSubjectsCubit extends MockCubit<SubjectsState>
    implements SubjectsCubit {}

class MockNotesCubit extends MockCubit<NotesState> implements NotesCubit {}

class MockNoteEditorCubit extends MockCubit<NoteEditorState>
    implements NoteEditorCubit {}
