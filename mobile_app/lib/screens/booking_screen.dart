import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/taxi_data.dart';
import '../services/taxi_api_service.dart';
import '../state/app_controller.dart';
import '../widgets/address_autocomplete_field.dart';

class BookingScreen extends StatefulWidget {
  const BookingScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<BookingScreen> createState() => _BookingScreenState();
}

class _BookingScreenState extends State<BookingScreen> {
  final _formKey = GlobalKey<FormState>();

  final _pickupAddrCtrl = TextEditingController();
  final _pickupCityCtrl = TextEditingController();
  final _destCtrl = TextEditingController();
  final _flightCtrl = TextEditingController();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  String _passengers = '1';
  String _vehicle = 'Standard';
  String _tripType = 'Aller simple';
  String _countryCode = '+41';

  bool _submitting = false;
  int _lastAppliedPrefillNonce = 0;

  @override
  void initState() {
    super.initState();
    _loadSavedContact();
    _applyPrefillIfNeeded();
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    _pickupAddrCtrl.dispose();
    _pickupCityCtrl.dispose();
    _destCtrl.dispose();
    _flightCtrl.dispose();
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  void _onControllerChanged() {
    _applyPrefillIfNeeded();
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
    final pre = widget.controller.bookingPrefill;
    if (pre == null || pre.nonce == _lastAppliedPrefillNonce) return;
    _lastAppliedPrefillNonce = pre.nonce;

    setState(() {
      if (pre.pickupAddress != null) _pickupAddrCtrl.text = pre.pickupAddress!;
      if (pre.pickupCity != null) _pickupCityCtrl.text = pre.pickupCity!;
      if (pre.destination != null) _destCtrl.text = pre.destination!;
      if (pre.vehicle != null &&
          TaxiData.fleet
              .where((v) => v.inQuickBooking)
              .any((v) => v.apiValue == pre.vehicle)) {
        _vehicle = pre.vehicle!;
      }
      if (pre.notes != null) _notesCtrl.text = pre.notes!;
    });
  }

  bool get _isAirportTrip {
    final hay =
        '${_pickupAddrCtrl.text} ${_pickupCityCtrl.text} ${_destCtrl.text}'
            .toLowerCase();
    return hay.contains('aéroport') ||
        hay.contains('aeroport') ||
        hay.contains('airport') ||
        hay.contains('gva') ||
        hay.contains('zurich') ||
        hay.contains('bâle') ||
        hay.contains('bale') ||
        hay.contains('basel');
  }

  String get _formattedDate => DateFormat('dd/MM/yyyy').format(_selectedDate);
  String get _formattedTime =>
      '${_selectedTime.hour.toString().padLeft(2, '0')}:${_selectedTime.minute.toString().padLeft(2, '0')}';

  Map<String, dynamic> _buildPayload() {
    final brandName = widget.controller.palette.name;
    final phone = '$_countryCode ${_phoneCtrl.text.trim()}'.trim();
    final map = <String, dynamic>{
      'Type de demande': 'Reservation',
      'Nom': _nameCtrl.text.trim(),
      'Telephone': phone,
      'Email': _emailCtrl.text.trim(),
      'Adresse départ': _pickupAddrCtrl.text.trim(),
      'Ville': _pickupCityCtrl.text.trim(),
      'Destination ville': _destCtrl.text.trim(),
      'Date': _formattedDate,
      'Heure': _formattedTime,
      'Passagers': _passengers,
      'Vehicule': _vehicle,
      'Trajet': _tripType,
      'Notes': _notesCtrl.text.trim(),
      'Source': 'Application Mobile',
      'Canal': 'App Mobile • Réservation',
      '_replyto': _emailCtrl.text.trim(),
      '_subject':
          'Nouvelle reservation - ${_nameCtrl.text.trim()} ($_formattedDate) - $brandName',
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

  Future<void> _submitViaWhatsApp() async {
    if (!_formKey.currentState!.validate()) return;
    await _saveContact();
    final payload = _buildPayload();
    final text = TaxiApiService.buildBookingWhatsappText(
      lang: widget.controller.lang,
      fields: payload,
    );
    await TaxiApiService.openWhatsApp(text);
    if (!mounted) return;
    final s = widget.controller.strings;
    _showResultDialog(
      title: s.waOpenedTitle,
      body: s.waOpenedBody,
      isSuccess: true,
    );
  }

  Future<void> _submitViaEmailSmtp() async {
    if (!_formKey.currentState!.validate()) return;
    await _saveContact();
    setState(() => _submitting = true);

    final payload = _buildPayload();
    final res = await widget.controller.api.submitToProductionSmtp(
      payload: payload,
    );

    if (!mounted) return;
    setState(() => _submitting = false);

    final s = widget.controller.strings;
    if (res.success) {
      _showResultDialog(
        title: s.sentSuccessTitle,
        body: s.sentSuccessBody,
        isSuccess: true,
      );
      _pickupAddrCtrl.clear();
      _destCtrl.clear();
      _flightCtrl.clear();
      _notesCtrl.clear();
    } else {
      _showResultDialog(
        title: s.t('Envoi e-mail impossible', 'Email delivery failed'),
        body: '${s.smtpFailTryWa}\n(${res.message})',
        isSuccess: false,
        offerWhatsappFallback: () => _submitViaWhatsApp(),
      );
    }
  }

  void _showResultDialog({
    required String title,
    required String body,
    required bool isSuccess,
    VoidCallback? offerWhatsappFallback,
  }) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: p.surface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Row(
          children: [
            Icon(
              isSuccess ? Icons.check_circle_rounded : Icons.error_outline_rounded,
              color: isSuccess ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                title,
                style: TextStyle(
                  color: p.textPrimary,
                  fontSize: 17,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
        content: Text(
          body,
          style: TextStyle(color: p.textMuted, fontSize: 13.5, height: 1.45),
        ),
        actions: [
          if (offerWhatsappFallback != null)
            TextButton.icon(
              onPressed: () {
                Navigator.of(ctx).pop();
                offerWhatsappFallback();
              },
              icon: Icon(Icons.chat_rounded, color: p.whatsappGreen),
              label: Text(
                s.confirmWhatsapp,
                style: TextStyle(
                    color: p.whatsappGreen, fontWeight: FontWeight.w700),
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

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate.isBefore(now) ? now : _selectedDate,
      firstDate: now,
      lastDate: now.add(const Duration(days: 365)),
    );
    if (picked != null) setState(() => _selectedDate = picked);
  }

  Future<void> _pickTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    if (picked != null) setState(() => _selectedTime = picked);
  }

  void _swapRoute() {
    setState(() {
      final tmp = _pickupCityCtrl.text;
      _pickupCityCtrl.text = _destCtrl.text;
      _destCtrl.text = tmp;
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;
    final quickVehicles =
        TaxiData.fleet.where((v) => v.inQuickBooking).toList();

    return Form(
      key: _formKey,
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
        children: [
          // Header
          Text(
            s.bookingTitle,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: p.textPrimary,
              letterSpacing: -0.3,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            s.bookingSub,
            style: TextStyle(fontSize: 13, color: p.textMuted, height: 1.4),
          ),
          const SizedBox(height: 16),

          // Route Card
          _FormCard(
            palette: p,
            title: s.t('Itinéraire', 'Route'),
            trailing: InkWell(
              onTap: _swapRoute,
              borderRadius: BorderRadius.circular(8),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.swap_vert_rounded, size: 16, color: p.primary),
                    const SizedBox(width: 4),
                    Text(
                      s.t('Inverser', 'Swap'),
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.w700,
                        color: p.primaryStrong,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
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
                    if (sug.city.isNotEmpty) {
                      _pickupCityCtrl.text = sug.city;
                    }
                    setState(() {});
                  },
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _pickupCityCtrl,
                  onChanged: (_) => setState(() {}),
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
                  onSuggestionSelected: (_) => setState(() {}),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      avatar: Icon(Icons.flight_takeoff_rounded,
                          size: 15, color: p.primaryStrong),
                      label: Text(
                        s.genevaAirportQuick,
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary),
                      ),
                      backgroundColor: p.surfaceElevated,
                      side: BorderSide(color: p.border),
                      onPressed: () {
                        setState(() {
                          _destCtrl.text = 'Aéroport de Genève (GVA)';
                        });
                      },
                    ),
                    ActionChip(
                      avatar: Icon(Icons.train_rounded,
                          size: 15, color: p.primaryStrong),
                      label: Text(
                        'Nyon Gare',
                        style: TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: p.textPrimary),
                      ),
                      backgroundColor: p.surfaceElevated,
                      side: BorderSide(color: p.border),
                      onPressed: () {
                        setState(() {
                          if (_pickupCityCtrl.text.isEmpty) {
                            _pickupCityCtrl.text = 'Nyon';
                            _pickupAddrCtrl.text = 'Gare de Nyon';
                          } else {
                            _destCtrl.text = 'Gare de Nyon';
                          }
                        });
                      },
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Date, Time, Passengers, Trip Type & Vehicle Card
          _FormCard(
            palette: p,
            title: s.t('Date, Véhicule & Options', 'Date, Vehicle & Options'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _pickDate,
                        borderRadius: BorderRadius.circular(14),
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
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: InkWell(
                        onTap: _pickTime,
                        borderRadius: BorderRadius.circular(14),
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
                              fontWeight: FontWeight.w700,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),

                // Vehicle Visual Picker
                Text(
                  s.vehicleLabel,
                  style: TextStyle(
                    fontSize: 12.5,
                    fontWeight: FontWeight.w700,
                    color: p.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: quickVehicles.map((v) {
                    final selected = _vehicle == v.apiValue;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => _vehicle = v.apiValue),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          margin: EdgeInsets.only(
                            right: v == quickVehicles.last ? 0 : 8,
                          ),
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: selected ? p.accentSoft : p.surfaceElevated,
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(
                              color: selected ? p.primary : p.border,
                              width: selected ? 1.8 : 1,
                            ),
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(9),
                                child: SizedBox(
                                  height: 46,
                                  width: double.infinity,
                                  child: Image.asset(
                                    v.imageAsset,
                                    fit: BoxFit.cover,
                                    errorBuilder: (_, _, _) => Icon(
                                      Icons.directions_car_rounded,
                                      color: p.primary,
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                v.apiValue == 'Premium Mercedes'
                                    ? 'Mercedes'
                                    : v.apiValue,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w800,
                                  color: p.textPrimary,
                                ),
                              ),
                              Text(
                                v.capacity,
                                style: TextStyle(
                                  fontSize: 10,
                                  color: p.textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
                const SizedBox(height: 14),

                // Passengers + Trip Type
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.passengersLabel,
                            style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: p.textMuted,
                            ),
                          ),
                          const SizedBox(height: 6),
                          Wrap(
                            spacing: 6,
                            children: TaxiData.passengerOptions.map((opt) {
                              final sel = _passengers == opt;
                              return ChoiceChip(
                                selected: sel,
                                onSelected: (_) =>
                                    setState(() => _passengers = opt),
                                selectedColor: p.primary,
                                label: Text(
                                  opt,
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w800,
                                    color: sel ? p.onPrimary : p.textPrimary,
                                  ),
                                ),
                              );
                            }).toList(),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                Text(
                  s.tripTypeLabel,
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                    color: p.textMuted,
                  ),
                ),
                const SizedBox(height: 6),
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
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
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
                              fontWeight: FontWeight.w700,
                              color: p.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),

                // Conditional / Airport Flight Number
                if (_isAirportTrip || _flightCtrl.text.isNotEmpty) ...[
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
              ],
            ),
          ),
          const SizedBox(height: 14),

          // Contact Details Card
          _FormCard(
            palette: p,
            title: s.t('Vos coordonnées', 'Your Contact Details'),
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  textCapitalization: TextCapitalization.words,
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
                          color: p.textPrimary,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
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
                        validator: (v) {
                          final digits =
                              (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                          return digits.length < 7 ? s.errPhone : null;
                        },
                        style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                        decoration: InputDecoration(
                          labelText: s.phoneLabel,
                          hintText: '78 719 44 44',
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
                    final val = (v ?? '').trim();
                    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    return !re.hasMatch(val) ? s.errEmail : null;
                  },
                  style: TextStyle(color: p.textPrimary, fontSize: 14.5),
                  decoration: InputDecoration(
                    labelText: s.emailLabel,
                    hintText: 'nom@exemple.ch',
                    prefixIcon:
                        Icon(Icons.email_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _notesCtrl,
                  maxLines: 3,
                  style: TextStyle(color: p.textPrimary, fontSize: 14),
                  decoration: InputDecoration(
                    labelText: s.notesLabel,
                    alignLabelWithHint: true,
                    prefixIcon: Padding(
                      padding: const EdgeInsets.only(bottom: 36),
                      child: Icon(Icons.notes_rounded, size: 19, color: p.primary),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),

          // Dual Submit Buttons (WhatsApp + Live Production SMTP)
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              backgroundColor: p.whatsappGreen,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _submitting ? null : _submitViaWhatsApp,
            icon: const Icon(Icons.chat_rounded, size: 20),
            label: Text(s.confirmWhatsapp),
          ),
          const SizedBox(height: 10),
          ElevatedButton.icon(
            style: ElevatedButton.styleFrom(
              padding: const EdgeInsets.symmetric(vertical: 15),
            ),
            onPressed: _submitting ? null : _submitViaEmailSmtp,
            icon: _submitting
                ? SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.2,
                      color: p.onPrimary,
                    ),
                  )
                : const Icon(Icons.mark_email_read_rounded, size: 20),
            label: Text(_submitting ? s.sending : s.confirmEmail),
          ),
        ],
      ),
    );
  }
}

class _FormCard extends StatelessWidget {
  const _FormCard({
    required this.palette,
    required this.title,
    required this.child,
    this.trailing,
  });

  final dynamic palette;
  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: palette.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w800,
                  color: palette.textPrimary,
                ),
              ),
              const Spacer(),
              ?trailing,
            ],
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }
}
