import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../account.dart';
import '../ios_alarms.dart' show iOS;
import '../l10n/app_localizations.dart';
import '../main.dart';
import 'profile.dart';
import 'ranking.dart';
import 'series.dart';

/// The profile page (2026-11-13), opened from the person icon on the Alarms and Training
/// headers: who the player is (avatar, @name, the email small), their hall of fame, their
/// friends, the invite link, codes, and the account management kept whole.
class AccountScreen extends StatefulWidget {
  const AccountScreen({super.key});

  @override
  State<AccountScreen> createState() => _AccountScreenState();
}

class _AccountScreenState extends State<AccountScreen> {
  final _account = GlobalKey(); // the account management section, for "sign in"

  // No Firebase in widget tests (or if it failed to start): shown signed out.
  final Stream<User?> _user = Firebase.apps.isEmpty
      ? Stream.value(null)
      : FirebaseAuth.instance.userChanges();

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final online = Firebase.apps.isNotEmpty;
    Widget section(String? title, Widget child, {Key? key}) => Padding(
      key: key,
      // Titled sections 12 dp below (32 before 1.4.1): Friends' buttons show without
      // scrolling on the S22.
      padding: EdgeInsets.only(top: title == null ? 20 : 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (title != null) ...[
            Text(
              title,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
          ],
          child,
        ],
      ),
    );
    return Scaffold(
      appBar: AppBar(title: Text(l.account)),
      body: StreamBuilder<User?>(
        stream: _user,
        builder: (context, snap) => ListenableBuilder(
          listenable: store,
          // Built once, all of it (2026-11-23): a lazy list dropped the sections out of
          // view and rebuilt them on the way back, refetching the rank and the friends.
          builder: (context, _) => SingleChildScrollView(
            padding: EdgeInsets.fromLTRB(
              24,
              8,
              24,
              24 + MediaQuery.paddingOf(context).bottom,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProfileHeader(
                  email: snap.data?.isAnonymous == false
                      ? snap.data?.email
                      : null,
                  onSignIn: () => Scrollable.ensureVisible(
                    _account.currentContext!,
                    duration: const Duration(milliseconds: 400),
                  ),
                ),
                section(
                  null,
                  Column(
                    children: [
                      const HallOfFame(),
                      const SizedBox(height: 14),
                      // The score with this month's rank inside, then the counts,
                      // as on a friend's profile. The ranking needs the (anonymous)
                      // account: none in tests.
                      ProfileStats(
                        cards: store.cards,
                        onTap: online ? () => openRanking(context) : null,
                        rank: online ? const RankButton() : null,
                      ),
                    ],
                  ),
                ),
                // Friends, invites and codes need the (anonymous) account: none in tests.
                if (online) ...[
                  section(l.friends, const Friends()),
                  section(l.bonusCodes, const _Code()),
                ],
                section(
                  l.account,
                  const AccountPanel(canDelete: true),
                  key: _account,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Signed in: the email with a cloud ✓ (and Delete account on the account page).
/// Otherwise: Google, or an email and password (sign in, create, forgot password).
/// Shared by the account page and the onboarding.
class AccountPanel extends StatefulWidget {
  const AccountPanel({this.canDelete = false, super.key});
  final bool canDelete;

  @override
  State<AccountPanel> createState() => _AccountPanelState();
}

class _AccountPanelState extends State<AccountPanel> {
  final _email = TextEditingController(), _password = TextEditingController();
  bool _busy = false;

  // No Firebase in widget tests (or if it failed to start): shown signed out.
  final Stream<User?> _user = Firebase.apps.isEmpty
      ? Stream.value(null)
      : FirebaseAuth.instance.userChanges();

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() job, [String? done]) async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    void say(String text) =>
        messenger.showSnackBar(SnackBar(content: Text(text)));
    setState(() => _busy = true);
    try {
      await job();
      if (done != null) say(done);
    } on GoogleSignInException catch (e) {
      if (e.code != GoogleSignInExceptionCode.canceled) say(l.accountError);
    } on FirebaseAuthException catch (e) {
      say(switch (e.code) {
        'invalid-credential' ||
        'wrong-password' ||
        'user-not-found' => l.wrongPassword,
        'email-already-in-use' || 'credential-already-in-use' => l.emailInUse,
        'weak-password' => l.weakPassword,
        'invalid-email' || 'missing-email' => l.invalidEmail,
        _ => l.accountError,
      });
    } on Exception catch (e) {
      debugPrint('account: $e');
      say(l.accountError);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<String?> _askPassword() {
    final l = AppLocalizations.of(context);
    final field = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.password),
        content: TextField(
          controller: field,
          obscureText: true,
          autofocus: true,
          autofillHints: const [AutofillHints.password],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, field.text),
            child: Text(l.delete),
          ),
        ],
      ),
    ).whenComplete(field.dispose);
  }

  Future<void> _delete() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteAccount),
        content: Text(l.deleteAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (ok == true) {
      await _run(() => deleteAccount(store, _askPassword), l.accountDeleted);
    }
  }

  Future<void> _switch() async {
    final l = AppLocalizations.of(context);
    final ok = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.switchAccount),
        content: Text(l.switchAccountBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(l.switchAccount),
          ),
        ],
      ),
    );
    if (ok == true) await _run(() => switchAccount(store));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    String email() => _email.text.trim();
    return StreamBuilder<User?>(
      stream: _user,
      builder: (context, snap) {
        final user = snap.data;
        if (user != null && !user.isAnonymous) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              ListTile(
                contentPadding: EdgeInsets.zero,
                leading: Icon(Icons.cloud_done_outlined, color: scheme.primary),
                title: Text(user.email ?? ''),
              ),
              if (widget.canDelete) ...[
                const SizedBox(height: 24),
                OutlinedButton.icon(
                  icon: const Icon(Icons.switch_account_outlined),
                  label: Text(l.switchAccount),
                  onPressed: _busy ? null : _switch,
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: _busy ? null : _delete,
                  child: Text(l.deleteAccount),
                ),
              ],
            ],
          );
        }
        return AutofillGroup(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                iOS ? l.accountPitchApple : l.accountPitch,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              // App Store rule 4.8: Apple's sign-in, above Google's, in Apple's black style.
              if (iOS) ...[
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.black,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.apple),
                  label: Text(l.signInApple),
                  onPressed: _busy
                      ? null
                      : () => _run(() => signInWithApple(store)),
                ),
                const SizedBox(height: 8),
              ],
              FilledButton.icon(
                icon: const Icon(Icons.login),
                label: Text(l.signInGoogle),
                onPressed: _busy
                    ? null
                    : () => _run(() => signInWithGoogle(store)),
              ),
              const SizedBox(height: 16),
              Text(l.orEmail, textAlign: TextAlign.center),
              const SizedBox(height: 8),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l.email),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _password,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(labelText: l.password),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _busy
                          ? null
                          : () => _run(
                              () => createWithEmail(
                                store,
                                email(),
                                _password.text,
                              ),
                            ),
                      child: Text(l.createAccount),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.tonal(
                      onPressed: _busy
                          ? null
                          : () => _run(
                              () => signInWithEmail(
                                store,
                                email(),
                                _password.text,
                              ),
                            ),
                      child: Text(l.signIn),
                    ),
                  ),
                ],
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => _run(
                        () => resetPassword(
                          email(),
                          Localizations.localeOf(context).languageCode,
                        ),
                        l.resetSent,
                      ),
                child: Text(l.forgotPassword),
              ),
              if (_busy) const Center(child: CircularProgressIndicator()),
            ],
          ),
        );
      },
    );
  }
}

