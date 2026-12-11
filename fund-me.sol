// SPDX-License-Identifier: MIT
pragma solidity >=0.8.2 <0.9.0;

contract FundMe {
    // Mapping to store how much each address has funded
    mapping(address => uint256) public addressToAmountFunded;

    // Array to keep track of all unique funders
    address[] public funders;

    // Function to deposit funds into the contract
    function deposit() public payable {
        // require condition: message value must be greater than 0.1 Ether (expressed in wei)
        require(msg.value > 0.01 ether, "You need to spend at least 0.1 ETH!");

        // Update the mapping with the sender's contribution
        addressToAmountFunded[msg.sender] += msg.value;

        // Add the sender to the funders list if they haven't funded yet (optional tracking)
        funders.push(msg.sender);
    }

    // Function to get the contract's total balance
    function getBalance() public view returns (uint256) {
        return address(this).balance;
    }
}
