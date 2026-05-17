// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import "./EventTicketNFT.sol";

contract EventFactory {
    EventTicketNFT[] public deployedEvents;

    event EventCreated(address indexed eventAddress, string name, address indexed organizer);

    function createEvent(string memory name, string memory symbol, uint256 maxSupply, uint256 mintPrice) external {
        // Deploy a new EventTicketNFT contract where the caller becomes the organizer
        EventTicketNFT newEvent = new EventTicketNFT(name, symbol, msg.sender, maxSupply, mintPrice);
        
        deployedEvents.push(newEvent);
        
        emit EventCreated(address(newEvent), name, msg.sender);
    }

    function getDeployedEvents() external view returns (EventTicketNFT[] memory) {
        return deployedEvents;
    }
}