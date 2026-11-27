// Neo4j (banco de Grafos) – alunos, instrutores e modalidades

CREATE CONSTRAINT aluno_id IF NOT EXISTS FOR (a:Aluno) REQUIRE a.id IS UNIQUE;

CREATE (ana:Aluno {id:'a3f1c9e2-57', codigo:'Aluno_9921'}),
       (bruno:Aluno {id:'b77d0a14-02', codigo:'Aluno_4410'}),
       (carla:Aluno {id:'c90e11f3-88', codigo:'Aluno_1287'}),
       (spin:Modalidade {nome:'Spinning'}),
       (func:Modalidade {nome:'Funcional'}),
       (yoga:Modalidade {nome:'Yoga'}),
       (rafael:Instrutor {id:'INS-012', nome:'Rafael'}),
       (livia:Instrutor {id:'INS-020', nome:'Lívia'}),
       (ana)-[:PRATICA {desde:'2027-01'}]->(spin),
       (ana)-[:PRATICA {desde:'2027-01'}]->(func),
       (bruno)-[:PRATICA]->(spin), (bruno)-[:PRATICA]->(func),
       (carla)-[:PRATICA]->(spin), (carla)-[:PRATICA]->(yoga),
       (rafael)-[:MINISTRA]->(spin), (rafael)-[:MINISTRA]->(func),
       (livia)-[:MINISTRA]->(yoga),
       (ana)-[:INDICOU {em:'2027-02-10'}]->(bruno);


// ---------- recomendação de modalidades ----------
MATCH (eu:Aluno {id:'a3f1c9e2-57'})-[:PRATICA]->(m:Modalidade)
      <-[:PRATICA]-(outro:Aluno)-[:PRATICA]->(sugestao:Modalidade)
WHERE NOT (eu)-[:PRATICA]->(sugestao)
RETURN sugestao.nome, COUNT(DISTINCT outro) AS forca
ORDER BY forca DESC LIMIT 3;


// ---------- outras consultas ----------
// instrutores que podem substituir o Rafael na aula de Funcional
MATCH (i:Instrutor)-[:MINISTRA]->(:Modalidade {nome:'Funcional'})
WHERE i.id <> 'INS-012'
RETURN i.nome;

// amigos indicados pela Ana (até 2 níveis de indicação)
MATCH (:Aluno {id:'a3f1c9e2-57'})-[:INDICOU*1..2]->(indicado:Aluno)
RETURN indicado.codigo;

// guardar no grafo uma regra encontrada na mineração (seção 6.2)
MATCH (a:Modalidade {nome:'Spinning'}), (b:Modalidade {nome:'Funcional'})
MERGE (a)-[r:ASSOCIADA_A]->(b)
SET r.suporte = 0.12, r.confianca = 0.60, r.lift = 2.0;
