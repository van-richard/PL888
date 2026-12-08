#!/bin/bash
# Source to expose PETE modules in interactive shells and clean Slurm batches.
# This helper only initializes Lmod/module paths; it does not activate Conda.
_pl888_share_pete() {
    local root restore_nounset=0 rc=0
    root="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd -P)" || return
    if ! type module &>/dev/null; then
        if [[ ! -r /etc/profile.d/z00_lmod.sh ]]; then
            printf 'PETE Lmod initialization is missing: /etc/profile.d/z00_lmod.sh\n' >&2
            return 1
        fi
        case $- in *u*) restore_nounset=1; set +u ;; esac
        # shellcheck disable=SC1091
        source /etc/profile.d/z00_lmod.sh || rc=$?
        if [[ "$restore_nounset" == 1 ]]; then set -u; fi
        [[ "$rc" == 0 ]] || return "$rc"
    fi
    module use "$root/sites/pete/conda" || return
    module use "$root/sites/pete/apps"
}
if _pl888_share_pete; then
    unset -f _pl888_share_pete
else
    unset -f _pl888_share_pete
    if [[ "${BASH_SOURCE[0]}" == "$0" ]]; then
        exit 1
    fi
    return 1
fi
