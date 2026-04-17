# SisGESC - Sistema de Gestão Escolar (ERP)

O SisGESC é um projeto prático de banco de dados relacional desenvolvido como parte da avaliação da faculdade. O objetivo foi modelar o "cérebro digital" de uma instituição de ensino (focado no Ensino Fundamental II), resolvendo um problema comum: a falta de comunicação entre os setores da escola.

A estrutura foi projetada não apenas para o registro operacional (OLTP), mas com a granularidade necessária para, no futuro, alimentar dashboards de BI e modelos de Inteligência Artificial. A ideia é que o banco consiga cruzar dados de absenteísmo, notas baixas e inadimplência para prever a evasão escolar antes que ela aconteça.

## 🏗️ Estrutura e Módulos

O banco de dados integra três grandes áreas, garantindo rastreabilidade total desde a contratação de um professor até o pagamento da mensalidade pelo aluno:

* **📚 Acadêmico:** Gestão do ciclo de vida do aluno. Inclui turmas, cursos, disciplinas, matrículas, além do registro rigoroso de notas e faltas.
* **💰 Financeiro:** Criação de contratos educacionais atrelados obrigatoriamente a uma matrícula ativa, e o desdobramento de mensalidades com controle de status (Pago, Pendente, Atrasado).
* **👥 Recursos Humanos:** Cadastro de funcionários, folha de pagamento, benefícios e a entidade associativa que vincula os professores às disciplinas que eles lecionam no ano letivo.

## ⚙️ Detalhes Técnicos e Boas Práticas

O script SQL foi construído seguindo rigorosos padrões de mercado e exigências do projeto:

* **SGBD:** MySQL
* **Normalização:** Banco estruturado até a 3ª Forma Normal (3FN), eliminando redundâncias.
* **Padronização:** Uso estrito de `snake_case` e prefixos de identificação (`tb_` para tabelas, `pk_` para chaves primárias, `fk_` para estrangeiras).
* **Integridade e Constraints:** * `UNIQUE` em campos como CPF para evitar duplicidade.
  * Restrições `CHECK` para blindar regras de negócio diretamente no banco (ex: a nota final deve ser obrigatoriamente entre 0 e 10).
  * Uso de `DECIMAL(10,2)` para operações financeiras, evitando falhas de cálculo de ponto flutuante.
* **Preparação para Auditoria:** Inclusão de campos de data de criação e atualização em tabelas críticas.
