-- phpMyAdmin SQL Dump
-- version 5.2.1
-- https://www.phpmyadmin.net/
--
-- Host: 127.0.0.1
-- Tempo de geração: 09/04/2026 às 04:47
-- Versão do servidor: 10.4.32-MariaDB
-- Versão do PHP: 8.2.12

SET SQL_MODE = "NO_AUTO_VALUE_ON_ZERO";
START TRANSACTION;
SET time_zone = "+00:00";


/*!40101 SET @OLD_CHARACTER_SET_CLIENT=@@CHARACTER_SET_CLIENT */;
/*!40101 SET @OLD_CHARACTER_SET_RESULTS=@@CHARACTER_SET_RESULTS */;
/*!40101 SET @OLD_COLLATION_CONNECTION=@@COLLATION_CONNECTION */;
/*!40101 SET NAMES utf8mb4 */;

--
-- Banco de dados: `sisgesc`
--

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_alunos`
--

CREATE TABLE `tb_alunos` (
  `pk_aluno` int(11) NOT NULL,
  `nome_aluno` varchar(120) NOT NULL,
  `data_nascimento` date NOT NULL,
  `cpf` varchar(11) NOT NULL,
  `status_aluno` varchar(20) DEFAULT 'ativo',
  `data_criacao` date NOT NULL,
  `ultima_atualizacao` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_alunos`
--

INSERT INTO `tb_alunos` (`pk_aluno`, `nome_aluno`, `data_nascimento`, `cpf`, `status_aluno`, `data_criacao`, `ultima_atualizacao`) VALUES
(1, 'Lucas Costa Souza', '2013-05-14', '83928172635', 'ativo', '2026-01-10', '2026-01-10'),
(2, 'Beatriz Costa Souza', '2012-08-22', '19283746509', 'ativo', '2026-01-10', '2026-01-10'),
(3, 'Pedro Lima', '2013-11-30', '57483920183', 'ativo', '2026-01-15', '2026-01-15'),
(4, 'Sofia Mendes', '2012-03-15', '38475610293', 'ativo', '2026-01-18', '2026-01-18'),
(5, 'Thiago Oliveira', '2013-01-10', '92837465102', 'ativo', '2026-01-20', '2026-01-20');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_beneficios`
--

CREATE TABLE `tb_beneficios` (
  `pk_beneficio` int(11) NOT NULL,
  `fk_funcionario` int(11) NOT NULL,
  `tipo_beneficio` varchar(50) NOT NULL,
  `valor_beneficio` decimal(10,2) NOT NULL,
  `data_concessao` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_beneficios`
--

INSERT INTO `tb_beneficios` (`pk_beneficio`, `fk_funcionario`, `tipo_beneficio`, `valor_beneficio`, `data_concessao`) VALUES
(1, 1, 'Plano de Saúde', 450.00, '2026-01-10'),
(2, 2, 'Vale Refeição', 600.00, '2026-01-10');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_contratos_educacionais`
--

CREATE TABLE `tb_contratos_educacionais` (
  `pk_contrato` int(11) NOT NULL,
  `fk_matricula` int(11) NOT NULL,
  `valor_total` decimal(10,2) NOT NULL,
  `data_assinatura` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_contratos_educacionais`
--

INSERT INTO `tb_contratos_educacionais` (`pk_contrato`, `fk_matricula`, `valor_total`, `data_assinatura`) VALUES
(1, 1, 12000.00, '2026-01-25'),
(2, 2, 12000.00, '2026-01-25'),
(3, 3, 12000.00, '2026-01-27'),
(4, 4, 15000.00, '2026-01-28'),
(5, 5, 12000.00, '2026-01-29');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_cursos`
--

CREATE TABLE `tb_cursos` (
  `pk_curso` int(11) NOT NULL,
  `nome_curso` varchar(100) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_cursos`
--

INSERT INTO `tb_cursos` (`pk_curso`, `nome_curso`) VALUES
(1, '8º Ano do Ensino Fundamental'),
(2, '9º Ano do Ensino Fundamental');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_disciplinas`
--

CREATE TABLE `tb_disciplinas` (
  `pk_disciplina` int(11) NOT NULL,
  `nome_disciplina` varchar(100) NOT NULL,
  `carga_horaria` int(11) DEFAULT NULL CHECK (`carga_horaria` > 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_disciplinas`
