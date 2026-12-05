/// GA4 / Firebase Analytics event names, params and user properties.
///
/// Scope (owner decision): only meaningful, aggregate events. One event per
/// game start / end, per settings open, per setting change, per game-over
/// choice. Never per tap, no dwell/screen-time, no scroll or navigation noise.
library;

import 'package:aru_mobile_kit/aru_mobile_kit.dart';

class AnalyticsEvents {
  AnalyticsEvents._();

  static const gameStart = 'game_start';
  static const gameEnd = 'game_end';
  static const gameQuit = 'game_quit';
  static const gameOverChoice = 'game_over_choice';
  static const settingsOpen = 'settings_open';
  static const settingsChange = AruAnalyticsEvents.settingsChange;
  static const howToPlayOpen = 'how_to_play_open';
}

class AnalyticsParams {
  AnalyticsParams._();

  static const source = 'source';
  static const playerMode = 'player_mode';
  static const gameType = 'game_type';
  static const timeLimit = 'time_limit';
  static const scoreLimit = 'score_limit';
  static const difficulty = 'difficulty';
  static const rematch = 'rematch';
  static const winner = 'winner';
  static const finalScore = 'final_score';
  static const durationSec = AruAnalyticsParams.durationSec;
  static const player1Score = 'player1_score';
  static const player2Score = 'player2_score';
  static const totalTaps = 'total_taps';
  static const duringCountdown = 'during_countdown';
  static const choice = 'choice';
  static const setting = AruAnalyticsParams.setting;
  static const value = AruAnalyticsParams.value;
}

class AnalyticsUserProps {
  AnalyticsUserProps._();

  static const appLanguage = 'app_language';
  static const soundOn = 'sound_on';
  static const musicOn = 'music_on';
}

class AnalyticsValues {
  AnalyticsValues._();

  static const vsAi = 'vs_ai';
  static const vsFriend = 'vs_friend';
  static const time = 'time';
  static const score = 'score';
  static const winnerPlayer = 'player';
  static const winnerRobot = 'robot';
  static const winnerPlayer1 = 'player1';
  static const winnerPlayer2 = 'player2';
  static const winnerTie = 'tie';
  static const sourceHome = AruAnalyticsValues.home;
  static const sourceSettings = AruAnalyticsValues.settings;
  static const choiceReplay = 'replay';
  static const choiceHome = 'home';
  static const settingLanguage = AruAnalyticsValues.language;
  static const settingSound = AruAnalyticsValues.sound;
  static const settingMusic = AruAnalyticsValues.music;
}

class AnalyticsLimits {
  AnalyticsLimits._();

  static const maxEventName = AruAnalyticsLimits.maxName;
  static const maxParamName = AruAnalyticsLimits.maxName;
  static const maxParamValue = AruAnalyticsLimits.maxStringValue;
  static const maxUserPropertyName = 24;
  static const maxUserPropertyValue = AruAnalyticsLimits.maxUserPropertyValue;
  static const maxParams = AruAnalyticsLimits.maxParams;
}
