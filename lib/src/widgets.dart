import 'dart:convert';

import 'package:flutter/material.dart';

import 'api_client.dart';
import 'theme.dart';

class MosaicCard extends StatelessWidget {
  const MosaicCard(
      {super.key,
      required this.child,
      this.padding = const EdgeInsets.all(18)});
  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: MosaicColors.surface,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: MosaicColors.border),
        ),
        child: child,
      );
}

class Eyebrow extends StatelessWidget {
  const Eyebrow(this.label, {super.key});
  final String label;

  @override
  Widget build(BuildContext context) => Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: MosaicColors.cyan,
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: 1.4,
        ),
      );
}

class FeatureTile extends StatelessWidget {
  const FeatureTile(
      {super.key,
      required this.title,
      required this.subtitle,
      required this.icon,
      required this.onTap,
      this.trailing});
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) => Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: MosaicColors.surface,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: MosaicColors.border),
            ),
            child: Row(children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: MosaicColors.cyan.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: MosaicColors.cyan, size: 22),
              ),
              const SizedBox(width: 14),
              Expanded(
                  child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                    Text(title,
                        style: const TextStyle(
                            fontSize: 15, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 4),
                    Text(subtitle,
                        style: const TextStyle(
                            color: MosaicColors.muted,
                            fontSize: 12,
                            height: 1.35)),
                  ])),
              trailing ??
                  const Icon(Icons.chevron_right, color: MosaicColors.muted),
            ]),
          ),
        ),
      );
}

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(
      {super.key, required this.label, required this.onPressed, this.icon});
  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: 52,
        child: FilledButton.icon(
          onPressed: onPressed,
          icon: Icon(icon ?? Icons.arrow_forward_rounded),
          label:
              Text(label, style: const TextStyle(fontWeight: FontWeight.w800)),
          style: FilledButton.styleFrom(
            backgroundColor: MosaicColors.cyan,
            foregroundColor: MosaicColors.background,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
      );
}

class ApiDataPanel extends StatefulWidget {
  const ApiDataPanel(
      {super.key,
      required this.api,
      required this.endpoint,
      this.label = 'Refresh data'});
  final ApiClient api;
  final String endpoint;
  final String label;

  @override
  State<ApiDataPanel> createState() => _ApiDataPanelState();
}

class _ApiDataPanelState extends State<ApiDataPanel> {
  bool _loading = false;
  String? _error;
  Object? _data;

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final result = await widget.api.getJson(widget.endpoint);
      if (mounted) setState(() => _data = result);
    } catch (error) {
      if (mounted) setState(() => _error = error.toString());
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          OutlinedButton.icon(
            onPressed: _loading ? null : _load,
            icon: _loading
                ? const SizedBox(
                    width: 16,
                    height: 16,
                    child: CircularProgressIndicator(strokeWidth: 2))
                : const Icon(Icons.cloud_download_outlined),
            label: Text(_loading ? 'Loading…' : widget.label),
          ),
          if (_error != null) ...[
            const SizedBox(height: 10),
            Text(_error!, style: const TextStyle(color: Color(0xFFF87171))),
          ],
          if (_data != null) ...[
            const SizedBox(height: 12),
            Container(
              constraints: const BoxConstraints(maxHeight: 240),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                  color: const Color(0xFF0A1119),
                  borderRadius: BorderRadius.circular(12)),
              child: SingleChildScrollView(
                child: SelectableText(
                  const JsonEncoder.withIndent('  ').convert(_data),
                  style: const TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 11,
                      color: MosaicColors.muted),
                ),
              ),
            ),
          ],
        ],
      );
}

class ScreenScaffold extends StatelessWidget {
  const ScreenScaffold(
      {super.key, required this.title, required this.child, this.subtitle});
  final String title;
  final String? subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(title,
                style: const TextStyle(fontWeight: FontWeight.w800))),
        body: SafeArea(
          top: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
            children: [
              if (subtitle != null) ...[
                Text(subtitle!,
                    style: const TextStyle(
                        color: MosaicColors.muted, height: 1.5)),
                const SizedBox(height: 20),
              ],
              child,
            ],
          ),
        ),
      );
}
