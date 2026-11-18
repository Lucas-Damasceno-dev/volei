import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/theme.dart';
import '../../data/database/app_database.dart';
import '../../data/session.dart';
import '../../l10n/l10n.dart';
import 'player_controller.dart';
import 'player_state.dart';

enum _RosterFilter { all, members, guests }

/// Bottom sheet para listar, buscar, cadastrar e excluir atletas da turma.
class PlayerRosterSheet extends ConsumerStatefulWidget {
  const PlayerRosterSheet({super.key, this.initialAddOpen = false});

  final bool initialAddOpen;

  @override
  ConsumerState<PlayerRosterSheet> createState() => _PlayerRosterSheetState();
}

class _PlayerRosterSheetState extends ConsumerState<PlayerRosterSheet> {
  final TextEditingController _searchController = TextEditingController();
  final TextEditingController _newNameController = TextEditingController();
  _RosterFilter _filter = _RosterFilter.all;
  late bool _adding;
  bool _newIsGuest = false;
  String? _confirmingDeleteId;

  @override
  void initState() {
    super.initState();
    _adding = widget.initialAddOpen;
  }

  @override
  void dispose() {
    _searchController.dispose();
    _newNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final l10n = context.l10n;
    final players = ref.watch(playersProvider).value ?? const <PlayerEntry>[];
    final activeId = ref.watch(playerControllerProvider).id;
    final query = _searchController.text.trim().toLowerCase();

    final filtered = players.where((p) {
      if (_filter == _RosterFilter.members && p.convidado) return false;
      if (_filter == _RosterFilter.guests && !p.convidado) return false;
      if (query.isEmpty) return true;
      return p.nome.toLowerCase().contains(query) ||
          p.apelido.toLowerCase().contains(query);
    }).toList();

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: c.bg,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        ),
        padding: EdgeInsets.fromLTRB(
          16,
          14,
          16,
          16 + MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.72,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.playerRosterTitle.toUpperCase(),
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(
                            fontFamily: displayFont,
                            fontWeight: FontWeight.w800,
                            color: c.text,
                          ),
                    ),
                  ),
                  SizedBox(
                    height: 44,
                    child: FilledButton(
                      key: const Key('player_roster_add_toggle'),
                      onPressed: () => setState(() => _adding = !_adding),
                      style: FilledButton.styleFrom(
                        backgroundColor: c.teamA,
                        foregroundColor: c.onTeam,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: Text(
                        l10n.playerAddToggle,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ),
                ],
              ),
              if (_adding) ...[
                const SizedBox(height: 10),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: c.surface,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: c.line, width: c.borderWidth),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TextField(
                        key: const Key('player_roster_add_name'),
                        controller: _newNameController,
                        style: TextStyle(color: c.text),
                        decoration: InputDecoration(
                          hintText: l10n.playerAddNameHint,
                          hintStyle: TextStyle(color: c.muted),
                          filled: true,
                          fillColor: c.surface2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(10),
                            borderSide: BorderSide.none,
                          ),
                          isDense: true,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          ChoiceChip(
                            key: const Key('player_roster_add_guest'),
                            label: Text(l10n.playerFilterGuests),
                            selected: _newIsGuest,
                            onSelected: (val) =>
                                setState(() => _newIsGuest = val),
                          ),
                          const Spacer(),
                          SizedBox(
                            height: 44,
                            child: FilledButton(
                              key: const Key('player_roster_add_submit'),
                              onPressed: () async {
                                final text = _newNameController.text.trim();
                                if (text.isEmpty) return;
                                await ref
                                    .read(playerControllerProvider.notifier)
                                    .createNewPlayer(
                                      name: text,
                                      isGuest: _newIsGuest,
                                    );
                                _newNameController.clear();
                                if (mounted) {
                                  setState(() {
                                    _adding = false;
                                    _newIsGuest = false;
                                  });
                                }
                              },
                              style: FilledButton.styleFrom(
                                backgroundColor: c.success,
                                foregroundColor: c.bg,
                              ),
                              child: Text(
                                l10n.playerAddSubmit,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 10),
              TextField(
                key: const Key('player_roster_search'),
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                style: TextStyle(color: c.text),
                decoration: InputDecoration(
                  prefixIcon: Icon(Icons.search, color: c.muted),
                  hintText: l10n.playerRosterSearchHint,
                  hintStyle: TextStyle(color: c.muted),
                  filled: true,
                  fillColor: c.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.line, width: c.borderWidth),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide(color: c.line, width: c.borderWidth),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _FilterChip(
                      label: l10n.playerFilterAll,
                      selected: _filter == _RosterFilter.all,
                      onTap: () => setState(() => _filter = _RosterFilter.all),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: l10n.playerFilterMembers,
                      selected: _filter == _RosterFilter.members,
                      onTap: () =>
                          setState(() => _filter = _RosterFilter.members),
                    ),
                    const SizedBox(width: 8),
                    _FilterChip(
                      label: l10n.playerFilterGuests,
                      selected: _filter == _RosterFilter.guests,
                      onTap: () =>
                          setState(() => _filter = _RosterFilter.guests),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filtered.isEmpty
                    ? Center(
                        child: Text(
                          l10n.playerRosterEmpty,
                          style: TextStyle(color: c.muted, fontSize: 13),
                        ),
                      )
                    : ListView.separated(
                        itemCount: filtered.length,
                        separatorBuilder: (_, _) => const SizedBox(height: 8),
                        itemBuilder: (context, index) {
                          final p = filtered[index];
                          final display = p.apelido.isNotEmpty
                              ? p.apelido
                              : p.nome;
                          final initials = PlayerState.fromEntry(p).initials;
                          final isSelected = p.id == activeId;
                          final isConfirming = _confirmingDeleteId == p.id;

                          return Material(
                            color: isSelected
                                ? c.teamA.withValues(alpha: 0.14)
                                : c.surface,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                              side: BorderSide(
                                color: isSelected ? c.teamA : c.line,
                                width: c.borderWidth,
                              ),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: InkWell(
                              onTap: () {
                                ref
                                    .read(activePlayerIdProvider.notifier)
                                    .set(p.id);
                                Navigator.of(context).pop();
                              },
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 10,
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      width: 40,
                                      height: 40,
                                      decoration: BoxDecoration(
                                        color: c.teamA,
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      alignment: Alignment.center,
                                      child: Text(
                                        initials,
                                        style: TextStyle(
                                          fontFamily: displayFont,
                                          fontWeight: FontWeight.w800,
                                          fontSize: 16,
                                          color: c.onTeam,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 10),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            display,
                                            maxLines: 1,
                                            overflow: TextOverflow.ellipsis,
                                            style: TextStyle(
                                              fontSize: 15,
                                              fontWeight: FontWeight.w700,
                                              color: c.text,
                                            ),
                                          ),
                                          Text(
                                            'Elo ${p.elo.round()} · ${p.jogos} j',
                                            style: TextStyle(
                                              fontSize: 12,
                                              color: c.muted,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                    if (isConfirming)
                                      SizedBox(
                                        height: 44,
                                        child: FilledButton(
                                          key: Key(
                                            'player_delete_confirm_${p.id}',
                                          ),
                                          onPressed: () async {
                                            await ref
                                                .read(
                                                  playerControllerProvider
                                                      .notifier,
                                                )
                                                .deletePlayerById(p.id);
                                            if (mounted) {
                                              setState(
                                                () =>
                                                    _confirmingDeleteId = null,
                                              );
                                            }
                                          },
                                          style: FilledButton.styleFrom(
                                            backgroundColor: c.danger,
                                            foregroundColor: c.onTeam,
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 10,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.playerDeleteConfirm,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              fontWeight: FontWeight.w800,
                                            ),
                                          ),
                                        ),
                                      )
                                    else
                                      SizedBox(
                                        width: 44,
                                        height: 44,
                                        child: IconButton(
                                          key: Key('player_delete_${p.id}'),
                                          tooltip: l10n.playerDeleteButton,
                                          onPressed: () => setState(
                                            () => _confirmingDeleteId = p.id,
                                          ),
                                          icon: Icon(
                                            Icons.delete_outline_rounded,
                                            color: c.muted,
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        constraints: const BoxConstraints(minHeight: 40),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: selected ? c.teamA : c.surface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(
            color: selected ? c.teamA : c.line,
            width: c.borderWidth,
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w700,
            color: selected ? c.onTeam : c.text,
          ),
        ),
      ),
    );
  }
}
