// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";
import "../mocks/RejectEther.sol";
import "../../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

contract WithDrawEtherTest is BaseTest {
    function testCan_WithDrawEther() public {
        // 1 - Buy a ticket
        vm.startPrank(randomUser);
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat_ = 19;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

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

    function testRevertWhenWithdrawFailsZeroEtherInContract_withDrawEther() public {
        vm.deal(address(nftApp), 1 ether);
        RejectEther badOwner = new RejectEther();

        // 1. Check who the current owner is and prank with that account
        address currentOwner = nftApp.owner();
        vm.prank(currentOwner);
        nftApp.transferOwnership(address(badOwner));

        // 2. Now badOwner is the owner and can call withDrawEther()
        vm.prank(address(badOwner));
        vm.expectRevert(INFTAPP.IncorrectAmount.selector);
        nftApp.withDrawEther();
    }

    function testRevertWhenWithdrawFails_withDrawEther() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 0.5 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 70;
        INFTAPP.Zone zone = INFTAPP.Zone.General;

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
        vm.expectRevert(INFTAPP.TransferFail.selector);
        nftApp.withDrawEther();
    }

    function testRevertWhenWithdrawFailsNotOwner_withDrawEther() public {
        RejectEther badOwner = new RejectEther();

        //1 Now badOwner is the owner and can call withDrawEther()
        vm.prank(address(badOwner));
        vm.expectRevert(abi.encodeWithSelector(Ownable.OwnableUnauthorizedAccount.selector, address(badOwner)));
        nftApp.withDrawEther();
    }
}
