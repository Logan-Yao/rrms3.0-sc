<%@ include file="/sdsrest/inc/std_header.jspf" %>
<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/misc.jspf" %>

<%@ page import="java.time.Instant" %>
<%@ page import="java.util.UUID" %>

<%-- Apache Commons Email » 1.5 --%>
<%@ page import="org.apache.commons.mail.DefaultAuthenticator" %>
<%@ page import="org.apache.commons.mail.EmailException" %>
<%@ page import="org.apache.commons.mail.HtmlEmail" %>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>

<%!

String[] splitNameEmail(String s)
{
    s = s.trim();
    int ispace = s.lastIndexOf(' ');
    int iquote = s.lastIndexOf('"');
    int ibreak = (ispace>iquote) ? ispace : iquote;

    String name  = (ibreak>=0) ? s.substring(0,ibreak) : "";
    String email = (ibreak>=0) ? s.substring(ibreak+1) : s;

    name =  name.trim().replaceAll("\"","");
    email= email.trim().replaceAll("<|>","");

    return new String[] {name, email};
}


String sendEmail(PageContext pageContext,
            String mailFrom,
            String mailSubject,
            List<String> mailTo,
            List<String> mailCc,
            List<String> mailBcc,
            String htmlbody
) throws EmailException ,IOException
{

    if (null==mailFrom)    mailFrom="";
    if (null==mailSubject) mailSubject="";
    if (null==htmlbody)    htmlbody="";

    System.out.println("sending email ...");
    System.out.println("subject: " + mailSubject);
    System.out.println("from: " + mailFrom);
    System.out.println("to: "   + mailTo.toString());

    if ( !mailCc.isEmpty() )
        System.out.println("cc: "   + mailCc.toString() );

    if ( !mailBcc.isEmpty() )
        System.out.println("bcc: "  + mailBcc.toString() );


    String 	SMTP_SERVER 	= pageContext.getServletContext().getInitParameter("smtp-server");
    int    	SMTP_PORT   	= Integer.parseInt( pageContext.getServletContext().getInitParameter("smtp-port") );
    String 	SMTP_USERNAME   = pageContext.getServletContext().getInitParameter("smtp-username");
    String 	SMTP_PASSWORD   = pageContext.getServletContext().getInitParameter("smtp-password");
    boolean  SMTP_SSL        = Boolean.parseBoolean(pageContext.getServletContext().getInitParameter("smtp-ssl"));

    System.setProperty("mail.transport.protocol", "smtps");
    System.setProperty("mail.smtp.ssl.protocols", "TLSv1.2");

    HtmlEmail email = new HtmlEmail();
    email.setHostName(SMTP_SERVER);
    email.setAuthenticator(new DefaultAuthenticator(SMTP_USERNAME, SMTP_PASSWORD));

    if (SMTP_SSL) {
        email.setSSLOnConnect (true);
        email.setSslSmtpPort(String.valueOf(SMTP_PORT));
    }
    else {	
        email.setSmtpPort   (SMTP_PORT);
    }

    email.setCharset("utf-8");

    String[] ne = splitNameEmail(mailFrom);
    email.setFrom(ne[1],ne[0]);

    email.setSubject(mailSubject);
    
    email.setHtmlMsg(htmlbody);

    for ( String s : mailTo ){
        ne = splitNameEmail(s);
        email.addTo( ne[1], ne[0] );
    }

    for ( String s : mailCc ){
        ne = splitNameEmail(s);
        email.addCc( ne[1], ne[0] );
    }

    for ( String s : mailBcc ){
        ne = splitNameEmail(s);
        email.addBcc( ne[1], ne[0] );
    }

    // X-SES-CONFIGURATION-SET: ConfigSet
    String sesConfigurationSet=null;
    if (ne[1].toLowerCase().endsWith("hcrrms.com"))       sesConfigurationSet = "hcrrms-com-default";
    if (ne[1].toLowerCase().endsWith("honeycomb-tr.com")) sesConfigurationSet = "honeycomb-tr-com-default";
    if ( null!=sesConfigurationSet ) email.addHeader("X-SES-CONFIGURATION-SET",sesConfigurationSet);

    String messageId = email.send();

    System.out.println("Message-ID: "   +  messageId);    
    return messageId;
}


