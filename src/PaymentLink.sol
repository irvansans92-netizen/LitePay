// SPDX-License-Identifier: MIT
pragma solidity ^0.8.19;

contract PaymentLink {
    enum Status {
        Pending,
        Paid,
        Cancelled
    }

    struct Payment {
        address merchant;
        address payer;
        uint256 amount;
        string description;
        uint256 createdAt;
        uint256 paidAt;
        Status status;
    }

    uint256 public nextPaymentId;
    mapping(uint256 => Payment) public payments;

    event PaymentCreated(uint256 indexed paymentId, address indexed merchant, uint256 amount, string description);
    event PaymentReceived(uint256 indexed paymentId, address indexed payer, uint256 amount);
    event PaymentCancelled(uint256 indexed paymentId);

    error InvalidAmount();
    error PaymentNotPending();
    error IncorrectAmountSent();
    error NotMerchant();
    error TransferFailed();

    function createPayment(uint256 amount, string calldata description) external returns (uint256 paymentId) {
        if (amount == 0) revert InvalidAmount();
        paymentId = nextPaymentId++;
        payments[paymentId] = Payment({
            merchant: msg.sender,
            payer: address(0),
            amount: amount,
            description: description,
            createdAt: block.timestamp,
            paidAt: 0,
            status: Status.Pending
        });
        emit PaymentCreated(paymentId, msg.sender, amount, description);
    }

    function pay(uint256 paymentId) external payable {
        Payment storage p = payments[paymentId];
        if (p.status != Status.Pending) revert PaymentNotPending();
        if (msg.value != p.amount) revert IncorrectAmountSent();
        p.payer = msg.sender;
        p.paidAt = block.timestamp;
        p.status = Status.Paid;
        (bool success, ) = payable(p.merchant).call{value: msg.value}("");
        if (!success) revert TransferFailed();
        emit PaymentReceived(paymentId, msg.sender, msg.value);
    }

    function cancelPayment(uint256 paymentId) external {
        Payment storage p = payments[paymentId];
        if (msg.sender != p.merchant) revert NotMerchant();
        if (p.status != Status.Pending) revert PaymentNotPending();
        p.status = Status.Cancelled;
        emit PaymentCancelled(paymentId);
    }

    function getPayment(uint256 paymentId) external view returns (Payment memory) {
        return payments[paymentId];
    }
}
