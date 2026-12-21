# hook-lab

Twelve small Uniswap v4 hooks, one idea each, with tests and deploy scripts.

They are meant for reading and experimenting. **Not audited. Not deployed. Don't put real money behind them.**

| Hook | What it does |
|---|---|
| [SwapCounterHook](docs/hooks/SwapCounterHook.md) | Counts swaps and liquidity changes per pool. |
| [SwapLimitHook](docs/hooks/SwapLimitHook.md) | Caps the size of a single swap. |
| [RouterGateHook](docs/hooks/RouterGateHook.md) | Only approved routers can swap. |
| [PausableHook](docs/hooks/PausableHook.md) | Lets the pool admin pause swaps and new liquidity. |
| [LaunchFeeHook](docs/hooks/LaunchFeeHook.md) | A high fee at launch that decays to the normal fee. |
| [DirectionalFeeHook](docs/hooks/DirectionalFeeHook.md) | A separate fee for each swap direction. |
| [VolatilityFeeHook](docs/hooks/VolatilityFeeHook.md) | A fee that rises when the price moves within a block. |
| [PriceBandHook](docs/hooks/PriceBandHook.md) | A per-block circuit breaker on price moves. |
| [LiquidityLockHook](docs/hooks/LiquidityLockHook.md) | Holds liquidity for a while after it is added, against just-in-time liquidity. |
| [TwapHook](docs/hooks/TwapHook.md) | A time-weighted average tick others can read. |
| [FeeCutHook](docs/hooks/FeeCutHook.md) | Sends a small cut of each swap to a treasury. |
| [PointsHook](docs/hooks/PointsHook.md) | Loyalty points for buying with currency0. |

## Run

```
forge install --no-git foundry-rs/forge-std@f3dae6e6ee381f25eb6a246f7da9b85c91a68219 \
  uniswap/v4-periphery@c6e4754dab11bd38c6f08ac51c3c868569e93d64
forge test
```

## Layout

```
src/base        BaseHook, PoolAdmin
src/hooks       the hooks
src/interfaces  errors, events, views
src/libraries   FeeMath, TickDistance, Observations
script          one deploy script per hook
test            unit, fuzz and invariant tests
docs            one page per hook, plus guides
```

## Docs

- [Architecture](docs/architecture.md)
- [Writing a hook](docs/writing-a-hook.md)
- [Testing](docs/testing.md)
- [Security notes](docs/security-notes.md)

MIT licensed.
