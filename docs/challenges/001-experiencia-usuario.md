# Desafio 001 — Experiência do usuário

Referência de negócio: [enunciado do desafio](001-reserva-de-salas.md), seção **Requisitos confirmados pelo representante do negócio**. As jornadas e os estados abaixo interpretam essas regras; não constituem validação de uma interface pelo stakeholder.

Este documento concentra as jornadas, interações, estados e propostas de UX do desafio. As sugestões do participante e da mentoria são identificadas como **proposta não validada** ou **Proposta de UX — a validar**. Em divergências ou omissões, prevalecem os requisitos do enunciado.

## Jornadas

### Consultar disponibilidade e escolher uma sala

**Base confirmada:** o funcionário consulta salas livres para um intervalo e escolhe conforme capacidade e recursos necessários. Há salas de 4, 6, 8 e 12 lugares; somente a de 12 tem videoconferência. Todas têm acesso sem degraus.

**Esclarecimento confirmado em 2026-11-21:** ao escolher a sala, o funcionário consegue consultar dentro do sistema a capacidade de participantes e os recursos de cada sala, incluindo se possui videoconferência. O formato da apresentação não foi definido. Fonte: [Esclarecimentos com stakeholders](001-reserva-de-salas.md#esclarecimentos-com-stakeholders).

O funcionário informa o intervalo, consulta a disponibilidade e escolhe uma sala adequada. Os horários seguem `America/Sao_Paulo`, de segunda a sexta entre 8h e 18h, com início e fim em múltiplos de 15 minutos e duração de 15 minutos a 2 horas. O resultado permite identificar quais salas estão livres naquele intervalo. A consulta não garante a reserva: a disponibilidade pode mudar antes do pedido.

**Hipótese do participante, não validada:** informar quantidade de participantes e recursos para filtrar as salas. A filtragem automática não é requisito confirmado.

### Solicitar uma reserva e consultar seu resultado

**Proposta do participante — a validar, retomada em 2026-11-21:** a solicitação começa em **Minhas reservas**. O funcionário inicia um novo pedido, consulta e filtra disponibilidade por horário, capacidade e recursos, seleciona uma sala e confirma a solicitação. Essa é a proposta atual para a entrada da jornada de reserva; a alternativa anterior prevê acesso à consulta também pela página inicial. A organização da navegação continua em discussão.

**Proposta de UX — a validar:** oferecer em Minhas reservas a ação **Nova reserva**. Apresentar intervalo, capacidade desejada e recursos como critérios da consulta, exibir as salas resultantes com suas características e permitir revisar sala e intervalo antes de enviar o pedido. Recomenda-se manter os critérios preenchidos se uma nova consulta for necessária, para reduzir retrabalho. O uso de filtros e essa apresentação são propostas de interação; operações confirmou a consulta de disponibilidade e a exibição das características das salas, sem exigir filtragem automática. O ponto a validar é se esse percurso atende à tarefa do funcionário.

**Base confirmada:** o funcionário solicita a sala para o intervalo e consulta se o pedido foi confirmado ou recusado por conflito. Para pedidos válidos, a decisão é automática, sem aprovação humana. A reserva fica em nome do solicitante.

O funcionário envia o pedido e consulta o resultado correspondente. Uma consulta anterior de disponibilidade não equivale a confirmação. Pedidos quase simultâneos com sobreposição na mesma sala não podem gerar reservas confirmadas sobrepostas. Reservas consecutivas são permitidas. O canal e a forma de apresentar ou recuperar o resultado ainda dependem do desenho da interação.

**Esclarecimento confirmado em 2026-11-21:** se a tentativa for recusada por conflito antes do registro, basta comunicar claramente o conflito naquele momento. Não é obrigatório criar um item recusado para consulta posterior nem manter histórico dessas recusas imediatas. A consulta das reservas efetivadas permanece no escopo. Fonte: [Esclarecimentos com stakeholders](001-reserva-de-salas.md#esclarecimentos-com-stakeholders). Esse esclarecimento não resolve os casos de falha de comunicação com resultado desconhecido.

### Cancelar uma reserva própria

**Base confirmada:** o titular solicita o cancelamento de uma reserva sua que ainda não começou. O resultado esperado é o cancelamento e a liberação do intervalo para consulta de disponibilidade e novas reservas. Pertencer à mesma equipe não concede permissão para cancelar reservas de terceiros.

Uma mudança de horário é feita por cancelamento e novo pedido; trocas e negociações estão fora do incremento. O novo pedido continua sujeito à disponibilidade, sem garantia de sucesso por ter havido cancelamento.

### Acessar e navegar — proposta não validada

**Proposta do participante — a validar:** o funcionário informa usuário de teste e senha e confirma o acesso. Após autenticação, acessa uma página inicial com **Minhas reservas** e **Consultar disponibilidade das salas**.

Em **Minhas reservas**, a proposta apresenta sala, data e horário e status (confirmada ou cancelada), nessa ordem, com ordenação por horário crescente e depois por status, além de um controle à direita de cada item para acessar os **Detalhes da reserva**. Na rodada de 2026-11-22, o participante propôs páginas de 10 reservas consultadas no backend. Os controles de navegação entre páginas seguem em aberto. A alternativa anterior de incluir itens recusados permanece opcional: recusas imediatas por conflito não exigem histórico, conforme o esclarecimento de operações.

**Limite confirmado:** identidades de teste são aceitas no laboratório, desde que seja verificável que somente o titular cancela sua reserva. Usuário e senha, navegação, listagem e ordenação são propostas do participante, não exigências do negócio. Login corporativo está fora do primeiro incremento.

#### Responsabilidades propostas e dependências técnicas — não aprovadas

Detalhes preservados da elaboração do participante para sustentar a experiência, sem constituir nova decisão arquitetural:

- **Frontend no acesso:** limitar o número de caracteres dos campos de usuário e senha (valores ainda não definidos), enviar a solicitação ao backend na confirmação, traduzir as respostas de erro para o usuário e direcionar à página inicial em caso de sucesso.
- **Backend no acesso:** validar os dados de entrada e as restrições dos campos, a existência do usuário e a correspondência da senha; devolver erros de natureza do cliente quando essas validações falharem. Os limites e o contrato dessas respostas permanecem a definir.
- **Sessão:** a proposta técnica prevê devolver um token com expiração, usado pelo frontend nas chamadas subsequentes, com renovação do token e de sua expiração nessas chamadas. O mecanismo permanece proposto e não aprovado por esta consolidação.
- **Navegação e listagem:** o frontend apresenta as opções iniciais, direciona para Minhas reservas, faz as consultas necessárias e exibe a listagem após receber os dados. O backend valida a autenticação e processa as solicitações. Também havia atribuição de exibição da página ao backend; essa sobreposição de responsabilidades permanece pendente de conciliação, sem definir aqui a estratégia de renderização.

## Estados da interface

### Comportamentos derivados dos requisitos confirmados

| Situação | Informação ou comportamento observável |
|---|---|
| Consulta de disponibilidade | Identifica as salas livres para o intervalo consultado, inclusive quando nenhuma estiver livre; não representa reserva confirmada. |
| Escolha da sala | Permite consultar no próprio sistema a capacidade de participantes e os recursos de cada sala, incluindo a presença ou ausência de videoconferência. |
| Pedido confirmado | Permite ao solicitante identificar que a sala foi reservada para o intervalo solicitado. |
| Pedido recusado por conflito | Permite distinguir a recusa da confirmação, inclusive quando a sala aparecia livre na consulta anterior. Quando a recusa ocorre antes do registro, basta informar o conflito na tentativa, sem exigir um item recusado para consulta posterior. |
| Reserva própria ainda não iniciada | Pode ser cancelada pelo titular. |
| Reserva cancelada | O intervalo fica liberado e isso se reflete na consulta de disponibilidade. |
| Reserva de terceiro ou já iniciada | Não pode ser cancelada pelo solicitante nessa condição; ocultação de ações, desabilitação e mensagens não estão definidas. |
| Intervalo fora das restrições | Não atende às regras confirmadas; a forma de orientar e apresentar a validação ainda não está definida. |

### Estados propostos pelo participante, ainda não validados

Propostas do participante consolidadas neste documento, sem validação específica do stakeholder.

| Situação | Comportamento proposto |
|---|---|
| Usuário ou senha sem preenchimento | Confirmação de acesso desabilitada. |
| Usuário inexistente ou senha incorreta | Mensagem específica para cada caso. |
| Falha interna no acesso | Mensagem genérica de erro interno. |
| Falha de autenticação em chamadas posteriores | Redirecionamento para o acesso ao sistema. |
| Carregamento de Minhas reservas concluído | Apresentação da listagem após receber as informações. |
| Solicitação de reserva concluída | O frontend apresenta a confirmação ou informa o conflito, conforme a resposta do backend. |
| Rejeição por mudança concorrente de versão — alternativa anterior | Feedback associado ao controle otimista explorado em 2026-11-22. A proposta atual adota exclusão de sobreposição no PostgreSQL e trata a violação dessa constraint como conflito de agenda. Fonte da evolução arquitetural, ainda proposta, no [ADR 001](../adr/001-postgresql-exclusao-de-sobreposicao.md). |
| Erro inesperado durante a jornada | O frontend exibe uma mensagem genérica. O tratamento de um pedido cujo resultado seja desconhecido segue em aberto. |
| Falha ao carregar Minhas reservas, exceto autenticação | Mensagem genérica de erro interno e permanência na página inicial. |

O feedback durante operações em andamento não foi definido pelo participante. A sugestão abaixo cobre consulta e envio na jornada de solicitação. O tratamento de uma falha em que o resultado de uma reserva ou cancelamento seja desconhecido permanece em aberto.

**Proposta de UX — a validar para a jornada de solicitação:** indicar que a consulta está em andamento, informar quando nenhuma sala corresponder aos critérios e permitir ajustá-los. Após o envio do pedido, apresentar confirmação ou recusa por conflito conforme o resultado recebido. Em caso de conflito, manter os critérios e oferecer nova consulta. A confirmação da solicitação pelo usuário precede o resultado do sistema e não equivale a uma reserva confirmada. O tratamento de resultado desconhecido continua em aberto.

## Alternativas consideradas

- **Preferência confirmada de operações:** uso sem instalar outro aplicativo. Uma página interna no navegador, divulgada por link no Teams, seria bem aceita; o próprio Teams também é opção. Fonte: [Preferência de operações para o canal de atendimento](001-reserva-de-salas.md#preferência-de-operações-para-o-canal-de-atendimento). A escolha do canal cabe ao participante e a integração com Teams é opcional.
- **Proposta do participante:** interface web com acesso por usuário e senha e navegação pela página inicial. Está alinhada à opção de navegador aceita por operações, mas não há validação específica desse fluxo nem comparação de benefícios e limitações registrada.
- **Retomada de 2026-11-21 — proposta do participante:** iniciar a solicitação em Minhas reservas, com consulta filtrada antes da escolha e do envio. A entrada pela página inicial é uma alternativa anterior. A justificativa e a validação do percurso atual permanecem em discussão.

## Questões em aberto

As pendências abaixo decorrem do desenho proposto; não substituem a indicação do enunciado de que não havia questão de negócio pendente na rodada registrada.

| Questão ou hipótese | Como esclarecer ou validar |
|---|---|
| Login por usuário e senha, mensagens distintas de credenciais e retorno ao acesso | Validar a experiência com o stakeholder se esse fluxo for mantido; o participante decide o mecanismo de identidade de teste e sessão. |
| Navegação por Minhas reservas, campos, ordenação e detalhes | A proposta prevê páginas de 10 reservas. Detalhar a navegação entre páginas e validar os pontos relevantes com o stakeholder. |
| Filtragem por quantidade de participantes e recursos | Confirmar com o stakeholder se a hipótese de filtros descrita na jornada de consulta corresponde ao comportamento desejado. |
| Restrições dos campos, contrato de erros, renovação de sessão e responsabilidades de exibição | O participante deve detalhar os limites e a proposta técnica e conciliar a atribuição de exibição entre frontend e backend; esta consolidação não aprova esses mecanismos. |
| Solicitação iniciada em Minhas reservas | Discutir a justificativa do percurso com o participante e validar sua adequação à tarefa com o stakeholder quando necessário. |
| Operação em andamento ou falha sem resultado conhecido na reserva ou cancelamento | Discutir o feedback esperado com o stakeholder e as garantias possíveis com o participante, sem equiparar falha de comunicação a recusa ou cancelamento. |

**Dependências de decisão arquitetural:** os detalhes técnicos de acesso e sessão estão preservados na subseção Responsabilidades propostas e dependências técnicas, sem aprovação implícita.

**Impacto do esclarecimento sobre recusas imediatas:** a inclusão de itens recusados em Minhas reservas é opcional e pode ser reavaliada pelo participante. A decisão de persistir tentativas por razões técnicas não é determinada pela necessidade de exibir um histórico ao usuário.

**Impacto da exibição de capacidade e recursos:** a interface de consulta e escolha deve disponibilizar essas informações. A hipótese de filtragem continua não validada; este esclarecimento não determina como obter ou armazenar os dados.

## Validações com stakeholders

- **Base disponível:** o enunciado registra requisitos confirmados pelo representante do negócio e a preferência de operações pelo canal. Não há transcrição separada nem data dessas interações nos documentos consultados. Não foi localizada validação específica das telas propostas.
- **2026-11-21 — consolidação documental, sem nova validação de stakeholder:** preenchidas Jornadas, Estados da interface, Alternativas consideradas, Questões em aberto e esta seção, a partir do enunciado e das propostas do participante. Nenhum novo requisito ou mudança de escopo foi confirmado nesta operação. Próximo passo: esclarecer as pendências relevantes conforme o desenho evoluir, sem tornar a aprovação integral de UX uma condição para avançar.
- **2026-11-21 — representante de operações simulado:** o participante perguntou se uma recusa por conflito anterior ao registro exigia item consultável posteriormente. Confirmado que a mensagem de conflito na tentativa é suficiente e que o histórico dessas recusas não é obrigatório. Fonte: [Esclarecimentos com stakeholders](001-reserva-de-salas.md#esclarecimentos-com-stakeholders). Atualizadas Jornadas, Estados da interface, Questões em aberto (impacto sobre a proposta) e este registro. A persistência técnica permanece com o participante; falhas com resultado desconhecido continuam em aberto.
- **2026-11-21 — representante de operações simulado:** confirmada a consulta de capacidade e recursos de cada sala dentro do sistema durante a escolha. Fonte: [Esclarecimentos com stakeholders](001-reserva-de-salas.md#esclarecimentos-com-stakeholders). Atualizadas a jornada de consulta e escolha, os estados da interface, o impacto sobre a proposta e este registro. Filtragem automática continua não validada; formato de apresentação e solução técnica não foram decididos.
- **2026-11-21 — retomada com o participante, sem validação de stakeholder:** registrada a proposta de iniciar a solicitação em Minhas reservas, consultar e filtrar disponibilidade, escolher a sala e enviar o pedido. Acrescentadas sugestões de ação Nova reserva, revisão antes do envio e feedback de consulta e conflito. Atualizadas Jornadas, Estados da interface, Alternativas consideradas e Questões em aberto. As propostas permanecem a validar, com dependências arquiteturais em aberto.
- **2026-11-22 — reorganização documental solicitada pelo participante, sem validação de stakeholder:** centralizadas aqui as informações de acesso, navegação, listagem e feedback, incluindo responsabilidades e dependências técnicas ainda propostas. Preservadas as alternativas anteriores e as pendências, sem introduzir novos requisitos ou aprovar mecanismos técnicos.
