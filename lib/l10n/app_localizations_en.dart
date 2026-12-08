// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Volleyball';

  @override
  String get navHome => 'Home';

  @override
  String get navGroup => 'Group';

  @override
  String get navGame => 'Game';

  @override
  String get navTraining => 'Training';

  @override
  String get navStats => 'Stats';

  @override
  String confirmedPlayers(int count) {
    return '$count confirmed';
  }

  @override
  String get sunMode => 'Sun mode';

  @override
  String get underConstruction => 'Under construction';

  @override
  String get underConstructionBody =>
      'This screen is being built in the next wave. The design lives in docs/design/v2.';

  @override
  String get feedbackKicker => 'HELP & FEEDBACK · OR SHAKE YOUR PHONE';

  @override
  String get feedbackTitle => 'TALK TO US';

  @override
  String get feedbackBack => 'Back';

  @override
  String get feedbackKindBug => 'Bug';

  @override
  String get feedbackKindBugPrompt => 'WHAT HAPPENED?';

  @override
  String get feedbackKindBugPlaceholder =>
      'E.g. scored a point and the scoreboard didn\'t change. What did you expect to happen?';

  @override
  String get feedbackKindIdea => 'Idea';

  @override
  String get feedbackKindIdeaPrompt => 'WHAT IS YOUR IDEA?';

  @override
  String get feedbackKindIdeaPlaceholder =>
      'E.g. being able to choose team colors';

  @override
  String get feedbackKindPraise => 'Praise';

  @override
  String get feedbackKindPraisePrompt => 'WHAT DID YOU ENJOY?';

  @override
  String get feedbackKindPraisePlaceholder => 'Tell us!';

  @override
  String get feedbackKindOther => 'Other';

  @override
  String get feedbackKindOtherPrompt => 'MESSAGE';

  @override
  String get feedbackKindOtherPlaceholder => 'Write here';

  @override
  String get feedbackAttachmentsTitle => 'ATTACHMENTS (OPTIONAL)';

  @override
  String get feedbackAddImageText => 'Image';

  @override
  String get feedbackRemoveImageLabel => 'Remove image';

  @override
  String get feedbackRecordAudio => 'Record audio';

  @override
  String get feedbackPlayAudio => 'Play audio';

  @override
  String get feedbackPauseAudio => 'Pause audio';

  @override
  String get feedbackDiscardAudio => 'Discard audio';

  @override
  String feedbackRecordingStatus(String time) {
    return 'RECORDING $time · tap to stop';
  }

  @override
  String feedbackAudioTimeLabel(String time) {
    return 'Audio · $time';
  }

  @override
  String get feedbackIncludeDeviceInfo => 'Include device info';

  @override
  String get feedbackDeviceInfoSubtitle =>
      'v0.4.0 · Android 15 · screen: Live Scout · no personal data';

  @override
  String get feedbackCantSendHelp =>
      'Write something, attach an image, or record audio';

  @override
  String get feedbackSendPrefix => 'SEND · ';

  @override
  String get feedbackSuccessTitle => 'THANKS! WE RECEIVED IT.';

  @override
  String feedbackSuccessProtocol(int id) {
    return 'Ticket #$id. Offline? Saved and uploaded automatically when connected. Track status below.';
  }

  @override
  String get feedbackSendAnother => 'Send another';

  @override
  String get feedbackMySubmissions => 'MY SUBMISSIONS';

  @override
  String get feedbackStatusResolved => 'resolved';

  @override
  String get feedbackStatusInAnalysis => 'under review';

  @override
  String get feedbackStatusSent => 'sent';

  @override
  String get statsConfrontosBanner =>
      'Matchups · who you play best with and against';

  @override
  String get statsPeriodGroupLabel => 'Period';

  @override
  String get statsPeriodLastGame => 'Last game';

  @override
  String get statsPeriodMonth => 'Month';

  @override
  String get statsPeriodSeason => 'Season';

  @override
  String get statsKpiAttack => 'ATTACK';

  @override
  String get statsKpiPoints => 'POINTS';

  @override
  String get statsKpiPointsPerSet => 'PTS/SET';

  @override
  String get statsKpiReceptionPlus => 'RECEPT. +';

  @override
  String get statsKpiServeError => 'SERVE ERR.';

  @override
  String get statsTechnicalProfile => 'TECHNICAL PROFILE';

  @override
  String get statsWhereAttacks => 'WHERE ATTACKS GO';

  @override
  String get statsAttackEfficiency8Games => 'ATTACK EFFICIENCY · 8 GAMES';

  @override
  String get statsScoutLegend => 'scout';

  @override
  String get statsManualLegend => 'manual';

  @override
  String statsAttackZoneTop(int zone, int pct) {
    return 'Most targeted zone: z$zone ($pct% of attacks).';
  }

  @override
  String get statsAttackZonesEmpty =>
      'No zoned attacks recorded in this period.';

  @override
  String get statsEfficiencyEmpty =>
      'No matches with recorded events to plot trend.';

  @override
  String get statsTrainingSuggestedPrefix => 'suggested drill';

  @override
  String statsSkillShort(String skill) {
    String _temp0 = intl.Intl.selectLogic(skill, {
      'serve': 'Serve',
      'reception': 'Rec.',
      'set': 'Set',
      'attack': 'Attack',
      'block': 'Block',
      'dig': 'Dig',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String statsSkillFull(String skill) {
    String _temp0 = intl.Intl.selectLogic(skill, {
      'serve': 'Serve',
      'reception': 'Reception',
      'set': 'Setting',
      'attack': 'Attack',
      'block': 'Block',
      'dig': 'Dig',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String get statsRadarSemantics =>
      'Skills radar: strong attack and block, reception below manual rating';

  @override
  String get statsAttackMapSemantics =>
      'Attack map by zone of the opposing court';

  @override
  String get statsAttackEfficiencySemantics =>
      'Attack efficiency rose from 24% to 38% over the last 8 games';

  @override
  String get onboardingBack => 'Back';

  @override
  String onboardingProgressAria(int step, int total) {
    return 'Step $step of $total';
  }

  @override
  String get onboardingHeroTitle => 'YOUR GROUP\'S VOLLEYBALL, ORGANIZED.';

  @override
  String get onboardingFeature1Num => '01';

  @override
  String get onboardingFeature1Text =>
      'RSVP list and balanced teams in seconds';

  @override
  String get onboardingFeature2Num => '02';

  @override
  String get onboardingFeature2Text =>
      'Scoreboard, queue, and live scout on your phone';

  @override
  String get onboardingFeature3Num => '03';

  @override
  String get onboardingFeature3Text =>
      'Drills with animated diagrams and quick rules access';

  @override
  String get onboardingBtnStart => 'START';

  @override
  String get onboardingDisclaimer => 'Works offline. No ads, no paywalls.';

  @override
  String get onboardingUseTitle => 'HOW WILL YOU USE IT?';

  @override
  String get onboardingUseSubtitle => 'You can change this later.';

  @override
  String get onboardingUseCreateTitle => 'Create a group';

  @override
  String get onboardingUseCreateDesc =>
      'I organize the pick-up games or the team';

  @override
  String get onboardingUseJoinTitle => 'Join with invite';

  @override
  String get onboardingUseJoinDesc => 'I got a link or code from the group';

  @override
  String get onboardingUseSoloTitle => 'Just keep score';

  @override
  String get onboardingUseSoloDesc =>
      'Without a group: scoreboard, scout, and rules';

  @override
  String get onboardingInviteCodeLabel => 'INVITE CODE OR LINK';

  @override
  String get onboardingInviteCodePlaceholder => 'E.g.: VQ-7K2P';

  @override
  String get onboardingBtnContinue => 'CONTINUE';

  @override
  String get onboardingPermsTitle => 'TWO PERMISSIONS';

  @override
  String get onboardingPermsSubtitle =>
      'We only ask for what is needed, and each explains why.';

  @override
  String get onboardingPermNotifTitle => 'Notifications';

  @override
  String get onboardingPermNotifWhy =>
      'Alert when the list opens, when you leave the waitlist, and remind you of the game.';

  @override
  String get onboardingPermMicTitle => 'Microphone';

  @override
  String get onboardingPermMicWhy =>
      'Only to send audio feedback. Never records without your tap.';

  @override
  String get onboardingBtnAllow => 'Allow';

  @override
  String get onboardingBtnAllowed => 'Allowed ✓';

  @override
  String get onboardingBtnLater => 'Not now';

  @override
  String get onboardingBtnDone => 'ALL SET';

  @override
  String get turmaName => 'Thursday Volleyball';

  @override
  String turmaHeaderSubtitle(int totalMembers, int fixosCount) {
    return '$totalMembers members · $fixosCount regulars · you are admin';
  }

  @override
  String get turmaSettingsAria => 'Group settings';

  @override
  String get turmaInfoQuandoLabel => 'WHEN';

  @override
  String turmaInfoQuandoVal(String weekday, String startTime, String endTime) {
    return 'Every $weekday · $startTime–$endTime';
  }

  @override
  String get turmaInfoOndeLabel => 'WHERE';

  @override
  String get turmaInfoOndeVal => 'Gym [LOCATION]';

  @override
  String get turmaInfoListaAbreLabel => 'LIST OPENS';

  @override
  String turmaInfoListaAbreVal(int hours, String detail) {
    return '$hours h before ($detail)';
  }

  @override
  String get turmaInfoVagasLabel => 'SPOTS';

  @override
  String turmaInfoVagasVal(int capacity) {
    return '$capacity + automatic waitlist';
  }

  @override
  String turmaInfoFixedPriorityNote(int hours) {
    return 'Regular members have guaranteed spots up to $hours h before; after that spots go to waitlist.';
  }

  @override
  String get turmaStatusOpen => 'LIST OPEN';

  @override
  String get turmaBtnBuildTeams => 'Build teams';

  @override
  String get turmaBtnVou => 'I\'m in ✓ (tap to leave)';

  @override
  String get turmaBtnInWait => 'On waitlist';

  @override
  String get turmaBtnJoinWait => 'Join waitlist';

  @override
  String get turmaBtnConfirmPresence => 'Confirm RSVP';

  @override
  String turmaWaitingCountText(int count) {
    return '$count on waitlist';
  }

  @override
  String turmaCapacityText(int capacity) {
    return '/$capacity';
  }

  @override
  String get turmaSectionConfirmed => 'CONFIRMED';

  @override
  String get turmaBtnAddGuest => '+ guest';

  @override
  String get turmaFixedBadge => 'F';

  @override
  String get turmaAriaYou => 'You';

  @override
  String turmaAriaDrop(String name) {
    return 'Simulate $name dropping out';
  }

  @override
  String get turmaSectionWaiting =>
      'WAITLIST · PROMOTES AUTOMATICALLY WHEN A SPOT OPENS';

  @override
  String get turmaEmptyWaiting => 'No one on waitlist';

  @override
  String get turmaNoteYouJoinedWaiting =>
      'List is full: you joined the waitlist';

  @override
  String get turmaNoteYouLeftWaiting => 'You left the waitlist';

  @override
  String turmaNoteYouLeft(String promoted) {
    String _temp0 = intl.Intl.selectLogic(promoted, {
      'none': 'You left the list',
      'other': 'You left the list → $promoted moved up from the waitlist',
    });
    return '$_temp0';
  }

  @override
  String turmaNotePlayerDropped(String name, String promoted) {
    String _temp0 = intl.Intl.selectLogic(promoted, {
      'none': '$name dropped out',
      'other':
          '$name dropped out → $promoted moved up from waitlist and was notified',
    });
    return '$_temp0';
  }

  @override
  String get turmaSectionNextDates => 'UPCOMING DATES';

  @override
  String get turmaStatusCancelled => 'cancelled';

  @override
  String get turmaStatusScheduled => 'scheduled';

  @override
  String get confrontosKicker => 'THURSDAY VOLLEYBALL · 2026 SEASON';

  @override
  String get confrontosTitle => 'MATCHUPS';

  @override
  String get confrontosBack => 'Back';

  @override
  String get confrontosTabGroupLabel => 'View';

  @override
  String get confrontosTabTeams => 'Teams';

  @override
  String get confrontosTabPlayers => 'With and against';

  @override
  String confrontosVictoriesInGames(int games) {
    return 'WINS\nIN $games GAMES';
  }

  @override
  String get confrontosStatSets => 'SETS';

  @override
  String get confrontosStatPointsPerSet => 'PTS/SET';

  @override
  String get confrontosStatLongestStreak => 'LONGEST STREAK';

  @override
  String get confrontosLabelRecent => 'RECENT';

  @override
  String get confrontosAllMatchupsHeader => 'ALL MATCHUPS';

  @override
  String get confrontosPlayerGroupLabel => 'Player';

  @override
  String get confrontosCuriosity => 'FUN FACT';

  @override
  String get confrontosBestPartnersHeader => 'BEST PARTNERS · WINS TOGETHER';

  @override
  String get confrontosToughestRivalsHeader =>
      'TOUGHEST RIVALS · YOUR WINS AGAINST';

  @override
  String get confrontosChemistryFootnote =>
      'Only pairs with 5+ games together or against appear. Chemistry can also be used in team drafts to break up cliques.';

  @override
  String confrontosGamesCount(int count) {
    return '$count g';
  }

  @override
  String confrontosPercentage(int pct) {
    return '$pct%';
  }

  @override
  String get trainingKicker => 'ORANGE TEAM';

  @override
  String get trainingTitle => 'TRAINING';

  @override
  String get trainingNewDrill => 'Drill';

  @override
  String get trainingSoloTitle => 'Solo training';

  @override
  String get trainingSoloSubtitle =>
      'At home or on the wall, with or without a ball';

  @override
  String get trainingTabSessions => 'Sessions';

  @override
  String get trainingTabLibrary => 'Library';

  @override
  String get trainingTabAttendance => 'Attendance';

  @override
  String get trainingNextSessionKicker => 'NEXT SESSION';

  @override
  String get trainingNextSessionTitle => 'TUE 17 · 7:00 PM';

  @override
  String get trainingNextSessionSubtitle =>
      '90 min · focus: reception and transition';

  @override
  String get trainingConfirmedBadge => '12/14 confirmed';

  @override
  String get trainingStartTraining => 'START TRAINING';

  @override
  String get trainingScoutKicker => 'SCOUT SUGGESTION';

  @override
  String get trainingScoutSuggestion =>
      'Team reception dropped 3 pts and R4 has 41% side-out. Add “3-person reception in R4”?';

  @override
  String get trainingAdd => 'Add';

  @override
  String get trainingAdded => 'Added';

  @override
  String trainingAttendanceKicker(String date) {
    return 'Roll call · $date · tap to mark';
  }

  @override
  String get playerKickerGuest => 'GUEST · THURSDAY VOLLEYBALL';

  @override
  String get playerKickerMember => 'MEMBER · THURSDAY VOLLEYBALL';

  @override
  String get playerBack => 'Back';

  @override
  String get playerChangePhoto => 'Change photo';

  @override
  String get playerNameLabel => 'NAME';

  @override
  String get playerNicknameLabel => 'SCOREBOARD NICKNAME';

  @override
  String get playerTypeSection => 'TYPE';

  @override
  String get playerTypeApp => 'Has the app';

  @override
  String get playerTypeGuest => 'Guest (no app)';

  @override
  String get playerGuestNotice =>
      'Guests do not need to install anything: the admin confirms attendance for them and they enter the draw, queue and scout normally.';

  @override
  String get playerInviteToApp =>
      'Invite to the app (carries match history along)';

  @override
  String get playerPreferredPositionSection => 'PREFERRED POSITION';

  @override
  String get playerPositionSetter => 'Setter';

  @override
  String get playerPositionOpposite => 'Opposite';

  @override
  String get playerPositionMiddle => 'Middle blocker';

  @override
  String get playerPositionOutside => 'Outside hitter';

  @override
  String get playerPositionLibero => 'Libero';

  @override
  String get playerPositionAny => 'Any';

  @override
  String get playerHandRight => 'Right-handed';

  @override
  String get playerHandLeft => 'Left-handed';

  @override
  String get playerSkillsSection => 'RATINGS BY FUNDAMENTAL';

  @override
  String get playerScoutHint => 'scout in parentheses';

  @override
  String get playerSkillServe => 'Serve';

  @override
  String get playerSkillReception => 'Reception';

  @override
  String get playerSkillSet => 'Set';

  @override
  String get playerSkillAttack => 'Attack';

  @override
  String get playerSkillBlock => 'Block';

  @override
  String get playerSkillDig => 'Dig';

  @override
  String get playerSkillsFootnote =>
      'The final rating blends yours with the scout: the more games with scout, the more weight for the numbers.';

  @override
  String get playerPrivacyTitle => 'Ratings: admins and the player themself';

  @override
  String get playerPrivacySubtitle =>
      'Players see their own; no one sees other players’ ratings';

  @override
  String get playerPrivacyAction => 'Change';

  @override
  String get playerSave => 'SAVE';

  @override
  String get playerSaved => 'Saved ✓';

  @override
  String playerSkillDotAria(String skillName, int rating) {
    return '$skillName $rating';
  }

  @override
  String get soloKicker => 'AT HOME, IN THE PARK OR AGAINST THE WALL';

  @override
  String get soloTitle => 'SOLO PRACTICE';

  @override
  String get soloBack => 'Back';

  @override
  String get soloSectionWhere => 'WHERE';

  @override
  String get soloPlaceHome => 'Home';

  @override
  String get soloPlaceWall => 'Wall';

  @override
  String get soloPlaceSquare => 'Park / street';

  @override
  String get soloPlaceCourt => 'Empty court';

  @override
  String get soloSectionGear => 'WHAT YOU HAVE · TAP TO SELECT';

  @override
  String get soloGearBall => 'Ball';

  @override
  String get soloGearWall => 'Wall';

  @override
  String get soloGearElastic => 'Resistance band';

  @override
  String get soloGearRope => 'Jump rope';

  @override
  String get soloGearChair => 'Chair';

  @override
  String get soloGearNone => 'None';

  @override
  String get soloSectionGoal => 'GOAL';

  @override
  String get soloGoalFundamentals => 'Ball fundamentals';

  @override
  String get soloGoalJump => 'Vertical jump and power';

  @override
  String get soloGoalPhysical => 'Fitness and agility';

  @override
  String get soloGoalPrevention => 'Injury prevention';

  @override
  String get soloTimeUnit => 'min';

  @override
  String get soloApartmentMode => 'Apartment\nmode';

  @override
  String get soloApartmentModeDesc =>
      'No jumps, no ball hitting the floor and no impact: pure control, strength and mobility.';

  @override
  String get soloSectionSession => 'YOUR SESSION';

  @override
  String get soloSessionTitleFundamentals => 'Ball handling';

  @override
  String get soloSessionTitleJump => 'Power';

  @override
  String get soloSessionTitlePhysical => 'Engine running';

  @override
  String get soloSessionTitlePrevention => 'Shoulders and knees in shape';

  @override
  String get soloStartSession => 'START · WITH TIMER AND VOICE';

  @override
  String get soloRecordReps => '47';

  @override
  String get soloRecordDesc =>
      'consecutive wall hits: your record. The app counts using the microphone (ball sound) or you record it at the end.';

  @override
  String get soloNeedsNone => 'none';

  @override
  String get soloNeedsBall => 'ball';

  @override
  String get soloNeedsBallWall => 'ball + wall';

  @override
  String get soloNeedsRope => 'rope';

  @override
  String get soloNeedsElastic => 'band';

  @override
  String get soloNeedsChair => 'chair';

  @override
  String get drillEditorScreenKicker => 'DRILL EDITOR';

  @override
  String get drillEditorBack => 'Back';

  @override
  String get drillEditorSave => 'Save';

  @override
  String get drillEditorOpponentSide => 'OPPONENT SIDE';

  @override
  String get drillEditorFreeZoneStations => 'FREE ZONE · STATIONS';

  @override
  String get drillEditorCourtSemantics =>
      'Court: tap to place items and define movements';

  @override
  String get drillEditorToolItem => 'Item';

  @override
  String get drillEditorToolMove => 'Move';

  @override
  String get drillEditorToolRun => 'Run';

  @override
  String get drillEditorToolBall => 'Ball';

  @override
  String get drillEditorToolErase => 'Erase';

  @override
  String get drillEditorSnap => 'Snap';

  @override
  String get drillEditorPlay => 'Play animation';

  @override
  String get drillEditorPause => 'Pause animation';

  @override
  String get drillEditorAddStep => 'Add step';

  @override
  String get drillEditorLevel => 'Intermediate';

  @override
  String get drillEditorFocus => 'Reception · Attack';

  @override
  String drillEditorHintAdd(String label) {
    return 'Tap on the court to place: $label';
  }

  @override
  String drillEditorHintMoveSelected(String name) {
    return 'Tap on the court to move $name (starting position)';
  }

  @override
  String get drillEditorHintMoveNone => 'Tap an item to select';

  @override
  String drillEditorHintRunSelected(int step, String name) {
    return 'Step $step: tap the run destination for $name';
  }

  @override
  String get drillEditorHintRunNone => 'Tap an athlete to set the run';

  @override
  String drillEditorHintBall(int step) {
    return 'Step $step: tap where the ball should land';
  }

  @override
  String get drillEditorHintErase => 'Tap an item to erase (and its movements)';

  @override
  String get drillEditorDefaultStepNote =>
      'Tap on the court to set movements for this step.';

  @override
  String get rulesKicker => 'BASED ON OFFICIAL FIVB RULES';

  @override
  String get rulesTitle => 'RULES';

  @override
  String get rulesBack => 'Back';

  @override
  String get rulesCourtKind => 'Indoor';

  @override
  String get rulesBeachKind => 'Beach';

  @override
  String get rulesSearchPlaceholder =>
      'E.g.: can libero serve? ball on the line?';

  @override
  String get rulesSearchAriaLabel => 'Search rule';

  @override
  String get rulesClearSearch => 'Clear search';

  @override
  String get rulesEmptySearch => 'Nothing found. Try “serve”, “net”, “libero”…';

  @override
  String rulesQuizKicker(int current, int total) {
    return 'QUIZ OF THE DAY · $current/$total';
  }

  @override
  String rulesQuizScore(int score) {
    String _temp0 = intl.Intl.pluralLogic(
      score,
      locale: localeName,
      other: '$score correct',
      one: '$score correct',
      zero: '$score correct',
    );
    return '$_temp0';
  }

  @override
  String get rulesQuizCorrect => '✓ correct';

  @override
  String get rulesQuizWrong => '✗';

  @override
  String get rulesQuizNext => 'Next →';

  @override
  String get rulesCourtSectionTitle => 'CHAPTERS · INDOOR 6x6';

  @override
  String get rulesBeachSectionTitle => 'CHAPTERS · BEACH 2x2';

  @override
  String get rulesSearchResultsTitle => 'RESULTS';

  @override
  String rulesReadCount(int read, int total) {
    return '$read/$total read';
  }

  @override
  String get rulesReadSemanticsLabel => 'read';

  @override
  String get rulesInPractice => 'IN PRACTICE';

  @override
  String get rulesDisclaimer =>
      'Plain language summaries, written by the app. When in doubt, the official FIVB text prevails (and CBV in Brazil); the app opens the updated official document.';

  @override
  String get rulesCourtBadge => 'RULE';

  @override
  String get rulesBeachBadge => 'BEACH';

  @override
  String drawAppSubtitle(int count, int perSide) {
    return '$count ATTENDEES · ${perSide}x$perSide';
  }

  @override
  String get drawTitle => 'BUILD TEAMS';

  @override
  String get drawRestart => 'Restart';

  @override
  String get drawBack => 'Back';

  @override
  String get drawModeLiveDraw => 'Live draw';

  @override
  String get drawModeCaptains => 'Captains pick';

  @override
  String get drawCodeTitle => 'DRAW CODE';

  @override
  String get drawNewCode => 'New code';

  @override
  String get drawExplanation =>
      'With the same code and the same attendee list, anyone can replay the draw and get the exact same result. No one rigs the teams.';

  @override
  String get drawBtnDrawLive => 'DRAW LIVE';

  @override
  String get drawBtnDrawing => 'DRAWING…';

  @override
  String get drawBtnDrawAgain => 'DRAW AGAIN (SAME CODE)';

  @override
  String get drawCaptainsSetters => 'Captains: setters (Bruno × Gui)';

  @override
  String get drawCaptainsManual => 'Captains: hand-picked';

  @override
  String get drawSnakeOrderBadge => 'Snake draft · 20 s';

  @override
  String get drawTeamsComplete => 'Teams complete';

  @override
  String get drawCheckBalanceAndConfirm => 'Check balance and confirm';

  @override
  String drawTurnOf(String captain, String team) {
    return 'Turn of $captain ($team)';
  }

  @override
  String drawNextOrder(String sequence) {
    return 'Next: $sequence · if time runs out, the app picks the highest rating';
  }

  @override
  String get drawTeamA => 'ORANGE';

  @override
  String get drawTeamB => 'BLUE';

  @override
  String get drawTeamAName => 'Orange';

  @override
  String get drawTeamBName => 'Blue';

  @override
  String get drawPredictedBalance => 'predicted balance';

  @override
  String drawAvailableTitle(int count) {
    return 'AVAILABLE · $count';
  }

  @override
  String get drawConfirmTeams => 'CONFIRM TEAMS';

  @override
  String get queueKicker => 'THURSDAY SCRIMMAGE · 4 TEAMS OF 6';

  @override
  String get queueTitle => 'QUEUE';

  @override
  String get queueBack => 'Back';

  @override
  String get queueRuleWinnerStays => 'WINNER STAYS';

  @override
  String get queueRuleTwoWinsRest => '2 CONSECUTIVE WINS → RESTS';

  @override
  String queueInCourtGame(int gameNo) {
    return 'ON COURT · GAME $gameNo';
  }

  @override
  String get queueChallengerTitle => 'SPOT AGAINST THE CHAMPION';

  @override
  String get queueVs => '×';

  @override
  String get queueNoStreak => 'no streak';

  @override
  String get queueOneWinStreak => '1 win streak';

  @override
  String queueNWinsStreak(int n) {
    return '$n in a row';
  }

  @override
  String get queueRestingHeader => 'RESTING · CHAMPION';

  @override
  String queueRestingSubtitle(String teamName) {
    return '$teamName faces the winner of this match. The streak resets when returning.';
  }

  @override
  String get queueSection => 'QUEUE';

  @override
  String get queueNextInQueue => 'next';

  @override
  String get queueHistorySection => 'HISTORY';

  @override
  String get queueEmptyHistoryPlaceholder => '—';

  @override
  String get queueRestTag => 'RESTS';

  @override
  String queueMatchLog(String winner, String loser) {
    return '$winner beat $loser';
  }

  @override
  String queueMatchLogConsecutive(String winner, String loser) {
    return '$winner beat $loser (2nd in a row)';
  }

  @override
  String get scoutExitGameAria => 'Exit game';

  @override
  String get scoutManageButton => 'MANAGE';

  @override
  String get scoutManageAria =>
      'Manage match: correct, pause, substitute, finish';

  @override
  String get scoutSunButton => 'SUN';

  @override
  String get scoutSunAria => 'Sun mode (high contrast)';

  @override
  String scoutRotationAria(int rotation) {
    return 'View current rotation (R$rotation)';
  }

  @override
  String get scoutTeamA => 'ORANGE';

  @override
  String get scoutTeamB => 'BLUE';

  @override
  String get scoutServingBadge => 'SERVE';

  @override
  String get scoutMomentumAria => 'Momentum: recent points';

  @override
  String get scoutModeGroupAria => 'Scout mode';

  @override
  String get scoutModeQuick => 'Quick';

  @override
  String get scoutModeFull => 'Full rally';

  @override
  String get scoutRallySectionAria => 'Current rally';

  @override
  String get scoutRallyBadge => 'RALLY';

  @override
  String get scoutOurServe => 'Orange Serve';

  @override
  String get scoutOppServe => 'Blue Serve';

  @override
  String get scoutFundsGroupAria => 'Skill (suggested automatically)';

  @override
  String get scoutPlayerGroupAria => '1. Player';

  @override
  String get scoutPlayerGroupQuickAria => 'Player';

  @override
  String get scoutQualGroupAria => '2. Quality (records touch)';

  @override
  String get scoutHelperNote =>
      '2 touches per action: player → quality. Ace/kill (#) and error (=) end rally on their own.';

  @override
  String get scoutOurPoint => 'OUR\nPOINT';

  @override
  String get scoutOppError => 'THEIR\nERROR';

  @override
  String get scoutOurError => 'OUR\nERROR';

  @override
  String get scoutOppPoint => 'THEIR\nPOINT';

  @override
  String get scoutErrorTypesGroupAria => 'Our error type';

  @override
  String get scoutErrorNet => 'Net';

  @override
  String get scoutErrorInvasion => 'Fault';

  @override
  String get scoutErrorServeOut => 'Serve out';

  @override
  String get scoutErrorAttackOut => 'Attack out';

  @override
  String get scoutErrorDoubleTouch => 'Double touch';

  @override
  String get scoutErrorLift => 'Lift';

  @override
  String get scoutErrorRotation => 'Rotation';

  @override
  String get scoutRecentRalliesTitle => 'RECENT RALLIES';

  @override
  String get scoutRecentRalliesAria => 'Recent rallies';

  @override
  String get scoutUndo => 'UNDO';

  @override
  String get scoutPointOurTeam => 'Orange Point';

  @override
  String get scoutPointOpponent => 'Blue Point';

  @override
  String get scoutOppErrorGeneral => 'Blue error';

  @override
  String get scoutPointDefault => 'point';

  @override
  String get scoutErrorDefault => 'error';

  @override
  String scoutPointByPlayer(String playerName) {
    return 'point $playerName';
  }

  @override
  String scoutOurErrorDescription(String errorType, String playerName) {
    return 'our error: $errorType ($playerName)';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsBack => 'Back';

  @override
  String get settingsMyProfile => 'My profile';

  @override
  String get settingsDefaultProfileSubtitle =>
      'Outside hitter · right-handed · admin of Thursday Volleyball';

  @override
  String get settingsDefaultProfileInitials => 'LD';

  @override
  String get settingsAppearanceAndLanguage => 'APPEARANCE AND LANGUAGE';

  @override
  String get settingsThemeNight => 'Night';

  @override
  String get settingsThemeSun => 'Sun';

  @override
  String get settingsThemeAuto => 'Automatic';

  @override
  String get settingsThemeHintAuto =>
      'Automatic uses the light sensor: high sun → Sun Mode.';

  @override
  String get settingsThemeHintSun => 'Light high-contrast, for open courts.';

  @override
  String get settingsThemeHintNight => 'Dark, app default.';

  @override
  String get settingsLangPt => 'Português';

  @override
  String get settingsLangEn => 'English';

  @override
  String get settingsNotifications => 'NOTIFICATIONS';

  @override
  String get settingsNotifTurmaOpened => 'Group list opened';

  @override
  String get settingsNotifWaitlistLeft => 'You moved off the waitlist';

  @override
  String get settingsNotifGameReminder => 'Reminder 2h before the match';

  @override
  String get settingsNotifFeedbackReply => 'Reply to your feedback';

  @override
  String get settingsDefaultTurmaRules => 'DEFAULT GROUP RULES · ADMIN';

  @override
  String get settingsPointsPerSet => 'Points per set';

  @override
  String get settingsPointsPerSetHint => '5th set always to 15';

  @override
  String get settingsWinsToRest => 'Wins to rotate out';

  @override
  String get settingsWinsToRestHint => 'queue rule · 0 = disabled';

  @override
  String get settingsSpotsPerDate => 'Spots per session';

  @override
  String get settingsSpotsPerDateHint => 'remaining go to waitlist';

  @override
  String get settingsListOpensBefore => 'List opens before';

  @override
  String get settingsListOpensBeforeHint => 'hours before match';

  @override
  String get settingsOff => 'off';

  @override
  String settingsHoursFormat(int hours) {
    return '${hours}h';
  }

  @override
  String settingsDecreaseLabel(String label) {
    return 'Decrease $label';
  }

  @override
  String settingsIncreaseLabel(String label) {
    return 'Increase $label';
  }

  @override
  String get settingsPrivacy => 'PRIVACY';

  @override
  String get settingsWhoSeesPlayerNotes => 'Who can see player ratings';

  @override
  String get settingsNoteVisAdmins => 'Admins only';

  @override
  String get settingsNoteVisAdminsDesc =>
      'Not even the player sees their rating';

  @override
  String get settingsNoteVisSelf => 'Admins and the player';

  @override
  String get settingsNoteVisSelfDesc =>
      'Each player only sees their own (default)';

  @override
  String get settingsNoteVisAll => 'Everyone in the group';

  @override
  String get settingsNoteVisAllDesc => 'Full transparency — may cause friction';

  @override
  String get settingsEloRankingMatches => 'Elo, ranking and head-to-head';

  @override
  String get settingsEloAll => 'Everyone can see';

  @override
  String get settingsEloSelf => 'Only the player';

  @override
  String get settingsYourDataLgpd => 'YOUR DATA (PRIVACY)';

  @override
  String get settingsExportData => 'Export my data';

  @override
  String get settingsExportDataReady => 'File ready ✓ (saved to Downloads)';

  @override
  String get settingsExportFormats => 'JSON + CSV';

  @override
  String get settingsDeleteAccount => 'Delete my account and data';

  @override
  String get settingsDeleteConfirmationText =>
      'This deletes your profile, notes and personal history. Match scores remain for the group, with your name replaced by “Ex-member”.';

  @override
  String get settingsCancel => 'Cancel';

  @override
  String get settingsDeleteForGood => 'Delete permanently';

  @override
  String get settingsHelp => 'HELP';

  @override
  String get settingsFeedbackBugsSuggestions =>
      'Feedback, bugs and suggestions';

  @override
  String get settingsVolleyballRules => 'Volleyball rules';

  @override
  String get settingsReplayOnboarding => 'Replay intro';

  @override
  String get settingsFooterVersion =>
      'Volleyball v0.4.0 · no ads · no payments';

  @override
  String get matchAdminKicker => 'ORANGE × BLUE · SET 3';

  @override
  String get matchAdminTitle => 'MANAGE MATCH';

  @override
  String get matchAdminBackLabel => 'Back to scoreboard';

  @override
  String get matchAdminStatusLive => 'LIVE';

  @override
  String get matchAdminStatusPaused => 'PAUSED';

  @override
  String get matchAdminStatusEnded => 'FINISHED';

  @override
  String get matchAdminStatusSaved => 'SAVED';

  @override
  String get matchAdminStatusVoid => 'CANCELLED';

  @override
  String get matchAdminTeamHome => 'ORANGE';

  @override
  String get matchAdminTeamAway => 'BLUE';

  @override
  String get matchAdminTeamHomeShort => 'ORA';

  @override
  String get matchAdminTeamAwayShort => 'BLU';

  @override
  String get matchAdminNoAdjustments => 'no adjustments';

  @override
  String matchAdminAdjustmentsCount(int count) {
    return '$count adjustment(s)';
  }

  @override
  String get matchAdminPause => 'Pause';

  @override
  String get matchAdminResume => 'Resume';

  @override
  String get matchAdminSubstitute => 'Substitute';

  @override
  String get matchAdminAdjust => 'Adjust';

  @override
  String get matchAdminEnd => 'End';

  @override
  String get matchAdminAdjustExplanation =>
      'Manual score adjustment — recorded in history and ';

  @override
  String get matchAdminAdjustExplanationHighlight => 'does not generate stats';

  @override
  String get matchAdminAdjustMinusHome => 'Remove point from Orange';

  @override
  String get matchAdminAdjustPlusHome => 'Add point to Orange';

  @override
  String get matchAdminAdjustMinusAway => 'Remove point from Blue';

  @override
  String get matchAdminAdjustPlusAway => 'Add point to Blue';

  @override
  String get matchAdminSubOutTitle => 'OUT (ON COURT)';

  @override
  String get matchAdminSubInTitle => 'ENTRA (BENCH)';

  @override
  String get matchAdminConfirmSub => 'Confirm';

  @override
  String matchAdminSubsRemaining(int left) {
    return '$left substitutions remaining in the set · stats and Elo only count played rallies';
  }

  @override
  String matchAdminSubLog(String outPlayer, String inPlayer) {
    return 'Substitution: out $outPlayer, in $inPlayer';
  }

  @override
  String get matchAdminEndOption1Title => 'Finish with current score';

  @override
  String get matchAdminEndOption1Desc => 'Counts towards result, stats and Elo';

  @override
  String get matchAdminEndOption2Title => 'Save and continue later';

  @override
  String get matchAdminEndOption2Desc =>
      'Match is paused in Home, ready to resume';

  @override
  String get matchAdminEndOption3Title => 'Cancel match';

  @override
  String get matchAdminEndOption3Desc =>
      'Does not count for Elo or stats (saved in history as void)';

  @override
  String get matchAdminHistoryTitle => 'SET HISTORY · TAP TO CORRECT';

  @override
  String get matchAdminUndo => 'UNDO';

  @override
  String matchAdminPointWas(String otherTeam) {
    return 'Point was for $otherTeam';
  }

  @override
  String get matchAdminRemoveRally => 'Remove rally';

  @override
  String get matchAdminMatchPausedNote => 'Match paused';

  @override
  String get matchAdminMatchResumedNote => 'Match resumed';

  @override
  String matchAdminAdjustLog(String signedDelta, String teamName) {
    return 'Adjustment: $signedDelta $teamName';
  }

  @override
  String get notificationsTitle => 'NOTIFICATIONS';

  @override
  String get notificationsBack => 'Back';

  @override
  String get notificationsMarkAllAsRead => 'Mark all read';

  @override
  String get notificationsUnreadDotLabel => 'unread';

  @override
  String get notificationsEmptyFilter => 'Nothing to see with this filter.';

  @override
  String get notificationsSettingsLink => 'Choose what to notify →';

  @override
  String notificationsUnreadCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count UNREAD',
      zero: 'ALL READ',
    );
    return '$_temp0';
  }

  @override
  String get notificationsFilterAll => 'All';

  @override
  String get notificationsFilterTurma => 'Group';

  @override
  String get notificationsFilterJogos => 'Matches';

  @override
  String get notificationsFilterSistema => 'System';

  @override
  String get notificationsGroupToday => 'TODAY';

  @override
  String get notificationsGroupYesterday => 'YESTERDAY';

  @override
  String get notificationsGroupThisWeek => 'THIS WEEK';

  @override
  String get drillPlayerCloseTraining => 'End workout';

  @override
  String get drillPlayerBlockProgress =>
      'BLOCK 2/4 · FUNDAMENTALS · 41 MIN REMAINING';

  @override
  String get drillPlayerExerciseCounter => 'EXERCISE 2 OF 3';

  @override
  String get drillPlayerDrillTitle => 'Reception + outside attack';

  @override
  String get drillPlayerCourtAnimationSemantics => 'Drill animation';

  @override
  String get drillPlayerCountRepSemantics => 'Count rep';

  @override
  String get drillPlayerCountRepButton => '+1';

  @override
  String get drillPlayerPause => 'Pause';

  @override
  String get drillPlayerContinuePlay => 'Continue';

  @override
  String get drillPlayerNextExerciseSemantics => 'Next exercise';

  @override
  String get drillPlayerNextUpLabel => 'UP NEXT';

  @override
  String get drillPlayerNextDrillTitle => 'W bump pass';

  @override
  String get drillPlayerNextDrillDuration => '8\'';

  @override
  String drillPlayerSetAndRep(int set, int maxSets, int rep, int maxReps) {
    return 'Set $set/$maxSets · Rep $rep/$maxReps';
  }

  @override
  String get rotationHeaderKicker => 'ORANGE TEAM · 6x6 + LIBERO';

  @override
  String rotationTitle(int rot) {
    return 'ROTATION R$rot';
  }

  @override
  String get rotationSemSobreposicao => '✓ no overlap';

  @override
  String get rotationSobreposicao => '! overlap';

  @override
  String get rotationVoltar => 'Back';

  @override
  String get rotationSistema => 'System';

  @override
  String get rotationFase => 'Phase';

  @override
  String get rotationFaseSaque => 'Serve';

  @override
  String get rotationFaseRecepcao => 'Receive';

  @override
  String get rotationQuadra => 'Court';

  @override
  String get rotationRotacoes => 'Rotations';

  @override
  String rotationRotAria(int n, int pct) {
    return 'Rotation $n, side-out $pct%';
  }

  @override
  String rotationInsightWeakTitle(int rot, int pct) {
    return 'R$rot · WEAKEST ROTATION · $pct% SIDE-OUT';
  }

  @override
  String get rotationInsightWeakText =>
      'Setter in the back row and only 2 attackers at the net. Try a 3-person reception (libero + 2 outside hitters) and a quick ball to the middle blocker.';

  @override
  String rotationInsightNormalTitle(int rot, int pct) {
    return 'R$rot · $pct% SIDE-OUT';
  }

  @override
  String get rotationInsightNormalText =>
      'Healthy rotation. Dashed lines show the transition from serve to receive.';

  @override
  String get turmaSetupStep1Kicker => 'STEP 1 OF 2 · GROUP';

  @override
  String get turmaSetupStep1Title => 'Create group';

  @override
  String get turmaSetupNomeLabel => 'Group name';

  @override
  String get turmaSetupNomeHint => 'e.g. Tuesday pickup';

  @override
  String get turmaSetupNomeError => 'Please enter group name';

  @override
  String get turmaSetupLocalLabel => 'Location (optional)';

  @override
  String get turmaSetupLocalHint => 'e.g. Park Court';

  @override
  String get turmaSetupWeekdayLabel => 'Day of week';

  @override
  String get turmaSetupHourLabel => 'Time';

  @override
  String get turmaSetupCapacityLabel => 'Capacity';

  @override
  String get turmaSetupBtnAdvance => 'Continue to players';

  @override
  String get turmaSetupStep2Kicker => 'STEP 2 OF 2 · PLAYERS';

  @override
  String get turmaSetupStep2Title => 'Add players';

  @override
  String get turmaSetupPlayerNomeLabel => 'Player name';

  @override
  String get turmaSetupPlayerNomeHint => 'e.g. Carlos Silva';

  @override
  String get turmaSetupPlayerNomeError => 'Please enter player name';

  @override
  String get turmaSetupPlayerApelidoLabel => 'Nickname (optional)';

  @override
  String get turmaSetupPlayerApelidoHint => 'e.g. Carlão';

  @override
  String get turmaSetupPlayerPosLabel => 'Position';

  @override
  String get turmaSetupPlayerHandLabel => 'Dominant hand';

  @override
  String get turmaSetupBtnAddPlayer => 'Add player';

  @override
  String turmaSetupAddedPlayersLabel(int count) {
    return 'Added players ($count)';
  }

  @override
  String get turmaSetupNoPlayersYet => 'No players added yet';

  @override
  String get turmaSetupBtnFinish => 'Finish';

  @override
  String get turmaSetupBtnRemove => 'Remove';

  @override
  String get turmaSetupPosSetter => 'Setter';

  @override
  String get turmaSetupPosOutside => 'Outside hitter';

  @override
  String get turmaSetupPosOpposite => 'Opposite';

  @override
  String get turmaSetupPosMiddle => 'Middle blocker';

  @override
  String get turmaSetupPosLibero => 'Libero';

  @override
  String get turmaSetupPosAny => 'Any';

  @override
  String get turmaSetupHandRight => 'Right-handed';

  @override
  String get turmaSetupHandLeft => 'Left-handed';

  @override
  String get homeKicker => 'HOME';

  @override
  String get homeEmptyTitle => 'Court is empty for now';

  @override
  String get homeEmptyMessage =>
      'Create your pickup group or join one with the invite you received.';

  @override
  String get homeBtnCreateTurma => 'Create group';

  @override
  String get homeBtnJoinWithInvite => 'Join with invite';

  @override
  String get homeBtnSoloScout => 'Just keep score now →';

  @override
  String get homeJoinUnavailableSoon => 'Coming soon';

  @override
  String get homeQuickLinksTitle => 'SHORTCUTS';

  @override
  String get homeLinkSettings => 'Configurações';

  @override
  String get homeLinkProfile => 'Perfil';

  @override
  String get homeLinkNotifications => 'Notificações';

  @override
  String get homeLinkFeedback => 'Feedback';

  @override
  String get homeLinkOnboarding => 'Primeiro uso';

  @override
  String get turmaEmptyTitle => 'Court is empty for now';

  @override
  String get turmaEmptyMessage =>
      'Create your group or join one with an invite link.';

  @override
  String get turmaEmptyCreateLink => 'Create group';

  @override
  String get drawEmptyTitle => 'Not enough players';

  @override
  String get drawEmptyMessage =>
      'Register or confirm at least 4 players to draw teams.';

  @override
  String get drawEmptyCreateLink => 'Setup group';

  @override
  String get statsEmptyTitle => 'No matches yet';

  @override
  String get statsEmptyMessage =>
      'After the first match, you will see here: progress, season rankings and head-to-head. With scout, also the skill radar.';

  @override
  String get statsEmptyAction => 'Pick teams and start';

  @override
  String get confrontosEmptyTitle => 'No head-to-head yet';

  @override
  String get confrontosEmptyMessage =>
      'After the first matches, see team records and chemistry between partners and rivals here.';

  @override
  String get confrontosEmptyAction => 'Pick teams and start';

  @override
  String get playerEmptyTitle => 'No players registered';

  @override
  String get playerEmptyMessage =>
      'Register team players to view and manage profiles, ratings and positions.';

  @override
  String get playerEmptyAction => 'Register players';

  @override
  String get feedbackEmptyTitle => 'NO SUBMISSIONS YET';

  @override
  String get feedbackEmptyMessage =>
      'Bugs, ideas, and messages sent will appear here with response status.';

  @override
  String get settingsClearAllData => 'Delete all data from device';

  @override
  String get settingsClearAllDataConfirm => 'Tap again to confirm';

  @override
  String get matchAdminEmptyTitle => 'NO MATCH IN PROGRESS';

  @override
  String get matchAdminEmptyMessage =>
      'Start a match in Live Scout to track and manage the score.';

  @override
  String get matchAdminEmptyGoToScout => 'Go to Live Scout';

  @override
  String get matchAdminEmptyBackToGame => 'Back to Game';

  @override
  String get trainingMyDrillsSection => 'MY DRILLS';

  @override
  String get trainingCatalogSection => 'CATALOG';

  @override
  String get trainingMyDrillsEmptyTitle => 'No drills created yet';

  @override
  String get trainingMyDrillsEmptyMessage =>
      'Create your own tactical drills in the drill editor.';

  @override
  String get trainingMyDrillsEmptyAction => '+ Create drill';

  @override
  String get trainingNoTurmaNoticeTitle => 'No active group';

  @override
  String get trainingNoTurmaNoticeMessage =>
      'Create a group to manage attendance for training sessions.';

  @override
  String get trainingNoTurmaNoticeAction => 'Set up group';

  @override
  String get trainingNoPlayersNoticeTitle => 'No players registered';

  @override
  String get trainingNoPlayersNoticeMessage =>
      'Register players in the group to take attendance.';

  @override
  String get drillEditorSavedSuccess => 'Drill saved successfully';

  @override
  String get trainingFilterEmpty =>
      'No exercises found with the selected filter.';

  @override
  String trainingAttendanceSemanticsPresent(String name) {
    return '$name, attendance: present';
  }

  @override
  String trainingAttendanceSemanticsAbsent(String name) {
    return '$name, attendance: absent';
  }

  @override
  String trainingDrillMinutes(int min) {
    return '$min min';
  }

  @override
  String get drillEditorItemTypeCone => 'Cone';

  @override
  String get drillEditorItemTypeBarrier => 'Barrier';

  @override
  String get drillEditorItemTypeLadder => 'Ladder';

  @override
  String get drillEditorItemTypeTarget => 'Target';

  @override
  String get drillEditorItemTypeBall => 'Ball';

  @override
  String get drillEditorItemTypeCart => 'Cart';

  @override
  String get drillEditorItemTypeAthleteA => 'Athlete A';

  @override
  String get drillEditorItemTypeAthleteB => 'Athlete B';

  @override
  String get drillEditorItemTypeCoach => 'Coach';

  @override
  String drillEditorStepLabel(int index, String name) {
    return 'Step $index: $name';
  }

  @override
  String get feedbackAttachmentText => 'text';

  @override
  String get feedbackAttachmentImageSingle => '1 image';

  @override
  String feedbackAttachmentImageMultiple(int count) {
    return '$count images';
  }

  @override
  String feedbackAttachmentAudioWithDuration(String time) {
    return 'audio $time';
  }

  @override
  String get feedbackAttachmentAudio => 'audio';

  @override
  String get feedbackSendDefaultLabel =>
      'Write, attach an image, or record audio';

  @override
  String feedbackErrorLoadingHistory(String error) {
    return 'Error loading submissions: $error';
  }

  @override
  String feedbackAudioTitle(String time) {
    return 'Audio ($time)';
  }

  @override
  String get feedbackImageAttached => 'Attached image';

  @override
  String get feedbackWhenNow => 'just now';

  @override
  String playerErrorLoading(String error) {
    return 'Error loading data: $error';
  }

  @override
  String rotationPlayerZoneSemantics(String name, String role, int zone) {
    return '$name, $role, Zone $zone';
  }

  @override
  String get settingsThemeLabel => 'Theme';

  @override
  String get settingsLanguageLabel => 'Language';

  @override
  String get settingsEloVisibilityLabel => 'Elo visibility';

  @override
  String statsPlayerSubtitle(String position, int matches, int winRate) {
    return '$position · $matches matches · $winRate% win rate';
  }

  @override
  String turmaNoteGuestConfirmed(String guestName) {
    return '$guestName confirmed for scrimmage';
  }

  @override
  String turmaNoteGuestEnteredWaiting(String guestName) {
    return 'List full: $guestName joined the waitlist';
  }

  @override
  String turmaErrorLoading(String error) {
    return 'Error: $error';
  }

  @override
  String homeErrorLoadingData(String error) {
    return 'Error loading data: $error';
  }

  @override
  String get onboardingHeroAriaLabel => 'Volleyball court illustration';

  @override
  String scoutPlayerGeneric(String number) {
    return 'Player $number';
  }

  @override
  String get scoutQualityPoint => 'point/perf.';

  @override
  String get scoutQualityGood => 'good';

  @override
  String get scoutQualityRegular => 'regular';

  @override
  String get scoutQualityBad => 'poor';

  @override
  String get scoutQualityError => 'error';

  @override
  String scoutQualityAria(String label) {
    return 'Record $label';
  }

  @override
  String get gameHubKicker => 'GAME';

  @override
  String get gameHubMarkScore => 'Keep score';

  @override
  String get gameHubContinue => 'Continue';

  @override
  String get gameHubManageMatch => 'Manage match';

  @override
  String get gameHubQueue => 'Queue';

  @override
  String get gameHubRotation => 'Rotation';

  @override
  String get gameHubActiveMatch => 'Match in progress';

  @override
  String get gameHubQuickLinksTitle => 'QUICK ACTIONS';

  @override
  String get drawStartActiveMatchError =>
      'There is already a match in progress';

  @override
  String get matchPresetOfficial6x6 => 'Official 6x6';

  @override
  String get matchPresetPelada25 => 'Casual 25';

  @override
  String get matchPresetPelada21 => 'Casual 21';

  @override
  String get matchPresetPelada15 => 'Casual 15';

  @override
  String get matchPresetQuarteto4x4 => 'Quartet 4x4';

  @override
  String get matchPresetDupla2x2 => 'Doubles 2x2';

  @override
  String matchPresetSummary(int sets, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      sets,
      locale: localeName,
      other: '$sets sets · $points pts',
      one: '1 set · $points pts',
    );
    return '$_temp0';
  }

  @override
  String get drawNIncomplete => 'incomplete';

  @override
  String drawNSpread(String diff) {
    return 'Difference between complete teams: $diff';
  }

  @override
  String get drawNPlayersPerSide => 'PER SIDE';

  @override
  String get shareAttendance => 'Share attendance';

  @override
  String get shareTeams => 'Share teams';

  @override
  String get queueSessionEmptyTitle => 'No active session';

  @override
  String get queueSessionEmptyMessage =>
      'Draw teams to start the session and track the queue in real time.';

  @override
  String get queueSessionDrawTeams => 'Draw teams';

  @override
  String get queueSessionOpenScoreboard => 'Open scoreboard';

  @override
  String get queueSessionStartNextMatch => 'Start next match';

  @override
  String get queueSessionEnd => 'End session';

  @override
  String get queueSessionEndConfirmTitle => 'End session?';

  @override
  String get queueSessionEndConfirmMessage =>
      'The active session will be ended and the queue will be reset.';

  @override
  String get queueSessionEndConfirmAction => 'End';

  @override
  String get queueSessionCancel => 'Cancel';

  @override
  String gameHubNextMatch(String teamA, String teamB) {
    return 'Next match: $teamA × $teamB';
  }

  @override
  String get gameHubNextStart => 'Start next match';

  @override
  String get shareQueue => 'Share queue';

  @override
  String teamColorName(String color) {
    String _temp0 = intl.Intl.selectLogic(color, {
      'orange': 'Orange',
      'blue': 'Blue',
      'green': 'Green',
      'purple': 'Purple',
      'yellow': 'Yellow',
      'other': 'Red',
    });
    return '$_temp0';
  }

  @override
  String get homeV2Title => 'Game on';

  @override
  String get homeV2RulesTooltip => 'Volleyball rules';

  @override
  String get homeV2MenuTooltip => 'Menu and shortcuts';

  @override
  String homeV2NextPeladaKicker(String format) {
    return 'NEXT PICKUP · $format';
  }

  @override
  String get homeV2CountdownRemaining => 'LEFT';

  @override
  String get homeV2CountdownNow => 'NOW';

  @override
  String homeV2ConfirmedCount(int count, int capacity) {
    return '$count/$capacity confirmed';
  }

  @override
  String get homeV2BtnConfirmPresence => 'Confirm attendance';

  @override
  String get homeV2BtnPresenceConfirmed => 'Attendance confirmed ✓';

  @override
  String get homeV2BtnDraw => 'Draw';

  @override
  String get homeV2HegemonyKicker => 'HEGEMONY ALERT';

  @override
  String homeV2HegemonyTitle(String team, int streak) {
    return '$team won $streak in a row';
  }

  @override
  String get homeV2HegemonySubtitle => '1 swap brings the next match to 50/50';

  @override
  String get homeV2MetricElo => 'YOUR ELO';

  @override
  String get homeV2MetricAttack => 'ATTACK';

  @override
  String get homeV2MetricWorkouts => 'WORKOUTS';

  @override
  String get homeV2MetricNoData => '—';

  @override
  String get homeV2LastMatchKicker => 'LAST MATCH';

  @override
  String homeV2LastMatchMvp(String name, int points) {
    String _temp0 = intl.Intl.pluralLogic(
      points,
      locale: localeName,
      other: '$points points',
      one: '1 point',
    );
    return 'MVP · $name · $_temp0';
  }

  @override
  String homeV2LastMatchWithDate(String date) {
    return 'LAST MATCH · $date';
  }

  @override
  String turmaV2StatusOpensOn(String day) {
    return 'opens $day';
  }

  @override
  String queueV2KickerWithGroup(
    String groupName,
    int teamCount,
    int playersPerSide,
  ) {
    return '$groupName · $teamCount TEAMS OF $playersPerSide';
  }

  @override
  String queueV2KickerNoGroup(int teamCount, int playersPerSide) {
    return 'SCRIMMAGE · $teamCount TEAMS OF $playersPerSide';
  }

  @override
  String get queueV2RuleOneWinRest => '1 CONSECUTIVE WIN → RESTS';

  @override
  String queueV2RuleNWinsRest(int n) {
    return '$n CONSECUTIVE WINS → RESTS';
  }

  @override
  String queueV2RuleGameToPoints(int points) {
    return 'GAME TO $points';
  }

  @override
  String queueV2RuleSetsToPoints(int sets, int points) {
    return '$sets SETS TO $points';
  }

  @override
  String get queueV2WaitingEmpty => 'No teams waiting in the queue';

  @override
  String get queueV2EmptyHistory => 'No finished matches in this session';

  @override
  String queueV2MatchLogNConsecutive(String winner, String loser, int n) {
    return '$winner beat $loser ($n in a row)';
  }

  @override
  String playerRosterButton(int count) {
    return 'Roster ($count)';
  }

  @override
  String get playerRosterTitle => 'Squad roster';

  @override
  String get playerRosterSearchHint => 'Search by name or nickname...';

  @override
  String get playerFilterAll => 'All';

  @override
  String get playerFilterMembers => 'Members';

  @override
  String get playerFilterGuests => 'Guests';

  @override
  String get playerAddToggle => '+ New athlete';

  @override
  String get playerAddNameHint => 'Athlete name';

  @override
  String get playerAddSubmit => 'Add';

  @override
  String get playerDeleteButton => 'Delete';

  @override
  String get playerDeleteConfirm => 'Confirm delete';

  @override
  String get playerRosterEmpty => 'No athletes found.';

  @override
  String get statsSelectPlayerLabel => 'Athlete';

  @override
  String get drillEditorExportPng => 'Export PNG';

  @override
  String get drillEditorExportSuccess => 'PNG image ready to share';

  @override
  String get settingsCourtSounds => 'Court sounds & haptics';

  @override
  String get statsSeasonBanner => 'Season · ranking and achievements';

  @override
  String seasonKicker(int year) {
    final intl.NumberFormat yearNumberFormat = intl.NumberFormat.decimalPattern(
      localeName,
    );
    final String yearString = yearNumberFormat.format(year);

    return 'SEASON $yearString';
  }

  @override
  String get seasonTitle => 'Ranking';

  @override
  String get seasonBack => 'Back';

  @override
  String get seasonTabGroupLabel => 'Season sections';

  @override
  String get seasonTabRanking => 'Ranking';

  @override
  String get seasonTabAchievements => 'Achievements';

  @override
  String get seasonEmptyTitle => 'No games this season';

  @override
  String get seasonEmptyMessage =>
      'Finish a match with a score to unlock the ranking and achievements.';

  @override
  String get seasonEmptyAction => 'Keep score';

  @override
  String seasonRowRecord(int wins, int games, int rate) {
    return '${wins}W · ${games}G · $rate%';
  }

  @override
  String seasonRowMvps(int count) {
    return '$count× MVP';
  }

  @override
  String get seasonEloLabel => 'ELO';

  @override
  String get seasonSelectPlayerLabel => 'Show achievements of';

  @override
  String seasonUnlockedCount(int unlocked, int total) {
    return '$unlocked of $total unlocked';
  }

  @override
  String seasonAchievementProgress(int progress, int target) {
    return '$progress/$target';
  }

  @override
  String seasonAchievementTitle(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'first_game': 'Debut',
      'mvp': 'MVP',
      'streak': 'On fire',
      'ace': 'Ace master',
      'wall': 'The wall',
      'golden_libero': 'Golden libero',
      'dream_duo': 'Dream duo',
      'attendance': 'Always there',
      'other': 'Achievement',
    });
    return '$_temp0';
  }

  @override
  String seasonAchievementGoal(String id) {
    String _temp0 = intl.Intl.selectLogic(id, {
      'first_game': 'Play your first match',
      'mvp': 'Be a match MVP',
      'streak': 'Win 3 matches in a row',
      'ace': 'Score 5 aces',
      'wall': 'Score 5 block points',
      'golden_libero': '20 perfect passes or digs',
      'dream_duo': 'Win 5 times with the same partner',
      'attendance': 'Confirm 10 pickup games',
      'other': '—',
    });
    return '$_temp0';
  }

  @override
  String get notificationsGroupEarlier => 'EARLIER';

  @override
  String notifListOpenedTitle(String date) {
    return 'List for $date is open';
  }

  @override
  String notifListOpenedBody(String turma) {
    return '$turma · confirm your spot in the Group tab.';
  }

  @override
  String notifGameReminderTitle(String time) {
    return 'Game today at $time';
  }

  @override
  String notifGameReminderBody(String turma) {
    return '$turma · see you on court!';
  }

  @override
  String notifWaitlistPromotedTitle(String name) {
    return '$name is off the waitlist';
  }

  @override
  String notifWaitlistPromotedBody(String date) {
    return 'Spot confirmed for $date.';
  }

  @override
  String notifMatchFinishedTitle(String home, String score, String away) {
    return '$home $score $away';
  }

  @override
  String get notifMatchFinishedBody => 'Match over · Elo updated.';

  @override
  String notifMatchFinishedMvp(String name) {
    return 'Match over · MVP: $name.';
  }

  @override
  String get confrontosTeamsEmpty => 'No team matchups recorded yet.';

  @override
  String get confrontosPlayersEmpty =>
      'No matches with identified players yet.';

  @override
  String get confrontosNoPartnersYet => 'No partner games recorded yet.';

  @override
  String get confrontosNoRivalsYet => 'No rival games recorded yet.';

  @override
  String get drawLessPlayers => 'Fewer players';

  @override
  String get drawMorePlayers => 'More players';

  @override
  String get drawApply => 'Apply';

  @override
  String get statsKpiWins => 'WINS';

  @override
  String get demoSectionTitle => 'Demo data';

  @override
  String get demoSectionSubtitle =>
      'Populates group, players, matches, scout, and queue to test every screen.';

  @override
  String get demoLoadEmptyButton => 'Load demo data';

  @override
  String get demoLoadButton => 'Load demo data';

  @override
  String get demoClearButton => 'Clear data';

  @override
  String get demoLoadedMessage => 'Demo data loaded!';

  @override
  String get demoClearedMessage => 'Data cleared!';

  @override
  String get demoClearDialogTitle => 'Clear data';

  @override
  String get demoClearDialogBody =>
      'Remove group, players, matches, queue, and notifications?';

  @override
  String get demoClearDialogConfirm => 'Clear';

  @override
  String get queueRecordResult => 'Record result';

  @override
  String get queueChallengerBadge => 'Challenger';

  @override
  String queueStreakBadge(int streak, String label) {
    return '${streak}W · $label';
  }
}
