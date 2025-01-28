<%
// last update use dtl() instead of index.jsp
//20230320 value='' for radio issue fix SR20343
//20230310 change to system.Data=ifnull(Data,0) in getNewNo()
//2019/3/18 use title for field description
//2019/3/15 add File type
//2018/11/6 change to 20/download.jsp in autoLink
// 2018/10/31 add control type time
//2012-11-21
%>
<%@page import="java.io.*"%>
<%@page import="java.net.*"%>
<%@page import="java.sql.*"%>
<%@page import="java.text.*"%>
<%@page import="java.util.*"%>
<%@page import="javax.activation.*"%>
<%@page import="javax.mail.*"%>
<%@page import="javax.mail.internet.*"%>
<%@page import="javax.naming.*"%>
<%@page import="javax.sql.*"%>
<%-- @page import="jxl.*" --%>
<%-- @page import="jxl.write.*" --%>
<%@page import="org.apache.commons.io.comparator.*"%>
<%//16960010
  request.setCharacterEncoding("utf-8");
  //request.setCharacterEncoding("utf-8");
  //session.setMaxInactiveInterval(20*60);
%>
<%@include file="funlibdb.jsp"%>
<%!
String autoupdate(Statement stmt, Statement stmtM) throws Exception{
  {
      ResultSet rs = stmt.executeQuery( "select lcdata from system where (id like 'mytop.sql%') order by data" );
      while( rs.next() ){
        String sql = dbDecodeS(rs.getString( "lcdata" ));
        //out.println( sql + "<br>" );
        try{
          int cnt = stmtM.executeUpdate( sql );
          //out.println( cnt + " processed. <br>" );
        } catch(Exception ee){}
      }
  }
  return "";
}
String getIPAddr(javax.servlet.http.HttpServletRequest request) throws Exception{
  String ip = request.getHeader("X-FORWARDED-FOR");
  if (ip == null || "".equals(ip)) {
    ip = request.getRemoteAddr();
  }
  return ip;
}
    public int IDONLY = 1;
    public int NAMEONLY = 2;
    public int IDNAME = 3;
    public int NAMEID = 4;
//public String wdays[] = {"","（月曜日）","（火曜日）","（水曜日）","（木曜日）","（金曜日）","（土曜日）","（日曜日）"};
public String wdays[] = {"","月","火","水","木","金","土","日"};
   public  String getNames(Statement stmt, String tn, String pids ) throws Exception {
        String ids[] = pids.split( ";" );
        String names = "";
        
        for( int i = 0; i < ids.length; i++ ){
          String n = getString(stmt, "select name from " +  tn + " where id = '" + ids[i] + "'" );
          if(!"".equals(ids[i])){
            names += ";" + ("".equals( n )?ids[i]:n);
          }
        }
        return names;
    }


String addtag(String s) throws Exception{
  if( s == null ) return null;
  String ss[] = s.split("&#10;");
  String ret = "";
  for( int i = 0; i < ss.length; i++ ){
    ret += addtag(ss[i], "http://") + "<br>";
  }
  return ret;
}

