// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";
import "../mocks/RejectEther.sol";

contract WithDrawEtherSellerUserTest is BaseTest {
    function testIncorrectBalance_withDrawEtherSellerUser() public {
        vm.expectRevert(INFTAPP.IncorrectAmount.selector);
        nftApp.withDrawEtherSellerUser();
    }

    function testCanCorrectlyWithDraw_withDrawEtherSellerUser() public {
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
}
