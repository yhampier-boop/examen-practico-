abstract class Failure {
  final String message;

  const Failure({required this.message});
}

class LocationFailure extends Failure {
  const LocationFailure({required super.message});
}

class CameraFailure extends Failure {
  const CameraFailure({required super.message});
}

class BiometricFailure extends Failure {
  const BiometricFailure({required super.message});
}

class AiChatFailure extends Failure {
  const AiChatFailure({required super.message});
}

class FirestoreHistoryFailure extends Failure {
  const FirestoreHistoryFailure({required super.message});
}

class ServerFailure extends Failure {
  const ServerFailure({required super.message});
}

class CacheFailure extends Failure {
  const CacheFailure({required super.message});
}
class VisionAnalysisFailure extends Failure {
  const VisionAnalysisFailure({required super.message});
}
