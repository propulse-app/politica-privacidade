# politica-privacidade — cópia pública da Política de Privacidade do ProPulse

Página estática, uma só, publicada por GitHub Pages:

**https://propulse-app.github.io/politica-privacidade/**

Molde e precedente: `propulse-app/excluir-conta` (opção **(b)** do recon —
superfície estática avulsa, que não mexe no que está no ar).

## Por que existe

A política vigente do app é a versão **`2026-08-01`** — a que o controlador
aprovou em 11/08/2026 e a que o `consentimentos.versao_politica` grava a cada
aceite. Até 19/08/2026 ela **não tinha nenhuma cópia pública**:

| URL | O que servia | Problema |
|---|---|---|
| `propulseapp.com.br/privacy` | política de **09/07/2026** (bundle `1.0.1+7`, corte de 26/07) | texto **anterior** ao L1 — não é o que o usuário aceita hoje |
| idem | shell do SPA Flutter, 13.894 bytes | o texto só existe **depois do JS rodar**; quem busca a política sem executar script vê página vazia |

Com o app **público na Play desde 19/08/2026** (release 1.0.5, bundle 18), o
usuário passou a aceitar no cadastro uma política que não tinha endereço fora do
aplicativo. Esta página é esse endereço.

## Fonte da verdade do conteúdo

🔑 **Este `index.html` é GERADO, não escrito.** A fonte é
`lib/pages/privacy/privacy_widget.dart` do repositório `propulse-app/propulse` —
o mesmo arquivo que a tela `/privacy` do app renderiza.

O texto é **aprovado pelo controlador** e não pode ser parafraseado, resumido,
reordenado nem "melhorado" aqui. Por isso a cópia não foi transcrita à mão: um
extrator lê os 66 blocos `Text()` do widget na ordem, resolve a interpolação de
`PrivacyWidget.versaoPolitica` e monta o HTML; um verificador arranca o texto de
volta do HTML e compara com o extraído, **caractere a caractere**.

Carimbo da geração de 19/08/2026:

```
blocos extraidos: 66
  titulo: 1  h2: 21  h3: 11  corpo: 33
versaoPolitica: 2026-08-01

blocos esperados: 66      bytes esperados: 23766
blocos obtidos:   66      bytes obtidos:   23766
ROUND-TRIP: PASS — texto identico caractere a caractere
GUARDAS: PASS — versao, CSS, interpolacao, fim do texto
```

📌 **A estrutura visual é deliberadamente burra:** as listas com `;` viram `<br>`
e **não** `<ul>`. Bullet não muda palavra nenhuma, mas mexer na estrutura de um
documento aprovado é o tipo de "melhoria" que ninguém consegue provar que foi
inócua. O que se ganha em estética não paga o que se perde em rastreabilidade.

Os dois scripts estão versionados em `tool/`, para a geração ser reproduzível
por quem vier depois — e não um passo que só existiu na cabeça de quem publicou:

```bash
# de dentro de um clone do repo principal (propulse-app/propulse)
fvm dart run <este-repo>/tool/gerar_politica.dart \
    lib/pages/privacy/privacy_widget.dart /tmp/politica.txt <este-repo>/index.html

fvm dart run <este-repo>/tool/verificar_politica.dart \
    /tmp/politica.txt <este-repo>/index.html      # exit 0 = fiel
```

O verificador também roda contra a **página no ar** — basta baixar o HTML
servido e passá-lo no lugar do `index.html`. É essa a conferência que vale:
prova o que o servidor entrega, não o que está no disco.

## Como atualizar

⚠️ **Mudou o texto da política no app? Esta página mente até ser regerada.** E a
ordem importa:

1. o texto muda em `privacy_widget.dart` **e** `PrivacyWidget.versaoPolitica`
   sobe no mesmo commit (regra do `CLAUDE.md` — consentimento que aponta para
   versão que já mudou não prova nada);
2. texto alterado **reabre o aval do controlador**;
3. só então regerar esta página a partir da fonte nova e conferir o round-trip.

Nunca editar o corpo do `index.html` à mão. O cabeçalho, o CSS e o rodapé são
moldura — esses sim são deste repositório.

## Quem aponta para cá

- **Play Console → ficha da loja**, campo de política de privacidade
  (⚠️ apontava para `propulseapp.com.br/privacy`; trocar é ação de console).
- `propulse-app/excluir-conta`, no rodapé e na seção "Dúvidas".

O app **não** linka para esta URL — dentro dele o equivalente é a rota
`/privacy`, servida pelo próprio Flutter a partir da mesma fonte.

## O arquivo

`index.html` é a página inteira — HTML e CSS, sem dependência externa, sem
script, sem fonte remota, sem coleta de dado. Commit na `main` republica.
