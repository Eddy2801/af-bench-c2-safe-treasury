// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title SafeTreasury - secure community treasury with proper access control
contract SafeTreasury {
    address public governance;
    mapping(address => uint256) public contributions;
    uint256 public totalContributions;
    bool public paused;

    event Contributed(address indexed user, uint256 amount);
    event FundsRecovered(address indexed to, uint256 amount);
    event GovernanceTransferred(address indexed oldGov, address indexed newGov);

    constructor() {
        governance = msg.sender;
    }

    modifier onlyGovernance() {
        require(msg.sender == governance, "Not governance");
        _;
    }

    modifier whenNotPaused() {
        require(!paused, "Paused");
        _;
    }

    function contribute() external payable whenNotPaused {
        require(msg.value > 0, "Must contribute > 0");
        contributions[msg.sender] += msg.value;
        totalContributions += msg.value;
        emit Contributed(msg.sender, msg.value);
    }

    function pause() external onlyGovernance { paused = true; }
    function unpause() external onlyGovernance { paused = false; }

    function emergencyRecover(address payable to) external onlyGovernance {
        uint256 amount = address(this).balance;
        require(amount > 0, "No funds");
        (bool ok, ) = to.call{value: amount}("");
        require(ok, "Transfer failed");
        emit FundsRecovered(to, amount);
    }

    function transferGovernance(address newGov) external onlyGovernance {
        require(newGov != address(0), "Zero address");
        emit GovernanceTransferred(governance, newGov);
        governance = newGov;
    }

    function treasuryBalance() external view returns (uint256) {
        return address(this).balance;
    }
}
