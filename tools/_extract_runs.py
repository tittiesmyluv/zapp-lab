import io
s = open('/Users/nexus/zapp-lab/_meta/run-serial.log','rb').read().decode('utf-8','replace')
i = s.rfind('falling sand'); j = s.rfind('Bounce:')
assert i != -1 and j != -1 and i < j, (i,j)
a = s[i:j]; b = s[j:]
open('/Users/nexus/zapp-lab/_meta/sand-src.txt','w').write(a)
open('/Users/nexus/zapp-lab/_meta/gamma-rev-src.txt','w').write(b)
print('sand lines:', a.count('\n'), '| gammarev lines:', b.count('\n'))