String addtag(String s, String mark) throws Exception{
  s = s.replaceAll( "&#12288;","&#32;" );
  String ss[] = s.split( "&#32;" );
  String ret = "";
  for( int i = 0; i < ss.length; i++ ){
    if( ss[i].startsWith( "http&#58;&#47;&#47;" ) ){
      ret += "&nbsp;<a target=_blank href=" + ss[i] + ">" + ss[i] + "</a>&#32;";
    } else {
      ret += ss[i] + "&#32;";
    }
  }
  if( ret.contains( "SR" ) ){
    ss = ret.split( "SR");
    ret = ss[0];
    for( int i = 1; i < ss.length; i++){
     if( ss[i].length()>4){
      String id = ss[i].substring(0, 4);
      if( id.matches( "\\d\\d\\d\\d" ) ){
        ret += "<a target=_blank href=/20/index.jsp?tn=sr2&id="+id+ ">SR" + id + "</a>";
        ss[i] = ss[i].substring(4);
      } else {
        ret += "SR";
      }
     }
     ret += ss[i];
    }
  }
  if( ret.contains( "DL" ) ){
    ss = ret.split( "DL");
    ret = ss[0];
    for( int i = 1; i < ss.length; i++){
     if( ss[i].length()>5){
      String id = ss[i].substring(0, 5);
      if( id.matches( "\\d\\d\\d\\d\\d" ) ){
        ret += "<a target=_blank href=/20/download.jsp?id="+id+ ">DL" + id + "</a>";
        ss[i] = ss[i].substring(5);
      } else {
        ret += "DL";
      }
     }
     ret += ss[i];
    }
  }
  return ret;
}
boolean checkUrl(String surl) throws Exception{
  try{
    URL url = new URL( surl );
    BufferedReader br2 = new BufferedReader(new InputStreamReader(url.openStream(), "UTF-8"));
    br2.close();
    return true;
  }catch(Exception ee){
    return false;
  }
}
String executeUrl(String surl) throws Exception{
  String ret = "";
        try{
          URL url = new URL( surl );
          BufferedReader br2 = new BufferedReader(new InputStreamReader(url.openStream(), "UTF-8"));
          String b;
          while( (b = br2.readLine() ) != null ) {
            ret += b;
          }
          br2.close();
          //ret += " done ";
        }catch(Exception ee){
          ret += surl+ ":" + ee + "<br>";
        }
  return ret;
}
int executeUpdate( Statement stmt, String s ) throws Exception{
    try{
      return stmt.executeUpdate(s);
    } catch( Exception e ){
      return -1;
    }
}
String getControlCnfm(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, 0, "", true, false, false, "");
}
String getControl(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, 0, "", false, false, false, "");
}
String getControl(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl, int ct, boolean bMust) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, ct, "", false, bMust, false, "");
}
String getControl(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl, int ct) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, ct, "", false, false, false, "");
}
String getControl(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl, int ct, String mv) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, ct, mv, false, false, false, "");
}
String getControl(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl, int ct, String mv, boolean bMust) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, ct, mv, false, bMust, false, "");
}
String getControl(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl, int ct, String mv, boolean bConfirm, boolean bMust) throws Exception{
  return getControl12(csize, tn, id, cn, v, bRO, lbl, ct, mv, bConfirm, bMust, false, "");
}
Statement stmttemp;
String getControl12(int csize, String tn, String id, String cn, String v, boolean bRO, String lbl, int ct, String mv, boolean bConfirm, boolean bMust, boolean bFApp, String cntitle) throws Exception{
  String ret = "";//+ct+":"+Types.TIMESTAMP;
  String jfun = bConfirm?"chcnfm":"ch";
  if( lbl == null ) lbl = ""; else lbl = lbl.trim();
  boolean bListView = "".equals(lbl);
  ret+="<div class=field";
  boolean bList = cn.toLowerCase().endsWith("id") && !cn.equals("loginid") || cn.endsWith( "Tag");
  boolean bMst = cn.toLowerCase().endsWith("id") && !cn.equals("loginid");
  String lbltext = lbl;
  //boolean hasLov = "accessright".equals(cn); // in future, use system setting
  String lovs = getString(stmttemp, "select name from system where id='"+tn+"."+cn+".LoV'");
  String lovsql = getString(stmttemp, "select lcdata from system where id='"+tn+"."+cn+".LoV'");
  boolean hasLov = !"".equals(lovs) || !"".equals(lovsql);
  String[] lov = null, lovName = null;
  boolean bSkyPopup = false;
  String skyTable = ""; 
  if( hasLov ){
   if( lovs.startsWith("tn.") ){
    bSkyPopup = true;
    skyTable = lovs.replaceAll("tn.", "");
    hasLov = false; // switch to sky popup
   } else {
    if("".equals(lovsql)){
	    lov = lovs.split(";");
	    lovName = getString(stmttemp, "select sdata from system where id='"+tn+"."+cn+".LoV'").split(";");
    }else{
	    lov = getString(stmttemp, "select concat(';',group_concat(s.id separator ';')) from ("+lovsql+") s ").split(";");
	    lovName = getString(stmttemp, "select concat(';',group_concat(s.id separator ';')) from ("+lovsql+") s ").split(";");
    }
   }
  } if( "accessright".equals(cn) ){
    hasLov = true;
    String[] lov1 = {"", "R", "MYDATA" ,"VIEW"}; 
    String[] lovName1 = {"照会不可", "編集", "自分データのみ", "照会"};
    lov = lov1; lovName = lovName1;
  } else if( "IsAvailable".equals(cn) ){
    String[] lov1 = {"1", "-1"}; 
    String[] lovName1 = {"使用可", "使用不可"};
    lov = lov1; lovName = lovName1;
  }
  if(!"".equals(lbl) && bMst && !"".equals(v)){
    String mtn = cn.substring(0, cn.length()-2);
    lbl = "<a href=/20/rrms.jsp?tn="+mtn+"&id="+v+" target=_blank title='"+mv+"'>"+lbl+"</a>:";//+mv;
    lbltext = mv;
    //lbl = "<a href='javascript:void(0);' onclick=\"dtl('"+mtn+"','"+v+"');\" target=_blank title='"+mv+"'>"+lbl+"</a>:"; //+mv;
  }
  if( csize <= 300 && !bRO && bList ) ret += " onmouseout=\"javascript:hide('div"+cn+"_"+id+"');\"";
  ret += "><div class='lbl must"+bMust+"'><div class=lbl title=\""+lbltext+"\" id='divlbl_"+cn+"_"+id+"' style='float:left;'>"+lbl;
  //if( !"".equals(lbl) ) ret+=":";
  ret += "</div>";
  if( "".equals(cntitle) )  // title has to be cn when the data is updated. 
    cntitle = cn;
  if( !bRO && csize > 300 && !bList ){  // for list, always use two steps display, no lbl means from list
    ret +="</div>";
    ret += ( "<textarea class='txt"+tn.replaceAll(" ", "_")+"' id='"+cn+"_"+id+"'");
    if( bRO ){
      ret += " readonly";
    } else {
      if(bMust && !bMst) ret += " required onblur=\"javascript:if(event.target.value=='') event.target.focus();divmsg.innerHTML='please input value.';\"";
      ret += ( " onchange=\""+jfun+"('"+tn+"','"+id+"','"+cn+"_"+id+"');\" name=\"" + cn+"\" title=\"" + cntitle+"\" " );
    }
    ret += ( ">" + v + "</textarea>");
  } else if( cn.endsWith( "File" ) ){
    ret += "</div><iframe style='border:none;width: 280px;height: 180px;' src='filefield.jsp?tn="+tn+"&fn="+cn+"&id="+id+"&m="+(bRO?"ro":"edit")+"'></iframe>";
  } else if( hasLov ){
    ret += "</div><select "+(bRO?"disabled":"")+" id="+cn+"_"+id+" ";
    ret += " onchange=\""+jfun+"('"+tn+"','"+id+"','"+cn+"_"+id+"');\" name=\"" + cn+"\" title=\"" + cntitle;
    ret += "\">";
    for( int i = 0; i < lov.length; i++){
      ret += "<option "+(lov[i].equals(v)?"selected":"")+" value="+lov[i]+">"+lovName[i]+"</option>";
    }
    ret += "</select>";
  } else if( cn.startsWith( "Is" ) ){
    if( lov == null ){
      String[] lov1 = {"","1","0"};
      String[] lovName1 = {"Unknown","Yes","No"};
      lov = lov1; lovName = lovName1;
    }
    if( v == null  ) v = lov[0];
    ret += "</div><div>";
    ret += "<input type=hidden id='" + cn + "_" + id
        + "' value='"+v+"' name=\""+cn+"\" title=\""+cntitle+"\">";
    for( int i = 0; i < lov.length; i++ ){
      ret += "<input type=radio name='rd"+cn+"_"+id+"' value='"+lov[i]+"' "+(lov[i].equals(v)?"checked":"")
          + (bRO?" readonly":"")
          + " onchange=\"document.getElementById('"+cn+"_"+id+"').value="+lov[i]
          + ";ch('"+tn+"','"+id+"','"+cn+"_"+id+"');\"> " + lovName[i];
    }
/*
    ret += "<input type=radio name='rd"+cn+"_"+id+"' value=0 "+("0".equals(v)?"checked":"") + (bRO?" readonly":"")
        + " onchange=\"document.getElementById('"+cn+"_"+id+"').value=0;ch('"+tn+"','"+id+"','"+cn+"_"+id+"');\">No; ";
      ret += "<input type=radio name='rd"+cn+"_"+id+"' value='' "+("".equals(v)?"checked":"") + (bRO?" readonly":"")
        + " onchange=\"document.getElementById('"+cn+"_"+id+"').value='-1';ch('"+tn+"','"+id+"','"+cn+"_"+id+"');\">未入力; ";
*/
    ret += "</div>";
  } else {  // for normal input control
    ret +="</div>";
    String intype="text";
    if(!bRO && (cn.endsWith("Time") )) intype="datetime-local";
    else if(!bRO && cn.endsWith("time") ) intype="time";
    else if(!bRO && (cn.endsWith("date") || cn.endsWith("Date") || cn.endsWith("On") || Types.TIMESTAMP == ct || Types.DATE == ct )) intype="Date";
    else if( !bRO && cn.endsWith( "color" ) ) intype ="color";
    else if( cn.startsWith( "Is" ) ){  // user radio box
      intype = "checkbox";
    } else if( ct ==  Types.INTEGER || ct == Types.FLOAT || ct == Types.DOUBLE || ct == Types.REAL) intype = "number";
    //else if( cn.equals("password") ) intype = "password";
   if( bRO && "text".equals(intype) ){
       if(cn.endsWith( "Id" ))
           ret += "<div class='divro ro"+ct+"'><a target=_blank href=/20/?tn="
               +(v.startsWith("P") ? "RRMSprod" : 
                 v.startsWith("M")? "RRMSelement" : 
                 v.startsWith("S") ? "RRMSsub" :
                 cn.replace("Id",""))+"&kw=&cn=id&v="+v+">"+v+"</a></div>";
       else
           ret += "<div class='divro ro"+ct+"'>"+v+"</div>";
   } else {
    ret += ( "<div "+(bSkyPopup?
"class=sky":"")+"><"+(csize > 300 ? "textarea":"input")+" class='t"+csize+" txt"+tn.replaceAll(" ", "_")+"' type="+intype+" id='"+cn+"_"+id+"'");
    if( intype.equals("checkbox") ){
      ret+= "1".equals(v)?" checked":"";
      if( bRO ) ret += " disabled";
    }
    boolean bPopup = false;
    if( bRO) {
      ret += ( " readonly " );
    } else if( bMst ){
      ret += (" autocomplete=off onfocus=\"listdown('"+tn+"','"+cn+"',event.target, '"+id+"')\" onclick=\"listdown('"+tn+"','"+cn+"',event.target, '"+id+"')\" onkeyup=\"listdown('" + tn + "','" + cn + "',event.target, '" + id + "')\"");
      bPopup = true;
    } else if( cn.endsWith("Tag") ){ 
      ret += (" autocomplete=off onfocus=\"listdown('"+tn+"','"+cn+"',event.target, '"+id+"')\" onclick=\"listdown('"+tn+"','"+cn+"',event.target, '"+id+"')\" onkeyup=\"listdown('" + tn + "','" + cn + "',event.target, '" + id + "')\"");
      bPopup = true;
    }
    if(bMust && !bMst) ret += " onblur=\"javascript:if(event.target.value=='') event.target.focus();divmsg.innerHTML='please input value.';\"";
    ret += " onchange=\""+jfun+"('"+tn+"','"+id+"','"+cn+"_"+id+"');\" name=\"" + cn+"\" title=\"" + cntitle;
    //if( bMst ) ret += ": " + mv;
    ret += ("\" " );
    if( csize <=300 )
    	ret += ( " value='" +encodeHTML(v)+"'>" );
    else
    	ret += ( " >"+encodeHTML(v)+"</textarea>" );
    if( !bRO && bPopup)  ret += ("<br><div id=\"div"+cn+"_"+id+"\" class=pop onmouseover=\"javascript:show('div"+cn+"_"+id+"');\" onmouseout=\"javascript:hide('div"+cn+"_"+id+"');\" style='display: none;' onbbblur=\"hide('div"+cn+"_"+id+"');\"></div>");
    if( !bRO && bSkyPopup ) ret += "<input type=button value=検索 onclick=\"skylistdown('" + tn + "','" + skyTable + "Id',"+cn+"_"+id+", '" + id + "');\"><br><div id=\"div"+cn+"_"+id+"\" class=pop onmouseover=\"javascript:show('div"+cn+"_"
      +id+"');\" onmouseout=\"javascript:hide('div"+cn+"_"+id+"');\" style='display: none;' onbbblur=\"hide('div"+cn+"_"+id+"');\"></div>";
    ret += "</div>";
   } // end of if bRO
  }
  String checkvalue = getString( stmttemp, "select sdata from system where id='"+tn+"."+cn+".check'");
  if (!"".equals(checkvalue)) 
    ret +="<span id='lbl_"+cn+"_"+id+"' class='lbl_msg'>"+checkvalue.replace("%value%",encodeHTML(v))+"</span>";
  else
    ret +="<span id='lbl_"+cn+"_"+id+"' class='lbl_msg'>"+mv+"</span>";
  // add field approve line
  if(bFApp) ret += "<br><span><img src=/img/blank.jpg onload=\"sethtmlW('fapp.jsp','tn="+tn+"&cn="+cn+"&id="+id+"',this.parentElement);\" /></span>";
  ret+=( "</div>" );
  return ret;
}
String getAccessRight( Statement stmt, String tn, String userid ) throws Exception{
 String roles = getRoles( stmt, userid );
 if( roles.contains( ";admin;" ) ){
  if(userid.indexOf("@honeycomb-tr.com")<0 && "DC".equals(tn.substring(0,2))) return "F";
  else return "R";
 }
  String ret;
  ResultSet rs = stmt.executeQuery( "select accessright from accessright a inner join userrole r on r.roleid = a.roleid inner join user u on u.id = r.userid where objectid = '" + tn + "' and r.userid = '" + userid + "' and a.accessright = 'R'" );
  //String ret = "";
  if( rs.next() ){
    ret = rs.getString( 1 );
    return ret == null?"":ret;
  }
  rs = stmt.executeQuery( "select accessright from accessright a inner join userrole r on r.roleid = a.roleid inner join user u on u.id = r.userid where objectid = '" + tn + "' and r.userid = '" + userid + "' and a.accessright is not null and a.accessright != 'R' and a.accessright != '' order by a.accessright" );
  //String ret = ";";
  if( rs.next() ){
    ret = rs.getString( 1 );
    return ret == null?"":ret;
  }
  String sql = "select accessright from accessright a where objectid = '" + tn + "' and (a.roleid = 'guest'"
    +(userid.endsWith("honeycomb-tr.com")?"  or a.roleid='honeycomb' ":"")
    +") order by a.accessright";
  rs = stmt.executeQuery( sql);
  if( rs.next() ){
    ret = rs.getString( 1 );
    return ret == null?"":ret;
  }
  throw new Exception("no access to "+ tn+" defined for "+userid+" as "+roles+"." );
  //return ret;
}

