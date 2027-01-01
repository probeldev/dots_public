{ lib, pkgs, ... }:

{
  networking.firewall.allowedTCPPorts = [ 11434 ];

  swapDevices = [
    {
      device = "/var/lib/swapfile";
      size = 20 * 1024;
    }
  ];

  services.ollama = {
    enable = true;
    host = "0.0.0.0";
    port = 11434;
    package = pkgs.ollama-cpu;
    user = "sergey";
    group = "users";
    home = "/home/sergey";
    modelsDir = "/home/sergey/.ollama/models";
    environmentVariables = {
      OLLAMA_CONTEXT_LENGTH = "65536";
      OLLAMA_KV_CACHE_TYPE = "q8_0";
      OLLAMA_FLASH_ATTENTION = "1";
      OLLAMA_MAX_LOADED_MODELS = "1";
      OLLAMA_KEEP_ALIVE = "10m";
    };
  };

  # Prevent a dynamic userdb record for sergey from overriding the login home with /.
  systemd.services.ollama.serviceConfig.DynamicUser = lib.mkForce false;

  # WorkingDirectory and the existing model cache are in sergey's home.
  systemd.services.ollama.serviceConfig.ProtectHome = lib.mkForce false;

  # The Ollama module defaults static users to system users; sergey is a normal user.
  users.users.sergey.isSystemUser = lib.mkForce false;

  systemd.services.cpu-freq-unlock = {
    description = "Unlock maximum CPU frequency for Ollama";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.linuxPackages.cpupower}/bin/cpupower frequency-set -u 3900MHz";
    };
  };
  systemd.services.tp-fan = {
    description = "Set ThinkPad fan for sustained Ollama load";
    wantedBy = [ "multi-user.target" ];
    after = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      ExecStart = "${pkgs.bash}/bin/sh -c 'echo level 4 > /proc/acpi/ibm/fan'";
    };
  };
}
