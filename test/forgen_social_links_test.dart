import 'package:fitforge/widgets/profile/forgen_social_links.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('las redes de FORGEN apuntan a los perfiles oficiales', () {
    expect(
      ForgenSocialLinks.links.map((link) => link.url).toList(),
      [
        'https://www.instagram.com/forgen.app/',
        'https://www.facebook.com/profile.php?id=61593269019196',
        'https://www.tiktok.com/@forgen.app',
      ],
    );
  });
}
