# Desafio 001 — Sobreposição e reservas válidas no PostgreSQL

Executado em 29/11/2026 no PostgreSQL 17.12, em contêiner descartável sem rede. O [roteiro](experimento-001.sh) cria um banco temporário, habilita `btree_gist` e aplica a exclusão por igualdade de sala e sobreposição de intervalo apenas a reservas confirmadas. Os intervalos incluem o início e excluem o fim, no formato `[início, fim)`.

## Reservas concorrentes com sobreposição

A solicita 09h–10h e B solicita 09h30–10h30 na mesma sala. Antes de encerrar A, uma conexão independente verifica em `pg_blocking_pids` que B aguarda A. Uma terceira conexão consulta o estado persistido no fim.

| Desfecho de A | Resultado de B | Reservas confirmadas |
|---|---|---|
| Commit | SQLSTATE `23P01` na constraint `reserva_sem_sobreposicao` | Apenas A |
| Rollback | Inserção confirmada | Apenas B |

## Reservas válidas

A hipótese era que a restrição permitiria intervalos consecutivos na mesma sala, sobreposição em salas distintas e reutilização de um intervalo após o cancelamento confirmado. Nos dois casos concorrentes, o roteiro envia a inserção de B com a transação de A aberta. Uma conexão independente verifica o estado persistido após cada cenário.

| Cenário | Solicitações | Estado persistido |
|---|---|---|
| Mesma sala, intervalos consecutivos | A na sala 1 das 09h às 10h e B na sala 1 das 10h às 11h | A e B confirmadas |
| Salas diferentes, intervalos sobrepostos | A na sala 1 das 09h às 10h e B na sala 2 das 09h30 às 10h30 | A e B confirmadas |
| Reutilização do intervalo após cancelamento | A cancelada e B inserida na mesma sala, das 09h às 10h | A cancelada e B confirmada |

Os três critérios passaram. Nos dois cenários concorrentes válidos, B confirmou antes do commit de A. O critério de aceite foi o estado persistido ao final. A validação do fluxo de cancelamento pelo backend e das respostas da API fica para os testes de integração.

## Reprodução

Execute em PowerShell, na pasta deste documento, com Docker em modo Linux e a imagem indicada disponível.

```powershell
$roteiro = (Resolve-Path -LiteralPath 'experimento-001.sh').Path
$script = [Convert]::ToBase64String([IO.File]::ReadAllBytes($roteiro))
docker run --rm --network none --user postgres mirror.gcr.io/library/postgres@sha256:97fb53376be3e4fb1a8a61421daa69dcc3bf2fa39bda3259f5245f9a455af1a9 bash -c 'echo $1 | base64 -d | bash' roteiro $script
```
