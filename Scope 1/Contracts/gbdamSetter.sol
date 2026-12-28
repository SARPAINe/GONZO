// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "@openzeppelin/contracts-upgradeable/token/ERC1155/ERC1155Upgradeable.sol";
import "@openzeppelin/contracts-upgradeable/access/OwnableUpgradeable.sol";
import "./gbdamStorage.sol";
import "@openzeppelin/contracts-upgradeable/security/PausableUpgradeable.sol";

contract SetterGBDAMPDACMS is
    Initializable,
    ERC1155Upgradeable,
    OwnableUpgradeable,
    PausableUpgradeable,
    StorageGBDAMPDACMS
{
    /* initilize asset right token
    add subcontractor
    add permitted user */
    function initAssetRightToken(
        uint64 assetRightTokenID,
        address primeContractorAddress,
        address subContractorAddress,
        string[] calldata permittedUsers
    )
        external
        isSenderTheOwner(primeContractorAddress)
        isAssetRightTokenRequested(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        whenNotPaused
    {
        _initializeAssetRightToken(assetRightTokenID, primeContractorAddress);
        _addSubContractor(assetRightTokenID, subContractorAddress);
        addPermittedUser(assetRightTokenID, permittedUsers);
    }

    // push Asset Right Token IDs which are refered with the current token.
    function addSharedFrom(uint64 assetRightTokenID, uint64[] calldata tokenIDs)
        external
        isOwnerOfAssetRightToken(assetRightTokenID)
        whenNotPaused
    {
        require(
            assetTokens[assetRightTokenID].associatedToken.sharedFrom.length +
                tokenIDs.length <
                101,
            "Referenced tokenlist is too large!!"
        );

        for (uint16 index = 0; index < tokenIDs.length; index++) {
            require(
                isRequestedForAssetRightToken[tokenIDs[index]],
                "The referred token is not initialized yet!"
            );

            require(
                !(assetRightTokenID == tokenIDs[index]),
                "A token can not refer itself."
            );

            assetTokens[assetRightTokenID].associatedToken.sharedFrom.push(
                tokenIDs[index]
            );
            assetTokens[tokenIDs[index]].associatedToken.sharedWith.push(
                assetRightTokenID
            );
        }

        emit AddedSharedFrom(
            assetRightTokenID,
            tokenIDs,
            "Added referenced tokens."
        );
    }

    /* delete assetRightToken IDs from sharedFrom and sharedWith
     also include in deleted and deletedFrom.  */
    function deleteAssetRightTokenFromSharedFrom(
        uint64 assetRightTokenID,
        uint64 tokenID
    ) external isOwnerOfAssetRightToken(assetRightTokenID) whenNotPaused {
        bool matched = false;
        uint256 childTokenSharedWithLength = assetTokens[tokenID]
            .associatedToken
            .sharedWith
            .length;
        for (uint16 index = 0; index < childTokenSharedWithLength; index++) {
            if (
                assetRightTokenID ==
                assetTokens[tokenID].associatedToken.sharedWith[index]
            ) {
                matched = true;

                assetTokens[tokenID].associatedToken.sharedWith[
                    index
                ] = assetTokens[tokenID].associatedToken.sharedWith[
                    childTokenSharedWithLength - 1
                ];
                assetTokens[tokenID].associatedToken.sharedWith.pop();
                break;
            }
        }

        /* If the tokenID is not in sharedWith we assume it will not be in sharedFrom */
        if (!matched) {
            revert("Referenced token not found!");
        }

        uint256 sharedFromLength = assetTokens[assetRightTokenID]
            .associatedToken
            .sharedFrom
            .length;
        for (uint16 index = 0; index < sharedFromLength; index++) {
            if (
                tokenID ==
                assetTokens[assetRightTokenID].associatedToken.sharedFrom[index]
            ) {
                assetTokens[assetRightTokenID].associatedToken.sharedFrom[
                        index
                    ] = assetTokens[assetRightTokenID]
                    .associatedToken
                    .sharedFrom[sharedFromLength - 1];
                assetTokens[assetRightTokenID].associatedToken.sharedFrom.pop();
                break;
            }
        }

        assetTokens[assetRightTokenID].associatedToken.deleted.push(tokenID);
        assetTokens[tokenID].associatedToken.deletedFrom.push(
            assetRightTokenID
        );

        emit DeletedAssetRightTokenFromSharedFrom(
            assetRightTokenID,
            tokenID,
            "Removed referenced token."
        );
    }

    // reject asset right token approval request
    // one can reject oneself
    function rejectApprovalRequestOfAssetRightToken(uint64 assetRightTokenID)
        external
        isOwnerOfAssetRightToken(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        whenNotPaused
    {
        address subContractor = assetTokens[assetRightTokenID].currentUser;
        rejectCount[assetRightTokenID][subContractor]++;
        _setAssetTokenStatusInProduction(assetRightTokenID);

        emit ChangeOfStatus(
            msg.sender,
            "Approval Request rejected. Status Changed to In production."
        );
    }

    function approveAssetRightToken(
        uint64 assetRightTokenID,
        string calldata URIOfToken,
        string calldata hashOfJSON
    )
        external
        isOwnerOfAssetRightToken(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        whenNotPaused
    {
        assetTokens[assetRightTokenID]
            .assetRightTokenStatus = AssetRightTokenStatusChoices.APPROVED;
        assetTokens[assetRightTokenID].currentUser = assetTokens[
            assetRightTokenID
        ].assetOwner;
        assetTokens[assetRightTokenID].approvalDate = block.timestamp;
        assetTokens[assetRightTokenID].URIOfToken = URIOfToken;
        assetTokens[assetRightTokenID].hashOfJSON = hashOfJSON;
        assetTokens[assetRightTokenID].isRegistered = true;
        address assetOwner = assetTokens[assetRightTokenID].assetOwner;
        assetTokens[assetRightTokenID].prevOwners.push(assetOwner);
        emit ChangeOfStatus(
            msg.sender,
            "Request approved. Current user is changed to prime contractor."
        );
        _mint(
            assetTokens[assetRightTokenID].assetOwner,
            assetRightTokenID,
            1,
            ""
        );
    }

    /* only owner can change the ownership of the token. 
    the token will be also transferred to the designated address */
    function changeOwnerOfAssetRightToken(
        uint64 assetRightTokenID,
        address newOwnerAddress
    )
        external
        isOwnerOfAssetRightToken(assetRightTokenID)
        isRegistrationCompleted(assetRightTokenID)
        whenNotPaused
    {
        address currentOwner = assetTokens[assetRightTokenID].assetOwner;
        assetTokens[assetRightTokenID].assetOwner = newOwnerAddress;
        assetTokens[assetRightTokenID].currentUser = newOwnerAddress;
        assetTokens[assetRightTokenID].prevOwners.push(newOwnerAddress);
        emit ChangedOwnerOfAssetRightToken(
            currentOwner,
            newOwnerAddress,
            "The current owner of asset right token is changed."
        );
        _safeTransferFrom(
            currentOwner,
            newOwnerAddress,
            assetRightTokenID,
            1,
            ""
        );
    }

    // ------------------------ public functions -------------------------------
    // initial permitted users are at index[0] prime contractor userID, and index[1] is supplier userID
    function addPermittedUser(
        uint64 assetRightTokenID,
        string[] calldata permittedUsers
    )
        public
        isOwnerOfAssetRightToken(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        isPermittedUserListInRange(permittedUsers)
        whenNotPaused
    {
        uint256 totalLength = assetTokens[assetRightTokenID]
            .permittedUsers
            .length + permittedUsers.length;
        require(totalLength < 501, "Total length is getter than 500!!");

        for (uint16 index = 0; index < permittedUsers.length; index++) {
            assetTokens[assetRightTokenID].permittedUsers.push(
                permittedUsers[index]
            );
        }

        emit AddedPermittedUser(
            msg.sender,
            permittedUsers,
            "Added permitted User IDs."
        );
    }

    // ------------------------ private functions ------------------------------
    function _setAssetTokenStatusInProduction(uint64 assetRightTokenID)
        private
        isOwnerOfAssetRightToken(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        whenNotPaused
    {
        assetTokens[assetRightTokenID]
            .assetRightTokenStatus = AssetRightTokenStatusChoices.IN_PRODUCTION;
    }

    // primeContractor is the current user in NOT_IN_PRODUCTION and APPROVED state
    function _initializeAssetRightToken(
        uint64 assetRightTokenID,
        address primeContractorAddress
    )
        private
        isAssetRightTokenRequested(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        whenNotPaused
    {
        assetTokens[assetRightTokenID].assetRightTokenID = assetRightTokenID;
        assetTokens[assetRightTokenID].assetOwner = primeContractorAddress;
        assetTokens[assetRightTokenID].currentUser = primeContractorAddress;
        assetTokens[assetRightTokenID]
            .assetRightTokenStatus = AssetRightTokenStatusChoices
            .NOT_IN_PRODUCTION;
        isRequestedForAssetRightToken[assetRightTokenID] = true;
        emit Initialized(
            assetRightTokenID,
            assetTokens[assetRightTokenID].assetOwner,
            "Asset Right Token Initialized."
        );
    }

    function _addSubContractor(
        uint64 assetRightTokenID,
        address subContractorAddress //supplier corporate EOA
    )
        private
        isOwnerOfAssetRightToken(assetRightTokenID)
        isRegistrationAlreadyCompleted(assetRightTokenID)
        whenNotPaused
    {
        assetTokens[assetRightTokenID].currentUser = subContractorAddress;
        emit AddedSubcontractor(
            msg.sender,
            subContractorAddress,
            "Added subcontractor eth account as current user."
        );

        _setAssetTokenStatusInProduction(assetRightTokenID);
        emit ChangeOfStatus(msg.sender, "Status changed to In Production.");
    }
}
