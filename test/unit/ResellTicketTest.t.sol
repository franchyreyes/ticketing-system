// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";

contract ResellTicketTest is BaseTest {
    function testCanNotChangeWithoutBuyingFirst_resellTicket() public {
        uint256 numberSeat_ = 35;
        bool isForSale = true;
        vm.expectRevert();
        nftApp.setResellTicket(numberSeat_, isForSale);
    }

    function testCanNotChangeStatusResellTicketWithAlreadyRedeemTicket_resellTicket() public {
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat_ = 19;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2 - Redeem Ticket
        nftApp.redeemTicket(numberSeat_);

        // 3 - Set Status ResellTicket
        vm.expectRevert(INFTAPP.TicketAlreadyRedeemed.selector);
        nftApp.setResellTicket(numberSeat_, true);
    }

    function testCanNotChangeWithNotOwner_resellTicket() public {
        // 1 - Buy a Ticket

        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat_ = 19;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);
        vm.stopPrank();

        vm.expectRevert(INFTAPP.IsNotTheOwner.selector);
        nftApp.setResellTicket(numberSeat_, true);
    }

    function testCanChange_resellTicket() public {
        // 1 - Buy a Ticket
        vm.startPrank(randomUser);

        uint256 amount_ = 2 ether;
        uint256 numberSeat_ = 19;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.deal(randomUser, 100 ether);

        nftApp.buyTicket{value: amount_}(numberSeat_, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);

        // 2 - Set to true for the resale process.
        bool isForSale = true;

        (bool beforeSetResellTicket,,,,,) = nftApp.tickets(numberSeat_);
        nftApp.setResellTicket(numberSeat_, isForSale);
        (bool AfterSetResellTicket,,,,,) = nftApp.tickets(numberSeat_);

        assert(beforeSetResellTicket != AfterSetResellTicket);
        assert(AfterSetResellTicket == isForSale);

        vm.stopPrank();
    }
}
