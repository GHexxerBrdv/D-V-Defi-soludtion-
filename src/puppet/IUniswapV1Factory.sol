// SPDX-License-Identifier: MIT
pragma solidity =0.8.25;

interface IUniswapV1Factory {
    event NewExchange(address indexed token, address indexed exchange);

    function createExchange(address token) external returns (address out); //>/ create token-ETH pair

    function exchangeTemplate() external view returns (address out); //>/ return the exchange template contract address

    function getExchange(address token) external view returns (address out); //>/ return the address of exchange pair for token

    function getToken(address exchange) external returns (address out); //>/ return the address of token for exchange pair

    function getTokenWithId(uint256 token_id) external returns (address out); //>/ return the address of token with token_id

    function initializeFactory(address template) external;
}
