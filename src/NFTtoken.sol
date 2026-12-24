// SPDX-License-Identifier: GPL-3.0

pragma solidity 0.8.30;


import "../lib/openzeppelin-contracts/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "../lib/openzeppelin-contracts/contracts/access/Ownable.sol";

contract NFTtoken is ERC721URIStorage,Ownable {

    constructor(string memory name_, string memory symbol_) ERC721(name_, symbol_) Ownable(msg.sender){

    }

    function safeMint(address to_, uint256 tokenId_) external onlyOwner(){
        _safeMint(to_, tokenId_);
    }

    function getOwnerOf(uint256 tokenId_) external view returns(address){
        return _ownerOf(tokenId_);
    }

    function setTokenURI(uint256 tokenId_, string memory tokenURI_) onlyOwner() external {
        _setTokenURI(tokenId_,tokenURI_);
    }
    
}