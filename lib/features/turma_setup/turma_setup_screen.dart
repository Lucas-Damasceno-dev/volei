import 'package:drift/drift.dart' hide isNull, isNotNull, Column;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../app/routes.dart';
import '../../app/theme.dart';
import '../../data/data.dart';
import '../../l10n/l10n.dart';
import '../../ui/widgets.dart';
import '../settings/settings_controller.dart';

/// Tela cheia em 2 passos para configuração inicial de turma e jogadores.
///
/// Passo 1: Dados da turma (nome, local, dia da semana, hora, vagas) -> [TurmaRepository.createTurma]
/// Passo 2: Cadastro de jogadores (nome, apelido, posição, mão) -> [PlayerRepository.createPlayer]
class TurmaSetupScreen extends ConsumerStatefulWidget {
  const TurmaSetupScreen({super.key, this.onDone, this.onBack});

  final VoidCallback? onDone;
  final VoidCallback? onBack;

  @override
  ConsumerState<TurmaSetupScreen> createState() => _TurmaSetupScreenState();
}

class _TurmaSetupScreenState extends ConsumerState<TurmaSetupScreen> {
  int _step = 0;

  // Passo 1: Turma
  final _formKeyTurma = GlobalKey<FormState>();
  final _nomeTurmaController = TextEditingController();
  final _localTurmaController = TextEditingController();
  int _weekday = DateTime.tuesday;
  int _hour = 19;
  int _minute = 0;
  int _capacity = 18;

  // Passo 2: Jogadores
  final _formKeyPlayer = GlobalKey<FormState>();
  final _nomePlayerController = TextEditingController();
  final _apelidoPlayerController = TextEditingController();
  String _posicao = 'middleBlocker';
  String _mao = 'right';
  final Set<String> _createdPlayerIds = {};

  @override
  void initState() {
    super.initState();
    _capacity = ref.read(settingsProvider).spotsPerDate;
  }

  @override
  void dispose() {
    _nomeTurmaController.dispose();
    _localTurmaController.dispose();
    _nomePlayerController.dispose();
    _apelidoPlayerController.dispose();
    super.dispose();
  }

  void _handleBack() {
    if (_step > 0) {
      setState(() => _step = 0);
    } else {
      if (widget.onBack != null) {
        widget.onBack!();
      } else if (context.canPop()) {
        context.pop();
      } else {
        context.go(AppRoutes.home);
      }
    }
  }

  Future<void> _submitTurma() async {
    if (!_formKeyTurma.currentState!.validate()) return;

    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final repo = ref.read(turmaRepositoryProvider);

    await repo.createTurma(
      TurmasCompanion.insert(
        id: id,
        nome: _nomeTurmaController.text.trim(),
        local: _localTurmaController.text.trim().isEmpty
            ? const Value.absent()
            : Value(_localTurmaController.text.trim()),
        weekday: _weekday,
        hour: _hour,
        minute: Value(_minute),
        capacity: Value(_capacity),
        openHoursBefore: Value(ref.read(settingsProvider).listOpensBeforeHours),
      ),
    );

    if (!mounted) return;
    setState(() {
      _step = 1;
    });
  }

  Future<void> _addPlayer() async {
    if (!_formKeyPlayer.currentState!.validate()) return;

    final pId = DateTime.now().microsecondsSinceEpoch.toString();
    final playerRepo = ref.read(playerRepositoryProvider);

    await playerRepo.createPlayer(
      PlayersCompanion.insert(
        id: pId,
        nome: _nomePlayerController.text.trim(),
        apelido: _apelidoPlayerController.text.trim().isEmpty
            ? const Value('')
            : Value(_apelidoPlayerController.text.trim()),
        posicao: _posicao,
        mao: _mao,
      ),
    );

    if (!mounted) return;
    setState(() {
      _createdPlayerIds.add(pId);
      _nomePlayerController.clear();
      _apelidoPlayerController.clear();
    });
  }

