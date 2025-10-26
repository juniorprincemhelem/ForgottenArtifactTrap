// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ITrap} from "./interfaces/ITrap.sol";

// Define the interface for a basic ERC20 token to read its metadata
interface IERC20Metadata {
    function name() external view returns (string memory);
    function symbol() external view returns (string memory);
}

// Define the interface for a contract with an owner function (like many proxies)
interface IOwnable {
    function owner() external view returns (address);
}

// The entire trap logic is defined within this contract block { ... }
contract ForgottenArtifactTrap is ITrap {
    // === CONFIGURATION ===
    // USDC Mainnet address (used for reliable dry run testing)
    address public constant WATCHED_TOKEN = 0xA0b86991c6218b36c1d19D4a2e9Eb0cE3606eB48; 

    // Threshold for ETH inflow (10 ETH)
    uint256 public constant ETH_INFLOW_THRESHOLD = 10 * 1e18; 

    // === COLLECT (SAFE) ===  
    function collect() external view override returns (bytes memory) {  
        uint256 codeSize;
        // Check if a contract exists at the address (robustness fix)
        assembly { codeSize := extcodesize(WATCHED_TOKEN) }

        // If no contract code is found, return empty data immediately to prevent revert
        if (codeSize == 0) {
            return abi.encode(
                abi.encode(bytes("")), // nameHash
                abi.encode(bytes("")), // symbolHash
                address(0), 
                block.number, 
                block.timestamp
            );
        }

        // 1. Get Token Identity (Name, Symbol) safely
        string memory tokenName = "";
        string memory tokenSymbol = "";
        
        // Use try/catch to safely call external functions
        try IERC20Metadata(WATCHED_TOKEN).name() returns (string memory value) {
            tokenName = value;
        } catch {} 
        
        try IERC20Metadata(WATCHED_TOKEN).symbol() returns (string memory value) {
            tokenSymbol = value;
        } catch {} 

        // 2. Get Token Owner safely
        address tokenOwner = address(0);
        
        try IOwnable(WATCHED_TOKEN).owner() returns (address value) {
            tokenOwner = value;
        } catch {} 
        
        // Encode the snapshot data: [NameHash, SymbolHash, OwnerAddress, BlockNumber, BlockTimestamp]
        bytes memory nameHash = abi.encode(bytes(tokenName)); 
        bytes memory symbolHash = abi.encode(bytes(tokenSymbol)); 
        
        return abi.encode(
            nameHash, 
            symbolHash, 
            tokenOwner, 
            block.number, 
            block.timestamp
        );
    }  

    // === SHOULD RESPOND ===  
    function shouldRespond(bytes[] calldata data)  
        external  
        pure  
        override  
        returns (bool, bytes memory)  
    {  
        if (data.length < 2) return (false, bytes(""));  

        // Decode Current (data[0]) and Previous (data[1]) snapshots
        (bytes memory nameNew, bytes memory symbolNew, address ownerNew,,) = 
            abi.decode(data[0], (bytes, bytes, address, uint256, uint256));

        (bytes memory namePrev, bytes memory symbolPrev, address ownerPrev,,) = 
            abi.decode(data[1], (bytes, bytes, address, uint256, uint256));
        
        bool identityChanged = false;
        bool ownershipChanged = false;
        
        // 1. Check if Identity (Name or Symbol) changed
        if (keccak256(nameNew) != keccak256(namePrev) || keccak256(symbolNew) != keccak256(symbolPrev)) {
            if (nameNew.length > 0 || symbolNew.length > 0) {
                 identityChanged = true;
            }
        }

        // 2. Check if Ownership changed
        if (ownerNew != ownerPrev && ownerNew != address(0) && ownerPrev != address(0)) {
            ownershipChanged = true;
        }

        // Trigger if the identity AND the ownership both changed
        if (identityChanged && ownershipChanged) {
            // Encode the response data: [WATCHED_TOKEN, PrevOwner, NewOwner, PrevNameHash, NewNameHash]
            return (true, abi.encode(WATCHED_TOKEN, ownerPrev, ownerNew, namePrev, nameNew));
        }

        return (false, bytes(""));
    }
}


