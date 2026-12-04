import '../src/rust/api.dart' as rust_api;

/// Abstraction over the Rust `bindings-flutter` FFI bridge so UI prototypes
/// can run against the live Rust library and be tested in isolation.
abstract interface class BridgeService {
  String ping(String message);
  String clientCoreVersion();
  bool canTransitionAppointmentStatus(String from, String to);
  String? verifyDemoCardPin(String cardId, String pin);
}

/// Live implementation calling Rust `client-core` and `api-types` via FFI.
class LiveBridgeService implements BridgeService {
  const LiveBridgeService();

  @override
  String ping(String message) => rust_api.ping(message: message);

  @override
  String clientCoreVersion() => rust_api.clientCoreVersion();

  @override
  bool canTransitionAppointmentStatus(String from, String to) =>
      rust_api.canTransitionAppointmentStatus(from: from, to: to);

  @override
  String? verifyDemoCardPin(String cardId, String pin) =>
      rust_api.verifyDemoCardPin(cardId: cardId, pin: pin);
}
