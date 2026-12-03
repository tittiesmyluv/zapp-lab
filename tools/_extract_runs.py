import io
s = open('/Users/nexus/zapp-lab/_meta/run-serial.log','rb').read().decode('utf-8','replace')
parts = []
pos = -1
while True:
    pos = s.find('Bounce:', pos+1)
    if pos == -1: break
    parts.append(pos)
assert parts, 'no Bounce marker'
ends = parts[1:] + [s.find('```', parts[-1])]
for k,(a,b) in enumerate(zip(parts, ends)):
    seg = s[a:b if b!=-1 else None]
    open(f'/Users/nexus/zapp-lab/_meta/bounce-run{k}.txt','w').write(seg)
    print(k, len(seg.splitlines()), 'lines')

