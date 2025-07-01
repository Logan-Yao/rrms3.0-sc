<%@page contentType="text/html;charset=utf-8"%>

/* 通用函数区，今后可以移动到公用库 */
	ci		= console.info
	jpar    = str => typeof str === 'string' ? JSON.parse(str) : str
	jstr	= JSON.stringify
	clone	= o=>jpar(jstr(o))

	// url参数提取
	function	qvar(){
		var o	= {id:''}
		var a	= location.search.substr(1).split('&')
		if (a[0]=='') 	return o 
		
		a.forEach(e=>{
					var s	= e.split('=') ; 
					o[s[0]]	= decodeURIComponent(s[1]) 
				})
		return o
	}

	let pathval	= (base, path, def) => path
				.split('.')
				.reduce((tar, key, kid, keys) => 
					tar[key] !== undefined		? tar[key]
					: kid + 1 != keys.length	? {}
					: def 
				, base || {})

	let rrms_token = localStorage.getItem('Authorization'); 
	if(!rrms_token) location.href='/';
// dt() 自定义日期函数
function dt(s='') {
	let d = new Date(s)
	if(isNaN(d)) d = new Date()
	let o		= {
					y:	d.getFullYear(),
					m:	d.getMonth()+1,
					d:	d.getDate(),
					h:	d.getHours(),
					M:	d.getMinutes(),
					s:	d.getSeconds(),
					w:	d.getDay(),
					t:	d.getTime(),
					ms:	d.getMilliseconds(),
				}

	let fmt		= (v, offset=2) => ('000'+v).slice(-offset)
	let m2		= 'm,d,h,M,s'.split(',')
				.forEach(k=>o[k+2] = fmt(o[k]))
				
	o.ts		= o.t
	o.ym		= [o.y,		o.m2]			.join('-')
	o.md		= [o.m2,	o.d2]			.join('-')
	o.ymd		= [o.y,		o.m2,	o.d2]	.join('-')
	o.hM		= [o.h2,	o.M2]			.join(':')
	o.time		= [o.h2,	o.M2,	o.s2]	.join(':')
	o.full		= [o.ymd,	o.time]			.join(' ')
	o.datetime	= o.full
	o.date		= o.ymd		.replace(/-/g, '/')
	o.filetime	= o.full	.replace(/:/g, '_')

	o.jp		= {
					y		: o.y + '年',
					m		: o.m + '月',
					d		: o.d + '日',
					md		: [o.m, '月', o.d, '日'].join(''),
					w		: '日月火水木金土'.charAt(o.w),
					ymd		: [o.y, '年', o.m, '月', o.d, '日'].join(''),
				}
	return o
}

	let datefix		= datetime => {
						let res		= dt(datetime)
						let now		= dt()
						return		!datetime	? '- -'
									//: res.ymd == now.ymd	? res.hM
									: [
										res.y == now.y ? null : ('' + res.y).slice(2),
										res.m		, res.d
									]
									.filter(e => e).join('/')
					}
	let datefix2 	= datetime => { //时间戳 -> YYYY-MM-DD
		if (!datetime) return '';
									  
		let ts = typeof datetime === 'string' ? parseInt(datetime) : datetime;
		let date = new Date(ts);
									  
		const pad = n => n.toString().padStart(2, '0');
									  
		return date.getFullYear() + '-' + pad(date.getMonth() + 1) + '-' + pad(date.getDate())
			 + ' ' + pad(date.getHours()) + ':' + pad(date.getMinutes()) + ':' + pad(date.getSeconds());
	}				

	let timefix 	= datetime => { //时间戳 -> YYYY-MM-DD hh:mm:ss
		if (!datetime) return '';
					  
		let ts = typeof datetime === 'string' ? parseInt(datetime) : datetime;
		let date = new Date(ts);
					  
		const pad = n => n.toString().padStart(2, '0');
					  
		return date.getFullYear() + '-' + pad(date.getMonth() + 1) + '-' + pad(date.getDate())
			 + ' ' + pad(date.getHours()) + ':' + pad(date.getMinutes()) + ':' + pad(date.getSeconds());
	}
					  

	let stateset	= {
						bounds		: [
										{state: 0	, text: 'ハニカム受付中'		, color: '#bdbeff', },
										{state: 10	, text: 'ハニカム対応中'		, color: '#84c3ff', },
										{state: 50	, text: 'ユーザー様対応中'	, color: '#9cdee2', },
										{state: 80	, text: 'ユーザー様承認待ち'	, color: '#9fdfa8', },
										{state: 100	, text: 'ハニカム対応完了'	, color: '#eee', },
										{state: 200	, text: '保留'	, color: '#edd', },
										{state: 999	, text: '非表示'	, color: '#b1b1b1', },
									],
						keychk	(chat, key) {
										let found	= stateset.bounds.find(row => row.state == (chat.state || 0)) || {} 
										return		found[key] || ''
									},
					}
	let companyinfo	= JSON.parse(localStorage.companyInfo);
	let userinfo	= JSON.parse(localStorage.loginInfo);
	let userid 		= userinfo?.email || '';
	let username	= userinfo?.name  || '';
	let company		= companyinfo?.showName || '';
	let srcalias	= '';
	let BASEtags	= {failed: '障害', defect: '不具合', improve:'改善', newone: '新規要望'}
	
