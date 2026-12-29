# 🎟️ NFT Concert Ticketing & Resale Platform

A decentralized event ticketing system built with **Solidity** (`0.8.30`) and **Foundry**. This project allows users to purchase primary concert tickets as **ERC-721 NFTs** across different seating tiers, list and buy tickets on a built-in secondary resale market with automated fee distribution and pull-based seller withdrawals, and redeem tickets upon entry.

---

## 📋 Overview

The system consists of two smart contracts:
1. **`NFTtoken.sol`**: An ERC-721 URI Storage contract representing individual concert seats as unique NFTs.
2. **`NFTAPP.sol`**: The core marketplace and ticketing engine handling primary sales, secondary resales, pull-over-push fund withdrawals, ticket redemption (check-in), zone pricing, and emergency pause controls.

### Key Features
* **Tiered Seating Zones**: Supports three seating categories with configurable prices in Ether and enforced seat ranges:
  * **VIP**: Seats `1` – `20`
  * **Executive**: Seats `21` – `50`
  * **General**: Seats `51` – `maxSeat`
* **Primary Ticket Sales**: Mints an NFT for a specific seat number with dynamic metadata (e.g., `#35 Executive`) upon exact payment, locking in the ticket's `originalPrice` and crediting `ownerBalance`.
* **Built-in Secondary Marketplace (Pull-over-Push)**:
  * Ticket holders can toggle resale status (`setResellTicket`) for unredeemed tickets.
  * Resale price automatically applies a **5% markup** over the ticket's `originalPrice`.
  * Automated revenue split: **85%** is credited to the seller's withdrawable balance (`sellerBalance`), and **15%** is added to the platform owner's balance (`ownerBalance`).
  * Sellers withdraw their accumulated proceeds on demand via `withDrawEtherSellerUser()`, preventing smart contract wallets that reject direct ETH transfers from blocking secondary sales.
* **On-Chain Ticket Redemption**: Ticket owners can check in (`redeemTicket`), permanently marking the seat as redeemed and locking it from future resales.
* **Security & Emergency Controls**:
  * Built using **OpenZeppelin** `Ownable`, `ReentrancyGuard`, and `Pausable`.
  * Strictly follows the **Checks-Effects-Interactions (CEI)** and **Pull-over-Push** patterns across state-changing and fund-transferring functions.

---

## 🏗️ Smart Contract Architecture

### `NFTAPP.sol` Functions

| Function | Access | Description |
| :--- | :--- | :--- |
| `buyTicket(seatNumber_, zone_)` | Public (`payable`) | Purchases an available seat in the validated zone and mints the ticket NFT. |
| `setResellTicket(numberSeat_, isForSale)` | Ticket Owner | Lists or unlists an owned, unredeemed ticket on the secondary market. |
| `buyResellTicket(seatNumber_)` | Public (`payable`) | Purchases a listed resale ticket, transfers the NFT, and credits `sellerBalance` (85%) and `ownerBalance` (15%). |
| `withDrawEtherSellerUser()` | Seller (Public) | Allows secondary-market sellers to withdraw their accumulated ETH proceeds (`sellerBalance`). |
| `withDrawEther()` | `onlyOwner` | Withdraws the owner's accumulated ETH balance (`ownerBalance`) from primary sales and resale commissions. |
| `redeemTicket(seatNumber_)` | Ticket Owner | Marks the seat as checked in (`checkIn = true`). |
| `setPricePerZona(newPrice, zone)` | `onlyOwner` | Updates the primary ticket price for a specific seating zone. |
| `pause()` / `unpause()` | `onlyOwner` | Halts or resumes primary and secondary ticket purchases in case of an emergency. |
| `getZoneText(zone_)` | Public (`pure`) | Returns the human-readable string (`"General"`, `"Executive"`, or `"VIP"`). |

---

## 🛡️ Security Architecture: CEI & Pull-over-Push

To protect against reentrancy attacks, denial-of-service (DoS) on transfers, and inconsistent state transitions, `NFTAPP.sol` enforces **Checks-Effects-Interactions (CEI)**, **Pull-over-Push**, and OpenZeppelin's `nonReentrant` modifier:

1. **Checks**: Validates all preconditions first—including seat bounds (`1 <= seatNumber_ <= maxSeat`), zone-to-seat mapping (`_verifySeatZone`), ownership, ticket availability, redemption status, resale listing state, and exact Ether payment (`msg.value`).
2. **Effects**: Updates all internal contract state variables (`resell`, `checkIn`, `originalPrice`, `seatZone`, `ownerBalance`, and `sellerBalance`) **before** making any external contract calls or Ether transfers.
3. **Interactions**: Executes external calls last—such as setting token metadata (`nftToken.setTokenURI`), minting/transferring ERC-721 tokens (`safeMint`, `safeTransferFrom`), processing isolated ETH withdrawals (`withDrawEther` / `withDrawEtherSellerUser`), and emitting events.

---

## 🚀 Getting Started

### Prerequisites
* [Foundry](https://getfoundry.sh "Foundry Ethereum development toolkit") (`forge`, `cast`, `anvil`)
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

The project includes a modular unit test suite under `test/unit/` covering every contract function and edge case independently:

```text
test/
└── unit/
    ├── BuyTicketTest.t.sol               # Primary ticket purchases, zone validation, & pause checks
    ├── ResellTicketTest.t.sol            # Listing/unlisting tickets for secondary resale
    ├── BuyResellTicketTest.t.sol         # Secondary purchases, 5% markup, & 85/15 fee split
    ├── WithDrawEtherSellerUserTest.t.sol # Pull-based ETH withdrawals for sellers
    ├── WithDrawEtherTest.t.sol           # Owner balance withdrawals & access control
    ├── RedeemTicketTest.t.sol            # Ticket check-in validation & resale lock
    ├── SetPricePerZonaTest.t.sol         # Dynamic zone pricing updates
    └── GetZoneText.t.sol                 # Zone enum-to-string helper tests
```

Run all unit tests with verbose trace output:
```bash
forge test -vvv
```

Run a specific unit test suite (e.g., secondary resale purchases):
```bash
forge test --match-path test/unit/BuyResellTicketTest.t.sol -vvv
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

## 📄 License

This project is licensed under the **GNU General Public License v3.0 (GPL-3.0)**.