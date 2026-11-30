#!/bin/sh
# Builds only the waydroid package (patches applied to upstream first, as
# run-waydroid-only.sh does). Log: ~/sailfish/hadk/waydroid-pkg.log.
L=~/sailfish/hadk/waydroid-pkg.log
: > $L
sdk(){ echo "=== $(date +%T) $*" >> $L
  ~/sailfish/sfossdk "cd \$ANDROID_ROOT && $*" >> $L 2>&1 || { echo "=== FAILED: $*" >> $L; exit 1; }; }
sdk "git -C hybris/mw/waydroid/upstream checkout -q -f 1.6.3 && git -C hybris/mw/waydroid/upstream clean -fdxq"
sdk "cd hybris/mw/waydroid && for p in \$(sed -n 's/^Patch[0-9]*:[[:space:]]*//p' rpm/waydroid.spec); do echo applying \$p; git -C upstream apply ../rpm/\$p || exit 1; done"
sdk "yes yes | rpm/dhd/helpers/build_packages.sh -o -N --mw=waydroid --spec=rpm/waydroid.spec"
sdk "git -C hybris/mw/waydroid/upstream checkout -q -f 1.6.3 && git -C hybris/mw/waydroid/upstream clean -fdxq"
echo "=== all done" >> $L
