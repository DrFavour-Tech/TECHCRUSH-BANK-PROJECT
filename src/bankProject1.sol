// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

contract bankProject1 {
    // Custom error thrown when the deposited amount is less than the required fee.
    error FEE_TOO_LOW(uint256 sent);

    // Owner of the bank, set once at deployment and never changed.
    address public immutable BANK_OWNER;

    // Flat fee charged on every deposit: 0.01 ETH.
    uint256 public constant FEE = 1e16;

    // Total amount of ETH held in the bank after fees are deducted.
    uint256 public totalDeposits;

    // Account data structure for each user.
    struct Accounts {
        string name;
        address accountAddress;
        uint256 balance;
        bool accountExists;
    }

    // Mapping from user wallet address to its account record.
    mapping(address => Accounts) public accounts;

    // Initialize the contract with the bank owner's address.
    constructor(address _bankOwner) {
        BANK_OWNER = _bankOwner;
    }

    // Deposit ETH to the sender's account, after charging the fixed fee.
    function deposit() public payable {
        if (msg.value < FEE) {
            revert FEE_TOO_LOW(msg.value);
        }
        accounts[msg.sender].balance += msg.value - FEE;
        totalDeposits += msg.value - FEE;
    }

    // Withdraw ETH from the sender's account if sufficient balance exists.
    function withdraw(uint amount) public {
        require(accounts[msg.sender].balance >= amount, "Insufficient balance");
        accounts[msg.sender].balance -= amount;
        (bool success, ) = payable(msg.sender).call{value: amount}("");
        require(success, "ETH transfer failed");
    }

    // Return the current ETH balance for the calling account.
    function getBalance() public view returns (uint) {
        return accounts[msg.sender].balance;
    }

    // Create a new account for the sender with the specified name. Each address can only have one account.
    function createAccount(string memory _name) public {
        require(!accounts[msg.sender].accountExists, "Account already exists");
        accounts[msg.sender] = Accounts({
            name: _name,
            accountAddress: msg.sender,
            balance: 0,
            accountExists: true
        });
    }

    // Transfer ETH from the sender's bank account to another existing account.
    // The sender must have enough balance, and the recipient must already have an account.
    function transfer(address recipient, uint amount) public {
        require(accounts[msg.sender].balance >= amount, "Insufficient balance");
        require(accounts[recipient].accountExists, "Recipient account does not exist");
        accounts[msg.sender].balance -= amount;
        accounts[recipient].balance += amount;
    }

    // Close the caller's account and refund any remaining balance to the caller.
    // The account is removed from storage before the refund is sent.
    function closeAccount() public {
        require(accounts[msg.sender].accountExists, "Account does not exist");
        uint balance = accounts[msg.sender].balance;
        delete accounts[msg.sender];
        if (balance > 0) {
            (bool success, ) = payable(msg.sender).call{value: balance}("");
            require(success, "ETH transfer failed");
        }
    }
}