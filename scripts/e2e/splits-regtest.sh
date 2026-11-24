# The regtest chain the splits lanes run on. Sourced, after `root` is set.
#
# The wallet builds no Orchard transaction before NU6.3, so the lanes use the
# Ironwood stack in scripts/ironwood-regtest, which activates NU6.3 at
# IRONWOOD_ACTIVATION_HEIGHT. Its faucet only funds before activation, so a
# lane funds every wallet first, with one confirmation, and then activates:
# the funds are not spendable until the activation blocks are mined, so every
# send a lane makes is built after NU6.3.
#
#   splits_fund <unified-address> <zec>   before splits_activate only
#   splits_activate                       mines to activation once; idempotent
#   splits_mine <n>
#   SPLITS_LWD_URL                        the stack's lightwalletd
#   SPLITS_CHAIN_DEFINES                  what every app build on it needs
#
# Needs scripts/ironwood-regtest/up.sh already run.

. "$root/scripts/ironwood-regtest/lib.sh"

SPLITS_LWD_PORT="$LIGHTWALLETD_PORT"
SPLITS_LWD_URL="http://$LIGHTWALLETD_HOST:$LIGHTWALLETD_PORT"
SPLITS_CHAIN_DEFINES=(
  --dart-define=ZCASH_REGTEST_IRONWOOD_ACTIVATION_HEIGHT="$IRONWOOD_ACTIVATION_HEIGHT"
)

splits_fund() {
  "$root/scripts/ironwood-regtest/fund-orchard.sh" "$1" "$2" 1 >/dev/null
}

splits_activate() {
  if [ "$(current_height)" -lt "$IRONWOOD_ACTIVATION_HEIGHT" ]; then
    "$root/scripts/ironwood-regtest/activate-ironwood.sh" >/dev/null
  fi
}

splits_mine() {
  "$root/scripts/ironwood-regtest/mine.sh" "$1" >/dev/null
}
