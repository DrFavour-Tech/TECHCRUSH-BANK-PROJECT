// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

contract forLoop {
    struct Accounts {
        string name;
        address accountAddress;
        uint256 balance;
        bool accountExists;
    }

    // Public array of stored account records. Solidity auto-generates a getter
    // allowing external callers to access each stored Accounts struct by index.
    Accounts[] public accounts;

    function addMultipleAccounts(string[] memory _names) public {
        // Add an account entry for each provided name using the caller's address.
        // This batch helper is useful when all accounts share the same sender.
        for (uint256 i = 0; i < _names.length; i++) {
            accounts.push(Accounts({
                name: _names[i],
                accountAddress: msg.sender,
                balance: 0,
                accountExists: true
            }));
        }
    }

    function addMultipleAccounts(
        string[] memory names,
        address[] memory addresses,
        uint256[] memory balances,
        bool[] memory accountExists
    ) public {
        // All input arrays must have the same length to keep account data aligned.
        require(names.length == balances.length, "Names and balances arrays must be of the same length");
        require(balances.length == addresses.length, "Balances and addresses arrays must be of the same length");
        require(addresses.length == accountExists.length, "Addresses and accountExists arrays must be of the same length");

        // Create a new account struct for each index and append it to storage.
        for (uint256 i = 0; i < names.length; i++) {
            accounts.push(Accounts({
                name: names[i],
                accountAddress: addresses[i],
                balance: balances[i],
                accountExists: accountExists[i]
            }));
        }
    }
}
