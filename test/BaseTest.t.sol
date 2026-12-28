// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import {Test} from "forge-std/Test.sol";
import "forge-std/Test.sol";
import "../src/NFTtoken.sol";
import "../src/NFTAPP.sol";

abstract contract BaseTest is Test {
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

    constructor() {}

    function setUp() public {
        nftToken = new NFTtoken(name, symbol);
        nftApp = new NFTAPP(admin, maxSeat, nftToken, priceGeneral, priceExecutive, priceVIP);

        nftToken.transferOwnership(address(nftApp));
    }

    function testNFTSuccessDeployed() external view {
        assert(address(nftToken) != address(0));
        assert(address(nftApp) != address(0));
    }
}
