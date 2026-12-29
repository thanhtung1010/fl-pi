import 'package:fl_pi/fl_pi.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test(
    'fl_pi umbrella re-exports base, core, and all 3 standalone packages',
    () {
      expect(PiTheme.light().preset, PiPreset.modern);
      expect(piFuzzyScore('Command', 'cmd'), greaterThan(0));
      expect(sanitizePiOtpText('12a34', PiOtpInputType.numeric), '1234');
      expect(clampPiRateCount(5), 5);
      expect(encodePiQrMatrix('fl-pi').size, greaterThanOrEqualTo(21));
      expect(PiWatermarkConstants.defaultAngleDegrees, -22);
      expect(PiTransferConstants.defaultSourceTitle, 'Source');
      expect(piFormatScheduleHour(9), '09:00');
      expect(PiTourConstants.defaultFinishText, 'Finish');
      expect(isSafePiEditorUrl('https://fl-pi.dev'), isTrue);
    },
  );
}