String getRoles( Statement stmt, String userid ) throws Exception{
  ResultSet rs = stmt.executeQuery( "select ur.roleid from `userrole` ur inner join `user` u on ur.userid = u.id where ur.userid = '" + userid + "'" );
  String ret = ";guest;" + (userid.endsWith("honeycomb-tr.com")?"honeycomb;":"");
  while( rs.next() ){
    ret += rs.getString( 1 ) + ";";
  }
  return ret.toLowerCase();
}

String getStrings( Statement stmt, String sql ) throws Exception{
  ResultSet rs = stmt.executeQuery( sql );
  String ret = ";";
  while( rs.next() ){
    ret += rs.getString( 1 ) + ";";
  }
  return ret;
}
String getStringsShort( Statement stmt, String sql ) throws Exception{
  ResultSet rs = stmt.executeQuery( sql );
  String ret = ";";
  while( rs.next() ){
    String s = rs.getString( 1 );
    if(!ret.contains(";"+s+";") ) ret += s + ";";
  }
  return ret;
}
String getAccessRight( Statement stmt, String tn, String id, String cname, String userid ) throws Exception{
  
  ResultSet rs = stmt.executeQuery( "select accessright from accessright a inner join userrole r on r.roleid = a.roleid where objectid like '" + tn + ".%;" + cname + ";%' and r.userid = '" + userid + "' order by a.accessright" );
  String ret = ";";
  while( rs.next() ){
      ret += rs.getString( 1 ) + ";";
  }
  if( ret.equals(";") ) return getAccessRight( stmt,tn,id,userid);
  else return ret;  
}
String getAccessRight( Statement stmt, Statement stmtM, String tn, String id, String cname, String userid ) throws Exception{
  
  ResultSet rs = stmt.executeQuery( "select accessright, wstr from accessright a inner join role r on r.id = a.roleid where objectid like '" + tn + ".%;" + cname + ";%' and r.name = '" + userid + "' order by a.accessright" );
  String ret = ";";
  while( rs.next() ){
    String wstr = rs.getString("wstr");
    wstr = wstr.replaceAll( "%id%", id );
    if( 1==getInt(stmtM, "select " + wstr)){
      ret += rs.getString( 1 ) + ";";
    }
  }
  return ret;  
}

