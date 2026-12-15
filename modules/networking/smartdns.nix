{
  config,
  lib,
  pkgs,
  ...
}:

let
  geositeDir = "/var/lib/smartdns";
  geositeBaseUrl = "https://cdn.jsdelivr.net/gh/Loyalsoldier/v2ray-rules-dat@release";
  geositeLists = {
    "china.list" = [
      "${geositeBaseUrl}/direct-list.txt"
      "${geositeBaseUrl}/china-list.txt"
    ];
    "ads.list" = [
      "${geositeBaseUrl}/reject-list.txt"
    ];
  };

  mkGroupServers =
    groups:
    lib.concatLists (
      lib.mapAttrsToList (group: ips: map (ip: "${ip} -group ${group} -exclude-default-group") ips) groups
    );
in
lib.mkIf config.services.smartdns.enable {
  services.smartdns = {
    settings = {
      bind = "[::]:53";
      cache-checkpoint-time = 43200;
      cache-file = "${geositeDir}/cache";
      cache-persist = true;
      cache-size = 65536;
      dualstack-ip-selection = true;
      dualstack-ip-selection-threshold = 20;
      log-level = "warn";
      log-num = 1;
      log-size = "128k";
      prefetch-domain = true;
      serve-expired = true;
      serve-expired-ttl = 21600;
      speed-check-mode = "tcp:443,ping";
      server = mkGroupServers {
        google = [
          "8.8.8.8"
          "8.8.4.4"
          "2001:4860:4860::8888"
          "2001:4860:4860::8844"
        ];
        cloudflare = [
          "1.1.1.1"
          "1.0.0.1"
          "2606:4700:4700::1111"
          "2606:4700:4700::1001"
        ];
        alidns = [
          "223.5.5.5"
          "223.6.6.6"
          "2400:3200::1"
          "2400:3200:baba::1"
        ];
        dnspod = [
          "119.29.29.29"
          "2402:4e00::"
        ];
        twnic = [
          "101.101.101.101"
          "2001:de4::101"
        ];
      };
      server-https = [
        "https://doh.pub/dns-query -group cn -exclude-default-group"
        "https://dns.twnic.tw/dns-query"
      ];
      server-http3 = [
        "h3://dns.google/dns-query"
        "h3://cloudflare-dns.com/dns-query"
        "h3://dns.alidns.com/dns-query -group cn -exclude-default-group"
      ];
      domain-set = [
        "-name cn -file ${geositeDir}/china.list"
        "-name ad -file ${geositeDir}/ads.list"
      ];
      address = [
        "/domain-set:ad/#"
      ];
      nameserver = [
        "/dns.google/google"
        "/cloudflare-dns.com/cloudflare"
        "/alidns.com/alidns"
        "/doh.pub/dnspod"
        "/twnic.tw/twnic"
        "/domain-set:cn/cn"
      ];
    };
  };

  services.resolved.settings.Resolve = {
    DNS = lib.mkForce [ "127.0.0.1" ];
    DNSStubListener = false;
  };

  systemd = {
    tmpfiles.rules = map (name: "f ${geositeDir}/${name} 0644 root root -") (
      builtins.attrNames geositeLists
    );

    timers."updategeosite" = {
      wantedBy = [ "timers.target" ];
      timerConfig = {
        OnCalendar = "*-*-* 07:30:00";
        RandomizedDelaySec = "15m";
        Persistent = true;
      };
    };

    services."updategeosite" = {
      path = with pkgs; [
        curl
        diffutils
      ];
      script = ''
        set -euo pipefail

        state_dir=${lib.escapeShellArg geositeDir}
        tmpdir=$(mktemp -d "$state_dir/.update.XXXXXX")
        trap 'rm -rf "$tmpdir"' EXIT

        fetch_list() {
          local name="$1"
          shift
          local staged="$tmpdir/$name"

          {
            for url in "$@"; do
              curl -fsSL \
                --retry 3 \
                --retry-delay 2 \
                --connect-timeout 15 \
                --max-time 60 \
                "$url"
              printf '\n'
            done
          } | grep -v '^[[:space:]]*$' | sort -u > "$staged"

          if [ ! -s "$staged" ]; then
            echo "Error: fetched empty rule list for $name" >&2
            return 1
          fi

          chmod 0644 "$staged"
        }

        ${lib.concatStringsSep "\n" (
          lib.mapAttrsToList (
            name: urls: "fetch_list ${lib.escapeShellArg name} ${lib.escapeShellArgs urls}"
          ) geositeLists
        )}

        changed=0
        for name in ${lib.escapeShellArgs (builtins.attrNames geositeLists)}; do
          staged="$tmpdir/$name"
          target="$state_dir/$name"
          if ! cmp -s "$staged" "$target"; then
            mv -f "$staged" "$target"
            changed=1
          fi
        done

        if [ "$changed" -eq 1 ]; then
          systemctl try-restart smartdns.service
        fi
      '';
      after = [ "network-online.target" ];
      wants = [ "network-online.target" ];
      serviceConfig = {
        Type = "oneshot";
        StateDirectory = "smartdns";
      };
    };
  };

  preservation.preserveAt."/nix/persist".directories = [
    geositeDir
  ];
}
