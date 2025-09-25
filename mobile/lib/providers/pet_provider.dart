import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/pet_state.dart';
import '../models/mood.dart';

// Pet state notifier
class PetNotifier extends StateNotifier<AsyncValue<PetState>> {
  final ApiClient api;
  final int characterId;

  // Internal timestamps for simple decay simulation
  DateTime _lastFed = DateTime.now();
  DateTime _lastSlept = DateTime.now();
  DateTime _lastShowered = DateTime.now();

  PetNotifier(this.api, this.characterId) : super(const AsyncValue.loading()) {
    fetchPetState();
  }

  Future<void> fetchPetState() async {
    state = const AsyncValue.loading();
    try {
      // TODO: Backend'den gerçek statüler çekilecek.
      _lastFed = DateTime.now();
      _lastSlept = DateTime.now();
      _lastShowered = DateTime.now();
      state = AsyncValue.data(
        PetState(
          characterId: characterId,
          bars: const Bars(hunger: 60, sleep: 60, cleanliness: 60, mood: 50, money: 100),
          mood: const Mood(valence: 0, arousal: 0.4),
        ),
      );
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> feedPet(int foodValue) async {
    if (state.hasValue) {
      final current = state.value!;
      final newHunger = ((current.bars.hunger + foodValue).clamp(0, 100)) as int;
      final updatedBars = Bars(
        hunger: newHunger,
        sleep: current.bars.sleep,
        cleanliness: current.bars.cleanliness,
        mood: current.bars.mood,
        money: current.bars.money,
      );
      final newMood = Mood(
        valence: (current.mood.valence + 0.1).clamp(-1.0, 1.0),
        arousal: current.mood.arousal,
      );

      _lastFed = DateTime.now();
      state = AsyncValue.data(current.copyWith(bars: updatedBars, mood: newMood));

      // TODO: Save to backend
      // await api.feedPet(characterId, foodValue);
    }
  }

  Future<void> putToSleep() async {
    if (state.hasValue) {
      final current = state.value!;
      const newSleep = 100; // Full sleep
      final updatedBars = Bars(
        hunger: current.bars.hunger,
        sleep: newSleep,
        cleanliness: current.bars.cleanliness,
        mood: current.bars.mood,
        money: current.bars.money,
      );
      final newMood = Mood(
        valence: (current.mood.valence + 0.06).clamp(-1.0, 1.0),
        arousal: (current.mood.arousal - 0.1).clamp(0.0, 1.0),
      );

      _lastSlept = DateTime.now();
      state = AsyncValue.data(current.copyWith(bars: updatedBars, mood: newMood));

      // TODO: Save to backend
      // await api.putPetToSleep(characterId);
    }
  }

  Future<void> giveShower() async {
    if (state.hasValue) {
      final current = state.value!;
      const newHygiene = 100; // Full cleanliness
      final updatedBars = Bars(
        hunger: current.bars.hunger,
        sleep: current.bars.sleep,
        cleanliness: newHygiene,
        mood: current.bars.mood,
        money: current.bars.money,
      );
      final newMood = Mood(
        valence: (current.mood.valence + 0.04).clamp(-1.0, 1.0),
        arousal: current.mood.arousal,
      );

      _lastShowered = DateTime.now();
      state = AsyncValue.data(current.copyWith(bars: updatedBars, mood: newMood));

      // TODO: Save to backend
      // await api.givePetShower(characterId);
    }
  }

  Future<void> playGame(int moneyEarned) async {
    if (state.hasValue) {
      final current = state.value!;
      final newMoney = current.bars.money + moneyEarned;
      final updatedBars = Bars(
        hunger: current.bars.hunger,
        sleep: current.bars.sleep,
        cleanliness: current.bars.cleanliness,
        mood: current.bars.mood,
        money: newMoney,
      );
      final newMood = Mood(
        valence: (current.mood.valence + 0.2).clamp(-1.0, 1.0),
        arousal: (current.mood.arousal + 0.1).clamp(0.0, 1.0),
      );

      state = AsyncValue.data(current.copyWith(bars: updatedBars, mood: newMood));

      // TODO: Save to backend
      // await api.playGame(characterId, moneyEarned);
    }
  }

  Future<void> chatWithPet(int moodChange) async {
    if (state.hasValue) {
      final current = state.value!;
      final newMood = Mood(
        valence: (current.mood.valence + (moodChange / 50)).clamp(-1.0, 1.0),
        arousal: current.mood.arousal,
      );
      state = AsyncValue.data(current.copyWith(mood: newMood));

      // TODO: Save to backend
      // await api.updatePetMood(characterId, moodChange);
    }
  }

  Future<void> changeRoom(String room) async {
    // Room is not part of PetState model currently; no-op placeholder
  }

  // Auto-decrease stats over time
  void decreaseStatsOverTime() {
    if (state.hasValue) {
      final current = state.value!;
      final now = DateTime.now();

      final hoursSinceFed = now.difference(_lastFed).inHours;
      final newHunger = ((current.bars.hunger - (hoursSinceFed * 2)).clamp(0, 100)) as int;

      final hoursSinceSlept = now.difference(_lastSlept).inHours;
      final newSleep = ((current.bars.sleep - (hoursSinceSlept * 1)).clamp(0, 100)) as int;

      final hoursSinceShowered = now.difference(_lastShowered).inHours;
      final newHygiene = ((current.bars.cleanliness - (hoursSinceShowered * 1)).clamp(0, 100)) as int;

      int moodPenalty = 0;
      if (newHunger < 30) moodPenalty -= 5;
      if (newSleep < 30) moodPenalty -= 3;
      if (newHygiene < 30) moodPenalty -= 2;

      final newMood = Mood(
        valence: (current.mood.valence + (moodPenalty / 50)).clamp(-1.0, 1.0),
        arousal: current.mood.arousal,
      );

      final updatedBars = Bars(
        hunger: newHunger,
        sleep: newSleep,
        cleanliness: newHygiene,
        mood: current.bars.mood,
        money: current.bars.money,
      );

      state = AsyncValue.data(current.copyWith(bars: updatedBars, mood: newMood));
    }
  }
}

// Provider
final petProvider =
    StateNotifierProvider.family<PetNotifier, AsyncValue<PetState>, int>(
        (ref, characterId) {
  final api = ref.read(apiClientProvider);
  return PetNotifier(api, characterId);
});
