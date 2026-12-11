
 // SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";

// VERSION 1
contract MyContractV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {

    uint256 public number;

    function initialize() public initializer {
        __Ownable_init(msg.sender);
        __UUPSUpgradeable_init();
    }

    function setNumber(uint256 _number) public {
        number = _number;
    }

    function getVersion() public pure virtual returns (string memory) {
        return "Version 1";
    }

    // Only owner can authorize upgrades
    function _authorizeUpgrade(address newImplementation)
        internal
        override
        onlyOwner
    {}
}

// VERSION 2
contract MyContractV2 is MyContractV1 {

    function getVersion() public pure override returns (string memory) {
        return "Version 2";
    }

    // New function added in V2
    function doubleNumber() public {
        number = number * 2;
    }
}
