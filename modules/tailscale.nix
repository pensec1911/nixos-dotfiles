# Tailscale client for the homelab tailnet (self-hosted Headscale, not
# tailscale.com). Control server, ACLs and DNS live in the homelab repos
# (IaC-salt formulas/headscale); this only joins the laptop as a user node.
#
# - accept-routes: the LAN 192.168.178.0/24 via the subnet router `gateway`.
#   On Linux the tailnet route wins over the directly connected LAN, so at
#   home LAN traffic also goes through gateway (by design: same path and ACL
#   everywhere).
# - accept-dns: MagicDNS from Headscale (override_local_dns) — resolves
#   <name>.home.ilpaa.xyz (Caddy on edge) and <device>.ts.ilpaa.xyz. Tailscale
#   turns DoT/DNSSEC off for its own link in systemd-resolved; while it's up,
#   other lookups go through 100.100.100.100 to Headscale's resolvers too.
#
# First login: a single-use pre-auth key (headscale preauthkeys create
# --user <admin-id>) in authKeyFile, root-only, outside the repo. Only read
# while the node isn't logged in; delete it afterwards. Node keys of user
# nodes expire after 180d (Headscale node.expiry) — then a new key.
{ ... }:

let
  loginServer = "https://hs.ilpaa.xyz";
  prefs = [ "--accept-routes" "--accept-dns" ];
in
{
  services.tailscale = {
    enable = true;
    useRoutingFeatures = "client";
    # Direct WireGuard paths instead of the DERP relay where NAT allows it.
    openFirewall = true;
    authKeyFile = "/var/lib/tailscale/authkey";
    # `tailscale up` wants every non-default pref mentioned again.
    extraUpFlags = [ "--login-server=${loginServer}" ] ++ prefs;
    # Applied on every start (tailscaled-set), also when already logged in.
    extraSetFlags = prefs;
  };
}
