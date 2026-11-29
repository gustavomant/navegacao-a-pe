// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Portuguese (`pt`).
class AppLocalizationsPt extends AppLocalizations {
  AppLocalizationsPt([String locale = 'pt']) : super(locale);

  @override
  String get appTitle => 'Maps · protótipo IHC';

  @override
  String activeProfileSemantics(String name) {
    return 'Perfil ativo: $name. Toque para editar.';
  }

  @override
  String get arrivedTitle => 'Você chegou!';

  @override
  String arrivedBody(String place) {
    return '$place. Bom proveito!';
  }

  @override
  String attrBusy(String level) {
    return 'Movimento $level';
  }

  @override
  String attrLit(int percent) {
    return '$percent% iluminada';
  }

  @override
  String attrSlope(int percent) {
    return 'Inclinação até $percent%';
  }

  @override
  String get attrStairs => 'Tem escadas';

  @override
  String get attrNoStairs => 'Sem escadas';

  @override
  String get audioToggle => 'Áudio';

  @override
  String get hapticsToggle => 'Vibração';

  @override
  String get endNavigation => 'Encerrar';

  @override
  String get automationTitle => 'Automação';

  @override
  String get back => 'Voltar';

  @override
  String get close => 'Fechar';

  @override
  String get cancel => 'Cancelar';

  @override
  String get send => 'Enviar';

  @override
  String get done => 'Concluir';

  @override
  String busTitle(int minutes) {
    return 'A pé + transporte público · $minutes min';
  }

  @override
  String busStopLine(String place) {
    return 'Ponto perto de $place · 3 min a pé';
  }

  @override
  String get busAlert => 'Avisar quando estiver chegando';

  @override
  String busAlertSet(String line) {
    return 'Vamos avisar quando o $line estiver chegando';
  }

  @override
  String busAlertSpeech(String line, String description, int minutes) {
    return 'O ônibus $line, $description, chega em $minutes minutos.';
  }

  @override
  String get busColorWhiteRedBlue => 'branco com faixas vermelha e azul';

  @override
  String get busColorGreenWhite =>
      'branco com verde, articulado, com hastes no teto';

  @override
  String get busColorBlueSilver => 'azul com prata, articulado';

  @override
  String get busIllustrativeNote =>
      'Linhas e horários ilustrativos para o protótipo. Fotos reais do Wikimedia Commons.';

  @override
  String get changeProfile => 'Trocar perfil';

  @override
  String get continueRoute => 'Continuar';

  @override
  String get seeAlternative => 'Ver alternativa';

  @override
  String get criteriaTitle => 'O que importa para você';

  @override
  String get criteriaLit => 'Priorizar ruas iluminadas';

  @override
  String get criteriaLitSubtitle =>
      'Usa dados de iluminação pública quando existem';

  @override
  String get criteriaBusy => 'Preferir ruas movimentadas';

  @override
  String get criteriaBusySubtitle => 'Comércio aberto e mais pessoas por perto';

  @override
  String get criteriaStairs => 'Evitar escadas';

  @override
  String get criteriaStairsSubtitle =>
      'Para cadeira de rodas, carrinho ou mala';

  @override
  String get criteriaSlope => 'Inclinação máxima';

  @override
  String get criteriaExtraTime => 'Tempo extra aceitável';

  @override
  String get demoTitle => 'Menu do apresentador';

  @override
  String get demoHome => 'Início';

  @override
  String get demoRoutes => 'Rotas';

  @override
  String get demoProfile => 'Editor de perfil';

  @override
  String get demoOrientation => 'Orientação inicial';

  @override
  String get demoNavigation => 'Navegação';

  @override
  String get demoWarning => 'Aviso sem dados';

  @override
  String get demoBus => 'Ônibus';

  @override
  String get demoClockNight => 'Simular 21:40';

  @override
  String get demoClockDay => 'Simular 14:10';

