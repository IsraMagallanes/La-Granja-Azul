import 'dart:async';

import 'package:flutter/material.dart';

import '../l10n/l10n.dart';

/// Buscador con retardo (por defecto 300 ms): avisa con [onChanged] cuando la
/// persona deja de escribir. Se inicia con [initialText] para conservar la
/// búsqueda al volver a la pantalla.
class SearchBarField extends StatefulWidget {
  const SearchBarField({
    super.key,
    required this.onChanged,
    required this.hint,
    this.initialText = '',
    this.debounce = const Duration(milliseconds: 300),
  });

  final ValueChanged<String> onChanged;
  final String hint;
  final String initialText;
  final Duration debounce;

  @override
  State<SearchBarField> createState() => _SearchBarFieldState();
}

class _SearchBarFieldState extends State<SearchBarField> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  void _typed(String value) {
    _timer?.cancel();
    _timer = Timer(widget.debounce, () => widget.onChanged(value));
    setState(() {});
  }

  void _clear() {
    _timer?.cancel();
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) => TextField(
    controller: _controller,
    onChanged: _typed,
    textInputAction: TextInputAction.search,
    decoration: InputDecoration(
      hintText: widget.hint,
      prefixIcon: const Icon(Icons.search),
      suffixIcon: _controller.text.isEmpty
          ? null
          : IconButton(
              tooltip: context.l10n.pagingLimpiarBusqueda,
              icon: const Icon(Icons.close),
              onPressed: _clear,
            ),
    ),
  );
}
