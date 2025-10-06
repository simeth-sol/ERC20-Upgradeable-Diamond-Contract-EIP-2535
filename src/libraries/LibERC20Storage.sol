// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

struct Erc20Storage {
    string _name;
    string _symbol;
    uint8 _decimals;
    uint256 _totalSupply;
    mapping(address => uint256) _balances;
    mapping(address => mapping(address => uint256)) _allowances;
    address _owner;
    uint256 _exchangeRate; // Stores the number of tokens per 1 Ether

    // function erc20storage() internal pure returns(erc20Storage storage ds) {
    //     bytes32 position = keccak256("diamond.standard.erc20.storage");
    //     assembly {
    //         ds.slot := position;
    //     }
    }
}