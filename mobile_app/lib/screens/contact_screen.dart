import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../core/brand.dart';
import '../services/taxi_api_service.dart';
import '../state/app_controller.dart';

class ContactScreen extends StatefulWidget {
  const ContactScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<ContactScreen> createState() => _ContactScreenState();
}

class _ContactScreenState extends State<ContactScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _subjectCtrl = TextEditingController();
  final _messageCtrl = TextEditingController();
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    final c = widget.controller;
    if (c.savedName.isNotEmpty) _nameCtrl.text = c.savedName;
    if (c.savedPhone.isNotEmpty) _phoneCtrl.text = c.savedPhone;
    if (c.savedEmail.isNotEmpty) _emailCtrl.text = c.savedEmail;
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _phoneCtrl.dispose();
    _emailCtrl.dispose();
    _subjectCtrl.dispose();
    _messageCtrl.dispose();
    super.dispose();
  }

  Future<void> _sendContactEmail() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _sending = true);

    final brandName = widget.controller.palette.name;
    final date = DateFormat('dd/MM/yyyy').format(DateTime.now());
    final res = await widget.controller.api.submitToProductionSmtp(
      payload: {
        'Type de demande': 'Contact',
        'Nom': _nameCtrl.text.trim(),
        'Telephone': _phoneCtrl.text.trim(),
        'Email': _emailCtrl.text.trim(),
        'Sujet': _subjectCtrl.text.trim(),
        'Message': _messageCtrl.text.trim(),
        'Source': 'Application Mobile',
        'Canal': 'App Mobile • Page Contact',
        '_replyto': _emailCtrl.text.trim(),
        '_subject': 'Contact - ${_nameCtrl.text.trim()} ($date) - $brandName',
      },
    );

    if (!mounted) return;
    setState(() => _sending = false);

    final s = widget.controller.strings;
    if (res.success) {
      _subjectCtrl.clear();
      _messageCtrl.clear();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(s.sentSuccessBody)),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${s.smtpFailTryWa} (${res.message})')),
      );
    }
  }

  Future<void> _sendContactWhatsapp() async {
    if (!_formKey.currentState!.validate()) return;
    final text = TaxiApiService.buildContactWhatsappText(
      lang: widget.controller.lang,
      name: _nameCtrl.text,
      phone: _phoneCtrl.text,
      subject: _subjectCtrl.text,
      message: _messageCtrl.text,
    );
    await TaxiApiService.openWhatsApp(text);
  }

  @override
  Widget build(BuildContext context) {
    final p = widget.controller.palette;
    final s = widget.controller.strings;

    return ListView(
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 120),
      children: [
        Text(
          s.contactTitle,
          style: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w900,
            color: p.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          s.contactSub,
          style: TextStyle(fontSize: 13, color: p.textMuted, height: 1.4),
        ),
        const SizedBox(height: 16),

        // Direct Action Channels
        _ContactActionCard(
          palette: p,
          icon: Icons.phone_in_talk_rounded,
          accent: const Color(0xFF2563EB),
          title: s.call247,
          subtitle: BrandPalette.phoneDisplay,
          onTap: () => TaxiApiService.openPhoneCall(),
        ),
        const SizedBox(height: 10),
        _ContactActionCard(
          palette: p,
          icon: Icons.chat_rounded,
          accent: p.whatsappGreen,
          title: 'WhatsApp 24/7',
          subtitle: BrandPalette.phoneDisplay,
          onTap: () => TaxiApiService.openWhatsApp(
            s.isFr
                ? 'Bonjour ${p.name}, j’ai une question.'
                : 'Hello ${p.name}, I have a question.',
          ),
        ),
        const SizedBox(height: 10),
        _ContactActionCard(
          palette: p,
          icon: Icons.email_rounded,
          accent: p.primaryStrong,
          title: 'E-mail (SMTP)',
          subtitle: BrandPalette.bookingEmail,
          onTap: () => TaxiApiService.openEmail(
            subject: 'Contact ${p.name}',
          ),
        ),
        const SizedBox(height: 16),

        // Coverage Area Card
        Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.border),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: p.accentSoft,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.public_rounded,
                    color: p.isDark ? p.primary : p.secondary),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.coverageTitle,
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        color: p.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      s.coverageBody,
                      style: TextStyle(
                        fontSize: 12.5,
                        color: p.textMuted,
                        height: 1.42,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 18),

        // Quick Message Form
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: p.surface,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: p.border),
          ),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  s.t('Écrire un message direct', 'Send a Direct Message'),
                  style: TextStyle(
                    fontSize: 15.5,
                    fontWeight: FontWeight.w800,
                    color: p.textPrimary,
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _nameCtrl,
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? s.errName : null,
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    labelText: s.fullName,
                    prefixIcon:
                        Icon(Icons.person_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _phoneCtrl,
                  keyboardType: TextInputType.phone,
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    labelText: s.phoneLabel,
                    hintText: '+41 78 ...',
                    prefixIcon:
                        Icon(Icons.phone_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) {
                    final re = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
                    return !re.hasMatch((v ?? '').trim()) ? s.errEmail : null;
                  },
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    labelText: s.emailLabel,
                    prefixIcon:
                        Icon(Icons.email_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _subjectCtrl,
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    labelText: s.subjectLabel,
                    prefixIcon:
                        Icon(Icons.subject_rounded, size: 19, color: p.primary),
                  ),
                ),
                const SizedBox(height: 10),
                TextFormField(
                  controller: _messageCtrl,
                  maxLines: 4,
                  validator: (v) =>
                      (v == null || v.trim().length < 3) ? s.errRequired : null,
                  style: TextStyle(color: p.textPrimary),
                  decoration: InputDecoration(
                    labelText: s.messageLabel,
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 14),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: p.whatsappGreen,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: _sending ? null : _sendContactWhatsapp,
                        icon: const Icon(Icons.chat_rounded, size: 18),
                        label: const Text('WhatsApp'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _sending ? null : _sendContactEmail,
                        icon: _sending
                            ? SizedBox(
                                width: 16,
                                height: 16,
                                child: CircularProgressIndicator(
                                    strokeWidth: 2, color: p.onPrimary),
                              )
                            : const Icon(Icons.send_rounded, size: 18),
                        label: Text(_sending ? s.sending : 'E-mail'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ContactActionCard extends StatelessWidget {
  const _ContactActionCard({
    required this.palette,
    required this.icon,
    required this.accent,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final BrandPalette palette;
  final IconData icon;
  final Color accent;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: palette.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: palette.border),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(11),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(icon, color: accent, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                      color: palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: TextStyle(
                      fontSize: 13,
                      color: palette.textMuted,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.arrow_forward_ios_rounded,
                size: 15, color: palette.textMuted),
          ],
        ),
      ),
    );
  }
}