  @override
  String get destinationUfabc => 'UFABC – Campus Santo André';

  @override
  String distanceKm(String value) {
    return '$value km';
  }

  @override
  String distanceMeters(int meters) {
    return '$meters m';
  }

  @override
  String etaLine(String distance, String time) {
    return '$distance · chegada $time';
  }

  @override
  String gapNotice(int meters) {
    return 'Sem dados de iluminação e calçada em $meters m deste trajeto';
  }

  @override
  String get goStraightToStart => 'Siga em frente';

  @override
  String get turnLeftToStart => 'Vire à esquerda';

  @override
  String get turnRightToStart => 'Vire à direita';

  @override
  String instructionOnStreet(String maneuver, String street) {
    return '$maneuver na $street';
  }

  @override
  String get levelLow => 'baixo';

  @override
  String get levelMedium => 'médio';

  @override
  String get levelHigh => 'alto';

  @override
  String lookFor(String description) {
    return 'Procure: $description';
  }

  @override
  String get lookForTitle => 'Procure o ônibus';

  @override
  String get lowFloor => 'Piso baixo e rampa';

  @override
  String get maneuverDepart => 'Comece';

  @override
  String get maneuverLeft => 'Vire à esquerda';

  @override
  String get maneuverRight => 'Vire à direita';

  @override
  String get maneuverSlightLeft => 'Mantenha-se à esquerda';

  @override
  String get maneuverSlightRight => 'Mantenha-se à direita';

  @override
  String get maneuverSharpLeft => 'Vire totalmente à esquerda';

  @override
  String get maneuverSharpRight => 'Vire totalmente à direita';

  @override
  String get maneuverStraight => 'Siga em frente';

  @override
  String get maneuverArrive => 'Você chegou ao destino';

  @override
  String get micSemantics =>
      'Comando de voz. Toque para falar, toque longo para digitar.';

  @override
  String minutesShort(int minutes) {
    return '$minutes min';
  }

  @override
  String get modeWalk => 'A pé';

  @override
  String get modeBus => 'Transporte público';

  @override
  String navStartSpeech(String instruction) {
    return 'Vamos lá. $instruction.';
  }

  @override
  String navCueSpeech(int meters, String instruction) {
    return 'Em $meters metros, $instruction.';
  }

  @override
  String navWarningSpeech(int meters) {
    return 'Atenção: os próximos $meters metros não têm dados de iluminação. Você quer ver uma alternativa ou continuar?';
  }

  @override
  String get navContinueSpeech => 'Certo, seguindo pela rota atual.';

  @override
  String get navAlternativeSpeech => 'Mostrando uma rota com dados completos.';

  @override
  String navArrivedSpeech(String place) {
    return 'Você chegou: $place.';
  }

  @override
  String get orientationAligned => 'Isso! Siga em frente';

  @override
  String get orientationAlignedSpeech => 'Isso! Agora é só seguir em frente.';

  @override
  String get orientationHint =>
      'Gire o corpo até a seta apontar para cima. O celular vibra quando estiver certo.';

  @override
  String orientationSpeech(String turn) {
    return 'Para começar, $turn.';
  }

  @override
  String orientationSubtitle(String street, String distance) {
    return 'e siga pela $street por $distance';
  }

  @override
  String get originStation => 'Estação Prefeito Celso Daniel – Santo André';

  @override
  String percentValue(int value) {
    return '$value%';
  }

  @override
  String plusMinutes(int minutes) {
    return '+$minutes min';
  }

  @override
  String photoCredit(String credit) {
    return 'Foto: $credit';
  }

  @override
  String get profileSafeNight => 'Noturno Seguro';

  @override
  String get profileAccessible => 'Sem rampa íngreme';

  @override
  String get profileBalanced => 'Equilibrado';

  @override
  String get profileFast => 'Mais rápido';

