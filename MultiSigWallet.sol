
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract MultiSigWallet {

    address[] public owners;

    uint256 public requiredApprovals;

    struct Transaction {
        address to;
        uint256 value;
        bytes data;
        bool executed;
        uint256 approvalCount;
    }

    Transaction[] public transactions;

    mapping(address => bool) public isOwner;

    mapping(uint256 => mapping(address => bool)) public approved;

    event TransactionSubmitted(
        uint256 indexed txId,
        address indexed owner,
        address to,
        uint256 value
    );

    event TransactionApproved(
        uint256 indexed txId,
        address indexed owner
    );

    event TransactionExecuted(uint256 indexed txId);

    constructor(address[] memory _owners, uint256 _requiredApprovals) {

        require(_owners.length > 0, "Owners required");

        require(
            _requiredApprovals > 0 &&
            _requiredApprovals <= _owners.length,
            "Invalid approval count"
        );

        for (uint256 i = 0; i < _owners.length; i++) {

            address owner = _owners[i];

            require(owner != address(0), "Invalid owner");
            require(!isOwner[owner], "Duplicate owner");

            isOwner[owner] = true;
            owners.push(owner);
        }

        requiredApprovals = _requiredApprovals;
    }

    modifier onlyOwner() {
        require(isOwner[msg.sender], "Not an owner");
        _;
    }

    // Receive ETH
    receive() external payable {}

    // Submit a transaction
    function submitTransaction(
        address _to,
        uint256 _value,
        bytes memory _data
    ) public onlyOwner {

        uint256 txId = transactions.length;

        transactions.push(
            Transaction({
                to: _to,
                value: _value,
                data: _data,
                executed: false,
                approvalCount: 0
            })
        );

        emit TransactionSubmitted(
            txId,
            msg.sender,
            _to,
            _value
        );
    }

    // Approve a transaction
    function approveTransaction(uint256 _txId)
        public
        onlyOwner
    {
        require(_txId < transactions.length, "Invalid transaction");

        Transaction storage txn = transactions[_txId];

        require(!txn.executed, "Already executed");
        require(!approved[_txId][msg.sender], "Already approved");

        approved[_txId][msg.sender] = true;

        txn.approvalCount++;

        emit TransactionApproved(_txId, msg.sender);
    }

    // Execute transaction after required approvals
    function executeTransaction(uint256 _txId)
        public
        onlyOwner
    {
        require(_txId < transactions.length, "Invalid transaction");

        Transaction storage txn = transactions[_txId];

        require(!txn.executed, "Already executed");

        require(
            txn.approvalCount >= requiredApprovals,
            "Not enough approvals"
        );

        txn.executed = true;

        (bool success, ) = txn.to.call{value: txn.value}(txn.data);

        require(success, "Transaction failed");

        emit TransactionExecuted(_txId);
    }

    // Check transaction details
    function getTransaction(uint256 _txId)
        public
        view
        returns (
            address to,
            uint256 value,
            bool executed,
            uint256 approvalCount
        )
    {
        Transaction memory txn = transactions[_txId];

        return (
            txn.to,
            txn.value,
            txn.executed,
            txn.approvalCount
        );
    }

    // Get all owners
    function getOwners() public view returns (address[] memory) {
        return owners;
    }
}
