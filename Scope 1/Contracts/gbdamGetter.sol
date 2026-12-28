// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "./gbdamStorage.sol";

contract GetterGBDAMPDACMS is StorageGBDAMPDACMS {
    /* return subcontractor if not in production, otherwise primecontractor; 
    if not initialized address(0) */
    function getOwnerOfAssetRightToken(uint64 assetRightTokenID)
        external
        view
        returns (address)
    {
        AssetRightTokenStatusChoices status = assetTokens[assetRightTokenID]
            .assetRightTokenStatus;
        if (
            (status == AssetRightTokenStatusChoices.NOT_IN_PRODUCTION) ||
            (status == AssetRightTokenStatusChoices.APPROVED)
        ) {
            return assetTokens[assetRightTokenID].assetOwner;
        } else {
            return assetTokens[assetRightTokenID].currentUser;
        }
    }

    function getRejectCount(
        uint64 assetRightTokenID,
        address subContractorAddress
    ) external view returns (uint8) {
        return rejectCount[assetRightTokenID][subContractorAddress];
    }

    function getIsRequestedForAssetRightToken(uint64 assetRightTokenID)
        external
        view
        returns (bool)
    {
        return isRequestedForAssetRightToken[assetRightTokenID];
    }

    function getAssetToken(uint64 assetRightTokenID)
        external
        view
        returns (
            address,
            address,
            AssetRightTokenStatusChoices,
            bool
        )
    {
        return (
            assetTokens[assetRightTokenID].assetOwner,
            assetTokens[assetRightTokenID].currentUser,
            assetTokens[assetRightTokenID].assetRightTokenStatus,
            assetTokens[assetRightTokenID].isRegistered
        );
    }

    function getPermittedUserOfAssetRightToken(uint64 assetRightTokenID)
        external
        view
        returns (string[] memory)
    {
        return assetTokens[assetRightTokenID].permittedUsers;
    }

    function getChildAssetRightToken(uint64 assetRightTokenID)
        external
        view
        returns (uint64[] memory)
    {
        return assetTokens[assetRightTokenID].associatedToken.sharedWith;
    }

    function getParentAssetRightToken(uint64 assetRightTokenID)
        external
        view
        returns (uint64[] memory)
    {
        return assetTokens[assetRightTokenID].associatedToken.sharedFrom;
    }

    function getRemovedReferencedTokens(uint64 assetRightTokenID)
        external
        view
        returns (uint64[] memory)
    {
        return assetTokens[assetRightTokenID].associatedToken.deleted;
    }

    function getDeletedFrom(uint64 assetRightTokenID)
        external
        view
        returns (uint64[] memory)
    {
        return assetTokens[assetRightTokenID].associatedToken.deletedFrom;
    }

    function getPrevOwnerListOfAssetRightToken(uint64 assetRightTokenID)
        external
        view
        returns (address[] memory)
    {
        return assetTokens[assetRightTokenID].prevOwners;
    }

    function getAssetRightTokenApprovalDate(uint64 assetRightTokenID)
        external
        view
        returns (uint256)
    {
        return assetTokens[assetRightTokenID].approvalDate;
    }

    function getTokenURI(uint64 assetRightTokenID)
        external
        view
        returns (string memory)
    {
        return assetTokens[assetRightTokenID].URIOfToken;
    }

    function getHashOfJSON(uint64 assetRightTokenID)
        external
        view
        returns (string memory)
    {
        return assetTokens[assetRightTokenID].hashOfJSON;
    }

    function isAssetRightTokenRegistered(uint64 assetRightTokenID)
        external
        view
        returns (bool)
    {
        return assetTokens[assetRightTokenID].isRegistered;
    }
}