  @override
  String get profileSafeNightDescription =>
      'Ruas iluminadas e movimentadas, mesmo que leve alguns minutos a mais.';

  @override
  String get profileAccessibleDescription =>
      'Sem escadas e com inclinação suave. Bom para cadeira, carrinho ou mala.';

  @override
  String get profileBalancedDescription =>
      'Equilíbrio entre tempo, iluminação e conforto.';

  @override
  String get profileFastDescription => 'O menor tempo possível, como hoje.';

  @override
  String profileActive(String profile) {
    return 'Perfil $profile';
  }

  @override
  String get profileConfirmed => 'Perfil confirmado';

  @override
  String get useProfile => 'Usar';

  @override
  String get profileEditorTitle => 'Perfil de caminhada';

  @override
  String get profilesTitle => 'Perfis de caminhada';

  @override
  String get recentTitle => 'Recentes';

  @override
  String get recommendedForProfile => 'Melhor para seu perfil';

  @override
  String get routeSafeTitle => 'Mais segura segundo os dados disponíveis';

  @override
  String get routeAccessibleTitle => 'Mais plana e sem escadas';

  @override
  String get routeFastTitle => 'Mais rápida';

  @override
  String routeSafeExplanation(int extra, String street) {
    return '+$extra min, por $street: iluminada e com comércio aberto.';
  }

  @override
  String routeAccessibleExplanation(int extra, String street) {
    return '+$extra min, por $street: rampas suaves e nenhuma escada.';
  }

  @override
  String get routeFastExplanation =>
      'Caminho mais curto, mas com ruas residenciais escuras e uma escadaria.';

  @override
  String get routesTitle => 'Rotas a pé para você';

  @override
  String saveProfile(String profile) {
    return 'Salvar · $profile';
  }

  @override
  String get searchHint => 'Para onde vamos?';

  @override
  String get startNavigation => 'Começar navegação';

  @override
  String startRoute(int minutes) {
    return 'Iniciar · $minutes min';
  }

  @override
  String get tapForDetails => 'Toque de novo para ver detalhes';

  @override
  String timelineWalkToStop(String place) {
    return 'Caminhe até o ponto perto de $place';
  }

  @override
  String get timelineWait => 'Espere no ponto';

  @override
  String timelineRide(String line, String place) {
    return 'Linha $line até perto de $place';
  }

  @override
  String timelineWalkToUfabc(String place) {
    return 'Caminhe até $place';
  }

  @override
  String get typeCommandTitle => 'Digite um comando';

  @override
  String get typeCommandHint => 'Ex.: rota mais iluminada';

  @override
  String get unnamedPath => 'caminho de pedestres';

  @override
  String get voiceListening => 'Estou ouvindo…';

  @override
  String get voiceHint => 'Tente: “rota mais iluminada”, “sem rampa”, “ônibus”';

  @override
  String get voiceNotUnderstood =>
      'Não entendi. Tente “rota mais segura” ou “iniciar”.';

  @override
  String get voiceUnavailable =>
      'O reconhecimento de voz não está disponível. Toque e segure o microfone para digitar.';

  @override
  String voiceYouSaid(String text) {
    return 'Você disse: $text';
  }

  @override
  String voiceReplyDestination(String place) {
    return 'Indo para $place. Ordenei as rotas pelo seu perfil.';
  }

  @override
  String get voiceReplySafest =>
      'Mostrando a rota mais iluminada e movimentada.';

  @override
  String get voiceReplyAccessible =>
      'Mostrando a rota sem escadas e com rampas suaves.';

  @override
  String get voiceReplyFastest => 'Mostrando a rota mais rápida.';

  @override
  String get voiceReplyStart =>
      'Vamos começar. Primeiro, veja para que lado virar.';

  @override
  String get voiceReplyAlternative =>
      'Aqui está uma alternativa com dados completos.';

  @override
  String get voiceReplyContinue => 'Ok, continuando pela rota atual.';