/*
    
AWS SES Feedback setting

    Amazon SES will notify a Simple Notification Service topic about bounce, complaint, and/or delivery feedback for this identity.

    Feedback type    SNS topic                          Include original headers
    Bounce	         arn:...:AWS_SES_NOTIFICATION	    Yes
    Complaint	     arn:...:AWS_SES_NOTIFICATION	    Yes
    Delivery	     arn:...:AWS_SES_NOTIFICATION	    Yes


Notification Sample:

    {
        "notificationType":"Delivery",
        "mail":{
           "timestamp":"2023-10-31T21:50:16.594Z",
           "source":"test@www2.hcrrms.com",
           "sourceArn":"arn:aws:ses:ap-northeast-1:248512058821:identity/hcrrms.com",
           "sourceIp":"71.17.252.101",
           "callerIdentity":"ses-smtp-user.alerts",
           "sendingAccountId":"248512058821",
           "messageId":"0106018b87b74412-cf41a530-e5ed-4e65-ac04-e136aa95863c-000000",     <- AWS SES message ID
           "destination":[
              "yaolg@honeycomb-tr.com"
           ],
           "headersTruncated":false,
           "headers":[
              {
                 "name":"Received",
                 "value":"from ubuntu22 ([71.17.252.101]) by email-smtp.amazonaws.com with SMTP (SimpleEmailService-d-OPOTV0132) id 50nLI4LL0DOuxCCtUJL8 for yaolg@honeycomb-tr.com; Tue, 31 Oct 2023 21:50:16 +0000 (UTC)"
              },
              {
                 "name":"Date",
                 "value":"Tue, 31 Oct 2023 15:50:13 -0600 (CST)"
              },
              {
                 "name":"From",
                 "value":"test@www2.hcrrms.com"
              },
              {
                 "name":"To",
                 "value":"yaolg@honeycomb-tr.com"
              },
              {
                 "name":"Message-ID",
                 "value":"<1182171376.9.1698789013214.JavaMail.logan@ubuntu22>"       <- JavaMail message ID
              },
              {
                 "name":"Subject",
                 "value":"test email 6"
              },
              {
                 "name":"MIME-Version",
                 "value":"1.0"
              },
              {
                 "name":"Content-Type",
                 "value":"multipart/mixed;  boundary=\"----=_Part_8_1949884250.1698789013211\""
              }
           ],
           "commonHeaders":{
              "from":[
                 "test@www2.hcrrms.com"
              ],
              "date":"Tue, 31 Oct 2023 15:50:13 -0600 (CST)",
              "to":[
                 "yaolg@honeycomb-tr.com"
              ],
              "messageId":"<1182171376.9.1698789013214.JavaMail.logan@ubuntu22>",
              "subject":"test email 6"
           }
        },
        "delivery":{
           "timestamp":"2023-10-31T21:50:16.594Z",
           "processingTimeMillis":1407,
           "recipients":[
              "yaolg@honeycomb-tr.com"
           ],
           "smtpResponse":"250 2.0.0 OK  1698789017 r15-20020aa7988f000000b006c2d5cb8327si206732pfl.338 - gsmtp",   <- response from destination server ( @honeycomb-tr.com, GMail )
           "remoteMtaIp":"142.251.170.26",
           "reportingMTA":"e234-1.smtp-out.ap-northeast-1.amazonses.com"
        }
     }
*/



List<String> toList( Object v )
{

    List<String> list = new ArrayList<>();

    if ( null==v ) return list;

    if ( v instanceof JSONArray ){
        JSONArray jarray = (JSONArray)v;
        for (int i=0; i< jarray.length(); i++) {
            list.add( jarray.getString(i) );
        }
    }else{
        list.add( v.toString() );
    }

    return list;
}
%>

<%
    Json json = new Json(pageContext);
    json.getBodyRawJson("payloadText", "payloadJson" );

    Misc misc = new Misc(pageContext);    
%>   

<%-- 如有错误，捕获到e中 --%>
<c:catch var="e">
<%
    Map<String, Object> jr = json.toMap("${payloadJson}", "jr" );

    // validate email properties
     String key, val;

    key="from";
    val=(String)jr.get(key);
    misc.assert_Boolean( null!=val && !val.isEmpty(), "missing email address: "+key);
    misc.assert_Boolean( val.indexOf("@hcrrms.com")>=0 || val.indexOf(".hcrrms.com")>=0, "invalid from address: "+val);

    key="subject";
    val=(String)jr.get(key);
    misc.assert_Boolean( null!=val && !val.isEmpty(), "missing email address: "+key);

    key="to";
    val=(String)jr.get(key);
    misc.assert_Boolean( null!=val && !val.isEmpty(), "missing email address: "+key);

    key="htmlbody";
    val=(String)jr.get(key);
    misc.assert_Boolean( null!=val && !val.isEmpty(), "missing email address: "+key);

 
    try {
        String messageId = sendEmail( 
            pageContext,
            (String)jr.get("from"),
            (String)jr.get("subject"),
            toList( jr.get("to") ),
            toList( jr.get("cc") ),
            toList( jr.get("bcc") ),
            (String)jr.get("htmlbody")
        );

        pageContext.setAttribute("messageId", messageId);

    } catch (EmailException e) {
        e.printStackTrace();
        throw e;
    }    

%>
</c:catch>
<c:set var="error" value="${e.getMessage()}" />


<%-- 设定 HTTP Status --%>
<c:if test="${not empty e}">
<%  response.setStatus(500); %>
</c:if>


<%-- 输出Json结果 --%>
<% json.output( "${messageId}", "${error}" ); %>
