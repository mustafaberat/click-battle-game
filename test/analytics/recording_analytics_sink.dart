import 'package:aru_mobile_kit/aru_mobile_kit.dart' show AnalyticsSink;

class RecordedEvent {
  RecordedEvent(this.name, this.params);

  final String name;
  final Map<String, Object> params;
}

class RecordingAnalyticsSink implements AnalyticsSink {
  final List<RecordedEvent> events = [];
  String? userId;
  final props = <String, String>{};
  bool fail = false;

  @override
  Future<void> logEvent(String name, Map<String, Object> params) async {
    if (fail) throw StateError('network down');
    events.add(RecordedEvent(name, params));
  }

  @override
  Future<void> setUserId(String id) async => userId = id;

  @override
  Future<void> setUserProperty(String name, String value) async =>
      props[name] = value;

  List<String> get eventNames => events.map((e) => e.name).toList();
}
