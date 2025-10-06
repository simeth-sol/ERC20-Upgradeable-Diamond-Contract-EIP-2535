// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

library LibMultisigStorage {
    // A unique storage slot for the multisig data
    bytes32 constant MULTISIG_STORAGE_POSITION = keccak256("diamond.standard.multisig.storage");

    struct Transaction {
        address target; // The contract to call
        uint256 value; // The amount of ETH to send
        bytes data; // The calldata of the function to execute
        bool executed; // True if the transaction has been executed
        uint256 confirmationCount; // Number of confirmations
    }

    struct MultisigStorage {
        // Mapping from transaction ID to transaction details
        mapping(uint256 => Transaction) transactions;
        // Mapping from transaction ID to owner address to confirmation status
        mapping(uint256 => mapping(address => bool)) confirmations;
        // Mapping from an address to its status as an owner
        mapping(address => bool) isOwner;
        // Array of all owner addresses
        address[] owners;
        // The required number of confirmations for a transaction to be executed
        uint256 requiredConfirmations;
        // The total number of transactions submitted
        uint256 transactionCount;
    }

    // Function to get a pointer to the multisig storage
    function multisigStorage() internal pure returns (MultisigStorage storage ms) {
        bytes32 position = MULTISIG_STORAGE_POSITION;
        assembly {
            ms.slot := position
        }
    }
}