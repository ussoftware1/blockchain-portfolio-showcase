// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title PredictionMarketLite
/// @notice Lightweight binary prediction market demo with ETH stakes and proportional payouts.
/// @dev Demonstration contract. Not audited for production use.
contract PredictionMarketLite {
    enum Side {
        Yes,
        No
    }

    struct Market {
        bytes32 questionHash;
        uint64 closeTime;
        bool resolved;
        Side winningSide;
        uint256 yesPool;
        uint256 noPool;
    }

    address public immutable owner;
    uint256 private _locked;
    Market[] private _markets;

    mapping(uint256 => mapping(address => uint256)) public yesStake;
    mapping(uint256 => mapping(address => uint256)) public noStake;
    mapping(uint256 => mapping(address => bool)) public claimed;

    event MarketCreated(uint256 indexed marketId, bytes32 questionHash, uint64 closeTime);
    event PositionBought(uint256 indexed marketId, address indexed trader, Side side, uint256 amount);
    event MarketResolved(uint256 indexed marketId, Side winningSide);
    event Claimed(uint256 indexed marketId, address indexed trader, uint256 amount);

    modifier onlyOwner() {
        require(msg.sender == owner, "Only owner");
        _;
    }

    modifier nonReentrant() {
        require(_locked == 0, "Reentrant call");
        _locked = 1;
        _;
        _locked = 0;
    }

    constructor() {
        owner = msg.sender;
    }

    function marketCount() external view returns (uint256) {
        return _markets.length;
    }

    function getMarket(uint256 marketId)
        external
        view
        returns (
            bytes32 questionHash,
            uint64 closeTime,
            bool resolved,
            Side winningSide,
            uint256 yesPool,
            uint256 noPool
        )
    {
        require(marketId < _markets.length, "Invalid market");
        Market storage market = _markets[marketId];
        return (
            market.questionHash,
            market.closeTime,
            market.resolved,
            market.winningSide,
            market.yesPool,
            market.noPool
        );
    }

    function createMarket(bytes32 questionHash, uint64 closeTime) external onlyOwner returns (uint256 marketId) {
        require(questionHash != bytes32(0), "Empty question");
        require(closeTime > block.timestamp, "Close time in past");

        marketId = _markets.length;
        _markets.push(
            Market({
                questionHash: questionHash,
                closeTime: closeTime,
                resolved: false,
                winningSide: Side.Yes,
                yesPool: 0,
                noPool: 0
            })
        );

        emit MarketCreated(marketId, questionHash, closeTime);
    }

    function buy(uint256 marketId, Side side) external payable {
        require(marketId < _markets.length, "Invalid market");
        require(msg.value > 0, "Zero stake");

        Market storage market = _markets[marketId];
        require(block.timestamp < market.closeTime, "Market closed");
        require(!market.resolved, "Market resolved");

        if (side == Side.Yes) {
            yesStake[marketId][msg.sender] += msg.value;
            market.yesPool += msg.value;
        } else {
            noStake[marketId][msg.sender] += msg.value;
            market.noPool += msg.value;
        }

        emit PositionBought(marketId, msg.sender, side, msg.value);
    }

    function resolve(uint256 marketId, Side winningSide) external onlyOwner {
        require(marketId < _markets.length, "Invalid market");

        Market storage market = _markets[marketId];
        require(block.timestamp >= market.closeTime, "Market still open");
        require(!market.resolved, "Already resolved");

        market.resolved = true;
        market.winningSide = winningSide;

        emit MarketResolved(marketId, winningSide);
    }

    function claim(uint256 marketId) external nonReentrant {
        require(marketId < _markets.length, "Invalid market");

        Market storage market = _markets[marketId];
        require(market.resolved, "Not resolved");
        require(!claimed[marketId][msg.sender], "Already claimed");

        uint256 winningStake;
        uint256 winningPool;
        uint256 totalPool = market.yesPool + market.noPool;

        if (market.winningSide == Side.Yes) {
            winningStake = yesStake[marketId][msg.sender];
            winningPool = market.yesPool;
        } else {
            winningStake = noStake[marketId][msg.sender];
            winningPool = market.noPool;
        }

        require(winningStake > 0, "No winning stake");
        require(winningPool > 0, "No winning pool");

        claimed[marketId][msg.sender] = true;

        uint256 payout = (winningStake * totalPool) / winningPool;
        (bool ok, ) = msg.sender.call{value: payout}("");
        require(ok, "Transfer failed");

        emit Claimed(marketId, msg.sender, payout);
    }
}
