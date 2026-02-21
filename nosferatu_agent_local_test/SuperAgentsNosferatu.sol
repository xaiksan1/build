
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.0;

import "@openzeppelin/contracts/token/ERC721/ERC721.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract SuperAgentsNosferatu is ERC721, Ownable {
    uint256 private tokenCounter = 0;
    uint256 public constant TOTAL_SUPPLY = 3;
    
    string public baseTokenURI = "https://nosferatu-nfts.example.com/metadata/";
    
    mapping(uint256 => uint256) public tokenPrice;
    
    event TokenMinted(uint256 indexed tokenId, address indexed to, uint256 price);
    
    constructor() ERC721("Super-Agents Nosferatu", "NOSFERATU") {}
    
    function mintAgent(uint256 _agentId) public payable {
        require(_agentId < TOTAL_SUPPLY, "Agent ID out of range");
        require(!_exists(_agentId), "Agent already minted");
        
        uint256 price = getAgentPrice(_agentId);
        require(msg.value >= price, "Insufficient payment");
        
        _safeMint(msg.sender, _agentId);
        tokenPrice[_agentId] = price;
        
        emit TokenMinted(_agentId, msg.sender, price);
    }
    
    function getAgentPrice(uint256 _agentId) public view returns (uint256) {
        // Price tiers based on rarity
        if (_agentId < 10) return 2 ether;  // Legendary
        if (_agentId < 60) return 0.5 ether;  // Epic
        if (_agentId < 260) return 0.1 ether;  // Rare
        return 0.01 ether;  // Common
    }
    
    function tokenURI(uint256 tokenId) public view override returns (string memory) {
        require(_exists(tokenId), "Token does not exist");
        return string(abi.encodePacked(baseTokenURI, toString(tokenId), ".json"));
    }
    
    function withdraw() public onlyOwner {
        uint256 balance = address(this).balance;
        payable(owner()).transfer(balance);
    }
    
    function toString(uint256 value) internal pure returns (string memory) {
        if (value == 0) return "0";
        uint256 temp = value;
        uint256 digits;
        while (temp != 0) {
            digits++;
            temp /= 10;
        }
        bytes memory buffer = new bytes(digits);
        while (value != 0) {
            digits -= 1;
            buffer[digits] = bytes1(uint8(48 + uint256(value % 10)));
            value /= 10;
        }
        return string(buffer);
    }
}
        