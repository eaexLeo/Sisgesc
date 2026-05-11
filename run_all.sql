-- ============================================================
-- PROJETO: SisGESC – Sistema de Gestão Escolar
-- VERSÃO:  2.0 – Entrega Final
-- DATA:    2026-05-11
-- BANCO:   MariaDB 10.4+
-- PADRÃO:  snake_case | Comentado | Idempotente | ACID
-- ============================================================
-- EXECUÇÃO:
--   1. Execute este arquivo integralmente (run_all.sql)
--   2. Para reset total, execute a Seção 0 (DROP) antes
--   3. Para validar idempotência, execute a Seção 2 duas vezes
-- ============================================================


-- ============================================================
-- SEÇÃO 0 — SCRIPT DE RESET (DROP)
-- Garante ambiente limpo antes de recriar tudo.
-- Execute apenas quando quiser reiniciar o banco do zero.
-- ============================================================

DROP DATABASE IF EXISTS `sisgesc_v2`;
CREATE DATABASE `sisgesc_v2`
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_general_ci;

USE `sisgesc_v2`;

SET SQL_MODE         = 'NO_AUTO_VALUE_ON_ZERO';
SET time_zone        = '+00:00';
SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;  -- desativa FK temporariamente para drops seguros


-- ============================================================
-- SEÇÃO 1 — DDL: ESTRUTURA DO BANCO (OLTP)
-- Organizado por módulos: Acadêmico | Financeiro | RH
-- Todas as tabelas possuem PK, UK e FK explícitas.
-- ============================================================


-- ------------------------------------------------------------
-- MÓDULO ACADÊMICO
-- Tabelas: tb_cursos, tb_disciplinas, tb_turmas,
--          tb_alunos, tb_matriculas, tb_notas, tb_faltas
-- ------------------------------------------------------------

