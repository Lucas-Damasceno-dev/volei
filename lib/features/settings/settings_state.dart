import 'package:flutter/foundation.dart';

/// Preferência de idioma do aplicativo.
enum LanguagePref { pt, en }

/// Nível de visibilidade das notas técnicas/táticas dos jogadores.
enum NoteVisibility { admins, self, all }

/// Nível de visibilidade de Elo, ranking e confrontos.
enum EloVisibility { all, self }

/// Estado imutável da tela de configurações.
@immutable
class SettingsState {
  const SettingsState({
    this.language = LanguagePref.pt,
    this.notifTurmaOpened = true,
    this.notifWaitlistLeft = true,
    this.notifGameReminder = true,
    this.notifFeedbackReply = false,
    this.courtSoundsEnabled = true,
    this.pointsPerSet = 25,
    this.winsToRest = 2,
    this.spotsPerDate = 18,
    this.listOpensBeforeHours = 48,
    this.noteVisibility = NoteVisibility.self,
    this.eloVisibility = EloVisibility.all,
    this.isExported = false,
    this.isConfirmingDelete = false,
    this.isConfirmingClearData = false,
    this.isDataCleared = false,
  });

  final LanguagePref language;
  final bool notifTurmaOpened;
  final bool notifWaitlistLeft;
  final bool notifGameReminder;
  final bool notifFeedbackReply;
  final bool courtSoundsEnabled;
  final int pointsPerSet;
  final int winsToRest;
  final int spotsPerDate;
  final int listOpensBeforeHours;
  final NoteVisibility noteVisibility;
  final EloVisibility eloVisibility;
  final bool isExported;
  final bool isConfirmingDelete;
  final bool isConfirmingClearData;
  final bool isDataCleared;

  SettingsState copyWith({
    LanguagePref? language,
    bool? notifTurmaOpened,
    bool? notifWaitlistLeft,
    bool? notifGameReminder,
    bool? notifFeedbackReply,
    bool? courtSoundsEnabled,
    int? pointsPerSet,
    int? winsToRest,
    int? spotsPerDate,
    int? listOpensBeforeHours,
    NoteVisibility? noteVisibility,
    EloVisibility? eloVisibility,
    bool? isExported,
    bool? isConfirmingDelete,
    bool? isConfirmingClearData,
    bool? isDataCleared,
  }) {
    return SettingsState(
      language: language ?? this.language,
      notifTurmaOpened: notifTurmaOpened ?? this.notifTurmaOpened,
      notifWaitlistLeft: notifWaitlistLeft ?? this.notifWaitlistLeft,
      notifGameReminder: notifGameReminder ?? this.notifGameReminder,
      notifFeedbackReply: notifFeedbackReply ?? this.notifFeedbackReply,
      courtSoundsEnabled: courtSoundsEnabled ?? this.courtSoundsEnabled,
      pointsPerSet: pointsPerSet ?? this.pointsPerSet,
      winsToRest: winsToRest ?? this.winsToRest,
      spotsPerDate: spotsPerDate ?? this.spotsPerDate,
      listOpensBeforeHours: listOpensBeforeHours ?? this.listOpensBeforeHours,
      noteVisibility: noteVisibility ?? this.noteVisibility,
      eloVisibility: eloVisibility ?? this.eloVisibility,
      isExported: isExported ?? this.isExported,
      isConfirmingDelete: isConfirmingDelete ?? this.isConfirmingDelete,
      isConfirmingClearData:
          isConfirmingClearData ?? this.isConfirmingClearData,
      isDataCleared: isDataCleared ?? this.isDataCleared,
    );
  }
}
