// SPDX-License-Identifier: MIT
// Damn Vulnerable DeFi v4 (https://damnvulnerabledefi.xyz)
pragma solidity =0.8.25;

import {Address} from "@openzeppelin/contracts/utils/Address.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {TrustfulOracle} from "./TrustfulOracle.sol";
import {DamnValuableNFT} from "../DamnValuableNFT.sol";

contract Exchange is ReentrancyGuard {
    using Address for address payable;

    DamnValuableNFT public immutable token; // nft token
    TrustfulOracle public immutable oracle; // oracle contract

    error InvalidPayment();
    error SellerNotOwner(uint256 id);
    error TransferNotApproved();
    error NotEnoughFunds();

    event TokenBought(address indexed buyer, uint256 tokenId, uint256 price);
    event TokenSold(address indexed seller, uint256 tokenId, uint256 price);

    constructor(address _oracle) payable {
        token = new DamnValuableNFT();
        token.renounceOwnership();
        oracle = TrustfulOracle(_oracle);
    }

    function buyOne() external payable nonReentrant returns (uint256 id) {
        if (msg.value == 0) { // user send eth directly by calling this function, value should not be zero
            revert InvalidPayment();
        }

        // Price should be in [wei / NFT]
        uint256 price = oracle.getMedianPrice(token.symbol()); // we get median price -> we use token symbol to get price
        if (msg.value < price) { // value check
            revert InvalidPayment();
        }

        id = token.safeMint(msg.sender); // mint nft to to caller
        unchecked {
            payable(msg.sender).sendValue(msg.value - price); // send remaining eth to caller
        }

        emit TokenBought(msg.sender, id, price);
    }

    function sellOne(uint256 id) external nonReentrant {
        if (msg.sender != token.ownerOf(id)) { // check ownership of nft token
            revert SellerNotOwner(id);
        }

        if (token.getApproved(id) != address(this)) { // check for approval of nft
            revert TransferNotApproved();
        }

        // Price should be in [wei / NFT]
        uint256 price = oracle.getMedianPrice(token.symbol()); // get price -> it can be different from old one while buying
        if (address(this).balance < price) { // check for contract balance
            revert NotEnoughFunds();
        }

        token.transferFrom(msg.sender, address(this), id); // pull nft from caller to the contract
        token.burn(id); // burn the nft

        payable(msg.sender).sendValue(price); // send eth worth of price of nft

        emit TokenSold(msg.sender, id, price);
    }

    receive() external payable {}
}
