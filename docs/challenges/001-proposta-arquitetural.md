
# Desafio 001 — Proposta Arquitetural

**Desafio:** Reserva de Salas  
**Status:** Rascunho — em elaboração  
**Autor:** Participante

---

## 1. Entendimento do problema e premissas

### 1.1 Objetivo do negócio

Gerenciar a reserva das salas de reuniões de uma empresa, garantindo que não existam conflitos entre as reservas, sendo possível cancelar reservas quando solicitado.

### 1.2 Requisitos confirmados

* Uma reserva fica associada ao usuário que a solicitou;
* Uma reserva de sala de reunião não pode sobrepor outra reserva previamente existente;
* Uma reserva poderá ser cancelada quando solicitado;
* Apenas o usuário responsável pela solicitação da reserva poderá cancelar a mesma;
* A disponibilidade das salas poderá ser consultada pelo usuário;
* O horário das reservas seguem múltiplos de 15 minutos;
* O período mínimo e máximo de uma reserva de sala é de 15 minutos e 2 horas, respectivamente;
* O salas podem ser reservadas dentro do período de segunda à sexta das 8h às 18h;
* Uma reserva pode ser realizada iniciando no minuto final de outra reserva. Por exemplo: uma reserva pode ser feita das 8h às 8h30 e uma seguinte das 8h30 às 8h45

### 1.3 Premissas adotadas

* O usuário informa o número de participantes da reunião e quais recursos precisa (hoje apenas video conferencia). O sistema interpreta a entrada e apresenta disponíveis para seleção (se é que existem).
* O sistema deve estar disponível em horários que existam funcionários trabalhando (consultar políticas de hora-extra e sobreaviso da empresa).
* Um mesmo usuário pode realizar quantas reservas for possível de acordo com a disponibildiade. O sistema não irá tratar isso e nem travar o usuário.
* Não lidaremos com criptografia de dados de login, ao menos nessa primeira iteração, onde usaremos credenciais de teste.

### 1.4 Questões em aberto

* Deveríamos permitir a desabilitação/reabilitação de determinadas salas para reserva, pensando, por exemplo, em períodos que a sala precisar de ser desativada para manutenção?

---

## 2. Visão geral da arquitetura

### 2.1 Abordagem proposta

**Hipóteses iniciais do participante, retomadas em 2026-11-21 — em discussão.**

A proposta contempla uma aplicação web, um backend responsável pelas regras de negócio e uma camada de persistência. A preferência inicial é separar logicamente frontend e backend pela organização das responsabilidades e pela familiaridade tecnológica. Ainda não foi identificada necessidade de implantação independente.

Essas hipóteses orientam a discussão e permanecem sem aprovação arquitetural definitiva. As tecnologias, os mecanismos de persistência e a solução para concorrência estão em aberto.

### 2.2 Componentes e responsabilidades

**Proposta do participante em 2026-11-22.** O frontend executa no navegador e se comunica com o backend. A origem dos arquivos estáticos está em discussão. O participante considera servi-los pelo backend, por um servidor dedicado como Nginx ou por S3 com CloudFront.

- **Frontend.** Consulta e apresenta as reservas do usuário em páginas de 10 itens, consulta as salas, envia a solicitação e apresenta a confirmação ou o conflito devolvido pelo backend. Para erros inesperados, a proposta prevê uma mensagem genérica.
- **Backend.** Fornece a listagem paginada de reservas do usuário e a listagem de salas com características e intervalos já reservados. Ao receber um pedido, verifica a disponibilidade antes da confirmação e devolve o conflito quando detectado.
- **Consulta proposta.** Buscar as salas, suas características e os intervalos de ocupação futuros em uma chamada inicial, sem parâmetros de pesquisa. O navegador aplica os filtros de horário, capacidade e recursos localmente. O participante considera o volume adequado dado o número de salas. O horizonte da consulta e a atualização dos dados estão em discussão.

### 2.3 Diagrama de arquitetura

Esboço das responsabilidades propostas, sem definição de processos ou unidades de implantação. As visões C4 e de sequência poderão ser aprofundadas conforme essas fronteiras e as jornadas forem discutidas.

```mermaid
flowchart LR
    F["Frontend no navegador"] -->|"Consulta e solicita reservas"| B["Backend — regras de negócio"]
    B --> P["Camada de persistência"]
```

## 3. Modelo de domínio e persistência

### 3.1 Entidades e conceitos do domínio

**Modelo proposto pelo participante em 2026-11-22 — em discussão.**

| Entidade | Atributos propostos |
|---|---|
| Sala | Id (PK), nome, capacidade, data de criação e atualização |
| Funcionário | Id (PK), nome, data de criação e atualização |
| Reserva | Id (PK), id da sala (FK), id do funcionário (FK), início (data-hora), fim (data-hora), status CONFIRMADA ou CANCELADA, data-hora de criação e atualização |
| Recurso | Id (PK), nome, descrição, data-hora de criação e atualização |
| Recurso-Sala | Id do recurso e id da sala como PK composta, data-hora de criação e atualização |

