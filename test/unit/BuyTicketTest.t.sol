// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";
import "../../lib/openzeppelin-contracts/contracts/utils/Pausable.sol";

contract BuyTicketTest is BaseTest {
    function testCanNotBuyTicketNotEnoughtEther_buyTicket() public {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 0.01 ether);

        vm.expectRevert(INFTAPP.IncorrectAmount.selector);
        nftApp.buyTicket(35, INFTAPP.Zone.VIP);

        vm.stopPrank();
    }

    function testRevertsWhenSendingExcessEther_buyTicket() public {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 3 ether);

        vm.expectRevert(INFTAPP.IncorrectAmount.selector);
        nftApp.buyTicket(35, INFTAPP.Zone.VIP);

        vm.stopPrank();
    }

    function testCan_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 2 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 19;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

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
        INFTAPP.Zone zone = INFTAPP.Zone.Executive;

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
        INFTAPP.Zone zone = INFTAPP.Zone.General;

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
        INFTAPP.Zone zone = INFTAPP.Zone.Executive;

        vm.expectRevert(INFTAPP.IncorrectExecutiveSeatZone.selector);
        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        vm.stopPrank();
    }

    function testCanNotBuyVIPZoneWithIncorrectSeat_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 2 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 70;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.expectRevert(INFTAPP.IncorrectVIPSeatZone.selector);
        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        vm.stopPrank();
    }

    function testCanNotBuyGeneralZoneWithIncorrectSeat_BuyTicket() public {
        vm.startPrank(randomUser);
        uint256 amount_ = 0.5 ether;
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat = 5;
        INFTAPP.Zone zone = INFTAPP.Zone.General;

        vm.expectRevert(INFTAPP.IncorrectGeneralSeatZone.selector);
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
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        vm.expectRevert(INFTAPP.InvalidSeatNumber.selector);
        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);
        vm.stopPrank();
    }

    function testCanNotBuyTwoTimeSameTicket_buyTicket() public {
        vm.startPrank(randomUser);
        vm.deal(randomUser, 100 ether);
        uint256 numberSeat_ = 19;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);

        vm.expectRevert(INFTAPP.NotAvailable.selector);
        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);

        vm.stopPrank();
    }

    function testShouldFailWhenIsPause_buyTicket() public {
        vm.startPrank(admin);
        nftApp.pause();

        vm.deal(admin, 100 ether);
        uint256 numberSeat_ = 35;
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;
        vm.expectRevert(Pausable.EnforcedPause.selector);
        nftApp.buyTicket{value: 2 ether}(numberSeat_, zone);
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
        INFTAPP.Zone zone = INFTAPP.Zone.VIP;

        nftApp.buyTicket{value: amount_}(numberSeat, zone);

        assert(randomUser.balance == 98 ether);
        assertEq(address(nftApp).balance, amount_);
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
        INFTAPP.Zone zone;
        uint256 ticketPrice;

        if (seatNumber <= 20) {
            zone = INFTAPP.Zone.VIP;
            ticketPrice = 2 ether;
        } else if (seatNumber <= 50) {
            zone = INFTAPP.Zone.Executive;
            ticketPrice = 1 ether;
        } else {
            zone = INFTAPP.Zone.General;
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