/// Enter a code we handed out: its card flips in (see redeemCode).
class _Code extends StatefulWidget {
  const _Code();

  @override
  State<_Code> createState() => _CodeState();
}

class _CodeState extends State<_Code> {
  final _field = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  Future<void> _redeem() async {
    final l = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    setState(() => _busy = true);
    try {
      final card = await redeemCode(store, _field.text);
      _field.clear();
      if (card == null) {
        messenger.showSnackBar(SnackBar(content: Text(l.codeDone)));
      } else {
        await navigator.push(
          MaterialPageRoute<void>(
            builder: (_) => RewardScreen(title: l.codeGift, card: card),
          ),
        );
      }
    } on CodeException catch (e) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(switch (e.error) {
            CodeError.unknown => l.codeUnknown,
            CodeError.expired => l.codeExpired,
            CodeError.used => l.codeUsed,
            CodeError.offline => l.accountError,
          }),
        ),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return Row(
      children: [
        IconButton.filledTonal(
          tooltip: l.redeem,
          iconSize: 28,
          onPressed: _busy ? null : _redeem,
          icon: const Icon(Icons.check),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: TextField(
            controller: _field,
            autocorrect: false,
            decoration: InputDecoration(labelText: l.enterCode),
            onSubmitted: (_) => _busy ? null : _redeem(),
          ),
        ),
      ],
    );
  }
}