let filegear = {
	// 逐步读取文件内容，每个文件内容用 stepfn 处理后存入 dataarr
	// 全部读取完成后执行 lastfn
	readAs		: {
					text		: 'readAsText', // 默认utf-8
					buffer		: 'readAsArrayBuffer',
					dataurl		: 'readAsDataURL',
					binary		: 'readAsBinaryString',
				},
	read		(file, key) {
					let {readAs}	= filegear
					let handle	= readAs[key] || readAs.text
					
					return		new Promise(function (resolve, reject) {
									let reader		= new FileReader()
									reader.onload	= () => resolve(reader.result)
									reader.onerror	= reject
									reader[handle](file)
								})
				},
	// reader 的 buffer 转为上传用的 base64 
	buff2base64	(buffer) {
					let binary		= '';
					let bytes		= new Uint8Array(buffer);
					for (var i = 0; i < bytes.byteLength; i++) 
									binary	+= String.fromCharCode(bytes[i]);
					return			window.btoa(binary)
				},
	// base64 转为保存用的 binary bytes , 放在 Blob
	base64blob	(base64) {
					let bytes 		= atob(base64)
					let buff 		= new ArrayBuffer(bytes.length)
					let uarr 		= new Uint8Array(buff)
					for(let i = 0; i < bytes.length; i++)
									uarr[i] 	= bytes.charCodeAt(i)
					return 			new Blob([buff], {type:'application/file'})
				},
	// 将 Blob 下载到本地。
	blobsave 	(blob, filename = ""){
					let link		= document.createElement('a');
					link.href		= URL.createObjectURL(blob);
					link.download	= filename || 'blob.zip'
					link.click();
					URL.revokeObjectURL(link.href); // 尽快回收空闲内存
				},
	}

	let s2arr		= str => (str || '')
					.replaceAll('　', ' ').split(' ')
					.filter(e => e)
				
	let key2url		= str => {
						let head 	= [
										{key: 'SR'	, url: 'https://sky.honeycomb-tr.com/m/?m=company&id=' + str.slice(2)}, 
										{key: 'CMT'	, url: 'https://sky.honeycomb-tr.com/m/?c=all&id=' + str.slice(3).replace('.', '#dc')},
										{key: 'SO'	, url: 'https://sky.honeycomb-tr.com/20/?tn=SOrder&id=' + str.slice(2)},
									]
									.find(row => str.toUpperCase().startsWith(row.key))
						if(!head)	return str
						bus.urls.push(head.url)
						return		'<a href="###" onclick="contentcopy({uid})">{str}</a> &nbsp; '
									.replace('{url}', head.url)
									.replace('{str}', str)
									.replace('{uid}', bus.urls.length - 1)
					}

	let linkshow 	= (str) => {
						bus.urls	= []
						return		s2arr(str)
									.map(key2url).join('')
					}

	let clippaste	= str => {
						if(navigator.clipboard)	navigator.clipboard.writeText(res)
						else ci('剪切板粘贴失败！\nnavigator.clipboard 对象只有在 HTTPS 环境下或本地开发环境（如 localhost）下才可用。')
					}
	
	let contentcopy	= (uid) => {
						let ch		= '\n'
						let res		= [
										'RRMS-SCSR ' + bus.chat.basetag + '：' + bus.chat.title,
										location.href,
										bus.chat.body,
									]
									.join(ch)
						clippaste(str)
						setTimeout(() => window.open(bus.urls[uid], "_blank"), 0)
					}
	
	let isHC = () => net('//user-role', {}).then(r => r.rows?.length ? r.rows[0].is_admin === true : false);

	let srcshow		= src => {
		
		let arr = (srcalias|| '').split('\n')
				.filter(e => e.trim())
				.map(e => e.split('=').map(e => e.trim()) )
		let res	= arr.find(row => row[0] == src)
		
		return	res ? res[1] : src
	}
					
	let rowidstr	= row =>{
						let {src, cid} = row
						//src		= (src || '').endsWith('2') ? src.slice(0, -1) : src
						
						cid		= +cid > 99 ? cid : ('00' + cid).slice(-3)
						return	'#' + srcshow(src) + '-' + cid
					}
					
	let fileishide	= files => {
						ci(files)
						return	false
					}

	let whoami		= () => fetch('/chat/whoami.jsp')
					.then(resp=>resp.json())
					.then(res => res?.whoami)
	let rx			= () => fetch('/chat/reload_stored_sql.jsp').then(resp=>resp.json()).then(res => ci(res, 'reloaded.'))

	let getheadset	= () =>{
		let rawToken = localStorage.getItem('Authorization') || '';
    	const token = rawToken.startsWith('Bearer ') ? rawToken : 'Bearer ' + rawToken;

		let headset = {
			headers: {
				'Content-Type': 'application/json',
				'Authorization': token
			}
		};
		return headset;
	}