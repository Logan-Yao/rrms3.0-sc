/*
  last update 
20230707 add translate2
20230605 add $('input[type=submit]').attr('disabled', 'true')
20220802 pgwstr -> parawstr as multiple parameters
2020/7/21 add pglang
  2020/3/26 in jumppg() add location.href
  2019/10/7 change ch() always use msg
*/
var interval = 5*1000; // milliseconds
var status = "saved";
var pglang = "japanese";
//var pgwstr="";  // temp storage instead of session
var parawstr="";  // example &cn=name&value=aaa&cn=id&value=bbb
var pgobstr=""; // temp storage
var pgtn; // instead of hidden input
var pgid;
var pginlike = "true";
var pglistmode = "f";
var pgkw="";
var pgfindkw = "";
var pgyear = ""; //-1;// (new Date()).getFullYear();  // default is current year
var pgmonth = "";// (new Date()).getMonth();
var pgbsearchdate = false;
//var pgpis = 10; // rec number in one page;
var tablename;
var recid;
var stime;

var ttlpages;
var ttlrecs;
var curpage;
var numpp = 10;

function skylistdown(t, cn, ctrl, id){
  var div = document.getElementById("div"+ctrl.id);
  div.style.display = 'inherit';
  sethtmlW('/admin/proxy.jsp', 'url=/20/'+encodeURIComponent('getm.jsp?tn=' + t + '&id='+id+'&ctrl='+ctrl.id+'&c=' + cn + '&s='+encodeURIComponent(ctrl.value)), div);
}

function toggle(c){
  c.style.display = c.style.display=='none'?'block':'none';
}



function apphtml(jsp, params, c){
  var xmlhttp;
  xmlhttp=createXmlRequest();
  xmlhttp.onreadystatechange=function(){
    if (xmlhttp.readyState==4){
      if(xmlhttp.status==200){
        var s = xmlhttp.responseText;
        if( s.indexOf("<!--result-->" )>=0 )
          s = s.split("<!--result-->")[1];
        if( c!=null ){
          if(c.tagName=="INPUT"){
            c.value+=s;
            var ss=c.id.split("_");
            try{ch(pgtn,ss[1], c.id );}catch(e){}
          } else {
            c.innerHTML+=s;
            c.style.background = "";
          }
        }
      } else {
        if( c!=null ){
         c.innerHTML += "failed.("+xmlhttp.statusText + ")";
         c.style.background = "";
        }
      }
      //if( pgfindkw != "" ) highlightSearchTerms(pgfindkw);
      try{ divmsg.innerHTML = (new Date() - stime) + "ms"; }catch(e){}
    } else if( c!=null ){
      if(c.type == "textarea" ){
        //c.innerHTML = "loading...("+xmlhttp.readyState+")";
      } else if(c.tagName=="INPUT"){
      } else {
        //c.innerHTML = "loading...("+xmlhttp.readyState+")" + (new Date()-stime);
        //c.style.background = "url(/img/m_loading.gif) no-repeat";
      }
    }
  }
  xmlhttp.open("POST",jsp,true);
  xmlhttp.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
  xmlhttp.send(params);
  stime = new Date();
}
String.prototype.replaceAll = function(search, replacement) {
    var target = this;
    return target.replace(new RegExp(search, 'g'), replacement);
};
function getPara(sArgName)
{
 var sHref = window.location.href;
      var args    = sHref.split("?");
      var retval = "";
    
      if(args[0] == sHref) /*参数为空*/
      {
           return retval; /*无需做任何处理*/
      }  
      var str = args[1];
      args = str.split("&");
      for(var i = 0; i < args.length; i ++)
      {
          str = args[i];
          var arg = str.split("=");
          if(arg.length <= 1) continue;
          if(arg[0] == sArgName) retval = arg[1]; 
      }
      return decodeURIComponent(retval);
}
function jumppgN(pp){
  curpage = pp;
  initpcN();
  return true;
}
function translate(c){
  if( c == "First" ){
    if( pglang=="japanese") return "先頭へ";
    else if( pglang == "chinese") return "首页";
  } else if( c == "Last"){
    if( pglang=="japanese") return "最後へ";
    else if( pglang == "chinese") return "尾页";
  } else if( c == "Next"){
    if( pglang=="japanese") return "次へ";
    else if( pglang == "chinese") return "下页";
  } else if( c == "Previous"){
    if( pglang=="japanese") return "前へ";
    else if( pglang == "chinese") return "上页";
  }
  return c;
}
function translate2(word){
 const promise = axios.post('rrmsV2.jsp', 'a=l&v='+encodeURIComponent(word))
 const newword = promise.then(res => {
   div             = document.createElement('div');
   div.innerHTML   = res.data;
   return div.innerText.trim()
 })
 return newword;
}
function initpcN(ttl,cur,fun){
  if(fun==null)fun="jumppgN";
  if( ttl == 0 ) return;
  if( ttl != null ){
    ttlpages = parseInt(ttl/numpp+1);
    ttlrecs = ttl;
  }
  if( cur !=null ) curpage = cur;
  if( curpage <= 1 )
    s0 = "<<"+translate("First")+" " ;
  else
    s0 = "<a class=pagectrl href=javascript:"+fun+"(1)><<"+translate("First")+"</a> ";
  if( curpage > 2 )
    s0 += " ... ";
  if( curpage >= 2 ) s0 += " <a class=pagectrl href=javascript:"+fun+"(curpage-1)>"+(curpage-1)+"</a> ";
  if( curpage >= ttlpages )
    s4 = " "+translate("Last")+">> ";
  else
    s4= " <a class=pagectrl href=javascript:"+fun+"(" +ttlpages+")>"+translate("Last")+">></a> ";
  if( curpage < ttlpages -1 )
    s4 = " ... " + s4;
  if( curpage <= ttlpages-1 )
    s4 = " <a class=pagectrl href=javascript:"+fun+"(curpage+1)>" + (curpage+1) + "</a> " + s4;
  var max = Math.min(ttlrecs, curpage*numpp);
  s5 = ttlrecs + " : " + ((curpage-1)*numpp+1) + "～" + max +" ";
  var cs = document.getElementsByName('pgctrl');
  for( i = 0; i < cs.length; i++)
    cs[i].innerHTML = ttlpages == 0?"":( s0 + " " + curpage + " " + s4 + s5);
}
function favmark(tn, id){
  sethtml("favmark.jsp", "tn="+tn+"&id="+id, fav0);
}
function getCookie(sName) {
 var sRE = "(?:; )?" + sName + "=([^;]*);?";
 var oRE = new RegExp(sRE);
 if (oRE.test(document.cookie)) {
  return decodeURIComponent(RegExp["$1"]);
 } else {
  return null;
 }
}
/*
 * This is the function that actually highlights a text string by
 * adding HTML tags before and after all occurrences of the search
 * term. You can pass your own tags if you'd like, or if the
 * highlightStartTag or highlightEndTag parameters are omitted or
 * are empty strings then the default <font> tags will be used.
 */
