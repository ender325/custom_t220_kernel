#!/bin/bash
# looks for the mistakes that broke older versions
cd "$(dirname "$0")/out" || exit 1
export PATH=/usr/lib/llvm-19/bin:$PATH
bad=0

for f in ksu_reboot_hook ksu_handle_sys_reboot ksu_hook_setresuid ksu_avc_spoof_hook ksu_tp_change_begin susfs_init nomount_init; do
    if ! grep -q " $f$" System.map; then
        echo "missing in the kernel: $f"
        bad=1
    fi
done

# the Manager and SUSFS talk to the kernel through the reboot call
calls=$(llvm-objdump -d --disassemble-symbols=__arm64_sys_reboot vmlinux)
for f in ksu_reboot_hook ksu_handle_sys_reboot; do
    if ! echo "$calls" | grep -q "<$f>"; then
        echo "reboot does not call $f"
        bad=1
    fi
done

# without this hook the Manager says Unsupported
if ! grep -B3 "ksu_register_syscall_hook(__NR_setresuid" ../kernel/KernelSU/kernel/hook/syscall_hook_manager.c | grep -q "no hook inside kernel/sys.c"; then
    echo "the setresuid hook is not on"
    bad=1
fi

# kprobes crash this tablet at boot
probes=$(find drivers/kernelsu/ fs/nomount fs/susfs.o -name '*.o' | xargs llvm-nm -A -u 2>/dev/null | grep -E " register_k(ret)?probe")
if [ -n "$probes" ]; then
    echo "kprobes are used here:"
    echo "$probes"
    bad=1
fi

for o in CONFIG_KSU=y CONFIG_KSU_SUSFS=y CONFIG_NOMOUNT=y; do
    if ! grep -q "^$o$" .config; then
        echo "option is off: $o"
        bad=1
    fi
done

if [ "$(cat include/config/kernel.release)" != "4.19.337" ]; then
    echo "wrong kernel version: $(cat include/config/kernel.release)"
    bad=1
fi

[ $bad = 0 ] && echo "all checks passed"
exit $bad
