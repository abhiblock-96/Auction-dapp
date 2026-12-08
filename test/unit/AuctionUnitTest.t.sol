//SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import {BaseContract} from "test/helper/BaseContract.t.sol";
import {AuctionContract} from "src/Auction.sol";

contract AuctionUnitTest is BaseContract {
    function test_createAuction_TransfersNftToAuctionContract() external {
        _approveAuction(max, TOKEN_ID);

        _createAuction(max);

        assertEq(puppyNFT.ownerOf(TOKEN_ID), address(auction));
    }

    function test_createAuction_AuctionCreatedSuccessfully() external {
        _approveAuction(max, TOKEN_ID);
        _createAuction(max);

        (, uint256 tokenId,,, address creator,,,) = auction.getAuctionDetail(1);

        assertEq(tokenId, TOKEN_ID);
        assertEq(creator, max);
    }

    function test_createAuction_RevertsForEmptyTitle() external {
        _approveAuction(max, TOKEN_ID);

        vm.prank(max);
        vm.expectRevert(AuctionContract.InvalidAuctionTitle.selector);

        auction.createAuction("", nftContract, TOKEN_ID, DURATION);
    }

    function test_createAuction_RevertsForInvalidApprover() external {
        _approveAuction(max, TOKEN_ID);

        vm.expectRevert(AuctionContract.NotTheOwner.selector);

        auction.createAuction(AUCTION_TITLE, nftContract, TOKEN_ID, DURATION);
    }

    function test_createAuction_RevertsForInvalidNFTContract() external {
        vm.expectRevert(AuctionContract.InvalidNftContract.selector);

        auction.createAuction(AUCTION_TITLE, address(0), TOKEN_ID, DURATION);
    }

    function test_createAuction_RevertsForInvalidDuration() external {
        _approveAuction(max, TOKEN_ID);

        vm.prank(max);
        vm.expectRevert(AuctionContract.InvalidAuctionDuration.selector);

        auction.createAuction(AUCTION_TITLE, nftContract, TOKEN_ID, 0);
    }

    function test_createAuction_RevertsForDuplicateAuction() external {
        _approveAuction(max, TOKEN_ID);
        _createAuction(max);

        vm.prank(max);
        vm.expectRevert(AuctionContract.AuctionWithNftExist.selector);

        auction.createAuction("Puppy Auction", nftContract, TOKEN_ID, DURATION);
    }

    function test_createAuction_emitsAuctionCreatedEvent() external {
        _approveAuction(max, TOKEN_ID);

        uint256 duration = block.timestamp + DURATION * 1 days;

        vm.expectEmit(true, true, true, true);
        emit AuctionContract.AuctionCreated(1, TOKEN_ID, nftContract, duration);
        _createAuction(max);
    }
}
