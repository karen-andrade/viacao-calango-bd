-- VIACAO CALANGO - MODELO FISICO SIMPLIFICADO
-- SGBD: MySQL 8.0+
-- Script com a estrutura necessaria ao minimundo e exemplos de CRUD.

CREATE DATABASE IF NOT EXISTS viacao_calango
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE viacao_calango;

-- Apaga as tabelas para permitir a recriacao do modelo.
SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS PAGAMENTO, PASSAGEM, COMPRA, ESCALA_MOTORISTA,
  REVISAO, GUICHE, FAIXA_ANTECEDENCIA, TARIFA, VIAGEM, ROTA_PARADA,
  ROTA, RODOVIARIA, ASSENTO, ONIBUS, TIPO_ONIBUS,
  FUNCIONARIO, MOTORISTA, PASSAGEIRO, PESSOA;
SET FOREIGN_KEY_CHECKS = 1;

-- 1. PESSOAS
CREATE TABLE PESSOA (
  id_pessoa INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  cpf CHAR(11) NOT NULL UNIQUE,
  telefone VARCHAR(20),
  email VARCHAR(100)
) ENGINE=InnoDB;

CREATE TABLE PASSAGEIRO (
  id_pessoa INT PRIMARY KEY,
  FOREIGN KEY (id_pessoa) REFERENCES PESSOA(id_pessoa)
) ENGINE=InnoDB;

CREATE TABLE MOTORISTA (
  id_pessoa INT PRIMARY KEY,
  numero_cnh VARCHAR(20) NOT NULL UNIQUE,
  categoria_cnh VARCHAR(5) NOT NULL,
  FOREIGN KEY (id_pessoa) REFERENCES PESSOA(id_pessoa)
) ENGINE=InnoDB;

CREATE TABLE FUNCIONARIO (
  id_pessoa INT PRIMARY KEY,
  matricula VARCHAR(20) NOT NULL UNIQUE,
  FOREIGN KEY (id_pessoa) REFERENCES PESSOA(id_pessoa)
) ENGINE=InnoDB;