  @override
  String get voiceReplyBus =>
      'Estes são os ônibus que chegam agora, com foto e cor.';

  @override
  String get voiceReplyStop => 'Navegação encerrada.';

  @override
  String get voiceReplyTheme => 'Tema alterado.';

  @override
  String get voiceReplyHelp =>
      'Você pode dizer: ir para a Sé, São Mateus, Itaquera, Tatuapé ou UFABC, rota mais segura, sem rampa, mais rápida, iniciar, ônibus, quero ir sentado ou encerrar.';

  @override
  String get warningTitle => 'Trecho sem dados de iluminação';

  @override
  String warningBody(int meters) {
    return 'Os próximos $meters m não têm informação de iluminação nem de calçada. Isso não quer dizer que sejam inseguros, só que não sabemos.';
  }

  @override
  String get warningAlternativeInfo =>
      'A outra rota evita este trecho e tem dados completos.';

  @override
  String get occupancyLow => 'Vazio · dá para ir sentado';

  @override
  String get occupancyMedium => 'Moderado · poucos lugares';

  @override
  String get occupancyHigh => 'Lotado · provavelmente em pé';

  @override
  String get occupancyTitle => 'Lotação agora';

  @override
  String get fareTitle => 'Passagem e cartões aceitos';

  @override
  String get cardBom => 'Cartão BOM';

  @override
  String get cardSaMunicipal => 'Cartão municipal SA';

  @override
  String get cardContactless => 'Aproximação (crédito/débito)';

  @override
  String get cardCash => 'Dinheiro';

  @override
  String get seatWarning =>
      'Lotado agora: ordenamos primeiro os ônibus com lugar livre';

  @override
  String get criteriaSeat => 'Prefiro ir sentado no transporte';

  @override
  String get criteriaSeatSubtitle =>
      'Prioriza ônibus mais vazios, mesmo que cheguem um pouco depois';

  @override
  String get voiceReplySeat =>
      'Mostrando primeiro os ônibus com lugar para sentar.';

  @override
  String routesSourceLine(String source, String attributes) {
    return 'Rotas: $source · $attributes';
  }

  @override
  String get dataSimulated => 'iluminação simulada';

  @override
  String get dataMissing => 'sem dados de iluminação';

  @override
  String get routeNoAttributes =>
      'A fonte desta rota não tem dados de iluminação, movimento nem inclinação. Compare só pelo tempo.';

  @override
  String get busColorYellowSilver => 'amarelo com prata, piso baixo';

  @override
  String get busColorWhiteBlue => 'branco com faixa azul, elétrico';

  @override
  String get cardBilheteUnico => 'Bilhete Único';

  @override
  String get cardTop => 'Cartão TOP';

  @override
  String get occupancyEstimated =>
      'Estimativa por horário, não é contagem em tempo real';

  @override
  String get searchPlacesTitle => 'Para onde vamos?';

  @override
  String get searchPlacesHint => 'Buscar lugar';

  @override
  String searchSourceLive(String source) {
    return 'Busca ao vivo: $source';
  }

  @override
  String get searchSourceSaved => 'Locais salvos no protótipo';

  @override
  String get searchNoResults => 'Nenhum lugar encontrado';

  @override
  String searchFailed(String source) {
    return 'Sem conexão com $source. Use um dos locais salvos.';
  }

  @override
  String scenarioSubtitle(String area, String distance) {
    return '$area · $distance';
  }

  @override
  String get demoScenario => 'Trajeto';

  @override
  String get profileCustom => 'Personalizado';

  @override
  String get profileCustomDescription => 'Criado por você';

  @override
  String get profileNoSchedule => 'Sem horário automático';

  @override
  String scheduleRange(String days, String start, String end) {
    return '$days $start–$end';
  }

  @override
  String get newProfile => 'Novo perfil';

  @override
  String newProfileName(int number) {
    return 'Meu perfil $number';
  }

