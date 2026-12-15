-- Solicitações públicas de cadastro; execute uma vez no banco da aplicação.
CREATE TABLE IF NOT EXISTS solicitacoes_membro (
  IdSolicitacao INT NOT NULL AUTO_INCREMENT,
  Nome VARCHAR(200) NOT NULL,
  Fone1 VARCHAR(20) NOT NULL,
  Email VARCHAR(100) NULL,
  DtNascimento DATE NOT NULL,
  NomeEsposa VARCHAR(100) NULL,
  DtNascEsposa DATE NULL,
  DtCasamento DATE NULL,
  Profissao VARCHAR(100) NULL,
  IdParoquia INT NOT NULL,
  DtCadastro DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  StatusSolicitacao ENUM('PENDENTE','APROVADA','REJEITADA') NOT NULL DEFAULT 'PENDENTE',
  IdGrupoAprovado INT NULL,
  IdUsuarioAprovacao INT NULL,
  DtAprovacao DATETIME NULL,
  PRIMARY KEY (IdSolicitacao),
  KEY ix_solicitacoes_status_data (StatusSolicitacao, DtCadastro),
  KEY ix_solicitacoes_telefone (Fone1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
