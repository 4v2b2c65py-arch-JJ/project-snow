d = "/Users/jjmarte/Documents/menos/christmas_code"
ns = {}
exec(open(d+"/sha.flake").read(), ns)
exec(open(d+"/recall.flake").read(), ns)
h = ns["sha"]("christmas")
print("hash:", h)
print("recalled:", ns["recall"]("present"))
