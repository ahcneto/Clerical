<%@ page import="java.sql.*" %>
<%@ page contentType="application/json; charset=UTF-8" pageEncoding="UTF-8" %>
<%!
private String jap(String s){return s==null?"":s.replace("\\","\\\\").replace("\"","\\\"").replace("\r","\\r").replace("\n","\\n").replace("\t","\\t");}
%><%
response.setHeader("Cache-Control","no-store");
String perfil=(String)session.getAttribute("usuarioPerfil");
Integer usuarioId=(Integer)session.getAttribute("usuarioId");
if(!"ADM".equals(perfil)||usuarioId==null){response.setStatus(403);out.print("{\"ok\":false,\"mensagem\":\"Acesso exclusivo para administradores.\"}");return;}
int pessoa;try{pessoa=Integer.parseInt(request.getParameter("pessoa"));}catch(Exception e){response.setStatus(400);out.print("{\"ok\":false,\"mensagem\":\"Membro inv\u00e1lido.\"}");return;}
if(pessoa==usuarioId.intValue()){response.setStatus(403);out.print("{\"ok\":false,\"mensagem\":\"Administradores n\u00e3o podem visualizar as pr\u00f3prias avalia\u00e7\u00f5es nesta tela.\"}");return;}
try(Connection c=cad.db.Database.getConnection()){
 String sql="SELECT DATE_FORMAT(a.DtAvaliacao,'%d/%m/%Y'),a.TextoAvaliacao,a.Resultado,IFNULL(a.AcaoTexto,''),IFNULL(a.AcaoResponsavel,''),IFNULL(a.AcaoStatus,''),c.Descricao,IFNULL(g.NomeSingular,'') FROM avaliacoes_pessoa a JOIN ciclos_avaliacao c ON c.IdCiclo=a.IdCiclo LEFT JOIN grupos g ON g.IdGrupo=c.Classe WHERE a.IdPessoa=? ORDER BY a.DtAvaliacao DESC,a.IdAvaliacao DESC";
 StringBuilder b=new StringBuilder("{\"ok\":true,\"avaliacoes\":[");boolean primeiro=true;
 try(PreparedStatement p=c.prepareStatement(sql)){p.setInt(1,pessoa);try(ResultSet r=p.executeQuery()){while(r.next()){if(!primeiro)b.append(',');primeiro=false;b.append("{\"data\":\"").append(jap(r.getString(1))).append("\",\"texto\":\"").append(jap(r.getString(2))).append("\",\"resultado\":\"").append(jap(r.getString(3))).append("\",\"acao\":\"").append(jap(r.getString(4))).append("\",\"responsavel\":\"").append(jap(r.getString(5))).append("\",\"status\":\"").append(jap(r.getString(6))).append("\",\"ciclo\":\"").append(jap(r.getString(7))).append("\",\"grupo\":\"").append(jap(r.getString(8))).append("\"}");}}}
 out.print(b.append("]}"));
}catch(Exception e){getServletContext().log("Erro ao carregar avaliações do perfil",e);response.setStatus(500);out.print("{\"ok\":false,\"mensagem\":\"N\u00e3o foi poss\u00edvel carregar as avalia\u00e7\u00f5es.\"}");}
%>
