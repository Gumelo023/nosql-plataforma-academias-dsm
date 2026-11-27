# Mineração 2 – Regras de associação: modalidades praticadas juntas

import pandas as pd
from mlxtend.preprocessing import TransactionEncoder
from mlxtend.frequent_patterns import fpgrowth, association_rules

# cada linha: modalidades que um aluno fez no mês
cestas = pd.read_csv("modalidades_por_aluno_mes.csv")
transacoes = cestas.groupby(["sk_aluno", "mes"])["modalidade"].apply(list).tolist()

te = TransactionEncoder()
matriz = pd.DataFrame(te.fit(transacoes).transform(transacoes), columns=te.columns_)

frequentes = fpgrowth(matriz, min_support=0.05, use_colnames=True)
regras = association_rules(frequentes, metric="confidence", min_threshold=0.5)
regras = regras[regras["lift"] > 1].sort_values("lift", ascending=False)

print(regras[["antecedents", "consequents", "support", "confidence", "lift"]].head(10))