-- 2. TRANSPORTE
CREATE TABLE TIPO_ONIBUS (
  id_tipo_onibus INT AUTO_INCREMENT PRIMARY KEY,
  descricao VARCHAR(30) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE ONIBUS (
  id_onibus INT AUTO_INCREMENT PRIMARY KEY,
  id_tipo_onibus INT NOT NULL,
  placa VARCHAR(7) NOT NULL UNIQUE,
  capacidade INT NOT NULL,
  quilometragem_inicial DECIMAL(10,2) NOT NULL,
  quilometragem_atual DECIMAL(10,2) NOT NULL,
  status ENUM('DISPONIVEL','EM_REVISAO','INATIVO') NOT NULL DEFAULT 'DISPONIVEL',
  FOREIGN KEY (id_tipo_onibus) REFERENCES TIPO_ONIBUS(id_tipo_onibus),
  CHECK (capacidade IN (23, 28, 32)),
  CHECK (quilometragem_inicial >= 0 AND quilometragem_atual >= quilometragem_inicial)
) ENGINE=InnoDB;

CREATE TABLE ASSENTO (
  id_assento INT AUTO_INCREMENT PRIMARY KEY,
  id_onibus INT NOT NULL,
  numero INT NOT NULL,
  UNIQUE (id_onibus, numero),
  FOREIGN KEY (id_onibus) REFERENCES ONIBUS(id_onibus)
) ENGINE=InnoDB;

CREATE TABLE RODOVIARIA (
  id_rodoviaria INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  cidade VARCHAR(100) NOT NULL,
  estado CHAR(2) NOT NULL,
  endereco VARCHAR(200)
) ENGINE=InnoDB;

CREATE TABLE ROTA (
  id_rota INT AUTO_INCREMENT PRIMARY KEY,
  nome VARCHAR(100) NOT NULL,
  ativa BOOLEAN NOT NULL DEFAULT TRUE
) ENGINE=InnoDB;

CREATE TABLE ROTA_PARADA (
  id_rota_parada INT AUTO_INCREMENT PRIMARY KEY,
  id_rota INT NOT NULL,
  id_rodoviaria INT NOT NULL,
  ordem INT NOT NULL,
  distancia_acumulada_km DECIMAL(10,2) NOT NULL,
  permite_troca_motorista BOOLEAN NOT NULL DEFAULT FALSE,
  UNIQUE (id_rota, ordem),
  FOREIGN KEY (id_rota) REFERENCES ROTA(id_rota),
  FOREIGN KEY (id_rodoviaria) REFERENCES RODOVIARIA(id_rodoviaria),
  CHECK (ordem > 0),
  CHECK (distancia_acumulada_km >= 0)
) ENGINE=InnoDB;

CREATE TABLE VIAGEM (
  id_viagem INT AUTO_INCREMENT PRIMARY KEY,
  id_rota INT NOT NULL,
  id_onibus INT NOT NULL,
  data_hora_partida DATETIME NOT NULL,
  data_hora_chegada_prevista DATETIME NOT NULL,
  status ENUM('PLANEJADA','CONFIRMADA','EM_ANDAMENTO','CONCLUIDA','CANCELADA') NOT NULL DEFAULT 'PLANEJADA',
  FOREIGN KEY (id_rota) REFERENCES ROTA(id_rota),
  FOREIGN KEY (id_onibus) REFERENCES ONIBUS(id_onibus),
  CHECK (data_hora_chegada_prevista > data_hora_partida)
) ENGINE=InnoDB;

-- 3. COMERCIAL
CREATE TABLE TARIFA (
  id_tarifa INT AUTO_INCREMENT PRIMARY KEY,
  id_rota INT NOT NULL,
  id_tipo_onibus INT NOT NULL,
  id_parada_origem INT NOT NULL,
  id_parada_destino INT NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  percentual_desconto_completo DECIMAL(5,2) NOT NULL DEFAULT 0,
  UNIQUE (id_rota, id_tipo_onibus, id_parada_origem, id_parada_destino),
  FOREIGN KEY (id_rota) REFERENCES ROTA(id_rota),
  FOREIGN KEY (id_tipo_onibus) REFERENCES TIPO_ONIBUS(id_tipo_onibus),
  FOREIGN KEY (id_parada_origem) REFERENCES ROTA_PARADA(id_rota_parada),
  FOREIGN KEY (id_parada_destino) REFERENCES ROTA_PARADA(id_rota_parada),
  CHECK (valor >= 0),
  CHECK (percentual_desconto_completo BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE FAIXA_ANTECEDENCIA (
  id_faixa INT AUTO_INCREMENT PRIMARY KEY,
  dias_minimos INT NOT NULL,
  dias_maximos INT NOT NULL,
  percentual_desconto DECIMAL(5,2) NOT NULL,
  CHECK (dias_minimos >= 0 AND dias_maximos >= dias_minimos),
  CHECK (percentual_desconto BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE GUICHE (
  id_guiche INT AUTO_INCREMENT PRIMARY KEY,
  id_rodoviaria INT NOT NULL,
  numero INT NOT NULL,
  ativo BOOLEAN NOT NULL DEFAULT TRUE,
  UNIQUE (id_rodoviaria, numero),
  FOREIGN KEY (id_rodoviaria) REFERENCES RODOVIARIA(id_rodoviaria)
) ENGINE=InnoDB;

CREATE TABLE COMPRA (
  id_compra INT AUTO_INCREMENT PRIMARY KEY,
  id_funcionario INT NULL,
  id_guiche INT NULL,
  data_hora_compra DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  canal_venda ENUM('INTERNET','GUICHE') NOT NULL,
  FOREIGN KEY (id_funcionario) REFERENCES FUNCIONARIO(id_pessoa),
  FOREIGN KEY (id_guiche) REFERENCES GUICHE(id_guiche),
  CHECK (
    (canal_venda = 'INTERNET' AND id_funcionario IS NULL AND id_guiche IS NULL)
    OR
    (canal_venda = 'GUICHE' AND id_funcionario IS NOT NULL AND id_guiche IS NOT NULL)
  )
) ENGINE=InnoDB;

CREATE TABLE PASSAGEM (
  id_passagem INT AUTO_INCREMENT PRIMARY KEY,
  id_compra INT NOT NULL,
  id_passageiro INT NOT NULL,
  id_viagem INT NOT NULL,
  id_tarifa INT NOT NULL,
  id_assento INT NOT NULL,
  id_parada_embarque INT NOT NULL,
  id_parada_desembarque INT NOT NULL,
  id_faixa INT NULL,
  data_hora_compra DATETIME NOT NULL,
  valor_original DECIMAL(10,2) NOT NULL,
  percentual_desconto_aplicado DECIMAL(5,2) NOT NULL DEFAULT 0,
  valor_desconto DECIMAL(10,2) NOT NULL DEFAULT 0,
  valor_pago DECIMAL(10,2) NOT NULL,
  tipo_desconto_aplicado ENUM('ANTECEDENCIA','PERCURSO_COMPLETO','NENHUM') NOT NULL DEFAULT 'NENHUM',
  status ENUM('RESERVADA','EMITIDA','CANCELADA') NOT NULL DEFAULT 'RESERVADA',
  FOREIGN KEY (id_compra) REFERENCES COMPRA(id_compra),
  FOREIGN KEY (id_passageiro) REFERENCES PASSAGEIRO(id_pessoa),
  FOREIGN KEY (id_viagem) REFERENCES VIAGEM(id_viagem),
  FOREIGN KEY (id_tarifa) REFERENCES TARIFA(id_tarifa),
  FOREIGN KEY (id_assento) REFERENCES ASSENTO(id_assento),
  FOREIGN KEY (id_parada_embarque) REFERENCES ROTA_PARADA(id_rota_parada),
  FOREIGN KEY (id_parada_desembarque) REFERENCES ROTA_PARADA(id_rota_parada),
  FOREIGN KEY (id_faixa) REFERENCES FAIXA_ANTECEDENCIA(id_faixa),
  CHECK (valor_original >= 0 AND valor_desconto >= 0 AND valor_pago >= 0),
  CHECK (percentual_desconto_aplicado BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE PAGAMENTO (
  id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
  id_compra INT NOT NULL,
  forma_pagamento ENUM('CARTAO','DINHEIRO') NOT NULL,
  valor DECIMAL(10,2) NOT NULL,
  status ENUM('PENDENTE','APROVADO','RECUSADO','ESTORNADO') NOT NULL,
  data_hora_pagamento DATETIME,
  FOREIGN KEY (id_compra) REFERENCES COMPRA(id_compra),
  CHECK (valor > 0)
) ENGINE=InnoDB;

-- 4. OPERACAO
CREATE TABLE ESCALA_MOTORISTA (
  id_escala INT AUTO_INCREMENT PRIMARY KEY,
  id_viagem INT NOT NULL,
  id_motorista INT NOT NULL,
  id_parada_inicio INT NOT NULL,
  id_parada_fim INT NOT NULL,
  data_hora_inicio_prevista DATETIME NOT NULL,
  data_hora_fim_prevista DATETIME NOT NULL,
  data_hora_inicio_real DATETIME,
  data_hora_fim_real DATETIME,
  km_previstos DECIMAL(10,2) NOT NULL,
  km_percorridos DECIMAL(10,2),
  FOREIGN KEY (id_viagem) REFERENCES VIAGEM(id_viagem),
  FOREIGN KEY (id_motorista) REFERENCES MOTORISTA(id_pessoa),
  FOREIGN KEY (id_parada_inicio) REFERENCES ROTA_PARADA(id_rota_parada),
  FOREIGN KEY (id_parada_fim) REFERENCES ROTA_PARADA(id_rota_parada),
  CHECK (data_hora_fim_prevista > data_hora_inicio_prevista),
  CHECK (km_previstos >= 0 AND (km_percorridos IS NULL OR km_percorridos >= 0))
) ENGINE=InnoDB;

CREATE TABLE REVISAO (
  id_revisao INT AUTO_INCREMENT PRIMARY KEY,
  id_onibus INT NOT NULL,
  data_revisao DATE NOT NULL,
  quilometragem_revisao DECIMAL(10,2) NOT NULL,
  descricao VARCHAR(255),
  FOREIGN KEY (id_onibus) REFERENCES ONIBUS(id_onibus),
  CHECK (quilometragem_revisao >= 0)
) ENGINE=InnoDB;

-- Tipos de servico previstos no minimundo.
INSERT INTO TIPO_ONIBUS (descricao) VALUES
  ('Leito'), ('Semi-leito'), ('Executivo');

-- Observacao: os assentos devem ser cadastrados conforme a capacidade de cada onibus.
-- As validacoes de sobreposicao de assentos, ordem das paradas, descanso dos motoristas,
-- escolha do onibus e prazo de revisao devem ser verificadas pela aplicacao/operacao.


-- 5. CRUD PRINCIPAL: CADASTRO DE PASSAGEIRO E VENDA DE PASSAGEM
-- Este exemplo demonstra o fluxo completo no proprio banco:
-- CREATE: cadastra passageiro, rota, viagem, assento, compra, passagem e pagamento.
-- READ: consulta viagem, assentos livres e passagem emitida.
-- UPDATE: atualiza dados do passageiro e status da passagem.
-- DELETE: remove os registros de demonstracao respeitando as chaves estrangeiras.
-- Os registros deste exemplo sao identificados por variaveis e removidos ao final.

-- 5.1 CREATE: cadastrar uma pessoa e identifica-la como passageira.
INSERT INTO PESSOA (nome, cpf, telefone, email)
VALUES ('Passageiro de Demonstracao', '99999999999', '(21) 99999-0000', 'passageiro.teste@email.com');
SET @id_pessoa_teste = LAST_INSERT_ID();

INSERT INTO PASSAGEIRO (id_pessoa)
VALUES (@id_pessoa_teste);
SET @id_passageiro_teste = @id_pessoa_teste;

-- 5.2 CREATE: cadastrar os dados necessarios para oferecer uma viagem de teste.
INSERT INTO RODOVIARIA (nome, cidade, estado, endereco)
VALUES ('Rodoviaria Origem - Teste', 'Rio de Janeiro', 'RJ', 'Endereco de teste 1');
SET @id_rodoviaria_origem_teste = LAST_INSERT_ID();

INSERT INTO RODOVIARIA (nome, cidade, estado, endereco)
VALUES ('Rodoviaria Destino - Teste', 'Juiz de Fora', 'MG', 'Endereco de teste 2');
SET @id_rodoviaria_destino_teste = LAST_INSERT_ID();

INSERT INTO ROTA (nome, ativa)
VALUES ('Rota de Demonstracao', TRUE);
SET @id_rota_teste = LAST_INSERT_ID();

INSERT INTO ROTA_PARADA (id_rota, id_rodoviaria, ordem, distancia_acumulada_km)
VALUES
  (@id_rota_teste, @id_rodoviaria_origem_teste, 1, 0),
  (@id_rota_teste, @id_rodoviaria_destino_teste, 2, 180);

SET @id_parada_origem_teste = LAST_INSERT_ID();
SET @id_parada_destino_teste = @id_parada_origem_teste + 1;

SELECT id_tipo_onibus INTO @id_tipo_teste
FROM TIPO_ONIBUS
WHERE descricao = 'Executivo'
LIMIT 1;

INSERT INTO ONIBUS
  (id_tipo_onibus, placa, capacidade, quilometragem_inicial, quilometragem_atual)
VALUES
  (@id_tipo_teste, 'TST0001', 23, 1000, 1000);
SET @id_onibus_teste = LAST_INSERT_ID();

-- Cadastra os 23 assentos do onibus de demonstracao.
INSERT INTO ASSENTO (id_onibus, numero)
WITH RECURSIVE numeros AS (
  SELECT 1 AS numero
  UNION ALL
  SELECT numero + 1 FROM numeros WHERE numero < 23
)
SELECT @id_onibus_teste, numero FROM numeros;

INSERT INTO VIAGEM
  (id_rota, id_onibus, data_hora_partida, data_hora_chegada_prevista, status)
VALUES
  (@id_rota_teste, @id_onibus_teste, '2027-01-15 08:00:00', '2027-01-15 11:00:00', 'PLANEJADA');
SET @id_viagem_teste = LAST_INSERT_ID();

INSERT INTO TARIFA
  (id_rota, id_tipo_onibus, id_parada_origem, id_parada_destino, valor, percentual_desconto_completo)
VALUES
  (@id_rota_teste, @id_tipo_teste, @id_parada_origem_teste, @id_parada_destino_teste, 120.00, 0);
SET @id_tarifa_teste = LAST_INSERT_ID();

-- 5.3 READ: consultar viagens disponiveis e seus dados principais.
SELECT v.id_viagem, r.nome AS rota, v.data_hora_partida,
       v.data_hora_chegada_prevista, o.placa, t.descricao AS tipo_servico,
       o.capacidade, v.status
FROM VIAGEM v
JOIN ROTA r ON r.id_rota = v.id_rota
JOIN ONIBUS o ON o.id_onibus = v.id_onibus
JOIN TIPO_ONIBUS t ON t.id_tipo_onibus = o.id_tipo_onibus
WHERE v.id_viagem = @id_viagem_teste;

-- 5.4 READ: consultar assentos livres para a viagem.
-- O passageiro escolhe um dos numeros retornados. Neste exemplo, sera usado o assento 1.
SELECT a.id_assento, a.numero
FROM ASSENTO a
WHERE a.id_onibus = @id_onibus_teste
  AND NOT EXISTS (
    SELECT 1
    FROM PASSAGEM pa
    WHERE pa.id_viagem = @id_viagem_teste
      AND pa.id_assento = a.id_assento
      AND pa.status <> 'CANCELADA'
  )
ORDER BY a.numero;

SELECT id_assento INTO @id_assento_teste
FROM ASSENTO
WHERE id_onibus = @id_onibus_teste AND numero = 1;

-- 5.5 CREATE: registrar a compra, a passagem e o pagamento.
INSERT INTO COMPRA (canal_venda)
VALUES ('INTERNET');
SET @id_compra_teste = LAST_INSERT_ID();

INSERT INTO PASSAGEM
  (id_compra, id_passageiro, id_viagem, id_tarifa, id_assento,
   id_parada_embarque, id_parada_desembarque, data_hora_compra,
   valor_original, percentual_desconto_aplicado, valor_desconto,
   valor_pago, tipo_desconto_aplicado, status)
VALUES
  (@id_compra_teste, @id_passageiro_teste, @id_viagem_teste,
   @id_tarifa_teste, @id_assento_teste,
   @id_parada_origem_teste, @id_parada_destino_teste, NOW(),
   120.00, 0, 0, 120.00, 'NENHUM', 'RESERVADA');
SET @id_passagem_teste = LAST_INSERT_ID();

INSERT INTO PAGAMENTO
  (id_compra, forma_pagamento, valor, status, data_hora_pagamento)
VALUES
  (@id_compra_teste, 'CARTAO', 120.00, 'APROVADO', NOW());

-- 5.6 READ: consultar a passagem comprada, passageiro, viagem e assento.
SELECT pa.id_passagem, pe.nome AS passageiro, v.id_viagem,
       v.data_hora_partida, a.numero AS assento,
       pa.valor_pago, pa.status AS status_passagem
FROM PASSAGEM pa
JOIN PASSAGEIRO p ON p.id_pessoa = pa.id_passageiro
JOIN PESSOA pe ON pe.id_pessoa = p.id_pessoa
JOIN VIAGEM v ON v.id_viagem = pa.id_viagem
JOIN ASSENTO a ON a.id_assento = pa.id_assento
WHERE pa.id_passagem = @id_passagem_teste;

-- 5.7 UPDATE: atualizar o telefone do passageiro.
UPDATE PESSOA
SET telefone = '(21) 98888-1111'
WHERE id_pessoa = @id_pessoa_teste;

-- UPDATE: emitir a passagem apos a aprovacao do pagamento.
UPDATE PASSAGEM
SET status = 'EMITIDA'
WHERE id_passagem = @id_passagem_teste;

-- READ: conferir as alteracoes realizadas.
SELECT pe.nome, pe.telefone, pa.id_passagem, pa.status, pa.valor_pago
FROM PESSOA pe
JOIN PASSAGEIRO p ON p.id_pessoa = pe.id_pessoa
JOIN PASSAGEM pa ON pa.id_passageiro = p.id_pessoa
WHERE pe.id_pessoa = @id_pessoa_teste;

-- 5.8 DELETE: excluir os dados de demonstracao na ordem inversa das dependencias.
-- Em um sistema real, uma passagem vendida normalmente seria cancelada (UPDATE),
-- e nao apagada. O DELETE abaixo existe apenas para demonstrar a operacao CRUD.
DELETE FROM PAGAMENTO WHERE id_compra = @id_compra_teste;
DELETE FROM PASSAGEM WHERE id_passagem = @id_passagem_teste;
DELETE FROM COMPRA WHERE id_compra = @id_compra_teste;
DELETE FROM PASSAGEIRO WHERE id_pessoa = @id_passageiro_teste;
DELETE FROM PESSOA WHERE id_pessoa = @id_pessoa_teste;
DELETE FROM TARIFA WHERE id_tarifa = @id_tarifa_teste;
DELETE FROM VIAGEM WHERE id_viagem = @id_viagem_teste;
DELETE FROM ASSENTO WHERE id_onibus = @id_onibus_teste;
DELETE FROM ONIBUS WHERE id_onibus = @id_onibus_teste;
DELETE FROM ROTA_PARADA WHERE id_rota = @id_rota_teste;
DELETE FROM ROTA WHERE id_rota = @id_rota_teste;
DELETE FROM RODOVIARIA
WHERE id_rodoviaria IN (@id_rodoviaria_origem_teste, @id_rodoviaria_destino_teste);

-- READ: confirma que o passageiro de demonstracao foi removido.
SELECT * FROM PESSOA WHERE id_pessoa = @id_pessoa_teste;

-- 6. CONSULTAS ADICIONAIS (READ)
-- Lista os onibus com seus respectivos tipos de servico.
SELECT o.id_onibus, o.placa, o.capacidade, t.descricao AS tipo_servico, o.status
FROM ONIBUS o
JOIN TIPO_ONIBUS t ON t.id_tipo_onibus = o.id_tipo_onibus;

-- Lista as paradas de cada rota na ordem definida.
SELECT r.nome AS rota, rp.ordem, ro.nome AS rodoviaria, ro.cidade, ro.estado
FROM ROTA_PARADA rp
JOIN ROTA r ON r.id_rota = rp.id_rota
JOIN RODOVIARIA ro ON ro.id_rodoviaria = rp.id_rodoviaria
ORDER BY r.id_rota, rp.ordem;

-- Lista as passagens com passageiro, viagem e valores registrados.
SELECT pa.id_passagem, pe.nome AS passageiro, pa.id_viagem,
       pa.valor_original, pa.valor_desconto, pa.valor_pago, pa.status
FROM PASSAGEM pa
JOIN PASSAGEIRO p ON p.id_pessoa = pa.id_passageiro
JOIN PESSOA pe ON pe.id_pessoa = p.id_pessoa;
