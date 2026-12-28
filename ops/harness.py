import json,io
src=open('assets/index.html',encoding='utf-8',errors='replace').read()
files=[
 {"id":"anatomy-written-guide","mode":"النظري","subject":"anatomy","title":"دليل المذاكرة الشامل — كتابة الأناتومي","subtitle":"146 سؤالًا محلولًا","meta":"PDF · 16 صفحة","url":"https://github.com/Ahmed1-9/nexora-updates/releases/download/files/Master-Written-Anatomy-Study-Guide.pdf","fileName":"NEXORA-Master-Written-Anatomy-Study-Guide.pdf","art":"book"},
 {"id":"physiology-written-bank","mode":"النظري","subject":"physiology","title":"بنك الأسئلة المقالية الكامل","subtitle":"297 سؤالًا","meta":"PDF · 11.5 ميجابايت","url":"https://github.com/Ahmed1-9/nexora-updates/releases/download/files/Physiology-Written-Bank.pdf","fileName":"NEXORA-Physiology-Written-Bank.pdf","art":"book"},
 {"id":"histology-essay-guide-2027","mode":"النظري","subject":"histology","title":"دليل أسئلة الهستولوجي المقالية 2027","subtitle":"88 سؤالًا","meta":"PDF · 53 صفحة","url":"https://github.com/Ahmed1-9/nexora-updates/releases/download/files/Histology-NHB-2027-Essay-Guide.pdf","fileName":"NEXORA-Histology-NHB-2027-Essay-Guide.pdf","art":"book"},
 {"id":"genetics-essay-questions-2027","mode":"النظري","subject":"biochemistry","title":"مذكرة الأسئلة المقالية — الجيناتكس 2027","subtitle":"107 سؤال","meta":"PDF · 48 صفحة","url":"https://github.com/Ahmed1-9/nexora-updates/releases/download/files/NEXORA-Genetics-Essay-Questions.pdf","fileName":"NEXORA-Genetics-Essay-Questions.pdf","art":"book"},
 {"id":"biochem-written-explained-2027","mode":"النظري","subject":"biochemistry","title":"مذكرة البايو المكتوب — مشروحة","subtitle":"133 سؤال","meta":"PDF · 41 صفحة","url":"https://github.com/Ahmed1-9/nexora-updates/releases/download/files/NEXORA-Biochemistry-Written-Explained.pdf","fileName":"NEXORA-Biochemistry-Written-Explained.pdf","art":"book"},
 {"id":"nhb-biochem-complete-master-guide","mode":"النظري","subject":"biochemistry","title":"مذكرة أسئلة ريتن بايو الكاملة — NHB","subtitle":"كل أسئلة البايو المكتوبة بشرح عربي","meta":"PDF · 55 صفحة","url":"https://github.com/Ahmed1-9/nexora-updates/releases/download/files/NHB-Biochemistry-Complete-Master-Guide.pdf","fileName":"NEXORA-NHB-Biochemistry-Complete-Master-Guide.pdf","art":"book"},
]
stub = """<script>
window.__nxCalls=[];
window.__NX_TEST_FILES=%s;
window.NexoraBridge=new Proxy({},{get:function(t,p){
 if(p==='downloadUrl')return function(url,name,mime){window.__nxCalls.push({fn:'downloadUrl',url:url,name:name});if(window.__qqToast)window.__qqToast('STUB downloadUrl: '+name);};
 if(p==='downloadAsset')return function(a,name){window.__nxCalls.push({fn:'downloadAsset',asset:a,name:name});};
 if(p==='filesLoad')return function(){setTimeout(function(){try{window.__nxOnFilesLoaded(true,JSON.stringify(window.__NX_TEST_FILES),'');}catch(e){}},300);};
 if(p==='hasCachedContent')return function(){return false;};
 return function(){window.__nxCalls.push({fn:String(p),args:Array.prototype.slice.call(arguments)});};
}});
</script>
""" % json.dumps(files,ensure_ascii=False)
out = stub + src
open('index.html','w',encoding='utf-8').write(out)
print('wrote index.html', len(out))
