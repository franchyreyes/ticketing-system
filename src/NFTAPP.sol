// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.30;

import "../lib/openzeppelin-contracts/contracts/utils/Strings.sol";
import "../src/NFTtoken.sol";
import {console} from "forge-std/console.sol";
import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";
import {ReentrancyGuard} from "../lib/openzeppelin-contracts/contracts/utils/ReentrancyGuard.sol";
import "../lib/openzeppelin-contracts/contracts/utils/Pausable.sol";

contract NFTAPP is Ownable, ReentrancyGuard, Pausable {
    // Variable
    NFTtoken nftToken;
    uint256 public maxSeat;
    uint256 public ownerBalance;
    enum Zone {
        General,
        Executive,
        VIP
    }
    mapping(Zone => uint256) public zonePrice;
    mapping(uint256 => ticketInfo) public tickets;
    mapping(address => uint256) public sellerBalance;

    struct ticketInfo {
        bool resell;
        bool checkIn;
        Zone seatZone;
        uint256 originalPrice;
    }

    // Error
    error InvalidSeatNumber();
    error IncorrectAmount();
    error NotAvailable();
    error TransferFail();
    error AvailableSeat();
    error IsNotTheOwner();
    error TicketAlreadyRedeemed();
    error SeatMustHaveOwner();
    error SeatNotForSale();
    error YouMustBeTheOwner();
    error IncorrectVIPSeatZone();
    error IncorrectExecutiveSeatZone();
    error IncorrectGeneralSeatZone();

    // Event
    event buyTicketEvent(address user, string ticketText);
    event setPricePerZoneEvent(Zone zone, uint256 newPrice);
    event buyResellTicketEvent(
        address seller,
        address user,
        uint256 seatNumber_,
        uint256 sellerProceeds,
        uint256 TotalResellPrice,
        uint256 ownerComission
    );
    event setResellTicketEvent(uint256 numberSeat_, bool isForSale);
    event redeemTicketEvent(address user, uint256 seatNumber_, bool isRedeem);

    constructor(
        address admin_,
        uint256 maxSeat_,
        NFTtoken NFTtoken_,
        uint256 priceGeneral_,
        uint256 priceExecutive_,
        uint256 priceVIP_
    ) Ownable(admin_) {
        nftToken = NFTtoken_;
        zonePrice[Zone.General] = priceGeneral_;
        zonePrice[Zone.Executive] = priceExecutive_;
        zonePrice[Zone.VIP] = priceVIP_;
        maxSeat = maxSeat_;
    }

    // External Function

    /// @notice Purchases a ticket for a specific seat and zone, minting the corresponding NFT to the buyer.
    /// @dev Follows the Checks-Effects-Interactions pattern. Validates seat availability, max seat limit, and payment before updating state and minting.
    /// @param seatNumber_ The unique seat number the buyer wants to purchase.
    /// @param zone_ The seating zone tier for the ticket (e.g., VIP, General).
    function buyTicket(uint256 seatNumber_, Zone zone_) external payable whenNotPaused nonReentrant {
        uint256 ticketPrice = zonePrice[zone_];
        uint256 userEther = msg.value;
        // CEI Patterns
        // 1 - Validation(Check)
        require(seatNumber_ > 0 && seatNumber_ <= maxSeat, InvalidSeatNumber());
        require(userEther == ticketPrice, IncorrectAmount());
        require(_isAvaliableSeat(seatNumber_), NotAvailable());
        _verifySeatZone(zone_, seatNumber_);

        // 2 - Effects
        tickets[seatNumber_].resell = false;
        tickets[seatNumber_].checkIn = false;
        tickets[seatNumber_].originalPrice = ticketPrice;
        tickets[seatNumber_].seatZone = zone_;
        ownerBalance = ownerBalance + userEther;

        string memory nameZone = getZoneText(zone_);

        string memory ticketText = string(abi.encodePacked("#", Strings.toString(seatNumber_), " ", nameZone));

        nftToken.setTokenURI(seatNumber_, ticketText);

        // 3 - Interactions
        nftToken.safeMint(msg.sender, seatNumber_);

        emit buyTicketEvent(msg.sender, ticketText);
    }

    /// @notice Withdraws the entire Ether balance of the contract to the owner's address.
    /// @dev Restricted to the contract owner and protected against reentrancy. Reverts if the low-level transfer fails.
    function withDrawEther() external onlyOwner nonReentrant {
        uint256 amount = ownerBalance;

        //CEI Pattern
        // 1 - Check
        require(amount > 0, IncorrectAmount());

        // 2 - Effect
        ownerBalance = 0;

        // 3 - Interaction
        (bool sucess,) = owner().call{value: amount}("");
        require(sucess, TransferFail());
    }

    /// @notice Withdraws the entire Ether balance of the contract to the seller's address.
    /// @dev Restricted to the contract owner and protected against reentrancy. Reverts if the low-level transfer fails.
    function withDrawEtherSellerUser() external nonReentrant {
        uint256 amount = sellerBalance[msg.sender];

        //CEI Pattern
        // 1 - Check
        require(amount > 0, IncorrectAmount());

        // 2 - Effect
        sellerBalance[msg.sender] = 0;

        // 3 - Interaction
        (bool sucess,) = msg.sender.call{value: amount}("");
        require(sucess, TransferFail());
    }

    /// @notice Converts a Zone enum value into its human-readable text label.
    /// @dev Returns "General", "Executive", or "VIP" based on the provided enum value.
    /// @param zone_ The seating zone enum value to convert.
    /// @return The string representation of the seating zone.
    function getZoneText(Zone zone_) public pure returns (string memory) {
        return (zone_ == Zone.General) ? "General" : (zone_ == Zone.Executive) ? "Executive" : "VIP";
    }

    /// @notice Enables or disables the resale status of a ticket for a specific seat.
    /// @dev Verifies that the seat is already sold/owned and that the caller is the current NFT owner before updating state.
    /// @param numberSeat_ The unique seat number of the ticket to list or unlist for resale.
    /// @param isForSale True to list the ticket for resale, false to remove it from resale
    function setResellTicket(uint256 numberSeat_, bool isForSale) external {
        require(!_isAvaliableSeat(numberSeat_), AvailableSeat());
        require(msg.sender == nftToken.getOwnerOf(numberSeat_), IsNotTheOwner());

        tickets[numberSeat_].resell = isForSale;
        emit setResellTicketEvent(numberSeat_, isForSale);
    }

    /// @notice Sets a new ticket price for a specific seating zone.
    /// @dev Restricted to the contract owner. Updates the zonePrice mapping and emits setPricePerZoneEvent.
    /// @param newPrice The new ticket price in wei for the specified zone.
    /// @param zone The seating zone enum value whose price is being updated.
    function setPricePerZona(uint256 newPrice, Zone zone) external onlyOwner {
        zonePrice[zone] = newPrice;
        emit setPricePerZoneEvent(zone, newPrice);
    }

    /// @notice Purchases an unredeemed resale ticket, transferring the NFT to the buyer and splitting the payment between the seller and the contract.
    /// @dev Calculates a 5% markup over the base zone price for the total resale price, retains a 15% commission in the contract, and forwards the remaining proceeds to the seller.
    /// Follows the Checks-Effects-Interactions pattern.
    /// @param seatNumber_ The unique seat number of the ticket being purchased on resale.
    function buyResellTicket(uint256 seatNumber_) external payable whenNotPaused nonReentrant {
        require(seatNumber_ > 0 && seatNumber_ <= maxSeat, InvalidSeatNumber());
        require(!tickets[seatNumber_].checkIn, TicketAlreadyRedeemed());
        require(!_isAvaliableSeat(seatNumber_), SeatMustHaveOwner());
        require(tickets[seatNumber_].resell, SeatNotForSale());

        uint256 resellFeePercetage = 5;
        uint256 ownerFeePercetage = 15;
        uint256 ticketPrice = tickets[seatNumber_].originalPrice;

        // 1. Resell price: base price + 5% markup
        uint256 comissionForResell = _calculatePercentage(ticketPrice, resellFeePercetage);
        uint256 TotalResellPrice = comissionForResell + ticketPrice;

        // CEI PATTERN
        require(msg.value == TotalResellPrice, IncorrectAmount());

        // 2. 15% commission for the contract owner and remaining funds for the seller
        uint256 ownerComission = _calculatePercentage(TotalResellPrice, ownerFeePercetage);
        uint256 sellerProceeds = TotalResellPrice - ownerComission;

        // 3. Effects: disable resell status before external interactions
        tickets[seatNumber_].resell = false;
        ownerBalance = ownerBalance + ownerComission;
        address seller = nftToken.getOwnerOf(seatNumber_);
        sellerBalance[seller] = sellerBalance[seller] + sellerProceeds;

        // 4. Interactions: transfer NFT and pay the seller
        // (The 15% ownerCommission remains automatically in this contract's balance)
        nftToken.safeTransferFrom(seller, msg.sender, seatNumber_);

        /**
         * (bool success,) = seller.call{value: sellerProceeds}("");
         *require(success, TransferFail());
         */

        emit buyResellTicketEvent(seller, msg.sender, seatNumber_, sellerProceeds, TotalResellPrice, ownerComission);
    }

    /// @notice Redeems a ticket by marking the specified seat as checked in.
    /// @dev Verifies that the seat is already sold/owned and that the caller is the current NFT owner
    /// before updating state.
    /// @param seatNumber_ The unique number of the seat being redeemed.
    function redeemTicket(uint256 seatNumber_) external {
        require(!_isAvaliableSeat(seatNumber_), SeatMustHaveOwner());
        require(nftToken.getOwnerOf(seatNumber_) == msg.sender, YouMustBeTheOwner());
        require(!tickets[seatNumber_].checkIn, TicketAlreadyRedeemed());
        tickets[seatNumber_].checkIn = true;

        emit redeemTicketEvent(msg.sender, seatNumber_, true);
    }

    // ---------------------------------------------------------
    // CONTROL FUNCTIONS (Only the owner can pause/unpause)
    // ---------------------------------------------------------

    // Halts critical operations in case of emergency or maintenance
    function pause() external onlyOwner {
        _pause();
    }

    // Resumes normal contract operations
    function unpause() external onlyOwner {
        _unpause();
    }

    // Internal Function

    /// @notice Checks whether a specific seat is still available for primary purchase.
    /// @dev Queries the NFT contract and returns true if the token has no owner (address(0)).
    /// @param tokenID The unique seat number (token ID) to check.
    /// @return True if the seat has not been minted/owned yet, false otherwise.
    function _isAvaliableSeat(uint256 tokenID) internal view returns (bool) {
        return nftToken.getOwnerOf(tokenID) == address(0);
    }

    /// @notice Calculates a percentage of a given amount.
    /// @dev Multiplies amount_ by percentage_ and divides by 100 using integer division.
    /// @param amount_ The base value to calculate the percentage from.
    /// @param percentage_ The percentage rate to apply (e.g., 5 for 5%, 15 for 15%).
    /// @return The calculated percentage amount.
    function _calculatePercentage(uint256 amount_, uint256 percentage_) internal pure returns (uint256) {
        return (amount_ * percentage_) / 100;
    }

    function _verifySeatZone(Zone zone_, uint256 numberSeat_) internal pure {
        if ((zone_ == Zone.VIP) && (numberSeat_ > 20)) {
            revert IncorrectVIPSeatZone();
        } else if ((zone_ == Zone.Executive) && (numberSeat_ > 50 || numberSeat_ <= 20)) {
            revert IncorrectExecutiveSeatZone();
        } else if ((zone_ == Zone.General) && (numberSeat_ <= 50)) {
            revert IncorrectGeneralSeatZone();
        }
    }
}
