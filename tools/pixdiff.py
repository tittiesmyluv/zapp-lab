#!/usr/bin/env python3
# usage: pixdiff.py a.ppm b.ppm
import sys
def px(p): return open(p,'rb').read()[15:]
a,b = px(sys.argv[1]), px(sys.argv[2])
n=min(len(a),len(b))
ch=sum(1 for i in range(0,n,3) if a[i:i+3]!=b[i:i+3])
cols=len({a[i:i+3] for i in range(0,len(a),3)})
print(f'changed_px={ch} distinct_colors={cols}')
