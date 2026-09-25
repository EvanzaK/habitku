import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../../core/database/initial_seed_data.dart';
import '../../domain/models/journal_entry_entity.dart';

class JournalState {
  final List<JournalEntryEntity> entries;

  const JournalState({required this.entries});

  JournalState copyWith({List<JournalEntryEntity>? entries}) {
    return JournalState(entries: entries ?? this.entries);
  }
}

class JournalNotifier extends StateNotifier<JournalState> {
  JournalNotifier()
      : super(JournalState(entries: InitialSeedData.defaultJournalEntries));

  void addEntry(JournalEntryEntity entry) {
    state = state.copyWith(entries: [entry, ...state.entries]);
  }
}

final journalProvider =
    StateNotifierProvider<JournalNotifier, JournalState>((ref) {
  return JournalNotifier();
});
