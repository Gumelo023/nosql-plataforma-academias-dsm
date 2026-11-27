# Arquitetura de Dados para uma Plataforma de Gestão de Academias

Trabalho de NoSQL – Fatec Osasco – DSM 3º semestre (noturno)
Aluno: **Gustavo Melo Pereira** (Nº 12) · Professor: Vander Ribeiro Elme

## Tema

Plataforma de gestão para uma rede de academias, onde o aluno contrata o plano, vê o treino, reserva aulas e faz check-in na catraca. O trabalho mostra:

- **Etapa 1:** a escolha dos bancos NoSQL. Planos e treinos ficam em **Documentos** (MongoDB), check-ins e reservas em **Chave-Valor** (Redis), com o histórico em **Colunas** (Cassandra), e as relações entre alunos, instrutores e modalidades em **Grafos** (Neo4j).
- **Etapa 2:** escalabilidade para o pico da campanha de matrículas de janeiro e o Teorema CAP: **CP** nas reservas de aulas e **AP** no catálogo de planos.
- **Etapa 3:** Data Warehouse em esquema estrela das **participações em aulas**, o ETL e a mineração de dados: **classificação** para achar alunos com risco de abandono e **regras de associação** para descobrir modalidades praticadas juntas.
- **Etapa 4:** segurança (hardening) e LGPD, incluindo o direito ao esquecimento sem perder o histórico do DW.

## Arquivos

- [`relatorio/`](relatorio/): relatório técnico em PDF
- [`slides/`](slides/): apresentação em PDF
- [`codigos/`](codigos/): todos os códigos em PDF e separados por banco

### Códigos

- `codigos/mongodb/academia.js`: coleções com validação, documentos JSON de planos, treinos e alunos, índices e sharding
- `codigos/redis/`: chaves de vagas e reservas, script Lua de reserva atômica e configuração (`redis.conf`)
- `codigos/cassandra/checkins.cql`: histórico de check-ins
- `codigos/neo4j/`: criação do grafo, recomendação de modalidades e a mesma consulta em SQL para comparar
- `codigos/data-warehouse/`: esquema estrela, consultas analíticas e parte do ETL
- `codigos/mineracao/`: classificação (Random Forest) e regras de associação (FP-Growth) em Python
- `codigos/lgpd/`: exclusão nos bancos operacionais e anonimização no DW

## Apresentação interativa

A versão com animações está aqui: [apresentação interativa](https://claude.ai/artifact/4vc1t4oGcmYFeNRXKRXZqW). O PDF da pasta `slides/` é a versão estática dela.
