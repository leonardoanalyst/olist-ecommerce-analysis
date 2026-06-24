import os
import pandas as pd
from sqlalchemy import create_engine

# Conexão com o banco MySQL — senha lida da variável de ambiente MYSQL_PASSWORD
# (não deixe a senha hardcoded no código antes de subir pro GitHub)
senha = os.environ.get('MYSQL_PASSWORD', 'changeme')
engine = create_engine(f'mysql+pymysql://root:{senha}@localhost:3306/olist')

pasta = os.path.join(os.path.dirname(__file__), '..', 'data', 'raw') + os.sep

# 1. CATEGORIAS (importar primeiro por causa do FK em produtos)
df_cat = pd.read_csv(pasta + 'product_category_name_translation.csv')
df_cat.columns = ['nome_pt', 'nome_en']  
df_cat = df_cat.dropna(subset=['nome_pt']) 
df_cat = df_cat.drop_duplicates(subset='nome_pt') 
df_cat.to_sql('categorias', engine, if_exists='replace', index=False)
print(f'Categorias: {len(df_cat)} registros') 

# 2. CLIENTES
df_cli = pd.read_csv(pasta + 'olist_customers_dataset.csv')
df_cli.columns = ['customer_id', 'customer_unique_id', 'zip_code', 'cidade', 'estado']
df_cli = df_cli.drop_duplicates(subset='customer_id')
df_cli.to_sql('clientes', engine, if_exists='replace', index=False)
print(f'Clientes: {len(df_cli)} registros')

# 3. VENDEDORES
df_sell = pd.read_csv(pasta + 'olist_sellers_dataset.csv')
df_sell.columns = ['seller_id', 'zip_code', 'cidade', 'estado']
df_sell.to_sql('vendedores', engine, if_exists='replace', index=False)
print(f'Vendedores: {len(df_sell)} registros')

# 4. PRODUTOS
df_prod = pd.read_csv(pasta + 'olist_products_dataset.csv')
df_prod.columns = ['product_id','categoria','nome_tamanho','descricao_tamanho',
                   'fotos','peso_g','comprimento_cm','altura_cm','largura_cm']
# Produtos sem categoria recebem valor padrão para não violar o FK
df_prod['categoria'] = df_prod['categoria'].fillna('sem_categoria')
df_prod.to_sql('produtos', engine, if_exists='replace', index=False)
print(f'Produtos: {len(df_prod)} registros')

# 5. PEDIDOS
df_ord = pd.read_csv(pasta + 'olist_orders_dataset.csv')
df_ord.columns = ['order_id','customer_id','status','data_compra',
                  'data_aprovacao','data_coleta','data_entrega_cliente',
                  'data_entrega_estimada']
# Converter texto para DATETIME
for col in ['data_compra','data_aprovacao','data_entrega_cliente','data_entrega_estimada']:
    df_ord[col] = pd.to_datetime(df_ord[col], errors='coerce')
df_ord = df_ord.drop(columns=['data_coleta'])
df_ord = df_ord.drop_duplicates(subset='order_id')
df_ord.to_sql('pedidos', engine, if_exists='replace', index=False)
print(f'Pedidos: {len(df_ord)} registros')

# 6. ITENS
df_items = pd.read_csv(pasta + 'olist_order_items_dataset.csv')
df_items.columns = ['order_id','order_item_id','product_id',
                    'seller_id','data_envio','preco','frete']
df_items['data_envio'] = pd.to_datetime(df_items['data_envio'], errors='coerce')
df_items.to_sql('itens_pedido', engine, if_exists='replace', index=False)
print(f'Itens: {len(df_items)} registros')

# 7. PAGAMENTOS
df_pay = pd.read_csv(pasta + 'olist_order_payments_dataset.csv')
df_pay.columns = ['order_id','payment_sequential','tipo','parcelas','valor']
df_pay.to_sql('pagamentos', engine, if_exists='replace', index=False)
print(f'Pagamentos: {len(df_pay)} registros')

# 8. AVALIACOES
df_rev = pd.read_csv(pasta + 'olist_order_reviews_dataset.csv')
df_rev.columns = ['review_id','order_id','nota','titulo',
                  'comentario','data_criacao','data_resposta']
df_rev['data_criacao'] = pd.to_datetime(df_rev['data_criacao'], errors='coerce')
df_rev['data_resposta'] = pd.to_datetime(df_rev['data_resposta'], errors='coerce')
df_rev = df_rev.drop_duplicates(subset='review_id')
df_rev.to_sql('avaliacoes', engine, if_exists='replace', index=False)
print(f'Avaliações: {len(df_rev)} registros')

print('\nETL concluído com sucesso!')
