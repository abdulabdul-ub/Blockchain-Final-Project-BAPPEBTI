// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract BappebtiConsortium {
    address public bappebtiAdmin;

    struct Exchange {
        string name;
        bool isLicensed;
        bytes32 latestTxMerkleRoot;
        uint256 lastSubmissionTimestamp;
    }

    mapping(address => Exchange) public exchanges;
    address[] public exchangeAddresses;

    // Events for real-time tracking and logging
    event ExchangeLicensed(address indexed exchangeAddress, string name);
    event LicenseRevoked(address indexed exchangeAddress);
    event TxHashSubmitted(address indexed exchangeAddress, bytes32 merkleRoot, uint256 timestamp);

    // Access Control: Restricts functions to only BAPPEBTI
    modifier onlyBappebti() {
        require(msg.sender == bappebtiAdmin, "Error: Only BAPPEBTI Admin can execute this action.");
        _;
    }

    // Access Control: Restricts functions to only licensed exchanges
    modifier onlyLicensedExchange() {
        require(exchanges[msg.sender].isLicensed, "Error: Node is not a licensed exchange.");
        _;
    }

    constructor() {
        // The wallet address that deploys the contract becomes BAPPEBTI
        bappebtiAdmin = msg.sender; 
    }

    // Part 1: Transparent & Accelerated Licensing
    // BAPPEBTI grants a license to an exchange's wallet address
    function registerExchange(address _exchangeAddress, string memory _name) external onlyBappebti {
        require(!exchanges[_exchangeAddress].isLicensed, "Exchange is already licensed.");
        
        exchanges[_exchangeAddress].name = _name;
        exchanges[_exchangeAddress].isLicensed = true;
        exchangeAddresses.push(_exchangeAddress);
        
        emit ExchangeLicensed(_exchangeAddress, _name);
    }

    // BAPPEBTI can quickly revoke a license if an exchange violates regulations
    function revokeLicense(address _exchangeAddress) external onlyBappebti {
        require(exchanges[_exchangeAddress].isLicensed, "Exchange is not currently active or licensed.");
        exchanges[_exchangeAddress].isLicensed = false;
        
        emit LicenseRevoked(_exchangeAddress);
    }

    // Part 2: Real-Time Market Supervision (Data Privacy Compliant)
    // Licensed exchanges submit their daily transaction batch summary (Merkle Root)
    // This keeps consumer PII off-chain while keeping the audit trail tamper-proof
    function submitDailyTxHash(bytes32 _merkleRoot) external onlyLicensedExchange {
        exchanges[msg.sender].latestTxMerkleRoot = _merkleRoot;
        exchanges[msg.sender].lastSubmissionTimestamp = block.timestamp;
        
        emit TxHashSubmitted(msg.sender, _merkleRoot, block.timestamp);
    }

    // Helper Function for Auditing
    function getExchangeDetails(address _exchangeAddress) external view returns (
        string memory name,
        bool isLicensed,
        bytes32 latestTxMerkleRoot,
        uint256 lastSubmissionTimestamp
    ) {
        Exchange memory ex = exchanges[_exchangeAddress];
        return (ex.name, ex.isLicensed, ex.latestTxMerkleRoot, ex.lastSubmissionTimestamp);
    }
}