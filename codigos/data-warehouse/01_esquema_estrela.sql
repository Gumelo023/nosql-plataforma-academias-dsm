-- Data Warehouse – esquema estrela de participações em aulas

-- Dimensões
CREATE TABLE dim_tempo (
  sk_tempo                   INT PRIMARY KEY,
  data                       DATE NOT NULL,
  hora                       TIME,
  faixa_horaria              VARCHAR(20),
  dia_semana                 VARCHAR(15),
  fim_de_semana              BOOLEAN,
  mes                        SMALLINT,
  trimestre                  SMALLINT,
  ano                        SMALLINT,
  periodo_campanha_matricula BOOLEAN,
  feriado                    BOOLEAN
);

CREATE TABLE dim_aluno (
  sk_aluno        INT PRIMARY KEY,
  codigo_anonimo  VARCHAR(20),
  faixa_etaria    VARCHAR(10),
  genero          VARCHAR(20),
  data_matricula  DATE,
  coorte          VARCHAR(7),          -- '2027-01'
  canal_aquisicao VARCHAR(30),
  status          VARCHAR(20),
  vigente_de      DATE,                -- SCD tipo 2
  vigente_ate     DATE,
  versao_atual    BOOLEAN
);

CREATE TABLE dim_unidade (
  sk_unidade   INT PRIMARY KEY,
  nome_unidade VARCHAR(60),
  sala         VARCHAR(30),
  bairro       VARCHAR(60),
  cidade       VARCHAR(60),
  uf           CHAR(2),
  regiao       VARCHAR(30),
  porte        VARCHAR(10)
);

CREATE TABLE dim_modalidade (
  sk_modalidade     INT PRIMARY KEY,
  nome              VARCHAR(40),
  categoria         VARCHAR(30),
  intensidade       VARCHAR(10),
  duracao_padrao    SMALLINT,
  capacidade_padrao SMALLINT
);

CREATE TABLE dim_instrutor (
  sk_instrutor     INT PRIMARY KEY,
  codigo_instrutor VARCHAR(20),
  especialidade    VARCHAR(40),
  tempo_de_casa    SMALLINT
);

CREATE TABLE dim_plano (
  sk_plano              INT PRIMARY KEY,
  nome_plano            VARCHAR(60),
  tipo                  VARCHAR(30),
  periodicidade         VARCHAR(15),
  valor_faixa           VARCHAR(20),
  modalidades_incluidas VARCHAR(200)
);


-- Tabela fato
CREATE TABLE fato_participacao_aula (
  sk_tempo               INT NOT NULL REFERENCES dim_tempo(sk_tempo),
  sk_aluno               INT NOT NULL REFERENCES dim_aluno(sk_aluno),
  sk_unidade             INT NOT NULL REFERENCES dim_unidade(sk_unidade),
  sk_modalidade          INT NOT NULL REFERENCES dim_modalidade(sk_modalidade),
  sk_instrutor           INT NOT NULL REFERENCES dim_instrutor(sk_instrutor),
  sk_plano               INT NOT NULL REFERENCES dim_plano(sk_plano),
  id_aula_ocorrencia     VARCHAR(20) NOT NULL,     -- dimensão degenerada
  qtd_reserva            SMALLINT DEFAULT 0,
  qtd_presenca           SMALLINT DEFAULT 0,
  qtd_falta              SMALLINT DEFAULT 0,
  qtd_cancelamento       SMALLINT DEFAULT 0,
  minutos_treino         DECIMAL(5,1),
  calorias_estimadas     DECIMAL(6,1),
  antecedencia_reserva_h DECIMAL(6,1),
  nota_avaliacao         DECIMAL(2,1),
  PRIMARY KEY (sk_aluno, id_aula_ocorrencia)
);
