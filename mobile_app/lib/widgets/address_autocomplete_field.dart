import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../core/brand.dart';
import '../core/i18n.dart';
import '../services/taxi_api_service.dart';

class AddressAutocompleteField extends StatefulWidget {
  const AddressAutocompleteField({
    super.key,
    required this.controller,
    required this.api,
    required this.palette,
    required this.lang,
    required this.label,
    required this.hint,
    required this.prefixIcon,
    this.validator,
    this.onSuggestionSelected,
    this.onChanged,
  });

  final TextEditingController controller;
  final TaxiApiService api;
  final BrandPalette palette;
  final AppLang lang;
  final String label;
  final String hint;
  final IconData prefixIcon;
  final FormFieldValidator<String>? validator;
  final ValueChanged<AddressSuggestion>? onSuggestionSelected;
  final ValueChanged<String>? onChanged;

  @override
  State<AddressAutocompleteField> createState() =>
      _AddressAutocompleteFieldState();
}

class _AddressAutocompleteFieldState extends State<AddressAutocompleteField> {
  Timer? _debounce;
  List<AddressSuggestion> _suggestions = [];
  bool _loading = false;
  bool _suppressNext = false;

  @override
  void dispose() {
    _debounce?.cancel();
    super.dispose();
  }

  void _onTextChanged(String value) {
    widget.onChanged?.call(value);
    if (_suppressNext) {
      _suppressNext = false;
      return;
    }
    _debounce?.cancel();
    if (value.trim().length < 3) {
      if (_suggestions.isNotEmpty || _loading) {
        setState(() {
          _suggestions = [];
          _loading = false;
        });
      }
      return;
    }

    _debounce = Timer(const Duration(milliseconds: 380), () async {
      if (!mounted) return;
      setState(() => _loading = true);
      final results =
          await widget.api.searchAddresses(value, lang: widget.lang);
      if (!mounted) return;
      setState(() {
        _suggestions = results;
        _loading = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: widget.controller,
          validator: widget.validator,
          onChanged: _onTextChanged,
          style: TextStyle(color: p.textPrimary, fontSize: 14.5),
          decoration: InputDecoration(
            labelText: widget.label,
            hintText: widget.hint,
            prefixIcon: Icon(widget.prefixIcon, size: 19, color: p.primary),
            suffixIcon: _loading
                ? Padding(
                    padding: const EdgeInsets.all(13),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: p.primary,
                      ),
                    ),
                  )
                : widget.controller.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.close_rounded,
                            size: 17, color: p.textMuted),
                        onPressed: () {
                          widget.controller.clear();
                          widget.onChanged?.call('');
                          setState(() => _suggestions = []);
                        },
                      )
                    : null,
          ),
        ),
        if (_suggestions.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: p.border),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: p.isDark ? 0.45 : 0.10),
                  blurRadius: 14,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Column(
              children: _suggestions.map((s) {
                return InkWell(
                  onTap: () {
                    _suppressNext = true;
                    widget.controller.text = s.street;
                    widget.onSuggestionSelected?.call(s);
                    setState(() => _suggestions = []);
                    FocusScope.of(context).unfocus();
                  },
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    child: Row(
                      children: [
                        Icon(Icons.location_on_outlined,
                            size: 16, color: p.primary),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            s.displayLabel,
                            style: TextStyle(
                              fontSize: 13,
                              color: p.textPrimary,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
      ],
    );
  }
}
