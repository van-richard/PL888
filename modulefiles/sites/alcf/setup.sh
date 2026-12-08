#!/bin/bash
# Source on Polaris: source /lus/eagle/projects/EnzymeSim/modulefiles/setup.sh
# PBS jobs must repeat this initialization after module reset.
module use /soft/modulefiles || return 1
module use /lus/eagle/projects/EnzymeSim/modulefiles/conda || return 1
module use /lus/eagle/projects/EnzymeSim/modulefiles/apps || return 1
