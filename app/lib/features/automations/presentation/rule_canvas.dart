import 'package:material_ui/material_ui.dart';

import 'package:taskforge/core/ui/tf/tf_button.dart';
import 'package:taskforge/core/ui/tf/tf_interactive.dart';
import 'package:taskforge/core/ui/tf_icons.dart';
import 'package:taskforge/core/ui/theme_extension.dart';
import 'package:taskforge/core/ui/tokens/colors.dart';
import 'package:taskforge/core/ui/tokens/shape.dart';
import 'package:taskforge/core/ui/tokens/spacing.dart';

const double _nodeWidth = 220;
const double _nodeHeight = 88;
const double _wireWidth = 56;
const double _wireStroke = 2;
const double _arrowSize = 6;
const double _selectedBorder = 2;
const double _minZoom = 0.5;
const double _maxZoom = 1.6;
const double _dragOpacity = 0.85;
const double _ghostOpacity = 0.35;

enum CanvasNodeKind { trigger, condition, action }

/// One step of a rule as the canvas draws it. The canvas knows nothing about
/// triggers or actions: the builder hands it ready-made, translated text.
@immutable
class CanvasNode {
  const CanvasNode({
    required this.id,
    required this.kind,
    required this.badge,
    required this.title,
    required this.icon,
    this.subtitle = '',
    this.movable = false,
  });

  /// Stable across edits; the node's key is `node-<id>`.
  final String id;
  final CanvasNodeKind kind;

  /// The small label above the title (When, If, Then).
  final String badge;
  final String title;
  final String subtitle;
  final TfIconData icon;

  /// Can be dragged onto another movable node to change the order.
  final bool movable;
}

/// The rule as a row of connected nodes on a pan and zoom surface, in the
/// manner of a workflow editor. Tapping a node selects it; the builder shows
/// that node's settings beside the canvas. It opens zoomed out just enough to
/// show every node, and zooms out again when a node is added.
class RuleCanvas extends StatefulWidget {
  const RuleCanvas({
    super.key,
    required this.nodes,
    required this.selectedId,
    required this.onSelect,
    this.addLabel,
    this.onAdd,
    this.onReorder,
  });

  final List<CanvasNode> nodes;
  final String selectedId;
  final ValueChanged<String> onSelect;

  /// Text of the trailing add node; null hides it (a read-only rule).
  final String? addLabel;

  /// Null with an [addLabel] shows the add node switched off (limit reached).
  final VoidCallback? onAdd;

  /// A movable node was dropped on another: the ids of the dragged node and
  /// of the one it landed on. Null makes every node stay put.
  final void Function(String from, String to)? onReorder;

  @override
  State<RuleCanvas> createState() => _RuleCanvasState();
}

class _RuleCanvasState extends State<RuleCanvas> {
  final _view = TransformationController();
  double? _fitted;
  var _fittedCount = -1;

  @override
  void dispose() {
    _view.dispose();
    super.dispose();
  }

  int get _steps => widget.nodes.length + (widget.addLabel == null ? 0 : 1);

  /// Zoom that shows every node in [width], never past 100 %.
  double _fitFor(double width) {
    final content =
        _steps * _nodeWidth + (_steps - 1) * _wireWidth + 2 * TfSpace.huge;
    return (width / content).clamp(_minZoom, 1.0);
  }

