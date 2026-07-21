// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

import {Test, console} from "forge-std/Test.sol";
import {PaymentLink} from "../src/PaymentLink.sol";

contract PaymentLinkTest is Test {
    PaymentLink public link;
    address merchant = makeAddr("merchant");
    address payer = makeAddr("payer");

    function setUp() public {
        link = new PaymentLink();
        vm.deal(payer, 10 ether);
    }

    function test_CreatePayment() public {
        vm.prank(merchant);
        uint256 id = link.createPayment(1 ether, "Invoice #1");
        PaymentLink.Payment memory p = link.getPayment(id);
        assertEq(p.merchant, merchant);
        assertEq(p.amount, 1 ether);
        assertEq(uint256(p.status), uint256(PaymentLink.Status.Pending));
    }

    function test_PaySuccess() public {
        vm.prank(merchant);
        uint256 id = link.createPayment(1 ether, "Invoice #1");
        uint256 merchantBalanceBefore = merchant.balance;
        vm.prank(payer);
        link.pay{value: 1 ether}(id);
        PaymentLink.Payment memory p = link.getPayment(id);
        assertEq(uint256(p.status), uint256(PaymentLink.Status.Paid));
        assertEq(p.payer, payer);
        assertEq(merchant.balance, merchantBalanceBefore + 1 ether);
    }

    function test_RevertWhen_WrongAmount() public {
        vm.prank(merchant);
        uint256 id = link.createPayment(1 ether, "Invoice #1");
        vm.prank(payer);
        vm.expectRevert(PaymentLink.IncorrectAmountSent.selector);
        link.pay{value: 0.5 ether}(id);
    }

    function test_RevertWhen_PayTwice() public {
        vm.prank(merchant);
        uint256 id = link.createPayment(1 ether, "Invoice #1");
        vm.prank(payer);
        link.pay{value: 1 ether}(id);
        vm.prank(payer);
        vm.expectRevert(PaymentLink.PaymentNotPending.selector);
        link.pay{value: 1 ether}(id);
    }

    function test_CancelPayment() public {
        vm.prank(merchant);
        uint256 id = link.createPayment(1 ether, "Invoice #1");
        vm.prank(merchant);
        link.cancelPayment(id);
        PaymentLink.Payment memory p = link.getPayment(id);
        assertEq(uint256(p.status), uint256(PaymentLink.Status.Cancelled));
    }

    function test_RevertWhen_NotMerchantCancels() public {
        vm.prank(merchant);
        uint256 id = link.createPayment(1 ether, "Invoice #1");
        vm.prank(payer);
        vm.expectRevert(PaymentLink.NotMerchant.selector);
        link.cancelPayment(id);
    }

    function test_RevertWhen_ZeroAmount() public {
        vm.prank(merchant);
        vm.expectRevert(PaymentLink.InvalidAmount.selector);
        link.createPayment(0, "Invalid");
    }
}
