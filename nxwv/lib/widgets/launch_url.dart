import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class LaunchUrl extends StatefulWidget {
  const LaunchUrl({
    super.key,
    required this.urlScheme,
    required this.urlHost,
    required this.urlPath,
    required this.child,
  });

  final String urlScheme;
  final String urlHost;
  final String urlPath;

  final Widget child;

  @override
  State<LaunchUrl> createState() => _LaunchUrlState();
}

class _LaunchUrlState extends State<LaunchUrl> {
  Future<void> _launchInBrowser(Uri url) async {
    if (!await launchUrl(url, mode: LaunchMode.externalApplication)) {
      throw Exception('Could not launch $url');
    }
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        final Uri launchLink = Uri(
          // https://www.instagram.com/copilotapp.pro/
          // scheme: 'https',
          // host: 'instagram.com',
          // path: 'copilotapp.pro/',
          scheme: widget.urlScheme,
          host: widget.urlHost,
          path: widget.urlPath,
        );

        setState(() {
          _launchInBrowser(launchLink);
        });
      },

      child: widget.child,
    );
  }
}
