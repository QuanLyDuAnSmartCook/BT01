import 'package:flutter/material.dart';
import '../core/theme.dart';
import '../state/app_state.dart';
import '../widgets/common.dart';

/// Đặt lại mật khẩu bằng mã trong email (liên kết …/#/reset-password?token=…).
class ResetPasswordScreen extends StatefulWidget {
  final String initialToken;
  const ResetPasswordScreen({super.key, this.initialToken = ''});
  @override
  State<ResetPasswordScreen> createState() => _ResetPasswordScreenState();
}

class _ResetPasswordScreenState extends State<ResetPasswordScreen> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _token = TextEditingController(text: widget.initialToken);
  final _p1 = TextEditingController();
  final _p2 = TextEditingController();
  bool _busy = false;
  bool _obscure = true;
  String? _error;

  @override
  void dispose() {
    _token.dispose();
    _p1.dispose();
    _p2.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final err = await app.resetPassword(_token.text.trim(), _p1.text);
    if (!mounted) return;
    if (err != null) {
      setState(() {
        _busy = false;
        _error = err;
      });
      return;
    }
    final nav = Navigator.of(context);
    app.dismissReset();
    if (nav.canPop()) nav.pop();
    toast(context, 'Đặt lại mật khẩu thành công. Hãy đăng nhập bằng mật khẩu mới.');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Đặt lại mật khẩu'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () {
            app.dismissReset();
            if (Navigator.of(context).canPop()) Navigator.of(context).pop();
          },
        ),
      ),
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(22),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 440),
            child: Form(
              key: _form,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Text('Tạo mật khẩu mới', style: hd(28)),
                const SizedBox(height: 8),
                Text('Dán mã trong email (nếu chưa tự điền) và nhập mật khẩu mới, tối thiểu 6 ký tự.',
                    style: tx(14, color: AppColors.muted, height: 1.5)),
                const SizedBox(height: 22),
                TextFormField(
                  controller: _token,
                  decoration: const InputDecoration(labelText: 'Mã đặt lại', prefixIcon: Icon(Icons.key_rounded)),
                  validator: (v) => (v ?? '').trim().isEmpty ? 'Vui lòng nhập mã đặt lại' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _p1,
                  obscureText: _obscure,
                  decoration: InputDecoration(
                    labelText: 'Mật khẩu mới',
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    suffixIcon: IconButton(
                        onPressed: () => setState(() => _obscure = !_obscure),
                        icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)),
                  ),
                  validator: (v) => (v ?? '').length < 6 ? 'Mật khẩu tối thiểu 6 ký tự' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _p2,
                  obscureText: _obscure,
                  decoration: const InputDecoration(labelText: 'Nhập lại mật khẩu', prefixIcon: Icon(Icons.lock_reset_rounded)),
                  validator: (v) => v != _p1.text ? 'Mật khẩu nhập lại không khớp' : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(color: const Color(0xFFFFE9E9), borderRadius: BorderRadius.circular(12)),
                    child: Text(_error!, style: tx(13, color: const Color(0xFFB02A2A))),
                  ),
                ],
                const SizedBox(height: 18),
                ElevatedButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(width: 22, height: 22, child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white))
                      : const Text('Đổi mật khẩu'),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
