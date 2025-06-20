<%@page contentType="text/html;charset=utf-8"%>

<%@ taglib uri="http://java.sun.com/jsp/jstl/sql" prefix="sql"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/core" prefix="c"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/fmt" prefix="fmt"%>
<%@ taglib uri="http://java.sun.com/jsp/jstl/functions" prefix="fn"%>

<%@ include file="/sdsrest/inc/jdbx.jspf" %>
<%@ include file="/sdsrest/inc/json.jspf" %>
<%@ include file="/sdsrest/inc/jdbxLite.jspf"%>

<c:if test="${(empty whoami) or (whoami.JSESSIONIDSSO ne cookie.JSESSIONIDSSO.value)}"> <c:import url="/whoami.jsp" var="whoami_out" /> </c:if>


<%
  request.setCharacterEncoding("utf-8");

  String language = (String)session.getAttribute( "language" );
  if( language== null || "".equals(language.trim())){
    language="japanese";
    session.setAttribute("language", language);
  }

  Map<String,Object> whoami = (Map<String,Object>)pageContext.getAttribute("whoami", PageContext.SESSION_SCOPE);
  String userid = (String)whoami.get("email").toString();
  String orgid = (String)whoami.get("organization_id").toString();

  String companylist = "";
  String companylistid = "";
  //获取客户一览test2
  Map<String, Object> sqlParam = new LinkedHashMap <>();
  pageContext.setAttribute( "sqlParam", sqlParam );
  Jdbx jdbx = new Jdbx(pageContext);
  try ( java.sql.Connection conn = jdbx.getConnection() ){
	try{
          conn.setAutoCommit(false);
	  JdbxLite jdbxl = new JdbxLite( conn );
          java.sql.ResultSet rs = jdbxl.executeQuery("SELECT id , concat(id,'=',name) as company FROM app.organizations", sqlParam).rs;
	  int c = 0;
          while(rs.next()){
	     c++;
	     companylist += rs.getString("company") + "\n";
	     companylistid += rs.getString("id") + "|";
	  }
	  if(c==0){
	     companylist += "ceb5ef93-7c24-4694-bcc4-fa9a1c068951=検証用アカウント\nd403e6ab-3fd2-44d0-99c2-131c3b93084a=admin\n";
	     companylistid += "ceb5ef93-7c24-4694-bcc4-fa9a1c068951|d403e6ab-3fd2-44d0-99c2-131c3b93084a";
	  }
	}catch(Exception e){
	     conn.rollback();
	}
  }
	boolean isHC = (boolean)whoami.get("isHC");

	String srcstr = isHC ? companylistid : "";
	String srcalias		= isHC ?	companylist : orgid + "=me";
	
	String username = (String)whoami.get("display_name").toString();
	String company	= (String)whoami.get("company_name").toString();

	String appid		= isHC ?	"rrms-admin"  : "not available";
	String appkey		= isHC ? 	"63c5cc2de4b1870b9f5bd75a8f14326e7fe4e673" : "not available";
	String appcode		= isHC ? 	"6da16d8cb2e3387f9a3aec5345bddf57e8232150" : "not available";
%>

<head>
<link rel="stylesheet" type="text/css" href="/chat/20/pico.css">
<link rel="stylesheet" type="text/css" href="/chat/20/icon.css?v=09">

