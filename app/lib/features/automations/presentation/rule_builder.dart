import 'package:taskforge/core/ui/tf/tf_panel.dart';
import 'package:taskforge/core/ui/tf/tf_button.dart';
import 'package:taskforge/core/ui/tokens/shape.dart';
import 'package:taskforge/core/ui/tf_icons.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:taskforge/core/i18n/l10n_context.dart';
import 'package:taskforge/l10n/gen/app_localizations.dart';
import 'package:taskforge/features/automations/application/automations_providers.dart';
import 'package:taskforge/features/automations/domain/automations.dart';
import 'package:taskforge/features/automations/presentation/action_cards.dart';
import 'package:taskforge/features/automations/presentation/condition_editor.dart';
import 'package:taskforge/features/automations/presentation/rule_canvas.dart';
import 'package:taskforge/core/ui/tokens/spacing.dart';

/// Below this width the settings panel goes under the canvas, not beside it.
const _sideBySideFrom = 900.0;
const _inspectorWidth = 400.0;
const _canvasHeightStacked = 220.0;
const _dialogMaxWidth = 1200.0;
const _dialogHeightShare = 0.9;

/// Opens the builder; returns true when a rule was saved.
Future<bool?> showRuleBuilder(
  BuildContext context, {
  required String projectId,
  Automation? rule,
  bool readOnly = false,
}) {
  final narrow = MediaQuery.sizeOf(context).width < 600;
  return showDialog<bool>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: narrow ? EdgeInsets.zero : const EdgeInsets.all(TfSpace.xl),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: _dialogMaxWidth,
          maxHeight: MediaQuery.sizeOf(context).height * _dialogHeightShare,
        ),
        child: RuleBuilder(
          projectId: projectId,
          rule: rule,
          readOnly: readOnly,
        ),
      ),
    ),
  );
}

/// The rule as a canvas of connected When, If, Then nodes; the settings of
/// the node you pick sit beside it.
class RuleBuilder extends ConsumerStatefulWidget {
  const RuleBuilder({
    super.key,
    required this.projectId,
    this.rule,
    this.readOnly = false,
  });

  final String projectId;
  final Automation? rule;
  final bool readOnly;

  @override
  ConsumerState<RuleBuilder> createState() => _RuleBuilderState();
}

const _whenId = 'when';
const _ifId = 'if';
String _thenId(int i) => 'then-$i';

class _RuleBuilderState extends ConsumerState<RuleBuilder> {
  late final _name = TextEditingController();
  final _conditionEditor = GlobalKey<ConditionEditorState>();
  var _condition = '';
  var _trigger = const Trigger();
  var _actions = <RuleAction>[];
  var _ids = <int>[];
  var _next = 0;
  var _generation = 0;
  Automation? _rule;
  String? _error;
  var _conflict = false;
  var _busy = false;
  var _selected = _whenId;

  bool get _ro => widget.readOnly;

  @override
  void initState() {
    super.initState();
    _load(widget.rule);
  }

