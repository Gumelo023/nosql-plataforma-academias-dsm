# Mineração 1 – Classificação: alunos com risco de abandono

import pandas as pd
from sklearn.ensemble import RandomForestClassifier
from sklearn.metrics import classification_report, confusion_matrix

df = pd.read_csv("base_alunos_dw.csv")   # gerada a partir da estrela do DW

atributos = ["freq_semanal_4sem", "queda_freq_pct", "dias_sem_checkin",
             "tem_reserva_futura", "taxa_no_show", "taxa_cancelamento",
             "meses_de_casa", "entrou_em_janeiro", "meses_fidelidade_restante",
             "qtd_modalidades", "nota_media_aulas"]
alvo = "abandonou"   # 1 = cancelou, não renovou ou ficou 30 dias sem check-in

treino = df[df["ano"] <= 2025]
teste  = df[df["ano"] == 2026]

modelo = RandomForestClassifier(n_estimators=200, class_weight="balanced",
                                random_state=42)
modelo.fit(treino[atributos], treino[alvo])

previsto = modelo.predict(teste[atributos])
print(confusion_matrix(teste[alvo], previsto))
print(classification_report(teste[alvo], previsto))   # olhar o recall da classe 1

# nota de risco semanal para os alunos ativos
ativos = pd.read_csv("alunos_ativos_semana.csv")
ativos["risco"] = modelo.predict_proba(ativos[atributos])[:, 1]
ativos[ativos["risco"] >= 0.7].to_csv("lista_retencao.csv", index=False)
