//SPDX-License-Identifier: MIT
pragma solidity ^0.8.4;

import "@openzeppelin/contracts/token/ERC721/IERC721.sol";
import {IERC721Receiver} from "@openzeppelin/contracts/token/ERC721/IERC721Receiver.sol";

contract AuctionContract {
    struct AuctionDetails {
        string title;
        uint256 tokenId;
        uint256 highestBid;
        address highestBidder;
        address creator;
        address nftContract;
        bool isCancelled;
        uint256 endTime;
    }

    event AuctionCreated(
        uint256 indexed auctionId, uint256 indexed tokenId, address indexed nftContract, uint256 endTime
    );

    error NotTheOwner();
    error InvalidNftContract();
    error AuctionNotInitiated();
    error InvalidAuctionTitle();
    error InvalidAuctionDuration();
    error AuctionNotExists();
    error AuctionWithNftExist();

    mapping(uint256 => AuctionDetails) public auctions;
    mapping(address => mapping(uint256 => bool)) public isNftLock;

    uint256 public s_auctionId;

    constructor() {
        s_auctionId = 1;
    }

    function createAuction(string memory title, address nftContract, uint256 tokenId, uint256 durationInDays) external {
        if (bytes(title).length == 0) {
            revert InvalidAuctionTitle();
        }

        if (durationInDays == 0 || durationInDays > 360) {
            revert InvalidAuctionDuration();
        }

        if (isNftLock[nftContract][tokenId]) {
            revert AuctionWithNftExist();
        }

        _initializeAuction(nftContract, tokenId);

        uint256 id = s_auctionId;
        uint256 endTime = block.timestamp + durationInDays * 1 days;

        auctions[id] = AuctionDetails({
            title: title,
            tokenId: tokenId,
            highestBid: 0,
            highestBidder: address(0),
            creator: msg.sender,
            nftContract: nftContract,
            isCancelled: false,
            endTime: endTime
        });

        isNftLock[nftContract][tokenId] = true;
        s_auctionId++;

        emit AuctionCreated(id, tokenId, nftContract, endTime);
    }

    function _initializeAuction(address nftContract, uint256 tokenId) internal returns (bool) {
        if (nftContract == address(0)) {
            revert InvalidNftContract();
        }
        if (IERC721(nftContract).ownerOf(tokenId) != msg.sender) {
            revert NotTheOwner();
        }

        IERC721(nftContract).safeTransferFrom(msg.sender, address(this), tokenId);
        return true;
    }

    function onERC721Received(
        address,
        /*operator*/
        address,
        /*from*/
        uint256,
        /*tokenId*/
        bytes calldata /*data*/
    )
        external
        pure
        returns (bytes4)
    {
        return IERC721Receiver.onERC721Received.selector;
    }

    function getAuctionDetail(uint256 auctionId)
        external
        view
        returns (
            string memory title,
            uint256 tokenId,
            uint256 highestBid,
            address highestBidder,
            address creator,
            address nftContract,
            bool isCancelled,
            uint256 endTime
        )
    {
        AuctionDetails storage auction = auctions[auctionId];

        if (auction.creator == address(0)) {
            revert AuctionNotExists();
        }

        return (
            auction.title,
            auction.tokenId,
            auction.highestBid,
            auction.highestBidder,
            auction.creator,
            auction.nftContract,
            auction.isCancelled,
            auction.endTime
        );
    }
}
