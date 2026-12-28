// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "./gbdamStorage.sol";
import "./gbdamSetter.sol";
import "./gbdamGetter.sol";
import "@openzeppelin/contracts-upgradeable/proxy/utils/Initializable.sol";

contract Main is StorageGBDAMPDACMS, GetterGBDAMPDACMS, SetterGBDAMPDACMS {
    function initialize() external initializer {
        __ERC1155_init("");
        __Ownable_init();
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
