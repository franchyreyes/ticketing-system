// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

interface INFTAPP {
    // Enum
    enum Zone {
        General,
        Executive,
        VIP
    }

    // Struct
    struct ticketInfo {
        bool resell;
        bool checkIn;
        Zone seatZone;
        uint256 originalPrice;
        address originalOwner;
        address addToResaleUser;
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
    error ShoundChangeStatusResellTicket();

    // Event
    event buyTicketEvent(address indexed user, string ticketText);
    event setPricePerZoneEvent(Zone zone, uint256 newPrice);
    event buyResellTicketEvent(
        address indexed seller,
        address indexed user,
        uint256 indexed seatNumber,
        uint256 sellerProceeds,
        uint256 TotalResellPrice,
        uint256 ownerComission
    );
    event setResellTicketEvent(uint256 indexed numberSeat, bool isForSale);
    event redeemTicketEvent(address indexed user, uint256 indexed seatNumber, bool isRedeem);

    // Functions
    function buyTicket(uint256 seatNumber_, Zone zone_) external payable;
    function withDrawEther() external;
    function withDrawEtherSellerUser() external;
    function getZoneText(Zone zone_) external pure returns (string memory);
    function setResellTicket(uint256 numberSeat_, bool isForSale) external;
    function setPricePerZona(uint256 newPrice, Zone zone) external;
    function buyResellTicket(uint256 seatNumber_) external payable;
    function redeemTicket(uint256 seatNumber_) external;
}
