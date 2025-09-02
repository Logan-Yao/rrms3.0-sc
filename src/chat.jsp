<html>

<head>
<link rel="stylesheet" type="text/css" href="/chat/20/pico.css">
<link rel="stylesheet" type="text/css" href="/chat/20/icon.css?v=09">

<script src="/chat/20/common.js" type="text/javascript"></script>
<title>RRMSサポート詳細</title> 
<style>
	body * { 
		font-size: 14px;
		--font-size: 14px;
		font-family:  'Noto Sans Japanese', var(--font-family);
	}
	body {background: #ccc;}
	#main	{
		margin: 0 auto; 
		max-width: 1200px; 
		padding: 10px 20px 20px 20px; 
		background: #fff;
	}
	
	.head >.title	{
		font-size: 1.5rem; 
		font-weight: 700; 
		padding: 10px; 
		display: flex;
		align-items: center;
	}
	.head > div > .body, .item > .body {white-space: pre-wrap; }
	.head > .status	{margin-bottom: 16px;}
	
	.replylist, .replylist > div {margin-bottom: 1rem;}
	.replylist > div > .grid3 > .item, div.reply > .grid3 >.detail, div.tag-link {
		border: solid 1px #ccc;
		border-radius: 2px ;
		padding: 10px;
		word-break: break-all;
	}
	.tag-link {background: #e1eecc6e;}
	.item > .status {
		margin-bottom: 1em;
		}
	.avatar {
		width: 30px;
		height: 30px;
		border-radius: 50%;
		margin: 0 6px 0 4px;
		font-size:20px; 
		text-align: center;
		font-weight: 900;
		line-height: 1.5;
		background: url("data:image/svg+xml,%3Csvg xmlns='http://www.w3.org/2000/svg' width='24' height='24' viewBox='0 0 24 24'%3E%3Cpath fill='%23ddd' d='M12 19.2c-2.5 0-4.71-1.28-6-3.2.03-2 4-3.1 6-3.1s5.97 1.1 6 3.1a7.232 7.232 0 0 1-6 3.2M12 5a3 3 0 0 1 3 3 3 3 0 0 1-3 3 3 3 0 0 1-3-3 3 3 0 0 1 3-3m0-3A10 10 0 0 0 2 12a10 10 0 0 0 10 10 10 10 0 0 0 10-10c0-5.53-4.5-10-10-10z'/%3E%3C/svg%3E");
		background-size: cover;
	}
	.avatar.favicon {
		background: linear-gradient(rgb(255 255 255 / 80%), rgb(255 255 255 / 80%)), 
					url('data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAABAAAAAQCAYAAAAf8/9hAAAAAXNSR0IArs4c6QAAAARnQU1BAACxjwv8YQUAAAAJcEhZcwAADsQAAA7EAZUrDhsAAADWSURBVDhP3ZPBCQIxEEVTgiVYiqVYgiXYgeDNkzYgFuBB8OZpbwqiiCCCLLiKCIsgIy84IVlj9uDNDx8mkz8zIfkx8iOSDYbLi2UKppedpbvIpSif75TI7HCX1ngvpr+yJCanQEsNtYYAUXO0kd31Ie3p0RVWyR4atKxtrTaATNH4G33NPzaYbG+1l4hG1x8NNMmU2DPGtCbLS/csStYYiGmQOKah1jkRUzQG60DEZP8kEA1aRWBlHNaZn4ICn+z5jgXRv4DbqndALobkZ9I7SCHZoB4iL5KrLYzC4/adAAAAAElFTkSuQmCC');
		background-size: cover;
	}
	.bg-gray	{background: #eee; }
	.file-hide	{margin: 4px; }
	.file-hide	label {display: inline-block; }

	#editor {
		border: solid #bbb 2px;
		border-radius: 4px;
		outline: none;
		min-height: 10rem;
		margin-bottom: 0.5rem;
		padding: 4px 10px 2rem 10px;
	}
	#editor:empty:before {
		content: attr(placeholder);
		font-weight: 500;
		color: #999;
	}
	#editor:focus {
		border-color: rgb(66, 142, 222);
	}
	
	div.reply > .action {text-align: right;}

/* date 选择器 点击就弹出 */
	input[type='date'] {position: relative;}
	input[type='date']::-webkit-calendar-picker-indicator {
			position: absolute;
			right: 0;
			padding-left: calc(100% - 40px);
			padding-right: 10px;
		}


