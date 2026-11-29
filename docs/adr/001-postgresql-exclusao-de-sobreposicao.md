# ADR 001 — PostgreSQL e exclusão de reservas sobrepostas

- **Estado** — proposto pelo participante, com evidência experimental no banco.
- **Data** — 2026-11-22.
- **Desafio** — [001 — Reserva de salas](../challenges/001-reserva-de-salas.md).

## Contexto e decisão proposta

Os padrões de acesso conhecidos incluem consulta de salas, disponibilidade e reservas do usuário, criação e cancelamento. Reservas confirmadas da mesma sala devem preservar a exclusividade de intervalos sob concorrência.

O participante propõe PostgreSQL com uma exclusion constraint que impeça sobreposição entre reservas confirmadas da mesma sala. A integridade fica protegida na persistência. O backend comunica a violação dessa constraint como conflito de agenda.

## Alternativas consideradas

Controle otimista de concorrência, bloqueio pessimista e validação por trigger. O controle otimista foi explorado anteriormente com rejeição por alteração de versão e nova tentativa manual. Esse percurso permanece no histórico da proposta.

## Justificativa e consequências

A solução atende aos padrões de acesso identificados e expressa a invariante no banco. A coordenação de concorrência passa a ser responsabilidade do mecanismo de integridade do PostgreSQL. A aplicação precisa tratar a rejeição e o encerramento da transação antes de comunicar sucesso ou conflito.

Há dependência de funcionalidade específica do PostgreSQL. Uma migração exigirá reavaliar e implementar uma garantia equivalente.

## Evidência experimental

O [experimento no PostgreSQL](../experiments/experimento-001.md) verificou a exclusão entre intervalos sobrepostos da mesma sala sob concorrência, com commit e rollback. Também confirmou que intervalos consecutivos da mesma sala e sobreposições em salas distintas são aceitos sob concorrência e que um cancelamento confirmado libera o intervalo.

O roteiro usa intervalos `[início, fim)` e aplica a restrição às reservas com status `CONFIRMADA`. A confirmação após o commit e o tratamento do conflito pela API serão verificados na integração.

## Condições de revisão

Reavaliar se os requisitos conhecidos passarem a exigir outra regra de exclusividade, se houver mudança de banco ou se os experimentos evidenciarem limitações relevantes.
