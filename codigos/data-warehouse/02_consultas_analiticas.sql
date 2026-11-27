-- Consultas analíticas no DW

-- taxa de presença por modalidade nos meses de janeiro
SELECT t.ano, m.nome AS modalidade,
       SUM(f.qtd_presenca) * 100.0 / NULLIF(SUM(f.qtd_reserva), 0) AS taxa_presenca,
       SUM(f.qtd_falta) AS no_shows
FROM fato_participacao_aula f
JOIN dim_tempo t      ON t.sk_tempo = f.sk_tempo
JOIN dim_modalidade m ON m.sk_modalidade = f.sk_modalidade
WHERE t.mes = 1 AND t.ano BETWEEN 2022 AND 2026
GROUP BY t.ano, m.nome
ORDER BY t.ano, taxa_presenca DESC;

-- horários que mais lotam em cada unidade
SELECT u.nome_unidade, t.faixa_horaria, SUM(f.qtd_presenca) AS presencas
FROM fato_participacao_aula f
JOIN dim_unidade u ON u.sk_unidade = f.sk_unidade
JOIN dim_tempo t   ON t.sk_tempo = f.sk_tempo
GROUP BY u.nome_unidade, t.faixa_horaria
ORDER BY u.nome_unidade, presencas DESC;

-- alunos que entraram em janeiro e ainda foram a aulas em março
SELECT a.coorte, COUNT(DISTINCT f.sk_aluno) AS alunos_ativos_marco
FROM fato_participacao_aula f
JOIN dim_aluno a ON a.sk_aluno = f.sk_aluno
JOIN dim_tempo t ON t.sk_tempo = f.sk_tempo
WHERE a.coorte = '2027-01' AND t.ano = 2027 AND t.mes = 3 AND f.qtd_presenca = 1
GROUP BY a.coorte;
