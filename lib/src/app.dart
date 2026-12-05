import 'package:flutter/material.dart';

import 'api_client.dart';
import 'feature_catalog.dart';
import 'screens.dart';
import 'theme.dart';
import 'widgets.dart';

class MosaicRoot extends StatefulWidget {
  const MosaicRoot({super.key, required this.api});
  final ApiClient api;

  @override
  State<MosaicRoot> createState() => _MosaicRootState();
}

class _MosaicRootState extends State<MosaicRoot> {
  bool? _signedIn;
  bool _isGuest = false;

  @override
  void initState() {
    super.initState();
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final active = await widget.api.hasSession;
    final guest = await widget.api.guestId != null;
    if (mounted) {
      setState(() {
        _signedIn = active;
        _isGuest = guest;
      });
    }
  }

  void _onSignedIn({required bool guest}) => setState(() {
        _signedIn = true;
        _isGuest = guest;
      });

  Future<void> _logout() async {
    await widget.api.clearSession();
    if (mounted) {
      setState(() {
        _signedIn = false;
        _isGuest = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_signedIn == null) {
      return const Scaffold(
        body:
            Center(child: CircularProgressIndicator(color: MosaicColors.cyan)),
      );
    }
    if (!_signedIn!) {
      return SignInScreen(api: widget.api, onSignedIn: _onSignedIn);
    }
    return MosaicShell(api: widget.api, isGuest: _isGuest, onLogout: _logout);
  }
}

class MosaicShell extends StatefulWidget {
  const MosaicShell(
      {super.key,
      required this.api,
      required this.isGuest,
      required this.onLogout});
  final ApiClient api;
  final bool isGuest;
  final Future<void> Function() onLogout;

  @override
  State<MosaicShell> createState() => _MosaicShellState();
}

class _MosaicShellState extends State<MosaicShell> {
  int _tab = 0;

  void _open(FeatureSpec feature) {
    if (feature.title == 'Daily puzzle') {
      _push(const DailyPuzzleScreen());
      return;
    }
    if (feature.title == 'Puzzle Rush') {
      _push(PuzzleRushScreen(api: widget.api));
      return;
    }
    if (feature.title == 'Mini Mates') {
      _push(const MiniMatesScreen());
      return;
    }
    _push(FeatureScreen(api: widget.api, feature: feature));
  }

  void _push(Widget screen) => Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => screen),
      );

  @override
  Widget build(BuildContext context) {
    final pages = <Widget>[
      HomeDashboard(
          api: widget.api,
          onOpen: _open,
          onNewGame: () => _push(NewGameScreen(api: widget.api))),
      SectionTab(
          title: 'Puzzles',
          eyebrow: 'Train every day',
          subtitle:
              'Sharpen your tactics with focused daily and custom training.',
          features: puzzleFeatures,
          onOpen: _open),
      NearbyTab(api: widget.api),
      SectionTab(
          title: 'Community',
          eyebrow: 'Belong',
          subtitle: 'Meet players, join clubs and follow tournaments.',
          features: communityFeatures,
          onOpen: _open),
      MenuTab(
          api: widget.api,
          isGuest: widget.isGuest,
          onOpen: _open,
          onLogout: widget.onLogout),
    ];
    return Scaffold(
      body: IndexedStack(index: _tab, children: pages),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Container(
          padding: const EdgeInsets.fromLTRB(5, 6, 5, 5),
          decoration: const BoxDecoration(
            color: Color(0xFF0F172A),
            border: Border(top: BorderSide(color: Color(0xFF1E2D3D))),
          ),
          child: Row(children: [
            _NavigationItem(
                label: 'HOME',
                icon: Icons.home_outlined,
                selected: _tab == 0,
                onTap: () => setState(() => _tab = 0)),
            _NavigationItem(
                label: 'PUZZLES',
                icon: Icons.extension_outlined,
                selected: _tab == 1,
                onTap: () => setState(() => _tab = 1)),
            _NavigationItem(
                label: 'NEARBY',
                icon: Icons.location_on_outlined,
                selected: _tab == 2,
                onTap: () => setState(() => _tab = 2)),
            _NavigationItem(
                label: 'COMMUNITY',
                icon: Icons.groups_outlined,
                selected: _tab == 3,
                onTap: () => setState(() => _tab = 3)),
            _NavigationItem(
                label: 'MENU',
                icon: Icons.menu,
                selected: _tab == 4,
                onTap: () => setState(() => _tab = 4)),
          ]),
        ),
      ),
    );
  }
}