O participante mantém a data-hora de criação da reserva e retirou sua finalidade de ordenação nesta rodada. A proposta inicial de ordenação por horário reservado e status permanece como referência. Os campos de criação e atualização registram os instantes correspondentes, com informação histórica limitada.

O participante considera um enum no código como alternativa ao catálogo de recursos. Prefere a tabela por permitir acrescentar recursos por inserção de registros, ao custo de manter o catálogo e suas referências. Os filtros já propostos também podem usar um enum para comparar recursos consistentemente.

**Pontos para discussão com o mentor.** Precisar os tipos e as restrições de início e fim. A ordenação por horário e status admite empates entre reservas em salas distintas, e reservas canceladas podem compartilhar o intervalo de outras reservas. Definir um critério final de desempate para a listagem paginada.

### 3.2 Estratégia de persistência

A proposta usa PostgreSQL conforme o [ADR 001 proposto](../adr/001-postgresql-exclusao-de-sobreposicao.md). O detalhamento dos tipos, das referências e das restrições permanece em discussão.

### 3.3 Regras e invariantes

<!-- Descreva as condições que devem permanecer verdadeiras no sistema. -->

---

## 4. Fluxos de negócio

### 4.1 Reserva bem-sucedida

<!-- Descreva o fluxo desde a solicitação até o resultado. -->

### 4.2 Reserva com conflito

<!-- Descreva o comportamento quando há conflito de horários. -->

### 4.3 Outros fluxos do escopo

<!-- Inclua outros fluxos confirmados como necessários. -->

### 4.4 Diagrama de sequência (opcional)

<!-- Adicione um diagrama Mermaid para o fluxo que desejar detalhar. -->

---

## 5. Consistência e concorrência

### 5.1 Garantias necessárias

O participante reafirmou na retomada que a disponibilidade exibida antes do pedido não garante que a sala continuará livre e que a confirmação deve respeitar a exclusividade mesmo diante de solicitações concorrentes. Essas propriedades estão alinhadas aos requisitos confirmados no [enunciado](001-reserva-de-salas.md#requisitos-confirmados-pelo-representante-do-negócio). O mecanismo para garanti-las permanece em aberto.

### 5.2 Estratégia proposta

**Proposta atual do participante em 2026-11-22.** Usar PostgreSQL com exclusion constraint para impedir sobreposição de reservas confirmadas da mesma sala. Justificativa, alternativas, trade-off e validação pendente estão no [ADR 001 proposto](../adr/001-postgresql-exclusao-de-sobreposicao.md).

**Histórico da alternativa de controle otimista.** Os parágrafos seguintes registram o percurso anterior, substituído na proposta atual pela garantia via constraint.

O participante propõe verificar novamente a sobreposição com reservas confirmadas da mesma sala antes de confirmar. Considera controle otimista de concorrência e ainda avalia a entidade a proteger e as alternativas. A estratégia permanece em discussão.

**Proposta do participante em 2026-11-22.** Distinguir a recusa por sobreposição já identificada da rejeição por mudança de versão durante a gravação. Na segunda situação, o frontend informa a alteração concorrente e pede nova tentativa, preservando a possibilidade de o intervalo ainda estar livre. O participante aceita provisoriamente o custo de interação manual diante da expectativa de baixa frequência, que permanece uma hipótese.

**Condições técnicas a demonstrar na discussão.** A comparação da versão deve integrar a gravação condicional atômica. A atualização da versão compartilhada e a inclusão da reserva precisam concluir juntas. A resposta de rejeição por versão deve significar que a tentativa não criou uma reserva. A entidade versionada e as operações que alteram a agenda ainda precisam ser definidas.

### 5.3 Cenários de concorrência

Dois pedidos com sobreposição podem ler a mesma agenda livre antes de qualquer gravação. A estratégia escolhida deve impedir que ambos terminem confirmados.

### 5.4 Estratégia de validação

<!-- Como demonstrar, por meio de testes ou experimentos, que as garantias são atendidas? -->
Os cenários de validação propostos pelo participante estão no [ADR 001](../adr/001-postgresql-exclusao-de-sobreposicao.md#validação-pendente). Os resultados serão registrados após a execução.

---

## 6. Trade-offs, riscos e dúvidas

### 6.1 Alternativas consideradas

<!-- Quais caminhos você considerou e por quê? -->

### 6.2 Trade-offs da proposta

<!-- Quais benefícios e custos acompanham suas escolhas? -->

### 6.3 Riscos identificados

<!-- Quais falhas, limitações ou dificuldades podem surgir? -->

### 6.4 Dúvidas para discussão com o mentor

<!-- Registre os pontos que você deseja investigar durante a revisão. -->

---

## Histórico de revisões

| Versão | Alteração |
|---|---|
| 0.1 | Proposta inicial |
| Rascunho — 2026-11-21 | Registradas as hipóteses estruturais, a jornada atual proposta pelo participante e as garantias já confirmadas, para discussão com o mentor. |
