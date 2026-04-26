// SPDX-License-Identifier: MIT
pragma solidity 0.8.33;

import "forge-std/Test.sol";
import "../src/bankProject1.sol";
import "forge-std/console.sol";

contract bankProject1Test is Test {
    bankProject1 private bank;

    function setUp() public {
        // Deploy the bank contract with the test contract as the owner.
        bank = new bankProject1(address(this));
    }

    function testDeposit() public {
        address ola = address(0x1);
        uint256 depositAmount = 2e16; // 0.02 ETH

        vm.startPrank(ola);
        vm.deal(ola, depositAmount);
        bank.deposit{value: depositAmount}();

        uint256 expectedBalance = depositAmount - bank.FEE();
        assertEq(bank.getBalance(), expectedBalance, "Balance should reflect the deposited amount minus the fee");
        vm.stopPrank();
    }

    function testDepositWithInsufficientFee() public {
        address ola = address(0x2);
        uint256 insufficientAmount = 5e15; // 0.005 ETH, which is less than the 0.01 ETH fee

        hoax(ola, insufficientAmount);
        vm.expectRevert(abi.encodeWithSelector(bankProject1.FEE_TOO_LOW.selector, insufficientAmount));
        bank.deposit{value: insufficientAmount}();
    }

    function testWithdraw() public {
        address ola = address(0x3);
        uint256 depositAmount = 2e16; // 0.02 ETH
        uint256 withdrawAmount = 1e16; // 0.01 ETH

        vm.startPrank(ola       );
        vm.deal(ola, depositAmount);
        bank.deposit{value: depositAmount}();
        bank.withdraw(withdrawAmount);

        uint256 expectedBalance = depositAmount - bank.FEE() - withdrawAmount;
        assertEq(bank.getBalance(), expectedBalance, "Balance should reflect the withdrawal");
        vm.stopPrank();
    }

    function testWithdrawWithInsufficientBalance() public {
        address ola = address(0x4);
        uint256 depositAmount = 1e16; // 0.01 ETH
        uint256 excessiveWithdrawAmount = 2e16; // 0.02 ETH, which is more than the balance after fee

        hoax(ola, depositAmount);
        bank.deposit{value: depositAmount}();

        vm.prank(ola);
        vm.expectRevert("Insufficient balance");
        bank.withdraw(excessiveWithdrawAmount);
    }

    function testTransferBetweenUsers() public {
        address ola = address(0x5);
        address favour = address(0x6);
        uint256 depositAmount = 2e16; // 0.02 ETH
        uint256 transferAmount = 1e16; // 0.01 ETH

        hoax(ola, depositAmount);
        bank.deposit{value: depositAmount}();

        vm.prank(favour);
        bank.createAccount("Favour");

        vm.prank(ola);
        bank.transfer(favour, transferAmount);

        vm.prank(ola);
        assertEq(bank.getBalance(), depositAmount - bank.FEE() - transferAmount, "Ola balance should decrease after transfer");

        vm.prank(favour);
        assertEq(bank.getBalance(), transferAmount, "Favour should receive the transferred ETH");
    }
}