import 'package:aru_mobile_kit/aru_mobile_kit.dart'
    show AnalyticsSink, AruAnalytics;
import 'package:clickbattle/analytics/analytics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'recording_analytics_sink.dart';

class _ThrowingSink implements AnalyticsSink {
  @override
  Future<void> logEvent(String name, Map<String, Object> params) =>
      throw StateError('sync boom');

  @override
  Future<void> setUserId(String id) => Future.error(StateError('async boom'));

  @override
  Future<void> setUserProperty(String name, String value) =>
      Future.error(StateError('async boom'));
}

Future<void> _drain() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

void main() {
  late RecordingAnalyticsSink sink;
  late AnalyticsService analytics;

  setUp(() {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    sink = RecordingAnalyticsSink();
    analytics = AnalyticsService(AruAnalytics(sink));
  });

  test('only the agreed aggregate events exist', () async {
    analytics.logSettingsOpen();
    analytics.logHowToPlayOpen(source: AnalyticsValues.sourceSettings);
    analytics.logGameOverChoice(AnalyticsValues.choiceReplay);
    analytics.logGameOverChoice(AnalyticsValues.choiceHome);
    analytics.logToggleSound(false);
    analytics.logToggleMusic(true);
    analytics.logChangeLanguage('tr');
    await _drain();

    expect(sink.eventNames, [
      AnalyticsEvents.settingsOpen,
      AnalyticsEvents.howToPlayOpen,
      AnalyticsEvents.gameOverChoice,
      AnalyticsEvents.gameOverChoice,
      AnalyticsEvents.settingsChange,
      AnalyticsEvents.settingsChange,
      AnalyticsEvents.settingsChange,
    ]);
    expect(sink.events[1].params[AnalyticsParams.source], 'settings');
    expect(sink.events[2].params[AnalyticsParams.choice], 'replay');
    expect(sink.events[3].params[AnalyticsParams.choice], 'home');
    expect(sink.events[4].params,
        {AnalyticsParams.setting: 'sound', AnalyticsParams.value: 'off'});
    expect(sink.events[5].params,
        {AnalyticsParams.setting: 'music', AnalyticsParams.value: 'on'});
    expect(sink.events[6].params, {
      'locale': 'tr',
      AnalyticsParams.setting: 'language',
      AnalyticsParams.value: 'tr',
    });
  });

  test('game_start / game_end carry mode, limits, winner and final score',
      () async {
    analytics.logGameStart(
      isSinglePlayer: true,
      isTimeMode: true,
      timeLimit: 30,
      scoreLimit: 100,
      difficulty: 7,
    );
    analytics.logGameEnd(
      isSinglePlayer: false,
      isTimeMode: false,
      timeLimit: 30,
      scoreLimit: 50,
      difficulty: 5,
      player1Score: 45,
      player2Score: 38,
      durationSec: 21,
    );
    await _drain();
    final start = sink.events[0].params;
    expect(start[AnalyticsParams.playerMode], AnalyticsValues.vsAi);
    expect(start[AnalyticsParams.gameType], AnalyticsValues.time);
    expect(start[AnalyticsParams.timeLimit], 30);
    expect(start.containsKey(AnalyticsParams.scoreLimit), isFalse);
    expect(start[AnalyticsParams.difficulty], 7);
    expect(start[AnalyticsParams.rematch], 0);

    final end = sink.events[1].params;
    expect(sink.events[1].name, AnalyticsEvents.gameEnd);
    expect(end[AnalyticsParams.playerMode], AnalyticsValues.vsFriend);
    expect(end[AnalyticsParams.scoreLimit], 50);
    expect(end.containsKey(AnalyticsParams.difficulty), isFalse);
    expect(end[AnalyticsParams.winner], AnalyticsValues.winnerPlayer1);
    expect(end[AnalyticsParams.finalScore], '45-38');
    expect(end[AnalyticsParams.totalTaps], 83);
    expect(end[AnalyticsParams.durationSec], 21);
  });

  test('winner covers robot, player and tie', () {
    String w(bool sp, int a, int b) => AnalyticsService.winnerFor(
        isSinglePlayer: sp, player1Score: a, player2Score: b);
    expect(w(true, 10, 3), AnalyticsValues.winnerPlayer);
    expect(w(true, 3, 10), AnalyticsValues.winnerRobot);
    expect(w(false, 3, 10), AnalyticsValues.winnerPlayer2);
    expect(w(false, 7, 7), AnalyticsValues.winnerTie);
  });

  test('not configured (connector throws): stays no-op and never throws',
      () async {
    final service = AnalyticsService();
    service.logSettingsOpen(); // before init: dropped
    await service.initialize(
      connector: () async => throw Exception('No Firebase App [DEFAULT]'),
    );
    expect(service.isEnabled, isFalse);
    expect(
      () => service.logGameEnd(
        isSinglePlayer: true,
        isTimeMode: false,
        timeLimit: 30,
        scoreLimit: 50,
        difficulty: 5,
        player1Score: 50,
        player2Score: 12,
        durationSec: 9,
      ),
      returnsNormally,
    );
  });

  test('default Firebase connector without google-services.json does not throw',
      () async {
    final service = AnalyticsService();
    await service.initialize();
    expect(service.isEnabled, isFalse);
    expect(() => service.logSettingsOpen(), returnsNormally);
  });

  test('backend errors (sync or async) never reach the caller', () async {
    final service = AnalyticsService(AruAnalytics(_ThrowingSink()));
    expect(() => service.logSettingsOpen(), returnsNormally);
    expect(() => service.logToggleSound(true), returnsNormally);
    await _drain();
  });

  test('events logged after sink is ready are delivered', () async {
    final rec = RecordingAnalyticsSink();
    final service = AnalyticsService(AruAnalytics(rec));
    service.logSettingsOpen();
    await _drain();
    expect(rec.eventNames, [AnalyticsEvents.settingsOpen]);
  });
}
