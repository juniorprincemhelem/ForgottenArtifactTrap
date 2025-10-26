// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract ArtifactResponse {
    // The event now includes the tokenAddress as an indexed parameter
    event IdentityExploitAlert(
        address indexed tokenAddress,
        address indexed previousOwner,
        address indexed newOwner,
        bytes previousNameHash,
        bytes newNameHash
    );

    // This function accepts the new tokenAddress parameter,
    // which the trap contract now sends as the first element of the response data.
    function respondToIdentityChange(  
        address tokenAddress, // NEW PARAMETER ADDED
        address previousOwner,  
        address newOwner,  
        bytes calldata previousNameHash,  
        bytes calldata newNameHash  
    ) external {  
        // Emit the alert using the passed tokenAddress
        emit IdentityExploitAlert(
            tokenAddress, 
            previousOwner, 
            newOwner, 
            previousNameHash, 
            newNameHash
        );
    }
}

