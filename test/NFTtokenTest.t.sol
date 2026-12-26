// SPDX-License-Identifier: MIT
pragma solidity 0.8.30;

import "forge-std/Test.sol";
import "../src/NFTtoken.sol";

contract NFTtokenTest is Test {
    NFTtoken nftToken;
    string name = "Concierto";
    string symbol = "CCC";

    function setUp() public {
        nftToken = new NFTtoken(name, symbol);
    }

    function testLoadingTokenContract() public view {
        assert(address(nftToken) != address(0));
        assertEq(nftToken.name(), name);
        assertEq(nftToken.symbol(), symbol);
    }

    function testMint() public {
        uint256 tokenID = 35;
        address randomUser = makeAddr("randomUser");
        assertEq(nftToken.balanceOf(randomUser), 0);
        nftToken.safeMint(randomUser, tokenID);
        assert(nftToken.getOwnerOf(tokenID) == randomUser);
        assertEq(nftToken.balanceOf(randomUser), 1);
    }

    function testGetZeroAddressIfOwnerisEmpty() public view {
        assert(nftToken.getOwnerOf(35) == address(0));
    }

    function testRevertIfNotOwnerMints() public {
        uint256 tokenID = 35;
        address randomUser = makeAddr("randomUser");

        // Simulamos que la siguiente llamada la hace randomUser
        vm.startPrank(randomUser);
        vm.expectRevert();
        nftToken.safeMint(randomUser, tokenID);
        vm.stopPrank();
    }

    function testRevertIfNotOwnerTokenURI() public {
        uint256 tokenID = 35;
        address randomUser = makeAddr("randomUser");
        nftToken.safeMint(randomUser, tokenID);
        // Simulamos que la siguiente llamada la hace randomUser
        vm.startPrank(randomUser);
        vm.expectRevert();
        nftToken.setTokenURI(tokenID, "unico");
        vm.stopPrank();
    }
}
