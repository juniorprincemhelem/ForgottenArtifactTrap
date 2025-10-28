# ⚔️ Forgotten Artifact Trap

This repository contains the source code for the **Forgotten Artifact Trap**, a custom smart contract monitor built for the Drosera Network.

## 🎯 Trap Objective

The primary goal of this trap is to detect sophisticated governance or hostile takeover maneuvers, often associated with **rug-pulls** or malicious **token re-branding**.

It monitors a target ERC-20 token for the simultaneous occurrence of two distinct, critical events in quick succession (or within the same block):

1.  **Identity Change:** The token's name (`name()`) or symbol (`symbol()`) is changed.
2.  **Ownership Change:** The token's administrative owner (`owner()`) is transferred to a new, previously unassociated address.

This coordinated action signals a high-confidence attack where malicious actors attempt to rename a dying project while shifting control to a new wallet, making it nearly impossible for standard systems to track the asset's identity.

## ⚙️ Key Configuration Details

| Parameter | Value | Purpose |
| :--- | :--- | :--- |
| **WATCHED\_TOKEN** | `0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48` | Target Token (USDC used for testing) |
| **ETH\_INFLOW\_THRESHOLD** | `10 * 1e18` (10 ETH) | Demonstrates a financial "pump" before the re-branding occurs. |
| **Response Trigger** | `shouldRespond()` | Triggers only when both **identity** AND **ownership** change. |

## Contract Addresses

| Component | Network | Address |
| :--- | :--- | :--- |
| **Responder Contract** | Hoodi Sepolia | `0x3000caFbC63E5327a7C68dB16F097cf0c185010d` |
| **Live Trap Deployment** | Hoodi Sepolia | `0xbbEa860445FaF11d2987221d586A99da3702e7CC` |