-- Cursos oferecidos pela instituição
CREATE TABLE IF NOT EXISTS `tb_cursos` (
  `pk_curso`            INT           NOT NULL AUTO_INCREMENT,
  `nome_curso`          VARCHAR(100)  NOT NULL,
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_curso`),
  UNIQUE KEY `uk_nome_curso` (`nome_curso`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Cursos oferecidos pela instituição';

-- Disciplinas do currículo escolar
CREATE TABLE IF NOT EXISTS `tb_disciplinas` (
  `pk_disciplina`       INT           NOT NULL AUTO_INCREMENT,
  `nome_disciplina`     VARCHAR(100)  NOT NULL,
  `carga_horaria`       INT           DEFAULT NULL CHECK (`carga_horaria` > 0),
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_disciplina`),
  UNIQUE KEY `uk_nome_disciplina` (`nome_disciplina`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Disciplinas do currículo';

-- Turmas vinculadas a cursos e ano letivo
CREATE TABLE IF NOT EXISTS `tb_turmas` (
  `pk_turma`            INT           NOT NULL AUTO_INCREMENT,
  `fk_curso`            INT           NOT NULL,
  `identificador_turma` VARCHAR(10)   NOT NULL DEFAULT 'A',
  `ano_letivo`          INT           NOT NULL,
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_turma`),
  UNIQUE KEY `uk_curso_turma_ano` (`fk_curso`, `identificador_turma`, `ano_letivo`),
  CONSTRAINT `fk_turmas_curso`
    FOREIGN KEY (`fk_curso`) REFERENCES `tb_cursos` (`pk_curso`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Turmas por curso e ano letivo';

-- Cadastro completo dos alunos
CREATE TABLE IF NOT EXISTS `tb_alunos` (
  `pk_aluno`            INT           NOT NULL AUTO_INCREMENT,
  `nome_aluno`          VARCHAR(120)  NOT NULL,
  `data_nascimento`     DATE          NOT NULL,
  `cpf`                 CHAR(11)      DEFAULT NULL,
  `status_aluno`        ENUM('ativo','inativo') DEFAULT 'ativo',
  `data_criacao`        DATETIME      DEFAULT CURRENT_TIMESTAMP,
  `ultima_atualizacao`  DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`pk_aluno`),
  UNIQUE KEY `uk_cpf_aluno` (`cpf`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Cadastro completo dos alunos';

-- Matrículas: vínculo aluno ↔ turma
CREATE TABLE IF NOT EXISTS `tb_matriculas` (
  `pk_matricula`        INT           NOT NULL AUTO_INCREMENT,
  `fk_aluno`            INT           NOT NULL,
  `fk_turma`            INT           NOT NULL,
  `data_matricula`      DATE          NOT NULL,
  `status_matricula`    ENUM('ativa','cancelada','trancada') DEFAULT 'ativa',
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_matricula`),
  UNIQUE KEY `uk_aluno_turma` (`fk_aluno`, `fk_turma`),
  CONSTRAINT `fk_matriculas_aluno`
    FOREIGN KEY (`fk_aluno`) REFERENCES `tb_alunos` (`pk_aluno`),
  CONSTRAINT `fk_matriculas_turma`
    FOREIGN KEY (`fk_turma`) REFERENCES `tb_turmas` (`pk_turma`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Matrículas dos alunos em turmas';

-- Notas dos alunos por disciplina
CREATE TABLE IF NOT EXISTS `tb_notas` (
  `pk_nota`             INT             NOT NULL AUTO_INCREMENT,
  `fk_matricula`        INT             NOT NULL,
  `fk_disciplina`       INT             NOT NULL,
  `nota_final`          DECIMAL(4,2)    DEFAULT NULL CHECK (`nota_final` BETWEEN 0 AND 10),
  `data_avaliacao`      DATE            NOT NULL,
  `data_criacao`        DATE            NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE            NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_nota`),
  UNIQUE KEY `uk_matricula_disciplina_nota` (`fk_matricula`, `fk_disciplina`),
  CONSTRAINT `fk_notas_matricula`
    FOREIGN KEY (`fk_matricula`) REFERENCES `tb_matriculas` (`pk_matricula`),
  CONSTRAINT `fk_notas_disciplina`
    FOREIGN KEY (`fk_disciplina`) REFERENCES `tb_disciplinas` (`pk_disciplina`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Notas dos alunos por disciplina';

-- Registro de faltas por matrícula e disciplina
CREATE TABLE IF NOT EXISTS `tb_faltas` (
  `pk_falta`            INT   NOT NULL AUTO_INCREMENT,
  `fk_matricula`        INT   NOT NULL,
  `fk_disciplina`       INT   NOT NULL,
  `data_falta`          DATE  NOT NULL,
  `data_criacao`        DATE  NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE  NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_falta`),
  UNIQUE KEY `uk_matricula_disciplina_data` (`fk_matricula`, `fk_disciplina`, `data_falta`),
  CONSTRAINT `fk_faltas_matricula`
    FOREIGN KEY (`fk_matricula`) REFERENCES `tb_matriculas` (`pk_matricula`),
  CONSTRAINT `fk_faltas_disciplina`
    FOREIGN KEY (`fk_disciplina`) REFERENCES `tb_disciplinas` (`pk_disciplina`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Registro de faltas por matrícula e disciplina';


-- ------------------------------------------------------------
-- MÓDULO FINANCEIRO
-- Tabelas: tb_contratos_educacionais, tb_mensalidades
-- ------------------------------------------------------------

-- Contratos educacionais vinculados a matrículas
CREATE TABLE IF NOT EXISTS `tb_contratos_educacionais` (
  `pk_contrato`         INT           NOT NULL AUTO_INCREMENT,
  `fk_matricula`        INT           NOT NULL,
  `valor_total`         DECIMAL(10,2) NOT NULL,
  `data_assinatura`     DATE          NOT NULL,
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_contrato`),
  UNIQUE KEY `uk_matricula_contrato` (`fk_matricula`),
  CONSTRAINT `fk_contratos_matricula`
    FOREIGN KEY (`fk_matricula`) REFERENCES `tb_matriculas` (`pk_matricula`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Contratos educacionais por matrícula';

-- Mensalidades geradas a partir dos contratos
CREATE TABLE IF NOT EXISTS `tb_mensalidades` (
  `pk_mensalidade`      INT             NOT NULL AUTO_INCREMENT,
  `fk_contrato`         INT             NOT NULL,
  `data_vencimento`     DATE            NOT NULL,
  `valor_parcela`       DECIMAL(10,2)   NOT NULL,
  `status_pagamento`    ENUM('pendente','pago','atrasado') DEFAULT 'pendente',
  `data_pagamento`      DATE            DEFAULT NULL,
  `data_criacao`        DATE            NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE            NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_mensalidade`),
  UNIQUE KEY `uk_contrato_vencimento` (`fk_contrato`, `data_vencimento`),
  CONSTRAINT `fk_mensalidades_contrato`
    FOREIGN KEY (`fk_contrato`) REFERENCES `tb_contratos_educacionais` (`pk_contrato`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Mensalidades geradas por contrato';


-- ------------------------------------------------------------
-- MÓDULO RH
-- Tabelas: tb_funcionarios, tb_professores,
--          tb_vinculos_professor_disciplina,
--          tb_folha_pagamento, tb_beneficios
-- ------------------------------------------------------------

-- Funcionários da instituição (inclui professores e administrativo)
CREATE TABLE IF NOT EXISTS `tb_funcionarios` (
  `pk_funcionario`      INT           NOT NULL AUTO_INCREMENT,
  `nome_funcionario`    VARCHAR(120)  NOT NULL,
  `cpf`                 CHAR(11)      DEFAULT NULL,
  `cargo`               VARCHAR(50)   NOT NULL,
  `data_contratacao`    DATE          NOT NULL,
  `status_funcionario`  ENUM('ativo','inativo') DEFAULT 'ativo',
  `data_criacao`        DATETIME      DEFAULT CURRENT_TIMESTAMP,
  `ultima_atualizacao`  DATETIME      DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (`pk_funcionario`),
  UNIQUE KEY `uk_cpf_funcionario` (`cpf`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Funcionários e colaboradores da instituição';

-- Vínculo entre funcionário e papel de professor
CREATE TABLE IF NOT EXISTS `tb_professores` (
  `pk_professor`        INT           NOT NULL AUTO_INCREMENT,
  `fk_funcionario`      INT           NOT NULL,
  `titulacao`           VARCHAR(50)   DEFAULT NULL,
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_professor`),
  UNIQUE KEY `uk_funcionario_professor` (`fk_funcionario`),
  CONSTRAINT `fk_professores_funcionario`
    FOREIGN KEY (`fk_funcionario`) REFERENCES `tb_funcionarios` (`pk_funcionario`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Vínculo dos professores com funcionários';

-- Quais disciplinas cada professor leciona por ano letivo
CREATE TABLE IF NOT EXISTS `tb_vinculos_professor_disciplina` (
  `pk_vinculo`          INT   NOT NULL AUTO_INCREMENT,
  `fk_professor`        INT   NOT NULL,
  `fk_disciplina`       INT   NOT NULL,
  `ano_letivo`          INT   NOT NULL,
  `data_criacao`        DATE  NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE  NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_vinculo`),
  UNIQUE KEY `uk_professor_disciplina_ano` (`fk_professor`, `fk_disciplina`, `ano_letivo`),
  CONSTRAINT `fk_vinculos_professor`
    FOREIGN KEY (`fk_professor`) REFERENCES `tb_professores` (`pk_professor`),
  CONSTRAINT `fk_vinculos_disciplina`
    FOREIGN KEY (`fk_disciplina`) REFERENCES `tb_disciplinas` (`pk_disciplina`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Vínculo professor-disciplina por ano letivo';

-- Folha de pagamento mensal dos funcionários
CREATE TABLE IF NOT EXISTS `tb_folha_pagamento` (
  `pk_folha`            INT           NOT NULL AUTO_INCREMENT,
  `fk_funcionario`      INT           NOT NULL,
  `mes_referencia`      INT           NOT NULL CHECK (`mes_referencia` BETWEEN 1 AND 12),
  `ano_referencia`      INT           NOT NULL,
  `salario_bruto`       DECIMAL(10,2) NOT NULL,
  `total_descontos`     DECIMAL(10,2) DEFAULT 0.00,
  `salario_liquido`     DECIMAL(10,2) NOT NULL,
  `data_pagamento`      DATE          DEFAULT NULL,
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_folha`),
  UNIQUE KEY `uk_funcionario_mes_ano` (`fk_funcionario`, `mes_referencia`, `ano_referencia`),
  CONSTRAINT `fk_folha_funcionario`
    FOREIGN KEY (`fk_funcionario`) REFERENCES `tb_funcionarios` (`pk_funcionario`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Folha de pagamento mensal';

-- Benefícios concedidos aos funcionários
CREATE TABLE IF NOT EXISTS `tb_beneficios` (
  `pk_beneficio`        INT           NOT NULL AUTO_INCREMENT,
  `fk_funcionario`      INT           NOT NULL,
  `tipo_beneficio`      VARCHAR(50)   NOT NULL,
  `valor_beneficio`     DECIMAL(10,2) NOT NULL,
  `data_concessao`      DATE          NOT NULL,
  `data_criacao`        DATE          NOT NULL DEFAULT (CURDATE()),
  `ultima_atualizacao`  DATE          NOT NULL DEFAULT (CURDATE()),
  PRIMARY KEY (`pk_beneficio`),
  UNIQUE KEY `uk_funcionario_beneficio_data` (`fk_funcionario`, `tipo_beneficio`, `data_concessao`),
  CONSTRAINT `fk_beneficios_funcionario`
    FOREIGN KEY (`fk_funcionario`) REFERENCES `tb_funcionarios` (`pk_funcionario`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_general_ci
  COMMENT='Benefícios dos funcionários';


-- ------------------------------------------------------------
-- VIEW DE APOIO — Relatório de Inadimplentes
-- ------------------------------------------------------------
CREATE OR REPLACE VIEW `vw_relatorio_inadimplentes` AS
SELECT
  a.nome_aluno,
  a.cpf,
  c.pk_contrato,
  m.data_vencimento,
  m.valor_parcela,
  m.status_pagamento
FROM `tb_alunos`                 a
JOIN `tb_matriculas`             mat ON a.pk_aluno      = mat.fk_aluno
JOIN `tb_contratos_educacionais` c   ON mat.pk_matricula = c.fk_matricula
JOIN `tb_mensalidades`           m   ON c.pk_contrato    = m.fk_contrato
WHERE m.status_pagamento = 'atrasado';

-- Validação estrutural: contagem de tabelas criadas
SELECT 'FASE 1 — DDL concluída' AS status_execucao;
SELECT table_name, table_comment
FROM information_schema.tables
WHERE table_schema = 'sisgesc_v2'
  AND table_type   = 'BASE TABLE'
ORDER BY table_name;


-- ============================================================
-- SEÇÃO 2 — DML: CARGA DE DADOS (IDEMPOTENTE)
-- Estratégia: INSERT IGNORE + ON DUPLICATE KEY UPDATE
-- Garante que reexecutar o script NÃO duplica registros.
-- Validação: SELECT COUNT(*) antes e depois deve ser igual.
-- ============================================================

-- ------ CONTAGEM ANTES DA CARGA (execute antes de rodar) ------
-- SELECT 'ANTES' AS momento, 'tb_alunos'    AS tabela, COUNT(*) AS registros FROM tb_alunos UNION ALL
-- SELECT 'ANTES', 'tb_matriculas',   COUNT(*) FROM tb_matriculas UNION ALL
-- SELECT 'ANTES', 'tb_mensalidades', COUNT(*) FROM tb_mensalidades;
-- --------------------------------------------------------------


-- Módulo Acadêmico ——————————————————————————————————————————

INSERT INTO `tb_cursos` (`pk_curso`, `nome_curso`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, '8º Ano do Ensino Fundamental', '2026-04-18', '2026-04-18'),
  (2, '9º Ano do Ensino Fundamental', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `nome_curso`         = VALUES(`nome_curso`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_disciplinas` (`pk_disciplina`, `nome_disciplina`, `carga_horaria`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 'Língua Portuguesa', 80, '2026-04-18', '2026-04-18'),
  (2, 'Matemática',        80, '2026-04-18', '2026-04-18'),
  (3, 'Ciências',          60, '2026-04-18', '2026-04-18'),
  (4, 'História',          60, '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `carga_horaria`      = VALUES(`carga_horaria`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_turmas` (`pk_turma`, `fk_curso`, `identificador_turma`, `ano_letivo`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 'A', 2026, '2026-04-18', '2026-04-18'),
  (2, 2, 'A', 2026, '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_alunos` (`pk_aluno`, `nome_aluno`, `data_nascimento`, `cpf`, `status_aluno`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 'Lucas Costa Souza',   '2013-05-14', '83928172635', 'ativo', '2026-01-10 00:00:00', '2026-01-10 00:00:00'),
  (2, 'Beatriz Costa Souza', '2012-08-22', '19283746509', 'ativo', '2026-01-10 00:00:00', '2026-01-10 00:00:00'),
  (3, 'Pedro Lima',          '2013-11-30', '57483920183', 'ativo', '2026-01-15 00:00:00', '2026-01-15 00:00:00'),
  (4, 'Sofia Mendes',        '2012-03-15', '38475610293', 'ativo', '2026-01-18 00:00:00', '2026-01-18 00:00:00'),
  (5, 'Thiago Oliveira',     '2013-01-10', '92837465102', 'ativo', '2026-01-20 00:00:00', '2026-01-20 00:00:00')
ON DUPLICATE KEY UPDATE
  `nome_aluno`         = VALUES(`nome_aluno`),
  `status_aluno`       = VALUES(`status_aluno`),
  `ultima_atualizacao` = NOW();

INSERT INTO `tb_matriculas` (`pk_matricula`, `fk_aluno`, `fk_turma`, `data_matricula`, `status_matricula`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 1, '2026-01-25', 'ativa', '2026-04-18', '2026-04-18'),
  (2, 3, 1, '2026-01-27', 'ativa', '2026-04-18', '2026-04-18'),
  (3, 2, 2, '2026-01-25', 'ativa', '2026-04-18', '2026-04-18'),
  (4, 4, 2, '2026-01-28', 'ativa', '2026-04-18', '2026-04-18'),
  (5, 5, 2, '2026-01-29', 'ativa', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `status_matricula`   = VALUES(`status_matricula`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_notas` (`pk_nota`, `fk_matricula`, `fk_disciplina`, `nota_final`, `data_avaliacao`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 1, 9.50, '2026-03-30', '2026-04-18', '2026-04-18'),
  (2, 2, 2, 10.00,'2026-03-30', '2026-04-18', '2026-04-18'),
  (3, 3, 1, 8.00, '2026-03-30', '2026-04-18', '2026-04-18'),
  (4, 4, 4, 9.00, '2026-03-30', '2026-04-18', '2026-04-18'),
  (5, 5, 2, 7.50, '2026-03-30', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `nota_final`         = VALUES(`nota_final`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_faltas` (`pk_falta`, `fk_matricula`, `fk_disciplina`, `data_falta`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 1, '2026-03-10', '2026-04-18', '2026-04-18'),
  (2, 2, 2, '2026-03-12', '2026-04-18', '2026-04-18'),
  (3, 4, 2, '2026-03-15', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `ultima_atualizacao` = CURDATE();


-- Módulo Financeiro ——————————————————————————————————————————

INSERT INTO `tb_contratos_educacionais` (`pk_contrato`, `fk_matricula`, `valor_total`, `data_assinatura`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 12000.00, '2026-01-25', '2026-04-18', '2026-04-18'),
  (2, 3, 12000.00, '2026-01-27', '2026-04-18', '2026-04-18'),
  (3, 2, 12000.00, '2026-01-27', '2026-04-18', '2026-04-18'),
  (4, 4, 15000.00, '2026-01-28', '2026-04-18', '2026-04-18'),
  (5, 5, 12000.00, '2026-01-29', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `valor_total`        = VALUES(`valor_total`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_mensalidades` (`pk_mensalidade`, `fk_contrato`, `data_vencimento`, `valor_parcela`, `status_pagamento`, `data_pagamento`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1,  1, '2026-02-05', 1000.00, 'pago',     '2026-02-03', '2026-04-18', '2026-04-18'),
  (2,  1, '2026-03-05', 1000.00, 'pago',     '2026-03-05', '2026-04-18', '2026-04-18'),
  (3,  2, '2026-02-05', 1000.00, 'pago',     '2026-02-06', '2026-04-18', '2026-04-18'),
  (4,  2, '2026-03-05', 1000.00, 'atrasado', NULL,         '2026-04-18', '2026-04-18'),
  (5,  4, '2026-02-15', 1250.00, 'pago',     '2026-02-12', '2026-04-18', '2026-04-18'),
  (6,  5, '2026-02-20', 1000.00, 'pago',     '2026-02-19', '2026-04-18', '2026-04-18'),
  (7,  3, '2026-02-05', 1000.00, 'pago',     '2026-02-05', '2026-04-18', '2026-04-18'),
  (8,  3, '2026-03-05', 1000.00, 'atrasado', NULL,         '2026-04-18', '2026-04-18'),
  (9,  4, '2026-03-15', 1250.00, 'pendente', NULL,         '2026-04-18', '2026-04-18'),
  (10, 5, '2026-03-20', 1000.00, 'pendente', NULL,         '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `status_pagamento`   = VALUES(`status_pagamento`),
  `data_pagamento`     = VALUES(`data_pagamento`),
  `ultima_atualizacao` = CURDATE();


-- Módulo RH ——————————————————————————————————————————————————

INSERT INTO `tb_funcionarios` (`pk_funcionario`, `nome_funcionario`, `cpf`, `cargo`, `data_contratacao`, `status_funcionario`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 'Prof. João Silva',    '28374650192', 'Professor Titular',      '2023-02-01', 'ativo', '2026-04-18 00:00:00', '2026-04-18 00:00:00'),
  (2, 'Profa. Ana Paula',    '74839201827', 'Professora Titular',     '2024-02-15', 'ativo', '2026-04-18 00:00:00', '2026-04-18 00:00:00'),
  (3, 'Prof. Marcos Santos', '56473829103', 'Professor Titular',      '2025-11-20', 'ativo', '2026-04-18 00:00:00', '2026-04-18 00:00:00'),
  (4, 'Mariana Dias',        '10293847561', 'Auxiliar Administrativa','2025-10-10', 'ativo', '2026-04-18 00:00:00', '2026-04-18 00:00:00'),
  (5, 'Carlos Eduardo',      '84756102938', 'Coordenador Pedagógico', '2022-01-05', 'ativo', '2026-04-18 00:00:00', '2026-04-18 00:00:00')
ON DUPLICATE KEY UPDATE
  `nome_funcionario`   = VALUES(`nome_funcionario`),
  `status_funcionario` = VALUES(`status_funcionario`),
  `ultima_atualizacao` = NOW();

INSERT INTO `tb_professores` (`pk_professor`, `fk_funcionario`, `titulacao`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 'Licenciatura em Letras',      '2026-04-18', '2026-04-18'),
  (2, 2, 'Licenciatura em Matemática',  '2026-04-18', '2026-04-18'),
  (3, 3, 'Licenciatura em História',    '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `titulacao`          = VALUES(`titulacao`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_vinculos_professor_disciplina` (`pk_vinculo`, `fk_professor`, `fk_disciplina`, `ano_letivo`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 1, 2026, '2026-04-18', '2026-04-18'),
  (2, 2, 2, 2026, '2026-04-18', '2026-04-18'),
  (3, 3, 4, 2026, '2026-04-18', '2026-04-18'),
  (4, 2, 3, 2026, '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_folha_pagamento` (`pk_folha`, `fk_funcionario`, `mes_referencia`, `ano_referencia`, `salario_bruto`, `total_descontos`, `salario_liquido`, `data_pagamento`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 3, 2026, 4800.00, 520.00, 4280.00, '2026-04-05', '2026-04-18', '2026-04-18'),
  (2, 2, 3, 2026, 4500.00, 520.00, 3980.00, '2026-04-05', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `salario_bruto`      = VALUES(`salario_bruto`),
  `total_descontos`    = VALUES(`total_descontos`),
  `salario_liquido`    = VALUES(`salario_liquido`),
  `ultima_atualizacao` = CURDATE();

INSERT INTO `tb_beneficios` (`pk_beneficio`, `fk_funcionario`, `tipo_beneficio`, `valor_beneficio`, `data_concessao`, `data_criacao`, `ultima_atualizacao`)
VALUES
  (1, 1, 'Plano de Saúde', 450.00, '2026-01-10', '2026-04-18', '2026-04-18'),
  (2, 2, 'Vale Refeição',  600.00, '2026-01-10', '2026-04-18', '2026-04-18')
ON DUPLICATE KEY UPDATE
  `valor_beneficio`    = VALUES(`valor_beneficio`),
  `ultima_atualizacao` = CURDATE();


-- Validação de idempotência: execute esta query antes E depois da reexecução.
-- O resultado deve ser idêntico em ambas as execuções.
SELECT 'FASE 2 — Contagem pós-carga (idempotência)' AS validacao;
SELECT 'tb_alunos'                     AS tabela, COUNT(*) AS total FROM tb_alunos         UNION ALL
SELECT 'tb_cursos',                    COUNT(*) FROM tb_cursos                              UNION ALL
SELECT 'tb_disciplinas',               COUNT(*) FROM tb_disciplinas                         UNION ALL
SELECT 'tb_turmas',                    COUNT(*) FROM tb_turmas                              UNION ALL
SELECT 'tb_matriculas',                COUNT(*) FROM tb_matriculas                          UNION ALL
SELECT 'tb_notas',                     COUNT(*) FROM tb_notas                               UNION ALL
SELECT 'tb_faltas',                    COUNT(*) FROM tb_faltas                              UNION ALL
SELECT 'tb_contratos_educacionais',    COUNT(*) FROM tb_contratos_educacionais              UNION ALL
SELECT 'tb_mensalidades',              COUNT(*) FROM tb_mensalidades                        UNION ALL
SELECT 'tb_funcionarios',              COUNT(*) FROM tb_funcionarios                        UNION ALL
SELECT 'tb_professores',               COUNT(*) FROM tb_professores                         UNION ALL
SELECT 'tb_vinculos_professor_disciplina', COUNT(*) FROM tb_vinculos_professor_disciplina   UNION ALL
SELECT 'tb_folha_pagamento',           COUNT(*) FROM tb_folha_pagamento                     UNION ALL
SELECT 'tb_beneficios',                COUNT(*) FROM tb_beneficios;


-- ============================================================
-- SEÇÃO 3 — OLTP: OPERAÇÕES TRANSACIONAIS
-- ============================================================


-- ------------------------------------------------------------
-- 3.1 SELECTs Simples (listagens básicas)
-- ------------------------------------------------------------

-- Lista todos os alunos ativos com sua turma e curso
SELECT
  a.pk_aluno,
  a.nome_aluno,
  a.cpf,
  t.identificador_turma,
  c.nome_curso,
  t.ano_letivo
FROM tb_alunos     a
JOIN tb_matriculas mat ON a.pk_aluno    = mat.fk_aluno
JOIN tb_turmas     t   ON mat.fk_turma  = t.pk_turma
JOIN tb_cursos     c   ON t.fk_curso    = c.pk_curso
WHERE a.status_aluno = 'ativo'
ORDER BY a.nome_aluno;

-- Lista mensalidades por status com nome do aluno
SELECT
  a.nome_aluno,
  m.data_vencimento,
  m.valor_parcela,
  m.status_pagamento,
  m.data_pagamento
FROM tb_alunos                 a
JOIN tb_matriculas             mat ON a.pk_aluno      = mat.fk_aluno
JOIN tb_contratos_educacionais c   ON mat.pk_matricula = c.fk_matricula
JOIN tb_mensalidades           m   ON c.pk_contrato    = m.fk_contrato
ORDER BY m.status_pagamento, a.nome_aluno;

-- Lista professores com suas disciplinas
SELECT
  f.nome_funcionario AS professor,
  f.cargo,
  d.nome_disciplina,
  d.carga_horaria,
  v.ano_letivo
FROM tb_funcionarios                  f
JOIN tb_professores                   p ON f.pk_funcionario = p.fk_funcionario
JOIN tb_vinculos_professor_disciplina v ON p.pk_professor    = v.fk_professor
JOIN tb_disciplinas                   d ON v.fk_disciplina   = d.pk_disciplina
ORDER BY f.nome_funcionario;


-- ------------------------------------------------------------
-- 3.2 Subselects intermediários/avançados (com agregação e correlação)
-- ------------------------------------------------------------

-- Alunos que possuem total de mensalidades pagas acima de R$ 1.500
-- (subselect com GROUP BY + HAVING)
SELECT
  a.nome_aluno,
  a.cpf
FROM tb_alunos a
WHERE a.pk_aluno IN (
  SELECT mat.fk_aluno
  FROM tb_matriculas             mat
  JOIN tb_contratos_educacionais c ON mat.pk_matricula = c.fk_matricula
  JOIN tb_mensalidades           m ON c.pk_contrato    = m.fk_contrato
  WHERE m.status_pagamento = 'pago'
  GROUP BY mat.fk_aluno
  HAVING SUM(m.valor_parcela) > 1500
);

-- Disciplinas com mais faltas que a média geral
-- (subselect correlacionado com comparação de média)
SELECT
  d.nome_disciplina,
  COUNT(f.pk_falta) AS total_faltas
FROM tb_disciplinas d
JOIN tb_faltas      f ON d.pk_disciplina = f.fk_disciplina
GROUP BY d.pk_disciplina, d.nome_disciplina
HAVING COUNT(f.pk_falta) > (
  SELECT AVG(contagem)
  FROM (
    SELECT COUNT(*) AS contagem
    FROM tb_faltas
    GROUP BY fk_disciplina
  ) AS sub
);

-- Alunos com nota acima da média da sua disciplina (subselect correlacionado)
SELECT
  a.nome_aluno,
  d.nome_disciplina,
  n.nota_final
FROM tb_notas      n
JOIN tb_matriculas mat ON n.fk_matricula  = mat.pk_matricula
JOIN tb_alunos     a   ON mat.fk_aluno    = a.pk_aluno
JOIN tb_disciplinas d  ON n.fk_disciplina = d.pk_disciplina
WHERE n.nota_final > (
  SELECT AVG(n2.nota_final)
  FROM tb_notas n2
  WHERE n2.fk_disciplina = n.fk_disciplina
)
ORDER BY d.nome_disciplina, n.nota_final DESC;


-- ------------------------------------------------------------
-- 3.3 Controle Transacional — ACID
-- Demonstração obrigatória: ROLLBACK e COMMIT
-- ------------------------------------------------------------

-- CENÁRIO 1: ROLLBACK — operação desfeita (simulação de erro)
-- Objetivo: provar que sem COMMIT o banco reverte tudo.

START TRANSACTION;

INSERT INTO tb_mensalidades (fk_contrato, data_vencimento, valor_parcela, status_pagamento)
VALUES (1, '2026-06-05', 1000.00, 'pendente');

-- Simulação de erro detectado — desfazendo a operação
ROLLBACK;

-- Validação: o registro NÃO deve existir
SELECT 'ROLLBACK — registro não deve existir:' AS validacao_rollback;
SELECT * FROM tb_mensalidades WHERE data_vencimento = '2026-06-05' AND fk_contrato = 1;
-- Resultado esperado: 0 linhas


-- CENÁRIO 2: COMMIT — operação confirmada e persistida
START TRANSACTION;

INSERT INTO tb_mensalidades (fk_contrato, data_vencimento, valor_parcela, status_pagamento)
VALUES (1, '2026-06-05', 1000.00, 'pendente');

COMMIT;

-- Validação: o registro DEVE existir
SELECT 'COMMIT — registro deve existir:' AS validacao_commit;
SELECT * FROM tb_mensalidades WHERE data_vencimento = '2026-06-05' AND fk_contrato = 1;
-- Resultado esperado: 1 linha


-- CENÁRIO 3 (nível avançado): Transação com múltiplas operações
-- Simula pagamento de mensalidade + registro de data_pagamento
-- Se qualquer etapa falhar, tudo é revertido (atomicidade).

START TRANSACTION;

-- Passo 1: registrar o pagamento
UPDATE tb_mensalidades
SET
  status_pagamento   = 'pago',
  data_pagamento     = CURDATE(),
  ultima_atualizacao = CURDATE()
WHERE pk_mensalidade = 9;  -- mensalidade que estava 'pendente'

-- Passo 2: validar que o contrato continua ativo (sem violação)
-- (em produção aqui viria uma checagem adicional)

COMMIT;

-- Validação pós-commit
SELECT 'Transação múltipla — validação:' AS validacao_transacao;
SELECT pk_mensalidade, status_pagamento, data_pagamento
FROM tb_mensalidades WHERE pk_mensalidade = 9;


-- ============================================================
-- SEÇÃO 4 — OLAP: MODELAGEM ESTRELA (STAR SCHEMA)
-- Granularidade: 1 linha = 1 pagamento de mensalidade por aluno/mês
-- Tabela Fato: fato_pagamento
-- Dimensões: dim_tempo, dim_aluno, dim_curso, dim_unidade
-- ============================================================


-- ------------------------------------------------------------
-- 4.1 Dimensões
-- ------------------------------------------------------------

-- dim_tempo: calendário analítico
CREATE TABLE IF NOT EXISTS `dim_tempo` (
  `sk_tempo`    INT          NOT NULL AUTO_INCREMENT,
  `data_ref`    DATE         NOT NULL,
  `dia`         TINYINT      NOT NULL,
  `mes`         TINYINT      NOT NULL,
  `nome_mes`    VARCHAR(20)  NOT NULL,
  `trimestre`   TINYINT      NOT NULL,
  `semestre`    TINYINT      NOT NULL,
  `ano`         SMALLINT     NOT NULL,
  PRIMARY KEY (`sk_tempo`),
  UNIQUE KEY `uk_data_ref` (`data_ref`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Dimensão Tempo — calendário analítico';

-- dim_aluno: atributos descritivos do aluno (SCD Tipo 1)
CREATE TABLE IF NOT EXISTS `dim_aluno` (
  `sk_aluno`         INT          NOT NULL AUTO_INCREMENT,
  `nk_aluno`         INT          NOT NULL COMMENT 'Chave natural — pk_aluno do OLTP',
  `nome_aluno`       VARCHAR(120) NOT NULL,
  `cpf`              CHAR(11)     DEFAULT NULL,
  `status_aluno`     VARCHAR(10)  DEFAULT 'ativo',
  `data_nascimento`  DATE         DEFAULT NULL,
  PRIMARY KEY (`sk_aluno`),
  UNIQUE KEY `uk_nk_aluno` (`nk_aluno`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Dimensão Aluno — SCD Tipo 1';

-- dim_curso: cursos e turmas para contexto analítico
CREATE TABLE IF NOT EXISTS `dim_curso` (
  `sk_curso`            INT          NOT NULL AUTO_INCREMENT,
  `nk_curso`            INT          NOT NULL COMMENT 'pk_curso do OLTP',
  `nome_curso`          VARCHAR(100) NOT NULL,
  `identificador_turma` VARCHAR(10)  NOT NULL,
  `ano_letivo`          INT          NOT NULL,
  PRIMARY KEY (`sk_curso`),
  UNIQUE KEY `uk_nk_curso_turma_ano` (`nk_curso`, `identificador_turma`, `ano_letivo`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Dimensão Curso/Turma para análise';

-- dim_unidade: representa a unidade/instituição (expansível)
CREATE TABLE IF NOT EXISTS `dim_unidade` (
  `sk_unidade`    INT          NOT NULL AUTO_INCREMENT,
  `nome_unidade`  VARCHAR(100) NOT NULL,
  `cidade`        VARCHAR(80)  DEFAULT NULL,
  `estado`        CHAR(2)      DEFAULT NULL,
  PRIMARY KEY (`sk_unidade`),
  UNIQUE KEY `uk_nome_unidade` (`nome_unidade`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Dimensão Unidade escolar';


-- ------------------------------------------------------------
-- 4.2 Tabela Fato
-- Granularidade: 1 linha = 1 parcela paga por aluno num período
-- ------------------------------------------------------------

CREATE TABLE IF NOT EXISTS `fato_pagamento` (
  `sk_fato`         INT             NOT NULL AUTO_INCREMENT,
  `sk_tempo`        INT             NOT NULL COMMENT 'FK → dim_tempo',
  `sk_aluno`        INT             NOT NULL COMMENT 'FK → dim_aluno',
  `sk_curso`        INT             NOT NULL COMMENT 'FK → dim_curso',
  `sk_unidade`      INT             NOT NULL COMMENT 'FK → dim_unidade',
  `nk_mensalidade`  INT             NOT NULL COMMENT 'Chave natural da mensalidade (dimensão degenerada)',
  `valor_parcela`   DECIMAL(10,2)   NOT NULL,
  `status_pgto`     VARCHAR(10)     NOT NULL,
  PRIMARY KEY (`sk_fato`),
  UNIQUE KEY `uk_mensalidade_fato` (`nk_mensalidade`),
  CONSTRAINT `fk_fato_tempo`    FOREIGN KEY (`sk_tempo`)   REFERENCES `dim_tempo`   (`sk_tempo`),
  CONSTRAINT `fk_fato_aluno`    FOREIGN KEY (`sk_aluno`)   REFERENCES `dim_aluno`   (`sk_aluno`),
  CONSTRAINT `fk_fato_curso`    FOREIGN KEY (`sk_curso`)   REFERENCES `dim_curso`   (`sk_curso`),
  CONSTRAINT `fk_fato_unidade`  FOREIGN KEY (`sk_unidade`) REFERENCES `dim_unidade` (`sk_unidade`)
) ENGINE=InnoDB
  DEFAULT CHARSET=utf8mb4
  COMMENT='Fato Pagamento — granularidade: 1 parcela/aluno/mês';


-- ------------------------------------------------------------
-- 4.3 ETL — Extração, Transformação e Carga (via SQL puro)
-- ------------------------------------------------------------

-- ETL Passo 1: Carga da dim_unidade (dado fixo da instituição)
INSERT INTO `dim_unidade` (`sk_unidade`, `nome_unidade`, `cidade`, `estado`)
VALUES (1, 'Escola SisGESC – Unidade Central', 'São Paulo', 'SP')
ON DUPLICATE KEY UPDATE
  `nome_unidade` = VALUES(`nome_unidade`);

-- ETL Passo 2: Carga da dim_aluno (extração do OLTP)
INSERT INTO `dim_aluno` (`nk_aluno`, `nome_aluno`, `cpf`, `status_aluno`, `data_nascimento`)
SELECT
  pk_aluno,
  nome_aluno,
  cpf,
  status_aluno,
  data_nascimento
FROM `tb_alunos`
ON DUPLICATE KEY UPDATE
  `nome_aluno`      = VALUES(`nome_aluno`),
  `status_aluno`    = VALUES(`status_aluno`);

-- ETL Passo 3: Carga da dim_curso (combinação curso + turma + ano)
INSERT INTO `dim_curso` (`nk_curso`, `nome_curso`, `identificador_turma`, `ano_letivo`)
SELECT
  c.pk_curso,
  c.nome_curso,
  t.identificador_turma,
  t.ano_letivo
FROM `tb_cursos` c
JOIN `tb_turmas` t ON c.pk_curso = t.fk_curso
ON DUPLICATE KEY UPDATE
  `nome_curso` = VALUES(`nome_curso`);

-- ETL Passo 4: Carga da dim_tempo (datas de vencimento das mensalidades pagas)
INSERT INTO `dim_tempo` (`data_ref`, `dia`, `mes`, `nome_mes`, `trimestre`, `semestre`, `ano`)
SELECT DISTINCT
  m.data_vencimento,
  DAY(m.data_vencimento),
  MONTH(m.data_vencimento),
  CASE MONTH(m.data_vencimento)
    WHEN 1  THEN 'Janeiro'   WHEN 2  THEN 'Fevereiro' WHEN 3  THEN 'Março'
    WHEN 4  THEN 'Abril'     WHEN 5  THEN 'Maio'      WHEN 6  THEN 'Junho'
    WHEN 7  THEN 'Julho'     WHEN 8  THEN 'Agosto'    WHEN 9  THEN 'Setembro'
    WHEN 10 THEN 'Outubro'   WHEN 11 THEN 'Novembro'  WHEN 12 THEN 'Dezembro'
  END,
  QUARTER(m.data_vencimento),
  IF(MONTH(m.data_vencimento) <= 6, 1, 2),
  YEAR(m.data_vencimento)
FROM `tb_mensalidades` m
ON DUPLICATE KEY UPDATE
  `dia` = VALUES(`dia`);  -- atualização neutra; garante idempotência

-- ETL Passo 5: Carga da fato_pagamento (coração do ETL)
-- Une todas as dimensões para compor o fato financeiro
INSERT INTO `fato_pagamento`
  (`sk_tempo`, `sk_aluno`, `sk_curso`, `sk_unidade`, `nk_mensalidade`, `valor_parcela`, `status_pgto`)
SELECT
  dt.sk_tempo,
  da.sk_aluno,
  dc.sk_curso,
  1  AS sk_unidade,       -- única unidade no sistema atual
  m.pk_mensalidade,
  m.valor_parcela,
  m.status_pagamento
FROM `tb_mensalidades`           m
JOIN `tb_contratos_educacionais` c   ON m.fk_contrato    = c.pk_contrato
JOIN `tb_matriculas`             mat ON c.fk_matricula   = mat.pk_matricula
JOIN `tb_turmas`                 t   ON mat.fk_turma     = t.pk_turma
JOIN `dim_tempo`                 dt  ON m.data_vencimento = dt.data_ref
JOIN `dim_aluno`                 da  ON mat.fk_aluno     = da.nk_aluno
JOIN `dim_curso`                 dc  ON t.fk_curso       = dc.nk_curso
                                    AND t.identificador_turma = dc.identificador_turma
                                    AND t.ano_letivo           = dc.ano_letivo
ON DUPLICATE KEY UPDATE
  `status_pgto`   = VALUES(`status_pgto`),
  `valor_parcela` = VALUES(`valor_parcela`);


-- ------------------------------------------------------------
-- 4.4 Validação do ETL: SUM(OLTP) deve ser = SUM(OLAP)
-- ESTE É O CRITÉRIO ELIMINATÓRIO — os valores devem ser iguais
-- ------------------------------------------------------------

SELECT 'VALIDAÇÃO ETL — Comparação OLTP vs OLAP:' AS validacao_etl;

SELECT 'OLTP — tb_mensalidades' AS origem,   SUM(valor_parcela) AS total_valor FROM tb_mensalidades
UNION ALL
SELECT 'OLAP — fato_pagamento',              SUM(valor_parcela) AS total_valor FROM fato_pagamento;

-- Os dois valores acima devem ser iguais.
-- Se divergirem, revisar a condição de JOIN no ETL Passo 5.


-- ------------------------------------------------------------
-- 4.5 Consultas Analíticas (OLAP / BI)
-- ------------------------------------------------------------

-- Faturamento total por mês
SELECT
  dt.nome_mes,
  dt.ano,
  SUM(fp.valor_parcela) AS faturamento_total,
  COUNT(fp.sk_fato)     AS qtd_parcelas
FROM fato_pagamento fp
JOIN dim_tempo      dt ON fp.sk_tempo = dt.sk_tempo
GROUP BY dt.ano, dt.mes, dt.nome_mes
ORDER BY dt.ano, dt.mes;

-- Faturamento por curso
SELECT
  dc.nome_curso,
  dc.identificador_turma,
  SUM(fp.valor_parcela) AS faturamento_total
FROM fato_pagamento fp
JOIN dim_curso      dc ON fp.sk_curso = dc.sk_curso
GROUP BY dc.sk_curso, dc.nome_curso, dc.identificador_turma
ORDER BY faturamento_total DESC;

-- Ranking de alunos por total pago
SELECT
  da.nome_aluno,
  SUM(fp.valor_parcela)  AS total_pago,
  COUNT(fp.sk_fato)      AS qtd_parcelas
FROM fato_pagamento fp
JOIN dim_aluno      da ON fp.sk_aluno = da.sk_aluno
WHERE fp.status_pgto = 'pago'
GROUP BY da.sk_aluno, da.nome_aluno
ORDER BY total_pago DESC;


-- ============================================================
-- SEÇÃO 5 — PERFORMANCE E OTIMIZAÇÃO
-- Criação de índices estratégicos + uso de EXPLAIN
-- ============================================================

-- Índices em FKs do módulo OLTP
-- (FKs sem índice explícito causam full-scan em joins)

CREATE INDEX IF NOT EXISTS `idx_matriculas_fk_aluno`
  ON `tb_matriculas` (`fk_aluno`);

CREATE INDEX IF NOT EXISTS `idx_matriculas_fk_turma`
  ON `tb_matriculas` (`fk_turma`);

CREATE INDEX IF NOT EXISTS `idx_mensalidades_fk_contrato`
  ON `tb_mensalidades` (`fk_contrato`);

CREATE INDEX IF NOT EXISTS `idx_mensalidades_status`
  ON `tb_mensalidades` (`status_pagamento`);

CREATE INDEX IF NOT EXISTS `idx_notas_fk_matricula`
  ON `tb_notas` (`fk_matricula`);

CREATE INDEX IF NOT EXISTS `idx_notas_fk_disciplina`
  ON `tb_notas` (`fk_disciplina`);

CREATE INDEX IF NOT EXISTS `idx_faltas_fk_matricula`
  ON `tb_faltas` (`fk_matricula`);

CREATE INDEX IF NOT EXISTS `idx_contratos_fk_matricula`
  ON `tb_contratos_educacionais` (`fk_matricula`);

-- Índices no módulo OLAP (colunas mais usadas em GROUP BY / JOIN)
CREATE INDEX IF NOT EXISTS `idx_fato_sk_tempo`
  ON `fato_pagamento` (`sk_tempo`);

CREATE INDEX IF NOT EXISTS `idx_fato_sk_aluno`
  ON `fato_pagamento` (`sk_aluno`);

CREATE INDEX IF NOT EXISTS `idx_fato_sk_curso`
  ON `fato_pagamento` (`sk_curso`);

CREATE INDEX IF NOT EXISTS `idx_fato_status`
  ON `fato_pagamento` (`status_pgto`);


-- EXPLAIN — Demonstração de ganho de performance
-- Compare o plano antes e depois da criação dos índices acima.

EXPLAIN
SELECT
  a.nome_aluno,
  SUM(m.valor_parcela) AS total_pago
FROM tb_alunos                 a
JOIN tb_matriculas             mat ON a.pk_aluno      = mat.fk_aluno
JOIN tb_contratos_educacionais c   ON mat.pk_matricula = c.fk_matricula
JOIN tb_mensalidades           m   ON c.pk_contrato    = m.fk_contrato
WHERE m.status_pagamento = 'pago'
GROUP BY a.pk_aluno, a.nome_aluno
ORDER BY total_pago DESC;

-- Com os índices criados, o EXPLAIN deve mostrar "ref" ou "range"
-- em vez de "ALL" (full table scan), indicando uso eficiente dos índices.


-- ============================================================
-- SEÇÃO 6 — GOVERNANÇA E ORGANIZAÇÃO
-- ============================================================
-- ✔ Padronização: snake_case em todos os nomes
-- ✔ Scripts comentados em todas as seções
-- ✔ Script de reset: Seção 0 (DROP DATABASE + CREATE)
-- ✔ Script único de execução: este arquivo é o run_all.sql
-- ✔ Versionamento: manter no Git com tag v2.0-entrega-final
-- ============================================================

-- Resumo final da entrega
SELECT '====== SisGESC v2.0 — Entrega Final Concluída ======' AS resumo;
SELECT
  (SELECT COUNT(*) FROM information_schema.tables
   WHERE table_schema='sisgesc_v2' AND table_type='BASE TABLE') AS total_tabelas,
  (SELECT COUNT(*) FROM tb_alunos)           AS alunos,
  (SELECT COUNT(*) FROM tb_matriculas)       AS matriculas,
  (SELECT COUNT(*) FROM tb_mensalidades)     AS mensalidades,
  (SELECT COUNT(*) FROM tb_funcionarios)     AS funcionarios,
  (SELECT COUNT(*) FROM fato_pagamento)      AS registros_olap,
  (SELECT SUM(valor_parcela) FROM tb_mensalidades)  AS soma_oltp,
  (SELECT SUM(valor_parcela) FROM fato_pagamento)   AS soma_olap;

SET FOREIGN_KEY_CHECKS = 1;
COMMIT;
-- ============================================================
-- FIM DO SCRIPT — sisgesc_final.sql (run_all.sql)
-- ============================================================
