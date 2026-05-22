import 'package:flutter_test/flutter_test.dart';
import 'package:ui_theme/ui_theme.dart';

void main() {
  test('AppColors has light and dark theme', () {
    expect(AppColors.lightPrimary, isNotNull);
    expect(AppColors.darkPrimary, isNotNull);
  });
}
