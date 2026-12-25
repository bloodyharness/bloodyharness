"""What stays running when the stand-in server ends in different ways: leftovers.py PROGRAM (built from host.main)."""
import json, os, signal, subprocess, sys, time

def mine():
    o=subprocess.run(["ps","-axo","pid=,ppid=,pgid=,command="],capture_output=True,text=True).stdout
    return [l.split() for l in o.splitlines() if l.split()[3:4]==["sleep"] and l.split()[4] in ("47210","47211","47212","47213","47214")]
names={"47210":"background job","47211":"nohup job","47212":"ignores signals","47213":"own session","47214":"foreground"}
typed=["sleep 47210 &","nohup sleep 47211 >/dev/null 2>&1 &","(trap '' HUP TERM INT; exec sleep 47212) &","perl -MPOSIX -e 'exit if fork; POSIX::setsid(); exec \"sleep\",\"47213\"'","sleep 47214"]
for mode in ("serve","guarded"):
  for how in ("stop","term","kill9","segv"):
    p=subprocess.Popen([sys.argv[1], mode],stdin=subprocess.PIPE,stdout=subprocess.DEVNULL,stderr=subprocess.PIPE,text=True)
    def say(o): p.stdin.write(json.dumps(o)+"\n"); p.stdin.flush()
    say({"what":"open","data":"/bin/zsh","args":["-f","-i"],"rows":40,"cols":140}); time.sleep(.7)
    for t in typed: say({"what":"type","data":t+"\r"}); time.sleep(.3)
    time.sleep(.7); n=len(mine())
    if how=="stop": p.stdin.close()
    else: p.send_signal({"term":15,"kill9":9,"segv":signal.SIGSEGV}[how])
    time.sleep(3)
    left=mine(); print(mode,how,"| ran",n,"| server gone",p.poll() is not None,"| left:",", ".join(names[l[4]] for l in left) or "nothing",flush=True)
    for l in left: os.kill(int(l[0]),9)
    if p.poll() is None: p.kill()
