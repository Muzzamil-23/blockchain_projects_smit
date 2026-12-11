// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC721/extensions/ERC721URIStorage.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract fungNFT is ERC721URIStorage, Ownable {

    uint256 public nextTokenId = 1;

    constructor()
        ERC721("fung Collection", "FUNG")
        Ownable(msg.sender)
    {}

    function mint(
        address to,
        string memory metadataURI
    ) public onlyOwner returns (uint256) {

        uint256 tokenId = nextTokenId;

        nextTokenId++;

        _safeMint(to, tokenId);

        _setTokenURI(tokenId, metadataURI);

        return tokenId;
    }
}
