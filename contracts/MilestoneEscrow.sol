// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title MilestoneEscrow
/// @notice Simple milestone-based escrow contract for a client/contractor payment workflow.
/// @dev Demonstration contract. Not audited for production use.
contract MilestoneEscrow {
    address public immutable client;
    address public immutable contractor;

    struct Milestone {
        uint256 amount;
        bytes32 descriptionHash;
        bool approved;
        bool released;
    }

    Milestone[] private _milestones;

    event MilestoneApproved(uint256 indexed milestoneId, uint256 amount);
    event MilestoneReleased(uint256 indexed milestoneId, address indexed contractor, uint256 amount);

    modifier onlyClient() {
        require(msg.sender == client, "Only client");
        _;
    }

    constructor(
        address contractor_,
        uint256[] memory amounts_,
        bytes32[] memory descriptionHashes_
    ) payable {
        require(contractor_ != address(0), "Invalid contractor");
        require(amounts_.length > 0, "No milestones");
        require(amounts_.length == descriptionHashes_.length, "Array mismatch");

        client = msg.sender;
        contractor = contractor_;

        uint256 totalRequired;
        for (uint256 i = 0; i < amounts_.length; i++) {
            require(amounts_[i] > 0, "Zero amount");
            totalRequired += amounts_[i];
            _milestones.push(
                Milestone({
                    amount: amounts_[i],
                    descriptionHash: descriptionHashes_[i],
                    approved: false,
                    released: false
                })
            );
        }

        require(msg.value == totalRequired, "Escrow funding mismatch");
    }

    function milestoneCount() external view returns (uint256) {
        return _milestones.length;
    }

    function getMilestone(uint256 milestoneId)
        external
        view
        returns (uint256 amount, bytes32 descriptionHash, bool approved, bool released)
    {
        require(milestoneId < _milestones.length, "Invalid milestone");
        Milestone storage milestone = _milestones[milestoneId];
        return (
            milestone.amount,
            milestone.descriptionHash,
            milestone.approved,
            milestone.released
        );
    }

    function approveMilestone(uint256 milestoneId) external onlyClient {
        require(milestoneId < _milestones.length, "Invalid milestone");
        Milestone storage milestone = _milestones[milestoneId];
        require(!milestone.approved, "Already approved");
        require(!milestone.released, "Already released");

        milestone.approved = true;
        emit MilestoneApproved(milestoneId, milestone.amount);
    }

    function releaseMilestone(uint256 milestoneId) external onlyClient {
        require(milestoneId < _milestones.length, "Invalid milestone");
        Milestone storage milestone = _milestones[milestoneId];

        require(milestone.approved, "Not approved");
        require(!milestone.released, "Already released");

        milestone.released = true;

        (bool ok, ) = contractor.call{value: milestone.amount}("");
        require(ok, "Transfer failed");

        emit MilestoneReleased(milestoneId, contractor, milestone.amount);
    }
}
