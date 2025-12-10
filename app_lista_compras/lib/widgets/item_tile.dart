import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/item.dart';

final _fmt = NumberFormat.currency(locale: 'es_HN', symbol: 'L ');
const _kAnim = Duration(milliseconds: 220);

class ItemTile extends StatelessWidget {
  final Item item;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onDelete;
  final String highlight;
  final void Function(int nuevaCantidad) onCantidad;

  const ItemTile({
    super.key,
    required this.item,
    required this.onToggle,
    required this.onDelete,
    required this.onCantidad,
    this.highlight = '',
  });
  Color _accentFor(ColorScheme scheme, String id, Brightness b) {
    final builtIn = <Color>[
      scheme.primaryContainer,
      scheme.secondaryContainer,
      scheme.tertiaryContainer,
    ];

    // Pasteles adicionales (se verán bien en claro/oscuro)
    final extra = <Color>[
      Colors.deepPurple,
      Colors.pink,
      Colors.indigo,
      Colors.teal,
      Colors.deepOrange,
      Colors.green,
      Colors.blue,
      Colors.cyan,
      Colors.amber,
      Colors.redAccent,
      Colors.lightGreen,
      Colors.blueGrey,
    ].map((c) => c.withOpacity(b == Brightness.dark ? 0.3 : 0.5)).toList();

    final palette = [...builtIn, ...extra]; // 12 colores
    return palette[id.hashCode.abs() % palette.length];
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSel = item.comprado;
    final accent = _accentFor(scheme, item.id, Theme.of(context).brightness);

    // Estados animados
    final bg = isSel ? accent.withOpacity(0.9) : scheme.surface;
    final border =
        isSel ? scheme.primary.withOpacity(.55) : scheme.outlineVariant;
    final shadow = isSel
        ? [
            BoxShadow(
              blurRadius: 16,
              offset: const Offset(0, 6),
              color: scheme.primary.withOpacity(0.18),
            )
          ]
        : <BoxShadow>[];

    Widget titleWidget() {
      final q = highlight.trim().toLowerCase();
      final baseStyle = isSel
          ? DefaultTextStyle.of(context).style.copyWith(
              fontWeight: FontWeight.w600, color: scheme.onPrimaryContainer)
          : DefaultTextStyle.of(context).style;
      final name = item.nombre;
      if (q.isEmpty) return Text(name, style: baseStyle);
      final lower = name.toLowerCase();
      final i = lower.indexOf(q);
      if (i < 0) return Text(name, style: baseStyle);
      final before = name.substring(0, i);
      final match = name.substring(i, i + q.length);
      final after = name.substring(i + q.length);
      return RichText(
        text: TextSpan(
          style: baseStyle,
          children: [
            TextSpan(text: before),
            TextSpan(
              text: match,
              style: baseStyle.copyWith(
                fontWeight: FontWeight.w700,
                color: isSel ? scheme.onPrimaryContainer : scheme.primary,
              ),
            ),
            TextSpan(text: after),
          ],
        ),
      );
    }

    //final totalLinea = item.precio * item.cantidad;

    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => onDelete(),
      background: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [scheme.surface, scheme.errorContainer],
            stops: const [0.2, 1.0],
          ),
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Icon(Icons.delete_outline, color: scheme.onErrorContainer),
      ),
      child: AnimatedScale(
        scale: isSel ? 1.03 : 1.0,
        duration: _kAnim,
        curve: Curves.easeOutBack,
        child: AnimatedContainer(
          duration: _kAnim,
          curve: Curves.easeOutCubic,
          margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
          padding: const EdgeInsets.symmetric(horizontal: 4),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: border),
            boxShadow: shadow,
          ),
          child: ListTile(
            leading: Checkbox(
              value: item.comprado,
              onChanged: onToggle,
            ),
            title: AnimatedDefaultTextStyle(
              duration: _kAnim,
              curve: Curves.easeOut,
              style: DefaultTextStyle.of(context).style.copyWith(
                    decoration: isSel
                        ? TextDecoration.lineThrough
                        : TextDecoration.none,
                    color: isSel ? scheme.onPrimaryContainer : null,
                  ),
              child: titleWidget(),
            ),
            subtitle: AnimatedOpacity(
              duration: _kAnim,
              opacity: 1,
              child: item.precio > 0
                  ? Text(
                      'Precio:L ${_fmt.format(item.precio)}',
                      style: TextStyle(
                        color: isSel
                            ? scheme.onPrimaryContainer.withOpacity(.9)
                            : null,
                      ),
                    )
                  : null,
            ),
            trailing: IconTheme(
              data: IconThemeData(
                color:
                    isSel ? scheme.onPrimaryContainer : scheme.onSurfaceVariant,
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    tooltip: 'Menos',
                    onPressed: () =>
                        onCantidad((item.cantidad - 1).clamp(1, 999)),
                    icon: const Icon(Icons.remove),
                  ),
                  AnimatedSwitcher(
                    duration: _kAnim,
                    transitionBuilder: (c, a) =>
                        ScaleTransition(scale: a, child: c),
                    child: Text(
                      '${item.cantidad}',
                      key: ValueKey(item.cantidad),
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Más',
                    onPressed: () =>
                        onCantidad((item.cantidad + 1).clamp(1, 999)),
                    icon: const Icon(Icons.add),
                  ),
                ],
              ),
            ),
            onTap: () => onToggle(!item.comprado),
          ),
        ),
      ),
    );
  }
}