<script src="/chat/20/common.js" type="text/javascript"></script>
<title>RRMSサポートセンター</title>
<style>
	body * {
		font-size: 14px;
		--font-size: 14px;
		font-family:  'Noto Sans Japanese', var(--font-family);
	}
	body {background: #ccc;}
	#main	{
		margin: 0 auto; 
		max-width: /*1200px*/; 
		padding: 20px; 
		background: #fff;
		height: 100%;
	}
	#main	{
		display: grid;
		grid-gap: 20px;
		grid-template-columns: 0.6fr repeat(3, 1fr) 0.6fr;
		grid-template-areas:"head head head head head" "open doing test confirm close";
	}
	#main > div.head {grid-area: head}
	div.open	{grid-area: open}
	div.doing	{grid-area: doing}
	div.test	{grid-area: test}
	div.confirm	{grid-area: confirm}
	div.close	{grid-area: close}
	div.open, div.doing, div.test, div.confirm, div.close {
		box-shadow: 0 2px 2px 2px #ccc;
		height: calc(100vh - 110px);
		border-radius: 4px;
	}
	div.open 	.list-head {padding: 4px 8px; background: #bdbeff}
	div.doing	.list-head {padding: 4px 8px; background: #84c3ff}
	div.test	.list-head {padding: 4px 8px; background: #9cdee2}
	div.confirm	.list-head {padding: 4px 8px; background: #9fdfa8}
	div.close	.list-head {padding: 4px 8px; background: #eee}
	.grid2	{
		display: grid; 
		grid-template-columns: 1fr;
		grid-template-rows	: auto 1fr;
	}
	div.open > ul, div.doing > ul, div.test > ul, div.confirm > ul, div.close > ul, div.freeze > ul {
		overflow-y: auto;
		margin-bottom: 0;
		padding-left: 0;
	}
	ul > .item {
		border-bottom: solid 4px #ccc;
		padding: 4px 8px; 
	}
	.grid2-2 {
		display: grid; 
		grid-template-columns: 1fr;
		grid-template-rows	: auto 40vh 1fr;
	}
	div.freeze {overflow: hidden; }
	div.freeze > .list-head {background: #edd; }
	.base-tag	{
		border: 1px solid #333;
		padding: 0 8px; 
		display: inline-block;
		border-radius: 6px;
		margin-right: 10px;
	}

/* 过滤器 */
	.src-filter {
		position: absolute;
		top: 10;
	}
	.src-filter span {
		border-radius: 4px; 
		border:solid 1px #999; 
		padding: 2px 10px; 
		margin: 0 4px;
		cursor: pointer;
	}
	.src-filter .focus {color: #fff; background: #999;}

/* 基本外观 */
	button.outline {
		height: 30px;
	    margin: 0;
	    padding: 4px;
	}
	input[type=Date] {
		width: 220px !important;
		margin: 0;
		padding: 0 20px !important;
		height: 30px !important;
	}
	select.single {
	    padding: 4px 20px;
	}
	
	.grid3 {
	    display: grid;
	    grid-template-columns: auto 1fr auto;
	}

	select.compact {
		padding: 0px 10px;
		margin-bottom: 0;
		display: inline-block;
		width: auto;
		margin-right: 10px;
	}
	
	/* 弹出提示 */
	.flyhint {
		position:fixed;
		top: 0;
		left: 0;
		z-index: 99;
		opacity:0;
		color: red;
		background: rgba(255,255,255,0.5);
		font-size:20;
	}
	.flyhint.flyup {
		animation: flyup 1s;
		animation-duration: 2s !important;
	}
	@keyframes flyup {
		0%		{opacity:1;}
		100%	{opacity:0; margin-top:-30px; display:none;}
	}

	/* 文件上传和履历 */
	#qq_uploader {
		background: #bdebff80;
	}
	#qq_uploader:hover, #qq_uploader[aria-label=over]  {
		background: #bdebff;
	}
	#attlst > div {
		float: none !important;
		display: inline-block;
	}

/*非表示*/
	.toggle-button {
	  background-color: #787878;
	  color: white;
	  border: none;
	  padding: 5px 10px;
	  margin: 0px;
	  cursor: pointer;
	  width: 40px;
	  font-weight: bold;
	  display: inline-block;
	  float:right;
	}
	
	.hidden {
	  display: none;
	}
	
	.visible {
	  display: block;
	}
</style>
</head>


<body>
<main id="main" v-scope>
	<div class="head" style=" text-align: center; ">
		<span>
			<a href="/chat/" target="_blank" style="font-size: 28px;">RRMSサポートセンター</a>
		</span>
		<button @click="open('chat.jsp?cid=new&src=' + bus.src, '_blank')" class="outline" style="margin:0 10px ; width: 100px; display: inline-block">新規＋</button>
		<div class="src-filter" v-if="bus.srcarr.length > 1">
			<select @change="listload(bus.src)" v-model="bus.src" class="compact">
				<option v-for="src in bus.srcarr" :value="src">{{srcshow(src) || '全体'}}</option>
			</select>
		</div>
		<div class="src-filter" style="right:0;" v-if="bus.srcarr.length > 1">
			<input type="text" placeholder="タイトルを検索する" style="    width: 600;
			    margin: 0 20;
			    padding: 10;
			    height: 40;"
			    v-model="bus.keyword"
			    @change="listfilter(bus.keyword)"
			    >
		</div>
	</div>
	
	<div class="open grid2">
		<div class="list-head">
			ご要望（ハニカム受付中）
			({{ bus.cat0.length}})
		</div>
		<ul>
			<template v-for="row in bus.cat0">
				<div v-scope="{$template:'#list-item'}" class="item"></div>
			</template>
		</ul>
	</div>
	<div class="doing grid2">
		<div class="list-head">
			ハニカム対応中
			({{ bus.cat10.length}})
		</div>
		<ul>
			<template v-for="row in bus.cat10">
				<div v-scope="{$template:'#list-item'}" class="item"></div>
			</template>
		</ul>
	</div>
	<div class="test grid2">
		<div class="list-head">
			ユーザー様対応中
			({{ bus.cat50.length}})
		</div>
		<ul>
			<template v-for="row in bus.cat50">
				<div v-scope="{$template:'#list-item'}" class="item"></div>
			</template>
		</ul>
	</div>
	<div class="confirm grid2">
		<div class="list-head">
			ユーザー様承認待ち
			({{ bus.cat80.length}})
		</div>
		<ul>
			<template v-for="row in bus.cat80">
				<div v-scope="{$template:'#list-item'}" class="item"></div>
			</template>
		</ul>
	</div>
	<div class="close grid2-2">
		<div class="list-head">
			ハニカム対応完了
			({{ bus.cat100.length}})
		</div>
		<ul>
			<template v-for="row in bus.cat100">
				<div v-scope="{$template:'#list-item'}" class="item" style="background: #ddd"></div>
			</template>
		</ul>
		<div class="freeze grid2">
			<div class="list-head" style="margin-top: 10px; ">
				保留
				({{ bus.cat200.length}})
			</div>
			<ul style="">
				<template v-for="row in bus.cat200">
					<div v-scope="{$template:'#list-item'}" class="item" style="background: #ddd"></div>
				</template>
			</ul>
		</div>
		<div class="freeze grid2">
			<div class="list-head" style="margin-top: 10px;background-color: #b1b1b1; " @click="tagDisplay()">
				非表示
				({{ bus.cat999.length}})
				<button class="toggle-button" onclick2="toggleContent()">+</button>
			</div>
			<ul id="display" style="display:none;">
				<template v-for="row in bus.cat999">
					<div v-scope="{$template:'#list-item'}" class="item" style="background: #ddd"></div>
				</template>
			</ul>
		</div>
	</div>
</main>
<div class="flyhint"></div>

<style>
/* 列表内容 */
	.item > a:hover > * {background: #bdebff6b }
	.row-head {
		display: grid;
		grid-template-columns: 1fr auto ; /* 30px ;*/
		grid-gap: 2px 10px;
		color: #000;
	}
	.row-head  > .question { font-weight: 700; }
	/*.row-head > .deadline, row-head > .complete {text-align: right; }*/
	.deadline > span {display: inline-block; width: 55px;}
	.row-body {
		max-height: 60px; 
		overflow: hidden; 
		word-break: break-all;
		color: #333;
		font-style: italic;
		font-size: 13px;
		margin-bottom: 6px;
	}
	.tags, .links {margin-top: 4px; line-height: 30px;}	
	.tags > span {
		border-radius: 4px; 
		border:solid 1px #999; 
		padding: 2px 10px; 
		margin: 0 4px;
	}
	.src	{background: #ddd;}
	.brick	{display: inline-block; }
	
</style>

<template id="list-item">
		<a :href="linkget(row)" target="_blank">
			<div class="row-head">
				<div class="question">
					<span style="color: #999">{{rowidstr(row) + ' '}}</span>
				</div>
				<div class="deadline">
					<span v-if="row.state < 100" style="color: #999; ">
						<span class="brick">希望日</span>
						<span class="brick">{{datefix(row.deadline)}}</span>
					</span>
					<span v-if="row.state > 0 && row.state < 100">
						<span class="brick">予定日</span>
						<span class="brick">{{datefix(row.schedule)}}</span>
					</span>
				</div>
				<!--<div class="complete">進捗{{row.complete || 0}}</div>-->
			</div>
			<div><b>{{row.title}}</b></div>
			<div class="row-body">
				<span :style="{color: row.basetag == BASEtags.failed ? 'red': '#000'}" class="base-tag">{{row.basetag || BASEtags.newone}}</span>
				<span v-if="![row.replyBy || row.created_by, row.readBy].join().includes(userid)" style="color: red; ">未読　</span>
				<span v-if="row.reply"> ▻ {{row.reply}}</span>
				<span v-else>{{row.body}}</span>
			</div>
		</a>
			<div class="tags">
				<span v-if="row.isdev" style="color: blue; ">{{'追加開発' + (row.fee ? '(' + row.fee + ')' : '')}}</span>
				<span v-for="tag in s2arr(row.tags)">{{tag}}</span>
			</div>
		
			<div class="links"@click.stop="" v-if="isHC()">
				<span style="color: #000" v-if="row.links">リンク：</span>
				<span v-html="linkshow(row.links)"></span>
			</div>
		
</template>
</body>

<%@include file="/20/commonJS.jsp"%>
<script type="text/javascript" charset="UTF-8"  src='/chat/20/axios.min.js?v=1.0'></script> 
<script type="text/javascript" charset="UTF-8"  src='/chat/20/petite-vue.iife.js'></script> 
<script>
	let srcalias	= `<%=srcalias%>`
	<%@include file="chat.js"%>
</script>


<script>
	let bus 	= PetiteVue.reactive({
					keys		: ['cat0', 'cat10', 'cat50', 'cat80', 'cat100', 'cat200', 'cat999'],
					cat0		: [],
					cat10		: [],
					cat50		: [],
					cat80		: [],
					cat100		: [],
					cat200		: [],
					cat999		: [],
					src			: '',
					srcarr		: ['', ...'<%=srcstr%>'.split('|').filter(e => e)],
					keyword		: '',
				})
				
	let listload	= (src = '') => {
		bus.src		= src
		return net('//chatlist.allWithReply@chat', {src})
					.then(rows => {
						bus.keys
						.forEach((key, kid) => bus[key] = rows
							.filter(row => row.state == key.slice(3))
						);
						
						let id		= bus.srcarr.indexOf(src)
						let para	= id < 0 ? '' : 'src=' + id
						if(para 	== location.search) return 
						history.pushState({}, '', location.pathname + '?' + para)
					})
	}
	
	let listfilter	= (keyword = '') => {
		bus.keyword	= keyword
		listload(bus.src).then(() => {
		    bus.keys.forEach((key) => { 
		        bus[key] = bus[key].filter(row => row.title.indexOf(bus.keyword) > -1);
		    });
		});
	}

	let srcget		= () => {
						let id	= location.search.split('src=')[1]
						return	bus.srcarr[id] || ''
					}
	
	let listcat		= (cat) => {
		let chk		= row => cat == 'not100' ? row.state != 100 : row.state == cat
		let arr		= bus.chatlist.filter(chk)
		return		arr
	}
	
	let linkget		= (row) => {
		let src		= isHC() ? '&src=' + row.src : '' 
		return 		'chat.jsp?cid=' + row.cid + src
	}

	let tagDisplay	= () => {
		  const button = document.querySelector('.toggle-button');
		  if (display.style.display=='none') {
			display.style.display=''
		    button.textContent = '−'; // 切换为“−”表示可以收起
		  } else {
			display.style.display='none'
		    button.textContent = '+'; // 切换为“+”表示可以展开
		  }
	}
	
	// 初始化
	PetiteVue.createApp().mount("#main");
	listload(srcget())
</script>