  Future<void> _removePlayer(String id) async {
    await ref.read(playerRepositoryProvider).deletePlayer(id);
    if (!mounted) return;
    setState(() {
      _createdPlayerIds.remove(id);
    });
  }

  void _finish() {
    if (widget.onDone != null) {
      widget.onDone!();
    } else {
      context.go(AppRoutes.home);
    }
  }

  InputDecoration _inputDecoration(BuildContext context, {String? hintText}) {
    final c = context.colors;
    return InputDecoration(
      hintText: hintText,
      hintStyle: TextStyle(
        fontFamily: displayFont,
        fontWeight: FontWeight.w600,
        color: c.muted,
      ),
      filled: true,
      fillColor: c.surface,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.line, width: c.borderWidth),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: c.teamA,
          width: c.borderWidth == 1 ? 2 : c.borderWidth,
        ),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: c.danger, width: c.borderWidth),
      ),
      focusedErrorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(
          color: c.danger,
          width: c.borderWidth == 1 ? 2 : c.borderWidth,
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required String label,
    required Color backgroundColor,
    required Color textColor,
    VoidCallback? onTap,
    Color? borderColor,
  }) {
    final c = context.colors;
    return SizedBox(
      height: 52,
      child: Material(
        color: backgroundColor,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(
            color: borderColor ?? Colors.transparent,
            width: c.borderWidth,
          ),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              label,
              style: TextStyle(
                color: textColor,
                fontSize: 15,
                fontWeight: FontWeight.w800,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;

    return Scaffold(
      backgroundColor: c.bg,
      body: SafeArea(
        child: Column(
          children: [
            // Barra superior
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.arrow_back),
                    tooltip: 'Voltar',
                    onPressed: _handleBack,
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: c.surface,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: c.line, width: c.borderWidth),
                    ),
                    child: Text(
                      _step == 0 ? '1/2' : '2/2',
                      style: TextStyle(
                        fontFamily: displayFont,
                        fontWeight: FontWeight.w800,
                        color: c.teamA,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: _step == 0
                    ? _buildStep1Turma(context, l10n)
                    : _buildStep2Jogadores(context, l10n),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStep1Turma(BuildContext context, AppLocalizations l10n) {
    final c = context.colors;
    final theme = Theme.of(context);

    final locale = Localizations.localeOf(context).toString();
    final now = DateTime.now();
    final weekdays = List.generate(7, (i) {
      final wd = i + 1;
      final diff = (wd - now.weekday) % 7;
      final date = now.add(Duration(days: diff));
      final label = DateFormat('E', locale).format(date);
      final capLabel = label.isNotEmpty
          ? '${label[0].toUpperCase()}${label.substring(1)}'
          : label;
      return (wd, capLabel);
    });

    return Form(
      key: _formKeyTurma,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(l10n.turmaSetupStep1Kicker),
          const SizedBox(height: 4),
          Text(
            l10n.turmaSetupStep1Title.toUpperCase(),
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: 20),

          // Nome da turma
          SectionLabel(l10n.turmaSetupNomeLabel),
          const SizedBox(height: 6),
          TextFormField(
            controller: _nomeTurmaController,
            decoration: _inputDecoration(
              context,
              hintText: l10n.turmaSetupNomeHint,
            ),
            validator: (value) => (value == null || value.trim().isEmpty)
                ? l10n.turmaSetupNomeError
                : null,
          ),
          const SizedBox(height: 16),

          // Local
          SectionLabel(l10n.turmaSetupLocalLabel),
          const SizedBox(height: 6),
          TextFormField(
            controller: _localTurmaController,
            decoration: _inputDecoration(
              context,
              hintText: l10n.turmaSetupLocalHint,
            ),
          ),
          const SizedBox(height: 16),

          // Dia da semana
          SectionLabel(l10n.turmaSetupWeekdayLabel),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (day, label) in weekdays) ...[
                  GestureDetector(
                    onTap: () => setState(() => _weekday = day),
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: _weekday == day ? c.text : c.surface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: _weekday == day ? c.text : c.line,
                          width: c.borderWidth,
                        ),
                      ),
                      child: Text(
                        label,
                        style: TextStyle(
                          fontFamily: displayFont,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                          color: _weekday == day ? c.bg : c.text,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 16),

          // Horário e Vagas em linha
          Row(
            children: [
              // Horário
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(l10n.turmaSetupHourLabel),
                    const SizedBox(height: 6),
                    GestureDetector(
                      onTap: () async {
                        final picked = await showTimePicker(
                          context: context,
                          initialTime: TimeOfDay(hour: _hour, minute: _minute),
                        );
                        if (picked != null) {
                          setState(() {
                            _hour = picked.hour;
                            _minute = picked.minute;
                          });
                        }
                      },
                      child: Container(
                        height: 52,
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                        alignment: Alignment.centerLeft,
                        decoration: BoxDecoration(
                          color: c.surface,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            color: c.line,
                            width: c.borderWidth,
                          ),
                        ),
                        child: Row(
                          children: [
                            Icon(Icons.access_time, size: 20, color: c.muted),
                            const SizedBox(width: 8),
                            Text(
                              '${_hour.toString().padLeft(2, '0')}:${_minute.toString().padLeft(2, '0')}',
                              style: TextStyle(
                                fontFamily: displayFont,
                                fontWeight: FontWeight.w700,
                                fontSize: 16,
                                color: c.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              // Vagas
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SectionLabel(l10n.turmaSetupCapacityLabel),
                    const SizedBox(height: 6),
                    Container(
                      height: 52,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      decoration: BoxDecoration(
                        color: c.surface,
                        borderRadius: BorderRadius.circular(14),
                        border: Border.all(color: c.line, width: c.borderWidth),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: _capacity > 6
                                ? () => setState(() => _capacity--)
                                : null,
                          ),
                          Text(
                            '$_capacity',
                            style: TextStyle(
                              fontFamily: displayFont,
                              fontWeight: FontWeight.w800,
                              fontSize: 16,
                              color: c.text,
                            ),
                          ),
                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () => setState(() => _capacity++),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),

          // Botão Avançar
          _buildActionButton(
            label: l10n.turmaSetupBtnAdvance,
            backgroundColor: c.teamA,
            textColor: Colors.black,
            onTap: _submitTurma,
          ),
        ],
      ),
    );
  }

  Widget _buildStep2Jogadores(BuildContext context, AppLocalizations l10n) {
    final c = context.colors;
    final theme = Theme.of(context);
    final playersAsync = ref.watch(playersProvider);

    final positionOptions = [
      ('middleBlocker', l10n.turmaSetupPosMiddle),
      ('setter', l10n.turmaSetupPosSetter),
      ('outsideHitter', l10n.turmaSetupPosOutside),
      ('opposite', l10n.turmaSetupPosOpposite),
      ('libero', l10n.turmaSetupPosLibero),
      ('any', l10n.turmaSetupPosAny),
    ];

    final handOptions = [
      ('right', l10n.turmaSetupHandRight),
      ('left', l10n.turmaSetupHandLeft),
    ];

    return Form(
      key: _formKeyPlayer,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SectionLabel(l10n.turmaSetupStep2Kicker),
          const SizedBox(height: 4),
          Text(
            l10n.turmaSetupStep2Title.toUpperCase(),
            style: theme.textTheme.displaySmall,
          ),
          const SizedBox(height: 16),

          // Card de formulário de novo jogador
          VCard(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SectionLabel(l10n.turmaSetupPlayerNomeLabel),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _nomePlayerController,
                  decoration: _inputDecoration(
                    context,
                    hintText: l10n.turmaSetupPlayerNomeHint,
                  ),
                  validator: (value) => (value == null || value.trim().isEmpty)
                      ? l10n.turmaSetupPlayerNomeError
                      : null,
                ),
                const SizedBox(height: 12),

                SectionLabel(l10n.turmaSetupPlayerApelidoLabel),
                const SizedBox(height: 6),
                TextFormField(
                  controller: _apelidoPlayerController,
                  decoration: _inputDecoration(
                    context,
                    hintText: l10n.turmaSetupPlayerApelidoHint,
                  ),
                ),
                const SizedBox(height: 12),

                SectionLabel(l10n.turmaSetupPlayerPosLabel),
                const SizedBox(height: 6),
                DropdownButtonFormField<String>(
                  initialValue: _posicao,
                  decoration: _inputDecoration(context),
                  dropdownColor: c.surface,
                  items: [
                    for (final (value, label) in positionOptions)
                      DropdownMenuItem(
                        value: value,
                        child: Text(
                          label,
                          style: TextStyle(
                            fontFamily: displayFont,
                            color: c.text,
                          ),
                        ),
                      ),
                  ],
                  onChanged: (v) {
                    if (v != null) setState(() => _posicao = v);
                  },
                ),
                const SizedBox(height: 12),

                SectionLabel(l10n.turmaSetupPlayerHandLabel),
                const SizedBox(height: 6),
                VSegmented<String>(
                  options: handOptions,
                  value: _mao,
                  onChanged: (v) => setState(() => _mao = v),
                ),
                const SizedBox(height: 16),

                _buildActionButton(
                  label: l10n.turmaSetupBtnAddPlayer,
                  backgroundColor: c.text,
                  textColor: c.bg,
                  onTap: _addPlayer,
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),

          // Lista de jogadores já cadastrados
          playersAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (err, _) => Padding(
              padding: const EdgeInsets.all(8),
              child: Text('Erro: $err', style: TextStyle(color: c.danger)),
            ),
            data: (allPlayers) {
              final addedPlayers = allPlayers
                  .where((p) => _createdPlayerIds.contains(p.id))
                  .toList();

              return Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SectionLabel(
                    l10n.turmaSetupAddedPlayersLabel(addedPlayers.length),
                  ),
                  const SizedBox(height: 8),
                  if (addedPlayers.isEmpty)
                    Padding(
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      child: Text(
                        l10n.turmaSetupNoPlayersYet,
                        style: TextStyle(color: c.muted, fontSize: 14),
                      ),
                    )
                  else
                    for (final player in addedPlayers) ...[
                      Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: VCard(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 10,
                          ),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      player.apelido.isNotEmpty
                                          ? '${player.nome} (${player.apelido})'
                                          : player.nome,
                                      style: TextStyle(
                                        fontFamily: displayFont,
                                        fontWeight: FontWeight.w700,
                                        fontSize: 16,
                                        color: c.text,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${_positionLabel(player.posicao, l10n)} · ${_handLabel(player.mao, l10n)}',
                                      style: TextStyle(
                                        fontSize: 13,
                                        color: c.muted,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                icon: Icon(
                                  Icons.delete_outline,
                                  color: c.danger,
                                ),
                                tooltip: l10n.turmaSetupBtnRemove,
                                onPressed: () => _removePlayer(player.id),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                ],
              );
            },
          ),
          const SizedBox(height: 24),

          // Botão CONCLUIR
          _buildActionButton(
            label: l10n.turmaSetupBtnFinish,
            backgroundColor: c.teamA,
            textColor: Colors.black,
            onTap: _finish,
          ),
        ],
      ),
    );
  }

  String _positionLabel(String pos, AppLocalizations l10n) => switch (pos) {
    'setter' => l10n.turmaSetupPosSetter,
    'outsideHitter' => l10n.turmaSetupPosOutside,
    'opposite' => l10n.turmaSetupPosOpposite,
    'middleBlocker' => l10n.turmaSetupPosMiddle,
    'libero' => l10n.turmaSetupPosLibero,
    _ => l10n.turmaSetupPosAny,
  };

  String _handLabel(String mao, AppLocalizations l10n) => switch (mao) {
    'left' => l10n.turmaSetupHandLeft,
    _ => l10n.turmaSetupHandRight,
  };
}
