import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar/isar.dart';
import '../../../core/database/app_database.dart';
import '../../onboarding/domain/user_profile.dart';

class SubscriptionState {
  final bool isSubscribed;
  final DateTime? expiryDate;
  final bool isLoading;

  const SubscriptionState({
    this.isSubscribed = false,
    this.expiryDate,
    this.isLoading = false,
  });

  SubscriptionState copyWith({
    bool? isSubscribed,
    DateTime? expiryDate,
    bool? isLoading,
  }) {
    return SubscriptionState(
      isSubscribed: isSubscribed ?? this.isSubscribed,
      expiryDate: expiryDate ?? this.expiryDate,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class SubscriptionNotifier extends StateNotifier<SubscriptionState> {
  SubscriptionNotifier() : super(const SubscriptionState());

  Future<void> initialize() async {
    final isar = await AppDatabase.instance;
    final profile = await isar.userProfiles.get(0);
    if (profile != null) {
      state = state.copyWith(
        isSubscribed: profile.isSubscribed,
        expiryDate: profile.subscriptionExpiry,
      );
    }
  }

  /// Subscribe - integrates with RevenueCat (purchases_flutter)
  /// In production, this calls Purchases.purchasePackage()
  Future<void> subscribe() async {
    state = state.copyWith(isLoading: true);
    try {
      // TODO: Integrate with RevenueCat
      // final offerings = await Purchases.getOfferings();
      // final package = offerings.current?.monthly;
      // if (package != null) {
      //   final purchaserInfo = await Purchases.purchasePackage(package);
      //   if (purchaserInfo.entitlements.all['premium']?.isActive == true) {
      //     await _activateSubscription();
      //   }
      // }

      // Placeholder - mark as subscribed for development
      await _activateSubscription();
    } catch (e) {
      // Handle purchase error
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  /// Restore a previous purchase
  Future<void> restorePurchase() async {
    state = state.copyWith(isLoading: true);
    try {
      // TODO: Integrate with RevenueCat
      // final purchaserInfo = await Purchases.restorePurchases();
      // if (purchaserInfo.entitlements.all['premium']?.isActive == true) {
      //   await _activateSubscription();
      // }
    } catch (e) {
      // Handle restore error
    } finally {
      state = state.copyWith(isLoading: false);
    }
  }

  Future<void> _activateSubscription() async {
    final expiry = DateTime.now().add(const Duration(days: 30));
    final isar = await AppDatabase.instance;
    final profile = await isar.userProfiles.get(0);
    if (profile != null) {
      profile.isSubscribed = true;
      profile.subscriptionExpiry = expiry;
      await isar.writeTxn(() async {
        await isar.userProfiles.put(profile);
      });
    }
    state = state.copyWith(isSubscribed: true, expiryDate: expiry);
  }
}

final subscriptionProvider =
    StateNotifierProvider<SubscriptionNotifier, SubscriptionState>(
  (ref) => SubscriptionNotifier(),
);
