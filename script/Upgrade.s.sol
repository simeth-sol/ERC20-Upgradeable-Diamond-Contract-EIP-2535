// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Script, console} from "forge-std/Script.sol";
import {IDiamondCut} from "../src/interfaces/IDiamondCut.sol";

// Import all the contracts we need to deploy or interact with
import {SwapFacet} from "../src/facets/SwapFacet.sol";
import {MultisigFacet} from "../src/facets/MultisigFacet.sol";
import {ERC20MetaUri} from "../src/facets/ERC20MetaUri.sol";
import {InitDiamond} from "../src/InitDiamond.sol";

contract Upgrade is Script {
    
    address diamondAddress =0x7DC8E1c12990D90940de476f37733CD5bb40bCE9
;

    function run() external {
        // --- Configuration for Initializers ---
        uint256 exchangeRate = 1000; // 1000 tokens per 1 Ether
        address[] memory initialOwners = new address[](1);
        initialOwners[0] = vm.envAddress("DEPLOYER_ADDRESS"); // Set deployer as initial owner
        uint256 requiredConfirmations = 1;

        vm.startBroadcast();

        // --- 1. Deploy all new facets and the initializer contract ---
        console.log("Deploying new facets...");
        SwapFacet swapFacet = new SwapFacet();
        MultisigFacet multisigFacet = new MultisigFacet();
        ERC20MetaUri metaUriFacet = new ERC20MetaUri();
        InitDiamond initDiamond = new InitDiamond();

        console.log("SwapFacet deployed at:", address(swapFacet));
        console.log("MultisigFacet deployed at:", address(multisigFacet));
        console.log("ERC20MetaUri deployed at:", address(metaUriFacet));
        console.log("InitDiamond helper deployed at:", address(initDiamond));
        
        // --- 2. Prepare the FacetCut structs for diamondCut ---
        IDiamondCut.FacetCut[] memory cut = new IDiamondCut.FacetCut[](3);

        // SwapFacet Cut
        bytes4[] memory swapSelectors = new bytes4[](2);
        swapSelectors[0] = swapFacet.buyTokens.selector;
        swapSelectors[1] = swapFacet.initSwap.selector;
        cut[0] = IDiamondCut.FacetCut(address(swapFacet), IDiamondCut.FacetCutAction.Add, swapSelectors);

        // MultisigFacet Cut
        bytes4[] memory multisigSelectors = new bytes4[](12);
        multisigSelectors[0] = multisigFacet.initMultisig.selector;
        multisigSelectors[1] = multisigFacet.addOwner.selector;
        multisigSelectors[2] = multisigFacet.removeOwner.selector;
        multisigSelectors[3] = multisigFacet.setRequiredConfirmations.selector;
        multisigSelectors[4] = multisigFacet.submitTransaction.selector;
        multisigSelectors[5] = multisigFacet.confirmTransaction.selector;
        multisigSelectors[6] = multisigFacet.revokeConfirmation.selector;
        multisigSelectors[7] = multisigFacet.executeTransaction.selector;
        multisigSelectors[8] = multisigFacet.getOwners.selector;
        multisigSelectors[9] = multisigFacet.getTransaction.selector;
        multisigSelectors[10] = multisigFacet.isConfirmed.selector;
        cut[1] = IDiamondCut.FacetCut(address(multisigFacet), IDiamondCut.FacetCutAction.Add, multisigSelectors);

        // ERC20MetaUri Cut
    bytes4[] memory metaUriSelectors = new bytes4[](1);
    metaUriSelectors[0] = metaUriFacet.tokenUri.selector;
        cut[2] = IDiamondCut.FacetCut(address(metaUriFacet), IDiamondCut.FacetCutAction.Add, metaUriSelectors);

        // --- 3. Prepare the initializer call data ---
        bytes memory initCalldata = abi.encodeWithSelector(
            initDiamond.init.selector,
            exchangeRate,
            initialOwners,
            requiredConfirmations
        );

        // --- 4. Execute the diamondCut upgrade ---
        console.log("Executing diamondCut upgrade...");
        IDiamondCut(diamondAddress).diamondCut(cut, address(initDiamond), initCalldata);

        console.log("Diamond upgrade complete! All new facets have been added and initialized.");
        
        vm.stopBroadcast();
    }
}