  @override
  String get saveAsCustom => 'Criar perfil com estes critérios';

  @override
  String get saveAsCustomSubtitle =>
      'Fica salvo como opção e pode ter dias e horários automáticos';

  @override
  String get criteriaWeightsNote =>
      'Os critérios dão pesos às rotas: todas continuam na lista, só muda a ordem.';

  @override
  String get profileNameLabel => 'Nome do perfil';

  @override
  String get scheduleTitle => 'Quando usar automaticamente';

  @override
  String get scheduleSubtitle =>
      'Nesses dias e horários o app usa este perfil sozinho. Horários de perfis seus não podem se sobrepor.';

  @override
  String get scheduleAdd => 'Adicionar horário';

  @override
  String get scheduleRemove => 'Remover horário';

  @override
  String get scheduleFrom => 'De';

  @override
  String get scheduleTo => 'Até';

  @override
  String get scheduleOvernight => 'Termina no dia seguinte.';

  @override
  String scheduleConflict(String profile) {
    return 'Conflita com o horário de “$profile”. Escolha outro intervalo.';
  }

  @override
  String get scheduleSave => 'Salvar horário';

  @override
  String get profileDelete => 'Excluir perfil';

  @override
  String measuredSlope(String value) {
    return 'Inclinação medida $value';
  }

  @override
  String get measuredSlopeUnknown => 'Inclinação: sem dados de altitude';

  @override
  String get slopeFlat => 'plano';

  @override
  String walkingSpeed(String speed) {
    return '$speed km/h';
  }

  @override
  String arrivedPace(int taken, int indicated) {
    return 'Você levou $taken min · indicado $indicated min';
  }

  @override
  String get arrivedPaceLearned =>
      'As próximas estimativas vão usar o seu ritmo.';

  @override
  String paceSlower(int percent) {
    return '$percent% mais lento que a média';
  }

  @override
  String paceFaster(int percent) {
    return '$percent% mais rápido que a média';
  }

  @override
  String get paceAverage => 'igual à média';

  @override
  String get paceNoteDefault =>
      'Tempo médio de caminhada. Ele se ajusta ao seu ritmo depois da primeira caminhada.';

  @override
  String get paceNotePersonal => 'Tempos no seu ritmo';

  @override
  String get paceAdjustedTag => 'no seu ritmo';

  @override
  String get presetReadOnly =>
      'Perfil padrão: não pode ser alterado. Toque para criar um perfil seu com estes critérios.';

  @override
  String useProfileNamed(String profile) {
    return 'Usar · $profile';
  }

  @override
  String get demoResetPace => 'Zerar ritmo e medições';

  @override
  String get paceNoteStandard => 'Tempo médio, sem ajuste';

  @override
  String get paceShowStandard => 'Ver tempo médio';

  @override
  String get paceShowPersonal => 'Ver no meu ritmo';

  @override
  String get unsavedTitle => 'Salvar o perfil?';

  @override
  String unsavedBody(String profile) {
    return 'As alterações em “$profile” ainda não foram salvas. Se sair agora, elas serão perdidas.';
  }

  @override
  String get unsavedDiscard => 'Descartar';

  @override
  String get unsavedKeep => 'Continuar editando';

  @override
  String get unsavedSave => 'Salvar';

  @override
  String get profileSettings => 'Configurar perfis';

  @override
  String transitSuggested(String distance) {
    return 'Mais de $distance a pé: começamos pelo transporte público. Para ir a pé, correndo ou de bicicleta, use o botão abaixo.';
  }

  @override
  String get automationByTime => 'Definir perfil pelo horário';

  @override
  String automationByTimeOn(String profile) {
    return 'Agora: $profile. Perfis seus com horário têm preferência.';
  }

  @override
  String get automationByTimeOff =>
      'Desligado: fica o último perfil que você usou.';

  @override
  String get scheduledNow => 'Ativo pelo horário';

