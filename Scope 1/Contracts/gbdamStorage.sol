// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;

contract StorageGBDAMPDACMS {
    //-----------------------Enums------------------------------------------
    enum AssetRightTokenStatusChoices {
        NOT_IN_PRODUCTION,
        IN_PRODUCTION,
        APPROVED
    }
    //---------------------- scope 2 -----------------------------------------//

    enum SalesStatusChoices {
        BEFORE_SALE,
        ONGOING_SALE,
        AFTER_SALE,
        SUSPENDED
    }

    enum SalesMethod {
        GENERAL,
        AUCTION
    }

    //-----------------------Mappings (maintain order)------------------------//

    mapping(uint64 => AssetRightTokenModel) internal assetTokens;
    mapping(uint64 => bool) internal isRequestedForAssetRightToken;
    mapping(uint64 => mapping(address => uint8)) internal rejectCount;

    //-----------------------Structures-----------------------------------------

    struct AssetRightTokenModel {
        uint64 assetRightTokenID; //12 digit unit64
        address assetOwner; // Prime contractor-corporeate eth Account
        address currentUser; // eth supplier-corporate eth Account.
        string[] permittedUsers; // multiple permitted users for shared folder
        address[] prevOwners;
        string URIOfToken;
        string hashOfJSON;
        uint256 approvalDate;
        AssociatedToken associatedToken;
        AssetRightTokenStatusChoices assetRightTokenStatus;
        bool isRegistered;
    }

    struct AssociatedToken {
        uint64[] sharedWith; // tokenIDs which refered this token
        uint64[] deletedFrom; // tokenIDs which refered but removed refrence of this token
        uint64[] sharedFrom; // tokenIDs which has been refered
        uint64[] deleted; // tokenIDs which has been removed from reference
    }
    //-----------------------Modifiers------------------------------------------

    modifier isOwnerOfAssetRightToken(uint64 assetRightTokenID) {
        require(
            assetTokens[assetRightTokenID].assetOwner == msg.sender,
            "You are not the asset token owner!"
        );
        _;
    }

    // check if asset right token id available
    modifier isAssetRightTokenRequested(uint64 assetRightTokenID) {
        require(
            !isRequestedForAssetRightToken[assetRightTokenID],
            "An asset token is already requested under this id!"
        );
        _;
    }

    //check if asset right token is registered
    modifier isRegistrationAlreadyCompleted(uint64 assetRightTokenID) {
        require(
            !assetTokens[assetRightTokenID].isRegistered,
            "Asset Token is already registered! No further changes possible."
        );
        _;
    }

    // checks if the initialized asset right token is approved
    modifier isRegistrationCompleted(uint64 assetRightTokenID) {
        require(
            assetTokens[assetRightTokenID].isRegistered,
            "Asset Token is not registered!"
        );
        _;
    }
    // NO MASTER TOKEN ID WILL BE CONCATENATED
    // check if currentOwner is not assetOwner
    modifier isSubContractorAdded(uint64 assetRightTokenID) {
        require(
            assetTokens[assetRightTokenID].assetOwner !=
                assetTokens[assetRightTokenID].currentUser,
            "You cannot reject yourself."
        );
        _;
    }

    modifier isPermittedUserListInRange(string[] memory permittedUsers) {
        require(
            permittedUsers.length < 501,
            "Permitted User list is too large!! (length>500)"
        );
        _;
    }

    modifier isSenderTheOwner(address ownerAccount) {
        require(msg.sender == ownerAccount, "Only owner can initialize");
        _;
    }

    //------------------------Events--------------------------------------------

    event AddedSubcontractor(
        address primeContractorAddress,
        address subContractorAddress,
        string data
    );

    event AddedPermittedUser(
        address primeContractorAddress,
        string[] permittedUserIDs,
        string data
    );

    event AddedSharedFrom(
        uint64 assetRightTokenID,
        uint64[] tokenIDs,
        string data
    );

    event DeletedAssetRightTokenFromSharedFrom(
        uint64 assetRightTokenID,
        uint64 tokenID,
        string data
    );

    event ChangeOfStatus(address caller, string data);

    event Initialized(
        uint64 indexed assetRightTokenID,
        address indexed primeContractorAddress,
        string data
    );

    event ChangedOwnerOfAssetRightToken(
        address currentOwner,
        address newOwner,
        string data
    );
}
