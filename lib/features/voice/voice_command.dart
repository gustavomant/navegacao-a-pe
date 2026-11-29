/// Commands understood by the voice assistant (pt-BR).
enum VoiceCommand {
  goToDestination,
  goToPlace,
  safest,
  accessible,
  fastest,
  start,
  alternative,
  continueRoute,
  seat,
  bus,
  stop,
  toggleTheme,
  help,
  unknown;

  static VoiceCommand parse(String raw) {
    final text = _normalize(raw);
    bool has(List<String> words) => words.any(text.contains);

    if (has(['ajuda', 'o que posso', 'comandos'])) {
      return help;
    }
    if (placeOf(raw) != null) {
      return goToPlace;
    }
    if (has(['alternativ', 'outra rota', 'outro caminho'])) {
      return alternative;
    }
    if (has(['continu', 'seguir assim', 'pode seguir'])) {
      return continueRoute;
    }
    if (has(['sentad', 'lotad', 'vazio', 'lugar'])) {
      return seat;
    }
    if (has(['onibus', 'busao', 'transporte'])) {
      return bus;
    }
    if (has(['rampa', 'escada', 'acessiv', 'ladeira', 'cadeira', 'plan'])) {
      return accessible;
    }
    if (has(['segur', 'ilumin', 'noturn', 'clar', 'movimentad'])) {
      return safest;
    }
    if (has(['rapid', 'curt', 'pressa'])) {
      return fastest;
    }
    if (has(['inici', 'comec', 'vamos', 'partiu', 'navega'])) {
      return start;
    }
    if (has(['parar', 'encerr', 'cancel', 'sair', 'inicio'])) {
      return stop;
    }
    if (has(['tema', 'modo escuro', 'modo claro', 'noite', 'dia'])) {
      return toggleTheme;
    }
    if (has([
      'ir para',
      'leve',
      'rota',
    ])) {
      return goToDestination;
    }
    return unknown;
  }

  /// Scenario id named in [raw] ("ir para Itaquera" → `itaquera`).
  static String? placeOf(String raw) {
    final text = ' ${_normalize(raw)} ';
    // Saved destinations of the demo (the user is always at UFABC).
    const places = {
      'ufabc': ['mateus', 'terminal'],
      'saladino': ['saladino', 'estacao'],
      'celsoDaniel': ['celso daniel', 'parque celso'],
      'crianca': ['crianca'],
      'teatro': ['teatro'],
      'grandPlaza': ['grand plaza', 'shopping'],
    };
    for (final MapEntry(:key, :value) in places.entries) {
      if (value.any(text.contains)) {
        return key;
      }
    }
    return null;
  }

  static String _normalize(String input) {
    const from = 'áàâãäéèêëíìîïóòôõöúùûüç';
    const to = 'aaaaaeeeeiiiiooooouuuuc';
    final buffer = StringBuffer();
    for (final char in input.toLowerCase().split('')) {
      final index = from.indexOf(char);
      buffer.write(index >= 0 ? to[index] : char);
    }
    return buffer.toString();
  }
}
