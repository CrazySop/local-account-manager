import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../l10n/language.dart';
import 'editing_activity.dart';

/// The text controller is the draft, even when no suggestion matches.
class EditableChoiceField extends StatefulWidget {
  const EditableChoiceField({
    super.key,
    required this.label,
    required this.controller,
    required this.options,
    this.helper,
    this.validator,
    this.onPicked,
    this.onEdited,
  });

  final String label;
  final TextEditingController controller;
  final List<String> options;
  final String? helper;
  final FormFieldValidator<String>? validator;
  final ValueChanged<String>? onPicked;
  final VoidCallback? onEdited;

  @override
  State<EditableChoiceField> createState() => _EditableChoiceFieldState();
}

class _EditableChoiceFieldState extends State<EditableChoiceField> {
  final _focus = FocusNode();
  final _firstOption = FocusNode();
  final _menu = MenuController();
  String _filter = '';

  void _open(String query) {
    setState(() => _filter = query.trim().toLowerCase());
    if (!_menu.isOpen) _menu.open();
  }

  KeyEventResult _menuKeys(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent || !widget.controller.value.composing.isCollapsed) return KeyEventResult.ignored;
    if (event.logicalKey == LogicalKeyboardKey.escape && _menu.isOpen) {
      _menu.close();
      return KeyEventResult.handled;
    }
    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      if (_menu.isOpen) {
        _firstOption.requestFocus();
      } else {
        _open('');
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted && _menu.isOpen) _firstOption.requestFocus();
        });
      }
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _focus.dispose();
    _firstOption.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, box) {
        final matches = [
          for (final label in widget.options)
            if (label.toLowerCase().contains(_filter)) label,
        ];
        return MenuAnchor(
          controller: _menu,
          style: MenuStyle(
            minimumSize: WidgetStatePropertyAll(Size(box.maxWidth, 0)),
            maximumSize: WidgetStatePropertyAll(Size(box.maxWidth, 264)),
          ),
          menuChildren: [
            for (final label in matches)
              MenuItemButton(
                focusNode: label == matches.first ? _firstOption : null,
                requestFocusOnHover: false,
                onPressed: () {
                  widget.controller.value = TextEditingValue(
                    text: label,
                    selection: TextSelection.collapsed(offset: label.length),
                  );
                  widget.onEdited?.call();
                  widget.onPicked?.call(label);
                },
                child: Text(label),
              ),
            MenuItemButton(
              focusNode: matches.isEmpty ? _firstOption : null,
              requestFocusOnHover: false,
              leadingIcon: const Icon(Icons.edit_outlined, size: 16),
              onPressed: () {
                _focus.requestFocus();
                if (_filter.isEmpty) {
                  widget.controller.selection = TextSelection(
                    baseOffset: 0,
                    extentOffset: widget.controller.text.length,
                  );
                }
              },
              child: Text(context.l10n.otherManual),
            ),
          ],
          child: Focus(
            canRequestFocus: false,
            onKeyEvent: _menuKeys,
            child: TextFormField(
              controller: widget.controller,
              focusNode: _focus,
              onTap: () => _open(''),
              onChanged: (value) {
                EditingActivity.report(context);
                widget.onEdited?.call();
                _open(value);
              },
              onFieldSubmitted: (_) => _menu.close(),
              validator: widget.validator,
              decoration: InputDecoration(
                labelText: widget.label,
                hintText: context.l10n.chooseOrType,
                helperText: widget.helper,
                helperMaxLines: 2,
                suffixIcon: IconButton(
                  tooltip: context.l10n.chooseField(widget.label.replaceAll(' *', '')),
                  icon: const Icon(Icons.arrow_drop_down),
                  onPressed: () => _menu.isOpen ? _menu.close() : _open(''),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