String getAccessRight( Statement stmt, String tn, String id, String userid ) throws Exception{
  String a = getAccessRight( stmt, tn, userid );
  if( a.contains( "R" ) ){
    return "R";
  } else if( a.contains( "VIEW" ) ){
    return "VIEW";
  } else if( a.contains( "MYCOMPANY" ) ){
   if( id == null ){ // data creation
      return "R";
   } else {
    String sql = "select t.id from `" + tn + "` t inner join user u on t.CustomerId = u.CustomerId where t.id = '" + id + "' and u.id = '" + userid + "'";
    String rid = getString(stmt, sql);
    if( "".equals(rid) ) rid = getString(stmt, "select t.id from `" + tn + "Query` t inner join user u on t.CustomerId = u.CustomerId where t.id = '" + id + "' and u.id = '" + userid + "'");
    if( id.equals( rid ) ){
      return "R";
    } else {
      throw new Exception( userid + "has no access right for " + tn + "." + id + " rid: " + rid + " a:" + a + " sql: " + sql);
    }
   }
  } else if( a.contains( "MYOFFICE" ) ){
   if( id == null ){ // data creation
      return "R";
   } else {
    String sql = "select t.id from `" + tn + "` t inner join user u on t.OfficeId = u.OfficeId where t.id = '" + id + "' and u.id = '" + userid + "'";
    String rid = getString(stmt, sql);
    if( "".equals(rid) ) rid = getString(stmt, "select t.id from `" + tn + "Query` t inner join user u on t.OfficeId = u.OfficeId where t.id = '" + id + "' and u.id = '" + userid + "'");
    if( id.equals( rid ) ){
      return "R";
    } else {
      throw new Exception( userid + "has no access right for " + tn + "." + id + " rid: " + rid + " a:" + a + " sql: " + sql);
    }
   }
  } else if( a.contains( "MYDATA" ) ){
   if( id == null ){ // data creation
      return "R";
   } else {
    String sql = "select id from `" + tn + "` where id = '" + id + "' and createby = '" + userid + "'";
    String rid = getString(stmt, sql);
    if( id.equals( rid ) ){
      return "R";
    } else {
      throw new Exception( userid + "has no access right for " + tn + "." + id + " rid: " + rid + " a:" + a + " sql: " + sql);
    }
   }
  } else {
    throw new Exception( userid + "has no access right for " + tn + "." + id + " a:" + a );
  }
}