  void _load(Automation? rule) {
    _rule = rule;
    final d = rule?.toDraft() ?? const RuleDraft();
    _name.text = d.name;
    _condition = d.condition;
    _conditionEditor.currentState?.setText(d.condition);
    _trigger = d.trigger;
    _actions = [...d.actions];
    _ids = [for (final _ in _actions) _next++];
    _selected = _whenId;
    _generation++;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  RuleDraft get _draft => RuleDraft(
    name: _name.text,
    trigger: _trigger,
    condition: _condition,
    actions: _actions,
  );

  void _setAction(int index, RuleAction a) => setState(
    () =>
        _actions = [for (final (i, x) in _actions.indexed) i == index ? a : x],
  );

  void _removeAction(int index) => setState(() {
    _actions = [..._actions]..removeAt(index);
    _ids = [..._ids]..removeAt(index);
    _selected = _whenId;
  });

  void _addAction() => setState(() {
    _actions = [..._actions, const RuleAction()];
    _ids = [..._ids, _next++];
    _selected = _thenId(_actions.length - 1);
  });

  void _move(int index, int by) => _moveTo(index, index + by);

  void _moveTo(int from, int to) {
    if (from == to || [from, to].any((i) => i < 0 || i >= _actions.length)) {
      return;
    }
    setState(() {
      final a = [..._actions];
      final i = [..._ids];
      a.insert(to, a.removeAt(from));
      i.insert(to, i.removeAt(from));
      _actions = a;
      _ids = i;
      _selected = _thenId(to);
    });
  }

  /// A node dragged on the canvas: only actions move, by their `then-N` ids.
  void _reorder(String fromId, String toId) {
    int? at(String id) => id.startsWith('then-')
        ? int.tryParse(id.substring('then-'.length))
        : null;
    final from = at(fromId);
    final to = at(toId);
    if (from != null && to != null) _moveTo(from, to);
  }

  Future<void> _save() async {
    final problem = draftProblem(_draft);
    if (problem != null) {
      setState(() => _error = problem);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
      _conflict = false;
    });
    if (!await (_conditionEditor.currentState?.check() ?? Future.value(true))) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = context.l10n.grpGConditionProblem;
      });
      return;
    }
    final actions = ref.read(automationActionsProvider);
    try {
      final rule = _rule;
      if (rule == null) {
        await actions.create(widget.projectId, _draft);
      } else {
        await actions.save(rule, _draft);
      }
      if (mounted) Navigator.of(context).pop(true);
    } on AutomationException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = automationErrorMessage(e, context.l10n);
        _conflict = e.failure == AutomationFailure.conflict;
      });
    }
  }

  /// Replaces the form with the server's version of the rule.
  Future<void> _reload() async {
    final id = _rule?.id;
    final list = await ref.read(automationsProvider(widget.projectId).future);
    if (!mounted) return;
    final fresh = list.where((r) => r.id == id).firstOrNull;
    setState(() {
      if (fresh == null) {
        _error = context.l10n.grpGRuleGone;
        _conflict = false;
      } else {
        _load(fresh);
        _error = null;
        _conflict = false;
      }
    });
  }

  List<CanvasNode> _nodes(AppLocalizations l) => [
    CanvasNode(
      id: _whenId,
      kind: CanvasNodeKind.trigger,
      badge: l.grpGWhen,
      title: _trigger.type.labelIn(l),
      subtitle: _trigger.toStatus.isNotEmpty
          ? _trigger.toStatus
          : _trigger.field,
      icon: TfIcons.active,
    ),
    CanvasNode(
      id: _ifId,
      kind: CanvasNodeKind.condition,
      badge: l.grpGIfOptional,
      title: _condition.isEmpty ? l.grpGNone : _condition,
      icon: TfIcons.filter,
    ),
    for (final (i, a) in _actions.indexed)
      CanvasNode(
        id: _thenId(i),
        kind: CanvasNodeKind.action,
        badge: i == 0 ? l.grpGThen : l.grpGAndThen,
        title: a.type.labelIn(l),
        subtitle: a.text.isNotEmpty ? a.text : a.url,
        icon: TfIcons.send,
        movable: true,
      ),
  ];

  Widget _canvas(AppLocalizations l) {
    final full = _actions.length >= maxActionsPerRule;
    return RuleCanvas(
      nodes: _nodes(l),
      selectedId: _selected,
      onSelect: (id) => setState(() => _selected = id),
      addLabel: _ro
          ? null
          : (full ? l.grpGActionLimit(maxActionsPerRule) : l.grpGAddAction),
      onAdd: full ? null : _addAction,
      onReorder: _ro ? null : _reorder,
    );
  }

  /// The settings of the picked node. The condition editor stays built (just
  /// hidden) so it can still check its text when the rule is saved.
  Widget _inspector(AppLocalizations l, Lookups lookups) {
    final thenIndex = _selected.startsWith('then-')
        ? int.tryParse(_selected.substring('then-'.length))
        : null;
    return SingleChildScrollView(
      padding: const EdgeInsets.all(TfSpace.lg),
      child: Column(
        key: ValueKey(_generation),
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_selected == _whenId)
            _Section(
              keyName: 'when',
              label: l.grpGWhen,
              child: TriggerEditor(
                trigger: _trigger,
                lookups: lookups,
                enabled: !_ro,
                onChanged: (t) => setState(() => _trigger = t),
              ),
            ),
          Offstage(
            offstage: _selected != _ifId,
            child: _Section(
              keyName: 'if',
              label: l.grpGIfOptional,
              child: ConditionEditor(
                key: _conditionEditor,
                projectId: widget.projectId,
                initial: _condition,
                readOnly: _ro,
                onChanged: (t) => setState(() => _condition = t),
              ),
            ),
          ),
          if (thenIndex != null && thenIndex < _actions.length)
            _Section(
              key: ValueKey('card-${_ids[thenIndex]}'),
              keyName: _thenId(thenIndex),
              label: thenIndex == 0 ? l.grpGThen : l.grpGAndThen,
              trailing: _ro
                  ? null
                  : _CardTools(
                      index: thenIndex,
                      count: _actions.length,
                      onMove: (by) => _move(thenIndex, by),
                      onRemove: () => _removeAction(thenIndex),
                    ),
              child: ActionEditor(
                action: _actions[thenIndex],
                lookups: lookups,
                enabled: !_ro,
                onChanged: (x) => _setAction(thenIndex, x),
              ),
            ),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(top: TfSpace.md),
              child: Text(
                _error!,
                key: const Key('rule-error'),
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (_conflict)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TfButton(
                key: const Key('rule-reload'),
                label: l.grpGLoadLatest,
                variant: TfButtonVariant.ghost,
                onPressed: _reload,
              ),
            ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final lookups = ref.watch(lookupsProvider(widget.projectId));
    final theme = Theme.of(context);
    final title = _ro
        ? l.grpGRule
        : (_rule == null ? l.grpGNewAutomation : l.grpGEditAutomation);
    final sideBySide = MediaQuery.sizeOf(context).width >= _sideBySideFrom;
    final inspector = _inspector(l, lookups);
    return Column(
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(
            20,
            TfSpace.lg,
            TfSpace.sm,
            TfSpace.sm,
          ),
          child: Row(
            children: [
              Text(title, style: theme.textTheme.titleLarge),
              const SizedBox(width: TfSpace.lg),
              Expanded(
                child: TextField(
                  key: const Key('rule-name'),
                  controller: _name,
                  readOnly: _ro,
                  maxLength: maxAutomationName,
                  decoration: InputDecoration(
                    labelText: l.grpGName,
                    counterText: '',
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              TfIconButton(
                key: const Key('rule-close'),
                icon: TfIcons.close,
                tooltip: l.grpGClose,
                onPressed: () => Navigator.of(context).pop(false),
              ),
            ],
          ),
        ),
        if (_rule?.wasSwitchedOffByServer ?? false)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: TfSpace.lg),
            child: DisabledBanner(reason: _rule!.disabledReason),
          ),
        Expanded(
          child: sideBySide
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(child: _canvas(l)),
                    SizedBox(width: _inspectorWidth, child: inspector),
                  ],
                )
              : Column(
                  children: [
                    SizedBox(height: _canvasHeightStacked, child: _canvas(l)),
                    Expanded(child: inspector),
                  ],
                ),
        ),
        if (!_ro)
          Padding(
            padding: const EdgeInsetsDirectional.fromSTEB(
              TfSpace.lg,
              TfSpace.md,
              TfSpace.lg,
              TfSpace.md,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TfButton(
                  label: l.grpGCancel,
                  variant: TfButtonVariant.ghost,
                  onPressed: _busy
                      ? null
                      : () => Navigator.of(context).pop(false),
                ),
                const SizedBox(width: TfSpace.sm),
                TfButton(
                  key: const Key('rule-save'),
                  label: _rule == null ? l.grpGCreate : l.grpGSave,
                  variant: TfButtonVariant.primary,
                  onPressed: _busy ? null : _save,
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({
    super.key,
    required this.keyName,
    required this.label,
    required this.child,
    this.trailing,
  });

  final String keyName;
  final String label;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: TfSpace.md),
      child: TfPanel(
        key: Key('card-$keyName'),
        padding: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(TfSpace.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      label.toUpperCase(),
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                  ?trailing,
                ],
              ),
              const SizedBox(height: TfSpace.sm),
              child,
            ],
          ),
        ),
      ),
    );
  }
}

