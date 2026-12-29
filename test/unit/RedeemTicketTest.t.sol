// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";

contract RedeemTicketTest is BaseTest {
    function testCanRedeemTicket_redeemTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2- Redeem ticket
        //bool beforeRedeemTicket = nftApp.checkIn(seatNumber_);
        (, bool beforeRedeemTicket,,,,) = nftApp.tickets(seatNumber_);
        nftApp.redeemTicket(seatNumber_);
        (, bool AfterRedeemTicket,,,,) = nftApp.tickets(seatNumber_);
        //bool AfterRedeemTicket = nftApp.checkIn(seatNumber_);

        // 3 - Assertions
        assert(beforeRedeemTicket != AfterRedeemTicket);
        assertTrue(AfterRedeemTicket);
        vm.stopPrank();
    }

    function testRevertsIfTransferredAfterRedemption_redeemTicket() public {
        // 1 - Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assertEq(randomUser.balance, 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2 - Redeem ticket
        (, bool beforeRedeemTicket,,,,) = nftApp.tickets(seatNumber_);
        nftApp.redeemTicket(seatNumber_);
        (, bool afterRedeemTicket,,,,) = nftApp.tickets(seatNumber_);

        assertFalse(beforeRedeemTicket);
        assertTrue(afterRedeemTicket);

        // 3 - Transfer redeemed NFT to newUser (still acting as randomUser)
        nftToken.safeTransferFrom(randomUser, newUser, seatNumber_);
        assertEq(nftToken.getOwnerOf(seatNumber_), newUser);

        vm.stopPrank();

        // 4 - newUser attempts to redeem the already used ticket
        vm.startPrank(newUser);
        vm.expectRevert(INFTAPP.TicketAlreadyRedeemed.selector);
        nftApp.redeemTicket(seatNumber_);
        vm.stopPrank();
    }

    function testCanNotRedeemSameTicket_redeemTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(seatNumber_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2- Redeem ticket
        nftApp.redeemTicket(seatNumber_);

        vm.expectRevert(INFTAPP.TicketAlreadyRedeemed.selector);
        nftApp.redeemTicket(seatNumber_);
        vm.stopPrank();
    }

    function testCanNotRedeemTicketWithNewUser_redeemTicket() public {
        // 1- Buying a ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 seatNumber_ = 19;
        vm.deal(randomUser, 100 ether);
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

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
        vm.expectRevert(INFTAPP.SeatMustHaveOwner.selector);
        nftApp.redeemTicket(35);
    }
}
