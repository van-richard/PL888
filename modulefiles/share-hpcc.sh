#!/bin/bash
# Source this file in ~/.bashrc to expose PL888's shared HPCC modules.
# It adds module paths only: it does not activate Conda or change GPU visibility.
_pl888_share_hpcc() {
    local root restore_nounset=0 rc=0
    root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || return
    if ! type module &>/dev/null; then
        if [[ ! -r /opt/ohpc/admin/lmod/lmod/init/bash ]]; then
            printf 'HPCC Lmod initialization is missing: /opt/ohpc/admin/lmod/lmod/init/bash\n' >&2
            return 1
        fi
        # Site initialization predates strict-shell use; restore the caller's flags.
        case $- in *u*) restore_nounset=1; set +u ;; esac
        # The site profile intentionally skips initialization under Slurm.
        export MODULEPATH="${MODULEPATH:-/opt/ohpc/pub/modulefiles}"
        source /opt/ohpc/admin/lmod/lmod/init/bash || rc=$?
        if [[ "$restore_nounset" == 1 ]]; then set -u; fi
        [[ "$rc" == 0 ]] || return "$rc"
    fi
    module use "$root/sites/hpcc/conda" || return
    module use "$root/sites/hpcc/apps"
}
if _pl888_share_hpcc; then
    unset -f _pl888_share_hpcc
else
    unset -f _pl888_share_hpcc
    return 1 2>/dev/null || exit 1
fi
