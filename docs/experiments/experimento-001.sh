#!/usr/bin/env bash
# Executar como postgres em um contêiner descartável da imagem oficial.
set -euo pipefail
export LC_ALL=C
work=$(mktemp -d)
export PGHOST="$work"
initdb -D "$work/data" -A trust >/dev/null
pg_ctl -D "$work/data" -o "-k $work -c listen_addresses=''" -l "$work/server.log" -w start >/dev/null
trap 'pg_ctl -D "$work/data" -m immediate -w stop >/dev/null' EXIT
sql() { psql -X -v ON_ERROR_STOP=1 -Atq "$@"; }
sql -c 'SELECT version()'
sql <<'SQL'
CREATE EXTENSION btree_gist;
CREATE TABLE reserva (
    autor text NOT NULL,
    sala integer NOT NULL,
    periodo tsrange NOT NULL,
    status text NOT NULL,
    CONSTRAINT reserva_sem_sobreposicao EXCLUDE USING gist
      (sala WITH =, periodo WITH &&) WHERE (status = 'CONFIRMADA')
);
SQL
for action in COMMIT ROLLBACK; do
    sql -c 'TRUNCATE reserva'
    fifo="$work/a-$action"
    mkfifo "$fifo"
    PGAPPNAME=sessao_a sql <"$fifo" >"$work/a.log" &
    a_pid=$!
    exec 3>"$fifo"
    cat >&3 <<SQL
BEGIN;
INSERT INTO reserva VALUES ('A', 1, '[2026-11-30 09:00,2026-11-30 10:00)', 'CONFIRMADA');
\! touch $work/a-ready-$action
SQL
    for i in {1..100}; do
        [[ -f "$work/a-ready-$action" ]] && break
        sleep .1
    done
    [[ -f "$work/a-ready-$action" ]]
    PGAPPNAME=sessao_b sql -v VERBOSITY=verbose -c "INSERT INTO reserva VALUES ('B', 1, '[2026-11-30 09:30,2026-11-30 10:30)', 'CONFIRMADA')" >"$work/b.log" 2>&1 &
    b_pid=$!
    for i in {1..100}; do
        blocked=$(sql -c "SELECT count(*) FROM pg_stat_activity a, pg_stat_activity b WHERE a.application_name='sessao_a' AND b.application_name='sessao_b' AND a.pid=ANY(pg_blocking_pids(b.pid))")
        [[ "$blocked" == 1 ]] && break
        sleep .1
    done
    [[ "$blocked" == 1 ]]
    printf '%s;\n' "$action" >&3
    exec 3>&-
    wait "$a_pid"
    rc=0
    wait "$b_pid" || rc=$?
    rows=$(sql -c "SELECT autor FROM reserva WHERE sala=1 AND status='CONFIRMADA' ORDER BY autor")
    if [[ "$action" == COMMIT ]]; then
        [[ "$rc" != 0 && "$rows" == A ]]
        grep -E '23P01:.*reserva_sem_sobreposicao' "$work/b.log"
    else
        [[ "$rc" == 0 && "$rows" == B ]]
    fi
    echo "A=$action B_bloqueada_por_A=$blocked psql_B=$rc titulares_confirmados=$rows"
done

for scenario in consecutivas salas_distintas; do
    sql -c 'TRUNCATE reserva'
    fifo="$work/a-$scenario"
    mkfifo "$fifo"
    PGAPPNAME=sessao_a sql <"$fifo" >"$work/a.log" 2>&1 &
    a_pid=$!
    exec 3>"$fifo"
    cat >&3 <<SQL
BEGIN;
INSERT INTO reserva VALUES ('A', 1, '[2026-11-30 09:00,2026-11-30 10:00)', 'CONFIRMADA');
\! touch $work/a-ready-$scenario
SQL
    for i in {1..100}; do
        [[ -f "$work/a-ready-$scenario" ]] && break
        sleep .1
    done
    [[ -f "$work/a-ready-$scenario" ]]
    if [[ "$scenario" == consecutivas ]]; then
        room=1
        start=10:00
        end=11:00
    else
        room=2
        start=09:30
        end=10:30
    fi
    (
        PGAPPNAME=sessao_b sql -c "INSERT INTO reserva VALUES ('B', $room, '[2026-11-30 $start,2026-11-30 $end)', 'CONFIRMADA')"
        touch "$work/b-done-$scenario"
    ) 3>&- >"$work/b.log" 2>&1 &
    b_pid=$!
    blocked=0
    for i in {1..100}; do
        [[ -f "$work/b-done-$scenario" ]] && break
        blocked=$(sql -c "SELECT count(*) FROM pg_stat_activity a, pg_stat_activity b WHERE a.application_name='sessao_a' AND b.application_name='sessao_b' AND a.pid=ANY(pg_blocking_pids(b.pid))")
        [[ "$blocked" == 1 ]] && break
        sleep .1
    done
    if [[ "$blocked" == 0 && ! -f "$work/b-done-$scenario" ]]; then
        cat "$work/b.log"
        exit 1
    fi
    printf 'COMMIT;\n' >&3
    exec 3>&-
    wait "$a_pid"
    wait "$b_pid"
    rows=$(sql -c "SELECT autor || ':' || sala FROM reserva WHERE status='CONFIRMADA' ORDER BY autor")
    [[ "$rows" == "$(printf 'A:1\nB:%s' "$room")" ]]
    printf '%s: B_bloqueada_por_A=%s\n%s\n' "$scenario" "$blocked" "$rows"
done

sql -c 'TRUNCATE reserva'
sql -c "INSERT INTO reserva VALUES ('A', 1, '[2026-11-30 09:00,2026-11-30 10:00)', 'CONFIRMADA')"
sql -c "UPDATE reserva SET status='CANCELADA' WHERE autor='A'"
sql -c "INSERT INTO reserva VALUES ('B', 1, '[2026-11-30 09:00,2026-11-30 10:00)', 'CONFIRMADA')"
rows=$(sql -c "SELECT autor || ':' || status FROM reserva ORDER BY autor")
[[ "$rows" == $'A:CANCELADA\nB:CONFIRMADA' ]]
printf 'apos_cancelamento:\n%s\n' "$rows"

