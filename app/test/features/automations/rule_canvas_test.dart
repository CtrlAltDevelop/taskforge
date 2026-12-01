import 'dart:ui' show Tristate;

import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:taskforge/core/ui/app_theme.dart';
import 'package:taskforge/core/ui/tf/tf_button.dart';
import 'package:taskforge/core/ui/tf_icons.dart';
import 'package:taskforge/features/automations/presentation/rule_canvas.dart';

const _nodes = [
  CanvasNode(
    id: 'when',
    kind: CanvasNodeKind.trigger,
    badge: 'When',
    title: 'A status changes',
    icon: TfIcons.active,
  ),
  CanvasNode(
    id: 'if',
    kind: CanvasNodeKind.condition,
    badge: 'If',
    title: 'Condition',
    subtitle: 'priority = high',
    icon: TfIcons.filter,
  ),
  CanvasNode(
    id: 'then-0',
    kind: CanvasNodeKind.action,
    badge: 'Then',
    title: 'Add a comment',
    subtitle: 'Closed {key}',
    icon: TfIcons.send,
    movable: true,
  ),
  CanvasNode(
    id: 'then-1',
    kind: CanvasNodeKind.action,
    badge: 'And then',
    title: 'Notify people',
    icon: TfIcons.bell,
    movable: true,
  ),
];

Widget _host({
  String selected = 'when',
  ValueChanged<String>? onSelect,
  String? addLabel = 'Add action',
  VoidCallback? onAdd,
  void Function(String from, String to)? onReorder,
  TextDirection dir = TextDirection.ltr,
  double width = 1000,
}) => MaterialApp(
  theme: buildAppTheme(brightness: Brightness.light),
  home: Directionality(
    textDirection: dir,
    child: Scaffold(
      body: SizedBox(
        width: width,
        height: 320,
        child: RuleCanvas(
          nodes: _nodes,
          selectedId: selected,
          onSelect: onSelect ?? (_) {},
          addLabel: addLabel,
          onAdd: onAdd,
          onReorder: onReorder,
        ),
      ),
    ),
  ),
);

Finder _key(String k) => find.byKey(Key(k));

void main() {
  testWidgets('draws one node per step with its title and summary', (
    tester,
  ) async {
    await tester.pumpWidget(_host());

    expect(_key('node-when'), findsOneWidget);
    expect(_key('node-if'), findsOneWidget);
    expect(_key('node-then-0'), findsOneWidget);
    expect(find.text('A status changes'), findsOneWidget);
    expect(find.text('priority = high'), findsOneWidget);
    expect(find.text('Closed {key}'), findsOneWidget);
  });

  testWidgets('tapping a node selects it', (tester) async {
    final picked = <String>[];
    await tester.pumpWidget(_host(onSelect: picked.add));

    await tester.tap(_key('node-if'));
    await tester.pump();

    expect(picked, ['if']);
  });

  testWidgets('only the selected node reports itself as selected', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_host(selected: 'if'));

    SemanticsData data(String k) =>
        tester.getSemantics(_key(k)).getSemanticsData();
    expect(data('node-if').flagsCollection.isSelected, Tristate.isTrue);
    expect(data('node-if').flagsCollection.isButton, isTrue);
    expect(data('node-when').flagsCollection.isSelected, Tristate.isFalse);
    handle.dispose();
  });

  testWidgets('the add node adds an action and can be disabled', (
    tester,
  ) async {
    var added = 0;
    await tester.pumpWidget(_host(onAdd: () => added++));
    await tester.pump();
    await tester.tap(_key('add-action'));
    expect(added, 1);

    await tester.pumpWidget(_host(addLabel: 'Limit reached'));
    await tester.pump();
    expect(tester.widget<TfButton>(_key('add-action')).onPressed, isNull);
  });

  testWidgets('dragging an action onto another asks to reorder them', (
    tester,
  ) async {
    final moves = <(String, String)>[];
    await tester.pumpWidget(_host(onReorder: (a, b) => moves.add((a, b))));
    await tester.pump();

    final from = tester.getCenter(_key('node-then-1'));
    final to = tester.getCenter(_key('node-then-0'));
    await tester.timedDrag(
      _key('node-then-1'),
      to - from,
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();

    expect(moves, [('then-1', 'then-0')]);
  });

  testWidgets('the trigger and condition cannot be dragged', (tester) async {
    final moves = <(String, String)>[];
    await tester.pumpWidget(_host(onReorder: (a, b) => moves.add((a, b))));
    await tester.pump();

    final from = tester.getCenter(_key('node-if'));
    final to = tester.getCenter(_key('node-then-0'));
    await tester.timedDrag(
      _key('node-if'),
      to - from,
      const Duration(milliseconds: 400),
    );
    await tester.pumpAndSettle();

    expect(moves, isEmpty);
  });

  testWidgets('a read-only canvas has no add node', (tester) async {
    await tester.pumpWidget(_host(addLabel: null));

    expect(_key('add-action'), findsNothing);
  });

  testWidgets('lays out in right-to-left without errors', (tester) async {
    await tester.pumpWidget(_host(dir: TextDirection.rtl));

    final when = tester.getCenter(_key('node-when')).dx;
    final then = tester.getCenter(_key('node-then-0')).dx;
    expect(when, greaterThan(then));
    expect(tester.takeException(), isNull);
  });

  testWidgets('a narrow screen pans instead of overflowing', (tester) async {
    await tester.pumpWidget(_host(width: 360));

    expect(tester.takeException(), isNull);
    expect(find.byType(InteractiveViewer), findsOneWidget);
  });
}