--

INSERT INTO `tb_disciplinas` (`pk_disciplina`, `nome_disciplina`, `carga_horaria`) VALUES
(1, 'Língua Portuguesa', 80),
(2, 'Matemática', 80),
(3, 'Ciências', 60),
(4, 'História', 60);

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_faltas`
--

CREATE TABLE `tb_faltas` (
  `pk_falta` int(11) NOT NULL,
  `fk_matricula` int(11) NOT NULL,
  `fk_disciplina` int(11) NOT NULL,
  `data_falta` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_faltas`
--

INSERT INTO `tb_faltas` (`pk_falta`, `fk_matricula`, `fk_disciplina`, `data_falta`) VALUES
(1, 1, 1, '2026-03-10'),
(2, 2, 3, '2026-03-12'),
(3, 4, 2, '2026-03-15');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_folha_pagamento`
--

CREATE TABLE `tb_folha_pagamento` (
  `pk_folha` int(11) NOT NULL,
  `fk_funcionario` int(11) NOT NULL,
  `mes_referencia` int(11) NOT NULL CHECK (`mes_referencia` between 1 and 12),
  `ano_referencia` int(11) NOT NULL,
  `salario_bruto` decimal(10,2) NOT NULL,
  `total_descontos` decimal(10,2) DEFAULT 0.00,
  `salario_liquido` decimal(10,2) NOT NULL,
  `data_pagamento` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_folha_pagamento`
--

INSERT INTO `tb_folha_pagamento` (`pk_folha`, `fk_funcionario`, `mes_referencia`, `ano_referencia`, `salario_bruto`, `total_descontos`, `salario_liquido`, `data_pagamento`) VALUES
(1, 1, 3, 2026, 4500.00, 520.00, 3980.00, '2026-04-05'),
(2, 2, 3, 2026, 4500.00, 520.00, 3980.00, '2026-04-05');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_funcionarios`
--

CREATE TABLE `tb_funcionarios` (
  `pk_funcionario` int(11) NOT NULL,
  `nome_funcionario` varchar(120) NOT NULL,
  `cpf` varchar(11) NOT NULL,
  `cargo` varchar(50) NOT NULL,
  `data_contratacao` date NOT NULL,
  `status_funcionario` varchar(20) DEFAULT 'ativo'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_funcionarios`
--

INSERT INTO `tb_funcionarios` (`pk_funcionario`, `nome_funcionario`, `cpf`, `cargo`, `data_contratacao`, `status_funcionario`) VALUES
(1, 'Prof. João Silva', '28374650192', 'Professor Titular', '2023-02-01', 'ativo'),
(2, 'Profa. Ana Paula', '74839201827', 'Professora Titular', '2024-02-15', 'ativo'),
(3, 'Prof. Marcos Santos', '56473829103', 'Professor Titular', '2025-11-20', 'ativo'),
(4, 'Mariana Dias', '10293847561', 'Auxiliar Administrativa', '2025-10-10', 'ativo'),
(5, 'Carlos Eduardo', '84756102938', 'Coordenador Pedagógico', '2022-01-05', 'ativo');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_matriculas`
--

CREATE TABLE `tb_matriculas` (
  `pk_matricula` int(11) NOT NULL,
  `fk_aluno` int(11) NOT NULL,
  `fk_turma` int(11) NOT NULL,
  `data_matricula` date NOT NULL,
  `status_matricula` varchar(20) DEFAULT 'ativa'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_matriculas`
--

INSERT INTO `tb_matriculas` (`pk_matricula`, `fk_aluno`, `fk_turma`, `data_matricula`, `status_matricula`) VALUES
(1, 1, 1, '2026-01-25', 'ativa'),
(2, 3, 1, '2026-01-27', 'ativa'),
(3, 2, 2, '2026-01-25', 'ativa'),
(4, 4, 2, '2026-01-28', 'ativa'),
(5, 5, 2, '2026-01-29', 'ativa');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_mensalidades`
--

CREATE TABLE `tb_mensalidades` (
  `pk_mensalidade` int(11) NOT NULL,
  `fk_contrato` int(11) NOT NULL,
  `data_vencimento` date NOT NULL,
  `valor_parcela` decimal(10,2) NOT NULL,
  `status_pagamento` varchar(20) DEFAULT 'Pendente',
  `data_pagamento` date DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_mensalidades`
