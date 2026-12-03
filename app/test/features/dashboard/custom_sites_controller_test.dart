import 'package:flutter_test/flutter_test.dart';
import 'package:resource_sentinel/features/dashboard/application/custom_sites_controller.dart';

void main() {
  group('CustomSitesController.normalizeUrl', () {
    test('无协议自动补 https://', () {
      expect(CustomSitesController.normalizeUrl('www.douyin.com'),
          'https://www.douyin.com');
    });

    test('已有协议保持不变', () {
      expect(CustomSitesController.normalizeUrl('http://a.com'),
          'http://a.com');
      expect(CustomSitesController.normalizeUrl('https://a.com/x'),
          'https://a.com/x');
    });

    test('去除首尾空白', () {
      expect(CustomSitesController.normalizeUrl('  www.a.com  '),
          'https://www.a.com');
      expect(CustomSitesController.normalizeUrl(''), '');
    });
  });

  group('CustomSitesController.isValidUrl', () {
    test('合法 https 主机', () {
      expect(CustomSitesController.isValidUrl('https://www.douyin.com'), isTrue);
    });

    test('主机无点不合法', () {
      expect(CustomSitesController.isValidUrl('https://localhost'), isFalse);
    });

    test('含空格不合法', () {
      expect(CustomSitesController.isValidUrl('https://a b.com'), isFalse);
    });

    test('非 http 协议不合法', () {
      expect(CustomSitesController.isValidUrl('ftp://a.com'), isFalse);
      expect(CustomSitesController.isValidUrl('javascript://alert'), isFalse);
    });
  });
}
