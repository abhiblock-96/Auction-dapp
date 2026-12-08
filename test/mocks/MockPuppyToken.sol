//SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import {ERC721} from "@openzeppelin/contracts/token/ERC721/ERC721.sol";

contract MockPuppyToken is ERC721 {
    constructor() ERC721("Puppy", "PUP") {}

    function mint(uint256 tokenId) external {
        _mint(msg.sender, tokenId);
    }
}
