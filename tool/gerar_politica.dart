// Gera a cópia pública da Política de Privacidade a partir da FONTE DA VERDADE
// (`lib/pages/privacy/privacy_widget.dart`), sem transcrição manual.
//
// O texto é aprovado pelo controlador (Gustavo, 11/08) e a versão está presa à
// constante `PrivacyWidget.versaoPolitica`. Copiar à mão é onde entra deriva —
// então extrai-se mecanicamente e prova-se por round-trip: o texto arrancado de
// volta do HTML gerado tem de bater byte a byte com o extraído do Dart.

import 'dart:io';

class Bloco {
  final String nivel; // titulo | h2 | h3 | corpo
  final String texto;
  Bloco(this.nivel, this.texto);
}

void main(List<String> args) {
  final fonte = File(args[0]).readAsStringSync();
  final linhas = fonte.split('\n');

  // A constante única do gate G-L1b.
  final mVersao =
      RegExp(r"versaoPolitica = '([^']+)'").firstMatch(fonte);
  if (mVersao == null) {
    stderr.writeln('FALHA: nao achei versaoPolitica');
    exit(1);
  }
  final versao = mVersao.group(1)!;

  final blocos = <Bloco>[];

  for (var i = 0; i < linhas.length; i++) {
    if (!linhas[i].contains('child: Text(')) continue;

    // O literal é sempre a linha seguinte, numa linha só.
    final bruto = linhas[i + 1].trim();
    if (!bruto.startsWith("'") || !bruto.endsWith("',")) {
      stderr.writeln('FALHA: literal inesperado na linha ${i + 2}: '
          '${bruto.substring(0, bruto.length > 60 ? 60 : bruto.length)}');
      exit(1);
    }
    var texto = bruto.substring(1, bruto.length - 2);

    // Escapes Dart usados neste arquivo, e a única interpolação.
    texto = texto
        .replaceAll(r'\n', '\n')
        .replaceAll(r'${PrivacyWidget.versaoPolitica}', versao);

    // O nível vem do fontSize do próprio Text, que aparece antes do fim dele.
    var nivel = 'corpo';
    for (var j = i; j < i + 25 && j < linhas.length; j++) {
      final m = RegExp(r'fontSize: ([0-9.]+)').firstMatch(linhas[j]);
      if (m != null) {
        switch (m.group(1)) {
          case '32.0':
            nivel = 'titulo';
          case '18.0':
            nivel = 'h2';
          case '16.0':
            nivel = 'h3';
        }
        break;
      }
      if (linhas[j].contains('child: Text(') && j > i) break;
    }
    blocos.add(Bloco(nivel, texto));
  }

  stderr.writeln('blocos extraidos: ${blocos.length}');
  stderr.writeln('  titulo: ${blocos.where((b) => b.nivel == 'titulo').length}'
      '  h2: ${blocos.where((b) => b.nivel == 'h2').length}'
      '  h3: ${blocos.where((b) => b.nivel == 'h3').length}'
      '  corpo: ${blocos.where((b) => b.nivel == 'corpo').length}');
  stderr.writeln('versaoPolitica: $versao');

  // ---- dump de texto puro, a referência do round-trip ----
  final dump = blocos.map((b) => b.texto).join('\n\n@@\n\n');
  File(args[1]).writeAsStringSync(dump);

  // ---- HTML ----
  final corpo = StringBuffer();
  for (final b in blocos) {
    final e = escapar(b.texto);
    switch (b.nivel) {
      case 'titulo':
        corpo.writeln('  <h1>$e</h1>');
      case 'h2':
        corpo.writeln('  <h2>$e</h2>');
      case 'h3':
        corpo.writeln('  <h3>$e</h3>');
      case 'corpo':
        // `\n\n` separa parágrafos; `\n` simples é quebra de linha — é assim
        // que o app renderiza, e mexer nisso seria reescrever a estrutura de
        // um texto aprovado (as listas com `;` viram <br>, não <ul>).
        for (final par in e.split('\n\n')) {
          if (par.trim().isEmpty) continue;
          corpo.writeln('  <p>${par.replaceAll('\n', '<br>\n  ')}</p>');
        }
    }
  }

  final html = moldeHtml(versao, corpo.toString());
  File(args[2]).writeAsStringSync(html);
  stderr.writeln('html: ${html.length} bytes');
}

