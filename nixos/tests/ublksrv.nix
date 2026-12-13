{ lib, ... }:
{
  name = "ublksrv";
  meta.maintainers = [ lib.maintainers.skyesoss ];

  nodes = {
    open = {
      programs.ublksrv.enable = true;

      users.users.alice.isNormalUser = true;
    };

    restricted = {
      programs.ublksrv = {
        enable = true;
        unprivileged.group = "ublk";
      };

      users.users.alice = {
        isNormalUser = true;
        extraGroups = [ "ublk" ];
      };
      users.users.bob.isNormalUser = true;
    };
  };

  testScript = ''
    import re
    import shlex

    def as_user(machine, user, cmd):
        return machine.succeed(f"su - {user} -c {shlex.quote(cmd)}")

    # The null, nfs and iscsi targets refuse unprivileged devices, so use
    # a loop device backed by a file the user owns.
    def add_dev(machine, user, args="--buffered_io"):
        as_user(machine, user, "truncate -s 16M ~/disk.img")
        out = as_user(machine, user, f"ublk add -t loop -f ~/disk.img --unprivileged {args}")
        m = re.search(r"dev id (\d+):", out)
        assert m, f"unexpected output from ublk add: {out}"
        dev = int(m.group(1))
        machine.wait_until_succeeds(f"test -b /dev/ublkb{dev}")
        return dev

    def del_dev(machine, user, dev):
        as_user(machine, user, f"ublk del -n {dev}")
        machine.wait_until_fails(f"test -e /dev/ublkb{dev}")

    start_all()
    open.wait_for_unit("multi-user.target")
    restricted.wait_for_unit("multi-user.target")

    with subtest("ublk_drv is loaded and the control node is world accessible"):
        open.succeed("grep -q '^ublk_drv ' /proc/modules")
        assert open.succeed("stat -c %a /dev/ublk-control").strip() == "666"
        assert open.succeed("stat -c %a /run/ublksrvd").strip() == "1777"

    with subtest("unprivileged user can create and use a ublk device"):
        dev = add_dev(open, "alice")
        for node in [f"/dev/ublkb{dev}", f"/dev/ublkc{dev}"]:
            open.wait_until_succeeds(f"test \"$(stat -c %U {node})\" = alice")
        as_user(open, "alice", f"ublk list -n {dev} | grep -q 'owner: 1000:'")
        as_user(open, "alice", f"echo hello-ublk | dd of=/dev/ublkb{dev} conv=fsync status=none")
        as_user(open, "alice", f"dd if=/dev/ublkb{dev} bs=512 count=1 status=none | grep -q hello-ublk")
        as_user(open, "alice", "grep -q hello-ublk ~/disk.img")
        del_dev(open, "alice", dev)

    with subtest("loop block size options"):
        dev = add_dev(open, "alice", "--logical-block-size 4096 --physical-block-size 4096")
        as_user(open, "alice", f"ublk list -n {dev} | grep -qF '\"direct_io\":1'")
        queue = f"/sys/block/ublkb{dev}/queue"
        assert open.succeed(f"cat {queue}/logical_block_size").strip() == "4096"
        assert open.succeed(f"cat {queue}/physical_block_size").strip() == "4096"
        open.wait_until_succeeds(f"test \"$(stat -c %U /dev/ublkb{dev})\" = alice")
        as_user(open, "alice", f"echo hello-4k | dd of=/dev/ublkb{dev} bs=4096 conv=sync,fsync status=none")
        as_user(open, "alice", "grep -q hello-4k ~/disk.img")
        del_dev(open, "alice", dev)

        as_user(open, "alice", "! ublk add -t loop -f ~/disk.img --unprivileged --logical-block-size 1000")

    with subtest("root can still create privileged devices"):
        open.succeed("ublk add -t null -n 7")
        open.wait_until_succeeds("test -b /dev/ublkb7")
        assert open.succeed("stat -c %U /dev/ublkb7").strip() == "root"
        open.succeed("ublk del -n 7")

    with subtest("group-restricted control node"):
        assert restricted.succeed("stat -c '%a %G' /dev/ublk-control").strip() == "660 ublk"
        assert restricted.succeed("stat -c '%a %G' /run/ublksrvd").strip() == "1770 ublk"
        restricted.fail("su - bob -c 'truncate -s 16M ~/disk.img && ublk add -t loop -f ~/disk.img --unprivileged'")
        dev = add_dev(restricted, "alice")
        restricted.wait_until_succeeds(f"test \"$(stat -c %U /dev/ublkb{dev})\" = alice")
        del_dev(restricted, "alice", dev)
  '';
}
