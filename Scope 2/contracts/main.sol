// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "./gbdamStorage.sol";
import "./gbdamSetter.sol";
import "./gbdamGetter.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

contract Main is StorageGBDAMPDACMS, GetterGBDAMPDACMS, SetterGBDAMPDACMS {
    // acts as constractor
    function initialize(address _scope1Address) external initializer {
        __ERC1155_init(""); // uri for erc1155 token
        __Ownable_init();

        require(
            _scope1Address != address(0),
            "Scope 1 address is a zero address."
        );

        scope1Address = _scope1Address;
    }

    function setURI(string memory newuri) external onlyOwner {
        _setURI(newuri);
    }

    function pause() external onlyOwner {
        _pause();
    }

    function unpause() external onlyOwner {
        _unpause();
    }
}
