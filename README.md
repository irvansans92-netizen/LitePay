# LitePay

Stablecoin/zkLTC payment link app built for LitVM LiteForge testnet.

## What is this?

LitePay lets a merchant create a payment request (like an invoice link), and anyone can pay it directly on-chain. No account or wallet setup required for the payer beyond a standard EVM wallet.

Built for the LitVM Builders Program — filling the Payments category in the LitVM ecosystem.

## Network

| Parameter | Value |
|---|---|
| Network | LitVM LiteForge (Testnet) |
| Chain ID | 4441 |
| RPC URL | https://liteforge.rpc.caldera.xyz/http |
| Explorer | https://liteforge.explorer.caldera.xyz |

## Deployed Contract

- **PaymentLink**: `0x054427005DBF828cf893E485d43f20a2A9326791`
- [View on Explorer](https://liteforge.explorer.caldera.xyz/address/0x054427005DBF828cf893E485d43f20a2A9326791)

## Features (MVP)

- Merchant creates a payment request with an amount and description
- Anyone can pay the request in zkLTC
- Merchant can cancel a pending request
- Full on-chain payment status tracking (Pending / Paid / Cancelled)

## Tech Stack

- Solidity ^0.8.19
- Foundry (Forge, Cast, Anvil)

## Getting Started

```bash
forge install
forge build
forge test -vv
