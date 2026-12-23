# 🎟️ NFT Concert Ticketing & Resale Platform

A decentralized event ticketing system built with **Solidity** and **Foundry**. This project allows users to purchase primary concert tickets as **ERC-721 NFTs** across different seating tiers, list and buy tickets on a built-in secondary resale market with automated fee distribution, and redeem tickets upon entry.

---

## 📋 Overview

The system consists of two smart contracts:
1. **`NFTtoken.sol`**: An ERC-721 URI Storage contract representing individual concert seats as unique NFTs.
2. **`NFTAPP.sol`**: The core marketplace and ticketing engine handling primary sales, secondary resales, ticket redemption (check-in), zone pricing, and emergency pause controls.

### Key Features
* **Tiered Seating Zones**: Supports three seating categories (`General`, `Executive`, and `VIP`) with configurable prices in Ether.
* **Primary Ticket Sales**: Mints an NFT for a specific seat number with dynamic metadata (e.g., `#35 VIP`) upon payment.
* **Built-in Secondary Marketplace**:
  * Ticket holders can toggle resale status (`setResellTicket`) for unredeemed tickets.
  * Resale price automatically applies a **5% markup** over the current base zone price.
  * Automated revenue split: **85%** goes directly to the seller, and **15%** stays in the contract as a platform commission.
* **On-Chain Ticket Redemption**: Ticket owners can check in (`redeemTicket`), permanently marking the seat as redeemed and locking it from future resales.
* **Security & Emergency Controls**:
  * Built using **OpenZeppelin** `Ownable`, `ReentrancyGuard`, and `Pausable`.
  * Strictly follows the **Checks-Effects-Interactions (CEI)** pattern across state-changing functions.

---

## 🏗️ Smart Contract Architecture

### `NFTAPP.sol` Functions

| Function | Access | Description |
| :--- | :--- | :--- |
| `buyTicket(seatNumber_, zone_)` | Public (`payable`) | Purchases an available seat in the chosen zone and mints the ticket NFT. |
| `setResellTicket(numberSeat_, isForSale)` | Ticket Owner | Lists or unlists an owned ticket on the secondary market. |
| `buyResellTicket(seatNumber_)` | Public (`payable`) | Purchases a listed resale ticket, transfers the NFT, and splits funds between seller and contract. |
| `redeemTicket(seatNumber_)` | Ticket Owner | Marks the seat as checked in (`checkIn[seatNumber_] = true`). |
| `setPricePerZona(newPrice, zone)` | `onlyOwner` | Updates the ticket price for a specific seating zone. |
| `withDrawEther()` | `onlyOwner` | Withdraws the accumulated Ether balance from primary sales and resale commissions. |
| `pause()` / `unpause()` | `onlyOwner` | Halts or resumes primary and secondary ticket purchases in case of an emergency. |
| `getZoneText(zone_)` | Public (`pure`) | Returns the human-readable string (`"General"`, `"Executive"`, or `"VIP"`). |

---

## 🛡️ Security Architecture & CEI Pattern

To protect against reentrancy attacks and inconsistent state transitions, `NFTAPP.sol` enforces the **Checks-Effects-Interactions (CEI)** pattern alongside OpenZeppelin's `nonReentrant` modifier:

1. **Checks**: Validates all preconditions first—including seat bounds (`seatNumber_ <= maxSeat`), ownership, ticket availability, redemption status, resale listing state, and exact Ether payment (`msg.value`).
2. **Effects**: Updates all internal contract state variables (`resell`, `checkIn`, `seatZone`) **before** making any external contract calls or Ether transfers.
3. **Interactions**: Executes external calls last—such as setting token metadata (`nftToken.setTokenURI`), minting/transferring ERC-721 tokens (`safeMint`, `safeTransferFrom`), forwarding resale proceeds to sellers (`seller.call{value: ...}`), and emitting events.

---

## 🚀 Getting Started

### Prerequisites
* [Foundry](https://getfoundry.sh) (`forge`, `cast`, `anvil`)
* Git

### Installation

1. **Clone the repository:**
   ```bash
   git clone <your-repository-url>
   cd <your-project-folder>
   ```

2. **Install dependencies (OpenZeppelin & Forge Std):**
   ```bash
   forge install OpenZeppelin/openzeppelin-contracts
   forge install foundry-rs/forge-std
   ```

3. **Compile the contracts:**
   ```bash
   forge build
   ```

---

## 🧪 Testing

The project includes a comprehensive Foundry test suite covering primary purchases, resale fee calculations, ticket redemptions, pause/unpause mechanics, access control, and edge-case reverts.

Run all tests with verbose trace output:
```bash
forge test -vvv
```

Run a specific test file:
```bash
forge test --match-contract NFTAPPTest -vvv
```

Check test coverage:
```bash
forge coverage
```

---

## 📚 Documentation

NatSpec comments are included across `NFTAPP.sol`. You can generate and preview the Markdown documentation locally using Foundry:

```bash
# Generate static Markdown docs in /docs
forge doc

# Serve docs locally on http://localhost:4000
forge doc --serve --port 4000
```

---

## ⚠️ Security Notes & Future Improvements

* **Access Control on `NFTtoken.sol`**: Ensure `safeMint` and `setTokenURI` in `NFTtoken.sol` are restricted (e.g., via `onlyOwner` or a `MINTER_ROLE`) before deploying to a live network so only `NFTAPP` can mint tickets.
* **Pull-over-Push Payments**: Consider migrating seller payouts in `buyResellTicket` to a withdrawal pattern (`pendingWithdrawals`) so smart contract wallets that reject direct ETH transfers cannot block secondary sales.


---

## 📄 License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.