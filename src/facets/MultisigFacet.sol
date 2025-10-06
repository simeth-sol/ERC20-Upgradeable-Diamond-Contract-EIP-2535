// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {LibMultisigStorage} from "../libraries/LibMultisigStorage.sol";

/**
 * @title MultisigFacet
 * @dev Provides multisignature wallet functionality for diamond governance.
 * Allows multiple owners to collectively manage and execute transactions.
 */
contract MultisigFacet {
    // Pointer to the shared multisig storage area within the diamond.
    LibMultisigStorage.MultisigStorage internal ms;

    // --- Events ---
    event OwnerAdded(address indexed owner);
    event OwnerRemoved(address indexed owner);
    event ConfirmationsRequiredChanged(uint256 requiredConfirmations);
    event TransactionSubmitted(uint256 indexed transactionId, address indexed owner, address indexed target, uint256 value, bytes data);
    event TransactionConfirmed(uint256 indexed transactionId, address indexed owner);
    event ConfirmationRevoked(uint256 indexed transactionId, address indexed owner);
    event TransactionExecuted(uint256 indexed transactionId, address indexed owner);

    // --- Custom Errors ---
    error NotOwner();
    error AlreadyOwner();
    error NotAnOwner();
    error InvalidRequiredConfirmations();
    error TransactionDoesNotExist();
    error AlreadyConfirmed();
    error NotConfirmed();
    error AlreadyExecuted();
    error ConfirmationsNotMet();

    // --- Modifiers ---
    modifier onlyOwner() {
        if (!ms.isOwner[msg.sender]) revert NotOwner();
        _;
    }

    modifier transactionExists(uint256 _transactionId) {
        if (_transactionId >= ms.transactionCount) revert TransactionDoesNotExist();
        _;
    }

    /**
     * @notice Initializes the multisig facet with initial owners and confirmation threshold.
     * @param _initialOwners An array of addresses for the initial set of owners.
     * @param _requiredConfirmations The number of confirmations required to execute a transaction.
     */
    function initMultisig(address[] memory _initialOwners, uint256 _requiredConfirmations) public {
        require(ms.owners.length == 0, "MultisigFacet: Already initialized");
        if (_requiredConfirmations > _initialOwners.length || _requiredConfirmations == 0 || _initialOwners.length == 0) {
            revert InvalidRequiredConfirmations();
        }

        for (uint256 i = 0; i < _initialOwners.length; i++) {
            address owner = _initialOwners[i];
            if (owner == address(0) || ms.isOwner[owner]) revert AlreadyOwner();
            ms.isOwner[owner] = true;
            ms.owners.push(owner);
        }
        ms.requiredConfirmations = _requiredConfirmations;
    }

    // --- Owner and Confirmation Management ---

    function addOwner(address _newOwner) external onlyOwner {
        if (_newOwner == address(0) || ms.isOwner[_newOwner]) revert AlreadyOwner();
        ms.isOwner[_newOwner] = true;
        ms.owners.push(_newOwner);
        emit OwnerAdded(_newOwner);
    }

    function removeOwner(address _ownerToRemove) external onlyOwner {
        if (!ms.isOwner[_ownerToRemove]) revert NotAnOwner();
        // This requires a new transaction and execution via the multisig itself
        // for security, but for simplicity here we allow direct removal.
        // A production-ready version would make this a multisig-gated action.
        ms.isOwner[_ownerToRemove] = false;
        // Efficiently remove from the array by replacing with the last element
        for (uint256 i = 0; i < ms.owners.length; i++) {
            if (ms.owners[i] == _ownerToRemove) {
                ms.owners[i] = ms.owners[ms.owners.length - 1];
                ms.owners.pop();
                break;
            }
        }
        if (ms.requiredConfirmations > ms.owners.length) {
            ms.requiredConfirmations = ms.owners.length;
        }
        emit OwnerRemoved(_ownerToRemove);
    }

    function setRequiredConfirmations(uint256 _newRequiredConfirmations) external onlyOwner {
        if (_newRequiredConfirmations > ms.owners.length || _newRequiredConfirmations == 0) {
            revert InvalidRequiredConfirmations();
        }
        ms.requiredConfirmations = _newRequiredConfirmations;
        emit ConfirmationsRequiredChanged(_newRequiredConfirmations);
    }

    // --- Transaction Lifecycle ---

    function submitTransaction(address _target, uint256 _value, bytes calldata _data) external onlyOwner {
        uint256 transactionId = ms.transactionCount;
        ms.transactions[transactionId] = LibMultisigStorage.Transaction({
            target: _target,
            value: _value,
            data: _data,
            executed: false,
            confirmationCount: 0
        });
        ms.transactionCount++;
        emit TransactionSubmitted(transactionId, msg.sender, _target, _value, _data);
        // Automatically confirm the transaction upon submission
        confirmTransaction(transactionId);
    }

    function confirmTransaction(uint256 _transactionId) public onlyOwner transactionExists(_transactionId) {
        LibMultisigStorage.Transaction storage transaction = ms.transactions[_transactionId];
        if (transaction.executed) revert AlreadyExecuted();
        if (ms.confirmations[_transactionId][msg.sender]) revert AlreadyConfirmed();

        ms.confirmations[_transactionId][msg.sender] = true;
        transaction.confirmationCount++;
        emit TransactionConfirmed(_transactionId, msg.sender);
    }

    function revokeConfirmation(uint256 _transactionId) public onlyOwner transactionExists(_transactionId) {
        LibMultisigStorage.Transaction storage transaction = ms.transactions[_transactionId];
        if (transaction.executed) revert AlreadyExecuted();
        if (!ms.confirmations[_transactionId][msg.sender]) revert NotConfirmed();

        ms.confirmations[_transactionId][msg.sender] = false;
        transaction.confirmationCount--;
        emit ConfirmationRevoked(_transactionId, msg.sender);
    }

    function executeTransaction(uint256 _transactionId) public onlyOwner transactionExists(_transactionId) {
        LibMultisigStorage.Transaction storage transaction = ms.transactions[_transactionId];
        if (transaction.executed) revert AlreadyExecuted();
        if (transaction.confirmationCount < ms.requiredConfirmations) revert ConfirmationsNotMet();

        transaction.executed = true;
        (bool success, ) = transaction.target.call{value: transaction.value}(transaction.data);
        require(success, "MultisigFacet: Transaction execution failed");

        emit TransactionExecuted(_transactionId, msg.sender);
    }

    // --- View Functions ---

    function getOwners() external view returns (address[] memory) {
        return ms.owners;
    }

    function getTransaction(uint256 _transactionId) external view transactionExists(_transactionId) returns (LibMultisigStorage.Transaction memory) {
        return ms.transactions[_transactionId];
    }

    function isConfirmed(uint256 _transactionId, address _owner) external view returns (bool) {
        return ms.confirmations[_transactionId][_owner];
    }
}