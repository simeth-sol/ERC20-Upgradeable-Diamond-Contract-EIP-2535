// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

// We need to import interfaces to call the init functions
import {SwapFacet} from "./facets/SwapFacet.sol";
import {MultisigFacet} from "./facets/MultisigFacet.sol";

/**
 * @title InitDiamond
 * @dev A helper contract to initialize multiple facets in a single transaction
 * during a diamond upgrade. This contract is intended to be used once and then discarded.
 */
contract InitDiamond {
    /**
     * @notice Executes the initialization logic for the Swap and Multisig facets.
     * @param _initialRate The exchange rate for the SwapFacet (tokens per 1 ETH).
     * @param _initialOwners The list of initial owners for the MultisigFacet.
     * @param _requiredConfirmations The initial confirmation threshold for the Multisig.
     */
    function init(
        uint256 _initialRate,
        address[] memory _initialOwners,
        uint256 _requiredConfirmations
    ) public {
        // Initialize the SwapFacet by calling its init function
        SwapFacet(address(this)).initSwap(_initialRate);

        // Initialize the MultisigFacet by calling its init function
        MultisigFacet(address(this)).initMultisig(_initialOwners, _requiredConfirmations);
    }
}