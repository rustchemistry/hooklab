# SwapCounterHook

Counts swaps and liquidity changes per pool.

## How it works

Three mappings keyed by pool id, incremented in the after-callbacks.

**Permissions:** `AFTER_ADD_LIQUIDITY`, `AFTER_REMOVE_LIQUIDITY`, `AFTER_SWAP`

## Limits

- Counts calls, not volume.
- A zero-size removal (fee collection) counts as a removal.

## Try it

```
forge test --mc SwapCounterHookTest -vv
POOL_MANAGER=... forge script script/DeploySwapCounterHook.s.sol --rpc-url $RPC_URL --broadcast
```

Source: [`src/hooks/SwapCounterHook.sol`](../../src/hooks/SwapCounterHook.sol). Not audited, not deployed.
