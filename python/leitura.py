import pandas as pd
import os
#camino para a pasta onde estão os arquivos CSV
pasta = os.path.join(os.path.dirname(__file__), '..', 'data', 'raw')
#entender o conteúdo de cada arquivo: quantas linhas tem, quais colunas existem, se há valores nulos

for arquivo in os.listdir(pasta):
    caminho_arquivo = os.path.join(pasta, arquivo)
    df = pd.read_csv(caminho_arquivo)
    print(f"Arquivo: {arquivo}")
    print(f"Quantidade de linhas: {len(df)}")
    print(f"Colunas: {df.columns.tolist()}")
    print(f"Valores nulos por coluna:\n{df.isnull().sum()}\n")

