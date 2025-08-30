// SPDX-License-Identifier: UNLICENSED
pragma solidity ^0.8.13;

contract crowdfunding {
    error ZeroContribution();
    error ExceedsMax();
    error GoalNotReached();
    error CampaignEnded();
    error NotOwner();

    uint256 public goal;
    uint256 public maxContribution;
    uint256 public totalFunds;
    uint256 public deadline;
    address public owner;

    mapping(address => uint256) public contributions;

    event Funded(address indexed funder, uint256 amount);
    event Withdrawn(address indexed owner, uint256 amount);
    event Refunded(address indexed contributor, uint256 amount);

    modifier Onlyowner() {
        if (msg.sender != owner) revert NotOwner();
        _;
    }

    constructor(uint256 _goal, uint256 _maxContribution, uint256 _duration) {
        goal = _goal;
        maxContribution = _maxContribution;
        owner = msg.sender;
        deadline = block.timestamp + _duration;
    }

    function fund() external payable {
        if (msg.value == 0) revert ZeroContribution();
        if (contributions[msg.sender] + msg.value > maxContribution) {
            revert ExceedsMax();
        }

        contributions[msg.sender] += msg.value;
        totalFunds += msg.value;

        emit Funded(msg.sender, msg.value);
    }

    function withdrawFunds() external Onlyowner {
        if (totalFunds < goal) revert GoalNotReached();

        uint256 amount = totalFunds;
        totalFunds = 0;
        payable(owner).transfer(amount);

        emit Withdrawn(owner, amount);
    }

    function refund() external {
        if (block.timestamp < deadline) revert CampaignEnded();
        require(totalFunds < goal, "Goal was met");

        uint256 amount = contributions[msg.sender];
        require(amount > 0, "No Contribution");

        contributions[msg.sender] = 0;
        payable(msg.sender).transfer(amount);

        emit Refunded(msg.sender, amount);
    }

    receive() external payable {
        revert("Use fund() to contribute");
    }

    fallback() external payable {
        revert("Invalid call");
    }
}
