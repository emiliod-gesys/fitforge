import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_tokens.dart';

class ForgenSocialLink {
  final String label;
  final String asset;
  final String url;

  const ForgenSocialLink({
    required this.label,
    required this.asset,
    required this.url,
  });
}

/// Accesos a las redes de FORGEN.
abstract final class ForgenSocialLinks {
  static const links = <ForgenSocialLink>[
    ForgenSocialLink(
      label: 'Instagram',
      asset: 'assets/images/social/instagram.png',
      url: 'https://www.instagram.com/forgen.app/',
    ),
    ForgenSocialLink(
      label: 'Facebook',
      asset: 'assets/images/social/facebook.png',
      url: 'https://www.facebook.com/profile.php?id=61593269019196',
    ),
    ForgenSocialLink(
      label: 'TikTok',
      asset: 'assets/images/social/tiktok.webp',
      url: 'https://www.tiktok.com/@forgen.app',
    ),
  ];

  static Future<void> open(ForgenSocialLink link) async {
    final uri = Uri.parse(link.url);
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }
}

class ForgenSocialLinksRow extends StatelessWidget {
  final String title;

  const ForgenSocialLinksRow({super.key, required this.title});

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(
          title,
          style: const TextStyle(
            color: AppColors.textMuted,
            fontSize: 12,
            fontWeight: FontWeight.w700,
            letterSpacing: 0.3,
          ),
        ),
        const SizedBox(height: AppTokens.space8),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = 0; i < ForgenSocialLinks.links.length; i++) ...[
              if (i > 0) const SizedBox(width: 14),
              _SocialIcon(link: ForgenSocialLinks.links[i]),
            ],
          ],
        ),
      ],
    );
  }
}

class _SocialIcon extends StatelessWidget {
  final ForgenSocialLink link;

  const _SocialIcon({required this.link});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: link.label,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () => ForgenSocialLinks.open(link),
          customBorder: const CircleBorder(),
          child: Ink(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: AppColors.border),
            ),
            child: ClipOval(
              child: Image.asset(
                link.asset,
                width: 40,
                height: 40,
                fit: BoxFit.cover,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
