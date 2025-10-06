// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Erc20Storage} from "../libraries/LibERC20Storage.sol";

/**
 * @title SwapFacet
 * @dev Allows users to purchase the diamond's native ERC20 token with Ether.
 */
contract SwapFacet {
    // ERC20 events (redeclared so this facet can emit them without implementing the full interface)
    event Transfer(address indexed from, address indexed to, uint256 value);
    event Approval(address indexed owner, address indexed spender, uint256 value);
    // Access to the diamond's shared ERC20 storage.
    // This pointer allows the facet to read and write to the diamond's state.
    Erc20Storage internal token;

    /**
     * @notice Initializes the swap functionality by setting the exchange rate.
     * @dev This should be called once during the diamond upgrade process.
     * @param initialRate The number of tokens a user receives for 1 Ether.
     */
    function initSwap(uint256 initialRate) public {
        require(token._exchangeRate == 0, "SwapFacet: Already initialized");
        require(initialRate > 0, "SwapFacet: Rate must be greater than zero");
        token._exchangeRate = initialRate;
    }

    /**
     * @notice Allows users to buy tokens with Ether.
     * @dev This is a payable function that receives ETH and mints tokens in return.
     * It calculates the tokens to mint based on the configured exchange rate.
     */
    function buyTokens() public payable {
        require(msg.value > 0, "SwapFacet: Must send Ether to buy tokens");
        uint256 rate = token._exchangeRate;
        require(rate > 0, "SwapFacet: Exchange rate not set");

        // Calculate the amount of tokens to mint.
        // We multiply by the rate and divide by 1 ether to handle the decimal differences.
        // For example, if rate is 1000 and user sends 0.5 ETH:
        // (0.5e18 * 1000) / 1e18 = 500 tokens.
        uint256 tokensToMint = (msg.value * rate) / 1 ether;
        require(tokensToMint > 0, "SwapFacet: Ether amount too small to mint any tokens");

        // Mint the new tokens directly to the buyer's address.
        _mint(msg.sender, tokensToMint);
    }
    
    /**
     * @dev Internal mint function, which directly manipulates the shared token storage.
     * This logic is self-contained within the facet to ensure it has all necessary
     * functionality without relying on external calls to another facet.
     */
    function _mint(address account, uint256 amount) internal {
        require(account != address(0), "ERC20: mint to the zero address");

        // Update total supply and the user's balance in the shared storage.
        token._totalSupply += amount;
        token._balances[account] += amount;
        
        // Emit the standard ERC20 Transfer event.
        emit Transfer(address(0), account, amount);
    }
}