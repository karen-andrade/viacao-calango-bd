# Viação Calango — Projeto de Banco de Dados para disciplina 3PBD - FAETERJ

## 1. Objetivo

O banco de dados da Viação Calango representa as informações necessárias para uma empresa de transporte rodoviário interestadual. O sistema contempla pessoas, ônibus, rodoviárias, rotas, viagens, venda de passagens por trecho, pagamentos, escalas de motoristas e revisões dos veículos.

O projeto foi mantido simples e limitado ao que está descrito no minimundo. O modelo lógico está no arquivo `viacao_calango.dbml` e o modelo físico está no arquivo `viacao_calango_mysql.sql`.

## 2. Tecnologias

- **SGBD:** MySQL 8.0 ou superior.
- **Mecanismo:** InnoDB.
- **Modelagem lógica:** DBML, compatível com dbdiagram.io.
- **Tipos monetários:** DECIMAL.
- **Datas e horários:** DATE e DATETIME.

## 3. Estrutura do banco

O modelo possui 19 tabelas, agrupadas por finalidade:

### Pessoas

- `PESSOA`: dados gerais de uma pessoa.
- `PASSAGEIRO`: identifica pessoas que podem comprar passagens.
- `MOTORISTA`: dados de habilitação dos motoristas.
- `FUNCIONARIO`: dados dos funcionários.

Uma mesma pessoa pode exercer mais de uma função, por isso as tabelas de função utilizam o identificador de `PESSOA` como chave primária e estrangeira.

### Transporte

- `TIPO_ONIBUS`: tipos de serviço — leito, semi-leito e executivo.
- `ONIBUS`: placa, tipo, capacidade, quilometragem e situação do veículo.
- `ASSENTO`: assentos pertencentes a cada ônibus.
- `RODOVIARIA`: cadastro das rodoviárias, com cidade e estado.
- `ROTA`: cadastro das rotas.
- `ROTA_PARADA`: rodoviárias que compõem uma rota, em ordem definida.
- `VIAGEM`: execução de uma rota em uma data e horário, utilizando um ônibus.

### Comercial

- `TARIFA`: preço de um trecho conforme rota, tipo de serviço, origem e destino; também guarda o desconto de percurso completo.
- `FAIXA_ANTECEDENCIA`: faixas de dias e percentuais de desconto por compra antecipada.
- `COMPRA`: agrupa uma ou mais passagens e identifica o canal de venda.
- `PASSAGEM`: registra passageiro, viagem, assento, trecho e valores aplicados na compra.
- `PAGAMENTO`: registra os pagamentos associados a uma compra e seus status.

### Operação e atendimento

- `ESCALA_MOTORISTA`: períodos de direção de cada motorista em uma viagem, com horários e quilometragem previstos e reais.
- `REVISAO`: histórico de revisões dos ônibus.
- `GUICHE`: guichês vinculados às rodoviárias.

## 4. Principais regras do minimundo

1. Os ônibus possuem capacidade de 23, 28 ou 32 assentos.
2. A quantidade de assentos cadastrados deve corresponder à capacidade do ônibus.
3. O passageiro escolhe o tipo de serviço; a empresa seleciona um ônibus compatível e com capacidade suficiente para a demanda simultânea.
4. A demanda de passageiros deve considerar a ocupação simultânea dos trechos, não apenas a quantidade total de passagens vendidas.
5. Uma passagem identifica uma viagem, passageiro, assento, origem e destino.
6. O embarque deve ocorrer antes do desembarque.
7. O mesmo assento pode ser utilizado em trechos diferentes da viagem, desde que não exista sobreposição.
8. A tarifa varia conforme rota, trecho e tipo de serviço.
9. O desconto por antecedência é definido por faixas configuráveis.
10. O desconto por percurso completo é configurado na tarifa. Quando os dois descontos forem aplicáveis, somente o maior será concedido.
11. O valor original, o desconto aplicado e o valor pago são preservados na passagem.
12. Uma compra pode conter várias passagens e possuir registros de pagamento.
13. A venda pela internet é paga por cartão e não possui funcionário ou guichê associados. A venda presencial é feita por funcionário em guichê e paga em dinheiro.
14. Cada período de direção respeita o limite de 6 horas ou 400 km, o que ocorrer primeiro.
15. Após um período de direção, o motorista deve descansar pelo menos 12 horas.
16. A troca de motorista ocorre somente em parada autorizada.
17. A viagem só deve ser confirmada quando houver motorista disponível para cobrir os períodos necessários.
18. A revisão do ônibus é necessária a cada 10.000 km desde a última revisão. Se não houver revisão anterior, considera-se a quilometragem inicial.
19. Ônibus com revisão vencida ou em revisão não deve ser utilizado.
20. O ônibus de uma viagem só pode ser substituído antes da primeira venda de passagem.
21. A viagem possui status: planejada, confirmada, em andamento, concluída ou cancelada.
22. Uma mesma rodoviária pode aparecer mais de uma vez na rota, em posições diferentes.

