# Deploy ServerShield (about 30 minutes)

You need:

- **Two Ubuntu 24.04 servers (VPS)**, the smallest size is enough:
  1. **dashboard server**: runs the ServerShield website
  2. **demo server**: the server ServerShield checks in your demo
  They must be **different machines**, so the "seen from the internet" check really comes from outside.
- **A free domain name** for the dashboard (DuckDNS, step 3), so it gets HTTPS.
- **The code on GitHub** (step 1). A public repo is also part of the Unstop submission.

---

## 1. Put the code on GitHub

On your laptop, in the `servershield` folder:

```bash
git init
git add .
git commit -m "ServerShield v0.3"
git branch -M main
git remote add origin https://github.com/YOUR-USERNAME/servershield.git
git push -u origin main
```

Create the empty **public** repository on github.com first (no README). If your team is going for
the *Best Build with OxCode* track, make these commits through the OxCode agent instead.

## 2. Create the two servers

Any provider works: Rack'Em (participant discount), DigitalOcean (GitHub Student Developer Pack
credit), Azure for Students, AWS Lightsail, Hetzner and others. For each server:

- Image: **Ubuntu 24.04 LTS**, smallest plan (1 GB RAM is fine)
- Log in with an **SSH key**
- Write down its **public IP address**

If the provider has its own firewall (AWS security groups, Azure network security groups, Oracle
security lists), allow inbound **22, 80 and 443** for the dashboard server. On the demo server,
don't add an extra provider firewall: you want the internet to see its problems.

**Write down the exact time the demo server goes online.** Its attack chart will show how fast
bots find a new server, and that real number belongs in your pitch.

## 3. Get a free domain (DuckDNS)

1. Go to **duckdns.org** and sign in (GitHub or Google).
2. Add a subdomain, for example `servershield-myteam`.
3. Set **current ip** to the **dashboard server's** IP and click **update ip**.

Your dashboard address is now `servershield-myteam.duckdns.org`. Check it from your laptop:
`ping servershield-myteam.duckdns.org` should show the dashboard server's IP.

## 4. Install the dashboard (on the dashboard server)

```bash
ssh ubuntu@DASHBOARD-IP
```
```bash
git clone https://github.com/YOUR-USERNAME/servershield.git
```
```bash
cd servershield && sudo bash deploy/setup-dashboard.sh servershield-myteam.duckdns.org
```

It takes 2–4 minutes. At the end it prints the **dashboard password**: save it in your team's
password manager. Then open `https://servershield-myteam.duckdns.org` and sign in.

To update the dashboard after you push new code:

```bash
cd ~/servershield && git pull && sudo bash deploy/setup-dashboard.sh servershield-myteam.duckdns.org
```

It keeps your password and data.

## 5. Connect your servers

In the dashboard, add a server, then run the five install steps it shows **on that server**:

1. **dashboard**: the dashboard server itself. It should score well, which shows the judges that
   you use your own tool.
2. **demo-vps**: your demo server.

After each server's first report, the outside check runs by itself within a few seconds.

## 6. Make the demo server show real problems, safely

Follow [deploy/DEMO-SERVER.md](deploy/DEMO-SERVER.md). It uses fake data and long random
passwords, so the problems are real enough to detect but nobody can abuse them.

## 7. Give the judges a link

Open **demo-vps → Public link → Create a public link**. Open the link in a private/incognito
window to check it works without signing in. Put the dashboard address **and** this public link
in your Unstop submission.

---

## No VPS? Plan B: a VM on your laptop

You can demo everything except the outside check with an Ubuntu 24.04 VM in VirtualBox:

1. New VM → Ubuntu 24.04 Server, 2 GB RAM, 20 GB disk, network **Bridged Adapter**. In the installer, tick
   **Install OpenSSH server**.
2. Make it weak with [deploy/DEMO-SERVER.md](deploy/DEMO-SERVER.md) steps 1, 3 and 5 (Docker in step 2 also works
   inside the VM).
3. Add it in the dashboard and run the install steps in the VM.
4. The agent notices the VM has no public address of its own, so the dashboard **does not** port-scan your home
   internet connection. The report says why. (Your home IP can be shared with other customers of your ISP.)
5. Login attacks: bots can't reach a VM behind your router. From your laptop, make a few failed logins against
   **your own VM** (`ssh fakeuser@VM-IP`) and they appear in the next report.

**Where to run the dashboard in Plan B:** it keeps its data in a SQLite file, so it needs a disk that survives
restarts. A host whose disk is wiped on restart (for example Render's free plan, which also sleeps when idle) loses
every server and token, and your agent starts getting "unknown token". Either run it on a host with persistent
storage, or run it on your laptop for the demo and record the video there.

## Another way: Docker or a platform like Railway or Fly.io

The repository has a `Dockerfile`. Any host that runs containers can run the dashboard:

```bash
docker build -t servershield .
```
On your own server, run it **behind an HTTPS reverse proxy** (Caddy or nginx) and publish the port to this
machine only (`127.0.0.1:`), so the proxy is the only way in:

```bash
docker run -d -p 127.0.0.1:8000:8000 -v servershield-data:/data -e SETUP_CODE=choose-a-long-one -e SECRET_KEY=any-long-random-text -e TRUST_PROXY=1 servershield
```

> **Only set `TRUST_PROXY=1` when a proxy is the only way to reach the app.** It tells ServerShield to believe
> the `X-Forwarded-For` header the proxy adds. If people can reach gunicorn directly (for example with
> `-p 8000:8000`, which publishes the port to the whole internet), anyone can write that header themselves: they
> can then guess passwords without ever hitting the rate limit, and make the outside check scan any address.
> Without a proxy, leave `TRUST_PROXY` out.

On a platform: point it at your GitHub repo, set the same three environment variables, and attach
a **persistent volume at `/data`**, or your data disappears on every redeploy. Platforms like Railway, Fly.io
and Render put their own proxy in front of the container and don't let anyone reach it directly, so
`TRUST_PROXY=1` is right there. The platform must
also allow outgoing connections to any IP address, or the outside check can't run.

## If something doesn't work

| Problem | Fix |
|---|---|
| The site doesn't load | Check DuckDNS points to the dashboard IP (`nslookup YOUR-DOMAIN`), and that ports 80 and 443 are open in the provider's firewall. Caddy's log: `sudo journalctl -u caddy -n 30` |
| "The app didn't start" | `sudo journalctl -u servershield -n 50` |
| The agent says "Could not reach the dashboard" | On that server: `sudo cat /etc/servershield.env` (the address must be `https://YOUR-DOMAIN`), then `curl https://YOUR-DOMAIN/health` |
| "…is a private address, so it can't be checked from the internet" | The agent must reach the dashboard over the internet, through `https://YOUR-DOMAIN`, not a private IP |
| Forgot the dashboard password | On the dashboard server: `sudo cat /etc/servershield/dashboard.env` |
| Locked out after an SSH change | Use your provider's web console to log in and undo the last change |
