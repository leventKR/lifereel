import 'package:flutter_test/flutter_test.dart';
import 'package:lifereel/src/services/plus_controller.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  group('PlusController - State & Plans', () {
    test('initializes and generates placeholder plans when store is unconfigured', () async {
      final controller = PlusController();
      addTearDown(controller.dispose);

      // Wait for microtask _init to execute
      await Future<void>.delayed(Duration.zero);

      expect(controller.plans.map((p) => p.id), ['yearly', 'monthly', 'lifetime']);
      expect(controller.offeringsError, 'The store product is not connected yet.');

      final yearly = controller.planById('yearly');
      expect(yearly, isNotNull);
      expect(yearly?.title, 'Yearly');
      expect(yearly?.badge, 'Best value');
      expect(yearly?.trialDays, 7);
      expect(yearly?.trialHint, '7 days free, then billed yearly');

      final monthly = controller.planById('monthly');
      expect(monthly, isNotNull);
      expect(monthly?.title, 'Monthly');
      expect(monthly?.trialDays, 0);
      expect(monthly?.trialHint, 'Billed monthly · cancel anytime');

      final lifetime = controller.planById('lifetime');
      expect(lifetime?.title, 'Lifetime');
      expect(lifetime?.badge, 'Founding member');
      expect(lifetime?.trialHint, 'One-time purchase · yours forever');

      expect(controller.planById('weekly'), isNull);
    });

    test('debug lock toggle changes entitled state accurately', () async {
      final controller = PlusController();
      addTearDown(controller.dispose);

      await Future<void>.delayed(Duration.zero);

      // Release-safe default: locked until the store proves entitlement.
      expect(controller.state, isFalse);
      expect(controller.debugLocked, isTrue);

      // Unlock debug
      controller.setDebugLocked(false);
      expect(controller.debugLocked, isFalse);
      expect(controller.state, isTrue);

      // Lock debug
      controller.setDebugLocked(true);
      expect(controller.debugLocked, isTrue);
      expect(controller.state, isFalse);
    });

    test('buy returns error safely when package is not connected', () async {
      final controller = PlusController();
      addTearDown(controller.dispose);

      await Future<void>.delayed(Duration.zero);

      // Attempting to buy a plan with placeholder (null package)
      final error = await controller.buy('yearly');
      expect(error, 'The store product is not connected yet.');
      expect(controller.state, isFalse);

      // Attempting to buy an unknown plan
      final unknownError = await controller.buy('unknown');
      expect(unknownError, 'The store product is not connected yet.');
      expect(controller.state, isFalse);
    });

    test('restore returns error safely when store key is unconfigured', () async {
      final controller = PlusController();
      addTearDown(controller.dispose);

      await Future<void>.delayed(Duration.zero);

      final error = await controller.restore();
      expect(error, 'The store product is not connected yet.');
      expect(controller.state, isFalse);
    });
  });
}