class _CardTools extends StatelessWidget {
  const _CardTools({
    required this.index,
    required this.count,
    required this.onMove,
    required this.onRemove,
  });

  final int index;
  final int count;
  final void Function(int by) onMove;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      TfIconButton(
        key: Key('action-up-$index'),
        icon: TfIcons.arrowUp,
        tooltip: context.l10n.grpGMoveUp,
        onPressed: index == 0 ? null : () => onMove(-1),
      ),
      TfIconButton(
        key: Key('action-down-$index'),
        icon: TfIcons.arrowDown,
        tooltip: context.l10n.grpGMoveDown,
        onPressed: index >= count - 1 ? null : () => onMove(1),
      ),
      TfIconButton(
        key: Key('action-remove-$index'),
        icon: TfIcons.trash,
        tooltip: context.l10n.grpGRemoveAction,
        onPressed: onRemove,
      ),
    ],
  );
}

/// Why the server switched a rule off, and how to fix it.
class DisabledBanner extends StatelessWidget {
  const DisabledBanner({super.key, required this.reason});

  final String reason;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      key: const Key('disabled-banner'),
      margin: const EdgeInsets.only(bottom: TfSpace.md),
      padding: const EdgeInsets.all(TfSpace.md),
      decoration: BoxDecoration(
        color: scheme.errorContainer,
        borderRadius: TfRadius.panel,
      ),
      child: Text(
        context.l10n.grpGSwitchedOff(reason),
        style: TextStyle(color: scheme.onErrorContainer),
      ),
    );
  }
}