class _NavigationItem extends StatelessWidget {
  const _NavigationItem(
      {required this.label,
      required this.icon,
      required this.selected,
      required this.onTap});
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Expanded(
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(14),
          child: Container(
            height: 56,
            margin: const EdgeInsets.symmetric(horizontal: 2),
            decoration: BoxDecoration(
              color: selected ? const Color(0xFF132A38) : Colors.transparent,
              borderRadius: BorderRadius.circular(14),
            ),
            child:
                Column(mainAxisAlignment: MainAxisAlignment.center, children: [
              Icon(icon,
                  size: 21,
                  color:
                      selected ? MosaicColors.cyan : const Color(0xFF94A4B8)),
              const SizedBox(height: 3),
              Text(label,
                  style: TextStyle(
                      fontSize: 9,
                      fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                      letterSpacing: .45,
                      color: selected
                          ? MosaicColors.cyan
                          : const Color(0xFF94A4B8))),
            ]),
          ),
        ),
      );
}

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key, required this.api, required this.onSignedIn});
  final ApiClient api;
  final void Function({required bool guest}) onSignedIn;

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _username = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _code = TextEditingController();
  bool _register = false;
  bool _waitingForCode = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _username.dispose();
    _email.dispose();
    _password.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (_waitingForCode) {
        await widget.api.verifyRegistration(_email.text, _code.text);
        widget.onSignedIn(guest: false);
      } else if (_register) {
        await widget.api.register(
            username: _username.text,
            email: _email.text,
            password: _password.text);
        if (mounted) setState(() => _waitingForCode = true);
      } else {
        await widget.api.login(_username.text, _password.text);
        widget.onSignedIn(guest: false);
      }
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _guest() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.api.guestLogin();
      widget.onSignedIn(guest: true);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Stack(children: [
          Positioned(
              top: -190,
              right: -100,
              child: Container(
                  width: 360,
                  height: 360,
                  decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: MosaicColors.cyan.withValues(alpha: .07)))),
          SafeArea(
              child: Center(
                  child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Center(
                        child: Container(
                      width: 82,
                      height: 82,
                      decoration: BoxDecoration(
                          color: const Color(0xFF10202A),
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(color: const Color(0xFF1F4651))),
                      child: Padding(
                          padding: const EdgeInsets.all(13),
                          child: Image.asset('assets/brand/mosaic_logo.png',
                              fit: BoxFit.contain)),
                    )),
                    const SizedBox(height: 22),
                    const Text('MOSAIC',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                            fontSize: 26,
                            letterSpacing: 4,
                            fontWeight: FontWeight.w900)),
                    const SizedBox(height: 8),
                    Text(
                        _waitingForCode
                            ? 'Enter the verification code sent to your email.'
                            : 'Play, learn and connect through chess.',
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: MosaicColors.muted)),
                    const SizedBox(height: 30),
                    MosaicCard(
                        child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                          Eyebrow(_waitingForCode
                              ? 'Verify account'
                              : _register
                                  ? 'Create account'
                                  : 'Welcome back'),
                          const SizedBox(height: 16),
                          if (_register && !_waitingForCode) ...[
                            TextField(
                                controller: _username,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                    labelText: 'Username',
                                    prefixIcon: Icon(Icons.person_outline))),
                            const SizedBox(height: 12),
                            TextField(
                                controller: _email,
                                keyboardType: TextInputType.emailAddress,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                    labelText: 'Email',
                                    prefixIcon: Icon(Icons.email_outlined))),
                            const SizedBox(height: 12),
                          ] else if (!_waitingForCode) ...[
                            TextField(
                                controller: _username,
                                textInputAction: TextInputAction.next,
                                decoration: const InputDecoration(
                                    labelText: 'Username or email',
                                    prefixIcon: Icon(Icons.person_outline))),
                            const SizedBox(height: 12),
                          ],
                          if (_waitingForCode)
                            TextField(
                                controller: _code,
                                keyboardType: TextInputType.number,
                                decoration: const InputDecoration(
                                    labelText: 'Verification code',
                                    prefixIcon: Icon(Icons.password))),
                          if (!_waitingForCode) ...[
                            TextField(
                                controller: _password,
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                onSubmitted: (_) => _busy ? null : _submit(),
                                decoration: const InputDecoration(
                                    labelText: 'Password',
                                    prefixIcon: Icon(Icons.lock_outline))),
                          ],
                          if (_error != null) ...[
                            const SizedBox(height: 12),
                            Text(_error!,
                                style:
                                    const TextStyle(color: Color(0xFFF87171))),
                          ],
                          const SizedBox(height: 16),
                          PrimaryAction(
                              label: _busy
                                  ? 'Please wait…'
                                  : _waitingForCode
                                      ? 'Verify email'
                                      : _register
                                          ? 'Create account'
                                          : 'Sign in',
                              onPressed: _busy ? null : _submit,
                              icon: _waitingForCode
                                  ? Icons.verified_outlined
                                  : Icons.arrow_forward_rounded),
                          if (!_waitingForCode) ...[
                            const SizedBox(height: 8),
                            TextButton(
                                onPressed: _busy
                                    ? null
                                    : () => setState(() {
                                          _register = !_register;
                                          _error = null;
                                        }),
                                child: Text(_register
                                    ? 'Already have an account? Sign in'
                                    : 'Create an account')),
                          ],
                        ])),
                    if (!_register && !_waitingForCode) ...[
                      const SizedBox(height: 16),
                      Row(children: const [
                        Expanded(child: Divider(color: MosaicColors.border)),
                        Padding(
                            padding: EdgeInsets.symmetric(horizontal: 12),
                            child: Text('OR',
                                style: TextStyle(
                                    color: MosaicColors.muted, fontSize: 11))),
                        Expanded(child: Divider(color: MosaicColors.border))
                      ]),
                      const SizedBox(height: 16),
                      OutlinedButton.icon(
                          onPressed: _busy ? null : _guest,
                          icon: const Icon(Icons.person_add_alt_1),
                          label: const Text('Continue as guest'),
                          style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                              foregroundColor: MosaicColors.text,
                              side:
                                  const BorderSide(color: MosaicColors.border),
                              shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(16)))),
                      const SizedBox(height: 14),
                      const Text(
                          'Guest play is available now. Sign in later to keep your progress across devices.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: MosaicColors.muted,
                              fontSize: 12,
                              height: 1.45)),
                    ],
                  ]),
            ),
          ))),
        ]),
      );
}

