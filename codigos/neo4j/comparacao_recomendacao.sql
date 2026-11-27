-- A mesma recomendação do grafo.cypher escrita em SQL (para comparar)

SELECT am3.modalidade_id, COUNT(DISTINCT am2.aluno_id) AS forca
FROM aluno_modalidade am1
JOIN aluno_modalidade am2 ON am2.modalidade_id = am1.modalidade_id
                         AND am2.aluno_id <> am1.aluno_id
JOIN aluno_modalidade am3 ON am3.aluno_id = am2.aluno_id
WHERE am1.aluno_id = 'a3f1c9e2-57'
  AND am3.modalidade_id NOT IN (SELECT modalidade_id FROM aluno_modalidade
                                WHERE aluno_id = 'a3f1c9e2-57')
GROUP BY am3.modalidade_id ORDER BY forca DESC LIMIT 3;
