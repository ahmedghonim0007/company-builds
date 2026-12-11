import hashlib, sys, os
p = sys.argv[1]
d = open(p, 'rb').read()
print('file', p, 'size', len(d), 'sha256', hashlib.sha256(d).hexdigest()[:32])
print('magic', d[:4].hex())