class HomeDashboard extends StatelessWidget {
  const HomeDashboard(
      {super.key,
      required this.api,
      required this.onOpen,
      required this.onNewGame});
  final ApiClient api;
  final void Function(FeatureSpec) onOpen;
  final VoidCallback onNewGame;

  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 15, 20, 25),
        children: [
          Row(children: [
            Container(
                width: 42,
                height: 42,
                padding: const EdgeInsets.all(7),
                decoration: BoxDecoration(
                    color: MosaicColors.raised,
                    borderRadius: BorderRadius.circular(14)),
                child: Image.asset('assets/brand/mosaic_logo.png')),
            const SizedBox(width: 11),
            const Expanded(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Text('MOSAIC',
                      style: TextStyle(
                          fontWeight: FontWeight.w900, letterSpacing: 1.7)),
                  Text('Your chess club, everywhere.',
                      style: TextStyle(color: MosaicColors.muted, fontSize: 11))
                ])),
            IconButton(
                onPressed: () => onOpen(menuFeatures.first),
                icon: const Icon(Icons.account_circle_outlined,
                    color: MosaicColors.cyan)),
            IconButton(
                onPressed: () => onOpen(socialFeatures[2]),
                icon: const Icon(Icons.notifications_none,
                    color: MosaicColors.muted)),
          ]),
          const SizedBox(height: 23),
          const Eyebrow('Your next move'),
          const SizedBox(height: 8),
          Text('Ready to play?',
              style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 6),
          const Text(
              'Find a match, train a tactic, or catch up with your chess community.',
              style: TextStyle(color: MosaicColors.muted, height: 1.45)),
          const SizedBox(height: 20),
          MosaicCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(children: [
                      Expanded(
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: const [
                            Eyebrow('Quick play'),
                            SizedBox(height: 7),
                            Text('Play a rated game',
                                style: TextStyle(
                                    fontSize: 19, fontWeight: FontWeight.w800)),
                            SizedBox(height: 5),
                            Text(
                                'Choose your time control and find an opponent.',
                                style: TextStyle(
                                    color: MosaicColors.muted,
                                    fontSize: 12,
                                    height: 1.4))
                          ])),
                      const Icon(Icons.bolt,
                          size: 36, color: MosaicColors.cyan),
                    ]),
                    const SizedBox(height: 17),
                    PrimaryAction(label: 'Start a game', onPressed: onNewGame),
                  ])),
          const SizedBox(height: 16),
          Row(children: [
            Expanded(
                child: _MetricCard(
                    label: 'RAPID RATING',
                    value: '—',
                    icon: Icons.trending_up,
                    onTap: () => onOpen(menuFeatures[1]))),
            const SizedBox(width: 12),
            Expanded(
                child: _MetricCard(
                    label: 'DAILY STREAK',
                    value: '0 days',
                    icon: Icons.local_fire_department,
                    onTap: () => onOpen(puzzleFeatures[0]))),
          ]),
          const SizedBox(height: 22),
          Row(children: [
            const Expanded(
                child: Text('Pick up where you left off',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.w800))),
            TextButton(
                onPressed: () => onOpen(menuFeatures[2]),
                child: const Text('History'))
          ]),
          FeatureTile(
              title: 'Daily puzzle',
              subtitle: 'One fresh position. A little sharper every day.',
              icon: Icons.extension,
              onTap: () => onOpen(puzzleFeatures[0]),
              trailing: const Icon(Icons.arrow_forward,
                  color: MosaicColors.cyan, size: 19)),
          const SizedBox(height: 10),
          FeatureTile(
              title: 'Play a bot',
              subtitle: 'Practice at your own pace against a chess engine.',
              icon: Icons.smart_toy_outlined,
              onTap: () => onOpen(menuFeatures[3])),
          const SizedBox(height: 22),
          MosaicCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                const Eyebrow('Recent games'),
                const SizedBox(height: 8),
                const Text('Your games will appear here.',
                    style: TextStyle(color: MosaicColors.muted)),
                const SizedBox(height: 10),
                ApiDataPanel(
                    api: api,
                    endpoint: 'api/games/history',
                    label: 'Load game history'),
              ])),
        ],
      ));
}

