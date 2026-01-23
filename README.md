# Intent Router Core

A production-safe, intent-based transaction routing contract for the Stacks network.

## Overview

Intent Router Core enables secure, decentralized transaction routing with:
- **Intent Creation**: Lock STX funds with specified conditions
- **Flexible Execution**: Allow any executor to complete intents within fee constraints
- **Owner Control**: Cancel intents and reclaim funds before execution
- **Expiry Protection**: Automatic expiration to prevent stale intents

## Features

- ✅ Secure fund locking mechanism
- ✅ Configurable max fees for executors
- ✅ Time-based expiry constraints
- ✅ Owner-controlled cancellation
- ✅ Reuse prevention with execution flags

## Contract Functions

| Function | Purpose |
|----------|---------|
| `create-intent` | Create a new intent with recipient, amount, and constraints |
| `execute-intent` | Execute an intent and transfer funds to recipient |
| `cancel-intent` | Owner cancels intent and reclaims funds |
| `get-intent` | Query intent details |
| `intent-count` | Get total number of intents created |

## Error Codes

- `u100` - Intent not found
- `u101` - Not authorized (owner only)
- `u102` - Intent expired
- `u103` - Intent already executed
- `u104` - Fee exceeds maximum
- `u105` - Invalid amount

## Network

Stacks Blockchain

---

For contract details, see `contracts/intent-router-core.clar`
