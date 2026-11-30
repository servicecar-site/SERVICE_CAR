
-- ========================================
-- SERVICE CAR - BANCO DE DADOS
-- SGBD: MySQL
-- Ferramenta: MySQL Workbench
-- Engine: InnoDB
-- Character Set: utf8mb4
-- Collation: utf8mb4_unicode_ci
-- Conexão PHP: PDO
-- ========================================

CREATE DATABASE IF NOT EXISTS service_car
    DEFAULT CHARACTER SET utf8mb4
    DEFAULT COLLATE utf8mb4_unicode_ci;

-- Selecionar o banco de dados
USE service_car;

-- Definir a engine padrão da sessão
SET SESSION default_storage_engine = InnoDB;

-- Configurar a codificação da conexão
SET NAMES utf8mb4 COLLATE utf8mb4_unicode_ci;


USE service_car;

-- ========================================
-- TABELA: USUARIOS
-- ========================================

CREATE TABLE IF NOT EXISTS usuarios (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    nome VARCHAR(150) NOT NULL,
    email VARCHAR(150) NOT NULL UNIQUE,
    telefone VARCHAR(20),
    senha_hash VARCHAR(255) NOT NULL,

    tipo ENUM(
        'cliente',
        'empresa',
        'admin'
    ) NOT NULL DEFAULT 'cliente',

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

-- ========================================
-- TABELA: EMPRESAS
-- ========================================

CREATE TABLE IF NOT EXISTS empresas (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    usuario_id INT UNSIGNED NOT NULL UNIQUE,

    razao_social VARCHAR(150) NOT NULL,
    nome_fantasia VARCHAR(150) NOT NULL,
    cnpj CHAR(14) NOT NULL UNIQUE,

    descricao TEXT,
    telefone VARCHAR(20),
    email_comercial VARCHAR(150),

    cep VARCHAR(8),
    rua VARCHAR(150),
    numero VARCHAR(20),
    complemento VARCHAR(100),
    bairro VARCHAR(100),
    cidade VARCHAR(100),
    estado CHAR(2),

    logo VARCHAR(255),

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT fk_empresas_usuarios
        FOREIGN KEY (usuario_id)
        REFERENCES usuarios(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: CATEGORIAS
-- ========================================

CREATE TABLE IF NOT EXISTS categorias (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    nome VARCHAR(100) NOT NULL UNIQUE,

    descricao TEXT,

    icone VARCHAR(255),

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: SERVICOS
-- ========================================

CREATE TABLE IF NOT EXISTS servicos (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    empresa_id INT UNSIGNED NOT NULL,
    categoria_id INT UNSIGNED NOT NULL,

    nome VARCHAR(150) NOT NULL,
    descricao TEXT,

    preco DECIMAL(10,2) NOT NULL,
    duracao_minutos INT UNSIGNED NOT NULL,

    imagem VARCHAR(255),

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_servicos_preco
        CHECK (preco >= 0),

    CONSTRAINT chk_servicos_duracao
        CHECK (duracao_minutos > 0),

    CONSTRAINT fk_servicos_empresas
        FOREIGN KEY (empresa_id)
        REFERENCES empresas(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_servicos_categorias
        FOREIGN KEY (categoria_id)
        REFERENCES categorias(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: VEICULOS
-- ========================================

CREATE TABLE IF NOT EXISTS veiculos (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    usuario_id INT UNSIGNED NOT NULL,

    marca VARCHAR(100) NOT NULL,
    modelo VARCHAR(100) NOT NULL,
    ano SMALLINT UNSIGNED NOT NULL,
    placa VARCHAR(7) NOT NULL,
    cor VARCHAR(50),

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT uk_veiculos_usuario_placa
        UNIQUE (usuario_id, placa),

    CONSTRAINT fk_veiculos_usuarios
        FOREIGN KEY (usuario_id)
        REFERENCES usuarios(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: DISPONIBILIDADES
-- ========================================

CREATE TABLE IF NOT EXISTS disponibilidades (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    empresa_id INT UNSIGNED NOT NULL,

    data DATE NOT NULL,
    hora_inicio TIME NOT NULL,
    hora_fim TIME NOT NULL,

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_disponibilidades_horario
        CHECK (hora_fim > hora_inicio),

    CONSTRAINT fk_disponibilidades_empresas
        FOREIGN KEY (empresa_id)
        REFERENCES empresas(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: AGENDAMENTOS
-- ========================================

CREATE TABLE IF NOT EXISTS agendamentos (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    usuario_id INT UNSIGNED NOT NULL,
    veiculo_id INT UNSIGNED NOT NULL,
    servico_id INT UNSIGNED NOT NULL,
    disponibilidade_id INT UNSIGNED NOT NULL,

    data_agendamento DATE NOT NULL,

    hora_inicio TIME NOT NULL,
    hora_fim TIME NOT NULL,

    valor_total DECIMAL(10,2) NOT NULL,

    status ENUM(
        'pendente',
        'confirmado',
        'em_andamento',
        'concluido',
        'cancelado'
    ) NOT NULL DEFAULT 'pendente',

    observacoes TEXT,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_agendamentos_valor
        CHECK (valor_total >= 0),

    CONSTRAINT chk_agendamentos_horario
        CHECK (hora_fim > hora_inicio),

    CONSTRAINT fk_agendamentos_usuarios
        FOREIGN KEY (usuario_id)
        REFERENCES usuarios(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_agendamentos_veiculos
        FOREIGN KEY (veiculo_id)
        REFERENCES veiculos(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_agendamentos_servicos
        FOREIGN KEY (servico_id)
        REFERENCES servicos(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE,

    CONSTRAINT fk_agendamentos_disponibilidades
        FOREIGN KEY (disponibilidade_id)
        REFERENCES disponibilidades(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: PAGAMENTOS
-- ========================================

CREATE TABLE IF NOT EXISTS pagamentos (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    agendamento_id INT UNSIGNED NOT NULL UNIQUE,

    forma_pagamento ENUM(
        'pix',
        'boleto'
    ) NOT NULL,

    valor DECIMAL(10,2) NOT NULL,

    status ENUM(
        'pendente',
        'pago',
        'cancelado'
    ) NOT NULL DEFAULT 'pendente',

    codigo_referencia VARCHAR(100) UNIQUE,

    pago_em DATETIME,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_pagamentos_valor
        CHECK (valor >= 0),

    CONSTRAINT fk_pagamentos_agendamentos
        FOREIGN KEY (agendamento_id)
        REFERENCES agendamentos(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;

  -- ========================================
-- TABELA: AVALIACOES
-- ========================================

CREATE TABLE IF NOT EXISTS avaliacoes (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,

    agendamento_id INT UNSIGNED NOT NULL UNIQUE,

    nota TINYINT UNSIGNED NOT NULL,

    comentario TEXT,

    ativo BOOLEAN NOT NULL DEFAULT TRUE,

    criado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    atualizado_em TIMESTAMP DEFAULT CURRENT_TIMESTAMP
        ON UPDATE CURRENT_TIMESTAMP,

    CONSTRAINT chk_avaliacoes_nota
        CHECK (nota BETWEEN 1 AND 5),

    CONSTRAINT fk_avaliacoes_agendamentos
        FOREIGN KEY (agendamento_id)
        REFERENCES agendamentos(id)
        ON DELETE RESTRICT
        ON UPDATE CASCADE

) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_unicode_ci;