/// Click Battle analytics — backed by [aru_mobile_kit].
library;

import 'package:aru_mobile_kit/aru_mobile_kit.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:clickbattle/analytics/analytics_events.dart';

export 'package:aru_mobile_kit/aru_mobile_kit.dart'
    show AnalyticsSink, ConsoleAnalyticsSink, connectFirebaseAnalytics;

/// App-wide analytics facade. Screens call typed methods here, never Firebase.
class AnalyticsService {
  AnalyticsService([AruAnalytics? inner]) : _inner = inner ?? AruAnalytics();

  static AnalyticsService instance = AnalyticsService(AruAnalytics.instance);

  final AruAnalytics _inner;

  bool get isEnabled => _inner.isEnabled;

  /// Tries Firebase; on missing config or any failure, stays a no-op.
  /// main() runs this unawaited so it never delays the first frame.
  Future<void> initialize({AnalyticsConnector? connector}) async {
    final prefs = await SharedPreferences.getInstance();
    await _inner.start(
      prefs,
      connect: connector ?? connectFirebaseAnalytics,
      logAppOpen: false,
    );
  }

  @visibleForTesting
  static void debugSetInstance(AnalyticsService service) {
    instance = service;
  }

  @visibleForTesting
  static void debugResetInstance() {
    instance = AnalyticsService(AruAnalytics());
  }

  void logEvent(String name, [Map<String, Object?>? params]) =>
      _inner.log(name, params ?? const {});

  /// Older call sites. Language and theme are session context via [syncUserProperties].
  void setUserProperty(String name, String? value) {}

  void syncUserProperties({String? language, bool? soundOn, bool? musicOn}) {
    _inner.setContext(locale: language ?? 'system', theme: 'arcade_strip');
  }

  void logSettingsOpen({String source = AnalyticsValues.sourceHome}) {
    logEvent(AnalyticsEvents.settingsOpen, {AnalyticsParams.source: source});
  }

  void logHowToPlayOpen({String source = AnalyticsValues.sourceHome}) {
    logEvent(AnalyticsEvents.howToPlayOpen, {AnalyticsParams.source: source});
  }

  void logSettingsChange(String setting, Object value) {
    logEvent(AnalyticsEvents.settingsChange, {
      AnalyticsParams.setting: setting,
      AnalyticsParams.value: value is bool ? (value ? 'on' : 'off') : value,
    });
  }

  void logChangeLanguage(String language) {
    logSettingsChange(AnalyticsValues.settingLanguage, language);
  }

  void logToggleSound(bool enabled) {
    logSettingsChange(AnalyticsValues.settingSound, enabled);
  }

  void logToggleMusic(bool enabled) {
    logSettingsChange(AnalyticsValues.settingMusic, enabled);
  }

  void logGameStart({
    required bool isSinglePlayer,
    required bool isTimeMode,
    required int timeLimit,
    required int scoreLimit,
    required int difficulty,
    bool rematch = false,
  }) {
    logEvent(AnalyticsEvents.gameStart, {
      ..._matchParams(
        isSinglePlayer: isSinglePlayer,
        isTimeMode: isTimeMode,
        timeLimit: timeLimit,
        scoreLimit: scoreLimit,
        difficulty: difficulty,
      ),
      AnalyticsParams.rematch: rematch,
    });
  }

  void logGameEnd({
    required bool isSinglePlayer,
    required bool isTimeMode,
    required int timeLimit,
    required int scoreLimit,
    required int difficulty,
    required int player1Score,
    required int player2Score,
    required int durationSec,
  }) {
    logEvent(AnalyticsEvents.gameEnd, {
      ..._matchParams(
        isSinglePlayer: isSinglePlayer,
        isTimeMode: isTimeMode,
        timeLimit: timeLimit,
        scoreLimit: scoreLimit,
        difficulty: difficulty,
      ),
      AnalyticsParams.winner: winnerFor(
        isSinglePlayer: isSinglePlayer,
        player1Score: player1Score,
        player2Score: player2Score,
      ),
      AnalyticsParams.finalScore: '$player1Score-$player2Score',
      AnalyticsParams.player1Score: player1Score,
      AnalyticsParams.player2Score: player2Score,
      AnalyticsParams.totalTaps: player1Score + player2Score,
      AnalyticsParams.durationSec: durationSec,
    });
  }

  void logGameQuit({
    required bool isSinglePlayer,
    required bool isTimeMode,
    required int timeLimit,
    required int scoreLimit,
    required int difficulty,
    required int player1Score,
    required int player2Score,
    required int durationSec,
    required bool duringCountdown,
  }) {
    logEvent(AnalyticsEvents.gameQuit, {
      ..._matchParams(
        isSinglePlayer: isSinglePlayer,
        isTimeMode: isTimeMode,
        timeLimit: timeLimit,
        scoreLimit: scoreLimit,
        difficulty: difficulty,
      ),
      AnalyticsParams.finalScore: '$player1Score-$player2Score',
      AnalyticsParams.player1Score: player1Score,
      AnalyticsParams.player2Score: player2Score,
      AnalyticsParams.durationSec: durationSec,
      AnalyticsParams.duringCountdown: duringCountdown,
    });
  }

  void logGameOverChoice(String choice) {
    logEvent(AnalyticsEvents.gameOverChoice, {AnalyticsParams.choice: choice});
  }

  Map<String, Object> _matchParams({
    required bool isSinglePlayer,
    required bool isTimeMode,
    required int timeLimit,
    required int scoreLimit,
    required int difficulty,
  }) {
    return {
      AnalyticsParams.playerMode:
          isSinglePlayer ? AnalyticsValues.vsAi : AnalyticsValues.vsFriend,
      AnalyticsParams.gameType:
          isTimeMode ? AnalyticsValues.time : AnalyticsValues.score,
      if (isTimeMode) AnalyticsParams.timeLimit: timeLimit,
      if (!isTimeMode) AnalyticsParams.scoreLimit: scoreLimit,
      if (isSinglePlayer) AnalyticsParams.difficulty: difficulty,
    };
  }

  static String winnerFor({
    required bool isSinglePlayer,
    required int player1Score,
    required int player2Score,
  }) {
    if (player1Score == player2Score) return AnalyticsValues.winnerTie;
    if (isSinglePlayer) {
      return player1Score > player2Score
          ? AnalyticsValues.winnerPlayer
          : AnalyticsValues.winnerRobot;
    }
    return player1Score > player2Score
        ? AnalyticsValues.winnerPlayer1
        : AnalyticsValues.winnerPlayer2;
  }
}
