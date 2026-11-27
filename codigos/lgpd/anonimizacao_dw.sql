-- Direito ao esquecimento – anonimização definitiva no DW

-- 1) quebra a ligação entre a pessoa e o DW
DELETE FROM cofre_mapa_aluno WHERE aluno_id = 'a3f1c9e2-57';

-- 2) deixa a dimensão mais genérica (a tabela fato não é alterada)
UPDATE dim_aluno
SET codigo_anonimo  = 'Excluido_LGPD',
    faixa_etaria    = '18-34',
    data_matricula  = NULL,
    canal_aquisicao = NULL,
    status          = 'excluido_lgpd'
WHERE sk_aluno = 48213;

-- 3) checagem de k-anonimato (k = 5): combinações com menos de 5 pessoas
SELECT a.faixa_etaria, u.cidade, m.nome, COUNT(DISTINCT f.sk_aluno) AS pessoas
FROM fato_participacao_aula f
JOIN dim_aluno a      ON a.sk_aluno = f.sk_aluno
JOIN dim_unidade u    ON u.sk_unidade = f.sk_unidade
JOIN dim_modalidade m ON m.sk_modalidade = f.sk_modalidade
WHERE a.status = 'excluido_lgpd'
GROUP BY a.faixa_etaria, u.cidade, m.nome
HAVING COUNT(DISTINCT f.sk_aluno) < 5;


-- ---------- controle de acesso ----------
CREATE ROLE analista;
CREATE VIEW vw_participacao AS
  SELECT f.*, a.faixa_etaria, a.coorte
  FROM fato_participacao_aula f JOIN dim_aluno a ON a.sk_aluno = f.sk_aluno;

GRANT SELECT ON vw_participacao TO analista;          -- só a visão anonimizada
REVOKE ALL ON cofre_mapa_aluno FROM PUBLIC;           -- só o ETL acessa o cofre
