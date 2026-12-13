# Runs the test suite from the ublksrv source tree (tests/).
{ lib, pkgs, ... }:
{
  name = "ublksrv-upstream";
  meta.maintainers = [ lib.maintainers.skyesoss ];

  nodes.machine =
    { config, ... }:
    {
      programs.ublksrv.enable = true;

      # The tests cover features such as BATCH_IO, AUTO_ZC (auto buffer
      # registration) and SHMEM_ZC, which need a recent ublk_drv.
      boot.kernelPackages = pkgs.linuxPackages_latest;

      environment.systemPackages = with pkgs; [
        e2fsprogs # generic/003 makes a filesystem of the same type as /
        fio
        nbd # nbd-client, for the kernel nbd baseline
        nbdkit
        which
      ];

      environment.etc."ublksrv-src".source = config.programs.ublksrv.package.src;

      # loop images of 1G and nbd images of 2G
      virtualisation = {
        cores = 4;
        memorySize = 4096;
        diskSize = 8192;
      };
    };

  testScript = ''
    import re

    # Most tests report failures only on stdout, and exit 0.
    failure_patterns = [
      r"ublkb-unknown",  # ublk add failed
      r"^FAIL:",
      r"^SKIP:",
      r"no free ublk device nodes",
      r"please install",
      r"delete \S+ failed",
      r"device isn't",
      r"\.\.\.failed$",
      r"ublk add failed",
      r"expected failure, got",
      r"logical block size \d+, expected",
      r"not in IO_FLUSHER state",
      r"incorrect nosrv behavior",
      r"I/O error while ublk server still up",
      r"failed to recover device!\n(?!\s*forgiving expected recovery failure)",
      r"recovery unexpectedly succeeded",
      r"previously queued I/O did not succeed",
      r"I/O error after recovery",
      r"_fio_perf:",
      r"iops (read )?,",
    ]

    def check(status, out):
      problems = [f"exit status {status}"] if status != 0 else []
      problems += [p for p in failure_patterns if re.search(p, out, re.MULTILINE)]
      return problems

    machine.wait_for_unit("multi-user.target")

    # The tests write scratch files next to themselves, so they need a
    # writable copy. loop/013 looks for ../utils/htlb.sh.
    machine.succeed(
      "mkdir -p /root/ublksrv/utils /root/ublksrv/tmp",
      "cp -r /etc/ublksrv-src/tests /root/ublksrv/",
      "cp /etc/ublksrv-src/utils/htlb.sh /root/ublksrv/utils/",
      "chmod -R u+w /root/ublksrv",
    )

    tests = machine.succeed(
      "cd /root/ublksrv/tests && ls -d {generic,null,loop,nbd}/[0-9]*"
    ).split()
    assert len(tests) > 0

    failed = {}
    for t in tests:
      with subtest(t):
        # tests/run_test.sh neither waits for the tests nor reports their
        # exit status, so set up its environment and run them directly.
        status, out = machine.execute(
          "cd /root/ublksrv/tests && "
          "UBLK=ublk TEST_DIR=$PWD UBLK_TMP=$(mktemp) UBLK_TMP_DIR=/root/ublksrv/tmp "
          "ALL_TGTS='null loop nbd' TRUNTIME=2 T_TYPE_PARAMS= "
          f"timeout 600 bash ./{t} 2>&1",
          timeout=700,
        )
        machine.log(out)
        problems = check(status, out)
        if problems:
          machine.log(f"{t} failed: {problems}")
          failed[t] = problems

    assert not failed, f"failed tests: {failed}"
  '';
}
