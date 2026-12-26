# RIVAL — Especificação do widget Home (Etapa 1)

## Estado
Auditoria técnica e consolidação de requisitos. Esta etapa não altera o código do aplicativo nem a compilação de referência #1283. O widget ainda não está implementado nem validado.

## Conceito escolhido
- Formato visual de referência: widget horizontal médio 4×2.
- Composição: identidade RIVAL à esquerda; bloco central com os resultados das últimas cinco partidas; bloco à direita com KD atual e indicador de tendência.
- Fundo preto/navy, divisórias claras e acabamento ciano da identidade oficial.
- Coroa, lettering RIVAL e barra ciano oficial inferior são elementos protegidos: reutilizar o asset oficial existente, sem redesenho, recoloração, reposicionamento ou alteração de proporção.
- Não usar os números da arte conceitual como dados reais; preencher apenas com dados reais do histórico.

## Cores semânticas definidas
- Vitória: verde-bandeira.
- Derrota: vermelho-sangue.
- Texto das letras: branco.
- Ciano: manter o tom e o acabamento oficiais do RIVAL.
- Os tons exatos em hexadecimal ainda não foram aprovados; não fixar novos valores sem conferência com o usuário.
- Evitar brilho/neon excessivo nos indicadores de resultado. A coroa, o logo e a barra inferior ciano não podem ser modificados.

## Localização automática
O widget deve acompanhar automaticamente o idioma do aparelho e localizar tanto o título quanto as letras dos resultados:
| Idioma | Título | Vitória | Derrota |
|---|---|---|---|
| Português | ÚLTIMAS 5 PARTIDAS | V | D |
| Inglês | LAST 5 MATCHES | W | L |
| Espanhol | ÚLTIMOS 5 PARTIDOS | V | D |

- KD e números permanecem universais.
- Não usar G/P em espanhol.
- A tabela acima é o contrato de localização do widget, inclusive quando o app usa abreviações diferentes em outras áreas.

## Dados esperados
- Exibir as cinco partidas mais recentes disponíveis no histórico.
- Cada posição deve representar o resultado real da partida, sem inventar V/D quando o resultado estiver ausente ou inválido.
- Exibir o KD normal atual do perfil, respeitando a fórmula global já aprovada no app: (baixas + assistências) ÷ mortes, com proteção para mortes iguais a zero conforme a implementação atual.
- O valor ilustrativo +0.14 das artes não é dado fixo.

## Auditoria da arquitetura na branch flutter-migration
- HEAD inspecionada: 104d2ac1bb42b408e8a10d5264f40ee8691630a9 (commit de renomeação do repositório para RIVAL).
- O modelo MatchRecord contém data, baixas, mortes, assistências e resultado.
- MatchRepository persiste o histórico sob a chave local `matches` via SharedPreferences; a chave de idioma é `idioma`.
- AppStrings já contém traduções PT/EN/ES, incluindo `lastFive`, `winShort` e `lossShort`; as letras devem ser confirmadas no widget usando a tabela específica acima.
- A árvore atual não contém a pasta `android/`; o workflow `.github/workflows/android-ci.yml` gera a plataforma Android durante a CI. A configuração nativa do widget Android terá de ser criada/injetada de forma reprodutível no workflow ou passar a fazer parte do repositório.
- O `pubspec.yaml` atual não inclui integração de widget Home.
- O workflow atual compila e publica APK Android; não existe pipeline iOS configurado nesta branch. A compatibilidade iOS exige uma etapa própria com WidgetKit e validação em macOS/Xcode.

## Decisões técnicas pendentes antes da implementação
1. Confirmar a regra do indicador de tendência: comparação do KD das últimas cinco partidas contra as cinco anteriores, ou outra regra. Não exibir variação numérica até essa regra ser aprovada.
2. Definir comportamento visual para menos de cinco partidas e para resultado ausente.
3. Definir cadência/condições de atualização permitidas pelos sistemas operacionais; não prometer tempo real.
4. Separar o escopo Android da futura implementação iOS. O ambiente CI atual só valida Android.
5. Confirmar se a atualização do widget deve depender de conexão ativa, considerando que o app exige internet mas o histórico é persistido localmente.

## Próxima etapa proposta
Etapa 2: implementar a primeira versão Android do widget na branch `flutter-migration`, usando os dados persistidos pelo RIVAL, sem tocar no Perfil, OCR, avatares, banner/cabeçalho ou na compilação de referência. Antes de codificar a tendência numérica, obter aprovação para a regra do cálculo.

## Regras matemáticas e de atualização aprovadas
- KD atual do widget: KD normal consolidado sobre as partidas completas do histórico, pela fórmula (baixas + assistências) ÷ mortes, com denominador mínimo 1 para mortes iguais a zero, em paridade com o Perfil.
- Tendência: `KD das últimas 5 partidas completas - KD das 5 partidas completas imediatamente anteriores`. Positivo indica evolução, negativo indica queda e zero indica estabilidade.
- A tendência só é exibida quando existem pelo menos 10 partidas completas. Com menos de 10, mostrar traço (—), sem comparar um grupo de cinco contra um grupo incompleto.
- A sequência de resultados exibe as cinco partidas completas mais recentes, ordenadas pela data decrescente. Não inventar resultado ausente.
- O idioma do widget segue o idioma do aparelho (locale do sistema), independentemente do idioma manual selecionado dentro do app. Idiomas suportados: pt, en, es; outros idiomas usam Português como fallback.
- A atualização é solicitada ao abrir o app, após mudanças no histórico e após restauração de backup. O sistema operacional/launcher controla a atualização e pode aplicar limites de frequência; não prometer atualização em tempo real quando o app estiver fechado.