  @override
  String get youAreHere => 'Você está em';

  @override
  String get busOutside => 'Por fora';

  @override
  String get busInside => 'Por dentro';

  @override
  String get onBoardTitle => 'No ônibus';

  @override
  String get busAirOn => 'Ar-condicionado';

  @override
  String get busAirOff => 'Sem ar-condicionado';

  @override
  String get chargerNone => 'Sem carregador';

  @override
  String get chargerUsbA => 'Carregador USB-A';

  @override
  String get chargerUsbC => 'Carregador USB-C';

  @override
  String get chargerUsbAandC => 'Carregador USB-A e USB-C';

  @override
  String busTransfers(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count baldeações',
      one: '1 baldeação',
      zero: 'Direto, sem baldeação',
    );
    return '$_temp0';
  }

  @override
  String get criteriaTransfers => 'Menos baldeações';

  @override
  String get criteriaTransfersSubtitle =>
      'No transporte público, opções diretas ganham peso';

  @override
  String get profileGreen => 'Arborizado';

  @override
  String get profileGreenDescription =>
      'Ruas com árvores e parques, mesmo que leve alguns minutos a mais.';

  @override
  String get criteriaGreen => 'Preferir ruas arborizadas';

  @override
  String get criteriaGreenSubtitle => 'Sombra, árvores e parques no caminho';

  @override
  String attrTrees(int percent) {
    return '$percent% arborizada';
  }

  @override
  String get welcomeTitle => 'Boas-vindas ao Caminhar';

  @override
  String get termsTitle => 'Termos de uso e privacidade';

  @override
  String get termsLocation =>
      'Usamos sua localização só para traçar rotas a partir de onde você está.';

  @override
  String get termsDevice =>
      'Perfis, ritmo de caminhada e inclinação medida ficam salvos só no seu celular.';

  @override
  String get termsData =>
      'Iluminação, movimento e lotação podem ser estimados; o app avisa quando faltam dados.';

  @override
  String get termsVoice =>
      'O microfone só é usado quando você toca no botão de voz.';

  @override
  String get termsAccept => 'Li e aceito os termos de uso';

  @override
  String get allowLocation => 'Aceitar e permitir localização';

  @override
  String get modeBike => 'Bicicleta';

  @override
  String get paceNoteBike =>
      'Tempos de bicicleta (cerca de 15 km/h), nas mesmas rotas e critérios do a pé.';

  @override
  String hazardLowLight(int meters) {
    return 'Trecho pouco iluminado ($meters m)';
  }

  @override
  String hazardDanger(int meters) {
    return 'Trecho marcado como perigoso ($meters m)';
  }

  @override
  String get hazardKeepGoing => 'Só um aviso: a rota continua normalmente.';

  @override
  String navLowLightSpeech(int meters) {
    return 'Atenção: logo à frente, trecho pouco iluminado de $meters metros.';
  }

  @override
  String navDangerSpeech(int meters) {
    return 'Atenção: logo à frente, trecho marcado como perigoso, $meters metros. Fique atento.';
  }

  @override
  String get routesTitleBike => 'Rotas de bicicleta para você';

  @override
  String get modeRun => 'Corrida';

  @override
  String get modeSelect => 'Como você vai';

  @override
  String get routesTitleRun => 'Rotas de corrida para você';

  @override
  String get paceNoteRun =>
      'Tempos de corrida (cerca de 10 km/h), nas mesmas rotas e critérios do a pé.';

  @override
  String get showMore => 'Mostrar mais';

  @override
  String get showLess => 'Mostrar menos';

  @override
  String get hazardLowLightShort => 'Trecho pouco iluminado';

  @override
  String get hazardDangerShort => 'Trecho perigoso';

  @override
  String get chargerUnknown => 'Carregador: sem informação da operadora';

  @override
  String get busAirUnknown => 'Ar-condicionado: sem informação da operadora';

  @override
  String get busNoSunday => 'Não circula aos domingos e feriados';

  @override
  String get trolleybusLabel => 'Trólebus · elétrico, preso aos fios';

  @override
  String get trolleybusFleetNote =>
      'O corredor usa trólebus e ônibus a diesel: pode chegar um ou outro. Os trólebus estão sendo repintados de verde-claro desde 2026. Foto ilustrativa da frota; não há foto livre do interior.';

  @override
  String navProfileTitle(Object profile) {
    return 'Rota ajustada ao perfil $profile';
  }

  @override
  String navProfileBody(Object prefs) {
    return 'Prioriza $prefs.';
  }

  @override
  String navProfileSpeech(Object profile, Object prefs) {
    return 'Rota ajustada ao seu perfil $profile: prioriza $prefs.';
  }

  @override
  String get prefLit => 'ruas iluminadas';

  @override
  String get prefBusy => 'ruas movimentadas';

  @override
  String get prefTrees => 'ruas arborizadas';

  @override
  String get prefNoStairs => 'caminhos sem escada';

  @override
  String get prefGentle => 'subidas leves';

  @override
  String get prefShortest => 'o caminho mais curto';

  @override
  String listAnd(Object head, Object last) {
    return '$head e $last';
  }

  @override
  String highlightLit(int meters) {
    return 'Trecho bem iluminado · $meters m';
  }

  @override
  String highlightBusy(int meters) {
    return 'Rua movimentada, com comércio · $meters m';
  }

  @override
  String highlightTrees(int meters) {
    return 'Trecho arborizado · $meters m';
  }

  @override
  String highlightNoStairs(int meters) {
    return 'Rampa no lugar da escada · $meters m';
  }

  @override
  String highlightGentle(int meters) {
    return 'Trecho plano · $meters m';
  }

  @override
  String highlightLitSpeech(int meters) {
    return 'Agora, $meters metros de ruas bem iluminadas';
  }

  @override
  String highlightBusySpeech(int meters) {
    return 'Agora, $meters metros de rua movimentada, com comércio aberto';
  }

  @override
  String highlightTreesSpeech(int meters) {
    return 'Agora, $meters metros de rua arborizada, com sombra';
  }

  @override
  String get highlightNoStairsSpeech => 'À frente, uma rampa evita a escada';

  @override
  String highlightGentleSpeech(int meters) {
    return 'Agora, $meters metros de trecho plano';
  }

  @override
  String navHighlightBody(Object profile) {
    return 'Escolhido pelo seu perfil $profile.';
  }

  @override
  String get navOffRouteTitle => 'Você saiu do caminho';

  @override
  String get navOffRouteBody =>
      'Recalculando a rota a partir de onde você está.';

  @override
  String get navOffRouteSpeech => 'Você saiu do caminho. Recalculando a rota.';

  @override
  String get navReroutedTitle => 'Rota alterada';

  @override
  String navReroutedBody(Object route, Object street) {
    return 'Agora pela rota “$route”, via $street.';
  }

  @override
  String navReroutedSpeech(Object route, Object instruction) {
    return 'Mudei sua rota para: $route. $instruction.';
  }

  @override
  String get navRejoinTitle => 'Rota recalculada';

  @override
  String navRejoinBody(Object street) {
    return 'Voltando ao caminho via $street.';
  }

  @override
  String navRejoinSpeech(Object instruction) {
    return 'Rota recalculada para voltar ao caminho. $instruction.';
  }

  @override
  String get demoDeviate => 'Simular desvio da rota';

  @override
  String get appearanceTitle => 'Aparência';

  @override
  String get themeSystem => 'Sistema';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Escuro';

  @override
  String get walkOnlyDestination =>
      'Para este destino perto da UFABC, a demo só tem rotas a pé, de corrida ou de bicicleta.';

  @override
  String get seeWalkingRoutes => 'Ver rotas a pé';
}
