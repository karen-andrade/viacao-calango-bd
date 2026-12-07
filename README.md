# Viação Calango — Modelagem de Banco de Dados

## Sobre o projeto

O projeto **Viação Calango** consiste na modelagem de um banco de dados relacional para uma empresa de transporte rodoviário interestadual de passageiros.

O sistema tem como objetivo organizar e controlar as operações da empresa, incluindo cadastro de passageiros, motoristas e funcionários, gerenciamento de ônibus, rotas, viagens, passagens, tarifas, pagamentos e revisões dos veículos.

A modelagem foi desenvolvida considerando regras de negócio relacionadas à venda de passagens por trechos, disponibilidade de assentos, escalas de motoristas, manutenção dos ônibus e controle financeiro.

## Tecnologias utilizadas

- **DBML:** linguagem utilizada para descrever o modelo lógico do banco de dados.
- **dbdiagram.io:** ferramenta utilizada para gerar a representação visual do modelo lógico.
- **MySQL 8.0+:** Sistema Gerenciador de Banco de Dados (SGBD) escolhido para a implementação física.

## Estrutura do projeto

O modelo lógico possui 19 tabelas, organizadas em cinco grupos:

### 1. Pessoas

- `PESSOA`: armazena os dados pessoais compartilhados.
- `PASSAGEIRO`: identifica as pessoas cadastradas como passageiros.
- `MOTORISTA`: armazena informações específicas dos motoristas.
- `FUNCIONARIO`: armazena informações dos funcionários.

### 2. Transporte

- `TIPO_ONIBUS`: registra os tipos de serviço dos ônibus.
- `ONIBUS`: armazena os dados dos veículos.
- `ASSENTO`: controla os assentos disponíveis em cada ônibus.
- `RODOVIARIA`: registra as rodoviárias.
- `ROTA`: representa os trajetos da empresa.
- `ROTA_PARADA`: identifica as rodoviárias e suas posições em cada rota.
- `VIAGEM`: registra as viagens programadas e realizadas.

### 3. Comercial

- `TARIFA`: armazena os valores cobrados por trecho e tipo de serviço.
- `FAIXA_ANTECEDENCIA`: define os intervalos de antecedência para descontos.
- `COMPRA`: registra as compras realizadas pelos clientes.
- `PASSAGEM`: armazena os bilhetes emitidos e seus respectivos valores.
- `PAGAMENTO`: registra os pagamentos e seu histórico.

### 4. Operacional

- `ESCALA_MOTORISTA`: controla os períodos de direção dos motoristas.
- `REVISAO`: registra as revisões e manutenções dos ônibus.

### 5. Atendimento

- `GUICHE`: registra os guichês de atendimento das rodoviárias.

## Principais regras de negócio

O banco de dados foi estruturado para representar as seguintes regras:

1. Uma rota pode possuir diversas paradas, organizadas por ordem.
2. Uma passagem pode corresponder a apenas um trecho de uma rota.
3. O passageiro pode embarcar em uma parada e desembarcar em outra posterior.
4. Os ônibus possuem capacidades de 23, 28 ou 32 passageiros.
5. O tipo de serviço escolhido pelo passageiro deve ser compatível com o ônibus utilizado.
6. A troca de ônibus de uma viagem é permitida somente antes da primeira venda de passagem.
7. Os preços e descontos aplicados são armazenados no momento da compra.
8. Os descontos por antecedência e percurso completo não são acumulados; aplica-se apenas o maior desconto elegível.
9. Uma compra pode conter várias passagens.
10. As vendas podem ocorrer pela internet ou presencialmente nos guichês.
11. Os pagamentos possuem histórico de status, permitindo registrar tentativas e estornos.
12. Um mesmo assento pode ser utilizado por passageiros diferentes em trechos que não se sobreponham.
13. Os motoristas possuem limites de direção e períodos obrigatórios de descanso.
14. As trocas de motoristas devem ocorrer em paradas autorizadas.
15. Os ônibus devem passar por revisão a cada 10.000 km, considerando a quilometragem da última revisão ou a quilometragem inicial como referência.

## Relacionamentos e integridade

O modelo utiliza:

- Chaves primárias (PK) para identificar unicamente os registros.
- Chaves estrangeiras (FK) para estabelecer relacionamentos entre as tabelas.
- Restrições `UNIQUE` para evitar duplicidade de informações.
- Restrições de obrigatoriedade para campos que não podem ser nulos.
- Relacionamentos compostos para garantir a consistência entre registros que dependem de mais de uma coluna.
- ENUMs para representar conjuntos de valores controlados, como status de viagens, ônibus, passagens e pagamentos.

Também foi utilizada a especialização da entidade `PESSOA` em `PASSAGEIRO`, `MOTORISTA` e `FUNCIONARIO`, evitando a repetição dos dados pessoais.

## Organização dos arquivos

```text
viacao-calango/
│
├── README.md
│
├── viacao_calango.dbml
│
└── viacao_calango_mysql.sql
```

- `README.md`: documentação geral do projeto.
- `viacao_calango.dbml`: código do modelo lógico, utilizado para gerar o diagrama no dbdiagram.io.
- `viacao_calango_mysql.sql`: script do modelo físico, destinado à criação e implementação do banco de dados no MySQL.

## Como visualizar o modelo lógico

1. Acesse [dbdiagram.io](https://dbdiagram.io/).
2. Crie um novo diagrama.
3. Abra o arquivo `viacao_calango.dbml`.
4. Copie seu conteúdo.
5. Cole o código no editor do dbdiagram.io.
6. O diagrama será gerado automaticamente.

## Como implementar o modelo físico

Para implementar o banco de dados:

1. Abra o MySQL Workbench ou outro cliente MySQL.
2. Abra o arquivo `viacao_calango_mysql.sql`.
3. Execute o script no ambiente MySQL 8.0 ou superior.
4. Verifique a criação das tabelas, relacionamentos, índices, triggers e procedures.

## Objetivo acadêmico

O projeto tem como finalidade aplicar conceitos de modelagem de dados, normalização, integridade referencial, relacionamentos entre entidades e implementação de um banco de dados relacional para a disciplina 3PBD - FAETERJ.

A solução busca representar as principais operações de uma empresa de transporte rodoviário interestadual, mantendo a organização e a consistência das informações.

---

**Projeto acadêmico — Viação Calango**  
**Modelagem lógica e física de banco de dados**
