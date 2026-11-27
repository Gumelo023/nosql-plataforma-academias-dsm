-- Parte da transformação do ETL: presença, falta ou cancelamento

INSERT INTO fato_participacao_aula (sk_tempo, sk_aluno, sk_unidade, sk_modalidade,
       sk_instrutor, sk_plano, id_aula_ocorrencia,
       qtd_reserva, qtd_presenca, qtd_falta, qtd_cancelamento, antecedencia_reserva_h)
SELECT dt.sk_tempo, map.sk_aluno, du.sk_unidade, dm.sk_modalidade,
       di.sk_instrutor, dp.sk_plano, r.aula_id,
       1,
       CASE WHEN c.aluno_id IS NOT NULL THEN 1 ELSE 0 END,
       CASE WHEN c.aluno_id IS NULL AND r.cancelada = FALSE THEN 1 ELSE 0 END,
       CASE WHEN r.cancelada THEN 1 ELSE 0 END,
       EXTRACT(EPOCH FROM (r.inicio_aula - r.reservado_em)) / 3600
FROM stg_reservas r
LEFT JOIN (SELECT DISTINCT aluno_id, aula_id FROM stg_checkins) c   -- tira duplicados
       ON c.aluno_id = r.aluno_id AND c.aula_id = r.aula_id
JOIN cofre_mapa_aluno map ON map.aluno_id = r.aluno_id               -- área restrita
JOIN dim_tempo dt      ON dt.data = CAST(r.inicio_aula AS DATE)
                      AND dt.hora = CAST(r.inicio_aula AS TIME)
JOIN dim_unidade du    ON du.nome_unidade = r.unidade
JOIN dim_modalidade dm ON dm.nome = r.modalidade_padronizada
JOIN dim_instrutor di  ON di.codigo_instrutor = r.instrutor_id
JOIN dim_plano dp      ON dp.nome_plano = r.plano;
