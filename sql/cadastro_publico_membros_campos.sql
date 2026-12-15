-- Execute uma vez se solicitacoes_membro já tiver sido criada antes destes campos.
ALTER TABLE solicitacoes_membro
  ADD COLUMN Email VARCHAR(100) NULL AFTER Fone1,
  ADD COLUMN NomeEsposa VARCHAR(100) NULL AFTER DtNascimento,
  ADD COLUMN DtNascEsposa DATE NULL AFTER NomeEsposa,
  ADD COLUMN DtCasamento DATE NULL AFTER DtNascEsposa,
  ADD COLUMN Profissao VARCHAR(100) NULL AFTER DtCasamento;
