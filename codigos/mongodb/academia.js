// MongoDB (banco de Documentos) – planos, treinos e alunos
// Executar no mongosh

use academia

// planos: obriga só os campos que todo plano tem
db.createCollection("planos", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["_id", "nome", "periodicidade", "valor_mensal"],
    properties: {
      nome:          { bsonType: "string" },
      periodicidade: { enum: ["mensal", "trimestral", "semestral", "anual"] },
      valor_mensal:  { bsonType: ["double", "decimal"], minimum: 0 }
    }
  }}
})

// treinos: cada tipo pode ter campos diferentes, só esses três são obrigatórios
db.createCollection("treinos", {
  validator: { $jsonSchema: {
    bsonType: "object",
    required: ["aluno_id", "tipo", "criado_em"],
    properties: {
      aluno_id:  { bsonType: "string" },
      tipo:      { bsonType: "string" },
      criado_em: { bsonType: "date" }
    }
  }}
})

db.createCollection("alunos")


// ---------- documento de plano ----------
db.planos.insertOne({
  "_id": "PLN-ANUAL-BLACK",
  "nome": "Plano Black Anual",
  "periodicidade": "anual",
  "valor_mensal": 129.90,
  "acesso_unidades": "todas",
  "modalidades_incluidas": ["Musculação", "Spinning", "Funcional", "Yoga"],
  "beneficios": { "convidado_por_mes": 5, "avaliacao_fisica": "trimestral" },
  "regras": {
    "freeze": { "permitido": true, "dias_maximos_ano": 30 },
    "fidelidade_meses": 12,
    "multa_cancelamento_percentual": 10
  },
  "campanha": { "codigo": "VERAO2027", "vigencia": ["2027-01-02", "2027-02-28"] },
  "versao": 7,
  "atualizado_em": ISODate("2026-11-20T13:15:00Z")
})


// ---------- documentos de treino ----------
db.treinos.insertMany([
  {
    "_id": "TRN-000981",
    "aluno_id": "a3f1c9e2-57",
    "instrutor_id": "INS-012",
    "tipo": "musculacao",
    "objetivo": "hipertrofia",
    "divisao": "A",
    "exercicios": [
      { "nome": "Supino reto", "series": 4, "repeticoes": "8-10",
        "carga_kg": 40, "descanso_s": 90 },
      { "nome": "Crucifixo", "series": 3, "repeticoes": 12, "carga_kg": 14 }
    ],
    "criado_em": ISODate("2026-11-18T22:02:00Z")
  },
  {
    "_id": "TRN-000982",
    "aluno_id": "a3f1c9e2-57",
    "tipo": "corrida",
    "objetivo": "5 km abaixo de 30 min",
    "sessoes": [
      { "dia": "terça", "distancia_km": 4, "pace_alvo": "6:10", "zona_fc": "Z2" },
      { "dia": "sábado", "intervalado": { "tiros": 6, "metros": 400,
        "recuperacao_s": 90 } }
    ],
    "dispositivo": { "tipo": "relógio GPS", "sincronizado": true },
    "criado_em": ISODate("2026-11-19T10:40:00Z")
  },
  {
    "_id": "TRN-000990",
    "aluno_id": "b77d0a14-02",
    "tipo": "natacao",
    "estilos": ["crawl", "costas"],
    "metragem_total": 1500,
    "series": [ { "estilo": "crawl", "repeticoes": 10, "metros": 100 } ],
    "criado_em": ISODate("2026-11-20T11:00:00Z")
  }
])


// ---------- documento do aluno ----------
db.alunos.insertOne({
  "_id": "a3f1c9e2-57",
  "codigo_anonimo": "Aluno_9921",
  "nome_cifrado": "AES256:9f2b...",        // criptografado na aplicação
  "cpf_cifrado": "AES256:c41e...",
  "cpf_hash": "sha256+salt:7d0a...",       // usado só para busca
  "plano_id": "PLN-ANUAL-BLACK",
  "unidade_principal": "UN-OSASCO-CENTRO",
  "data_matricula": ISODate("2027-01-05T00:00:00Z"),
  "pagamento": { "gateway_token": "tok_8Hx2...", "bandeira": "visa" },  // sem número de cartão
  "saude": { "avaliacao_ref": "s3://avaliacoes/a3f1c9e2-57/2027-01.pdf" },
  "consentimentos": { "marketing": false, "uso_biometria": true }
})


// ---------- índices, sharding e consultas ----------
// índices mais usados
db.treinos.createIndex({ aluno_id: 1, criado_em: -1 })
db.alunos.createIndex({ cpf_hash: 1 }, { unique: true })

// sharding da coleção de treinos pelo aluno (pico de janeiro)
sh.enableSharding("academia")
sh.shardCollection("academia.treinos", { aluno_id: "hashed" })

// ficha atual do aluno em uma consulta só
db.treinos.find({ aluno_id: "a3f1c9e2-57" }).sort({ criado_em: -1 })

// planos da campanha que incluem Spinning (lendo de réplica = mais disponibilidade)
db.planos.find({ "campanha.codigo": "VERAO2027", modalidades_incluidas: "Spinning" })
         .readPref("secondaryPreferred")
