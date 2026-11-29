# Progresso do laboratório

- **Desafio atual** — [001 — Reserva de salas](challenges/001-reserva-de-salas.md), proposta arquitetural em elaboração.
- **Estado da discussão** — escopo inicial esclarecido com operações. Decisão automática, consulta de disponibilidade, criação, consulta do resultado e cancelamento pelo titular. Identidades de teste aceitas no laboratório. Em 2026-11-21, operações esclareceu que recusa por conflito anterior ao registro pode ser comunicada na tentativa, sem item recusado ou histórico obrigatório, e confirmou a consulta de capacidade e recursos das salas dentro do sistema durante a escolha, sem exigir filtragem automática. Experiência sincronizada; rascunho da proposta em elaboração e implementação pendente.
- **Arquitetura e decisões** — [ADR 001 proposto](adr/001-postgresql-exclusao-de-sobreposicao.md) registra PostgreSQL e exclusion constraint sobre reservas confirmadas da mesma sala. O experimento verificou a exclusão e os três cenários de reservas válidas no banco. A proposta arquitetural está em discussão. [Rascunho arquitetural](challenges/001-proposta-arquitetural.md)
- **Hipóteses** — aplicação web, backend de regras de negócio e persistência. Separação lógica por responsabilidades e familiaridade, sem necessidade identificada de implantação independente. Solicitação iniciada em Minhas reservas com consulta filtrada e escolha de sala.
- **Questões pendentes** — detalhar tipos e restrições dos intervalos e o desempate da listagem paginada. Definir a hospedagem do frontend e o recorte da consulta de salas.
- **Próximo passo sugerido** — consolidar na proposta o contrato de criação da reserva, incluindo confirmação após commit e resposta à violação da constraint. Isso transforma a evidência do banco em critérios de integração da API.
- **Metodologia** — descoberta e validação contínuas com stakeholders incorporadas. Critérios de conclusão e progressão formalizados no contrato e no guia, com revisão da entrega e das evidências pelo revisor. Skill [ux-documentation](../.agents/skills/ux-documentation/SKILL.md) utilizada para criar e atualizar a [experiência do Desafio 001](challenges/001-experiencia-usuario.md). Ajustada para recomendar fluxos, interações e feedbacks concretos para validação, sem esperar definição prévia de cada detalhe, preservando a distinção entre requisitos confirmados, propostas de UX e dependências arquiteturais. A experiência existente ainda não foi reelaborada com essa orientação.
- **Experimentos e resultados** — no PostgreSQL 17.12, a sobreposição concorrente na mesma sala foi rejeitada após commit e aceita após rollback. Reservas consecutivas na mesma sala, sobrepostas em salas distintas e após cancelamento foram aceitas. [Roteiro e evidências](experiments/experimento-001.md)
- **Organização documental — 2026-11-22** — seção 2.4 removida da proposta arquitetural a pedido do participante; conteúdo de acesso, navegação, listagem, feedback e dependências técnicas consolidado na experiência, sem referências ao trecho removido e sem novas decisões de negócio ou arquitetura.
- **Conceitos, aprendizados e dúvidas** — a registrar durante os desafios.

## Marcos do desafio atual

- [x] **Contextualização e investigação inicial.** Escopo e critérios de conclusão registrados. Esclarecimentos de negócio podem ser retomados durante o desafio. [Enunciado](challenges/001-reserva-de-salas.md)
- [ ] **Proposta e discussão — em andamento.** Visão geral, modelo de domínio e estratégia de concorrência registrados. Tipos e restrições dos intervalos, desempate da listagem, hospedagem e recorte da consulta seguem em discussão. [Proposta arquitetural](challenges/001-proposta-arquitetural.md)
- [ ] **Revisão crítica da proposta.** Sugerir a revisão quando o desenho estiver suficientemente detalhado para avaliar as garantias e os trade-offs.
- [ ] **Decisão arquitetural e aprovação da implementação.** ADR 001 proposto. Escolhas e autorização de implementação cabem ao participante. [ADR 001](adr/001-postgresql-exclusao-de-sobreposicao.md)
- [ ] **Implementação do incremento.** Pendente de aprovação da proposta.
- [ ] **Validação — evidência no banco.** Os cenários do ADR foram exercitados no experimento isolado. A validação integrada da aplicação está pendente. [Experimento 001](experiments/experimento-001.md)
- [ ] **Retrospectiva e conclusão.** Revisão da entrega e das evidências, retrospectiva e confirmação explícita do participante conforme o [contrato pedagógico](CONTRATO_PEDAGOGICO.md#critérios-de-conclusão).

O mentor consulta este resumo e os registros vinculados durante as interações sobre o desafio. Atualize os marcos e o próximo passo quando houver avanço, nova evidência ou mudança de direção.
