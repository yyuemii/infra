{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.services.lumi.k3s.fluxcd;

  manifest = "${cfg.repository}/${cfg.path}";
in
{
  config = lib.mkIf cfg.enable {
    environment.systemPackages = with pkgs; [
      fluxcd
      gitMinimal
    ];

    systemd.services.k3s-flux-bootstrap = {
      description = "Bootstraps a flux instance onto the k3s cluster using the flux operator";

      after = [ "k3s.service" ];
      wants = [ "k3s.service" ];
      wantedBy = [ "multi-user.target" ];

      environment = {
        KUBECONFIG = "/etc/rancher/k3s/k3s.yaml";
      };

      path = with pkgs; [
        gitMinimal
        kubectl
        kubernetes-helm
      ];

      serviceConfig = {
        Type = "oneshot";

        Restart = "on-failure";
        RestartSec = "30s";

        ExecStart = pkgs.writeShellScript "flux-bootstrap.sh" ''
          set -e

          # check if helm already has the flux operator helm chart, skipping bootstrap if so
          if ! helm status flux-operator -n flux-system >/dev/null 2>&1; then
            # install flux operator helm chart to get the crds neccessary for bootsrapping
            helm upgrade --install flux-operator oci://ghcr.io/controlplaneio-fluxcd/charts/flux-operator \
            --namespace flux-system \
            --create-namespace

            # apply the flux-system manifests to the cluster
            kubectl apply -k ${manifest}
          fi
        '';
      };
    };
  };
}
