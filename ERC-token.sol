
// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts/token/ERC20/ERC20.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Burnable.sol";
import "@openzeppelin/contracts/token/ERC20/extensions/ERC20Permit.sol";
import "@openzeppelin/contracts/access/Ownable.sol";

contract MuzzxToken is ERC20, ERC20Burnable, ERC20Permit, Ownable {

    // Global pause status
    bool public paused;

    // Stores whether an address is frozen
    mapping(address => bool) public frozen;

    // Constructor: Sets token details, permit domain, and owner
    constructor()
        ERC20("Muzzamil Token", "MUZX")
        ERC20Permit("Muzzamil Token")
        Ownable(msg.sender)
    {}

    // Creates new tokens (only owner)
    function mint(address to, uint256 amount) external onlyOwner {
        _mint(to, amount * 10 ** decimals());
    }

    // Pauses all token transfers (only owner)
    function pause() external onlyOwner {
        require(!paused, "Token already paused");
        paused = true;
    }

    // Resumes all token transfers (only owner)
    function unpause() external onlyOwner {
        require(paused, "Token is not paused");
        paused = false;
    }

    // Freezes a wallet to prevent it from spending tokens (only owner)
    function freeze(address account) external onlyOwner {
        require(!frozen[account], "Wallet already frozen");
        frozen[account] = true;
    }

    // Unfreezes a wallet to restore its transfer permissions (only owner)
    function unfreeze(address account) external onlyOwner {
        require(frozen[account], "Wallet is not frozen");
        frozen[account] = false;
    }

    // Checks restrictions before updating token balances
    function _update(
        address from,
        address to,
        uint256 value
    ) internal override {

        // Global pause blocks transfers, minting, and burning
        require(!paused, "Token transfers are paused");

        // Frozen wallets cannot send or burn tokens
        if (from != address(0)) {
            require(!frozen[from], "Sender wallet is frozen");
        }

        super._update(from, to, value);
    }
}
