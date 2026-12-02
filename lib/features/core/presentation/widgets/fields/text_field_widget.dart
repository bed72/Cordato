import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:cupertino_ui/cupertino_ui.dart';

import 'package:cordato/features/core/presentation/widgets/icons/icon_widget.dart';
import 'package:cordato/features/core/presentation/extensions/context_extension.dart';
import 'package:cordato/features/core/presentation/widgets/buttons/icon_button_widget.dart';
import 'package:cordato/features/core/presentation/widgets/fields/colored_text_selection_controls.dart';

class const TextFieldWidget({
  super.key,
  required final String hint,
  required final String label,
  final String? failure,
  final String? initialValue,
  final FocusNode? focusNode,
  final IconData? trailingIcon,
  final TextInputType? keyboardType,
  final TextInputAction? inputAction,
  final Iterable<String>? autofillHints,
  final VoidCallback? onTrailingIconTap,
  final ValueChanged<String>? onChanged,
  final TextEditingController? controller,
  final ValueChanged<String>? onSubmitted,
  final VoidCallback? onEditingComplete,
  final ValueChanged<bool>? onFocusChanged,
  final List<TextInputFormatter>? inputFormatters,
  final int maxLines = 1,
  final bool enabled = true,
  final bool readOnly = false,
  final bool absorbing = false,
  final bool autofocus = false,
  final bool obscureText = false,
  final bool hideTrailingIconWhenEmpty = false,
  final TextCapitalization textCapitalization = .none,
}) extends StatefulWidget {
  @override
  State<TextFieldWidget> createState() => _TextFieldWidgetState();
}

class _TextFieldWidgetState extends State<TextFieldWidget> {
  late FocusNode _focus;
  late TextEditingController _controller;

  bool _hasText = false;
  bool _isFocused = false;
  bool get _isFailure => widget.failure != null;

  Color _color() {
    final colors = context.colors;
    if (!widget.enabled) {
      return colors.onSurfaceVariant.withValues(alpha: .82);
    }
    if (_isFailure) return colors.error;
    if (_isFocused) return colors.primary;

    return colors.onSurfaceVariant;
  }

  @override
  void initState() {
    super.initState();
    _focus = widget.focusNode ?? FocusNode();
    _controller =
        widget.controller ??
        TextEditingController(text: widget.initialValue ?? '');

    _focus.addListener(_onFocusChange);
    _isFocused = _focus.hasFocus;

    _hasText = _controller.text.isNotEmpty;
    _controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(TextFieldWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.focusNode != widget.focusNode) {
      _focus.removeListener(_onFocusChange);
      if (oldWidget.focusNode == null) _focus.dispose();
      _focus = widget.focusNode ?? FocusNode();
      _focus.addListener(_onFocusChange);
      _isFocused = _focus.hasFocus;
    }
    if (oldWidget.controller != widget.controller) {
      final value = _controller.value;
      _controller.removeListener(_onControllerChanged);
      if (oldWidget.controller == null) _controller.dispose();

      _controller = widget.controller ?? TextEditingController.fromValue(value);
      _controller.addListener(_onControllerChanged);
      _hasText = _controller.text.isNotEmpty;
    }
    if (widget.controller == null &&
        oldWidget.controller == null &&
        widget.initialValue != oldWidget.initialValue &&
        _controller.text != (widget.initialValue ?? '')) {
      _controller.text = widget.initialValue ?? '';
    }
  }

  @override
  void dispose() {
    _focus.removeListener(_onFocusChange);
    if (widget.focusNode == null) _focus.dispose();

    _controller.removeListener(_onControllerChanged);
    if (widget.controller == null) _controller.dispose();

    super.dispose();
  }

  void _onFocusChange() {
    setState(() => _isFocused = _focus.hasFocus);
    widget.onFocusChanged?.call(_focus.hasFocus);
  }

  void _onControllerChanged() {
    setState(() => _hasText = _controller.text.isNotEmpty);
  }

  void _onChanged(String value) {
    widget.onChanged?.call(value);
  }

