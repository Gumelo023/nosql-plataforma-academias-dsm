-- Cassandra (banco de Colunas) – histórico de check-ins

CREATE KEYSPACE academia
  WITH replication = {'class': 'NetworkTopologyStrategy', 'sp1': 3};

CREATE TABLE academia.checkins_por_aluno (
  aluno_id   text,
  mes        text,          -- '2027-01'
  momento    timestamp,
  unidade_id text,
  aula_id    text,          -- vazio quando é só musculação
  origem     text,          -- 'qr', 'biometria', 'manual'
  PRIMARY KEY ((aluno_id, mes), momento)
) WITH CLUSTERING ORDER BY (momento DESC);

-- tabela por unidade e dia, só com o código anônimo
CREATE TABLE academia.checkins_por_unidade_dia (
  unidade_id     text,
  dia            date,
  momento        timestamp,
  codigo_anonimo text,
  aula_id        text,
  PRIMARY KEY ((unidade_id, dia), momento, codigo_anonimo)
);

INSERT INTO academia.checkins_por_aluno (aluno_id, mes, momento, unidade_id, aula_id, origem)
VALUES ('a3f1c9e2-57', '2027-01', '2027-01-08 19:02:00-0300', 'UN-OSASCO-CENTRO', '8841', 'qr');

-- frequência do aluno no mês
SELECT momento, unidade_id, aula_id FROM academia.checkins_por_aluno
WHERE aluno_id = 'a3f1c9e2-57' AND mes = '2027-01';
