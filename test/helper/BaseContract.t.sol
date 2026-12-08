//SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import {Test} from "forge-std/Test.sol";
import {AuctionContract} from "src/Auction.sol";
import {MockPuppyToken} from "test/mocks/MockPuppyToken.sol";

contract BaseContract is Test {
    AuctionContract internal auction;
    MockPuppyToken internal puppyNFT;

    address internal admin = makeAddr("admin");
    address internal max = makeAddr("max");
    address internal joey = makeAddr("joey");
    address internal nick = makeAddr("nick");

    string internal constant AUCTION_TITLE = "Puppy NFT Token Auction";
    uint256 internal constant DURATION = 2;
    uint256 internal constant TOKEN_ID = 1;
    address internal nftContract;

    function setUp() external {
        vm.prank(admin);
        puppyNFT = new MockPuppyToken();
        auction = new AuctionContract();
        nftContract = address(puppyNFT);
    }

    function _approveAuction(address owner, uint256 tokenId) internal {
        vm.startPrank(owner);
        puppyNFT.mint(tokenId);

        puppyNFT.approve(address(auction), TOKEN_ID);
        vm.stopPrank();
    }

    function _createAuction(address owner) internal {
        vm.prank(owner);
        auction.createAuction(AUCTION_TITLE, nftContract, TOKEN_ID, DURATION);
    }
}
