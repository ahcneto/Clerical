-- Migração necessária para inclusões de pessoas sem fornecer IdPessoa.
-- Conferência prévia no banco: sem IDs nulos, duplicados ou índices existentes.
ALTER TABLE pessoas
  MODIFY IdPessoa INT NOT NULL AUTO_INCREMENT,
  ADD PRIMARY KEY (IdPessoa);