## 5. O que o script SQL implementa

O arquivo físico contém comandos básicos para:

- criar o banco de dados;
- criar as 19 tabelas;
- definir chaves primárias e estrangeiras;
- definir campos obrigatórios e valores únicos;
- definir restrições CHECK para algumas condições simples;
- cadastrar os três tipos de serviço iniciais;
- apresentar exemplos de CRUD (INSERT, SELECT, UPDATE e DELETE) usando uma rodoviária de teste;
- incluir consultas SELECT com JOIN para visualizar ônibus e tipos de serviço, paradas das rotas e passagens vendidas.

O exemplo de CRUD cria uma rodoviária temporária, consulta seus dados, atualiza o endereço, consulta novamente e exclui apenas esse registro de teste. Ao final da execução, ele não permanece cadastrado.

O script não utiliza procedures nem triggers. Essa escolha reduz a complexidade e facilita a leitura e a apresentação acadêmica.

## 6. Regras que dependem de validação da aplicação ou da operação

As tabelas armazenam os dados necessários, mas algumas regras exigem comparação entre vários registros ou cálculos e, por isso, não são garantidas apenas pelas restrições simples do script:

- gerar a quantidade correta de assentos para cada ônibus;
- escolher automaticamente o ônibus de menor capacidade que comporte a demanda simultânea;
- verificar a ordem das paradas de embarque e desembarque e se pertencem à rota da viagem;
- impedir a venda do mesmo assento em trechos sobrepostos;
- calcular e aplicar o maior desconto entre antecedência e percurso completo;
- validar o limite de direção e o descanso de 12 horas dos motoristas;
- verificar se a troca de motorista ocorre em parada autorizada e se há cobertura de motorista antes da confirmação;
- bloquear a utilização de ônibus que atingiram o limite de revisão;
- impedir a troca do ônibus após a primeira venda de passagem;
- garantir que a forma de pagamento corresponda ao canal de venda.

Essas regras permanecem no escopo do minimundo, mas sua validação deverá ocorrer na aplicação ou em uma etapa posterior de implementação. O modelo físico simplificado não deve ser apresentado como se já automatizasse todas elas.

## 7. Como executar

1. Abra o MySQL Workbench ou outro cliente MySQL.
2. Abra o arquivo `viacao_calango_mysql.sql`.
3. Execute o script em um ambiente de testes.
4. O banco `viacao_calango` será criado com suas tabelas e os tipos de serviço iniciais.
5. Para visualizar o modelo lógico, importe ou cole o conteúdo de `viacao_calango.dbml` no dbdiagram.io.
6. Na parte final do SQL, confira os exemplos de CRUD e as consultas adicionais. Eles são executados em sequência; o registro de rodoviária criado para demonstração é excluído ao final.

**Atenção:** o script começa apagando as tabelas existentes com esses nomes para recriá-las. Não execute em um banco que contenha dados que deseja preservar.

## 8. Arquivos do projeto

| Arquivo | Conteúdo |
|---|---|
| `viacao_calango.dbml` | Modelo lógico simplificado. |
| `viacao_calango_mysql.sql` | Modelo físico em MySQL. |
| `README.md` | Descrição do projeto, tabelas, regras, CRUD e instruções de execução. |
