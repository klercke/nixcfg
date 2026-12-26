{ inputs, ... }:
{
  flake.modules.nixos.llm-worker =
    # LLM worker for the ProtoNet gateway.
    #
    # Model choices live in hlac's registries/models.yaml; this module turns the
    # entries for one worker into a llama-swap config. The worker's address comes
    # from hlac's generated hlac.json, so nothing here duplicates the registry.
    #
    # Enable per host:
    #   protonet.llmWorker.enable = true;
    #
    # The worker name defaults to the hostname, so the host needs a matching key
    # under `workers:` in models.yaml and an entry in devices.yaml.
    #
    # Needs the hlac repo as a flake input (flake = false) in `inputs.hlac`, and
    # `pkgs.unstable` for current llama.cpp / llama-swap builds.
    {
      config,
      lib,
      pkgs,
      ...
    }:

    let
      cfg = config.protonet.llmWorker;
      inherit (inputs) hlac;

      registry =
        (builtins.fromJSON (
          builtins.readFile "${hlac}/ansible/inventories/protonet/group_vars/all/hlac.json"
        )).hlac;

      device = registry.devices.${cfg.name} or null;
      gateway = registry.hosts.${cfg.gateway} or null;
      listenAddress = if device == null then null else device.ipv4;
      gatewayAddress = if gateway == null then null else gateway.ipv4;
      workerUrl = "http://${toString listenAddress}:${toString cfg.port}";

      # shortcut: nixpkgs llama-cpp 1.2.0 downloads shaderc while building, which the sandbox blocks.
      # Pins come from llama.cpp's ggml/src/ggml-vulkan/cmake/shaderc/sources.json.
      # Drop this once NixOS/nixpkgs#605331 lands.
      shadercSources =
        let
          get = url: sha256: pkgs.fetchurl { inherit url sha256; };
        in
        pkgs.runCommand "ggml-vulkan-shaderc-sources" { } ''
          unpack() { mkdir -p "$2"; tar -xzf "$1" --strip-components=1 -C "$2"; }
          unpack ${get "https://codeload.github.com/google/shaderc/tar.gz/b64fd42c4a2a9d501c47aca5d3571f7673a5e9cc" "b0f73c2f50df5f24e78fae6d04f1e95131c65ea3ea13fd8998a317a5d632a51f"} "$out"
          unpack ${get "https://codeload.github.com/KhronosGroup/glslang/tar.gz/e1b562a8bed273a02f30b59b66a5d499793cede5" "907174a24713c6202c146f164bf81783f1fbc79c8cb821a30f18f159eb980312"} "$out/third_party/glslang"
          unpack ${get "https://codeload.github.com/KhronosGroup/SPIRV-Tools/tar.gz/ef96ed763b43b59b33b31b362f09a02b729fa1c9" "82c62146083fd558735a3171cf97cfc47903ca7d368482e87f94bd44883c0f00"} "$out/third_party/spirv-tools"
          unpack ${get "https://codeload.github.com/KhronosGroup/SPIRV-Headers/tar.gz/04fd3caa1e8267e4d95c806cad901181728e1006" "392f4801409aad9c4f1b77745f179952fd6264e4c8bd0fc1bc45dfa6807bf6d0"} "$out/third_party/spirv-headers"
        '';

      llama =
        if cfg.acceleration == "rocm" then
          pkgs.unstable.llama-cpp.override {
            rocmSupport = true;
            inherit (cfg) rocmGpuTargets;
          }
        else
          (pkgs.unstable.llama-cpp.override { vulkanSupport = true; }).overrideAttrs (old: {
            cmakeFlags = old.cmakeFlags ++ [
              (lib.cmakeFeature "GGML_VULKAN_SHADERC_SOURCE_DIR" "${shadercSources}")
            ];
          });

      swapConfig =
        pkgs.runCommand "llama-swap-${cfg.name}.yaml"
          {
            nativeBuildInputs = [ pkgs.yq-go ];
            WORKER = cfg.name;
            EXPECTED_URL = workerUrl;
            LLAMA_SERVER = "${llama}/bin/llama-server";
          }
          ''
            models=${hlac}/registries/models.yaml

            # The gateway reaches this worker at the URL in models.yaml; refuse to
            # build if it disagrees with where this host will actually listen.
            url=$(yq '.workers[strenv(WORKER)].url' "$models")
            if [ "$url" != "$EXPECTED_URL" ]; then
              echo "models.yaml has workers.$WORKER.url = $url, but this host listens on $EXPECTED_URL" >&2
              exit 1
            fi

            # healthCheckTimeout covers first use, when llama-server downloads the
            # GGUF before it starts listening.
            yq '{
              "healthCheckTimeout": 1800,
              "models": (.models
                | with_entries(select(.value.worker == strenv(WORKER)))
                | map_values({
                    "cmd": strenv(LLAMA_SERVER) + " --port ''${PORT} -hf " + .hf
                                + " -ngl 99 -c " + (.ctx | tostring) + " --jinja"
                                + ((" " + .args) // ""),
                    "ttl": .ttl
                  }))
            }' "$models" > $out
          '';
    in
    {
      options.protonet.llmWorker = {
        enable = lib.mkEnableOption "this host as a llama-swap worker for the ProtoNet LLM gateway";

        name = lib.mkOption {
          type = lib.types.str;
          default = config.networking.hostName;
          defaultText = lib.literalExpression "config.networking.hostName";
          description = "Worker key in models.yaml and device key in devices.yaml.";
        };

        port = lib.mkOption {
          type = lib.types.port;
          default = 8080;
          description = "Port llama-swap listens on. Must match the worker URL in models.yaml.";
        };

        gateway = lib.mkOption {
          type = lib.types.str;
          default = "llm01";
          description = "Host in hosts.yaml allowed to reach the worker.";
        };

        acceleration = lib.mkOption {
          type = lib.types.enum [
            "vulkan"
            "rocm"
          ];
          default = "vulkan";
          description = "llama.cpp GPU backend. Vulkan builds far faster; ROCm can be quicker on supported cards.";
        };

        rocmGpuTargets = lib.mkOption {
          type = lib.types.listOf lib.types.str;
          default = [ "gfx1030" ];
          description = "GPU architectures to build for when acceleration is rocm. Fewer targets build faster.";
        };
      };

      config = lib.mkIf cfg.enable {
        assertions = [
          {
            assertion = device != null && listenAddress != null;
            message = "protonet.llmWorker: no device '${cfg.name}' with an address in hlac's devices.yaml.";
          }
          {
            assertion = gateway != null;
            message = "protonet.llmWorker: no host '${cfg.gateway}' in hlac's hosts.yaml.";
          }
        ];

        systemd.services.llama-swap = {
          description = "llama-swap LLM worker for ${cfg.gateway}";
          wantedBy = [ "multi-user.target" ];
          wants = [ "network-online.target" ];
          after = [ "network-online.target" ];

          environment.LLAMA_CACHE = "/var/lib/llama-swap/models";

          serviceConfig = {
            ExecStart =
              "${pkgs.llama-swap}/bin/llama-swap"
              + " --config ${swapConfig}"
              + " --listen ${toString listenAddress}:${toString cfg.port}";
            DynamicUser = true;
            StateDirectory = "llama-swap";
            SupplementaryGroups = [
              "render"
              "video"
            ];
            # The address can arrive after network-online on a DHCP desktop
            Restart = "on-failure";
            RestartSec = 5;
          };
        };

        # llama-swap has no auth: only the gateway may reach it, even from the
        # same VLAN.
        networking.firewall = lib.mkMerge [
          (lib.mkIf config.networking.nftables.enable {
            extraInputRules = ''
              ip saddr ${toString gatewayAddress} tcp dport ${toString cfg.port} accept
            '';
          })
          (lib.mkIf (!config.networking.nftables.enable) {
            extraCommands = ''
              iptables -A nixos-fw -p tcp -s ${toString gatewayAddress} --dport ${toString cfg.port} -j nixos-fw-accept
            '';
            extraStopCommands = ''
              iptables -D nixos-fw -p tcp -s ${toString gatewayAddress} --dport ${toString cfg.port} -j nixos-fw-accept || true
            '';
          })
        ];
      };
    };
}
