                 ┌──────────────┐
                 │    ACTIVE    │
                 │   bidding    │
                 └──────┬───────┘
                        │
             ┌──────────┴──────────┐
             │                     │
       cancel, no bid         endTime reached
             │                     │
             ▼                     ▼
       ┌───────────┐         ┌──────────┐
       │ CANCELLED │         │   ENDED  │
       └───────────┘         └────┬─────┘
                                  │
                         ┌────────┴────────┐
                         │                 │
                      no bids           bids exist
                         │                 │
                         ▼                 ▼
                    ┌─────────┐       settlement
                    │ FAILED  │            │
                    └─────────┘            ▼
                                      ┌──────────┐
                                      │ SETTLED  │
                                      └──────────┘

auction data:
title,
nft
seller
ending day
highest bid
highest bidder
cancelled
settled
min bid

Create Auction:
vault makes custody of NFT.
auctionId -> auction data.
