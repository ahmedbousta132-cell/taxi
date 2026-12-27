import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/taxi_data.dart';
import '../services/taxi_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/address_autocomplete_field.dart';

class QuoteScreen extends StatefulWidget {
  const QuoteScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<QuoteScreen> createState() => _QuoteScreenState();
}

class _QuoteScreenState extends State<QuoteScreen> {
  final _formKey = GlobalKey<FormState>();

  final _pickupAddrCtrl = TextEditingController();
  final _pickupCityCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  final _flightCtrl = TextEditingController();
  final _paxCtrl = TextEditingController(text: '2');
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _msgCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now().add(const Duration(days: 1));
  TimeOfDay _selectedTime = const TimeOfDay(hour: 9, minute: 0);
  String _rideCategory = TaxiData.quoteCategoriesFr.first;
  String _tripType = 'Aller simple';
  String _vehicle = TaxiData.quoteVehicleOptions.first;
  String _countryCode = '+41';

  bool _submitting = false;
  int _lastPrefillNonce = 0;

  @override
  void initState() {
    super.initState();
    _loadSavedContact();
    _applyPrefillIfNeeded();
    widget.controller.addListener(_applyPrefillIfNeeded);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_applyPrefillIfNeeded);
    _pickupAddrCtrl.dispose();
    _pickupCityCtrl.dispose();
    _destCtrl.dispose();
    _flightCtrl.dispose();
    _paxCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _msgCtrl.dispose();
    super.dispose();
  }

  void _loadSavedContact() {
    final c = widget.controller;
    if (_nameCtrl.text.isEmpty && c.savedName.isNotEmpty) {
      _nameCtrl.text = c.savedName;
    }
    if (_phoneCtrl.text.isEmpty && c.savedPhone.isNotEmpty) {
      _phoneCtrl.text = c.savedPhone;
    }
    if (_emailCtrl.text.isEmpty && c.savedEmail.isNotEmpty) {
      _emailCtrl.text = c.savedEmail;
    }
    if (TaxiData.countryCodes.contains(c.savedCountryCode)) {
      _countryCode = c.savedCountryCode;
    }
  }

  void _applyPrefillIfNeeded() {
    final pre = widget.controller.quotePrefill;
    if (pre == null || pre.nonce == _lastPrefillNonce) return;
    _lastPrefillNonce = pre.nonce;

    setState(() {
      if (pre.pickupCity != null) _pickupCityCtrl.text = pre.pickupCity!;
      if (pre.destination != null) _destCtrl.text = pre.destination!;
      if (pre.vehicle != null &&
          TaxiData.quoteVehicleOptions.contains(pre.vehicle)) {
        _vehicle = pre.vehicle!;
      }
      if (pre.rideCategory != null &&
          TaxiData.quoteCategoriesFr.contains(pre.rideCategory)) {
        _rideCategory = pre.rideCategory!;
      }
      if (pre.notes != null) _msgCtrl.text = pre.notes!;
    });
  }

  String get _formattedDate => DateFormat('dd/MM/yyyy').format(_selectedDate);
  String get _formattedTime =>
      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> _buildPayload() {
    final brandName = widget.controller.palette.name;
    final phone = '$_countryCode ${_phoneCtrl.text.trim()}'.trim();
    final map = <String, dynamic>{
      'Type de demande': 'Devis',
      'Nom': _nameCtrl.text.trim(),
      'Telephone': phone,
      'Email': _emailCtrl.text.trim(),
      'Adresse départ': _pickupAddrCtrl.text.trim(),
      'Ville': _pickupCityCtrl.text.trim(),
      'Destination ville': _destCtrl.text.trim(),
      'Date': _formattedDate,
      'Heure': _formattedTime,
      'Passagers': _paxCtrl.text.trim(),
      'Vehicule': _vehicle,
      'Type de course': _rideCategory,
      'Type de trajet': _tripType,
      'Message': _msgCtrl.text.trim(),
      '_replyto': _emailCtrl.text.trim(),
      '_subject':
          'Nouvelle demande de devis - ${_nameCtrl.text.trim()} ($_formattedDate) - $brandName',
      '_template': 'table',
      '_captcha': 'false',
    };
    if (_flightCtrl.text.trim().isNotEmpty) {
      map['Vol'] = _flightCtrl.text.trim();
    }
    return map;
  }

  Future<void> _saveContact() async {
    await widget.controller.saveClientContact(
      name: _nameCtrl.text,
      countryCode: _countryCode,
      phone: _phoneCtrl.text,
      email: _emailCtrl.text,
    );
  }

  Future<void> _sendViaWhatsApp() async {
    if (!_formKey.currentState!.validate()) return;
    await _saveContact();
    final payload = _buildPayload();
    final text = TaxiApiService.buildQuoteWhatsappText(
      brand: widget.controller.brand,
      lang: widget.controller.lang,
      fields: payload,
    );
    await TaxiApiService.openWhatsApp(text);
    if (!mounted) return;
    final s = widget.controller.strings;
    _showDialog(s.waOpenedTitle, s.waOpenedBody, true);
  }

  Future<void> _sendViaEmail() async {
    if (!_formKey.currentState!.validate()) return;
    await _saveContact();
    setState(() => _submitting = true);

    final res = await widget.controller.api.submitToProductionSmtp(
      brand: widget.controller.brand,
      payload: _buildPayload(),
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    final s = widget.controller.strings;
    if (res.success) {
      _showDialog(s.sentSuccessTitle, s.sentSuccessBody, true);
      _pickupAddrCtrl.clear();
      _destCtrl.clear();
      _flightCtrl.clear();
      _msgCtrl.clear();
    } else {
      _showDialog(
        s.t('Envoi e-mail impossible', 'Email delivery failed'),
        '${s.smtpFailTryWa}\n(${res.message})',
        false,
        onWhatsappFallback: _sendViaWhatsApp,
      );
    }
  }

  void _showDialog(
    String title,
    String body,
    bool ok, {
    VoidCallback? onWhatsappFallback,
  }) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          title,
          style: TextStyle(color: p.textPrimary, fontWeight: FontWeight.w800),
        ),
        content: Text(body, style: TextStyle(color: p.textMuted, height: 1.4)),
        actions: [
          if (onWhatsappFallback != null)
            TextButton(
              onPressed: () {
                Navigator.of(ctx).pop();
                onWhatsappFallback();
              },
              child: Text(
                s.sendWhatsapp,
                style: TextStyle(
                  color: p.whatsappGreen,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ElevatedButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.ok),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    final isFr = s.isFr;

    return Form(
      key: _formKey,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: [
          Text(
            s.quoteTitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: p.textPrimary,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.quoteSub,
            style: TextStyle(fontSize: 13, color: p.textMuted, height: 1.4),
          ),
          const SizedBox(height: 14),

          // Service Type Chips
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  s.rideCategoryLabel,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 10),
                Wrap(
                  spacing: 7,
                  runSpacing: 7,
                  children: List.generate(TaxiData.quoteCategoriesFr.length, (i) {
                    final frVal = TaxiData.quoteCategoriesFr[i];
                    final label = isFr ? frVal : TaxiData.quoteCategoriesEn[i];
                    final selected = _rideCategory == frVal;
                    return ChoiceChip(
                      selected: selected,
                      onSelected: (_) => setState(() => _rideCategory = frVal),
                      selectedColor: p.primary,
                      label: Text(
                        label,
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                          color: selected ? p.onPrimary : p.textPrimary,
                        ),
                      ),
                    );
                  }),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: ChoiceChip(
                        selected: _tripType == 'Aller simple',
                        onSelected: (_) =>
                            setState(() => _tripType = 'Aller simple'),
                        selectedColor: p.accentSoft,
                        label: Center(
                          child: Text(
                            s.oneWay,
                            style: TextStyle(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ChoiceChip(
                        selected: _tripType == 'Aller-retour',
                        onSelected: (_) =>
                            setState(() => _tripType = 'Aller-retour'),
                        selectedColor: p.accentSoft,
                        label: Center(
                          child: Text(
                            s.roundTrip,
                            style: TextStyle(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Route & Vehicle
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              children: [
                AddressAutocompleteField(
                  controller: _pickupAddrCtrl,
                  api: widget.controller.api,
                  palette: p,
                  lang: widget.controller.lang,
                  label: s.pickupAddress,
                  hint: s.pickupAddressHint,
                  prefixIcon: Icons.my_location_rounded,
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? s.errRequired : null,
                  onSuggestionSelected: (sug) {
                    if (sug.city.isNotEmpty) _pickupCityCtrl.text = sug.city;
                  },
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pickupCityCtrl,
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? s.errRequired : null,
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                  decoration: InputDecoration(
                    labelText: s.pickupCity,
                    hintText: s.pickupCityHint,
                    prefixIcon:
                        Icon(Icons.location_city_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 12),
                AddressAutocompleteField(
                  controller: _destCtrl,
                  api: widget.controller.api,
                  palette: p,
                  lang: widget.controller.lang,
                  label: s.destinationCity,
                  hint: s.destinationHint,
                  prefixIcon: Icons.flag_rounded,
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? s.errRequired : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final now = DateTime.now();
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _selectedDate,
                            firstDate: now,
                            lastDate: now.add(const Duration(days: 365)),
                          );
                          if (picked != null) {
                            setState(() => _selectedDate = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: s.dateLabel,
                            prefixIcon: Icon(Icons.calendar_today_rounded,
                                size: 17, color: p.primary),
                          ),
                          child: Text(
                            _formattedDate,
                            style: TextStyle(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _selectedTime,
                          );
                          if (picked != null) {
                            setState(() => _selectedTime = picked);
                          }
                        },
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: s.timeLabel,
                            prefixIcon: Icon(Icons.schedule_rounded,
                                size: 18, color: p.primary),
                          ),
                          child: Text(
                            _formattedTime,
                            style: TextStyle(
                                color: p.textPrimary,
                                fontWeight: FontWeight.w700),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    SizedBox(
                      width: 112,
                      child: TextFormField(
                        controller: _paxCtrl,
                        keyboardType: TextInputType.number,
                        style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                        decoration: InputDecoration(
                          labelText: s.passengersLabel,
                          prefixIcon: Icon(Icons.people_alt_rounded,
                              size: 18, color: p.primary),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        initialValue: _vehicle,
                        isExpanded: true,
                        dropdownColor: p.surface,
                        style: TextStyle(color: p.textPrimary, fontSize: 13.5),
                        decoration: InputDecoration(labelText: s.vehicleLabel),
                        items: TaxiData.quoteVehicleOptions
                            .map((v) => DropdownMenuItem(
                                  value: v,
                                  child: Text(v, overflow: TextOverflow.ellipsis),
                                ))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _vehicle = v);
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _flightCtrl,
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                  decoration: InputDecoration(
                    labelText: s.flightNumber,
                    hintText: s.flightHint,
                    prefixIcon:
                        Icon(Icons.flight_land_rounded, size: 19, color: p.primary),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Contact & Details
          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: p.border),
            ),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? s.errName : null,
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                  decoration: InputDecoration(
                    labelText: s.fullName,
                    prefixIcon:
                        Icon(Icons.person_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      width: 96,
                      child: DropdownButtonFormField<String>(
                        initialValue: _countryCode,
                        dropdownColor: p.surface,
                        style: TextStyle(
                            color: p.textPrimary, fontWeight: FontWeight.w700),
                        items: TaxiData.countryCodes
                            .map((c) =>
                                DropdownMenuItem(value: c, child: Text(c)))
                            .toList(),
                        onChanged: (v) {
                          if (v != null) setState(() => _countryCode = v);
                        },
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextFormField(
                        controller: _phoneCtrl,
                        keyboardType: TextInputType.phone,
                        validator: (v) =>
                            (v ?? '').replaceAll(RegExp(r'[^0-9]'), '').length < 7
                                ? s.errPhone
                                : null,
                        style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                        decoration: InputDecoration(
                          labelText: s.phoneLabel,
                          prefixIcon:
                              Icon(Icons.phone_rounded, size: 19, color: p.primary),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    return !re.hasMatch((v ?? '').trim()) ? s.errEmail : null;
                  },
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                  decoration: InputDecoration(
                    labelText: s.emailLabel,
                    prefixIcon:
                        Icon(Icons.email_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _msgCtrl,
                  maxLines: 3,
                  style: TextStyle(color: p.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: s.detailsLabel,
                    alignLabelWithHint: true,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.whatsappGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _submitting ? null : _sendViaWhatsApp,
            icon: const Icon(Icons.chat_rounded, size: 20),
            label: Text(s.sendWhatsapp),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _submitting ? null : _sendViaEmail,
            icon: _submitting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                        strokeWidth: 2.2, color: p.onPrimary),
                  )
                : const Icon(Icons.send_rounded, size: 19),
            label: Text(_submitting ? s.sending : s.sendEmail),
          ),
        ],
      ),
    );
  }
}