/* 基本外观 */
	.w-100 {width: 100px;}
	.w-150 {width: 150px;}
	.w-200 {width: 200px;}
	.min-w-100 {min-width: 100px;}
	button.outline {
		height: 30px;
		margin: 0;
		padding: 4px 10px;
		display: inline-block;
	}
	input[type=Date] {
		width: 140px !important;
		margin: 0;
		padding: 0 20px 0 10px !important;
		height: 24px !important;
	}
	select.single {
	    padding: 4px 20px;
	}
	
	.grid3 {
	    display: grid;
	    grid-template-columns: auto 1fr auto;
	}
	.base-tag, .tag {
		border: 1px solid #999;
		padding: 4px 8px; 
		display: inline-block;
		border-radius: 6px;
		margin-right: 10px;
	}
	.dock	{
		padding: 16px; 
		box-shadow: 0px 0px 4px 2px #ddd; 
		margin: 10px 0;
	}
	.red {color: red;}
	.brick {
		display: inline-block;
	}
	
	label.outline {
		display: inline-block;
		padding: 2px 10px;
		border: solid 1px #ccc;
		border-radius: 4px;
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
</style>
</head>


<body>
<main id="main" v-scope>
	<div v-if="bus.chat.cid == 'new'">
		<div class="head">
			<div class="status">
				<a href="./" target="_blank">RRMSサポートセンター</a> 》
				<span style="border-radius: 4px; border:solid 1px #999; padding: 2px 10px; ">
					<span @click="clippaste(rowidstr(bus.chat));">
						{{rowidstr(bus.chat)}}
					</span>
				</span>
			</div>
		</div>
		<div class="grid3">
			<div class="w-100">タイプ：</div>
			<div style="margin: 0 0 10px  0; ">
				<label v-for="(text, tid) in bus.basetags" class="brick" style="margin: 0 10px; ">
					<input type=radio name="basetag" v-model="bus.chat.basetag" :value="text">
					<span :class="BASEtags.failed == text ? 'red' : '' ">{{text}}</span>
				</label>
			</div>
		</div>
		<div>
			<input v-model="bus.chat.title" placeholder="タイトル" style="height: 40px; font-weight: 700;">
		</div>
		<div class="grid3">
			<div class="w-100">完了希望日：</div>
			<input type="date" v-model="bus.chat.deadline" :min="dt().ymd" onfocus="this.showPicker && showPicker()">
		</div>
	</div>
	<div v-else>
		<div class="head">
			<div class="status">
				<a href="./" target="_blank">RRMSサポートセンター</a> 》
				<span style="border-radius: 4px; border:solid 1px #999; padding: 2px 10px; ">
					<span v-if="!location.hostname.includes(bus.chat.src)" @click="clippaste(rowidstr(bus.chat));">
						{{rowidstr(bus.chat)}}
					</span>
					<span v-else>{{(bus.chat.cid+ '').padStart(3, '0')}}</span>
				</span>
				
				<span> &nbsp; {{bus.chat.created_at}}&nbsp; に作成</span>
				(<b>{{userchk(bus.chat)}}</b>)
			</div>
			<div class="grid3">
				<div>
					<select v-model="bus.chat.state" @change="chatupdate3()" :style="'background: ' + stateset.keychk(bus.chat, 'color')" class="compact">
						<option v-for="row in stateset.bounds" :value="row.state" style="background: #eee;">
							{{row.text}}
						</option>
					</select>
					<svg
						width="30"
						height="28"
						viewBox="0 0 24 24"
						class="star-svg"
						@click="toggleFavorite"
						>
						<path
							:fill="bus.isFavorited ? '#3399ff' : '#ffffff'"
							stroke="#3399ff"
							stroke-width="2"
							stroke-linejoin="round"
							stroke-linecap="round"
							d="M12 17.27L18.18 21l-1.64-7.03L22 9.24l-7.19-.61L12 2
							9.19 8.63 2 9.24l5.46 4.73L5.82 21z"
						/>
					</svg>
				</div>
				<i></i>
				<div>
					<span>完了希望日：</span>
					<input type="date" v-model="bus.chat.deadline" @change="chatupdate3()" :min="dt().ymd" style="margin-bottom: 0" onfocus="this.showPicker && showPicker()">
					<span>納品予定日：</span>
					<input type="date" v-model="bus.chat.schedule" @change="chatupdate()" :min="dt().ymd" style="margin-bottom: 0" onfocus="this.showPicker && showPicker()" :disabled="!bus.isHCFlag">
					<!--<span>進捗：-->
						<!--<select class="compact" v-model="bus.chat.complete" @change="chatupdate3()">-->
							<!--<option v-for="num in '10,20,30,40,50,60,70,80,90'.split(',')">{{num}}%</option>-->
						<!--</select>-->
					<!--</span>-->
					<span class="file-hide">
						<select v-model="bus.chat.filehide" class="compact"  :class="bus.chat.filehide ? 'bg-gray' : ''">
							<option value="">添付ファイル全員開示</option>
							<option value="admin">添付ファイル管理者開示</option>
						</select>
					</span>
				</div>
			</div>
			<div class="title">
				<span class="base-tag" :class="bus.chat.basetag == BASEtags.failed ? 'red' : '' ">{{bus.chat.basetag}}</span> {{bus.chat.title}}
			</div>
			<div>
				<div class="body" v-html="linkfix(bus.chat.body)" style="padding-left: 40px;"></div>
				<br>
				<div v-if="(bus.chat.files || []).length" class="attachment"><hr>
					<div v-for="file in bus.chat.files">
						<a :href="'uploads/c' + bus.chat.cid + '/' + file.filename" @click="filedown(event, bus.chat, file)">{{file.filename}}</a>
					</div>
					<br>
				</div>
				<div>
					<span v-if="(bus.chat.tags || '').trim()">
						<span class="tag" v-for="row in bus.chat.tags.trim().split(/\s+/)">{{row}}</span>
					</span>
					<span class="tag" v-if="bus.chat.isdev" style="color: blue;">
						追加開発要
						<span v-if="bus.chat.fee"> ({{bus.chat.fee}})</span>
					</span>
				</div>
			</div>
			<div v-if="bus.isHCFlag" class="dock">
				<div class="grid3" style="align-items: center;">
					<b>ハニカム専用</b>
					<div>
						<div v-html="linkshow(bus.chat.links)　|| '<i>例：SR2345 SO1234-56 CMT123.456</i>'" style="padding: 4px 4px 4px 19px;"></div>
					</div>
					<button @click="bus.tagedit = !bus.tagedit" class="outline">
						{{bus.tagedit ? '折り畳み ▲' : '編集・変更'}}
					</button>
				</div>
				<div v-if="bus.tagedit">
					<div class="grid3" style="padding: 10px 0; ">
						<div class="w-100">担当者：</div>
						<select v-model="bus.chat.requester" style="margin: 0;
							    height: 40px;
							    width: 160px;
							    font-size: 15;
							    padding: 5 10;"
								@change="chatupdate()">
								<option v-for="item in bus.requesterlist" :value="item.email">{{item.name}}
						</select>
					</div>
					<div class="grid3" style="padding: 10px 0; ">
						<div class="w-100">SRリンク：</div>
						<div style="position: relative;">
							<input v-model="bus.chat.links" @change="chatupdate()" style="height: 40px; margin-bottom: 0">
							SRの間は半角スペースを区切りしてください
							<br>
							<span style="
								width: 500px;
							    border: solid 1px #b7c2c9;
							    display: inline-block;
							    white-space: break-spaces;
							    padding: 10;
							    min-height: 100;
							    background-color: #f9f9f9;" v-show="!bus.hc_cmt_edit" v-html="autoLink(bus.chat.hc_cmt)">
							</span>
							<input type="button" style="
							  height: 40px; 
							  width: 80px;
							  margin-bottom: 0;
							  margin-left: 10;
							  font-size: 14;
							  padding: 10;
							  position: absolute;
							  bottom: 0;" v-show="!bus.hc_cmt_edit" value="編集" @click="bus.hc_cmt_edit=true" />
							<textarea v-show="bus.hc_cmt_edit" style="
								max-width:500px;" v-model="bus.chat.hc_cmt" placeholder="社内メモ(SOとか、メモを記載するのが目的。)"></textarea>
							<input type="button" style="
							  height: 40px; 
							  width: 80px;
							  margin-bottom: 0;
							  margin-left: 10;
							  font-size: 14;
							  padding: 10;
							  position: absolute;
							  bottom: 20;" v-show="bus.hc_cmt_edit" value="保存" @click="bus.hc_cmt_edit=false;chatupdate()" />
						</div>	
						<div>
							<select v-model="bus.by" style="margin: 0;
							    height: 40px;
							    width: 160px;
							    font-size: 15;
							    padding: 5 10;">
								<option v-for="item in bus.bylist" :value="item.id">{{item.name}}
							</select>
							<input type="button" value="SR作成" :disabled="bus.by==''" @click="newsr()" style="height: 40px; 
							  width: 80px;
							  margin-bottom: 0;
							  font-size: 14;
							  padding: 10;" />
						</div>
					</div>
					<div class="grid3">
						<div class="w-100">タイプ：</div>
						<div style="margin: 0 0 10px  0; ">
							<label v-for="(text, tid) in bus.basetags" class="brick" style="margin: 0 10px; ">
								<input type=radio name="basetag" v-model="bus.chat.basetag" :value="text" @change="chatupdate()">
								<span :class="BASEtags.failed == text ? 'red' : '' ">{{text}}</span>
							</label>
						</div>
					</div>
					<div class="grid3">
						<div class="w-100">難易度：</div>
						<div>
							<label v-for="str in bus.tag1s" class="brick" style="margin: 0 10px; ">
								<input type=radio v-model="bus.tag1" @change="tag1chk()" name="tag1" :value="str">{{str.at(0)}}
							</label>
						</div>
					</div>
					<div class="grid3">
						<div class="w-100">タグ：</div>
						<div>
							<input v-model="bus.chat.tags" @change="chatupdate()" placeholder="例：製品編集・英語名称　報告機能・ワード" style="height: 30px;margin: 0; ">
							タグの間は半角スペースを区切りしてください
						</div>
					</div>
					<div class="grid3">
						<div class="w-100">優先順位：</div>
						<div class="w-100">
							<input v-model="bus.chat.hc_prior" @change="chatupdate()" placeholder="" style="height: 30px; ">
							
						</div>
					</div>
					<div class="grid3">
						<div class="w-100">追加開発：</div>
						<div>
							<label class="brick">
								<input type=checkbox :checked="!!bus.chat.isdev" @change="bus.chat.isdev = !bus.chat.isdev *1;  chatupdate()">
								{{ bus.chat.isdev ? '要' : '否'}}
							</label>
							<span>
								<input v-if="bus.chat.isdev" v-model="bus.chat.fee" @change="chatupdate()" placeholder="見積金額" style="width: 240px; height: 24px; margin-bottom: 0; padding: 0 10px;">
							</span>
						</div>
					</div>
					<hr>
					<div class="grid3">
						<div class="w-100">メール送信：</div>
						<button @click="mailload()" class="outline w-100">送信画面へ</button>
					</div>
					<div v-scope="{$template: '#pop-window'}"></div>
				</div>
			</div>
		</div><br>
	</div>
	
	<!-- 回信编辑框 -->
	<div class="reply">
		<div class="grid3">
			<div :class="char0get(userid) ? 'avatar': 'avatar favicon'"></div>
			<div>
				<button @click="tpladd()" class="contrast outline w-100" style="width: auto; margin-bottom: 6px;">依頼フォーマット</button>
				<div id="editor" @input="replychk(event)" class="detail" @paste="pastechk()" @focusout="draftchk()" contenteditable="plaintext-only" :placeholder="bus.chat.cid == 'new' ? bus.cmt.new : bus.cmt.str"></div>
			</div>
		</div>
				<div style="padding-left: 40px;">
			<div class="grid3">
			<label
			  @dragover.prevent
			  @dragenter.prevent
			  @drop.prevent="handleDrop"
			  style="display: inline-block; 
				width: auto; 
				border: 1px solid #999; 
				padding: 10px 20px; 
				border-radius: 4px; 
				text-align: center; 
				cursor: pointer;
				color: #fff;
    			background: #1095c1;"
			>
			  <input id="fileInput" type="file" multiple @change="filechk" style="display: none;">
			  ファイルをドラッグ＆ドロップ または クリックで選択
			</label>
				<!--<i style="margin: auto 0; ">({{bus.exts.join('、')}})</i>-->
				<i></i>
				<button @click="bus.chat.cid == 'new' ? chatadd(): chatreply()" :disabled="!bus.body || !bus.chat.title" class="contrast outline w-100">
					送信
				</button>
			</div>
			<div style="padding-left: 40px; ">
				<div v-for="(file, fid) in bus.files" style="color: rgb(16, 149, 193);">
					{{fid + 1}} ) {{file.alias || file.name}}
					<a href="javascript:void(0);" @click="removeFile(fid, 'files')"><img style="padding: 0 15;height: 20;" src="/img/delete.png"></a>
				</div>
				<div v-for="(file, fid) in bus.pastefiles" style="color: rgb(16, 149, 193); ">
					{{fid + 1 + bus.files.length}} ) 【ペスト】 {{file.alias || file.name}}
					<a href="javascript:void(0);" @click="removeFile(fid, 'pastefiles')"><img style="padding: 0 15;height: 20;" src="/img/delete.png"></a>
				</div>
				<button v-if="bus.files.length　|| bus.pastefiles.length" @click="bus.files = [], bus.pastefiles = []" class="contrast outline w-150">
					添付内容を削除する
				</button>
			</div>
			<div>
				【添付ファイルに関するご注意】
				<br>添付可能なファイル形式は、以下のいずれかとなります： {{bus.exts.join('、')}}
				<br>1ファイルあたりの上限サイズは5MB、同時にアップロード可能なファイル数は最大5ファイルです。
				<br>なお、アップロードされたファイルの保存期間は1カ月間となっておりますので、あらかじめご了承ください。
			</div>
		</div>
		<hr>
	</div>
	
	<div><center>
		<button v-if="notread()" 
			class="contrast outline w-100" @click="readchg()" style="color: red;">
			既読にする
		</button></center>
	</div>
	
	<!-- 回复列表，倒序 -->
	<div class="replylist">
		<div v-for="(row, rid) in bus.list">
			<div v-if="row.body.startsWith('[[mail-log]]') && bus.maillogShow" class="log bg-eee">
				{{row.body}} on {{row.created_at}}
			</div>
			<div v-else class="grid3">
				<div :class="char0get(row.created_by) ? 'avatar': 'avatar favicon'">{{row.created_by?.at(0)?.toUpperCase()}}</div>
				<div class="item">
					<div class="status grid3">
						<b>{{userchk(row)}}</b> 
						<span style="color: #999;" @click="clippaste(rowidstr(bus.chat) + '/' + timefix(row.created_at))">
							&nbsp;  {{row.created_at}}
						</span>
						<div v-if="bus.isHCFlag">
							<select v-model="row.sr" style="margin: 0;
							    height: 40px;
							    width: 160px;
							    font-size: 15;
							    padding: 5 10;">
								<option v-for="(sr,srid) in bus.srarr" :value="sr">{{sr}}
							</select>
							<select v-model="row.by" style="margin: 0;
							    height: 40px;
							    width: 160px;
							    font-size: 15;
							    padding: 5 10;">
								<option v-for="item in bus.bylist" :value="item.id">{{item.name}}
							</select>
							<input type="button" value="SRへ転記" :disabled="row.by==''" @click="newcomment(row)" style="height: 40px; 
							  width: 80px;
							  margin-bottom: 0;
							  font-size: 14;
							  padding: 10;" />
						</div>
					</div>
					<div class="body" v-html="linkfix(row.body)"></div>
					<div v-if="(row.files || []).length" class="attachment"><hr>
						<div v-if="fileishide(bus.chat.filehide)" class="bg-gray">添付ファイル：管理者以外非公開</div>
						<div v-else>
							<div>
								<div v-for="file in row.files">
									<span v-if="bus.chat.filehide">(管理者のみ開示) &nbsp; &nbsp; </span>
									<a :href="'uploads/' + file.rid + '/' + file.filename" @click="filedown(event, row, file)">
										{{file.filename}}
									</a>
								</div>
							</div>
						</div>
					</div>
				</div>
			</div>
		</div>
	</div>

