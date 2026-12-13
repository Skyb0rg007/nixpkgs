{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.ublksrv;

  inherit (cfg.unprivileged) group;

  chown = "${cfg.package}/libexec/ublk_chown.sh";
in
{
  options.programs.ublksrv = {
    enable = lib.mkEnableOption "ublksrv, the userspace daemon of the ublk block device framework";

    package = lib.mkPackageOption pkgs "ublksrv" { };

    unprivileged = {
      enable = lib.mkOption {
        type = lib.types.bool;
        default = true;
        description = ''
          Whether to allow unprivileged users to create and manage ublk
          devices with `ublk add --unprivileged`. This changes the permissions
          of `/dev/ublk-control` and gives ownership of each new
          `ublkb*`/`ublkc*` device node to the user who created it.
        '';
      };

      group = lib.mkOption {
        type = lib.types.nullOr lib.types.str;
        default = null;
        example = "ublk";
        description = ''
          Restrict access to `/dev/ublk-control` to members of this group,
          which is created if needed. This also controls the permission and
          ownership of the /run/ublksrvd directory, used for pid files.
          When `null`, every user may create unprivileged ublk devices.
        '';
      };
    };
  };

  config = lib.mkIf cfg.enable (
    lib.mkMerge [
      {
        environment.systemPackages = [ cfg.package ];

        boot.kernelModules = [ "ublk_drv" ];
      }

      (lib.mkIf cfg.unprivileged.enable {
        services.udev.extraRules = ''
          KERNEL=="ublk-control", ${
            if group == null then ''MODE="0666"'' else ''GROUP="${group}", MODE="0660"''
          }, OPTIONS+="static_node=ublk-control"
          ACTION=="add", KERNEL=="ublk[bc]*", RUN+="${chown} %k 'add' '%M' '%m'"
          ACTION=="remove", KERNEL=="ublk[bc]*", RUN+="${chown} %k 'remove' '%M' '%m'"
        '';

        # The ublk daemons write their pid files to /run/ublksrvd by default
        systemd.tmpfiles.rules = [
          (
            if group == null then "d /run/ublksrvd 1777 root root -" else "d /run/ublksrvd 1770 root ${group} -"
          )
        ];

        users.groups = lib.mkIf (group != null) { ${group} = { }; };
      })
    ]
  );

  meta.maintainers = [ lib.maintainers.skyesoss ];
}