  /// Zooms to fit and centres the row of nodes up and down.
  void _fit(Size box) {
    final fit = _fitFor(box.width);
    if (fit == _fitted && _steps == _fittedCount) return;
    _fitted = fit;
    _fittedCount = _steps;
    final top = (box.height - (_nodeHeight + 2 * TfSpace.huge) * fit) / 2;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _view.value = Matrix4.diagonal3Values(fit, fit, 1)
        ..setTranslationRaw(0, top < 0 ? 0 : top, 0);
    });
  }

  Widget _node(CanvasNode n) {
    final selected = n.id == widget.selectedId;
    void tap() => widget.onSelect(n.id);
    final reorder = widget.onReorder;
    if (!n.movable || reorder == null) {
      return _NodeCard(node: n, selected: selected, onTap: tap);
    }
    return DragTarget<String>(
      onWillAcceptWithDetails: (d) => d.data != n.id,
      onAcceptWithDetails: (d) => reorder(d.data, n.id),
      builder: (context, over, _) => Draggable<String>(
        data: n.id,
        feedback: Opacity(
          opacity: _dragOpacity,
          child: _NodeCard(node: n, selected: true, onTap: tap),
        ),
        childWhenDragging: Opacity(
          opacity: _ghostOpacity,
          child: _NodeCard(node: n, selected: selected, onTap: tap),
        ),
        child: _NodeCard(
          node: n,
          selected: selected,
          dropTarget: over.isNotEmpty,
          onTap: tap,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = context.tf.colors;
    return ClipRect(
      child: ColoredBox(
        color: c.sunken,
        child: CustomPaint(
          painter: _DotGrid(c.border),
          child: LayoutBuilder(
            builder: (context, box) {
              _fit(box.biggest);
              return InteractiveViewer(
                transformationController: _view,
                constrained: false,
                minScale: _minZoom,
                maxScale: _maxZoom,
                boundaryMargin: const EdgeInsets.all(TfSpace.huge * 4),
                child: Padding(
                  padding: const EdgeInsets.all(TfSpace.huge),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (final (i, n) in widget.nodes.indexed) ...[
                        if (i > 0) const _Wire(),
                        _node(n),
                      ],
                      if (widget.addLabel != null) ...[
                        const _Wire(),
                        SizedBox(
                          width: _nodeWidth,
                          child: TfButton(
                            key: const Key('add-action'),
                            label: widget.addLabel!,
                            icon: TfIcons.plus,
                            onPressed: widget.onAdd,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}

TfTone _tone(TfColors c, CanvasNodeKind kind) => switch (kind) {
  CanvasNodeKind.trigger => c.accentTone,
  CanvasNodeKind.condition => c.info,
  CanvasNodeKind.action => c.success,
};

class _NodeCard extends StatelessWidget {
  const _NodeCard({
    required this.node,
    required this.selected,
    required this.onTap,
    this.dropTarget = false,
  });

  final CanvasNode node;
  final bool selected;

  /// Something is being dragged over this node.
  final bool dropTarget;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tf = context.tf;
    final c = tf.colors;
    final tone = _tone(c, node.kind);
    final label = [
      node.badge,
      node.title,
      if (node.subtitle.isNotEmpty) node.subtitle,
    ].join('\n');
    return SizedBox(
      width: _nodeWidth,
      height: _nodeHeight,
      child: TfInteractive(
        key: Key('node-${node.id}'),
        selected: selected,
        semanticLabel: label,
        onTap: onTap,
        builder: (context, states) {
          final focused = states.contains(WidgetState.focused);
          final marked = selected || focused || dropTarget;
          return Container(
            padding: const EdgeInsets.all(TfSpace.md),
            decoration: BoxDecoration(
              color: states.contains(WidgetState.hovered) ? c.hover : c.surface,
              borderRadius: TfRadius.panel,
              border: Border.all(
                color: focused
                    ? c.focus
                    : (selected || dropTarget ? c.accent : c.border),
                width: marked ? _selectedBorder : tfHairline,
              ),
            ),
            child: Row(
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: tone.bg,
                    borderRadius: TfRadius.control,
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(TfSpace.sm),
                    child: TfIcon(
                      node.icon,
                      size: TfIconSize.control,
                      color: tone.fg,
                    ),
                  ),
                ),
                const SizedBox(width: TfSpace.md),
                Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        node.badge.toUpperCase(),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tf.typography.label.copyWith(
                          color: c.accent,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        node.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: tf.typography.bodyStrong.copyWith(color: c.text),
                      ),
                      if (node.subtitle.isNotEmpty)
                        Text(
                          node.subtitle,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: tf.typography.label.copyWith(
                            color: c.textMuted,
                          ),
                        ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// The line between two nodes, ending in an arrow that follows the reading
/// direction.
class _Wire extends StatelessWidget {
  const _Wire();

  @override
  Widget build(BuildContext context) => CustomPaint(
    size: const Size(_wireWidth, _nodeHeight),
    painter: _WirePainter(
      color: context.tf.colors.borderStrong,
      rtl: Directionality.of(context) == TextDirection.rtl,
    ),
  );
}

class _WirePainter extends CustomPainter {
  const _WirePainter({required this.color, required this.rtl});

  final Color color;
  final bool rtl;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    final from = rtl ? size.width : 0.0;
    final to = rtl ? 0.0 : size.width;
    final dir = rtl ? -1.0 : 1.0;
    final paint = Paint()
      ..color = color
      ..strokeWidth = _wireStroke
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(Offset(from, y), Offset(to - dir * _arrowSize, y), paint);
    final arrow = Path()
      ..moveTo(to, y)
      ..lineTo(to - dir * _arrowSize, y - _arrowSize)
      ..lineTo(to - dir * _arrowSize, y + _arrowSize)
      ..close();
    canvas.drawPath(arrow, paint..style = PaintingStyle.fill);
  }

  @override
  bool shouldRepaint(_WirePainter old) => old.color != color || old.rtl != rtl;
}

/// The faint dots behind the nodes that make the surface read as a canvas.
class _DotGrid extends CustomPainter {
  const _DotGrid(this.color);

  final Color color;

  static const double _gap = 24;
  static const double _dot = 1.2;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = color;
    for (var x = _gap / 2; x < size.width; x += _gap) {
      for (var y = _gap / 2; y < size.height; y += _gap) {
        canvas.drawCircle(Offset(x, y), _dot, paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DotGrid old) => old.color != color;
}
