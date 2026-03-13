// SPDX-License-Identifier: MIT
// Damn Vulnerable DeFi v4 (https://damnvulnerabledefi.xyz)
pragma solidity =0.8.25;

import {Address} from "@openzeppelin/contracts/utils/Address.sol";
import {ReentrancyGuard} from "@openzeppelin/contracts/utils/ReentrancyGuard.sol";
import {DamnValuableToken} from "../DamnValuableToken.sol";

contract TrusterLenderPool is ReentrancyGuard {
    using Address for address;

    DamnValuableToken public immutable token; // represents the protocol token

    error RepayFailed();

    constructor(DamnValuableToken _token) {
        token = _token;
    }

    function flashLoan(uint256 amount, address borrower, address target, bytes calldata data)
        external
        nonReentrant
        returns (bool)
    {
        uint256 balanceBefore = token.balanceOf(address(this)); // balance check before the token leaves the pool

        token.transfer(borrower, amount); // borrower get tokens 
        target.functionCall(data);

        if (token.balanceOf(address(this)) < balanceBefore) { // check after the flashloan has been paid to the pool.
            revert RepayFailed(); // revert if the pool is not repaid
        }

        return true; // return true always
    }
}
