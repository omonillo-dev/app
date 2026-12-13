import 'package:flutter/material.dart';

import '../../api/api_client.dart';
import '../../models/models.dart';
import '../../state/session.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/common.dart';
import '../../widgets/fx.dart';
import '../../widgets/app_icons.dart';
import '../home_shell.dart';

class MentorScreen extends StatefulWidget {
  const MentorScreen({super.key, this.inTabs = false});

  /// Shown as a tab of the home shell: leaves room for the floating nav bar.
  final bool inTabs;

  @override
  State<MentorScreen> createState() => _MentorScreenState();
}

class _MentorScreenState extends State<MentorScreen> {
  final _text = TextEditingController();
  bool _sending = false;
  int _reloadToken = 0;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    final body = _text.text.trim();
    if (body.length < 10) {
      showMessage(context, 'Xabar kamida 10 ta belgidan iborat bo‘lsin.');
      return;
    }
    setState(() => _sending = true);
    try {
      await SessionScope.of(context, listen: false).api.post('/mentor/messages', {'body': body});
      _text.clear();
      if (!mounted) return;
      FocusScope.of(context).unfocus();
      showMessage(context, 'Xabar yuborildi. Javob shu yerda ko‘rinadi.');
      setState(() => _reloadToken++);
    } on ApiException catch (error) {
      if (mounted) showMessage(context, error.message);
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final api = SessionScope.of(context, listen: false).api;

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !widget.inTabs,
        title: Row(
          children: [
            AppIconTile(icon: AppIcons.chalkboardTeacherDuotone, color: AppColors.accent, size: 34),
            SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Mentor'),
                Text('Odatda bir kun ichida javob beradi', style: TextStyle(fontSize: 12, color: AppColors.mist, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: AsyncLoader<List<MentorMessage>>(
              key: ValueKey(_reloadToken),
              listenToData: false,
              load: () async =>
                  ((await api.get('/mentor/messages') as Json)['data'] as List).cast<Json>().map(MentorMessage.fromJson).toList(),
              builder: (context, messages, reload) => RefreshIndicator(
                onRefresh: reload,
                child: messages.isEmpty
                    ? ListView(
                        children: [
                          EmptyView(
                            icon: AppIcons.chatsCircleDuotone,
                            title: 'Mentorga birinchi savolingizni yozing',
                            message: 'Talaffuz, so‘zlar yoki ish joyidagi vaziyat — mentor shu yerda javob beradi.',
                          ),
                        ],
                      )
                    : ListView.builder(
                        reverse: true,
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                        itemCount: messages.length,
                        itemBuilder: (context, index) => _Thread(message: messages[index]).entrance(index.clamp(0, 6)),
                      ),
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Container(
              padding: EdgeInsets.fromLTRB(12, 8, 12, widget.inTabs ? kTabBarHeight + 8 : 8),
              decoration: const BoxDecoration(
                color: Color(0xFFF9F9F9),
                border: Border(top: BorderSide(color: AppColors.separator, width: 0.5)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: TextField(
                      controller: _text,
                      minLines: 1,
                      maxLines: 5,
                      maxLength: 2000,
                      textCapitalization: TextCapitalization.sentences,
                      style: const TextStyle(fontSize: 16.5, color: AppColors.text),
                      decoration: InputDecoration(
                        hintText: 'Savolingizni yozing…',
                        counterText: '',
                        isDense: true,
                        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.separator)),
                        enabledBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.separator)),
                        focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(20), borderSide: const BorderSide(color: AppColors.separator)),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Semantics(
                    button: true,
                    label: 'Yuborish',
                    child: Pressable(
                      onTap: _sending ? null : _send,
                      child: Container(
                        width: 36,
                        height: 36,
                        margin: const EdgeInsets.only(bottom: 2),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.accent),
                        child: Center(
                          child: _sending
                              ? const SizedBox.square(dimension: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                              : Glyph(AppIcons.arrowUpBold, color: Colors.white, size: 18),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Thread extends StatelessWidget {
  const _Thread({required this.message});

  final MentorMessage message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _Bubble(
            text: message.body,
            time: message.createdAt,
            mine: true,
          ),
          const SizedBox(height: 6),
          if (message.adminReply != null && message.adminReply!.isNotEmpty)
            _Bubble(text: message.adminReply!, time: message.repliedAt, mine: false)
          else
            Padding(
              padding: EdgeInsets.only(left: 4),
              child: Row(
                children: [
                  Glyph(AppIcons.hourglassMediumDuotone, size: 14, color: AppColors.mist),
                  SizedBox(width: 4),
                  Text('Mentor javobi kutilmoqda', style: TextStyle(fontSize: 12, color: AppColors.mist)),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _Bubble extends StatelessWidget {
  const _Bubble({required this.text, required this.time, required this.mine});

  final String text;
  final DateTime? time;
  final bool mine;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.8),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 8),
          decoration: BoxDecoration(
            color: mine ? AppColors.accent : const Color(0xFFE9E9EB),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(20),
              topRight: const Radius.circular(20),
              bottomLeft: Radius.circular(mine ? 20 : 6),
              bottomRight: Radius.circular(mine ? 6 : 20),
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (!mine)
                Padding(
                  padding: EdgeInsets.only(bottom: 4),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Glyph(AppIcons.sealCheckFill, size: 14, color: AppColors.accent),
                      SizedBox(width: 4),
                      Text('Mentor', style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: AppColors.accent)),
                    ],
                  ),
                ),
              Text(text, style: TextStyle(color: mine ? Colors.white : AppColors.ink, fontSize: 16, height: 1.35, letterSpacing: -0.2)),
              if (time != null) ...[
                const SizedBox(height: 4),
                Text(
                  formatDateTime(time!),
                  style: TextStyle(fontSize: 11, color: mine ? Colors.white.withValues(alpha: 0.7) : AppColors.mist),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