</main>
<div class="flyhint"></div>

<%@include file="pop-window.html"%>

<%@include file="/20/commonJS.jsp"%>
<script type="text/javascript" charset="UTF-8"  src='/chat/20/axios.min.js?v=1.0'></script> 
<script type="text/javascript" charset="UTF-8"  src='/chat/20/petite-vue.iife.js'></script> 
<script type="text/javascript" charset="UTF-8"  src='/chat/20/jquery-1.6.1.min.js'></script> 
<script>
	<%@include file="chat.js"%>
	$(document).ready(e => e)
</script>

<script>
	let bus 	= PetiteVue.reactive({
					chat		: {
									title		: '', 
									body		: '', 
									deadline	: '', 
									schedule	: dt(dt().ts + 1000*3600*24 * 7).ymd, // デフォルトで、起票日の1週間後
									created_by 	: '', 
									tags		: '',
									tagshc		: '',
									basetag		: BASEtags.newone, 
									filehide	: '',
									links       : '',
									requester	: ''
									},
					basetags	: 'failed,defect,improve,newone'.split(',').map(key => BASEtags[key]),
					list		: [],
					reply		: '',
					body		: '',
					bodyold		: '',
					isDragging	: false,
					files		: [],
					pastefiles	: [],
					exts		: '.txt .pdf .docx .pptx .xlsx .png .jpg'.split(' '),
					cmt			: {
									new	: 'ご要望や修正ご希望内容の詳細をご記入ください。\nご記入が難しい場合はURLの貼	り付けや、キャプチャをご添付ください。',
									str	: 'コメントを書く',
								},
					hc_cmt_edit	: false, 
					popup		: false,
					mail		: {},
					maillogShow	: userid.endsWith('@honeycomb-tr.com'),
					tag1s		: ['低難度', '中難度', '高難度'],
					tag1		: '低難度',
					// sr create
					by			: '',
					bylist		: [
									{id:'nishi@honeycomb-tr.com',	name:'RRMS-西隆志'},
									{id:'chenxu@honeycomb-tr.com',	name:'RRMS-陳許'},
									{id:'sato.r@honeycomb-tr.com',	name:'RRMS-佐藤梨香'},
									{id:'ooka@honeycomb-tr.com',	name:'RRMS-大岡祥子'},
									{id:'zhengyh@honeycomb-tr.com',	name:'IT-鄭葉鴻'},
									{id:'nitl@honeycomb-tr.com',	name:'IT-倪通林'},
								  ],
					srarr		: [],
					isHCFlag	: false,
					isFavorited	: false,
					favoritedid	: '',
					requesterlist: [],
				})

	let tpladd		= () => {
		str			= `
１．ご要望・問題箇所をご教示ください。（機能名、ID等）
２．ご要望内容の詳細をご教示ください。
３．どのように操作するとその問題が起きるか、ご教示ください。
					`.trim()
		bus.body	= editor.innerText = str
	}
    let toggleFavorite = () => {
    	if (bus.isFavorited) {
			bus.isFavorited = false;
			axios.delete('/api/customer/favorite', {
				data: {
				ids: [bus.favoritedid.toString()]
				},
				...getheadset()
			});
		} else {
			bus.isFavorited = true;
			axios.post('/api/customer/favorite',{
				"targetType": 3,
				"name": '#' + bus.chat.cid + '-' + bus.chat.title,
				"target": "/chat/chat.jsp?cid="+bus.chat.cid+"&src="+bus.chat.src,
				"describe": ""
			},getheadset())
		}
  	}
	let chatadd		= () => { // 追加新主题
		let chat	= bus.chat
		chat.body	= bus.body
		net('//chatlist-add4', chat)
					.then(([res]) => {
						if(!res)		return Promise.reject(alert('記録追加失敗しました。'))
						
						Object.assign(chat, res)
						let files		= bus.files.concat(bus.pastefiles)
						return			files.length ? fileupload(0, files) : []
					})
					.then(ids => {
						// 直接刷新页面
						location.href	= location.pathname + '?cid=' + chat.cid  + '&src=' + chat.src
					})
	}
	
	let chatget		= () => { // 获取主题和所有回复。
		let chat	= bus.chat
		return		net('//chatlist.cid', chat)
					.then(([res]) => {
						chat		= res || {}
						return		res ? net('//chatreply.cid.desc', chat)	: Promise.reject('no chat found.')
					})
					.then(rows => {
						chat.files		= jpar(chat.files || '[]')
						chat.filehide	= chat.filehide	|| ''
						chat.basetag	= chat.basetag	|| BASEtags.newone
						
						bus.chat		= chat
						bus.list		= rows
						bus.tag1		= bus.tag1s.find(e => ('' + chat.tagshc).includes(e) ) || bus.tag1s[0]
						bus.srarr		= bus.chat.links.split(' '); // 关联SR
						rows.forEach(row => row.files = jpar(row.files || '[]'))
						rows.forEach(row => row.sr = bus.srarr.length>0 ? bus.srarr[0] : '')
					})
					.then(()=>{
						net('//user_favorite',{
							type: 3,
							name: '#' + bus.chat.cid + '-' + bus.chat.title
						}).then(r=>{ 
							bus.isFavorited = r.length>0
							bus.favoritedid = bus.isFavorited ? r[0].id : ''
							return bus.favoritedid;
						})
					})
	}
	
	let chatupdate	= () => { // 更新 basetag, tags, links, ...
		return net('//chat-update-admin3', bus.chat)
					.then(count => {
						if (count?.[0]?.update_chatlist_hc === 0) {
							alert('更新失敗しました。');
							return;
						}
					})
	}

	let chatupdate3	= () => { // 更新 state, deadline, complete
		net('//chat-update-common', bus.chat)
					.then(count => {
						if (count?.[0]?.update_chatlist === 0) {
							alert('更新失敗しました。');
							return;
						}
					})
	}
	
	let chatreply	= () => { // 追加回复。
						let tar		= {
										cid			: bus.chat.cid,
										src			: bus.chat.src,
										body		: bus.body,
										created_by	: userid,
										created_at	: dt().datetime,
									}
						let files	= bus.files.concat(bus.pastefiles)

						net('chat-reply', tar)
									.then(row => {
										if(row.length == 0)	return Promise.reject(alert('コメント追加失敗しました。'))
										
										tar.rid		= row[0].insert_chat
										if(!files.length)	return []
										
										
										return		fileupload(tar.rid, files)
									})
									.then(ids => {
										bus.body	= editor.innerHTML = ''
										tar.files	= files.map((file, fid)=> ({
														filename	: file.alias || file.name, 
														id			: ids[fid],
													}))
										bus.list.unshift(tar)
										bus.files		= []
										bus.pastefiles	= []
									})
									.then(() => Promise.all([
										draftchk('clear'),
									]))
					}
	
	let fileupload	= (replyid, files) => {
		console.log(replyid)
						let arr		= files.map(file => file
										.arrayBuffer()
										.then(buff => ({
											filename	: file.alias || file.name,
											size		: file.size,
											base64		: filegear.buff2base64(buff),
											cid			: bus.chat.cid,
											src			: bus.chat.src,
											rid			: replyid || 0,
										}))
									)
						let ids		= []
						
						return		Promise.all(arr)
									.then(files => {
										let upload	= (done, file) => done
													.then(() => net('chatfile-add', file)
														.then(row => ids.push(row[0].insert_chatfile))
													)
										return		files.reduce(upload, Promise.resolve())
													.then(() => ids)
													.catch(err => {
														ci(err)
														alert('ファイルアップロード失敗しました。')
													})
									})
					}
	
	let userchk		= row	=> {
						let	str		= row.created_by || ''
						return		(str + '').split('@')[0]
					}
	
	let char0get	= str => {
						let char0	= (str + '@X') .split('@')[1][0] 
						return		str.includes('@honeycomb') ? '' : char0.toUpperCase()
					}
	
	let replychk	= (event) => {
						let tar		= event.target
						let text	= tar.innerText.trim()
						if(text != bus.body) bus.body = text
					}
	
	let filevalid	= file => file.size < 1000* 1000 * 7 
					&& bus.exts.some(ext => file.name.endsWith(ext)) 
	
	let filechk = (event) => {
		let tar = event.target
		let newFiles = Array.from(tar.files)
	
		// 合并旧文件和新文件
		let allFiles = bus.files.concat(newFiles)
	
		let err = allFiles.length > 5
			? 'ファイル数を5個までにしてください'
			: newFiles.some(e => e.size === 0)
			? 'フォルダはアップロードできません'
			: newFiles.some(e => e.size > 5 * 1000 * 1000)
			? '毎ファイルのサイズを5M以下にしてください'
			: ''
		if (err) return alert(err)
		// 去重：以 name + size + lastModified 为唯一标识（防止重复添加）
		let seen = new Set()
		bus.files = allFiles.filter(file => {
			let key = file.name + '_' + file.size + '_' + file.lastModified
			if (seen.has(key)) return false
			seen.add(key)
			return filevalid(file)
		})
	}
	
	let triggerFileInput = (event) => {
		if (bus.isDragging) return // 忽略由拖拽引起的点击
			document.querySelector('#fileInput').click()
	}
	
	let handleDrop = (event) => {
		bus.isDragging = false
		const files = event.dataTransfer.files
		filechk({ target: { files } })
	}
	
	let handleDragEnter = () => {
		bus.isDragging = true
	}
	
	let removeFile = (index, type) => {
		if (type === 'files') {
			bus.files.splice(index, 1)
		} else if (type === 'pastefiles') {
			bus.pastefiles.splice(index, 1)
		}
	}
	
	let pastechk	= () => {
						let items	= (event.clipboardData || {}).items || []
						let astext	= [...items].some(e => e.kind != 'file')
						if(astext)	return // 文本粘贴
						
						let files 	= (event.clipboardData || {}).files || []
						let arr		= [...files].filter(filevalid)
						if(!arr.length)		return // 无效文件
						
						event.preventDefault()
						let alias	= fname => fname.slice(0, -4) == 'image' 
									? dt().datetime.replace(/( |:)/g, '_') + '-image' + fname.slice(-4) 
									: null
						arr.forEach(e => e.alias = alias(e.name))
						bus.pastefiles = arr
					}
	
	let filedown	= (event, row, file) => { // 下载附件
						event.preventDefault()
						let {base64blob, blobsave} = filegear
						net('//chatfile.id', {id: file.id})
									.then(rows => {
										let row			= rows[0]
										if(!row)	return alert('ファイルは存在しません')
										
										blobsave(base64blob(row.base64), row.filename || 'err.txt')
									})
					}
	
	let filedel		= () => { // 删除附件
						net('//chatfile.del', {})
									.then(rows => {
										bus.list	= rows
									})
					}
	
	let urlchk		= () => {
						let {chat}	= bus
						let host	= location.hostname == 'localhost' ? 'admin2' : location.hostname.split('.')[0]
						chat.src	= qvar().src || location.host.replace('.hcrrms.com','');
						let cid		= chat.cid = chat.cid || qvar().cid || 'new'
						document.title	= 'RRMSサポート #' + cid
						
						return		!cid || cid == 'new' ? Promise.resolve() : chatget()
					}
	
	let urlupdate	= () => {
						
					}
	
	let draftload	= () => {
						let {cid, src} = bus.chat
						let netres	= !cid || cid == 'new' ? Promise.resolve([]) : net('//chatdraft.cid', {cid, src})
						return	netres.then(rows => {
									if(rows.length != 1)	return
									
									bus.body = bus.bodyold = rows[0].body || ''
									editor.innerText = bus.body
								})
					}
	
	let draftchk	= (clear) => {
						let {cid, src} 		= bus.chat
						if(cid == 'new')	return
						
						let {body, bodyold}	= bus
						if(clear)	body = ''
						if(body === bodyold)	return
						
						return	net('//chatdraft-add', {cid, src, body})
								.then(() => bus.bodyold	= body)
								.catch(err => ci(err))
					}
	
	let notread		= () => { // 已读未读，只有在 chat 载入完成后才有效。
						let {replyID, readBy, created_by} = bus.chat
						let {created_by: replyBy}	= bus.list.find(row => row.id == replyID) || {}
						let pass	= [readBy, replyBy || created_by || ''].join().includes(userid)
						return		created_by && !pass
					}
	
	let readchg		= () => {
						net('//chat-read.update', bus.chat)
						.then(count => {
							ci(count)
							
							bus.chat.readBy = bus.chat.readBy + '; ' + userid
						})
					}

	let linkfix 	= str => {
						let linkreg		= /(https|http):\/\/[-A-Z-a-z0-9+&@#/%?=~_|!:,.;]+/g
						return			str.replace(linkreg, sub => '<a href="' + sub.replace(/\n/g, '') + '" target="_blank">' + sub.replace(/\n/g, '') + '</a>')
					}
	
	let tag1chk		= () => {
						let {tag1, tag1s, chat: {tagshc}, } = bus
						let arr	= ('' + tagshc).split(/\s+/).filter(tag => !tag1s.includes(tag))
						bus.chat.tagshc	= [tag1, ...arr].join(' ')
						chatupdate()
					}
					
	let newsr = () => {
		net('//api_newsr_rrms',{}).then(r=>{
			if (!r || !r[0]?.hash) {
				console.error("未获取到 hash");
				return;
			}
			let obj = {
				appid : userid,
				appkey: r?.[0]?.hash,      // 这里 r?.[0]?.hash 写法正确
				by    : bus.by,
				id    : 'R3SC' + bus.chat.id,
				title : "RRMSSC-"+ rowidstr(bus.chat) + "-" + bus.chat.title,
				body  : bus.chat.body
			}
			return $.post("https://sky.honeycomb-tr.com/30/api_newsr_rrms3.jsp?a=Create", obj, function(data){
				if(data.startsWith("SR")){
					if(bus.chat.links=='') bus.chat.links = data.trim();
					chatupdate().then(()=>window.open("https://sky.honeycomb-tr.com/m/?id="+data.trim().replace("SR","")))
				}
			})
		})
	}
	let newcommen = (item) => {
		net('//api_newsr_rrms',{}).then(r=>{
			if (!r || !r[0]?.hash) {
				console.error("未获取到 hash");
				return;
			}
			let obj = {
				appid : userid,
				appkey: r?.[0]?.hash,
				by    : item.by,
				id    : item.sr?.startsWith("R3SR") ? item.sr.slice(4) : item.sr,
				title : "RRMSSC-"+ rowidstr(bus.chat) + "-" + bus.chat.title,
				body  : item.body
			}
			return $.post("https://sky.honeycomb-tr.com/30/api_newsr_rrms3.jsp?a=Create&b=comment", obj, function(data){
				if(data.startsWith("SR")) {
					if(!bus.chat.links) bus.chat.links = "SR" + data.trim();
					window.open("https://sky.honeycomb-tr.com/m/?id="+data.trim().replace("SR",""))
				}
			});
		})
	}
	
	let autoLink		= (str) => {
						var hc = "https://sky.honeycomb-tr.com";
						if( str.indexOf("http://")>-1 || str.indexOf("https://")>-1 ){
					    	str = str.replaceAll( "　", " " );
					    	str = str.replaceAll("(http://)([\\S]+)", "<a target=_blank href=$1$2>$1$2</a>");
					    	str = str.replaceAll("(https://)([\\S]+)", "<a target=_blank href=$1$2>$1$2</a>");
					    }else {
					    	str = str.replaceAll("(SR)([a-zA-Z0-9][a-zA-Z0-9_\\-]+)", "<a target=_blank href="+hc+"/m/?id=$2>$1$2</a>"); //SR
					    	str = str.replaceAll("(CMT)([a-zA-Z0-9_\\-]+)(.)([0-9]+)", "<a target=_blank href="+hc+"/m/?c=all&id=$2#dc$4>$1$2$3$4</a>");  //CMT
					    	str = str.replaceAll( "(KM)([0-9]+)", "<a target=_blank class=popwin data-fancybox-type=iframe href="+hc+"/km/?kw=id$2>$1$2</a>"); //KM
					    	str = str.replaceAll("(SO)([0-9])([A-Z0-9_\\-]+)", "<a target=_blank href="+hc+"/20/?tn=SOrder&id=$2$3>$1$2$3</a>"); //SO
					    	str = str.replaceAll("(OB)([0-9])([A-Z0-9_\\-]+)", "<a target=_blank href="+hc+"/20/hub.jsp?tn=OpportunityBoard&id=$2$3>$1$2$3</a>"); //OB
					    	str = str.replaceAll("(DL)([0-9]+)", "<a href="+hc+"/20/download.jsp?id=$2>$1$2</a>"); //DL
					    }
						return str;
					}
	// 初始化
	PetiteVue.createApp().mount("#main");
	urlchk()
	.then(() => draftload())
	isHC().then(flag => {
		bus.isHCFlag = flag;
		return net('//chatlist.hcuser',{}).then(e=>bus.requesterlist=e)
	});
</script>

</body>
</html>