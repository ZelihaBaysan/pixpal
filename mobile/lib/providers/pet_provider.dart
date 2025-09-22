import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/api_client.dart';
import '../models/pet_state.dart';

// Pet state notifier
class PetNotifier extends StateNotifier<AsyncValue<PetState>> {
  final ApiClient api;
  final int characterId;

  PetNotifier(this.api, this.characterId) : super(const AsyncValue.loading()) {
    fetchPetState();
  }

  Future<void> fetchPetState() async {
    state = const AsyncValue.loading();
    try {
      // TODO: Replace with actual API call
      // For now, create a default pet state
      final now = DateTime.now();
      final petState = PetState(
        characterId: characterId,
        hunger: 80,
        sleep: 70,
        hygiene: 60,
        mood: 10,
        money: 100,
        currentRoom: "chat",
        lastFed: now.subtract(const Duration(hours: 2)),
        lastSlept: now.subtract(const Duration(hours: 8)),
        lastShowered: now.subtract(const Duration(hours: 1)),
      );
      state = AsyncValue.data(petState);
    } catch (e, st) {
      state = AsyncValue.error(e, st);
    }
  }

  Future<void> feedPet(int foodValue) async {
    if (state.hasValue) {
      final currentState = state.value!;
      final newHunger = (currentState.hunger + foodValue).clamp(0, 100);
      final newMood = currentState.mood + 5; // Feeding makes pet happier
      
      final updatedState = currentState.copyWith(
        hunger: newHunger,
        mood: newMood.clamp(-50, 50),
        lastFed: DateTime.now(),
        currentRoom: "kitchen",
      );
      
      state = AsyncValue.data(updatedState);
      
      // TODO: Save to backend
      // await api.feedPet(characterId, foodValue);
    }
  }

  Future<void> putToSleep() async {
    if (state.hasValue) {
      final currentState = state.value!;
      final newSleep = 100; // Full sleep
      final newMood = currentState.mood + 3; // Sleeping makes pet happier
      
      final updatedState = currentState.copyWith(
        sleep: newSleep,
        mood: newMood.clamp(-50, 50),
        lastSlept: DateTime.now(),
        currentRoom: "bedroom",
      );
      
      state = AsyncValue.data(updatedState);
      
      // TODO: Save to backend
      // await api.putPetToSleep(characterId);
    }
  }

  Future<void> giveShower() async {
    if (state.hasValue) {
      final currentState = state.value!;
      final newHygiene = 100; // Full cleanliness
      final newMood = currentState.mood + 2; // Showering makes pet happier
      
      final updatedState = currentState.copyWith(
        hygiene: newHygiene,
        mood: newMood.clamp(-50, 50),
        lastShowered: DateTime.now(),
        currentRoom: "bathroom",
      );
      
      state = AsyncValue.data(updatedState);
      
      // TODO: Save to backend
      // await api.givePetShower(characterId);
    }
  }

  Future<void> playGame(int moneyEarned) async {
    if (state.hasValue) {
      final currentState = state.value!;
      final newMoney = currentState.money + moneyEarned;
      final newMood = currentState.mood + 10; // Playing games makes pet very happy
      
      final updatedState = currentState.copyWith(
        money: newMoney,
        mood: newMood.clamp(-50, 50),
        currentRoom: "games",
      );
      
      state = AsyncValue.data(updatedState);
      
      // TODO: Save to backend
      // await api.playGame(characterId, moneyEarned);
    }
  }

  Future<void> chatWithPet(int moodChange) async {
    if (state.hasValue) {
      final currentState = state.value!;
      final newMood = (currentState.mood + moodChange).clamp(-50, 50);
      
      final updatedState = currentState.copyWith(
        mood: newMood,
        currentRoom: "chat",
      );
      
      state = AsyncValue.data(updatedState);
      
      // TODO: Save to backend
      // await api.updatePetMood(characterId, moodChange);
    }
  }

  Future<void> changeRoom(String room) async {
    if (state.hasValue) {
      final currentState = state.value!;
      final updatedState = currentState.copyWith(currentRoom: room);
      state = AsyncValue.data(updatedState);
    }
  }

  // Auto-decrease stats over time
  void decreaseStatsOverTime() {
    if (state.hasValue) {
      final currentState = state.value!;
      final now = DateTime.now();
      
      // Decrease hunger over time
      final hoursSinceFed = now.difference(currentState.lastFed).inHours;
      final newHunger = (currentState.hunger - (hoursSinceFed * 2)).clamp(0, 100);
      
      // Decrease sleep over time
      final hoursSinceSlept = now.difference(currentState.lastSlept).inHours;
      final newSleep = (currentState.sleep - (hoursSinceSlept * 1)).clamp(0, 100);
      
      // Decrease hygiene over time
      final hoursSinceShowered = now.difference(currentState.lastShowered).inHours;
      final newHygiene = (currentState.hygiene - (hoursSinceShowered * 1)).clamp(0, 100);
      
      // Adjust mood based on other stats
      int moodAdjustment = 0;
      if (newHunger < 30) moodAdjustment -= 5;
      if (newSleep < 30) moodAdjustment -= 3;
      if (newHygiene < 30) moodAdjustment -= 2;
      
      final newMood = (currentState.mood + moodAdjustment).clamp(-50, 50);
      
      final updatedState = currentState.copyWith(
        hunger: newHunger,
        sleep: newSleep,
        hygiene: newHygiene,
        mood: newMood,
      );
      
      state = AsyncValue.data(updatedState);
    }
  }
}

// Provider
final petProvider = StateNotifierProvider.family<PetNotifier, AsyncValue<PetState>, int>((ref, characterId) {
  final api = ref.read(apiClientProvider);
  return PetNotifier(api, characterId);
});