class _MetricCard extends StatelessWidget {
  const _MetricCard(
      {required this.label,
      required this.value,
      required this.icon,
      required this.onTap});
  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: MosaicCard(
          padding: const EdgeInsets.all(14),
          child:
              Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(icon, color: MosaicColors.cyan, size: 19),
            const SizedBox(height: 11),
            Text(value,
                style:
                    const TextStyle(fontSize: 21, fontWeight: FontWeight.w800)),
            const SizedBox(height: 3),
            Text(label,
                style: const TextStyle(
                    color: MosaicColors.muted,
                    fontSize: 9,
                    letterSpacing: .8,
                    fontWeight: FontWeight.w700)),
          ])));
}

class SectionTab extends StatelessWidget {
  const SectionTab(
      {super.key,
      required this.title,
      required this.eyebrow,
      required this.subtitle,
      required this.features,
      required this.onOpen});
  final String title;
  final String eyebrow;
  final String subtitle;
  final List<FeatureSpec> features;
  final void Function(FeatureSpec) onOpen;

  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
              children: [
            Eyebrow(eyebrow),
            const SizedBox(height: 7),
            Text(title, style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 7),
            Text(subtitle,
                style:
                    const TextStyle(color: MosaicColors.muted, height: 1.45)),
            const SizedBox(height: 21),
            ...features.map((feature) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FeatureTile(
                    title: feature.title,
                    subtitle: feature.subtitle,
                    icon: feature.icon,
                    onTap: () => onOpen(feature)))),
          ]));
}

class MenuTab extends StatelessWidget {
  const MenuTab(
      {super.key,
      required this.api,
      required this.isGuest,
      required this.onOpen,
      required this.onLogout});
  final ApiClient api;
  final bool isGuest;
  final void Function(FeatureSpec) onOpen;
  final Future<void> Function() onLogout;

  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 28),
              children: [
            const Eyebrow('MOSAIC'),
            Text('More', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 7),
            const Text('Your profile, preferences and all the rest.',
                style: TextStyle(color: MosaicColors.muted)),
            const SizedBox(height: 18),
            MosaicCard(
                child: Row(children: [
              const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFF17303A),
                  child: Icon(Icons.person_outline, color: MosaicColors.cyan)),
              const SizedBox(width: 13),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(isGuest ? 'Guest player' : 'Chess player',
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    Text(
                        isGuest
                            ? 'Sign in to sync your progress'
                            : 'Account and ratings',
                        style: const TextStyle(
                            color: MosaicColors.muted, fontSize: 12))
                  ])),
              const Icon(Icons.chevron_right, color: MosaicColors.muted),
            ])),
            const SizedBox(height: 20),
            ...menuFeatures.map((feature) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: FeatureTile(
                    title: feature.title,
                    subtitle: feature.subtitle,
                    icon: feature.icon,
                    onTap: () => onOpen(feature)))),
            if (isGuest) ...[
              const SizedBox(height: 8),
              const MosaicCard(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Eyebrow('Guest mode'),
                    SizedBox(height: 8),
                    Text(
                        'Your guest session is saved on this device. Create an account to keep your games and training across devices.',
                        style:
                            TextStyle(color: MosaicColors.muted, height: 1.45))
                  ])),
            ],
            const SizedBox(height: 15),
            OutlinedButton.icon(
                onPressed: () => _confirmLogout(context, onLogout),
                icon: const Icon(Icons.logout),
                label: const Text('Sign out'),
                style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFFFF8585),
                    side: const BorderSide(color: Color(0xFF54333A)),
                    minimumSize: const Size.fromHeight(50))),
            const SizedBox(height: 12),
            const Center(
                child: Text('MOSAIC • Built for your next move',
                    style: TextStyle(color: MosaicColors.muted, fontSize: 11))),
          ]));
}

