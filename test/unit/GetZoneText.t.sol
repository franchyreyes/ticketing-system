// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import {BaseTest} from "../BaseTest.t.sol";
import "../../src/NFTAPP.sol";

contract GetZoneText is BaseTest {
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
}
