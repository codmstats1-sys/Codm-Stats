# RIVAL — Especificação de adaptação para tablets

## Objetivo
Preparar a interface Flutter do RIVAL para tablets Android sem alterar a experiência já aprovada em celulares, a identidade visual, os cálculos ou os dados.

## Diagnóstico da branch flutter-migration
- O shell principal (CodmHomePage) usa MediaQuery para definir apenas duas alturas de cabeçalho: 64 px até 600 logical pixels e 110 px acima disso.
- Há pontos isolados com LayoutBuilder, MediaQuery, larguras máximas e modo compacto, mas não existe um sistema global de breakpoints ou uma composição dedicada a tablets.
- A navegação inferior mantém a mesma estrutura de cinco abas e ocupa a largura disponível.
- O conteúdo das telas continua majoritariamente em uma única composição vertical; vários componentes usam Expanded e tamanhos fixos locais, sem uma estratégia comum para larguras de tablet.
- Não há testes específicos identificados para larguras de tablet nem para orientação horizontal.

## Conclusão
A interface é parcialmente responsiva, mas não está comprovadamente otimizada para tablets. Em telas largas, há risco de esticar linhas, cartões e formulários sem aproveitar a área adicional de forma consistente.

## Proposta técnica — sujeita à preservação do layout mobile
Breakpoints iniciais por largura lógica:
- Compacto: até 600 dp — preservar exatamente a composição atual dos celulares.
- Intermediário/tablet: 601–900 dp — introduzir limites de largura e reorganização pontual em duas colunas onde a estrutura comportar.
- Amplo: acima de 900 dp — centralizar o conteúdo com largura máxima e usar composições mais largas, sem esticar cartões e campos.

A implementação deverá:
1. Aplicar a adaptação no shell e nas telas que comprovadamente precisarem dela.
2. Preservar integralmente o layout atual em até 600 dp, incluindo cabeçalho/banner, cinco abas, Perfil, avatares, OCR, cores, tipografia, cartões e animações.
3. Usar largura máxima e centralização em telas grandes, evitando linhas excessivamente compridas.
4. Tratar retrato e paisagem por constraints disponíveis, sem assumir um modelo específico de tablet.
5. Não modificar a tela Perfil sem autorização específica; a primeira implementação deve limitar-se ao shell e às telas fora do Perfil, a menos que o usuário aprove o contrário.
6. Criar testes de regressão em viewport mobile e testes adicionais em larguras representativas de tablet (por exemplo, 800 dp e 1024 dp), incluindo overflow e navegação nas cinco abas.
7. Validar Analyze, testes e Build Release APK na mesma execução CI. A inspeção visual em tablet físico/emulador permanece uma validação separada.

## Fora de escopo / proteções
- Não redesenhar nem alterar a arte, dimensões aprovadas ou composição do banner/coroa RIVAL.
- Não alterar Perfil, avatares, OCR, cálculos, persistência, regras de KD/Impacto ou traduções.
- Não substituir o layout aprovado para celulares nem a compilação-base visual #1283.
- Não declarar suporte completo a tablets apenas com base em testes de compilação.

## Estado
Auditoria concluída. Implementação responsiva e validação em dispositivo ainda pendentes.