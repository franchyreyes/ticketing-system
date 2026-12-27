// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "forge-std/Test.sol";
import "../src/NFTtoken.sol";
import "../src/NFTAPP.sol";
import "../test/mocks/RejectEther.sol";

contract NFTAPPTest is Test {
    NFTtoken nftToken;
    NFTAPP nftApp;
    uint256 priceGeneral = 0.5 ether;
    uint256 priceExecutive = 1 ether;
    uint256 priceVIP = 2 ether;
    uint256 maxSeat = 100;
    string name = "Concierto";
    string symbol = "CTO";
    address admin = vm.addr(1);
    address randomUser = vm.addr(2);
    address sellerUser = vm.addr(3);
    address newUser = vm.addr(4);

    function setUp() public {
        nftToken = new NFTtoken(name, symbol);
        nftApp = new NFTAPP(admin, maxSeat, nftToken, priceGeneral, priceExecutive, priceVIP);

        nftToken.transferOwnership(address(nftApp));
    }

    function testNFTSuccessDeployed() external view {
        assert(address(nftToken) != address(0));
        assert(address(nftApp) != address(0));
    }

    function testCanChangePricePerZone() public {
        vm.startPrank(admin);
        uint256 beforeGeneralPrice = nftApp.zonePrice(NFTAPP.Zone.General);
        uint256 price = 1 ether;

        nftApp.setPricePerZona(price, NFTAPP.Zone.General);
        uint256 AfterGeneralPrice = nftApp.zonePrice(NFTAPP.Zone.General);
        assert(AfterGeneralPrice == price);
        assert(beforeGeneralPrice != AfterGeneralPrice);
        vm.stopPrank();
    }

    function testCanNotChangePricePerZoneWithoutPermision_setPricePerZona() public {
        uint256 price = 1 ether;
        vm.expectRevert();
        nftApp.setPricePerZona(price, NFTAPP.Zone.General);
    }

    function testGetVIPZoneText_getZoneText() public view {
        string memory zone = nftApp.getZoneText(NFTAPP.Zone.VIP);
        assertEq(zone, "VIP");
    }

    function testGetGeneralZoneText_getZoneText() public view {
        string memory zone = nftApp.getZoneText(NFTAPP.Zone.General);
        assertEq(zone, "General");
    }

    function testGetExecutiveZoneText_getZoneText() public view {
        string memory zone = nftApp.getZoneText(NFTAPP.Zone.Executive);
        assertEq(zone, "Executive");
    }

    function testCanNotBuyTicketNotEnoughtEther_buyTicket() public {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 0.01 ether);

        vm.expectRevert(NFTAPP.IncorrectAmount.selector);
        nftApp.buyTicket(35, NFTAPP.Zone.VIP);

        vm.stopPrank();
    }

    function testCan_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 2 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();
    }

    function testCanBuyExecutiveZone_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 1 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 25;
        NFTAPP.Zone zone = NFTAPP.Zone.Executive;

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 99 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();
    }

    function testCanBuyGeneralZone_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 0.5 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 70;
        NFTAPP.Zone zone = NFTAPP.Zone.General;

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 99.5 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();
    }

    function testCanNotBuyExecutiveZoneWithIncorrectSeat_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 1 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 70;
        NFTAPP.Zone zone = NFTAPP.Zone.Executive;

        vm.expectRevert(NFTAPP.IncorrectExecutiveSeatZone.selector);
        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        vm.stopPrank();
    }

    function testCanNotBuyVIPZoneWithIncorrectSeat_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 2 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 70;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.expectRevert(NFTAPP.IncorrectVIPSeatZone.selector);
        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        vm.stopPrank();
    }

    function testCanNotBuyGeneralZoneWithIncorrectSeat_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 0.5 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 5;
        NFTAPP.Zone zone = NFTAPP.Zone.General;

        vm.expectRevert(NFTAPP.IncorrectGeneralSeatZone.selector);
        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        vm.stopPrank();
    }

    function testBuyTicketWithNonExistentZone_BuyTicket() public {
        uint256 numberSeat = 10;
        uint256 amount_ = priceVIP;
        uint8 invalidZone = 3; // Solo existen 0 (General), 1 (Executive) y 2 (VIP)

        vm.prank(randomUser);
        vm.deal(randomUser, 100 ether);
        // Le indicamos a Foundry que la siguiente llamada DEBE fallar
        vm.expectRevert();

        // Codificamos la firma exacta de tu función usando uint8 en lugar del enum
        (bool success,) = address(nftApp).call{value: amount_}(
            abi.encodeWithSignature("buyTicket(uint256,uint8)", numberSeat, invalidZone)
        );
    }

    function testCanNotExceedMaxSeat_buyTicket() public {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat_ = 350;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.expectRevert(NFTAPP.InvalidSeatNumber.selector);
        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);
        vm.stopPrank();
    }

    function testCanNotBuyTwoTimeSameTicket_buyTicket() public {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat_ = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);

        vm.expectRevert(NFTAPP.NotAvailable.selector);
        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);

        vm.stopPrank();
    }

    function testCan_WithDrawEther() public {
        // 1 - Buy a ticket
        vm.startPrank(randomUser);
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat_ = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, 2 ether);
        vm.stopPrank();

        // 2 - withDraw Ether
        vm.startPrank(admin);
        uint256 beforeContractBalance = address(nftApp).balance;
        nftApp.withDrawEther();
        uint256 afterContractBalance = address(nftApp).balance;

        assertEq(beforeContractBalance, 2 ether);
        assertEq(afterContractBalance, 0);
        assertEq(admin.balance, 2 ether);
        vm.stopPrank();
    }

    function testCanNotChangeWithoutBuyingFirst_resellTicket() public {
        uint256 numberSeat_ = 35;
        bool isForSale = true;
        vm.expectRevert();
        nftApp.setResellTicket(numberSeat_, isForSale);
    }

    function testCanNotChangeWithNotOwner_resellTicket() public {
        // 1 - Buy a Ticket

        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat_ = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();

        vm.expectRevert(NFTAPP.IsNotTheOwner.selector);
        nftApp.setResellTicket(numberSeat_, true);
    }

    function testCanChange_resellTicket() public {
        // 1 - Buy a Ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat_ = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2 - Set to true for the resale process.
        bool isForSale = true;

        (bool beforeSetResellTicket,,,) = nftApp.tickets(numberSeat_);
        nftApp.setResellTicket(numberSeat_, isForSale);
        (bool AfterSetResellTicket,,,) = nftApp.tickets(numberSeat_);

        assert(beforeSetResellTicket != AfterSetResellTicket);
        assert(AfterSetResellTicket == isForSale);

        vm.stopPrank();
    }

    function testSeatShouldHaveOwner_buyResellTicket() public {
        vm.expectRevert(NFTAPP.SeatMustHaveOwner.selector);
        nftApp.buyResellTicket(35);
    }

    function testCanNotBuyWithMaxExceedSeat_buyResellTicket() public {
        vm.expectRevert(NFTAPP.InvalidSeatNumber.selector);
        nftApp.buyResellTicket(350);
    }

    function testSeatNotForSale_buyResellTicket() public {
        // 1 - Buy a Ticket

        vm.startPrank(randomUser);

        uint256 numberSeat = 18;
        uint256 amount_ = 2 ether;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2 - Buy a re-sale Ticket
        vm.expectRevert(NFTAPP.SeatNotForSale.selector);
        nftApp.buyResellTicket(numberSeat);
        vm.stopPrank();
    }

    function testNotEnoughEther_buyResellTicket() public {
        // 1 - Buy a Ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat = 15;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(randomUser, 2 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        // 2- Set to true for the resale process.
        nftApp.setResellTicket(numberSeat, true);

        // 3 - Buy a resell Ticket
        vm.expectRevert(NFTAPP.IncorrectAmount.selector);
        nftApp.buyResellTicket(numberSeat);
        vm.stopPrank();
    }

    function testCan_buyResellTicket() public {
        // 1 - Buy a Ticket
        vm.startPrank(sellerUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat = 15;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(sellerUser, 98 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);
        // 2- Set to true for the resale process.
        nftApp.setResellTicket(numberSeat, true);

        // 3 - Approve for the transfer of seat ownership.
        nftToken.approve(address(nftApp), numberSeat);
        vm.stopPrank();

        vm.startPrank(randomUser);
        vm.deal(randomUser, 10 ether);
        uint256 resellPrice = 2.1 ether;
        address firstSellerOwner = nftToken.getOwnerOf(numberSeat);

        // 4 - Buy a re-sale Ticket
        nftApp.buyResellTicket{value: resellPrice}(numberSeat);
        vm.stopPrank();

        // 5 - Assertions (Verificaciones)
        assertEq(nftToken.getOwnerOf(numberSeat), randomUser);
        (bool resell,,,) = nftApp.tickets(numberSeat);
        assertFalse(resell);
        assertEq(sellerUser.balance, 96 ether);
        assert(nftApp.ownerBalance() == 2.315 ether);
        assert(address(nftApp).balance == 4.1 ether);
        assert(nftApp.sellerBalance(firstSellerOwner) == 1.785 ether);
    }

    function testCanNotResellWithCheckingAlready_buyResellTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2- Set to true for the Redeem Ticket process.
        //bool beforeRedeemTicket = nftApp.checkIn(seatNumber_);
        (, bool beforeRedeemTicket,,) = nftApp.tickets(seatNumber_);
        nftApp.redeemTicket(seatNumber_);
        (, bool AfterRedeemTicket,,) = nftApp.tickets(seatNumber_);
        //bool AfterRedeemTicket = nftApp.checkIn(seatNumber_);

        assert(beforeRedeemTicket != AfterRedeemTicket);
        assertTrue(AfterRedeemTicket);

        // 3 -  Buy a Re-sale Ticket
        uint256 resellPrice = 2.1 ether;

        vm.expectRevert(NFTAPP.TicketAlreadyRedeemed.selector);
        nftApp.buyResellTicket{value: resellPrice}(seatNumber_);

        vm.stopPrank();
    }

    function testCanRedeemTicket_redeemTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2- Redeem ticket
        //bool beforeRedeemTicket = nftApp.checkIn(seatNumber_);
        (, bool beforeRedeemTicket,,) = nftApp.tickets(seatNumber_);
        nftApp.redeemTicket(seatNumber_);
        (, bool AfterRedeemTicket,,) = nftApp.tickets(seatNumber_);
        //bool AfterRedeemTicket = nftApp.checkIn(seatNumber_);

        // 3 - Assertions
        assert(beforeRedeemTicket != AfterRedeemTicket);
        assertTrue(AfterRedeemTicket);
        vm.stopPrank();
    }

    function testCanNotRedeemSameTicket_redeemTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2- Redeem ticket
        nftApp.redeemTicket(seatNumber_);

        vm.expectRevert(NFTAPP.TicketAlreadyRedeemed.selector);
        nftApp.redeemTicket(seatNumber_);
        vm.stopPrank();
    }

    function testCanNotRedeemTicketWithNewUser_redeemTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();

        // 2 - Redeem Ticket
        vm.startPrank(newUser);
        vm.expectRevert();
        nftApp.redeemTicket(seatNumber_);

        vm.stopPrank();
    }

    function testSeatShouldHaveOwner_redeemTicket() public {
        vm.expectRevert(NFTAPP.SeatMustHaveOwner.selector);
        nftApp.redeemTicket(35);
    }

    function testRevertWhenWithdrawFailsZeroEtherInContract_withDrawEther() public {
        vm.deal(address(nftApp), 1 ether);
        RejectEther badOwner = new RejectEther();

        // 1. Check who the current owner is and prank with that account
        address currentOwner = nftApp.owner();
        vm.prank(currentOwner);
        nftApp.transferOwnership(address(badOwner));

        // 2. Now badOwner is the owner and can call withDrawEther()
        vm.prank(address(badOwner));
        vm.expectRevert(NFTAPP.IncorrectAmount.selector);
        nftApp.withDrawEther();
    }

    function testRevertWhenWithdrawFails_withDrawEther() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 0.5 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 70;
        NFTAPP.Zone zone = NFTAPP.Zone.General;

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 99.5 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();

        RejectEther badOwner = new RejectEther();

        // 1. Check who the current owner is and prank with that account
        address currentOwner = nftApp.owner();

        vm.prank(currentOwner);
        nftApp.transferOwnership(address(badOwner));

        // 2. Now badOwner is the owner and can call withDrawEther()
        vm.prank(address(badOwner));
        vm.expectRevert(NFTAPP.TransferFail.selector);
        nftApp.withDrawEther();
    }

    function testRevertWhenWithdrawFailsNotOwner_withDrawEther() public {
        RejectEther badOwner = new RejectEther();

        //1 Now badOwner is the owner and can call withDrawEther()
        vm.prank(address(badOwner));
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, address(badOwner)));
        nftApp.withDrawEther();
    }

    function testShouldFailWhenIsPause_buyTicket() public {
        vm.startPrank(admin);
        nftApp.pause();

        vm.deal(admin, 100 ether);
        uint256 numberSeat_ = 35;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;
        vm.expectRevert(Pausable.EnforcedPause.selector);
        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);
        vm.stopPrank();
    }

    function testShouldFailWhenIsPause_buyResellTicket() public {
        vm.startPrank(admin);
        nftApp.pause();

        vm.deal(admin, 100 ether);
        uint256 numberSeat_ = 35;
        vm.expectRevert(Pausable.EnforcedPause.selector);
        nftApp.buyResellTicket{value: 2 ether}(numberSeat_);
        vm.stopPrank();
    }

    function testCanBuyTicketAfterUnpause_BuyTicket() public {
        vm.startPrank(admin);
        nftApp.pause();
        nftApp.unpause();
        vm.stopPrank();

        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();
    }

    function testCanBuyResellTicketAfterUnpause_buyResellTicket() public {
        vm.startPrank(admin);
        nftApp.pause();
        nftApp.unpause();
        vm.stopPrank();

        // 1 - Buy a Ticket
        vm.startPrank(sellerUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat = 19;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(sellerUser, 98 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        // 2- Set to true for the resale process.
        nftApp.setResellTicket(numberSeat, true);

        // 3 - Approve for the transfer of seat ownership.
        nftToken.approve(address(nftApp), numberSeat);

        vm.stopPrank();

        vm.startPrank(randomUser);
        vm.deal(randomUser, 10 ether);
        uint256 resellPrice = 2.1 ether;

        address firstSellerOwner = nftToken.getOwnerOf(numberSeat);
        // 4 - Buy a re-sale Ticket
        nftApp.buyResellTicket{value: resellPrice}(numberSeat);
        vm.stopPrank();

        // 5 - Assertions (Verificaciones)
        assertEq(nftToken.getOwnerOf(numberSeat), randomUser);
        (bool resell,,,) = nftApp.tickets(numberSeat);
        assertFalse(resell);
        assertEq(sellerUser.balance, 96 ether);
        assert(nftApp.ownerBalance() == 2.315 ether);
        assert(address(nftApp).balance == 4.1 ether);
        assert(nftApp.sellerBalance(firstSellerOwner) == 1.785 ether);
    }

    function testIncorrectBalance_withDrawEtherSellerUser() public {
        vm.expectRevert(NFTAPP.IncorrectAmount.selector);
        nftApp.withDrawEtherSellerUser();
    }

    function testCanCorrectlyWithDraw_withDrawEtherSellerUser() public {
        // 1 - Buy a Ticket
        vm.startPrank(sellerUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat = 15;
        NFTAPP.Zone zone = NFTAPP.Zone.VIP;

        vm.deal(sellerUser, 98 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);
        // 2- Set to true for the resale process.
        nftApp.setResellTicket(numberSeat, true);

        // 3 - Approve for the transfer of seat ownership.
        nftToken.approve(address(nftApp), numberSeat);
        vm.stopPrank();

        vm.startPrank(randomUser);
        vm.deal(randomUser, 10 ether);
        uint256 resellPrice = 2.1 ether;
        address firstSellerOwner = nftToken.getOwnerOf(numberSeat);

        // 4 - Buy a re-sale Ticket
        nftApp.buyResellTicket{value: resellPrice}(numberSeat);
        vm.stopPrank();

        // 5 - Assertions (Verificaciones)
        assertEq(nftToken.getOwnerOf(numberSeat), randomUser);
        (bool resell,,,) = nftApp.tickets(numberSeat);
        assertFalse(resell);
        assertEq(sellerUser.balance, 96 ether);
        assert(nftApp.ownerBalance() == 2.315 ether);
        assert(address(nftApp).balance == 4.1 ether);
        assert(nftApp.sellerBalance(firstSellerOwner) == 1.785 ether);

        // 6 . WithDrawEther
        vm.startPrank(firstSellerOwner);

        uint256 beforeSellerUserBalance = nftApp.sellerBalance(firstSellerOwner);
        nftApp.withDrawEtherSellerUser();
        uint256 AfterSellerUserBalance = nftApp.sellerBalance(firstSellerOwner);

        assert(beforeSellerUserBalance == 1.785 ether);
        assert(AfterSellerUserBalance == 0);
        assertEq(address(nftApp).balance, 2.315 ether);
        assertEq(nftApp.ownerBalance(), 2.315 ether);
        vm.stopPrank();
    }

    function testFuzz_buyTicket(address user, uint256 seatNumber) public {
        // 1. Filtrar direcciones inválidas
        vm.assume(user != address(0));
        vm.assume(user != address(nftApp));
        vm.assume(user.code.length == 0);

        // 2. Acotar el asiento entre 1 y 100
        seatNumber = bound(seatNumber, 1, 100);

        // 3. Determinar zona y precio automáticamente según el asiento
        NFTAPP.Zone zone;
        uint256 ticketPrice;

        if (seatNumber <= 20) {
            zone = NFTAPP.Zone.VIP;
            ticketPrice = 2 ether;
        } else if (seatNumber <= 50) {
            zone = NFTAPP.Zone.Executive;
            ticketPrice = 1 ether;
        } else {
            zone = NFTAPP.Zone.General;
            ticketPrice = 0.5 ether;
        }

        // 4. Preparar saldo y ejecutar compra
        uint256 initialUserBalance = 100 ether;
        vm.deal(user, initialUserBalance);

        vm.prank(user);
        nftApp.buyTicket{value: ticketPrice}(seatNumber, zone);

        // 5. Verificar balances
        assertEq(user.balance, initialUserBalance - ticketPrice);
        assertEq(address(nftApp).balance, ticketPrice);
        assertEq(nftApp.ownerBalance(), ticketPrice);
    }
}
