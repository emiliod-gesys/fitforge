import 'package:fitforge/services/bluegym_shorts.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('parseBluegymShortIds solo toma la estantería de shorts', () {
    const page = '''
      {"videoId":"abcdefghijk"}
      "shorts-shelf-item-5qILLLRc2iw"
      "shorts-shelf-item-5qILLLRc2iw"
      "shorts-shelf-item--5iEJG2CS60"
      "entityId":"shorts-shelf-item-nope"
    ''';

    expect(
      parseBluegymShortIds(page),
      ['5qILLLRc2iw', '-5iEJG2CS60'],
    );
  });

  test('pickBluegymShort no repite el short que ya está en pantalla', () {
    const ids = ['aaaaaaaaaaa', 'bbbbbbbbbbb', 'ccccccccccc'];

    expect(
      pickBluegymShort(ids, except: 'aaaaaaaaaaa', nextIndex: (_) => 0),
      'bbbbbbbbbbb',
    );
    expect(pickBluegymShort(const [], nextIndex: (_) => 0), isNull);
    expect(
      pickBluegymShort(
        const ['aaaaaaaaaaa'],
        except: 'aaaaaaaaaaa',
        nextIndex: (_) => 0,
      ),
      'aaaaaaaaaaa',
    );
  });

  test('el embed es el reproductor oficial y declara su origen', () {
    final uri = bluegymShortEmbedUri('5qILLLRc2iw');
    expect(uri.host, 'www.youtube.com');
    expect(uri.path, '/embed/5qILLLRc2iw');
    expect(uri.queryParameters['autoplay'], '1');
    expect(uri.queryParameters['playlist'], '5qILLLRc2iw');
    expect(uri.queryParameters['origin'], bluegymEmbedOrigin);

    final html = bluegymShortEmbedHtml('5qILLLRc2iw');
    expect(html, contains('strict-origin-when-cross-origin'));
    expect(html, contains('playShort'));
    expect(html, contains('5qILLLRc2iw'));
    expect(html, contains(bluegymEmbedOrigin));
  });
}
