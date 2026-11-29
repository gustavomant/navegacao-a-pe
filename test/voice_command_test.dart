import 'package:caminhar/features/voice/voice_command.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('place names select a scenario', () {
    expect(VoiceCommand.placeOf('ir para São Mateus'), 'ufabc');
    expect(VoiceCommand.placeOf('me leva ao terminal'), 'ufabc');
    expect(VoiceCommand.placeOf('se puder, rota mais segura'), isNull);
    expect(VoiceCommand.placeOf('ir para a estação Saladino'), 'saladino');
    expect(VoiceCommand.placeOf('me leva ao teatro'), 'teatro');
    expect(VoiceCommand.placeOf('parque da criança'), 'crianca');
    expect(VoiceCommand.placeOf('parque Celso Daniel'), 'celsoDaniel');
    expect(VoiceCommand.placeOf('ir ao shopping'), 'grandPlaza');
    expect(VoiceCommand.parse('ir para São Mateus'), VoiceCommand.goToPlace);
    expect(VoiceCommand.parse('rota mais segura'), VoiceCommand.safest);
    expect(VoiceCommand.parse('ônibus'), VoiceCommand.bus);
  });
}
