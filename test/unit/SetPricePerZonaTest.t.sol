// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/interface/INFTAPP.sol";

contract SetPricePerZonaTest is BaseTest {
    function testCanChangeWithAdminPricePerZone_setPricePerZona() public {
        vm.startPrank(admin);
        uint256 beforeGeneralPrice = nftApp.zonePrice(INFTAPP.Zone.General);
        uint256 price = 1 ether;

        nftApp.setPricePerZona(price, INFTAPP.Zone.General);
        uint256 AfterGeneralPrice = nftApp.zonePrice(INFTAPP.Zone.General);
        assert(AfterGeneralPrice == price);
        assert(beforeGeneralPrice != AfterGeneralPrice);
        vm.stopPrank();
    }

    function testCanNotChangePricePerZoneWithoutPermision_setPricePerZona() public {
        uint256 price = 1 ether;
        vm.expectRevert();
        nftApp.setPricePerZona(price, INFTAPP.Zone.General);
    }
}