function skwfrmgo(v){
skwfrm.action="/20/?tn=sr2db&wstr=name%20like%20'%25"+v+"%25'";
skwfrm.submit();
}
function doHighlight(bodyText, searchTerm, highlightStartTag, highlightEndTag) 
{
  // the highlightStartTag and highlightEndTag parameters are optional
  if ((!highlightStartTag) || (!highlightEndTag)) {
    highlightStartTag = "<font style='color:blue; background-color:yellow;'>";
    highlightEndTag = "</font>";
  }
  
  // find all occurences of the search term in the given text,
  // and add some "highlight" tags to them (we're not using a
  // regular expression search, because we want to filter out
  // matches that occur within HTML tags and script blocks, so
  // we have to do a little extra validation)
  var newText = "";
  var i = -1;
  var lcSearchTerm = searchTerm.toLowerCase();
  var lcBodyText = bodyText.toLowerCase();
    
  while (bodyText.length > 0) {
    i = lcBodyText.indexOf(lcSearchTerm, i+1);
    if (i < 0) {
      newText += bodyText;
      bodyText = "";
    } else {
      // skip anything inside an HTML tag
      if (bodyText.lastIndexOf(">", i) >= bodyText.lastIndexOf("<", i)) {
        // skip anything inside a <script> block
        if (lcBodyText.lastIndexOf("/script>", i) >= lcBodyText.lastIndexOf("<script", i)) {
          newText += bodyText.substring(0, i) + highlightStartTag + bodyText.substr(i, searchTerm.length) + highlightEndTag;
          bodyText = bodyText.substr(i + searchTerm.length);
          lcBodyText = bodyText.toLowerCase();
          i = -1;
        }
      }
    }
  }
  
  return newText;
}


/*
 * This is sort of a wrapper function to the doHighlight function.
 * It takes the searchText that you pass, optionally splits it into
 * separate words, and transforms the text on the current web page.
 * Only the "searchText" parameter is required; all other parameters
 * are optional and can be omitted.
 */
function highlightSearchTerms(searchText, treatAsPhrase, warnOnFailure, highlightStartTag, highlightEndTag)
{
  // if the treatAsPhrase parameter is true, then we should search for 
  // the entire phrase that was entered; otherwise, we will split the
  // search string so that each word is searched for and highlighted
  // individually
  if (treatAsPhrase) {
    searchArray = [searchText];
  } else {
    searchArray = searchText.split(" ");
  }
  
  if (!document.body || typeof(document.body.innerHTML) == "undefined") {
    if (warnOnFailure) {
      alert("Sorry, for some reason the text of this page is unavailable. Searching will not work.");
    }
    return false;
  }
  
  var bodyText = document.body.innerHTML;
  for (var i = 0; i < searchArray.length; i++) {
    bodyText = doHighlight(bodyText, searchArray[i], highlightStartTag, highlightEndTag);
  }
  
  document.body.innerHTML = bodyText;
  return true;
}


/*
 * This displays a dialog box that allows a user to enter their own
 * search terms to highlight on the page, and then passes the search
 * text or phrase to the highlightSearchTerms function. All parameters
 * are optional.
 */