String getListCondition( Statement stmt, String tn, String userid ) throws Exception{
  String a = getAccessRight( stmt, tn, userid );
  if( a.contains( "R" ) || a.contains( "VIEW" ) ){
    return " true ";
  } else if( a.contains( "MYDATA" ) ){
    return " createby = '" + userid + "' ";
  } else if( a.contains( "MYOFFICE" ) ){
    return " OfficeId = '" + getString(stmt,"select OfficeId from user where id ='" +userid + "' ") + "'";
  } else if( a.contains( "MYCOMPANY" ) ){
    return " customerId = '" + getString(stmt,"select CustomerId from user where id ='" +userid + "' ") + "'";
  } else 
    return " false ";
}

public String getLikeStr(Statement stmt, String tn, String kw)throws Exception{
  if( "".equals(kw)) return "true";
  return getLikeStr(stmt, tn, kw, false);
}
public String getDispColNames(Statement stmt, String tn)throws Exception{
  ResultSetMetaData rsmd = stmt.executeQuery("select * from `"+tn+"` limit 0" ).getMetaData();
  String ret = "";
  for( int i = 1; i <= rsmd.getColumnCount(); i ++ ){
    String cn = rsmd.getColumnName(i);
    if( "info".equals(cn) ) break;
    if( i > 1 ) ret+= " , ";
    ret += "`" + cn + "`";
  }
  return ret;
}
public String getColNames(Statement stmt, String tn)throws Exception{
  String nocopyfields = getString(stmt, "select sdata from system where id = '" + tn + ".nocopyfields'" );
  ResultSetMetaData rsmd = stmt.executeQuery("select * from `"+tn+"` limit 0" ).getMetaData();
  String ret = "";
  for( int i = 2; i <= rsmd.getColumnCount(); i ++ ){
    String cn = rsmd.getColumnName(i);
    if( nocopyfields.contains(";"+cn+";") ){
    } else {
      if( i > 2 ) ret+= " , ";
      ret += "`" + cn + "`";
    }
  }
  return ret;
}
public String getLikeStrAnd(Statement stmt, String tn, String kw, int first)throws Exception{
  return getLikeStrAnd(stmt,tn,kw,false, first);
}
public String getLikeStrAnd(Statement stmt, String tn, String kw)throws Exception{
  return getLikeStrAnd(stmt,tn,kw,false);
}
public String getLikeStrAnd(Statement stmt, String tn, String kw, boolean exact)throws Exception{
  return getLikeStrAnd(stmt, tn, kw, exact, 1);
}
public String getLikeStrAnd(Statement stmt, String tn, String kw, boolean exact, int first)throws Exception{
  if( "".equals(kw)) return "true";
  if( "SOrderQuery".equals(tn) ) return " (remarks like '%"+kw+"%' or name like '%"
    +kw+"%' or customer like '%"+kw+"%' or contact  like '%"+kw+"%')";
  ResultSet rs = stmt.executeQuery("select * from `"+tn+"` limit 0" );
  ResultSetMetaData rsmd = rs.getMetaData();
  kw = kw.replaceAll("ã€€"," ");
  if( exact ) return getLikeStr(rsmd, kw, !exact, first);
  else {
   String kk[] = kw.split( " " );
   String ret = "(";
   for( int i = 0; i < kk.length; i++ ){
    if( i > 0 ) ret += ") and (";
    ret += getLikeStr(rsmd,kk[i],!exact, first);
   }
   ret += ")";
   return ret;  
  }
}
public String getLikeStr(Statement stmt, String tn, String kw, boolean bLike)throws Exception{
  if( "".equals(kw)) return "true";
//社内用備考欄 / 案件名称 / 顧客会社名 / 顧客担当者
  if( "SOrderQuery".equals(tn) ) return " (remarks like '%"+kw+"%' and name like '%"
    +kw+"%' and customer like '%"+kw+"%' and contact  like '%"+kw+"%')";
  ResultSet rs = stmt.executeQuery("select * from `"+tn+"` limit 0" );
  return getLikeStr(rs.getMetaData(), kw, bLike);
}
public String getLikeStr(ResultSetMetaData rsmd, String kw, boolean bLike)throws Exception{
  return getLikeStr(rsmd, kw, bLike, 1); 
}
public String getLikeStr(ResultSetMetaData rsmd, String kw, boolean bLike, int first)throws Exception{
  if( "".equals(kw)) return "true";
  String wstr = "(";
  for( int i = first; i <= rsmd.getColumnCount(); i ++ ){
    String cn = rsmd.getColumnName(i);
    if( i > first ) wstr += " or ";
    if( bLike) wstr += "`" + cn + "` like '%" + kw + "%'";
    else wstr += "trim(`" + cn + "`) = '" + kw + "'";
  }
  return wstr + ")";
}