  @override
  Widget build(BuildContext context) {
    final color = _color();
    final suffixIcon = switch (widget.trailingIcon) {
      final icon? when !widget.hideTrailingIconWhenEmpty || _hasText =>
        IconButtonWidget(
          iconColor: color,
          withoutBackground: true,
          icon: icon,
          onPress: widget.enabled && !widget.absorbing
              ? widget.onTrailingIconTap
              : null,
          backgroundColor: Colors.transparent,
        ),
      _ => null,
    };

    return Column(
      crossAxisAlignment: .start,
      children: [
        _TextFieldLabelWidget(label: widget.label, color: color),
        const SizedBox(height: 4.0),
        AbsorbPointer(
          absorbing: widget.absorbing,
          child: _TextFieldInputWidget(
            configuration: widget,
            focusNode: _focus,
            controller: _controller,
            color: color,
            suffixIcon: suffixIcon,
            onChanged: _onChanged,
          ),
        ),
        if (widget.failure case final failure?) ...[
          const SizedBox(height: 8.0),
          _TextFieldFailureWidget(message: failure, color: color),
        ],
      ],
    );
  }
}

final class const _TextFieldLabelWidget({
  required final String label,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Text(
    label,
    style: context.typography.bodyLarge?.copyWith(
      color: color,
      fontWeight: .w500,
    ),
  );
}

final class const _TextFieldInputWidget({
  required final Color color,
  required final FocusNode focusNode,
  required final TextFieldWidget configuration,
  required final ValueChanged<String> onChanged,
  required final TextEditingController controller,
  required final Widget? suffixIcon,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) => TextSelectionTheme(
    data: TextSelectionTheme.of(context).copyWith(
      cursorColor: color,
      selectionHandleColor: color,
      selectionColor: color.withValues(alpha: .4),
    ),
    child: SizedBox(
      height: 56.0,
      child: TextField(
        focusNode: focusNode,
        cursorHeight: 16.0,
        cursorColor: color,
        autocorrect: false,
        onChanged: onChanged,
        controller: controller,
        enableSuggestions: false,
        textAlignVertical: .center,
        enabled: configuration.enabled,
        readOnly: configuration.readOnly,
        autofocus: configuration.autofocus,
        obscureText: configuration.obscureText,
        onSubmitted: configuration.onSubmitted,
        keyboardType: configuration.keyboardType,
        autofillHints: configuration.autofillHints,
        textInputAction: configuration.inputAction,
        spellCheckConfiguration: const .disabled(),
        inputFormatters: configuration.inputFormatters,
        onEditingComplete: configuration.onEditingComplete,
        textCapitalization: configuration.textCapitalization,
        maxLines: configuration.obscureText ? 1 : configuration.maxLines,
        style: context.typography.bodyMedium?.copyWith(
          color: color,
          height: 1.0,
        ),
        selectionControls: ColoredTextSelectionControls(
          color: color,
          delegate: context.platform == .iOS
              ? cupertinoTextSelectionHandleControls
              : materialTextSelectionHandleControls,
        ),
        decoration: InputDecoration(
          hintMaxLines: 1,
          suffixIcon: suffixIcon,
          hintText: configuration.hint,
          constraints: const .tightFor(height: 56.0),
          errorBorder: _outlinedBorder(context, context.colors.error),
          border: _outlinedBorder(context, context.colors.onSurfaceVariant),
          contentPadding: const .symmetric(horizontal: 8.0, vertical: 20.0),
          focusedErrorBorder: _outlinedBorder(context, context.colors.error),
          focusedBorder: _outlinedBorder(
            context,
            configuration.failure != null
                ? context.colors.error
                : context.colors.primary,
          ),
          hintStyle: context.typography.bodyMedium?.copyWith(
            height: 1.0,
            color: color.withValues(alpha: .82),
          ),
          disabledBorder: _outlinedBorder(
            context,
            context.colors.onSurfaceVariant.withValues(alpha: .4),
          ),
          enabledBorder: _outlinedBorder(
            context,
            configuration.failure != null
                ? context.colors.error
                : context.colors.onSurfaceVariant,
          ),
        ),
      ),
    ),
  );

  OutlineInputBorder _outlinedBorder(BuildContext context, Color color) =>
      OutlineInputBorder(
        borderSide: BorderSide(color: color),
        borderRadius: context.radius.cornerRadius100,
      );
}

final class const _TextFieldFailureWidget({
  required final String message,
  required final Color color,
}) extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final failureColor = color.withValues(alpha: .82);

    return Row(
      spacing: 6.0,
      children: [
        IconWidget(icon: Icons.help_outline, color: failureColor, size: 16.0),
        Expanded(
          child: Text(
            message,
            style: context.typography.bodyMedium?.copyWith(
              height: 1.0,
              color: failureColor,
            ),
          ),
        ),
      ],
    );
  }
}