String escapar(String s) =>
    s.replaceAll('&', '&amp;').replaceAll('<', '&lt;').replaceAll('>', '&gt;');

String moldeHtml(String versao, String corpo) => '''<!doctype html>
<html lang="pt-BR">
<head>
<meta charset="utf-8">
<meta name="viewport" content="width=device-width, initial-scale=1">
<title>Política de Privacidade — ProPulse</title>
<meta name="description" content="Política de Privacidade do aplicativo ProPulse (pacote com.propulseapp), versão $versao: quais dados são tratados, para quais finalidades, com quem são compartilhados, por quanto tempo são guardados e quais são os direitos do usuário.">
<meta name="robots" content="index,follow">
<meta name="color-scheme" content="light dark">
<link rel="icon" href="data:image/svg+xml,<svg xmlns='http://www.w3.org/2000/svg' viewBox='0 0 100 100'><text y='.9em' font-size='90'>🔒</text></svg>">
<style>
  :root {
    --bg: #ffffff;
    --surface: #f6f7f9;
    --border: #dfe3e8;
    --text: #14181d;
    --muted: #55606c;
    --accent: #0b5c3f;
    --accent-soft: #e8f3ee;
  }
  \@media (prefers-color-scheme: dark) {
    :root {
      --bg: #101418;
      --surface: #171d23;
      --border: #2b343d;
      --text: #eef2f6;
      --muted: #a7b2bd;
      --accent: #6fd6a8;
      --accent-soft: #14301f;
    }
  }

  * { box-sizing: border-box; }

  html { -webkit-text-size-adjust: 100%; }

  body {
    margin: 0;
    padding: 0 20px 72px;
    background: var(--bg);
    color: var(--text);
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto,
                 "Helvetica Neue", Arial, sans-serif;
    font-size: 17px;
    line-height: 1.6;
    overflow-wrap: break-word;
  }

  main { max-width: 720px; margin: 0 auto; }

  h1 {
    font-size: 30px;
    line-height: 1.2;
    margin: 40px 0 16px;
    letter-spacing: -.01em;
  }

  h2 {
    font-size: 21px;
    line-height: 1.3;
    margin: 40px 0 12px;
    padding-top: 24px;
    border-top: 1px solid var(--border);
  }

  h3 {
    font-size: 18px;
    line-height: 1.35;
    margin: 28px 0 10px;
    color: var(--text);
  }

  p { margin: 0 0 14px; }

  a { color: var(--accent); }
  a:hover { text-decoration: none; }

  .aviso {
    background: var(--accent-soft);
    border: 1px solid var(--border);
    border-radius: 12px;
    padding: 16px 18px;
    margin: 0 0 24px;
    font-size: 16px;
  }
  .aviso p:last-child { margin-bottom: 0; }

  footer {
    max-width: 720px;
    margin: 48px auto 0;
    padding-top: 24px;
    border-top: 1px solid var(--border);
    font-size: 15px;
    color: var(--muted);
  }
  footer p { margin: 0 0 8px; }

  \@media (max-width: 480px) {
    body { padding: 0 16px 56px; font-size: 16px; }
    h1 { font-size: 25px; }
    h2 { font-size: 19px; }
    h3 { font-size: 17px; }
  }
</style>
</head>
<body>
<main>

$corpo
</main>

<footer>
  <p>Esta é a cópia pública da Política de Privacidade vigente no aplicativo
    ProPulse (pacote com.propulseapp), versão $versao — o mesmo texto exibido
    dentro do aplicativo.</p>
  <p>Para excluir sua conta e seus dados:
    <a href="https://propulse-app.github.io/excluir-conta/">excluir conta e dados</a>.</p>
  <p>Esta página não coleta nenhum dado: não há formulário, cadastro, cookie ou
    medição de acesso.</p>
</footer>

</body>
</html>
''';