function searchPrompt(defaultText, treatAsPhrase, textColor, bgColor)
{
  // This function prompts the user for any words that should
  // be highlighted on this web page
  if (!defaultText) {
    defaultText = "";
  }
  
  // we can optionally use our own highlight tag values
  if ((!textColor) || (!bgColor)) {
    highlightStartTag = "";
    highlightEndTag = "";
  } else {
    highlightStartTag = "<font style='color:" + textColor + "; background-color:" + bgColor + ";'>";
    highlightEndTag = "</font>";
  }
  
  if (treatAsPhrase) {
    promptText = "Please enter the phrase you'd like to search for:";
  } else {
    promptText = "Please enter the words you'd like to search for, separated by spaces:";
  }
  
  searchText = prompt(promptText, defaultText);

  if (!searchText)  {
    alert("No search terms were entered. Exiting function.");
    return false;
  }
  
  return highlightSearchTerms(searchText, treatAsPhrase, true, highlightStartTag, highlightEndTag);
}


/*
 * This function takes a referer/referrer string and parses it
 * to determine if it contains any search terms. If it does, the
 * search terms are passed to the highlightSearchTerms function
 * so they can be highlighted on the current page.
 */
function highlightGoogleSearchTerms(referrer)
{
  // This function has only been very lightly tested against
  // typical Google search URLs. If you wanted the Google search
  // terms to be automatically highlighted on a page, you could
  // call the function in the onload event of your <body> tag, 
  // like this:
  //   <body onload='highlightGoogleSearchTerms(document.referrer);'>
  
  //var referrer = document.referrer;
  if (!referrer) {
    return false;
  }
  
  var queryPrefix = "q=";
  var startPos = referrer.toLowerCase().indexOf(queryPrefix);
  if ((startPos < 0) || (startPos + queryPrefix.length == referrer.length)) {
    return false;
  }
  
  var endPos = referrer.indexOf("&", startPos);
  if (endPos < 0) {
    endPos = referrer.length;
  }
  
  var queryString = referrer.substring(startPos + queryPrefix.length, endPos);
  // fix the space characters
  queryString = queryString.replace(/%20/gi, " ");
  queryString = queryString.replace(/\+/gi, " ");
  // remove the quotes (if you're really creative, you could search for the
  // terms within the quotes as phrases, and everything else as single terms)
  queryString = queryString.replace(/%22/gi, "");
  queryString = queryString.replace(/\"/gi, "");
  
  return highlightSearchTerms(queryString, false);
}


/*
 * This function is just an easy way to test the highlightGoogleSearchTerms
 * function.
 */
function testHighlightGoogleSearchTerms()
{
  var referrerString = "http://www.google.com/search?q=javascript%20highlight&start=0";
  referrerString = prompt("Test the following referrer string:", referrerString);
  return highlightGoogleSearchTerms(referrerString);
}

function attachcomplete(tn, id){
  sethtmlW('/20/att.jsp', 'tn='+tn+ '&id='+id, attlst);
}
function recmt(to){
  cmtEmployeeId.value = to;
  dtlcmt.open=true;
  cmt.focus();
}
function slistsave(wstr, b){
  if( cmt.value == '' ){
    cmt.focus();
    return;
  }
  if( b && cmtEmployeeId.value == '' ){
    cmtEmployeeId.focus();
    return;
  }
  sethtmlW("slist.jsp", "tn=commentlist&EmployeeId="+cmtEmployeeId.value+"&a=new&wstr="
    +encodeURIComponent(wstr)+"&effort="+effort.value+"&assign="+b
    + "&cmt=" + encodeURIComponent(cmt.value), divcmt);
}

function loadscript(tn, id){
 pgtn=tn;
 var script = document.createElement('script'); 
 script.type = 'text/javascript'; 
 script.src = "tran.js.jsp?v=1.2&tn="+tn+"&id="+id; 
 document.getElementsByTagName('head')[0].appendChild (script); 
} 
function login(e){
  var t = getEventTarget(e);
  return true;
}
function t(src, tgt){
  var cs = document.getElementsByName("t"+tgt);
  for( i = 0; i < cs.length; i++){
    cs[i].className = "tag";
  }
  src.className = "tag tagon";
  sethtmlW("slist.jsp", "tn=buzdocdl&wstr="+encodeURIComponent("where LawTypeTag like '%"+tgt+"_"+src.innerHTML+"%'"), document.getElementById("flist"+tgt));
}
function createUploader(ptn, pid){ 
 tablename = ptn;
 recid = pid;           
 var uploader = new qq.FileUploader({
   element: document.getElementById('file-uploader-demo1'),
   action: '/ajaxup.jsp',
   debug: true
  });           
}
function createUploader3(ptn, pid, c){ 
 tablename = ptn;
 recid = pid;           
 var uploader = new qq.FileUploader({
   element: document.getElementById(c),
   action: '/ajaxup.jsp',
   debug: true,
   tablename: document.getElementById(c).accessKey,
   recid: document.getElementById(c).title
  });
}
// in your app create uploader as soon as the DOM is ready
// don't wait for the window to load  
//window.onload = createUploader;   
function rmv(jsp,para,c){
  if(  !confirm(  "Are  you  sure  to  remove this?"  )  )  return;
  sethtmlW(jsp,para,c);
}
function delfile(tn,id,fn,divn, aid){
  if(  !confirm(  "Are  you  sure  to  delete  this  file?"  )  )  return false;
  var xmlhttp;
  xmlhttp=new XMLHttpRequest();
  xmlhttp.onreadystatechange=function(){
    if (xmlhttp.readyState==4 && xmlhttp.status==200){
      divn.innerHTML=xmlhttp.responseText;
    }
  }
  var params = "tn="+tn+"&id="+id+"&aid="+aid+"&fn=" + fn;
  xmlhttp.open("POST","/deletefile.jsp",true);
  xmlhttp.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
  xmlhttp.send(params);
  return true;
}
function setcurtag(tag, i){
  var cs = document.getElementsByName(tag);
  var tar = cs[i];
  for( i = 0; i < cs.length; i++){
    cs[i].className = cs[i].className.replace("cur", "");
  }
  tar.className += " cur";
}
function all(tag, i){
  clrwstr();
  setcurtag(tag,i);
  frmlst.submit();
}
function hlall(){
  var cs = document.getElementsByClassName("wstr");
  for( i = 0; i <cs.length; i++){
    if(  cs[i].value != '' ) $("div").highlight(cs[i].value);
  }
  var ss = pgkw.split(" ");
  for( i = 0; i <ss.length; i++){
    if( pgkw != '' )$("div").highlight(ss[i]);
  }
}
function hlight(kw){
 $("td").highlight(kw);
 $("th").highlight(kw);
 $("div").highlight(kw);
}
function clrwstr(){
  var cs = document.getElementsByClassName("wstr");
  for( i = 0; i <cs.length; i++){
    if(cs[i].name == "Date"){
    } else {
      cs[i].value = '';
    }
  }
  //pgwstr = "";
  parawstr = "";
}
function setnotnull(c, tag, i){
  clrwstr();
  c.value = "!=''";
  chwstrtar();
  setcurtag(tag, i);
  frmlst.submit();
}
function sety(c,v,tag,i){
  pgyear = v;
  if( v < 0 ) pgyear = "";
  c.value = pgyear + "-" + pgmonth;
  chwstrtar();
  setcurtag(tag, i);
  frmlst.submit();
}
function setm(c,v,tag,i){
  if( v < 0 ) pgmonth = "";
  else pgmonth = (v<10? "0":"")+v;
  if( pgyear >= 0 ) c.value = pgyear;
  c.value += "-" + pgmonth;
  chwstrtar();
  setcurtag(tag, i);
  frmlst.submit();
}
//evt = (evt) ? evt : ((window.event) ? window.event : "")
//  var c = evt.srcElement || evt.target; 
function getEventTarget(event){
  var evt = event;
  evt = (evt) ? evt : ((window.event) ? window.event : "");
  var c = evt.srcElement || evt.target; 
  return c;
}

function settag(t, id, ctrlname, v, e){
  var c = document.getElementById(ctrlname);
  var cb = getEventTarget(e);
  if( cb.checked == true ){
    var ns = c.value.split(";");
    var n = "";
    for( i = 0; i < ns.length-1; i++ ){
      if( i == 0 ) n = ns[i];
      else n += ";" + ns[i];
    }
    c.value = n + ";" + v+ ";";
  } else 
    c.value = c.value.replaceAll( v+";", "" ); //replaceall
  ch(t, id, ctrlname)
}
// listdown -> getm -> set ->
function set(t, id, ctrlname, v){
  var c = document.getElementById(ctrlname);
  c.value = v;
  ch(t, id, ctrlname)
  hide("div"+ctrlname);
if( ctrlname.endsWith( "Id_"+id ) ){
  try{
    var itemnm = ctrlname.substring(0, ctrlname.indexOf("Id_"+id) ) + "ItemId_"+id;
    var c = document.getElementById(itemnm);
    c.value = "";
    ch(t, id, itemnm);
  } catch(e){}
}
}
function delbm(id, t, c){
 if( confirm( "Do you really want to delete this?" ) ){
  sethtmlW('bookmark.jsp', 'a=del&id='+id+'&bmTagId='+t, c);
 }
}
function sh(c, e){
 var me = null;
 if( e!=null ) me = getEventTarget(e);
 if( c.style.display != 'none' ){
  c.style.display = 'none';
  if( me!=null)me.innerHTML = me.innerHTML.replace('▼','▶');
 }else{
  c.style.display = '';
  if( me!=null)me.innerHTML = me.innerHTML.replace('▶','▼');
 }
}
function show(cn){
  var c = document.getElementById(cn);
  c.style.display = "inherit"; 
}
function hide(cn){
  var c = document.getElementById(cn);
  c.style.display = "none"; 
}
function listdown(t, cn, ctrl, id){
  var div = document.getElementById("div"+ctrl.id);
  div.style.display = 'inherit';
  var para = "";
  if(cn.indexOf("2itemId")>0) para = "&p=" + document.getElementById(cn.substring(0,cn.length-7)+"Id_"+id).value;
  else if(cn.indexOf("itemId")>0 || cn.indexOf("ItemId")>0) para = "&p=" + document.getElementById(cn.substring(0,cn.length-6)+"Id_"+id).value;
  else if(cn.indexOf("2itemTag")>0 || cn.indexOf("2ItemTag")>0) para = "&p=" + document.getElementById(cn.substring(0,cn.length-8)+"Id_"+id).value;
  else if(cn.indexOf("itemTag")>0 || cn.indexOf("ItemTag")>0) para = "&p=" + document.getElementById(cn.substring(0,cn.length-7)+"Id_"+id).value;
  sethtmlW('/20/getm.jsp', 'tn=' + t + '&id='+id+'&ctrl='+ctrl.id+'&c=' + cn + '&s='+encodeURIComponent(ctrl.value)+para, div);
  //div.focus();
}

function getQueryString(name) {
  var reg = new RegExp("(^|&)" + name + "=([^&]*)(&|$)", "i");
  var r = window.location.search.substr(1).match(reg);
  if (r != null) return unescape(r[2]);
  return null;
}

function inittab(){
  var c = document.getElementsByTagName("th");
  for( i = 0; i < c.length; i ++){
    c[i].onclick = seltab0;
  }
  seltab1(document.getElementsByTagName("th")[0]);
}
function seltab0(evt){
  evt = (evt) ? evt : ((window.event) ? window.event : "");
  var c = evt.srcElement || evt.target; 
  seltab1(c);
}
function seltab1(t){
  var c = document.getElementsByTagName("th");
  for( i = 0; i < c.length; i ++){
    c[i].className = "";
  }
  t.className="cur";
  sethtmlW("/20/newstopics.jsp","t="+t.innerHTML, tabdetail);
}
function getWeekOfYear(dt) {
  var a = dt.getFullYear();
  var b = dt.getMonth()+1;
  var c = dt.getDate();   
    var d1 = new Date(a, b-1, c);  
    var d2 = new Date(a, 0, 1);  
    var d = Math.round((d1 - d2) / 86400000);   
    return Math.ceil((d + ((d2.getDay() + 1) - 1)) / 7);   
};
function formatDate(formatStr, fdate)
{
 var fTime, fStr = 'ymdhisw';
 if (!formatStr)
  formatStr= "y-m-d h:i:s";
 if (fdate)
  fTime = new Date(fdate);
 else
  fTime = new Date();
 var formatArr = [
 fTime.getFullYear().toString(),
 (fTime.getMonth()<9?"0":"")+(fTime.getMonth()+1).toString(),
 (fTime.getDate()<10?"0":"")+fTime.getDate().toString(),
 fTime.getHours().toString(),
 fTime.getMinutes().toString(),
 fTime.getSeconds().toString(),
 (getWeekOfYear(fTime)<9?"W0":"W")+getWeekOfYear(fTime)
 ]
 for (var i=0; i<formatArr.length; i++)
 {
  formatStr = formatStr.replace(fStr.charAt(i), formatArr[i]);
 }
 return formatStr;
}

function orderby(c,n){
  if(n=='desc')
    c.innerText = ( c.innerText == '▼')?'▲':'▼';
  else
    c.innerText = ( c.innerText == '▲')?'▼':'▲';
  pgobstr= c.title;
  if( c.innerText == '▼' ) pgobstr+= " desc";
  var cs = document.getElementsByClassName("orderby");
  for( i = 0; i < cs.length; i++){
    if(cs[i].title != c.title) cs[i].innerText = '';
  }
  sethtmlW('listdt.jsp', 'tn='+pgtn+'&kw='+encodeURIComponent(pgkw)+'&mode='+pglistmode+'&obstr='+pgobstr+parawstr, listdt);
}
function load(t, id, ctrlname){
  var c = document.getElementById(ctrlname);
  sethtmlW( 'load.jsp','tn='+ t + '&cn=' + c.name + '&id=' + id, c);
  c.readOnly = false;
  c.style.display = "block";
  document.getElementById("dsp_" + ctrlname).innerHTML="";
}
function chcnfm(tn,id,ctrlname){
  if(confirm("do you want to change to " + document.getElementById(ctrlname).value )){
    ch(tn,id,ctrlname);
  }
}

function ch(t, id, ctrlname){
  var c = document.getElementById(ctrlname);
  var v = encodeURIComponent(c.value);
  if( c.type == "checkbox" ) v = c.checked?"1":"";
  var lbl = document.getElementById('lbl_' + ctrlname);
  if( lbl == null ){   // always use msg 2019/10/07
    lbl = msg;
  }
  sethtmlW( '/20/upd.jsp','tn='+ t + '&lbl='+lbl.innerHTML+'&cn=' + c.name+ '&id=' + id + '&v=' + v, lbl);
  if( t == 'ContractProduct' && c.name == 'StartDate' ){
  }
  try{chmain(t,id,ctrlname);}catch(e){
    s = e;
  }
}
function upd(t, id, cn, v, lbl){
  sethtmlS( '/20/upd.jsp','tn='+ t + '&lbl='+lbl+'&cn=' + cn+ '&id=' + id + '&v=' + encodeURIComponent(v), null);
}
//var chgPgId = 1;
var ttlpages;
var curpage;
var curmode;
function listrefresh(){
  sethtmlW('listdt.jsp', 'tn='+encodeURIComponent(pgtn)+'&like='+pginlike + '&mode='
   +pglistmode+'&obstr='+pgobstr+"&kw="+encodeURIComponent(pgkw)+parawstr, listdt);
  sethtmlW('listpg.jsp', 'tn='+encodeURIComponent(pgtn)+'&ctrl=1&like='+pginlike+"&kw="+encodeURIComponent(pgkw)+parawstr, listpg1);
  sethtmlW('listpg.jsp', 'tn='+encodeURIComponent(pgtn)+'&ctrl=2&like='+pginlike+"&kw="+encodeURIComponent(pgkw)+parawstr, listpg2);
  var para = 'tn='+encodeURIComponent(pgtn)+'&kw='+encodeURIComponent(pgkw)+parawstr;
  window.history.pushState(null, null, "/20/?"+para);
}
function initpc(ttlpage,cur,ctrl){
  if( ttlpage != null ) ttlpages=ttlpage;
  if( cur != null ){
    curpage=cur;
    //chgPgId=cur;
  }
  var s0 = "";
  var s1 = "";
  var s2 = "";
  var s3 = "";
  var s4 = "";
  var startp = 2;
  var endp = curpage + 5;

  if(curpage<=1){
    s0 = "<span><<"+translate("First")+"</span> <span><"+translate("Previous")+"</span>";
  }else{
    s0 = "<a class=pagectrl href=javascript:setcur(1)><<"+translate("First")+"</a> <a class=pagectrl href=javascript:setcur(curpage-1)><"+translate("Previous")+"</a>";
  }
  
  //s1 = " <a class=pagectrl id=pg1 href=# onclick='jumppg(1);'>1</a>";
  
  //if( curpage-5 > 2 ){
  //  startp = curpage- 5;
  //  s1 += " ... ";
  //} else {
  //  endp = 10;
  //}
  //if( endp < ttlpages ){
  //  s2 = " ... ";
  //} else {
  //  endp = ttlpages-1;
  //}
  //for( i = startp; i <= endp; i++){
  //  s1 += " <a class=pagectrl id=pg" +i+" href# onclick=jumppg("+i+")>"+i+"</a> ";
  //}
  //if( ttlpages > 1 ){
  //  s3=" <a class=pagectrl id=pg"+ttlpages+" href=# onclick=jumppg("+ttlpages+")>"+ttlpages+"</a>";
  //}
  if(curpage>=ttlpages){
    s4=" <span>"+translate("Next")+"></span> <span>"+translate("Last")+">></span>"
  }else{
    s4=" <a class=pagectrl href=javascript:setcur(curpage+1)>"+translate("Next")+"></a> <a class=pagectrl href=javascript:setcur("
      +ttlpages+")>"+translate("Last")+">></a>"
  }

  document.getElementById('pgctrl'+ctrl).innerHTML = ttlpages == 0?"":( s0 /*+ s1 + s2 + s3*/ + s4);

}
function setcur(c){
  curpage = c;
  inpCurPg1.value = c;
  if( curpage < 1 ) curpage = 1;
  if( curpage > ttlpages ) curpage = ttlpages;
  initpc(null,null, 1);
  initpc(null,null, 2);
  jumppg(c);
}
function jumppg(pp){
  var cs = document.getElementsByClassName("pagectrl");
  for ( i = 0; i < cs.length; i++ ){
    cs[i].style.color = cs[i].text == pp?'red':'';
  }

  if( isNaN(parseInt(pp))){
    alert("入力したページ数が無効です。");
    return;
  }else{
    location.href="#listhd";
    //p.value=pp-1;
    sethtmlW('listdt.jsp', 'tn='+pgtn+'&like='+pginlike+'&mode='+pglistmode + '&obstr=' + pgobstr
      +parawstr+'&p='+pp+'&kw='+encodeURIComponent(pgkw), listdt);
    //frms.submit();
    return;
  }
}

function chwstr1(){
 //pgwstr = '';
 parawstr='';
 pgobstr = '';
 pgyear = -1;
 pgmonth = -1;
 //listrefresh();
 sethtmlW('listhd.jsp', 'tn='+encodeURIComponent(pgtn)+'&kw='+encodeURIComponent(pgkw), listhd)
}
function chwstr(event){
  var tar = getEventTarget(event);
  pgfindkw = tar.value;
  chwstrtar();
  $('input[type=submit]').removeAttr('disabled');
}
function chwstrtar(){  // set parawstr
  var ss = document.getElementsByClassName("wstr");
  var v = "";
  var cnt = 0;
  for( i = 0; i < ss.length; i++){
   tar = ss[i];
   if( tar.tagName == "INPUT" && tar.value != "" ){
     v += "&cn="+tar.name+"&v=" + encodeURIComponent(tar.value);
    cnt++;
   }
  }
  parawstr = v;
}
function s(){ //search
  sethtmlS("list.jsp", 'tn=' + pgtn +'&kw='+encodeURIComponent(pgkw), divmain);
}
  function go(){
    frm.submit();
  }

function delitem(id, iid){
   translate2("Are you sure to delete this item data").then(e=>{
    if( window.confirm( e + "("+iid+")?" ) ){
      sethtmlW('tran.jsp','a=delitem&m='+curmode+'&tn='+pgtn+'&id='+id+'&iid='+iid, divmain);
    }
   });
}
function del(t, id, src, tgt){
  if( src == null ) src = 'tran';
  if( tgt == null ) tgt = fsmain;
  translate2("Are you sure to delete this data").then(e=>{
   if( window.confirm( e+"("+t+"."+id+")?" ) ){
     sethtmlW("del.jsp", "tn="+t+"&id="+id+"&src="+src, tgt);
   }
  });
}
function undodel(t, id, src, tgt){
  if( src == null ) src = 'tran';
  if( tgt == null ) tgt = fsmain;
  translate2("Are you sure to recover this data").then(e=>{
   if( window.confirm( e+"("+t+"."+id+")?" ) ){
     sethtmlW("del.jsp", "a=undo&tn="+t+"&id="+id+"&src="+src, tgt);
   }
  });
}
function copyas(t, id){
  var newid = window.prompt("Please input new id.", id );
  if( newid == null || newid == "" ){
  } else {
    sethtmlW("tran.jsp", "tn="+t+"&a=new&id="+id+"&newid="+newid, divmain);
  }
}
function copy(t, id){
   translate2("Are you sure to copy this data?").then(e=>{
    if( window.confirm( e ) ){
     sethtmlW("tran.jsp", "tn="+t+"&a=new&id="+id, divmain);
    }
   });
}
function approve(t, id){
   translate2("Are you sure to approve this data?").then(e=>{
    if( window.confirm( w ) ){
     sethtmlW("approvedata.jsp", "tn="+t+"&id="+id, divmain);
    }
   });
}
function save(){ // update cell value  for mynote.jsp
  var xmlhttp;
  xmlhttp=new XMLHttpRequest();
  xmlhttp.onreadystatechange=function(){
   if (xmlhttp.readyState==4 && xmlhttp.status==200){
     var s = xmlhttp.responseText;
     //document.all( "msg" ).innerHTML = s;
     ov.value = mynote.value;
     status = "saved";
     mynote.style.borderColor = "black";
    }
  }
  url = "mynote.jsp?a=save&t=" + encodeURIComponent(mynote.value);

  var params = "a=save&t=" + encodeURIComponent(mynote.value);
  xmlhttp.open("POST","mynote.jsp",true);
  xmlhttp.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
  xmlhttp.send(params);
  //window.setTimeout( "save()", interval);
}
function c(e){ // onchange   for mynote.jsp
  var tgt = getEventTarget(e);
  if( ov.value == tgt.value ){
    //document.all( "msg" ).innerHTML = "no change.";
    //status = "saved";
    return;
  }
  if( status == "saved" ){
    //msg.innerHTML='change not saved yet. <a href="javascript:save();">save now</a>';
    tgt.style.borderColor = "red";
    window.setTimeout( "save()", interval);
  }
  status = "changed";
}
function list2(o, m, wstr){  // call from menu, clear pgwstr and pgobstr
  pgkw = '';
  list4(o,m,wstr,"");
}
function list4(o, m, wstr, obstr){  // call from menu, clear pgwstr and pgobstr
  parawstr = wstr;
  pgobstr = obstr;
  pglistmode = "f";
  list3(o, m, ''); // avoid first list display
  try{ obinf.innerHTML = obstr; } catch(e){}
  //aclrwstr.title = pgwstr;
}
function list2s(o, m, wstr){  // list mode S: simple, no filter, no new, no tab, editable
  parawstr = wstr;
  pgobstr = "";
  pglistmode = "s";
  list3(o, m, '');
}
function list3(o, m, kws){
  divmain.innerHTML = "<form id=frmlst action=\"javascript:listrefresh();$('input[type=submit]').attr('disabled', 'true');\" ><p id=listpg1 style='width:100%;'></p><div style='width:100%;ooverflow-x:auto;'><table class=l><thead id=listhd></thead><tbody id=listdt></tbody></table></div><p id=listpg2></p><input type=submit style='visibility:hidden;'></form>"
     + "<fieldset><legend>Comments for list "+o+":</legend><div id=divcmt></div><img src=/img/blank.jpg onload=\"sethtmlW('slist.jsp','tn=commentlist&wstr='+encodeURIComponent('tn=\\'table\\' and tnid=\\'"
     + o + "\\''), divcmt);\"/></fieldset>";
  var para = 'tn=' + o+"&kw="+encodeURIComponent(pgkw)+"&mode="+pglistmode+parawstr;
  sethtmlW('listhd.jsp', para,listhd);
  window.history.pushState(null,null,"/20/?"+para);
  pgtn= o;
  //if(!pgbsearchdate) listrefresh();  // avoid first list display
  if( m != null )sm(m,false);
}
function setWstr(sdate){  // initiate
  var bdate = parawstr.indexOf("&cn="+sdate)>=0;;
  if( parawstr!= "" ){
   var ss = parawstr.split("&cn=");
   for( i = 0; i < ss.length; i++ ){
     var sss = ss[i].split("&v=" );
     try{ document.getElementById( sss[0].trim()).value = decodeURIComponent(sss[1].trim()); }catch(e){}
   }
  }
  if( sdate != "" && !bdate){
   if( pgyear >= 0 && pgmonth>=0){
    var str = pgyear;
    if( pgmonth != '' ) str += '-' + pgmonth;
    document.getElementById(sdate).value = str;
    chwstrtar();
    var cs = document.getElementsByName("t2");
    for( i = 0; i < cs.length; i++){
      if(cs[i].innerHTML==pgyear)cs[i].className += " cur";
    }
    cs = document.getElementsByName("t3");
    for( i = 0; i < cs.length; i++){
      if(cs[i].innerHTML==pgmonth)cs[i].className += " cur";
    }
   }
   if( pgyear == '' ){
    cs = document.getElementsByName("t2");
    document.getElementsByName("t2")[cs.length-1].className += " cur";
   }
   if( sdate != 'year' && pgmonth == '' ){
    cs = document.getElementsByName("t3");
    document.getElementsByName("t3")[cs.length-1].className += " cur";
   }
  }
  aclrwstr.title = parawstr;
    frmlst.submit();
}
function dtl3(tn, id,wstr){
  sethtmlW('tran.jsp', 'tn=' + tn+'&id='+id+'&wstr='+encodeURIComponent(wstr),divmain);
}
function dtlmode(tn, id, m){
  sethtmlW('tran.jsp', 'a='+vara+'&tn=' + tn+'&id='+id+'&m='+m+parawstr,divmain);
}
function dtl(tn, id){
  location.href="#divmain";
  sethtmlW('tran.jsp', 'a='+vara+'&tn=' + tn+'&id='+id+parawstr,divmain);
}
function sethtmlS(jsp, params, c){
  //c.innerHTML='...';
  sethtml(jsp, params, c, false);
  if( c != null ) show(c.id);
}
function sethtmlW(jsp, params, c){
  //c.innerHTML='<img src=/img/m_loading.gif>';
  sethtml(jsp, params, c, true);  
}
function sethtml(jsp, params, c, bstatus){
  sethtml(jsp, params, c, bstatus, true);
}
function sethtml(jsp, params, c, bstatus, autosave){
  var xmlhttp;
  xmlhttp=createXmlRequest();
  xmlhttp.onreadystatechange=function(){
    if (xmlhttp.readyState==4){
      if(xmlhttp.status==200){
        var s = xmlhttp.responseText;
        if( s.indexOf("<!--result-->" )>=0 )
          s = s.split("<!--result-->")[1];
        if( c!=null ){
          if(c.tagName=="INPUT" || c.tagName=="SELECT" || c.tagName=="TEXTAREA"){
            c.value=s;
            var ss=c.id.split("_");
            if( autosave) {
             try{ch(pgtn,ss[1], c.id );}catch(e){}
            }
          } else {
            c.innerHTML=s;
            c.style.background = "";
          }
        }
      } else {
        if( c!=null ){
         c.innerHTML = "failed.("+xmlhttp.statusText + ")";
         c.style.background = "";
        }
      }
      //if( pgfindkw != "" ) highlightSearchTerms(pgfindkw);
      try{
        divmsg.innerHTML = (new Date() - stime) + "ms";
      }catch(e){}
    } else if( bstatus &&  c!=null ){
      if(c.type == "textarea" )
        c.innerHTML = "loading...("+xmlhttp.readyState+")";
      else if(c.tagName=="INPUT"|| c.tagName=="SELECT"){
      } else {
        c.innerHTML = "loading...("+xmlhttp.readyState+")" + (new Date()-stime);
        c.style.background = "url(/img/m_loading.gif) no-repeat";
      }
    }
  }
  xmlhttp.open("POST",jsp,true);
  xmlhttp.setRequestHeader("Content-type", "application/x-www-form-urlencoded");
  xmlhttp.send(params);
  stime = new Date();
}

function createXmlRequest(){
  var xmlHttp;
  try{
    xmlHttp=new ActiveXObject("Msxml2.XMLHTTP");
  }catch(e){
    try{
      xmlHttp=new ActiveXObjec("Microsoft.XMLHTTP");
    } catch( ee){
      try{
        xmlHttp=new XMLHttpRequest();
      }catch(e){
        xmlHttp=false;
      }
    }
  }
  return xmlHttp;
}
function sm(m,s){
 if( s == null ){
  if( m.style.display == 'block' )
    m.style.display = 'none';
  else 
    m.style.display = 'block';
 } else {
  m.style.display = (s?"block":"none");
 }
}
function hasChinese(s){  
  var patrn=/[\u4E00-\u9FA5]|[\uFE30-\uFFA0]/gi;  
  return patrn.exec(s);
}