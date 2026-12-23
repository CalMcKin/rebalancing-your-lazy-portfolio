# Portfolio Rebalancer — Handoff

Updated: 2026-12-23

## Deployment

- Repository: `/opt/rebalancing-your-lazy-portfolio`
- The primary install is the `portfolio-rebalancer` Deployment in the K3s
  `home-apps` namespace on `raspi-1`.
- The pod is built from `Dockerfile` and described by `k8s/deployment.yaml`.
  It runs as a non-root user and serves on host port 8000.
- The stack migration and rollout script is
  `/opt/server-controller/migrate-to-k3s.sh`; run it as root to rebuild and
  roll out both apps together. It imports the Docker-built image into K3s's
  containerd runtime.
- Access the app at `http://<host-address>:8000/`. Keep it on a trusted
  network; the static server has no authentication or HTTPS.
- `install-service.sh` was removed because it installed the retired
  `portfolio-rebalancer.service`. Do not recreate that systemd service.

Useful commands:

```sh
sudo k3s kubectl -n home-apps get deployment,pods,services
sudo k3s kubectl -n home-apps logs deployment/portfolio-rebalancer
sudo /opt/server-controller/migrate-to-k3s.sh
```

## Behavior to preserve

- The 401(k), Roth IRA, and Traditional Brokerage each have independent
  holdings, targets, sale permissions, and cash contributions. New accounts
  start with Total Stock (70%), Total Bond (10%), and Total International Stock
  (20%).
- The Summary tab aggregates current values by asset name across accounts. Its
  overall targets are independent of account targets, and it does not
  calculate trades.
- The account chart shows target, current, and after-trade percentages as
  three concentric rings; the legend reports all three values.
- At viewport widths up to 800px, tabs wrap, the chart stacks, and account and
  summary tables become labeled cards to avoid horizontal scrolling.
- Account data, summary targets, and the selected tab save to
  `localStorage` under `portfolio-rebalancer-state-v1`. Browser storage is
  origin-specific; the K3s deployment preserves port 8000 to preserve the
  existing origin.
- Positive contributions buy only unless an asset's sale checkbox is enabled.
  Withdrawals generate sells only.
- Reset restores only the active account to its initial assets and zero
  contribution.

## Validation

There is no configured test runner. For UI changes, build the image and verify
account switching, summary aggregation, calculations, and persistence across
reloads. The stack migration script rebuilds both images and checks that both
workloads roll out successfully.