String getLanguage(HttpServletRequest request, HttpSession session){
  String ret = (String)session.getAttribute("language");
  if( ret == null ) ret = getCookie(request, "language");
  if( ret == null ){
    String ls[] = request.getHeader( "Accept-Language" ).split(";");
    for( int i = 0; i < ls.length; i++ ){
      if( ls[i].contains( "zh" ) ){
        ret = "chinese";
        break;
      } else if( ls[i].contains( "ja" ) ){
        ret = "japanese";
        break;
      } 
    }
  }
  if( ret != null ) session.setAttribute( "language", ret );
  return ret;
}

  public String markup( String str, String s) throws Exception{
    if( s == null || "".equals( s ) || str == null )
      return str;
    else {
      s = s.trim().replaceAll( "ÃƒÂ£Ã¢â€šÂ¬Ã¢â€šÂ¬", " " );
      String ss[] = s.split( " " );
      for( int i = 0; i < ss.length; i++ ){
        if(!ss[i].trim().equals("") ) str = str.replaceAll( ss[i], "<span class=ms>" + ss[i] + "</span>" );
      }
      return str;
    }
  }

   public String encodeHTML(String str) 
   {
        if (str == null) return null;
        StringBuffer sb = new StringBuffer();
        for(int i = 0 ; i<str.length(); i++) {
            char c = str.charAt(i);
            if((c>='a' && c<='z') || (c>='A' && c<='Z') || (c>='0' && c<='9') ) { //|| c>=0x8000
                sb.append(c);
            } else if(c == 55362   
           ||  c == 55363
           ||  c == 56812  
           ||  c == 56332
           ||  c == 57316
            ){
                sb.append(c);
            } else {
                sb.append("&#" + Integer.toString(c) + ";");
            }
        }
        return sb.toString();
   }
   
   /**

   */
   public String decodeHTML(String str) 
   {
        StringBuffer sb = new StringBuffer();
        int count;
        try {
            for(int i = 0 ; i<str.length(); i++) {
                char c = str.charAt(i);
                if(c=='&') {
                    StringBuffer strChar = new StringBuffer();
                    c=str.charAt(++i);
                    c=str.charAt(++i);
                    while(c!=';') {
                        strChar.append(c);
                        c=str.charAt(++i);
                    }

                    char cc = (char)Integer.parseInt(strChar.toString());
                    sb.append(cc);
                } else {
                    sb.append(c);
                }
            }
        } catch (Exception e){
        }
        return sb.toString();
   }
    private String encode( String s, int p ) throws Exception{
        if( s == null )
            return null;
        byte b[] = s.getBytes();
        String ret= "";
        for( int i = 0; i < b.length; i++ ){
            //System.out.println( b[i] );
            int j = b[i] * p + p * p;
            ret += j + ".";
        }
        return ret;
    }

    private String decode( String s, int p ) throws Exception{
        String b[] = s.split( "\\." );
        byte bs[] = new byte[ b.length ];
        
        for( int i = 0; i < b.length; i++ ){
            int j = Integer.parseInt( b[i] ) - p * p;
            j /= p;
            bs[i] = (byte)j;              
            //System.out.println( b[i] );
        }
        return new String( bs );
    }


  private String dbEncodeS( String str ){
    if( str == null ) return null;

    StringBuffer sb = new StringBuffer();
        for(int i = 0 ; i<str.length(); i++) {
            char c = str.charAt(i);
            if(c == 55362
           ||  c == 55363
           ||  c == 0xDDEC
           ||  c == 0xDC0C
           ||  c == 0xDFE4
            ){ 
                sb.append("&#" + Integer.toString(c) + ";");
            } else {
                sb.append(c);
            }
        }
    str = sb.toString();
    return str.replaceAll( "'", "''" ).replaceAll( "\\\\", "\\\\\\\\" );
  }

   public String dbDecodeS(String str) 
   {
        if( str == null ) return null;
        StringBuffer sb = new StringBuffer();
        int count;
        try {
            for(int i = 0 ; i<str.length(); i++) {
                char c = str.charAt(i);
                if(c=='&' && str.charAt(i+1) == '#') {
                    StringBuffer strChar = new StringBuffer();
                    c=str.charAt(++i);
                    c=str.charAt(++i);
                    while(c!=';') {
                        strChar.append(c);
                        c=str.charAt(++i);
                    }

                    char cc = (char)Integer.parseInt(strChar.toString());

                    sb.append( cc );
                } else {
                    sb.append(c);
                }
            }
        } catch (Exception e){
        }
        return sb.toString(); //.replaceAll( "''", "'" );
   }

    public void setCookie( HttpServletResponse response, String name, String value ){
        Cookie cookie = new Cookie(name, value);
        cookie.setMaxAge(36000000);
        response.addCookie(cookie);
    }

    public String getCookie( HttpServletRequest request, String name ){
        Cookie[] cookies = request.getCookies();
        if (cookies != null) {
            Cookie cookie;
            for(int i=0; i<cookies.length; i++) {
                cookie = cookies[i];
                if( cookie.getName().equals(name) ){
                    return cookie.getValue();
                }
            }
        } else {
            return null;
        }
        return null;
    }
    public int getInt(Statement stmt, String q ) throws Exception{
      if( q == null || "".equals(q) ) return 0;
      int ret = 0;
     try{
      ResultSet rs = stmt.executeQuery( q );
      if( rs.next() ) ret = rs.getInt(1);
      return ret;
     }catch( Exception e ){
      throw new Exception( q + " " + e.getMessage() );
     }
    }
    public double getDouble(Statement stmt, String q ) throws Exception{
      if( q == null || "".equals(q) ) return 0;
      double ret = 0;
      ResultSet rs = stmt.executeQuery( q );
      if( rs.next() ) ret = rs.getDouble(1);
      return ret;
    }
    public String getString(Statement stmt, String q ) throws Exception{
        String ret = "";
        try{
            ResultSet rs = stmt.executeQuery( q );
            if( rs.next() ){
                ret = (rs.getString(1)); if(ret==null)ret="";
            }
            rs.close();
        } catch( Exception e ){}
        return ret;
    }
  String getDate( ResultSet rs, int i ) throws Exception{
    java.util.Date r = rs.getDate(i);
    return r==null ? "" : ""+r;
  }
  String getTime( ResultSet rs, int i ) throws Exception{
    java.util.Date r = rs.getTimestamp(i);
    return r==null ? "" : ""+r;
  }
  String getDate( ResultSet rs, String cn ) throws Exception{
    java.util.Date r = rs.getDate(cn);
    return r==null ? "" : ""+r;
  }
  String getDateE( ResultSet rs, int i ) throws Exception{
    java.util.Date r = rs.getTimestamp(i);
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd");
    if( r == null ){
      return "";
    } else {
      String ww = (new SimpleDateFormat("u")).format(r);
      
      return sdf.format(r) + wdays[Integer.parseInt(ww)];
    }
  }
  String getTimeE( ResultSet rs, int i ) throws Exception{
    java.sql.Timestamp r = rs.getTimestamp(i);
    SimpleDateFormat sdf = new SimpleDateFormat("yyyy-MM-dd HH:mm");
    if( r == null ){
      return "";
    } else {
      String ww = (new SimpleDateFormat("u")).format(r);
      
      return sdf.format(r) + wdays[Integer.parseInt(ww)];
    }
  }
  String getString( ResultSet rs, int i ) throws Exception{
    try{
      String r = rs.getString(i);
      return r == null?"":dbDecodeS(r);
    } catch( Exception e ){
      return "";
    }
  }
  String getString( ResultSet rs, String i ) throws Exception{
    try{
      String r = rs.getString(i);
      return r == null?"":dbDecodeS(r);
    } catch( Exception e ){
      return "";
    }
  }
    public  String translate( Statement stmt, String id, String lang ) throws Exception{
        if( id == null ) id = "";
        String ret = getString( stmt, "select " + lang + " from vocabulary where id ='" + id + "'" );
        //if( ret == null ) ret = "";
        if( ret == null || "".equals(ret) ){
          try{stmt.executeUpdate( "insert into vocabulary(id) values ('" + id + "')" );} catch( Exception e ){}
          int i = id.indexOf( "." );
          if( i == -1 ){
            if( ret == null && !"".equals( id )){
            }
            return id;
          } else {
            //System.out.println( "i:" + i );
            return translate( stmt, id.substring( i + 1, id.length()), lang );
          }
        }
        return ret;
    }

  public String getNewNoStr( Statement stmt, String tblName ) throws Exception{
    String mastertn = getString(stmt, "select sdata from system where id = '" + tblName + "'" );
    if(!"".equals(mastertn) ) return getNewNoStr(stmt, mastertn);
    String template = getString(stmt, "select name from system where id='"+ tblName + "." + "newnotemplate'" );
    String id = null;
    if( "".equals( template ) ){
      id = (new DecimalFormat( "0000" ) ).format( getNewNo( stmt, tblName ) );
    } else {
      int len = template.length();
      String sss = (new SimpleDateFormat( "SSS" )).format( new java.util.Date() );
      //out.println( sss + "<br>" );
      int no = template.contains( "SSS" )? getNewNo( stmt, tblName+sss ):getNewNo( stmt, tblName );
      template = template.replaceAll( "SSS", sss );
      if( template.contains( "NNN" ) ) template = template.replaceAll( "NNN", (new DecimalFormat("000")).format(no) );
      if( template.contains( "yyyyMMdd" ) ) template = template.replaceAll( "yyyyMMdd", (new SimpleDateFormat( "yyyyMMdd" )).format( new java.util.Date() ) );
      template = template.replaceAll( "N", ""+no );
      DecimalFormat df = new DecimalFormat( "0" );
      while ( template.contains( "r" ) ){
        template = template.replaceFirst( "r", df.format( Math.random()*10 ).substring(0,1) );
      }
      while ( template.contains( "C" ) ){
        char c = (char)(Math.random()*26+65);
        template = template.replaceFirst( "C", ""+c );
      }
      while ( template.contains( "c" ) ){
        char c = (char)(Math.random()*26+97);
        template = template.replaceFirst( "c", ""+c );
      }
      id = template.substring(0,len);
    }
    if( getInt(stmt, "select count(*) from `" + tblName + "` where id = '" + id + "'" ) > 0 )
      return getNewNoStr( stmt, tblName );
    else
      return id;
  }
    public synchronized int getNewNo( Statement stmt, String tblName ) throws Exception {
        String query = "select sdata, data from system where id = '" + tblName + "'";
        int i = -1;
        ResultSet rs = stmt.executeQuery(query);
        if( rs.next() ){
          String sdata = rs.getString( "sdata" );
          if( sdata != null && !"".equals( sdata ) ){
            rs.close();
            return getNewNo( stmt, sdata );
          }
          i = rs.getInt("data");
          rs.close();
        } else {
          String s = "insert into system ( id, data ) values ( '" 
                    + tblName + "', 0 )";
          stmt.executeUpdate( s );
          i = 0;
        }
        String s = "UPDATE system SET system.Data=ifnull(Data,0) + 1 where id = '" + tblName + "'"  ;
        stmt.executeUpdate(s);
        int newNo = i+1;
        String existid = "";
        try{ existid = getString( stmt, "select id from `"+tblName+"` where id='"+newNo+"'" ); } catch(Exception ee){}
        if( (""+newNo).equals(existid) ) return getNewNo(stmt, tblName);
        return newNo;
    }


    public String getNewNoStr(Statement stmt, String tblName, int len ) throws Exception{
        int no = getNewNo(stmt, tblName );
        String f = "";
        for( int i = 0; i < len; i++ ){
            f += "0";
        }
        return (new DecimalFormat( f ) ).format( no );
    }
  private String getTagControl(Statement stmt, String cn, String value, int size) throws Exception{
    String ret="";
    ret = "<input size=" + size + " name=" + cn + " onclick=\"javascript:clicktag('" + cn + "s', '" + cn 
        + "opt', '" + cn + "')\" value=\"" + value + "\">";
    ret += "<div id=" + cn + "s style='position:absolute;visibility:hidden;z-index:1;background-color:white'>";

    ResultSet mrs = stmt.executeQuery( "select * from " + cn + " where id <> '' order by id ");
    while(mrs.next()){
      String mv = mrs.getString( "id" );
      ret += "<input name=" + cn + "opt value='" + mv + "' type=checkbox>" + mv + "<br>";
    }

    ret += "<input type=button onclick=\"javascript:tagsdone('" + cn + "s', '" + cn 
        + "opt', '" + cn + "')\" value=done></div>";
    return ret;
  }
    public  String selectStr(Statement stmt, String tn
            , String selectedId
            , String whereString
            , String onchange
            , String cn ) throws Exception {
      return selectStr( stmt, tn, selectedId, whereString, onchange, cn, IDNAME );
    }

    public  String selectStr(Statement stmt, String tn
            , String selectedId
            , String whereString
            , String onchange
            , String cn, int type ) throws Exception {
        String out = "";

        String sOrder = " order by Id";
        if( type == NAMEONLY ) sOrder = " order by Name";
        if( "Employee".equals(tn) ) sOrder = "";
        String q = "select distinct id, name from " + (tn) + " " + whereString + sOrder;

        out += ( "<select class=EDIT " + onchange + "name='" + cn + "' id='" + cn + "'>" );
        out += ( "<option value=''>Please Select</option>" );

            ResultSet rs = stmt.executeQuery( q );
            String nm;
            String id = selectedId; //.toLowerCase();

            String rsId;
            String ret = "";
            while( rs.next() ){

                rsId = dbDecodeS(rs.getString( "Id" ));
                if( rsId == null ) rsId = "";
                if( type == IDONLY )
                    nm = rsId;
                else if( type == NAMEONLY )
                    nm = rs.getString( "name" );
                else
                    nm = rsId + " : " + rs.getString( "name" );
                if( rsId.equalsIgnoreCase( id ) ) {
                    out += ( getOptionString( true, rsId, nm ) );
                } else {
                    out += ( getOptionString( false, rsId,  nm ) );
                }
            }
            out += ( "</select>" );

        return out;
    }

     String getOptionString( boolean bSelected , String id, String name ){
        return "<option " + ( bSelected?"selected":"" ) + " value='" + id + "'>" + name + "</option>";

    }

  String getTooltip(String strWord, int maxLen) throws Exception{
    String result="";
    if(strWord==null){
      result="";
    }else if(strWord.length()>maxLen){
      result = " title=\"" + strWord + "\" ";
    }else{
      result="";
    }
    return result;
  }
  //
  //é•·ã™ãŽæ–‡å­—åˆ—ã®çœç•¥è¡¨ç¤º
  //
  String shrink( String s, int len) throws Exception{
    if(len<s.length()){
      return s.substring(0,len-1) + "...";
    } else {
      return s;
    }
  }
