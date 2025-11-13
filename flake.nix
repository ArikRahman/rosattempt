{
  inputs = {
    nix-ros-overlay.url = "github:lopsided98/nix-ros-overlay/ros1-25.05";  # Use the correct branch for ROS 1!
    nixpkgs.follows = "nix-ros-overlay/nixpkgs";
  };
  outputs = { self, nix-ros-overlay, nixpkgs }:
    nix-ros-overlay.inputs.flake-utils.lib.eachDefaultSystem (system:
      let
        pkgs = import nixpkgs {
          inherit system;
          overlays = [ nix-ros-overlay.overlays.default ];
        };
      in {
        devShells.default = pkgs.mkShell {
          name = "ROS Noetic dev shell";
          packages = [
            pkgs.colcon
            # ... your other non-ROS deps
            (with pkgs.rosPackages.noetic; buildEnv {
              paths = [
                ros-core
                # ... other Noetic ROS packages you want (add more as needed)
              ];
            })
              (pkgs.python3.withPackages (ps: with ps; [ pyserial numpy ]))
          ];
          shellHook = ''
            export ROS_DISTRO=noetic
            echo "ROS Noetic environment loaded"
          '';
        };
      });
  nixConfig = {
    extra-substituters = [ "https://ros.cachix.org" ];
    extra-trusted-public-keys = [ "ros.cachix.org-1:dSyZxI8geDCJrwgvCOHDoAfOm5sV1wCPjBkKL+38Rvo=" ];
  };
}
