# How the runners connect

GitHub runners cannot reach each other by address, so extra runners need a tunnel. [crew.gha](several.md) opens a free quick tunnel of Cloudflare, which needs no account. It was the only one of three with a usable speed between all pairs of runners (23 pairs, 60 MB/s in the median). **The address of the tunnel works like a password, and the tunnel is not for confidential data.**

```{.r .code-overflow-wrap}
crew.gha::crew_controller_gha(workers = 16) # connect = "cloudflare" is the default
# A private network instead. It needs an account and two secrets, and has not been tested on GitHub:
# crew.gha::use_crew_gha(connect = "tailscale")
# crew.gha::crew_controller_gha(workers = 16, connect = "tailscale")
```

## What the tunnels did

In 54 attempts through private and public addresses, none reached another runner. Three tunnels work without an account:

* **Cloudflare quick tunnel:** all traffic goes through Cloudflare's network.
* **[tailcat](https://github.com/tailscale/tailcat)**, a small program by Tailscale, and **iroh**, used through its program [dumbpipe](https://github.com/n0-computer/dumbpipe): both try to open a direct path between the runners, and fall back to a shared server.

::: {layout-align="left"}

::: {.cell-output-display}

| Tunnel     | MB/s to a worker | MB/s back | Pairs without usable speed | Round trip, ms (range) | Ten minutes without traffic | Runner vanishes           |
| :--------- | ---------------: | --------: | -------------------------: | ---------------------: | :-------------------------- | :------------------------ |
| Cloudflare | 60               | 58        | 0 of 23                    | 49 (10 to 83)          | survives                    | not noticed in 10 minutes |
| tailcat    | 35               | 64        | 5 of 21                    | 34 (2 to 84)           | survives                    | not noticed in 10 minutes |
| iroh       | 7                | 48        | 3 of 7                     | 24 (10 to 113)         | survives                    | noticed after 31 s        |

: Median over pairs of runners, for pieces of 20 MB. Without usable speed means under 3 MB/s, or not finished in 40 s. Source: measurements `runners/network.csv` and `runners/silence.csv`, GitHub Actions, 2026-12-25. {.caption-top .table}

:::

:::

* **Cloudflare is the best of the three.** tailcat had shorter round trips, and 47 MB/s in the pairs where it got a direct path, but some pairs did not get one. iroh failed to move data in 3 of 7 pairs.
* **A vanished runner may not be noticed.** Give the pipeline step a time limit ([what happens then](several.md#breaks)).
* **None of them promises anything.** Cloudflare offers its quick tunnels [for testing and development](https://developers.cloudflare.com/cloudflare-one/networks/connectors/cloudflare-tunnel/do-more-with-tunnels/trycloudflare/). The shared servers of [iroh](https://docs.iroh.computer/iroh-services/relays/public) and [tailcat](https://github.com/tailscale/tailcat#readme) limit how much they pass on.
* **Too many new tunnels are refused.** After about 15 tunnels in 15 minutes from one computer, Cloudflare answered with status 429. This was seen by hand and there is no log of it.

## What the address gives away

* **Traffic is encrypted from one R process to the other.** crew.gha turns this on. Cloudflare carries the data but cannot read it.
* **Encryption does not keep strangers out.** In a [test on one computer](https://github.com/noamross/r-cloud-pipelines/blob/main/bench/runners/local_checks.R) with mirai, which crew uses, someone who knew only the address fetched the certificate from the pool itself, joined, and was given a task. Source: measurements `runners/local_checks.csv`, one computer, 2026-12-25.
* **So whoever gets the address while the pipeline runs** can be given tasks, sees their data and code, and can send back an R object that runs code on the first runner when it is read.
* **The address is random and is not printed.** crew.gha passes it to the extra runners as an input of their workflow and masks it in their logs. It was in none of the logs of its [test runs](https://github.com/noamross/crew.gha/blob/73d4a14d78463d9d1720833f3db0a8f62f76adcb/docs/architecture.md).
* **Do not send** confidential data through it, and no secret as part of the code of a target or of a value. For such data use a network with accounts, such as Tailscale.

A fixed pool of runners, tried in an earlier version, passed the address to the other jobs in an artifact, which anybody can download, and without encryption. Do not do that in a public repository. crew.gha does not use a fixed pool.

## Not tested

* [Tailscale](https://tailscale.com/) between runners. Its free plan includes [1,000 minutes a month](https://tailscale.com/pricing) for short-lived machines.
* ngrok, whose free plan ends at [1 GB a month](https://ngrok.com/docs/pricing-limits/free-plan-limits/) and asks for [a payment card](https://ngrok.com/docs/universal-gateway/tcp).
