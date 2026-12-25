# 0007: Start the server on demand, stop it when idle

Status: accepted, 2026-12-25

**Decision.** The app starts the server if it isn't running. It keeps going after the app closes. By default it exits after 10 minutes with no clients and no work. The time can be changed, and it can also be set to exit immediately or never.

**Why.** Long replies survive closing the app, with nothing to install and nothing left running for no reason.

**Cost.** The first launch after a break also has to start the server, so startup has to stay fast.

**Later.** Starting at login as a system service, mainly for remote machines.
