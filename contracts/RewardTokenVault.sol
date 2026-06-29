// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title DemoToken
/// @notice Minimal ERC20-style token for portfolio testing only.
contract DemoToken {
    string public name = "Demo Portfolio Token";
    string public symbol = "DPT";
    uint8 public decimals = 18;
    uint256 public totalSupply;
    address public immutable minter;

    mapping(address => uint256) public balanceOf;
    mapping(address => mapping(address => uint256)) public allowance;

    event Transfer(address indexed from, address indexed to, uint256 amount);
    event Approval(address indexed owner, address indexed spender, uint256 amount);

    constructor() {
        minter = msg.sender;
    }

    function mint(address to, uint256 amount) external {
        require(msg.sender == minter, "Only minter");
        require(to != address(0), "Invalid recipient");

        totalSupply += amount;
        balanceOf[to] += amount;

        emit Transfer(address(0), to, amount);
    }

    function approve(address spender, uint256 amount) external returns (bool) {
        require(spender != address(0), "Invalid spender");

        allowance[msg.sender][spender] = amount;

        emit Approval(msg.sender, spender, amount);
        return true;
    }

    function transfer(address to, uint256 amount) external returns (bool) {
        _transfer(msg.sender, to, amount);
        return true;
    }

    function transferFrom(address from, address to, uint256 amount) external returns (bool) {
        uint256 approved = allowance[from][msg.sender];
        require(approved >= amount, "Allowance too low");

        allowance[from][msg.sender] = approved - amount;
        _transfer(from, to, amount);

        return true;
    }

    function _transfer(address from, address to, uint256 amount) internal {
        require(to != address(0), "Invalid recipient");
        require(balanceOf[from] >= amount, "Balance too low");

        balanceOf[from] -= amount;
        balanceOf[to] += amount;

        emit Transfer(from, to, amount);
    }
}

/// @title RewardTokenVault
/// @notice Simple token vault with time-based lock accounting.
/// @dev Demonstration contract. Not audited for production use.
contract RewardTokenVault {
    DemoToken public immutable token;

    struct Deposit {
        uint256 amount;
        uint64 unlockTime;
        bool withdrawn;
    }

    mapping(address => Deposit[]) private _deposits;

    event Deposited(address indexed user, uint256 indexed depositId, uint256 amount, uint64 unlockTime);
    event Withdrawn(address indexed user, uint256 indexed depositId, uint256 amount);

    constructor(DemoToken token_) {
        token = token_;
    }

    function deposit(uint256 amount, uint64 lockSeconds) external returns (uint256 depositId) {
        require(amount > 0, "Zero amount");
        require(lockSeconds > 0, "Zero lock");

        depositId = _deposits[msg.sender].length;
        uint64 unlockTime = uint64(block.timestamp + lockSeconds);

        _deposits[msg.sender].push(
            Deposit({
                amount: amount,
                unlockTime: unlockTime,
                withdrawn: false
            })
        );

        require(token.transferFrom(msg.sender, address(this), amount), "Transfer failed");

        emit Deposited(msg.sender, depositId, amount, unlockTime);
    }

    function getDeposit(address user, uint256 depositId)
        external
        view
        returns (uint256 amount, uint64 unlockTime, bool withdrawn)
    {
        require(depositId < _deposits[user].length, "Invalid deposit");
        Deposit storage userDeposit = _deposits[user][depositId];

        return (userDeposit.amount, userDeposit.unlockTime, userDeposit.withdrawn);
    }

    function depositCount(address user) external view returns (uint256) {
        return _deposits[user].length;
    }

    function withdraw(uint256 depositId) external {
        require(depositId < _deposits[msg.sender].length, "Invalid deposit");

        Deposit storage userDeposit = _deposits[msg.sender][depositId];
        require(!userDeposit.withdrawn, "Already withdrawn");
        require(block.timestamp >= userDeposit.unlockTime, "Still locked");

        userDeposit.withdrawn = true;

        require(token.transfer(msg.sender, userDeposit.amount), "Transfer failed");

        emit Withdrawn(msg.sender, depositId, userDeposit.amount);
    }
}
