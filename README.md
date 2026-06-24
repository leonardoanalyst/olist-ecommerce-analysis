# Análise de E-commerce Brasileiro — Olist

Projeto de portfólio que simula o fluxo de trabalho completo de um analista de dados:
coleta de dados reais, modelagem de banco relacional, ETL em Python, análise em SQL
e dashboard interativo no Power BI.

## Índice

- [Sobre os dados](#sobre-os-dados)
- [Pipeline do projeto](#pipeline-do-projeto)
- [Modelagem do banco](#modelagem-do-banco)
- [Perguntas de negócio e respostas](#perguntas-de-negócio-e-respostas)
- [Dashboard Power BI](#dashboard-power-bi)
- [Stack técnico](#stack-técnico)
- [Estrutura do repositório](#estrutura-do-repositório)
- [Como rodar o projeto](#como-rodar-o-projeto)
- [Decisões técnicas](#decisões-técnicas)

## Sobre os dados

Os dados vêm do dataset público **[Brazilian E-Commerce Public Dataset by Olist](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce)**,
disponibilizado no Kaggle pela Olist, um marketplace brasileiro que conecta pequenos
e médios lojistas aos principais marketplaces do país.

O dataset cobre **~100 mil pedidos** feitos entre **setembro/2016 e agosto/2018**,
divididos em 9 arquivos CSV que, juntos, descrevem o ciclo completo de um pedido:
cliente, produto, vendedor, pagamento, entrega e avaliação.

| Arquivo CSV | Conteúdo |
|---|---|
| `olist_orders_dataset` | Pedidos: status, datas de compra/aprovação/entrega |
| `olist_customers_dataset` | Clientes: cidade, estado, CEP |
| `olist_order_items_dataset` | Itens de cada pedido: produto, preço, frete |
| `olist_products_dataset` | Produtos: categoria, dimensões, peso |
| `olist_sellers_dataset` | Vendedores: cidade e estado |
| `olist_order_payments_dataset` | Pagamentos: tipo, parcelas, valor |
| `olist_order_reviews_dataset` | Avaliações: nota e comentário do cliente |
| `olist_geolocation_dataset` | CEPs com latitude e longitude |
| `product_category_name_translation` | Tradução das categorias PT → EN |

## Pipeline do projeto

```
CSVs (Kaggle)  →  Python (Pandas / limpeza)  →  MySQL (banco relacional)  →  SQL (análise)  →  Power BI (dashboard)
```

1. **Exploração** (`python/leitura.py`) — leitura de cada CSV para entender volume de linhas, colunas e valores nulos antes de qualquer modelagem.
2. **Modelagem** (`sql/01_schema.sql`) — criação das tabelas no MySQL com chaves primárias e estrangeiras, replicando o relacionamento real entre pedido → cliente → itens → produto/vendedor → pagamento → avaliação.
3. **ETL** (`python/etl.py`) — leitura dos CSVs com Pandas, limpeza (conversão de datas, tratamento de nulos, remoção de duplicatas) e carga no MySQL respeitando a ordem de dependência das chaves estrangeiras.
4. **Análise** (`sql/02_queries.sql`) — 5 queries que traduzem perguntas de negócio em SQL, usando `JOIN`, `GROUP BY`, `CTE` e `window functions`.
5. **Visualização** (`powerbi/dashboard.pbix`) — dashboard conectado diretamente ao MySQL (não a um CSV exportado), com 3 páginas e medidas DAX para os principais KPIs.

## Modelagem do banco

Esquema estrela simplificado, com a tabela `pedidos` no centro:

```
clientes ──┐
           ├──< pedidos >──┬── pagamentos
vendedores─┤               ├── avaliacoes
           │               └── itens_pedido ──> produtos ──> categorias
```

- `pedidos` referencia `clientes`
- `itens_pedido` referencia `pedidos`, `produtos` e `vendedores`
- `pagamentos` e `avaliacoes` referenciam `pedidos`
- `produtos` referencia `categorias` (tradução PT → EN)

Script completo em [`sql/01_schema.sql`](sql/01_schema.sql).

## Perguntas de negócio e respostas

Cada pergunta foi respondida em duas camadas: a query SQL (em [`sql/02_queries.sql`](sql/02_queries.sql)) e a visualização correspondente no dashboard.

### 1. Como o faturamento evoluiu entre 2016 e 2018?

Faturamento total de **R$ 15,42 milhões** em ~96 mil pedidos entregues, com **ticket médio de R$ 159,85**.
A curva mensal mostra crescimento consistente desde o início da operação (set/2016) até um pico em
dezembro/2017 (sazonalidade de fim de ano), estabilizando em torno de R$ 1 milhão/mês ao longo de 2018.

### 2. Entregas atrasadas afetam a nota de avaliação do cliente?

Sim, de forma significativa: pedidos entregues **no prazo têm nota média 4,22**, contra **2,57** para
pedidos **atrasados** — uma queda de quase 2 pontos na escala de 1 a 5. Atraso na entrega é o fator que mais
penaliza a satisfação do cliente nesse dataset.

### 3. Quais categorias de produto geram mais receita?

`beleza_saude`, `relogios_presentes` e `cama_mesa_banho` lideram em receita (R$ 1,2 a 1,3 milhões cada).
Curiosamente, as categorias com maior receita não são as mais bem avaliadas — categorias de nicho como
`cds_dvds_musicais` e `fashion_roupa_infantil` têm nota média mais alta (4,5+), enquanto `pc_gamer` e
`seguros_e_servicos` têm as piores notas (3,1 e 2,5), mesmo vendendo bem menos.

### 4. Qual estado tem a logística mais rápida?

**São Paulo (SP)** entrega em média em **9 dias**, o mais rápido do país — explicado pela proximidade dos
centros de distribuição. No outro extremo, **Roraima (RR)** leva em média **29 dias**, refletindo a distância
logística da região Norte.

### 5. Qual o ranking de vendedores por receita dentro de cada estado?

Calculado com `RANK() OVER (PARTITION BY estado ORDER BY receita DESC)` — permite identificar o vendedor
líder em cada estado sem perder a visão das demais linhas, algo que um `GROUP BY` simples não permite.

## Dashboard Power BI

3 páginas, conectadas diretamente ao MySQL:

- **Visão Geral** — cartões de KPI (faturamento, ticket médio, total de pedidos), evolução mensal do faturamento e faturamento por estado.
- **Produtos e Categorias** — top categorias por receita e média de avaliação por categoria.
- **Logística e Satisfação** — impacto do atraso na nota do cliente e tempo médio de entrega por estado.

Medidas DAX principais:

```dax
Faturamento Total = SUM(pagamentos[valor])

Ticket Medio = DIVIDE([Faturamento Total], DISTINCTCOUNT(pedidos[order_id]))

Taxa Atraso % =
DIVIDE(
    CALCULATE(COUNT(pedidos[order_id]), pedidos[data_entrega_cliente] > pedidos[data_entrega_estimada]),
    COUNT(pedidos[order_id])
) * 100
```

### Visão Geral
![Visão Geral](docs/01_visao_geral.png)

### Produtos e Categorias
![Produtos e Categorias](docs/02_produtos_categorias.png)

### Logística e Satisfação
![Logística e Satisfação](docs/03_logistica_satisfacao.png)

## Stack técnico

- **Python 3** + Pandas + SQLAlchemy + PyMySQL — ETL
- **MySQL 8** — banco relacional com integridade referencial (FKs)
- **Power BI Desktop** — dashboard conectado direto ao banco (live connection, não CSV estático)

## Estrutura do repositório

```
Ecommerce-analysis/
├── data/raw/             # CSVs originais do Kaggle (não versionados — ver .gitignore)
├── sql/
│   ├── 01_schema.sql     # criação das tabelas e relacionamentos
│   └── 02_queries.sql    # 5 análises de negócio (CTE + window function)
├── python/
│   ├── leitura.py        # exploração inicial dos CSVs
│   ├── etl.py             # importação dos CSVs para o MySQL
│   └── requirements.txt
├── powerbi/
│   └── Dashboard Ecommerce.pbix  # dashboard com 3 páginas
├── docs/
│   ├── 01_visao_geral.png
│   ├── 02_produtos_categorias.png
│   └── 03_logistica_satisfacao.png
└── README.md
```

## Como rodar o projeto

1. Clone o repositório
2. Baixe os dados em [kaggle.com/datasets/olistbr/brazilian-ecommerce](https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce) e coloque os CSVs em `data/raw/`
3. Crie o banco executando `sql/01_schema.sql` no MySQL Workbench
4. Instale as dependências: `pip install -r python/requirements.txt`
5. Defina a senha do MySQL como variável de ambiente e rode o ETL:
   ```
   set MYSQL_PASSWORD=sua_senha
   python python/etl.py
   ```
6. Execute as análises em `sql/02_queries.sql`
7. Abra `powerbi/Dashboard Ecommerce.pbix` e atualize a conexão (Atualizar dados)

## Decisões técnicas

- `FOREIGN KEY` em vez de colunas soltas, para garantir integridade referencial entre as tabelas (simula um banco de produção real).
- Nulos na coluna `categoria` tratados antes da importação (`fillna('sem_categoria')`), evitando violação de FK.
- Mantida a categoria `casa_conforto_2` como está no CSV original — é uma duplicata conhecida do dataset-fonte; optei por não alterar dados de origem.
- Power BI conectado via *live connection* ao MySQL, não a um CSV exportado.
- Senha do banco lida de variável de ambiente (`MYSQL_PASSWORD`), nunca hardcoded no código versionado.
- Filtro cruzado bidirecional habilitado entre `itens_pedido` e `pedidos` no modelo do Power BI, necessário para que filtros de categoria (que vivem em `itens_pedido`) se propaguem corretamente até `avaliacoes`.
