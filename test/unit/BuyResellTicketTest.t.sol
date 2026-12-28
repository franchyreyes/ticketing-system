// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";
import "../../lib/openzeppelin-contracts/contracts/utils/Pausable.sol";

contract BuyResellTicketTest is BaseTest {
    function testSeatShouldHaveOwner_buyResellTicket() public {
        vm.expectRevert(INFTAPP.SeatMustHaveOwner.selector);
        nftApp.buyResellTicket(35);
    }

    function testCanNotBuyWithMaxExceedSeat_buyResellTicket() public {
        vm.expectRevert(INFTAPP.InvalidSeatNumber.selector);
        nftApp.buyResellTicket(350);
    }

    function testSeatNotForSale_buyResellTicket() public {
        // 1 - Buy a Ticket

        vm.startPrank(randomUser);

        uint256 numberSeat = 18;
        uint256 amount_ = 2 ether;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2 - Buy a re-sale Ticket
        vm.expectRevert(INFTAPP.SeatNotForSale.selector);
        nftApp.buyResellTicket(numberSeat);
        vm.stopPrank();
    }

    function testNotEnoughEther_buyResellTicket() public {
        // 1 - Buy a Ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat = 15;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.deal(randomUser, 2 ether);

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        // 2- Set to true for the resale process.
        nftApp.setResellTicket(numberSeat, true);

        // 3 - Buy a resell Ticket
        vm.expectRevert(INFTAPP.IncorrectAmount.selector);
        nftApp.buyResellTicket(numberSeat);
        vm.stopPrank();
    }

    function testCan_buyResellTicket() public {
        // 1 - Buy a Ticket
        vm.startPrank(sellerUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat = 15;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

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
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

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

        vm.expectRevert(INFTAPP.TicketAlreadyRedeemed.selector);
        nftApp.buyResellTicket{value: resellPrice}(seatNumber_);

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
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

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

    function testShouldFailWhenIsPause_buyResellTicket() public {
        vm.startPrank(admin);
        nftApp.pause();

        vm.deal(admin, 100 ether);
        uint256 numberSeat_ = 35;
        vm.expectRevert(Pausable.EnforcedPause.selector);
        nftApp.buyResellTicket{value: 2 ether}(numberSeat_);
        vm.stopPrank();
    }
}
