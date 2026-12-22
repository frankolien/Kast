import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:kast_ui_kit/src/tokens/kast_colors.dart';
import 'package:kast_ui_kit/src/tokens/kast_space.dart';

class KastCodeField extends StatefulWidget {
  const KastCodeField({
    required this.onCompleted,
    super.key,
    this.length = 6,
    this.hasError = false,
    this.enabled = true,
    this.controller,
  });

  final int length;
  final ValueChanged<String> onCompleted;
  final bool hasError;
  final bool enabled;
  final TextEditingController? controller;

  @override
  State<KastCodeField> createState() => _KastCodeFieldState();
}

class _KastCodeFieldState extends State<KastCodeField> {
  late final TextEditingController _controller = widget.controller ?? TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
  }

  void _onChanged() {
    setState(() {});
    if (_controller.text.length == widget.length) widget.onCompleted(_controller.text);
  }

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    if (widget.controller == null) _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.kastColors;
    final text = _controller.text;
    final style = Theme.of(context).textTheme.headlineSmall;

    return GestureDetector(
      onTap: _focus.requestFocus,
      child: Stack(
        children: [
          Opacity(
            opacity: 0,
            child: TextField(
              key: const Key('kast-code-input'),
              controller: _controller,
              focusNode: _focus,
              autofocus: true,
              showCursor: false,
              enabled: widget.enabled,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(widget.length),
              ],
            ),
          ),
          Row(
            spacing: KastSpace.sm,
            children: [
              for (var i = 0; i < widget.length; i++)
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 150),
                    height: 60,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: colors.tile,
                      borderRadius: BorderRadius.circular(KastRadius.tile),
                      border: Border.all(
                        color: widget.hasError
                            ? colors.danger
                            : i == text.length && _focus.hasFocus
                            ? Theme.of(context).colorScheme.onSurface
                            : Colors.transparent,
                      ),
                    ),
                    child: Text(i < text.length ? text[i] : '', style: style),
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
