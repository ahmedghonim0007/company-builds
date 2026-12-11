import socket, sys
host = sys.argv[1] if len(sys.argv) > 1 else '127.0.0.1'
rng = sys.argv[2] if len(sys.argv) > 2 else '1-1024'
a, b = (int(x) for x in rng.split('-'))
open_ports = []
for p in range(a, b + 1):
    s = socket.socket(); s.settimeout(0.05)
    try:
        if s.connect_ex((host, p)) == 0:
            open_ports.append(p)
    finally:
        s.close()
print('host', host, 'range', rng, 'open', open_ports)
