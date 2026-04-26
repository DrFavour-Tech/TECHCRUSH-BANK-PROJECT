// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import {Test} from "forge-std/Test.sol";
import {forLoop} from "../src/forLoop.sol";
import {console} from "forge-std/console.sol";

contract forLoopTest is Test {
    forLoop private loopContract;

    address ola = makeAddr("ola");
    address favour = makeAddr("favour");
    address victor = makeAddr("victor");

    function setUp() public {
        // Deploy a fresh contract before every test.
        loopContract = new forLoop();
    }

    function testAddMultipleAccounts() public {
        // Prepare a batch of account data for the contract call.
        string[] memory names = new string[](3);
        names[0] = "ola";
        names[1] = "favour";
        names[2] = "victor";

        uint256[] memory balances = new uint256[](3);
        balances[0] = 100;
        balances[1] = 200;
        balances[2] = 300;

        address[] memory addresses = new address[](3);
        addresses[0] = ola;
        addresses[1] = favour;
        addresses[2] = victor;

        bool[] memory accountExists = new bool[](3);
        accountExists[0] = true;
        accountExists[1] = true;
        accountExists[2] = true;

        // Use the deployed instance, not the contract type.
        loopContract.addMultipleAccounts(names, addresses, balances, accountExists);

        // Verify the stored account names match the input.
        (string memory name0,,,) = loopContract.accounts(0);
        (string memory name1,,,) = loopContract.accounts(1);
        (string memory name2,,,) = loopContract.accounts(2);

        assertEq(name0, "ola", "First account name should be 'ola'");
        assertEq(name1, "favour", "Second account name should be 'favour'");
        assertEq(name2, "victor", "Third account name should be 'victor'");

        console.log("All accounts added successfully with correct names.");
    }
}
