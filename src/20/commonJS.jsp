<script>
let net = (key, para = {}) => {
    let stored_sql = '/api/customer/rest/stored';
    let sql_ins    = '/api/customer/rest/merge';

    // 构造 sqlId
    let sqlId = key.startsWith('//') || key.startsWith('$$') ? key.slice(2) : key;

    // 最终发送数据
    let sdata = {
        sqlId: sqlId,
        params: para
    };

    // 可选：发送请求（根据你的实际请求方式使用 fetch/axios 等）
	// 获取 token（你可以根据实际情况改为从 cookie、sessionStorage、全局变量等获取）
	let rawToken = localStorage.getItem('Authorization') || '';
    const token = rawToken.startsWith('Bearer ') ? rawToken : 'Bearer ' + rawToken;
    // 设置请求头（含 token）
    let headset = {
        headers: {
            'Content-Type': 'application/json',
            'Authorization': token     // 添加token头
        }
    };

    return        axios.post(key.startsWith('$$') ? sql_ins : stored_sql, sdata, headset)
                .then(resp => {
                    if(!resp.data.success) return Promise.reject({sql: resp.data.error})
                    
                    let data		= resp.data.data
                    if(!data)		return resp.data.LAST_INSERT_ID || resp.data.rowCount
                    
                    data.forEach(row => row.src = row.organization_id)
                    return               data
                },err=>{
                    let status            = err.response.status
                    if(status>500)        alert('RRMSをご利用の各事業者様'+
　                                               '\n　現在、システムに不具合が生じております。'+
　                                               '\n　お手数で大変恐縮でございますが、担当にまでご連絡ください。')
                    else if(status>400)        alert('ログインお願いします。!')
                    return                Promise.reject(err.response)
                })
                .catch(msg => {
                    if(msg.sql)            alert('RRMSをご利用の各事業者様'+
　                                               '\n　現在、システムに不具合が生じております。'+
　                                               '\n　お手数で大変恐縮でございますが、担当にまでご連絡ください。')
                    console.log(msg)
                    return                Promise.reject('stoped here.')
                })
}
// dt() 自定义日期函数
	function date(s='') {
		var o= {}, d=new Date()
		var c=v=>('00'+v).substr(-2)
		o.y=d.getFullYear(), 			o.m=c(d.getMonth()+1), 			o.d=c(d.getDate())
		o.h=c(d.getHours()), 			o.M=c(d.getMinutes()), 			o.s=c(d.getSeconds())
		o.w=d.getDay(), 				o.t=d.getTime(),				o.ts=d.getTime()
		o.ymd=[o.y, o.m, o.d].join('-')
		o.date=[o.y, o.m, o.d].join('-')
		o.ym=[o.y, o.m].join('-')
		o.md=[o.m, o.d].join('-')
		o.time=[o.h, o.M,o.s].join(':')
		o.full=o.ymd + ' ' + o.time
		o.datetime=o.ymd + ' ' + o.time
		o.filetime=o.datetime.replace(/:/g,'_')
		return o
	}
	function tagfix3(xml) {	// 使用XML.js的dom操作，对doucment.xml删除{{}}中的格式控制标签
		var d=XML.parse(xml) // 生成dom对象 
		var finematch=str=>{  // 完整含有{{}}
			var s=str.match(/{{/g)||[] , e=str.match(/}}/g)||[]
			return  (s.length==e.length)
			}
		d.qa('p').forEach(p=>{ // 按w:p 检查。
			if( p.text().indexOf('{')<0 ) return  //没有发现{, 返回。
			p.qa('t').forEach((t,i,arr )=>{
				var text=t.text() ,htm=t.innerHTML
				// 3种情况不需要对应：没有起始标记，已经完整标记，最后一个元素
				if( !text.includes('{') || finematch(text)|| i+1==arr.length ) return
				t.htm('') // 清除当前元素文本
				arr[i+1].innerHTML=htm +arr[i+1].innerHTML // 下一元素追加当前文本
				})
			});
		// bklog.add({d, doc:XML.str(d) })
		return XML.str(d)
	}
	function insertAfter(new_item, item) {
            item.parentNode.insertBefore(new_item, item.nextSibling);
    }
    function getQueryVariable(variable){
        var query = window.location.search.substring(1);
        var vars = query.split("&");
        for (var i=0;i<vars.length;i++) {
            var pair = vars[i].split("=");
            if(pair[0] == variable){return pair[1];}
        }
        return(false);
    }
</script>