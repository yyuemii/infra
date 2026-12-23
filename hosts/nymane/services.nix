{ ... }:
{
  imports = [
    ../../modules/k3s
  ];

  services.lumi.k3s = {
    enable = true;

    fluxcd = {
      enable = true;

      repository = "https://github.com/yyuemii/infra.git";
      path = "kubernetes/cluster/flux-system";
    };
  };

  services.onepassword-secrets.secrets = {
    k3sToken = {
      reference = "op://lumi/infra-k3s-token/token";
      mode = "0600";
      services = [ "k3s" ];
    };
  };
}
