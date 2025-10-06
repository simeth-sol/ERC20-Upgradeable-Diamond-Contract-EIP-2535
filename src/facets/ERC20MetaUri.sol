// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Erc20Storage} from "../libraries/LibERC20Storage.sol";
import {Base64} from "lib/openzeppelin-contracts/contracts/utils/Base64.sol";

contract ERC20MetaUri {
    Erc20Storage internal token;

    function tokenUri() external view returns (string memory) {
        string memory name = token._name;
        string memory description = "An awesome diamond standard token with on-chain metadata.";

        // 1. Build the SVG image string using your custom SVG and encode it
        string memory svg = _buildSvg();
        string memory encodedSvg = Base64.encode(bytes(svg));
        
        // 2. Build the JSON metadata string
        string memory json = string(abi.encodePacked(
            '{"name": "', name, '",',
            '"description": "', description, '",',
            '"image": "data:image/svg+xml;base64,', encodedSvg, '"}'
        ));

        // 3. Encode the JSON string and return it as a data URI
        return string(abi.encodePacked(
            "data:application/json;base64,",
            Base64.encode(bytes(json))
        ));
    }

    /**
     * @dev Internal function that returns your custom SVG logo as a string.
     * All double quotes from the original SVG have been escaped with a backslash.
     */
    function _buildSvg() internal pure returns (string memory) {
        return string(abi.encodePacked(
            '<svg width=\"200\" height=\"200\" viewBox=\"0 0 200 200\" fill=\"none\" xmlns=\"http://www.w3.org/2000/svg\">',
                '<defs>',
                    '<linearGradient id=\"gradient\" x1=\"0%\" y1=\"0%\" x2=\"100%\" y2=\"100%\">',
                        '<stop offset=\"0%\" style=\"stop-color:#FFD700;stop-opacity:1\" />',
                        '<stop offset=\"100%\" style=\"stop-color:#FFA500;stop-opacity:1\" />',
                    '</linearGradient>',
                '</defs>',
                '<path d=\"M100 5 C152.46 5 195 47.54 195 100 C195 152.46 152.46 195 100 195 C47.54 195 5 152.46 5 100 C5 47.54 47.54 5 100 5 Z\" stroke=\"url(#gradient)\" stroke-width=\"10\" fill=\"none\"/>',
                '<text x=\"50%\" y=\"50%\" dominant-baseline=\"middle\" text-anchor=\"middle\" font-family=\"sans-serif\" font-size=\"60\" fill=\"white\">TRIN</text>',
            '</svg>'
        ));
    }
}