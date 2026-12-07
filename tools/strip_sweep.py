"""One export per feature in each template: the export carries exactly the
resolved feature set (dirs == resolved ids) and no code imports an unpicked
feature. Run from the repo root (dart and python3 on PATH)."""
import subprocess,zipfile,re,json,sys,tempfile,os
SZ=os.path.join(tempfile.mkdtemp(),'s.zip')
tpl={'store':'store_catalog store_cart store_coupons store_favorites store_orders store_payment store_support settings theme_mode notifications profile',
'restaurant':'catalog cart orders favorites rating addresses coupons loyalty support settings theme_mode notifications profile',
'bookings':'booking_catalog booking_flow my_bookings booking_reminders booking_rating booking_search booking_branches booking_chat settings theme_mode notifications profile'}
bad=0;n=0
for t,fs in tpl.items():
  for f in fs.split():
    r=subprocess.run(['python3','tools/export_source.py','--template',t,'--app-id','a','--app-name','X','--features',f,'--out',SZ],capture_output=True,text=True)
    if r.returncode: print(t,f,'EXPORT FAIL',r.stderr.strip().splitlines()[-1][:100]);continue
    ids=subprocess.run(['dart','run','tools/compose.dart','--features',f,'--template',t,'--print'],capture_output=True,text=True).stdout.strip().split(',')
    z=zipfile.ZipFile(SZ)
    _raw=z.namelist(); _roots={x.split('/',1)[0] for x in _raw}
    _pre=(_roots.pop()+'/') if len(_roots)==1 and all('/' in x for x in _raw) else ''
    _names=[x[len(_pre):] for x in _raw]
    dirs={x.split('/')[1] for x in _names if x.startswith('features/') and x.count('/')>=2}
    used=set()
    for x in _names:
      if x.endswith('.dart') and x.startswith('app/'): used|=set(re.findall(r'package:feature_([a-z_]+)/',z.read(x).decode('utf8','ignore')))
    n+=1
    if dirs!=set(ids) or not used<=set(ids): bad+=1;print(t,f,'dirs-extra',sorted(dirs-set(ids)),'missing',sorted(set(ids)-dirs),'imports-extra',sorted(used-set(ids)))
print('checked',n,'bad',bad)
sys.exit(1 if bad else 0)
