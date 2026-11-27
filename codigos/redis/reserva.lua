-- Script de reserva atômica (evita overbooking)

-- KEYS[1] = vagas:aula:8841   KEYS[2] = reservas:aula:8841   ARGV[1] = aluno_id
if redis.call('SISMEMBER', KEYS[2], ARGV[1]) == 1 then
  return -2                                  -- aluno já tem reserva nessa aula
end
local restantes = redis.call('DECR', KEYS[1])
if restantes < 0 then
  redis.call('INCR', KEYS[1])                -- devolve, aula lotada
  return -1
end
redis.call('SADD', KEYS[2], ARGV[1])
return restantes                             -- vagas que sobraram

-- chamada:
-- EVAL "<script>" 2 vagas:aula:8841 reservas:aula:8841 a3f1c9e2-57
