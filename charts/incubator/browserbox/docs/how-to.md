---
title: How-To
---

BrowserBox is commercial software. You bring your own license key: get a license or a 7-day evaluation at [BrowserBox key guide](https://browserbox.io/go/cat-truecharts?to=truenas). Without a valid key and `browserbox.acceptAgreement: true`, the container exits at its license check.

## Hostnames and ingress

BrowserBox serves four origins from one listener on port `8080`: the main page, audio, documents and DevTools. Give each one its own hostname and point all four at the same release through an HTTPS ingress. Requests for any other `Host` get `421`.

```yaml
browserbox:
  licenseKey: XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX-XXXX
  acceptAgreement: true
  hosts:
    main: browser.example.com
    audio: audio.browser.example.com
    docs: docs.browser.example.com
    devtools: devtools.browser.example.com

ingress:
  main:
    enabled: true
```

The `ingress.main.hosts` defaults already list all four `browserbox.hosts`. Your certificate must cover all four names. TLS terminates at the ingress (`BBX_TLS_MODE=external`), and the ingress must pass WebSocket upgrades and keep long connections open.

## Signing in

Set `browserbox.loginToken` (32 to 128 hex characters) to know the login URL in advance: `https://<main host>/login?token=<token>`. Leave it empty and BrowserBox writes a link to `/home/bbuser/.config/dosaygo/bbpro/login.link` on the `home` volume:

```bash
kubectl exec -n <namespace> <browserbox pod> -- cat /home/bbuser/.config/dosaygo/bbpro/login.link
```

The token only applies on first start. Later restarts keep the configured one.

## Security context

The image starts as root to admit the license and take ownership of `/home/bbuser`, then drops to its own `bbuser` (uid `1000`) with `setpriv`. `BBX_SUDOLESS=true` keeps it from using `sudo` after that.

Chromium sandboxes each renderer in an unprivileged user namespace, which the `RuntimeDefault` seccomp profile blocks, so the chart sets `seccompProfile: Unconfined`. To keep a seccomp filter, place a profile on each node under the kubelet seccomp directory that is the container runtime's default plus `clone` and `unshare`, then select it:

```yaml
securityContext:
  container:
    seccompProfile:
      type: Localhost
      profile: browserbox-chrome.json
```

Nodes must also allow unprivileged user namespaces (for example `kernel.apparmor_restrict_unprivileged_userns=0` on Ubuntu 24.04).

## Resources

Chromium uses `/dev/shm`; the chart mounts a 1 GiB memory-backed volume there, which counts against the pod memory limit. Keep the limit at 4 GiB or more.