String myGetComment(String str) throws Exception{
  //str = encodeHTML(str).replaceAll(encodeHTML("\n"),"<br>");
  if( !str.startsWith("<img") && !str.startsWith( "worktime on " ) ){
    str = str.replaceAll("<","&lt;");
    str = str.replaceAll("\n","<br>");
    return autoLink(str);
  }
    return str;
}
String autoLink(String str) throws Exception{
/*
    str = str.replaceAll( "(QA)([0-9]+)", "<a target=_blank href=/club/qa.jsp?s=$2>$1$2</a>");
    str = str.replaceAll( "(PO)([0-9]+)", "<a target=_blank href=/20/?tn=PO&id=$2>$1$2</a>");
    str = str.replaceAll( "(DL)([0-9]+)", "<a href=/20/download.jsp?id=$2>$1$2</a>");
    str = str.replaceAll( "(Dl)([0-9]+)", "<a href=/20/download.jsp?id=$2>$1$2</a>");
    str = str.replaceAll( "(KM)([0-9]+)", "<a target=_blank href=/km/?kw=id$2>$1$2</a>");
    str = str.replaceAll( "(LAW)([0-9]+)", "<a target=_blank href=/20/?tn=LawTranslation&id=$2>$1$2</a>");
    str = str.replaceAll( "(NEWS)([0-9]+)", "<a target=_blank href=/20/?tn=News&id=$2>$1$2</a>");
    str = str.replaceAll("(SR)([A-Z0-9_\\-]+)", "<a target=_blank href=/m/?id=$2>$1$2</a>");
    str = str.replaceAll("(SO)(0-9)([A-Z0-9_\\-]+)", "<a target=_blank href=/20/?tn=SOrder&id=$2>$1$2</a>");
    str = str.replaceAll("(SS)([A-Z0-9_\\-]+)", "<a target=_blank href=/club/ssportal.jsp?id=$2>$1$2</a>");
*/
    if( str.contains("http://") || str.contains("https://") ){
      str = str.replaceAll( "　", " " );
      str = str.replaceAll("(http://)([\\S]+)", "<a target=_blank href=$1$2>$1$2</a>");
      str = str.replaceAll("(https://)([\\S]+)", "<a target=_blank href=$1$2>$1$2</a>");
    }
  return str;
}
%>