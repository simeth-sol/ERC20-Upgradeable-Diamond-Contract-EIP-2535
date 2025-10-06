// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import {IDiamondCut} from "./interfaces/IDiamondCut.sol";
import {IDiamondLoupe} from "./interfaces/IDiamondLoupe.sol";
import {IERC165} from "./interfaces/IERC165.sol";
import {LibDiamond} from "./libraries/LibDiamond.sol";

contract Diamond {
    constructor() {
        // Set contract owner using LibDiamond helper
        LibDiamond.setContractOwner(msg.sender);
    }

    /// @notice Fallback function that delegates calls to facets
    /// @dev This function is called when no other function matches
    fallback() external payable {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();

        // Get facet address from function selector mapping
        address facet = ds.selectorToFacetAndPosition[msg.sig].facetAddress;
        require(facet != address(0), "Function does not exist");

        // Execute external function call using delegatecall
        assembly {
            // Copy function call data
            calldatacopy(0, 0, calldatasize())

            // Execute delegatecall to facet
            let result := delegatecall(gas(), facet, 0, calldatasize(), 0, 0)

            // Copy result data
            returndatacopy(0, 0, returndatasize())

            // Return or revert based on result
            switch result
            case 0 {
                revert(0, returndatasize())
            }
            default {
                return (0, returndatasize())
            }
        }
    }

    /// @notice Receive function for handling plain ether transfers
    receive() external payable {}

    /// @notice Get contract owner
    function owner() external view returns (address) {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        return ds.contractOwner;
    }

    /// @notice Transfer ownership (only owner can call)
    function transferOwnership(address _newOwner) external {
        LibDiamond.DiamondStorage storage ds = LibDiamond.diamondStorage();
        require(msg.sender == ds.contractOwner, "Only owner can transfer ownership");
        require(_newOwner != address(0), "New owner cannot be zero address");
        ds.contractOwner = _newOwner;
    }

    
    /// @notice Initialize diamond with facets (only owner can call)
    /// @dev This function allows setting up facets after deployment
    function initializeDiamond(address _diamondCutFacet, address _diamondLoupeFacet, address _erc20Facet) external {
        // Only owner can initialize
        LibDiamond.enforceIsContractOwner();

        // Prepare facet cuts and call internal diamondCut to register selectors
        IDiamondCut.FacetCut[] memory cuts = new IDiamondCut.FacetCut[](3);

        // --- DiamondCut facet selectors ---
        bytes4[] memory diamondCutSelectors = new bytes4[](1);
        diamondCutSelectors[0] = IDiamondCut.diamondCut.selector;
        cuts[0] = IDiamondCut.FacetCut({
            facetAddress: _diamondCutFacet,
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: diamondCutSelectors
        });

        // --- DiamondLoupe facet selectors ---
        bytes4[] memory diamondLoupeSelectors = new bytes4[](5);
        diamondLoupeSelectors[0] = IDiamondLoupe.facets.selector;
        diamondLoupeSelectors[1] = IDiamondLoupe.facetFunctionSelectors.selector;
        diamondLoupeSelectors[2] = IDiamondLoupe.facetAddresses.selector;
        diamondLoupeSelectors[3] = IDiamondLoupe.facetAddress.selector;
        diamondLoupeSelectors[4] = IERC165.supportsInterface.selector;
        cuts[1] = IDiamondCut.FacetCut({
            facetAddress: _diamondLoupeFacet,
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: diamondLoupeSelectors
        });

        // --- ERC20 facet selectors ---
        // CHANGED: Array size corrected from 14 to 13.
        bytes4[] memory erc20Selectors = new bytes4[](13);
        erc20Selectors[0] = bytes4(keccak256("initErc20(string,string,uint8)"));
        erc20Selectors[1] = bytes4(keccak256("name()"));
        erc20Selectors[2] = bytes4(keccak256("symbol()"));
        erc20Selectors[3] = bytes4(keccak256("decimals()"));
        erc20Selectors[4] = bytes4(keccak256("totalSupply()"));
        erc20Selectors[5] = bytes4(keccak256("balanceOf(address)"));
        erc20Selectors[6] = bytes4(keccak256("allowance(address,address)"));
        erc20Selectors[7] = bytes4(keccak256("approve(address,uint256)"));
        erc20Selectors[8] = bytes4(keccak256("transfer(address,uint256)"));
        erc20Selectors[9] = bytes4(keccak256("transferFrom(address,address,uint256)"));
        erc20Selectors[10] = bytes4(keccak256("burn(address,uint256)"));
        erc20Selectors[11] = bytes4(keccak256("increaseAllowance(address,uint256)"));
        erc20Selectors[12] = bytes4(keccak256("decreaseAllowance(address,uint256)"));
        
        cuts[2] = IDiamondCut.FacetCut({
            facetAddress: _erc20Facet,
            action: IDiamondCut.FacetCutAction.Add,
            functionSelectors: erc20Selectors
        });

        // Execute the diamond cut (internal)
        LibDiamond.diamondCut(cuts, address(0), "");
    }
}