--

INSERT INTO `tb_mensalidades` (`pk_mensalidade`, `fk_contrato`, `data_vencimento`, `valor_parcela`, `status_pagamento`, `data_pagamento`) VALUES
(1, 1, '2026-02-05', 1000.00, 'Pago', '2026-02-03'),
(2, 1, '2026-03-05', 1000.00, 'Pago', '2026-03-05'),
(3, 2, '2026-02-05', 1000.00, 'Pago', '2026-02-06'),
(4, 2, '2026-03-05', 1000.00, 'Atrasado', NULL),
(5, 4, '2026-02-15', 1250.00, 'Pago', '2026-02-12'),
(6, 5, '2026-02-20', 1000.00, 'Pago', '2026-02-19');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_notas`
--

CREATE TABLE `tb_notas` (
  `pk_nota` int(11) NOT NULL,
  `fk_matricula` int(11) NOT NULL,
  `fk_disciplina` int(11) NOT NULL,
  `nota_final` decimal(4,2) DEFAULT NULL CHECK (`nota_final` between 0 and 10),
  `data_avaliacao` date NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_notas`
--

INSERT INTO `tb_notas` (`pk_nota`, `fk_matricula`, `fk_disciplina`, `nota_final`, `data_avaliacao`) VALUES
(1, 1, 1, 9.50, '2026-03-30'),
(2, 2, 2, 10.00, '2026-03-30'),
(3, 3, 1, 8.00, '2026-03-30'),
(4, 4, 4, 9.00, '2026-03-30'),
(5, 5, 2, 7.50, '2026-03-30');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_professores`
--

CREATE TABLE `tb_professores` (
  `pk_professor` int(11) NOT NULL,
  `fk_funcionario` int(11) NOT NULL,
  `titulacao` varchar(50) DEFAULT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_professores`
--

INSERT INTO `tb_professores` (`pk_professor`, `fk_funcionario`, `titulacao`) VALUES
(1, 1, 'Licenciatura em Letras'),
(2, 2, 'Licenciatura em Matemática'),
(3, 3, 'Licenciatura em História');

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_turmas`
--

CREATE TABLE `tb_turmas` (
  `pk_turma` int(11) NOT NULL,
  `fk_curso` int(11) NOT NULL,
  `ano_letivo` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_turmas`
--

INSERT INTO `tb_turmas` (`pk_turma`, `fk_curso`, `ano_letivo`) VALUES
(1, 1, 2026),
(2, 2, 2026);

-- --------------------------------------------------------

--
-- Estrutura para tabela `tb_vinculos_professor_disciplina`
--

