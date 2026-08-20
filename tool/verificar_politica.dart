// Round-trip: arranca o texto de volta do HTML gerado e compara, caractere a
// caractere, com o extraído do Dart. Qualquer palavra perdida, trocada ou
// inventada no caminho aparece aqui — é a única prova de que a cópia pública
// é o texto aprovado, e não uma paráfrase.

import 'dart:io';

void main(List<String> args) {
  final esperado = File(args[0]).readAsStringSync();
  final html = File(args[1]).readAsStringSync();

  // Só o <main>: cabeçalho, CSS e rodapé são moldura, não texto da política.
  final iMain = html.indexOf('<main>') + '<main>'.length;
  final fMain = html.indexOf('</main>');
  var corpo = html.substring(iMain, fMain);

  // Blocos → mesma serialização do dump (separador @@ entre Text() do app).
  final blocos = <String>[];
  final re = RegExp(r'<(h1|h2|h3|p)>(.*?)</\1>', dotAll: true);
  String? pendente;
  for (final m in re.allMatches(corpo)) {
    final tag = m.group(1)!;
    var t = m.group(2)!;
    t = t.replaceAll(RegExp(r'<br>\s*'), '\n');
    t = t
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .replaceAll('&amp;', '&');
    if (tag == 'p') {
      // Parágrafos consecutivos vieram de UM Text() com `\n\n` dentro.
      pendente = pendente == null ? t : '$pendente\n\n$t';
    } else {
      if (pendente != null) {
        blocos.add(pendente);
        pendente = null;
      }
      blocos.add(t);
    }
  }
  if (pendente != null) blocos.add(pendente);

  final obtido = blocos.join('\n\n@@\n\n');

  stdout.writeln('blocos esperados: ${esperado.split('\n\n@@\n\n').length}');
  stdout.writeln('blocos obtidos:   ${blocos.length}');
  stdout.writeln('bytes esperados: ${esperado.length}');
  stdout.writeln('bytes obtidos:   ${obtido.length}');

  if (obtido == esperado) {
    stdout.writeln('');
    stdout.writeln('ROUND-TRIP: PASS — texto identico caractere a caractere');
    // Guardas extras: coisas que "passam" e ainda assim estariam erradas.
    final falhas = <String>[];
    if (!html.contains('2026-08-01')) falhas.add('versao 2026-08-01 ausente');
    if (html.contains(r'\@media')) falhas.add('barra invertida vazou no CSS');
    if (html.contains(r'${')) falhas.add('interpolacao Dart nao resolvida');
    if (html.contains(r'\n')) falhas.add('escape \\n literal no HTML');
    if (!html.contains('21. Disposições finais')) {
      falhas.add('ultima secao ausente — extracao truncou');
    }
    if (falhas.isEmpty) {
      stdout.writeln('GUARDAS: PASS — versao, CSS, interpolacao, fim do texto');
      exit(0);
    }
    stdout.writeln('GUARDAS: FALHA — ${falhas.join(' | ')}');
    exit(1);
  }

  stdout.writeln('');
  stdout.writeln('ROUND-TRIP: FALHA — primeira divergencia:');
  final n = esperado.length < obtido.length ? esperado.length : obtido.length;
  for (var i = 0; i < n; i++) {
    if (esperado[i] != obtido[i]) {
      final ini = i - 80 < 0 ? 0 : i - 80;
      stdout.writeln('  offset $i');
      stdout.writeln('  esperado: ...${esperado.substring(ini, i + 40)}');
      stdout.writeln('  obtido:   ...${obtido.substring(ini, i + 40)}');
      exit(1);
    }
  }
  stdout.writeln('  um dos lados termina antes do outro (offset $n)');
  exit(1);
}
