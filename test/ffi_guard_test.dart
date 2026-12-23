import 'package:flutter_test/flutter_test.dart';
import 'package:rapier_physics/rapier_physics.dart';

void main() {
  group('FFI boundary validation (finding #8)', () {
    test('vehicle axes validated in Dart before native create', () async {
      final world = RapierWorld();
      await world.init();
      final chassis = world.addBox(
        hx: 1,
        hy: 0.25,
        hz: 2,
        desc: RigidBodyDesc.dynamic()..position = Vector3(0, 2, 0),
      );
      expect(
        () => VehicleController.create(world, chassis, upAxis: 3),
        throwsArgumentError,
      );
      expect(
        () => VehicleController.create(world, chassis, forwardAxis: -1),
        throwsArgumentError,
      );
      expect(
        () => VehicleController.create(world, chassis, upAxis: 2, forwardAxis: 2),
        throwsArgumentError,
      );
      final vehicle = VehicleController.create(world, chassis);
      vehicle.dispose();
      world.destroy();
    });
  });
}
