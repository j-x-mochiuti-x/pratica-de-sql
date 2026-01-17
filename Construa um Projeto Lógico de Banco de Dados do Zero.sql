-- CRIAÇÃO DO BANCO
CREATE DATABASE oficina_mecanica;
USE oficina_mecanica;
 
-- CLIENTES
CREATE TABLE cliente (
    id_cliente INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cpf CHAR(11) NOT NULL UNIQUE,
    telefone CHAR(11),
    email VARCHAR(100),
    endereco VARCHAR(255)
);

-- VEÍCULOS
CREATE TABLE veiculo (
    id_veiculo INT AUTO_INCREMENT PRIMARY KEY,
    id_cliente INT NOT NULL,
    placa CHAR(7) NOT NULL UNIQUE,
    marca VARCHAR(50),
    modelo VARCHAR(50),
    ano YEAR,
    quilometragem INT,
    CONSTRAINT fk_veiculo_cliente 
        FOREIGN KEY (id_cliente) REFERENCES cliente(id_cliente)
);

-- FUNCIONÁRIOS
CREATE TABLE funcionario (
    id_funcionario INT AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(100) NOT NULL,
    cargo ENUM('Mecânico', 'Atendente', 'Gerente') NOT NULL,
    telefone CHAR(11),
    salario DECIMAL(10,2)
);

-- SERVIÇOS
CREATE TABLE servico (
    id_servico INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(150) NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    tempo_estimado INT COMMENT 'Tempo em minutos'
);

-- PEÇAS
CREATE TABLE peca (
    id_peca INT AUTO_INCREMENT PRIMARY KEY,
    descricao VARCHAR(150) NOT NULL,
    valor_unitario DECIMAL(10,2) NOT NULL
);

-- ESTOQUE DE PEÇAS
CREATE TABLE estoque (
    id_peca INT PRIMARY KEY,
    quantidade INT NOT NULL DEFAULT 0,
    CONSTRAINT fk_estoque_peca 
        FOREIGN KEY (id_peca) REFERENCES peca(id_peca)
);

-- ORDEM DE SERVIÇO
CREATE TABLE ordem_servico (
    id_os INT AUTO_INCREMENT PRIMARY KEY,
    id_veiculo INT NOT NULL,
    id_funcionario INT NOT NULL,
    data_abertura DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    data_fechamento DATETIME,
    status ENUM('Aberta', 'Em andamento', 'Concluída', 'Cancelada') DEFAULT 'Aberta',
    observacoes TEXT,
    CONSTRAINT fk_os_veiculo 
        FOREIGN KEY (id_veiculo) REFERENCES veiculo(id_veiculo),
    CONSTRAINT fk_os_funcionario 
        FOREIGN KEY (id_funcionario) REFERENCES funcionario(id_funcionario)
);

-- SERVIÇOS DA OS
CREATE TABLE os_servico (
    id_os INT,
    id_servico INT,
    quantidade INT DEFAULT 1,
    valor_aplicado DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_os, id_servico),
    CONSTRAINT fk_os_servico_os 
        FOREIGN KEY (id_os) REFERENCES ordem_servico(id_os),
    CONSTRAINT fk_os_servico_servico 
        FOREIGN KEY (id_servico) REFERENCES servico(id_servico)
);

-- PEÇAS DA OS
CREATE TABLE os_peca (
    id_os INT,
    id_peca INT,
    quantidade INT DEFAULT 1,
    valor_unitario DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (id_os, id_peca),
    CONSTRAINT fk_os_peca_os 
        FOREIGN KEY (id_os) REFERENCES ordem_servico(id_os),
    CONSTRAINT fk_os_peca_peca 
        FOREIGN KEY (id_peca) REFERENCES peca(id_peca)
);

-- PAGAMENTOS
CREATE TABLE pagamento (
    id_pagamento INT AUTO_INCREMENT PRIMARY KEY,
    id_os INT NOT NULL,
    forma_pagamento ENUM('Dinheiro', 'Cartão', 'Pix', 'Boleto') NOT NULL,
    valor DECIMAL(10,2) NOT NULL,
    data_pagamento DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT fk_pagamento_os 
        FOREIGN KEY (id_os) REFERENCES ordem_servico(id_os)
);

SELECT
    nome,
    telefone
FROM cliente;

SELECT
    placa,
    marca,
    modelo,
    ano
FROM veiculo
WHERE ano >= 2020;

SELECT
    descricao,
    valor,
    (valor * 1.10) AS valor_com_acrescimo
FROM servico;

SELECT
    nome,
    salario
FROM funcionario
ORDER BY salario DESC;

SELECT
    id_funcionario,
    COUNT(id_os) AS total_ordens
FROM ordem_servico
GROUP BY id_funcionario
HAVING COUNT(id_os) > 2;

SELECT
    c.nome AS cliente,
    v.placa,
    os.id_os,
    os.status,
    f.nome AS responsavel
FROM ordem_servico os
JOIN veiculo v ON v.id_veiculo = os.id_veiculo
JOIN cliente c ON c.id_cliente = v.id_cliente
JOIN funcionario f ON f.id_funcionario = os.id_funcionario;

