<%@ page import="java.sql.*,java.time.LocalDate" %>
<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
private String cmaJson(String s){return s==null?"":s.replace("\\","\\\\").replace("\"","\\\"").replace("\r","\\r").replace("\n","\\n");}
private String cmaDigitos(String s){return s==null?"":s.replaceAll("\\D","");}
private java.sql.Date cmaData(String s){if(s==null||s.trim().isEmpty())return null;String v=s.trim();try{return java.sql.Date.valueOf(LocalDate.parse(v));}catch(Exception e){return java.sql.Date.valueOf(LocalDate.parse(v,java.time.format.DateTimeFormatter.ofPattern("d/M/uuuu")));}}
%><%
String acao=request.getParameter("acao"),perfil=(String)session.getAttribute("usuarioPerfil");
Integer usuarioId=(Integer)session.getAttribute("usuarioId");boolean adm="ADM".equals(perfil)&&usuarioId!=null;
try(Connection c=cad.db.Database.getConnection()){
 if("paroquias".equals(acao)&&"GET".equalsIgnoreCase(request.getMethod())){
  StringBuilder b=new StringBuilder("{\"ok\":true,\"paroquias\":[");boolean f=true;
  try(PreparedStatement p=c.prepareStatement("SELECT IdParoquia,Descricao,IFNULL(Regiao,''),IFNULL(Bairro,''),IFNULL(Cidade,'') FROM paroquia WHERE Descricao IS NOT NULL AND Descricao<>'' ORDER BY Regiao,Descricao");ResultSet r=p.executeQuery()){while(r.next()){if(!f)b.append(',');f=false;b.append("{\"id\":").append(r.getInt(1)).append(",\"nome\":\"").append(cmaJson(r.getString(2))).append("\",\"regiao\":\"").append(cmaJson(r.getString(3))).append("\",\"bairro\":\"").append(cmaJson(r.getString(4))).append("\",\"cidade\":\"").append(cmaJson(r.getString(5))).append("\"}");}}
  out.print(b.append("]}"));return;
 }
 if("cadastrar".equals(acao)&&"POST".equalsIgnoreCase(request.getMethod())){
  String nome=request.getParameter("nome"),telefone=request.getParameter("telefone"),email=request.getParameter("email"),nomeEsposa=request.getParameter("nomeEsposa"),profissao=request.getParameter("profissao");nome=nome==null?"":nome.trim();email=email==null?"":email.trim();nomeEsposa=nomeEsposa==null?"":nomeEsposa.trim();profissao=profissao==null?"":profissao.trim();String fone=cmaDigitos(telefone);int paroquia;LocalDate nascimento;java.sql.Date nascEsposa,casamento;
  String paroquiaEnviada=request.getParameter("paroquia");if(paroquiaEnviada==null||paroquiaEnviada.trim().isEmpty())paroquiaEnviada=request.getParameter("paroquiaId");
  try{paroquia=Integer.parseInt(paroquiaEnviada);}catch(Exception ex){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Pesquise e selecione uma paróquia antes de enviar.\"}");return;}
  try{nascimento=cmaData(request.getParameter("nascimento")).toLocalDate();}catch(Exception ex){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Informe uma data de nascimento válida.\"}");return;}
  try{nascEsposa=cmaData(request.getParameter("nascimentoEsposa"));casamento=cmaData(request.getParameter("casamento"));}catch(Exception ex){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Confira a data de nascimento da esposa e a data do casamento.\"}");return;}
  if(nome.length()<3||nome.length()>200||fone.length()<10||fone.length()>11||email.length()>100||nomeEsposa.length()>100||profissao.length()>100||nascimento.isAfter(LocalDate.now())||(nascEsposa!=null&&nascEsposa.toLocalDate().isAfter(LocalDate.now()))||(casamento!=null&&casamento.toLocalDate().isAfter(LocalDate.now()))){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Confira nome, e-mail, profissão e datas informadas.\"}");return;}
  try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM paroquia WHERE IdParoquia=?")){p.setInt(1,paroquia);try(ResultSet r=p.executeQuery()){if(!r.next()){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Paróquia não encontrada.\"}");return;}}}
  String normal="REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Fone1,'(',''),')',''),'-',''),' ',''),'.','')";
  try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM pessoas WHERE "+normal+"=? UNION ALL SELECT 1 FROM solicitacoes_membro WHERE "+normal+"=? AND StatusSolicitacao='PENDENTE' LIMIT 1")){p.setString(1,fone);p.setString(2,fone);try(ResultSet r=p.executeQuery()){if(r.next()){response.setStatus(409);out.print("{\"ok\":false,\"mensagem\":\"Já existe um membro ou cadastro pendente com este telefone.\"}");return;}}}
  try(PreparedStatement p=c.prepareStatement("INSERT INTO solicitacoes_membro(Nome,Fone1,Email,DtNascimento,NomeEsposa,DtNascEsposa,DtCasamento,Profissao,IdParoquia) VALUES(?,?,?,?,?,?,?,?,?)")){p.setString(1,nome);p.setString(2,fone);p.setString(3,email.isEmpty()?null:email);p.setDate(4,java.sql.Date.valueOf(nascimento));p.setString(5,nomeEsposa.isEmpty()?null:nomeEsposa);p.setDate(6,nascEsposa);p.setDate(7,casamento);p.setString(8,profissao.isEmpty()?null:profissao);p.setInt(9,paroquia);p.executeUpdate();out.print("{\"ok\":true}");return;}
 }
 if(!adm){response.setStatus(403);out.print("{\"ok\":false,\"mensagem\":\"Acesso exclusivo para administradores.\"}");return;}
 if("pendentes".equals(acao)&&"GET".equalsIgnoreCase(request.getMethod())){
  StringBuilder b=new StringBuilder("{\"ok\":true,\"solicitacoes\":[");boolean f=true;
  String sql="SELECT s.IdSolicitacao,s.Nome,s.Fone1,s.Email,s.DtNascimento,s.NomeEsposa,s.DtNascEsposa,s.DtCasamento,s.Profissao,s.DtCadastro,p.Descricao FROM solicitacoes_membro s LEFT JOIN paroquia p ON p.IdParoquia=s.IdParoquia WHERE s.StatusSolicitacao='PENDENTE' ORDER BY s.DtCadastro,s.IdSolicitacao";
  try(PreparedStatement p=c.prepareStatement(sql);ResultSet r=p.executeQuery()){while(r.next()){if(!f)b.append(',');f=false;b.append("{\"id\":").append(r.getInt(1)).append(",\"nome\":\"").append(cmaJson(r.getString(2))).append("\",\"telefone\":\"").append(cmaJson(r.getString(3))).append("\",\"email\":\"").append(cmaJson(r.getString(4))).append("\",\"nascimento\":\"").append(r.getDate(5)).append("\",\"nomeEsposa\":\"").append(cmaJson(r.getString(6))).append("\",\"nascimentoEsposa\":\"").append(r.getDate(7)).append("\",\"casamento\":\"").append(r.getDate(8)).append("\",\"profissao\":\"").append(cmaJson(r.getString(9))).append("\",\"dataCadastro\":\"").append(cmaJson(r.getString(10))).append("\",\"paroquia\":\"").append(cmaJson(r.getString(11))).append("\"}");}}
  out.print(b.append("]}"));return;
 }
 if("decidir".equals(acao)&&"POST".equalsIgnoreCase(request.getMethod())){
  int id;try{id=Integer.parseInt(request.getParameter("id"));}catch(Exception ex){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Solicitação inválida.\"}");return;}
  String decisao=request.getParameter("decisao");c.setAutoCommit(false);
  try{
   String nome,fone,email,nomeEsposa,profissao;java.sql.Date nasc,nascEsposa,casamento;int paroquia;
   try(PreparedStatement p=c.prepareStatement("SELECT Nome,Fone1,Email,DtNascimento,NomeEsposa,DtNascEsposa,DtCasamento,Profissao,IdParoquia FROM solicitacoes_membro WHERE IdSolicitacao=? AND StatusSolicitacao='PENDENTE' FOR UPDATE")){p.setInt(1,id);try(ResultSet r=p.executeQuery()){if(!r.next()){c.rollback();response.setStatus(404);out.print("{\"ok\":false,\"mensagem\":\"Este cadastro não está mais pendente. Atualize a lista.\"}");return;}nome=r.getString(1);fone=r.getString(2);email=r.getString(3);nasc=r.getDate(4);nomeEsposa=r.getString(5);nascEsposa=r.getDate(6);casamento=r.getDate(7);profissao=r.getString(8);paroquia=r.getInt(9);}}
   if("aprovar".equals(decisao)){
    int grupo;try{grupo=Integer.parseInt(request.getParameter("grupo"));}catch(Exception ex){c.rollback();response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Selecione um grupo para aprovar.\"}");return;}
    try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM grupos WHERE IdGrupo=? AND StatusGrupo='ATIVO' AND GrupoOperacional=1 AND ModuloMembros=1")){p.setInt(1,grupo);try(ResultSet r=p.executeQuery()){if(!r.next()){c.rollback();response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"O grupo selecionado não está disponível.\"}");return;}}}
    String normal="REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(Fone1,'(',''),')',''),'-',''),' ',''),'.','')";
    try(PreparedStatement p=c.prepareStatement("SELECT 1 FROM pessoas WHERE "+normal+"=? LIMIT 1")){p.setString(1,fone);try(ResultSet r=p.executeQuery()){if(r.next()){c.rollback();response.setStatus(409);out.print("{\"ok\":false,\"mensagem\":\"Já existe um membro cadastrado com este telefone.\"}");return;}}}
    try(PreparedStatement p=c.prepareStatement("INSERT INTO pessoas(Nome,Fone1,Email,DtNascimento,NomeEsposa,DtNascEsposa,DtCasamento,Profissao,Classe,IdParoquia,Status) VALUES(?,?,?,?,?,?,?,?,?,?,1)")){p.setString(1,nome);p.setString(2,fone);p.setString(3,email);p.setDate(4,nasc);p.setString(5,nomeEsposa);p.setDate(6,nascEsposa);p.setDate(7,casamento);p.setString(8,profissao);p.setInt(9,grupo);p.setInt(10,paroquia);p.executeUpdate();}
    try(PreparedStatement p=c.prepareStatement("UPDATE solicitacoes_membro SET StatusSolicitacao='APROVADA',IdGrupoAprovado=?,IdUsuarioAprovacao=?,DtAprovacao=NOW() WHERE IdSolicitacao=? AND StatusSolicitacao='PENDENTE'")){p.setInt(1,grupo);p.setInt(2,usuarioId);p.setInt(3,id);if(p.executeUpdate()!=1)throw new SQLException("Solicitação alterada durante aprovação.");}
   }else if("rejeitar".equals(decisao)){
    try(PreparedStatement p=c.prepareStatement("UPDATE solicitacoes_membro SET StatusSolicitacao='REJEITADA',IdUsuarioAprovacao=?,DtAprovacao=NOW() WHERE IdSolicitacao=? AND StatusSolicitacao='PENDENTE'")){p.setInt(1,usuarioId);p.setInt(2,id);if(p.executeUpdate()!=1)throw new SQLException("Solicitação alterada durante rejeição.");}
   }else{c.rollback();response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Decisão inválida.\"}");return;}
   c.commit();out.print("{\"ok\":true}");return;
  }catch(Exception ex){c.rollback();throw ex;}finally{c.setAutoCommit(true);}
 }
 response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Ação inválida.\"}");
}catch(Exception e){getServletContext().log("Erro no cadastro público de membros",e);response.setStatus(500);out.print("{\"ok\":false,\"mensagem\":\"Não foi possível processar a solicitação.\"}");}
%>
