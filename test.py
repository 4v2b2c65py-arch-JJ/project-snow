d = "/Users/jjmarte/Documents/menos/christmas_code"
ns = {}
exec(open(d+"/biom.flake").read(), ns)
env = ns["set_temp"]({}, -20)
print("temp:", env["temp"])
exec(open(d+"/present.flake").read(), ns)
print("calendar ok")
