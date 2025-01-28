<script>
let net         = (key, para=0)     =>{
    let sdsuri = '/sdsrest/pub/db/'
    let sqluri    = sdsuri + 'stored_sql.jsp?SQL_ID='
    let pubsqluri = '/stored_sql.jsp?SQL_ID='
    let sqlins    = sdsuri + 'merge.jsp?TABLE_NAME='
    let sdata    = {
                    getSystemMenu:            {uri: sqluri + 'select.systemMenu',         json: para},
                    getsystem:                {uri: sqluri + 'select.system',             json: {id                : para}},
                    getProd:                  {uri: sqluri + 'select.RRMSprod',           json: {id                : para}},
                    getElement:               {uri: sqluri + 'select.RRMSelement',        json: {id                : para}},
                    getSub:                   {uri: sqluri + 'select.RRMSsub',            json: {cas               : para}},
                    getprodsurvey:            {uri: sqluri + 'select.prod.survey',        json: {id                : para}},
                    getelementsurvey:         {uri: sqluri + 'select.element.survey',     json: {id                : para}},
                    getSupplier:              {uri: sqluri + 'select.supplier',           json: {id                : para}},
                    getpinfo:                 {uri: sqluri + 'select.RRMSprod.kw',        json: para},
                    geteinfo:                 {uri: sqluri + 'select.RRMSelement.kw',     json: para},
                    getlawrs:                 {uri: sqluri + 'select.lawrs.survey',       json: para},
                    getConformityAutoSurvey:  {uri: sqluri + 'select.ConformityAutoSurvey',  json: {id                : para}},
                    getSurveyManualResult:    {uri: sqluri + 'select.SurveyManualResult', json: para},
                    getDeliverySurvey:        {uri: sqluri + 'select.DeliverySurvey',     json: para},
                    getletterFile:            {uri: sqluri + 'select.letterFile',         json: para},
                    getmailinfo:              {uri: sqluri + 'select.SurveyObj.sendmail', json: para},
                    getRegList:               {uri: sqluri + 'select.RegulationList',     json: {tbusageTag        : para}},
                    getCountryRegList:        {uri: sqluri + 'select.Country,Reg',        json: {tbusageTag        : para}},
                    gettempfile:              {uri: sqluri + 'select.tempfile',           json: {tempUsage         : para}},
                    getCompany:               {uri: sqluri + 'select.Company'},
                    getDownstreamUser:        {uri: sqluri + 'select.DownstreamUser'},
                    getCustomerMST:           {uri: sqluri + 'select.CustomerMST'},
                    getDept:                  {uri: sqluri + 'select.dept',               json: {c                 : para}},
                    getCustomer:              {uri: sqluri + 'select.Customer',           json: para},
                    getRegAllInfo:            {uri: sqluri + 'select.RegulationAllInfo',  json: para},
                    getsuppsurvey:            {uri: sqluri + 'select.supp.survey',        json: {ss                 : para}},
                    getsuppsurveyitem:        {uri: sqluri + 'select.ConformitySurveyitem',  json: {ss                 : para}},
                    getsuppDoc:               {uri: sqluri + 'select.SuppDoc',            json: para},
                    getagency:                {uri: sqluri + 'select.agency',             json: {id                 : para}},
                    getManufacturerProdName:  {uri: sqluri + 'select.ManufacturerProdName',  json: {id                 : para}},
                    getmanufacturer:          {uri: sqluri + 'select.manufacturer',       json: para},
                    getimporter:              {uri: sqluri + 'select.importer',           json: para},
                    getmaterialreg:           {uri: sqluri + 'select.materialreg',        json: {id                 : para}},
                    getimporter2:             {uri: sqluri + 'select.importer2',           json: para},
                    getmaterialreg2:          {uri: sqluri + 'select.materialreg2',        json: para},
                    getDLPattern:             {uri: sqluri + 'select.DLPattern',          json: {id                 : para}},
                    getDLPatternitem:         {uri: sqluri + 'select.DLPatternitem',      json: {DLPatternid        : para}},
                    getProdSDSMST:            {uri: sqluri + 'select.ProdSDSMST',         json: {name               : para}},
                    getElementSDSMST:         {uri: sqluri + 'select.ElementSDSMST',      json: {name               : para}},
                    
                    getRRMSProd:              {uri: sqluri + 'select.RRMSprod',           json: {id        : para}},
                    getRRMSElement:           {uri: sqluri + 'select.RRMSElement',        json: {id        : para}},
                    getRRMSSubId:             {uri: sqluri + 'select.RRMSsub.id',         json: {id        : para}},
                    getRRMSproditem:          {uri: sqluri + 'select.RRMSproditem',       json: {id        : para}},
                    getRRMSprodsubitem:       {uri: sqluri + 'select.RRMSproditem.sub',    json: {id                : para}},
                    getRRMSelementitem:       {uri: sqluri + 'select.RRMSelementitem',    json: {id        : para}},
                    getRegCas:                {uri: sqluri + 'test.DC_d4_d2',             json: para},
                    getmyuserinfo:            {uri: sqluri + 'select.rrmsuser',           json: {id        : para}},
                    getDC_0557info:           {uri: sqluri + 'select.DC_0557',            json: para},
                    getGHSname:               {uri: sqluri + 'select.GHSname',            json: para},
                    
                    QuantityRptOUT:           {uri: sqluri + 'select.QuantityRptOUT',     json: para},
                    QuantityRptIN:            {uri: sqluri + 'select.QuantityRptIN',      json: para},
                    getvocabulary:            {uri: sqluri + 'select.vocabulary',         json: {id        : para}},
//EU
                    getSubProd:               {uri: sqluri + 'select.SubProd',            json: {subid             : para}},
                    EUQuantityOUTAll:         {uri: sqluri + 'select.inventory_OUT.all',  json: para},
                    EUQuantityOUTPart:        {uri: sqluri + 'select.inventory_OUT.part', json: para}, 
                    EUQuantityOUTPart2:       {uri: sqluri + 'select.inventory_OUT.part2',json: para},
                    EUORinfo:                 {uri: sqluri + 'select.ORinfo.EU',          json: para}, 
                    TRCinfo:                  {uri: sqluri + 'select.TRCinfo.EU',         json: para},
                    TRCinfo2:                 {uri: sqluri + 'select.TRCinfo2.EU',        json: para},
                    TRCinfo3:                 {uri: sqluri + 'select.TRCinfo3.EU',        json: para},
                    EUProd2Sub:               {uri: sqluri + 'select.RRMSprod.Sub',       json: {id        : para}}, 
//UK
                    getUKSubProd:             {uri: sqluri + 'select.SubProd.UK',            json: {subid             : para}},
                    UKQuantityOUTAll:         {uri: sqluri + 'select.inventory_OUT.all.UK',  json: para},
                    UKQuantityOUTPart:        {uri: sqluri + 'select.inventory_OUT.part.UK', json: para}, 
                    UKQuantityOUTPart2:       {uri: sqluri + 'select.inventory_OUT.part2.UK',json: para},
                    UKORinfo:                 {uri: sqluri + 'select.ORinfo.UK',          json: para}, 
                    UKTRCinfo:                {uri: sqluri + 'select.TRCinfo.UK',         json: para},
                    UKTRCinfo2:               {uri: sqluri + 'select.TRCinfo2.UK',        json: para},
                    UKTRCinfo3:               {uri: sqluri + 'select.TRCinfo3.UK',        json: para},
                    UKProd2Sub:               {uri: sqluri + 'select.RRMSprod.Sub.UK',       json: {id        : para}}, 
//TR
                    getTRSubProd:             {uri: sqluri + 'select.SubProd.TR',            json: {subid             : para}},
                    TRQuantityOUTAll:         {uri: sqluri + 'select.inventory_OUT.all.TR',  json: para},
                    TRQuantityOUTPart:        {uri: sqluri + 'select.inventory_OUT.part.TR', json: para}, 
                    TRQuantityOUTPart2:       {uri: sqluri + 'select.inventory_OUT.part2.TR',json: para},
                    TRORinfo:                 {uri: sqluri + 'select.ORinfo.TR',          json: para}, 
                    TRTRCinfo:                {uri: sqluri + 'select.TRCinfo.TR',         json: para},
                    TRTRCinfo2:               {uri: sqluri + 'select.TRCinfo2.TR',        json: para},
                    TRTRCinfo3:               {uri: sqluri + 'select.TRCinfo3.TR',        json: para},
                    TRProd2Sub:               {uri: sqluri + 'select.RRMSprod.Sub.TR',       json: {id        : para}}, 
                    
                    LawControl:               {uri: sqluri + 'select.lawControl',         json: para},
                    JPLawControl:             {uri: sqluri + 'select.jlawControl'         },
                    PrototypeControl:         {uri: sqluri + 'select.jlawControl.Prototype'         },
                    
                    getuserAccess:            {uri: sqluri + 'select.userAccess',    json: para}, 
                    getskyaccesslog:          {uri: sqluri + 'select.skyaccesslog',  json: para}, 
                    getaccessdetails:         {uri: sqluri + 'select.accessdetails', json: para}, 

                    columnInfo:               {uri: sqluri + 'select.column.info',        json: para},
//public
                    pubgetsuppsurvey:         {uri: pubsqluri + 'select.supp.survey',           json: {ss                 : para}},
                    pubgetsuppsurveyitem:     {uri: pubsqluri + 'select.ConformitySurveyitem',  json: {ss                 : para}},
                    pubgetsuppDoc:            {uri: pubsqluri + 'select.SuppDoc',               json: para},
                    pubgetSupplier:           {uri: pubsqluri + 'select.supplier',              json: {id                : para}},
                    pubinsertSurveyManualResult:      {uri: pubsqluri + 'insert.SurveyManualResult',       json: para},
                    pubupdateConformityAutoSurvey:    {uri: pubsqluri + 'update.ConformityAutoSurvey',     json: para},
                    pubinsertSuppDoc:                 {uri: pubsqluri + 'insert.SuppDoc',                  json: para},
                    pubinsertSuppDocitem:             {uri: pubsqluri + 'insert.SuppDocitem',              json: para},


//insert
                    insertDLRight:            {uri: sqlins + 'DLRight',                   json: para},
                    insertProdSDSMST:         {uri: sqlins + 'ProdSDSMST',                json: para},
                    insertElementSDSMST:      {uri: sqlins + 'ElementSDSMST',             json: para},
                    insertSurveyManualResult:       {uri: sqlins + 'SurveyManualResult',        json: para},
                    insertConformitySurvey:         {uri: sqlins + 'ConformitySurvey',          json: para},
                    insertConformitySurveyitem:     {uri: sqlins + 'ConformitySurveyitem',      json: para},
                    insertConformityAutoSurvey:     {uri: sqlins + 'ConformityAutoSurvey',      json: para},
                    insertConformityAutoSurveyitem: {uri: sqlins + 'ConformityAutoSurveyitem',  json: para},
                    insertDeliverySurvey:           {uri: sqlins + 'DeliverySurvey',            json: para},
                    insertDeliverySurveyitem:       {uri: sqlins + 'DeliverySurveyitem',        json: para},
                    insertSuppDoc:            {uri: sqlins + 'SuppDoc',                   json: para},
                    insertSuppDocitem:        {uri: sqlins + 'SuppDocitem',               json: para},
                    insertdocuments:          {uri: sqlins + 'documents',                 json: para},

                }[key]
                || {	uri	: key.startsWith('//') ? key.replace('//', sqluri) 
                			: key.startsWith('$$') ? key.replace('$$', sqlins) 
                			: key.replace('##', pubsqluri), 
                		json: para,
                	}
    let headset = {headers:{'Content-Type': 'application/json'}}

    return        axios.post(sdata.uri, sdata.json, headset)    
                .then(r=>{
                    if(!r.data.success) return Promise.reject({sql: r.data.errorMessage})
                    let data             = r.data.rs         ? r.data.rs.rows 
                                        : r.data.rowCount
                    return                Promise.resolve(data)
                },err=>{
                    let status            = err.response.status
                    if(status>500)        alert('RRMSをご利用の各事業者様'+
　                                               '\n　現在、システムに不具合が生じております。'+
　                                               '\n　お手数で大変恐縮でございますが、担当にまでご連絡ください。')
                    else if(status>400)        alert('ログインお願いします。!')
                    return                Promise.reject(err.response)
                })
                .catch(msg=>{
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