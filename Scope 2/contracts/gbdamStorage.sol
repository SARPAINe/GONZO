// SPDX-License-Identifier: MIT
pragma solidity 0.8.2;
import "./interface.sol";

contract StorageGBDAMPDACMS {
    address internal scope1Address;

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

    mapping(uint256 => MasterTokenModel) internal masterTokens;
    mapping(string => SalesTokenBatch) internal salesTokenBatch;
    mapping(uint256 => SalesTokenModel) internal salesTokens;

    // to check uniqueness of master token and batch
    mapping(uint256 => bool) internal isMasterTokenRegistered;
    mapping(string => bool) internal isSalesTokenBatchRegistered; // checks if batch ID is already used

    mapping(uint256 => bool) internal isSalesTokenAvailableForSale;

    // token to admin mapping
    mapping(uint256 => address) public salesTokenAdmins;

    struct MasterTokenModel {
        uint64 assetRightTokenID; // 12 digit asset right token ID
        address masterTokenOwner; // 12 digit master token ID
        address[] prevMasterTokenOwners;
        string revenueShare; // 0 - 100; uint8
        uint256 batchCounter; // Number of Batch prodreg, prodrefreg
        bool removeFlag;
        string[] batchIDs;
        uint256 totalNumberOfSalesTokens; // total number of sales token in circulation
        uint256 initialRegistrationDate; // No need
        string URIOfMasterToken;
    }

    struct SalesTokenBatch {
        uint256 masterTokenID; // 12 digit master token ID
        address ownerOfSalesTokenBatch; // owner of batch
        string plannedSalesTokenPrice; // price for each sales token
        uint256 totalSalesTokenToMint; // total number of sales token in this batch
        uint256 totalSalesTokenInStocks; // total available not-old token
        uint256[] childSalesTokens; // sales tokens of this batch
        bool batchRegistered; // checks if tokens are minted or
        bool removeFlag; // token will be removed from marketplace
        SalesMethod salesMethod; // auction or general
        uint256 initialRegistrationDate;
    }

    struct PurchaseInformation {
        address[] prevSalesTokenOwners; // added new 14122021
        uint256[] obtainingDate;
        string[] prevSellingPrice;
    }

    struct SalesTokenModel {
        string[] batchIDs; // 12 digit batch ID [4001; uuid1, uuid2]
        address salesTokenOwner; // initially sales-batch owner
        bool isStoppedSelling; // stop selling immediately
        PurchaseInformation purchaseInformation;
    }

    // temporary struct for function-parameter.
    struct ProductInfoReg {
        uint64 assetRightTokenID;
        string salesBatchID;
        address ownerOfTokens;
        string revenueShare;
        string plannedSalesPrice;
        SalesMethod salesMethod;
        string masterTokenURI;
    }

    struct ProductInfoRefReg {
        uint256 masterTokenID;
        string salesBatchID;
        address ownerOfTokens;
        string plannedSalesPrice;
        SalesMethod salesMethod;
    }

    function _getIsAssetRightTokenRegistered(uint64 assetRightTokenID)
        public
        view
        returns (bool)
    {
        return
            IGbdamScope1(scope1Address).isAssetRightTokenRegistered(
                assetRightTokenID
            );
    }

    modifier isOwnerOfMasterToken(uint256 masterTokenID) {
        require(
            masterTokens[masterTokenID].masterTokenOwner == msg.sender,
            "You are not the master token owner!"
        );
        _;
    }

    modifier isMasterTokenIDAvailable(uint256 masterTokenID) {
        require(
            !isMasterTokenRegistered[masterTokenID],
            "The Master Token is already registered under this ID!"
        );
        _;
    }

    modifier masterTokenAlreadyRegistered(uint256 masterTokenID) {
        require(
            isMasterTokenRegistered[masterTokenID],
            "The Master Token is not registered yet!"
        );
        _;
    }

    modifier isSalesTokenRegistered(uint256 salesTokenID) {
        require(
            !(salesTokens[salesTokenID].salesTokenOwner == address(0)),
            "No Sales Token Registered under such ID."
        );
        _;
    }

    // check if sales token batch is removed
    modifier isSalesTokenBatchRemoved(string memory batchID) {
        require(
            !salesTokenBatch[batchID].removeFlag,
            "The sales token Batch is removed."
        );
        _;
    }

    modifier isSalesTokenBatchAvailable(string memory batchID) {
        require(
            !isSalesTokenBatchRegistered[batchID],
            "A Sales Token Batch is already registered under this ID."
        );
        _;
    }

    modifier salesTokenBatchAlreadyRegistered(string memory batchID) {
        require(
            isSalesTokenBatchRegistered[batchID],
            "The Sales Token batch is not registered yet!"
        );
        _;
    }

    modifier isSalesTokenOwner(uint256 salesTokenID) {
        require(
            salesTokens[salesTokenID].salesTokenOwner == msg.sender,
            "You are not the owner of this Sales Token." //
        );
        _;
    }

    modifier isSecondarySale(uint256 salesTokenID) {
        require(
            salesTokens[salesTokenID].batchIDs.length > 1,
            "The Sales Token is not available for secondary sale."
        );
        _;
    }

    modifier masterTokenNotRemoved(uint256 masterTokenID) {
        require(
            !masterTokens[masterTokenID].removeFlag,
            "The Master Token is removed!"
        );
        _;
    }

    modifier saleEnabled(uint256 salesTokenID) {
        require(
            !salesTokens[salesTokenID].isStoppedSelling,
            "The sale of this Sales Token is stopped!"
        );
        _;
    }

    modifier saleDisabled(uint256 salesTokenID) {
        require(
            salesTokens[salesTokenID].isStoppedSelling,
            "The sale of this Sales Token is not stopped!"
        );
        _;
    }

    event MasterTokenInitialized(
        uint64 indexed assetRightTokenID,
        uint256 indexed masterTokenID,
        address indexed masterTokenOwner,
        string data
    );

    event SalesTokenBatchInitialized(
        string batchID,
        uint64 assetRightTokenID,
        uint256 indexed masterTokenID,
        address indexed salesTokenBatchOwner,
        uint256 indexed functionType,
        string data
    );

    event TokensGenerated(
        address indexed tokensOwner,
        uint256[] tokenIDs,
        uint256 indexed functionType,
        string data
    );

    event TransactedSalesToken(
        address indexed previousOwner,
        address indexed newOwner,
        uint256 indexed salesTokenID,
        string data
    );

    event ProductInfoRemoved(uint256 indexed masterTokenID, string data);
    event BatchRemoved(
        uint256 indexed masterTokenID,
        string indexed batchID,
        string data
    );

    event SalesStopped(uint256 indexed salesTokenID, string data);
    event EmitSalesTokenID(uint256 indexed salesTokenID);
}