Future<void> _confirmLogout(
    BuildContext context, Future<void> Function() logout) async {
  final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
            backgroundColor: MosaicColors.surface,
            title: const Text('Sign out?'),
            content: const Text(
                'Your local session will be cleared from this device.'),
            actions: [
              TextButton(
                  onPressed: () => Navigator.pop(context, false),
                  child: const Text('Cancel')),
              FilledButton(
                  onPressed: () => Navigator.pop(context, true),
                  child: const Text('Sign out'))
            ],
          ));
  if (confirm == true) await logout();
}

class NearbyTab extends StatelessWidget {
  const NearbyTab({super.key, required this.api});
  final ApiClient api;

  @override
  Widget build(BuildContext context) => SafeArea(
          child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 25),
              children: [
            const Eyebrow('Find your people'),
            Text('Nearby', style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 7),
            const Text(
                'Location sharing is optional and only enabled when you choose to appear.',
                style: TextStyle(color: MosaicColors.muted, height: 1.45)),
            const SizedBox(height: 18),
            MosaicCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  Container(
                      height: 180,
                      width: double.infinity,
                      decoration: BoxDecoration(
                          gradient: const LinearGradient(
                              colors: [Color(0xFF0E2632), Color(0xFF101A26)]),
                          borderRadius: BorderRadius.circular(15)),
                      child: const Center(
                          child: Icon(Icons.location_on_outlined,
                              size: 50, color: MosaicColors.cyan))),
                  const SizedBox(height: 15),
                  const Text('Be visible to nearby players',
                      style:
                          TextStyle(fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 5),
                  const Text(
                      'Your approximate location is used only while this feature is on.',
                      style: TextStyle(color: MosaicColors.muted, height: 1.4)),
                  const SizedBox(height: 10),
                  ApiDataPanel(
                      api: api,
                      endpoint: 'api/nearby/players',
                      label: 'Find nearby players'),
                ])),
            const SizedBox(height: 12),
            const Text('MOSAIC never shares your precise location publicly.',
                textAlign: TextAlign.center,
                style: TextStyle(color: MosaicColors.muted, fontSize: 11)),
          ]));
}

class FeatureScreen extends StatelessWidget {
  const FeatureScreen({super.key, required this.api, required this.feature});
  final ApiClient api;
  final FeatureSpec feature;

  @override
  Widget build(BuildContext context) => ScreenScaffold(
        title: feature.title,
        subtitle: feature.subtitle,
        child:
            Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          MosaicCard(
              padding: const EdgeInsets.all(24),
              child: Column(children: [
                Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                        color: MosaicColors.cyan.withValues(alpha: .1),
                        borderRadius: BorderRadius.circular(23)),
                    child:
                        Icon(feature.icon, size: 34, color: MosaicColors.cyan)),
                const SizedBox(height: 14),
                Text(feature.title,
                    style: const TextStyle(
                        fontSize: 20, fontWeight: FontWeight.w800),
                    textAlign: TextAlign.center),
                const SizedBox(height: 7),
                Text(feature.subtitle,
                    style: const TextStyle(
                        color: MosaicColors.muted, height: 1.45),
                    textAlign: TextAlign.center),
              ])),
          if (feature.endpoint != null) ...[
            const SizedBox(height: 14),
            MosaicCard(
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                  const Eyebrow('Live data'),
                  const SizedBox(height: 7),
                  const Text(
                      'Connect to your MOSAIC account to load current information.'),
                  const SizedBox(height: 11),
                  ApiDataPanel(api: api, endpoint: feature.endpoint!),
                ])),
          ],
          const SizedBox(height: 14),
          const MosaicCard(
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                Eyebrow('On this screen'),
                SizedBox(height: 8),
                Text(
                    'This feature is being ported from the Android app. The Flutter shell, account session and REST connection are active; this section will be filled in with its matching controls and states.',
                    style: TextStyle(color: MosaicColors.muted, height: 1.5)),
              ])),
        ]),
      );
}