CREATE TABLE `tb_vinculos_professor_disciplina` (
  `pk_vinculo` int(11) NOT NULL,
  `fk_professor` int(11) NOT NULL,
  `fk_disciplina` int(11) NOT NULL,
  `ano_letivo` int(11) NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_general_ci;

--
-- Despejando dados para a tabela `tb_vinculos_professor_disciplina`
--

INSERT INTO `tb_vinculos_professor_disciplina` (`pk_vinculo`, `fk_professor`, `fk_disciplina`, `ano_letivo`) VALUES
(1, 1, 1, 2026),
(2, 2, 2, 2026),
(3, 3, 4, 2026);

--
-- Índices para tabelas despejadas
--

--
-- Índices de tabela `tb_alunos`
--
ALTER TABLE `tb_alunos`
  ADD PRIMARY KEY (`pk_aluno`),
  ADD UNIQUE KEY `cpf` (`cpf`);

--
-- Índices de tabela `tb_beneficios`
--
ALTER TABLE `tb_beneficios`
  ADD PRIMARY KEY (`pk_beneficio`),
  ADD KEY `fk_funcionario` (`fk_funcionario`);

--
-- Índices de tabela `tb_contratos_educacionais`
--
ALTER TABLE `tb_contratos_educacionais`
  ADD PRIMARY KEY (`pk_contrato`),
  ADD UNIQUE KEY `fk_matricula` (`fk_matricula`);

--
-- Índices de tabela `tb_cursos`
--
ALTER TABLE `tb_cursos`
  ADD PRIMARY KEY (`pk_curso`);

--
-- Índices de tabela `tb_disciplinas`
--
ALTER TABLE `tb_disciplinas`
  ADD PRIMARY KEY (`pk_disciplina`);

--
-- Índices de tabela `tb_faltas`
--
ALTER TABLE `tb_faltas`
  ADD PRIMARY KEY (`pk_falta`),
  ADD KEY `fk_matricula` (`fk_matricula`),
  ADD KEY `fk_disciplina` (`fk_disciplina`);

--
-- Índices de tabela `tb_folha_pagamento`
--
ALTER TABLE `tb_folha_pagamento`
  ADD PRIMARY KEY (`pk_folha`),
  ADD KEY `fk_funcionario` (`fk_funcionario`);

--
-- Índices de tabela `tb_funcionarios`
--
ALTER TABLE `tb_funcionarios`
  ADD PRIMARY KEY (`pk_funcionario`),
  ADD UNIQUE KEY `cpf` (`cpf`);

--
-- Índices de tabela `tb_matriculas`
--
ALTER TABLE `tb_matriculas`
  ADD PRIMARY KEY (`pk_matricula`),
  ADD KEY `fk_aluno` (`fk_aluno`),
  ADD KEY `fk_turma` (`fk_turma`);

--
-- Índices de tabela `tb_mensalidades`
--
ALTER TABLE `tb_mensalidades`
  ADD PRIMARY KEY (`pk_mensalidade`),
  ADD KEY `fk_contrato` (`fk_contrato`);

--
-- Índices de tabela `tb_notas`
--
ALTER TABLE `tb_notas`
  ADD PRIMARY KEY (`pk_nota`),
  ADD KEY `fk_matricula` (`fk_matricula`),
  ADD KEY `fk_disciplina` (`fk_disciplina`);

--
-- Índices de tabela `tb_professores`
--
ALTER TABLE `tb_professores`
  ADD PRIMARY KEY (`pk_professor`),
  ADD UNIQUE KEY `fk_funcionario` (`fk_funcionario`);

--
-- Índices de tabela `tb_turmas`
--
ALTER TABLE `tb_turmas`
  ADD PRIMARY KEY (`pk_turma`),
  ADD KEY `fk_curso` (`fk_curso`);

--
-- Índices de tabela `tb_vinculos_professor_disciplina`
--
ALTER TABLE `tb_vinculos_professor_disciplina`
  ADD PRIMARY KEY (`pk_vinculo`),
  ADD KEY `fk_professor` (`fk_professor`),
  ADD KEY `fk_disciplina` (`fk_disciplina`);

--
-- AUTO_INCREMENT para tabelas despejadas
--

--
-- AUTO_INCREMENT de tabela `tb_alunos`
--
ALTER TABLE `tb_alunos`
  MODIFY `pk_aluno` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `tb_beneficios`
--
ALTER TABLE `tb_beneficios`
  MODIFY `pk_beneficio` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `tb_contratos_educacionais`
--
ALTER TABLE `tb_contratos_educacionais`
  MODIFY `pk_contrato` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `tb_cursos`
--
ALTER TABLE `tb_cursos`
  MODIFY `pk_curso` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `tb_disciplinas`
--
ALTER TABLE `tb_disciplinas`
  MODIFY `pk_disciplina` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=5;

--
-- AUTO_INCREMENT de tabela `tb_faltas`
--
ALTER TABLE `tb_faltas`
  MODIFY `pk_falta` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `tb_folha_pagamento`
--
ALTER TABLE `tb_folha_pagamento`
  MODIFY `pk_folha` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `tb_funcionarios`
--
ALTER TABLE `tb_funcionarios`
  MODIFY `pk_funcionario` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `tb_matriculas`
--
ALTER TABLE `tb_matriculas`
  MODIFY `pk_matricula` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `tb_mensalidades`
--
ALTER TABLE `tb_mensalidades`
  MODIFY `pk_mensalidade` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=7;

--
-- AUTO_INCREMENT de tabela `tb_notas`
--
ALTER TABLE `tb_notas`
  MODIFY `pk_nota` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=6;

--
-- AUTO_INCREMENT de tabela `tb_professores`
--
ALTER TABLE `tb_professores`
  MODIFY `pk_professor` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- AUTO_INCREMENT de tabela `tb_turmas`
--
ALTER TABLE `tb_turmas`
  MODIFY `pk_turma` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=3;

--
-- AUTO_INCREMENT de tabela `tb_vinculos_professor_disciplina`
--
ALTER TABLE `tb_vinculos_professor_disciplina`
  MODIFY `pk_vinculo` int(11) NOT NULL AUTO_INCREMENT, AUTO_INCREMENT=4;

--
-- Restrições para tabelas despejadas
--

--
-- Restrições para tabelas `tb_beneficios`
--
ALTER TABLE `tb_beneficios`
  ADD CONSTRAINT `tb_beneficios_ibfk_1` FOREIGN KEY (`fk_funcionario`) REFERENCES `tb_funcionarios` (`pk_funcionario`);

--
-- Restrições para tabelas `tb_contratos_educacionais`
--
ALTER TABLE `tb_contratos_educacionais`
  ADD CONSTRAINT `tb_contratos_educacionais_ibfk_1` FOREIGN KEY (`fk_matricula`) REFERENCES `tb_matriculas` (`pk_matricula`);

--
-- Restrições para tabelas `tb_faltas`
--
ALTER TABLE `tb_faltas`
  ADD CONSTRAINT `tb_faltas_ibfk_1` FOREIGN KEY (`fk_matricula`) REFERENCES `tb_matriculas` (`pk_matricula`),
  ADD CONSTRAINT `tb_faltas_ibfk_2` FOREIGN KEY (`fk_disciplina`) REFERENCES `tb_disciplinas` (`pk_disciplina`);

--
-- Restrições para tabelas `tb_folha_pagamento`
--
ALTER TABLE `tb_folha_pagamento`
  ADD CONSTRAINT `tb_folha_pagamento_ibfk_1` FOREIGN KEY (`fk_funcionario`) REFERENCES `tb_funcionarios` (`pk_funcionario`);

--
-- Restrições para tabelas `tb_matriculas`
--
ALTER TABLE `tb_matriculas`
  ADD CONSTRAINT `tb_matriculas_ibfk_1` FOREIGN KEY (`fk_aluno`) REFERENCES `tb_alunos` (`pk_aluno`),
  ADD CONSTRAINT `tb_matriculas_ibfk_2` FOREIGN KEY (`fk_turma`) REFERENCES `tb_turmas` (`pk_turma`);

--
-- Restrições para tabelas `tb_mensalidades`
--
ALTER TABLE `tb_mensalidades`
  ADD CONSTRAINT `tb_mensalidades_ibfk_1` FOREIGN KEY (`fk_contrato`) REFERENCES `tb_contratos_educacionais` (`pk_contrato`);

--
-- Restrições para tabelas `tb_notas`
--
ALTER TABLE `tb_notas`
  ADD CONSTRAINT `tb_notas_ibfk_1` FOREIGN KEY (`fk_matricula`) REFERENCES `tb_matriculas` (`pk_matricula`),
  ADD CONSTRAINT `tb_notas_ibfk_2` FOREIGN KEY (`fk_disciplina`) REFERENCES `tb_disciplinas` (`pk_disciplina`);

--
-- Restrições para tabelas `tb_professores`
--
ALTER TABLE `tb_professores`
  ADD CONSTRAINT `tb_professores_ibfk_1` FOREIGN KEY (`fk_funcionario`) REFERENCES `tb_funcionarios` (`pk_funcionario`);

--
-- Restrições para tabelas `tb_turmas`
--
ALTER TABLE `tb_turmas`
  ADD CONSTRAINT `tb_turmas_ibfk_1` FOREIGN KEY (`fk_curso`) REFERENCES `tb_cursos` (`pk_curso`);

--
-- Restrições para tabelas `tb_vinculos_professor_disciplina`
--
ALTER TABLE `tb_vinculos_professor_disciplina`
  ADD CONSTRAINT `tb_vinculos_professor_disciplina_ibfk_1` FOREIGN KEY (`fk_professor`) REFERENCES `tb_professores` (`pk_professor`),
  ADD CONSTRAINT `tb_vinculos_professor_disciplina_ibfk_2` FOREIGN KEY (`fk_disciplina`) REFERENCES `tb_disciplinas` (`pk_disciplina`);
COMMIT;

/*!40101 SET CHARACTER_SET_CLIENT=@OLD_CHARACTER_SET_CLIENT */;
/*!40101 SET CHARACTER_SET_RESULTS=@OLD_CHARACTER_SET_RESULTS */;
/*!40101 SET COLLATION_CONNECTION=@OLD_COLLATION_CONNECTION */;
